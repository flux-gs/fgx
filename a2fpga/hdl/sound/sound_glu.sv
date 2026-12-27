//
// IIgs GLU
//
// (c) 2023,2024 Ed Anuff <ed@a2fpga.com> 
//
// Permission to use, copy, modify, and/or distribute this software for any
// purpose with or without fee is hereby granted, provided that the above
// copyright notice and this permission notice appear in all copies.
//
// THE SOFTWARE IS PROVIDED "AS IS" AND THE AUTHOR DISCLAIMS ALL WARRANTIES
// WITH REGARD TO THIS SOFTWARE INCLUDING ALL IMPLIED WARRANTIES OF
// MERCHANTABILITY AND FITNESS. IN NO EVENT SHALL THE AUTHOR BE LIABLE FOR
// ANY SPECIAL, DIRECT, INDIRECT, OR CONSEQUENTIAL DAMAGES OR ANY DAMAGES
// WHATSOEVER RESULTING FROM LOSS OF USE, DATA OR PROFITS, WHETHER IN AN
// ACTION OF CONTRACT, NEGLIGENCE OR OTHER TORTIOUS ACTION, ARISING OUT OF
// OR IN CONNECTION WITH THE USE OR PERFORMANCE OF THIS SOFTWARE.
//
// Description:
//
// The GLU interfaces the Ensoniq DOC5503 sound chip to the Apple II bus
//

module sound_glu #(
    parameter bit ENABLE = 1'b1,
    parameter bit MONO_MIX = 1'b0, // If true, mono mix is used instead of stereo
    parameter bit USE_BSRAM = 1'b0, // If true, use on-chip BSRAM instead of DDR3 for sound RAM
    // Native IIgs GLU window. Native reads require a separate opt-in because
    // a physical IIgs already drives this address and would contend with the
    // card. Native writes can still be mirrored safely when requested.
    parameter bit NATIVE_WINDOW_ENABLE = 1'b1,
    parameter bit NATIVE_READ_ENABLE = 1'b0,
    // Optional independent card GLU window. The lean a2n20v2-GS build maps it
    // at $C0B8-$C0BB (slot 3 device space), allowing the motherboard DOC and
    // card DOC to be controlled separately.
    parameter bit SLOT_WINDOW_ENABLE = 1'b0,
    parameter logic [15:0] SLOT_WINDOW_BASE = 16'hC0B8,
    parameter bit SOUND_RAM_128K = 1'b0
) (
    a2bus_if.slave a2bus_if,
    input slot_window_access_i,
    input split_i,              // ignore the native window: the card's DOC is a second one

    output [7:0] data_o,
    output rd_en_o,

    output [15:0] audio_l_o,
    output [15:0] audio_r_o,

    output [7:0] debug_osc_en_o,  // Debug output for oscillator enable register
    output [1:0] debug_osc_mode_o[8], // Debug output for oscillator mode register;
    output [7:0] debug_osc_halt_o, // Debug output for oscillator halt register

    mem_port_if.client glu_mem_if,
    mem_port_if.client doc_mem_if,

    output [7:0] glu_wq_drops_o,  // sound-RAM write-queue overflow drops (diagnostics)
    output [31:0] diag_fetches_o, // the DOC's wave-data fetches, and those that were late
    output [31:0] diag_late_o,
    output turn_o,                // each oscillator's turn (doc5503.sv)
    output [4:0] turn_osc_o,
    output signed [17:0] turn_sound_o,
    output turn_last_o,
    output [23:0] diag_mixes_o,   // mix updates, and those that clip at the output
    output [31:0] diag_clips_o
    
);

    reg [7:0] sound_control_r;      // Sound Control Register
    reg [7:0] sound_data_r;         // Sound Data Register 
    reg [7:0] sound_ptr_lo_r;       // Sound Pointer Lo Register
    reg [7:0] sound_ptr_hi_r;       // Sound Pointer Hi Register

    localparam [15:0] SOUND_CONTROL_ADDR = 16'hC03C;
    localparam [15:0] SOUND_DATA_ADDR = 16'hC03D;
    localparam [15:0] SOUND_PTR_LO_ADDR = 16'hC03E;
    localparam [15:0] SOUND_PTR_HI_ADDR = 16'hC03F;

    // Native GLU ($C03C-$C03F) and independent card GLU (four consecutive
    // locations selected by SLOT_WINDOW_BASE). SLOT_WINDOW_BASE must be
    // four-byte aligned so addr[1:0] retains the standard GLU register index.
    wire native_glu_sel_w = ENABLE && NATIVE_WINDOW_ENABLE && !split_i && a2bus_if.phi0 &&
        (a2bus_if.addr[15:2] == SOUND_CONTROL_ADDR[15:2]) && !a2bus_if.m2sel_n;
    wire slot_glu_sel_w = ENABLE && SLOT_WINDOW_ENABLE &&
        slot_window_access_i && a2bus_if.phi0 &&
        (a2bus_if.addr[15:2] == SLOT_WINDOW_BASE[15:2]) && !a2bus_if.m2sel_n;
    wire readable_glu_sel_w = slot_glu_sel_w ||
        (native_glu_sel_w && NATIVE_READ_ENABLE);
    // Observe every enabled native access even when native read driving is
    // disabled. In particular, $C03D reads still auto-increment the mirrored
    // pointer so later writes remain synchronized with the motherboard GLU.
    wire observed_glu_sel_w = slot_glu_sel_w || native_glu_sel_w;

    // all accesses are to the dedicated 64K sound RAM
    wire access_ram_w = sound_control_r[6];
    // all accesses are to the DOC
    wire access_doc_w = ~access_ram_w;
    // auto increment address pointer
    wire auto_inc_w = sound_control_r[5];
    // volume control, 0 is lowest, 15 is highest
    wire [3:0] volume_w = sound_control_r[3:0];

    // The alternate slot window may always drive reads. Native reads only do
    // so in standalone/replacement builds where NATIVE_READ_ENABLE is set.
    assign rd_en_o = readable_glu_sel_w && a2bus_if.rw_n;

    logic [7:0] doc_data_o_w;

    wire glu_mem_cpu_read_busy_w;
    wire glu_mem_cpu_read_done_w;
    wire [7:0] glu_mem_cpu_read_data_w;

    // Bit 7 is a read-only busy flag on the real GLU. It is asserted while a
    // CPU sound-RAM read is waiting for the shared SDRAM controller.
    wire [7:0] sound_control_read_w = {
        glu_mem_cpu_read_busy_w,
        sound_control_r[6:0]
    };
    assign data_o = a2bus_if.addr[1:0] == 2'b00 ? sound_control_read_w :
        (a2bus_if.addr[1:0] == 2'b01) & access_ram_w ? sound_data_r :
        (a2bus_if.addr[1:0] == 2'b01) & access_doc_w ? doc_data_o_w :
        a2bus_if.addr[1:0] == 2'b10 ? sound_ptr_lo_r :
        sound_ptr_hi_r;

    // DOC memory is at 0x4_0000/8 or 0x1_0000/32
    reg [20:0] glu_mem_addr_r;
    reg glu_mem_wr_r;
    reg [3:0] glu_mem_byte_en_r;

    // Start CPU reads at the beginning of the slot-device bus cycle. This
    // gives the memory arbiter most of the 1 MHz Apple bus cycle to return
    // the selected byte before the CPU samples data near the end of PHI0.
    wire slot_ram_read_selected_w = readable_glu_sel_w && a2bus_if.rw_n &&
        (a2bus_if.addr[1:0] == 2'b01) && access_ram_w;
    wire slot_doc_read_selected_w = readable_glu_sel_w && a2bus_if.rw_n &&
        (a2bus_if.addr[1:0] == 2'b01) && access_doc_w;
    reg slot_ram_read_selected_d_r;
    reg slot_doc_read_selected_d_r;
    wire glu_mem_cpu_read_start_w = slot_ram_read_selected_w &&
        !slot_ram_read_selected_d_r;
    wire doc_read_start_w = slot_doc_read_selected_w &&
        !slot_doc_read_selected_d_r;

    // GLU mem_if driven to DDR3 when USE_BSRAM=0, idle when USE_BSRAM=1
    generate
        if (USE_BSRAM) begin : gen_glu_idle
            assign glu_wq_drops_o = 8'd0;
            assign glu_mem_cpu_read_busy_w = 1'b0;
            assign glu_mem_cpu_read_done_w = 1'b0;
            assign glu_mem_cpu_read_data_w = 8'h00;
            assign glu_mem_if.rd = '0;
            assign glu_mem_if.wr = '0;
            assign glu_mem_if.addr = '0;
            assign glu_mem_if.data = '0;
            assign glu_mem_if.byte_en = '0;
            assign glu_mem_if.burst = 1'b0;
            assign glu_mem_if.burst8 = 1'b0;
        end else begin : gen_glu_ddr3
            // Sound-RAM uploads arrive as back-to-back 1 MHz bus writes
            // (auto-increment data register). The controller port serves one
            // request at a time, and re-pulsing while a request is still
            // queued replaces it — so under memory contention (framebuffer /
            // storage traffic) a slow write dropped the next sample byte,
            // audible as corrupted waveforms. Queue write jobs in a small
            // FIFO and drain one at a time instead. This also latches the
            // write data, which was previously combinational off the bus.
            localparam GQ_DEPTH = 8;
            reg [20:0] gq_addr_r [GQ_DEPTH-1:0];
            reg [31:0] gq_data_r [GQ_DEPTH-1:0];
            reg [3:0]  gq_be_r   [GQ_DEPTH-1:0];
            reg [$clog2(GQ_DEPTH)-1:0] gq_wp_r, gq_rp_r;
            reg [$clog2(GQ_DEPTH):0]   gq_cnt_r;
            reg gq_wr_r;
            reg [7:0] gq_drop_cnt_r;

            // One CPU read may be pending behind a sound-RAM upload. Reads
            // take priority when the active memory transaction completes.
            reg gr_pending_r;
            reg gr_rd_r;
            reg [20:0] gr_addr_r;
            reg [1:0] gr_offset_r;
            reg gr_done_r;
            reg [7:0] gr_data_r;

            assign glu_wq_drops_o = gq_drop_cnt_r;
            assign glu_mem_cpu_read_busy_w = gr_pending_r || gr_rd_r;
            assign glu_mem_cpu_read_done_w = gr_done_r;
            assign glu_mem_cpu_read_data_w = gr_data_r;

            wire gq_room_w = (gq_cnt_r < ($clog2(GQ_DEPTH)+1)'(GQ_DEPTH));
            wire gq_push_w = glu_mem_wr_r && gq_room_w;
            wire gq_pop_w = gq_wr_r && glu_mem_if.ready;

            always_ff @(posedge a2bus_if.clk_logic) begin
                if (!a2bus_if.system_reset_n) begin
                    gq_wp_r  <= '0;
                    gq_rp_r  <= '0;
                    gq_cnt_r <= '0;
                    gq_wr_r  <= 1'b0;
                    gq_drop_cnt_r <= 8'd0;
                    gr_pending_r <= 1'b0;
                    gr_rd_r <= 1'b0;
                    gr_addr_r <= '0;
                    gr_offset_r <= '0;
                    gr_done_r <= 1'b0;
                    gr_data_r <= '0;
                end else begin
                    gr_done_r <= 1'b0;

                    if (glu_mem_cpu_read_start_w &&
                        !(gr_pending_r || gr_rd_r)) begin
                        gr_pending_r <= 1'b1;
                        gr_addr_r <= {
                            6'b0,
                            (SOUND_RAM_128K ? sound_control_r[4] : 1'b0),
                            sound_ptr_hi_r,
                            sound_ptr_lo_r[7:2]
                        };
                        gr_offset_r <= sound_ptr_lo_r[1:0];
                    end

                    if (gq_push_w) begin
                        gq_addr_r[gq_wp_r] <= glu_mem_addr_r;
                        gq_data_r[gq_wp_r] <= {a2bus_if.data, a2bus_if.data,
                                               a2bus_if.data, a2bus_if.data};
                        gq_be_r[gq_wp_r]   <= glu_mem_byte_en_r;
                        gq_wp_r            <= gq_wp_r + 1'b1;
                    end
                    if (glu_mem_wr_r && !gq_room_w)
                        gq_drop_cnt_r <= gq_drop_cnt_r + 8'd1;
                    gq_cnt_r <= gq_cnt_r + ($clog2(GQ_DEPTH)+1)'(gq_push_w)
                                         - ($clog2(GQ_DEPTH)+1)'(gq_pop_w);

                    // Hold each request until its completion pulse. A read
                    // waiting behind a write is issued before the next upload.
                    if (gq_wr_r) begin
                        if (glu_mem_if.ready) begin
                            gq_wr_r <= 1'b0;
                            gq_rp_r <= gq_rp_r + 1'b1;
                        end
                    end else if (gr_rd_r) begin
                        if (glu_mem_if.ready) begin
                            gr_data_r <= glu_mem_if.q[8*gr_offset_r +: 8];
                            gr_done_r <= 1'b1;
                            gr_rd_r <= 1'b0;
                        end
                    end else if (gr_pending_r) begin
                        gr_pending_r <= 1'b0;
                        gr_rd_r <= 1'b1;
                    end else if (gq_cnt_r != 0) begin
                        gq_wr_r <= 1'b1;
                    end
                end
            end

            assign glu_mem_if.rd = gr_rd_r;
            assign glu_mem_if.wr = gq_wr_r;
            assign glu_mem_if.addr = gr_rd_r ? gr_addr_r : gq_addr_r[gq_rp_r];
            assign glu_mem_if.data = gq_data_r[gq_rp_r];
            assign glu_mem_if.byte_en = gq_be_r[gq_rp_r];
            assign glu_mem_if.burst = 1'b0;
            assign glu_mem_if.burst8 = 1'b0;
        end
    endgenerate

    reg doc_access_r;
    reg doc_we_n_r;
    reg [7:0] doc_addr_r;
    reg [7:0] doc_data_i_r;

    always_ff @(posedge a2bus_if.clk_logic) begin

        if (!a2bus_if.system_reset_n) begin
            glu_mem_wr_r <= 1'b0;
            glu_mem_addr_r <= 21'h0;
            glu_mem_byte_en_r <= 4'b1111;
            sound_control_r <= 8'h0F;
            sound_data_r <= 8'h00;
            sound_ptr_lo_r <= 8'h00;
            sound_ptr_hi_r <= 8'h00;
            slot_ram_read_selected_d_r <= 1'b0;
            slot_doc_read_selected_d_r <= 1'b0;
            doc_access_r <= 1'b0;
            doc_we_n_r <= 1'b1;
            doc_addr_r <= 8'h00;
            doc_data_i_r <= 8'h00;
        end else begin
            glu_mem_wr_r <= 1'b0;
            doc_access_r <= 1'b0;
            slot_ram_read_selected_d_r <= slot_ram_read_selected_w;
            slot_doc_read_selected_d_r <= slot_doc_read_selected_w;

            if (glu_mem_cpu_read_done_w)
                sound_data_r <= glu_mem_cpu_read_data_w;

            // DOC register reads are launched early in the bus cycle so the
            // synchronous register file has time to produce data_o.
            if (doc_read_start_w) begin
                doc_access_r <= 1'b1;
                doc_we_n_r <= 1'b1;
                doc_addr_r <= sound_ptr_lo_r;
            end

            if (ENABLE && observed_glu_sel_w && a2bus_if.data_in_strobe) begin
                if (!a2bus_if.rw_n) begin
                    case (a2bus_if.addr[1:0])
                        2'b00: begin
                            // Bit 7 is read-only. In the independent card
                            // window (or an explicitly enabled standalone
                            // native window), reserved bit 4 selects the CPU
                            // upload bank for the card's 128KB sound RAM.
                            sound_control_r <= {
                                1'b0,
                                a2bus_if.data[6:5],
                                (SOUND_RAM_128K && readable_glu_sel_w) ?
                                    a2bus_if.data[4] : 1'b0,
                                a2bus_if.data[3:0]
                            };
                        end
                        2'b01: begin
                            sound_data_r <= a2bus_if.data;
                            if (access_ram_w) begin
                                // write to sound RAM
                                glu_mem_wr_r <= 1'b1;
                                glu_mem_addr_r <= {
                                    6'b0,
                                    (SOUND_RAM_128K ? sound_control_r[4] : 1'b0),
                                    sound_ptr_hi_r,
                                    sound_ptr_lo_r[7:2]
                                };
                                glu_mem_byte_en_r <= 1'b1 << sound_ptr_lo_r[1:0];
                            end else if (access_doc_w) begin
                                // write to DOC
                                doc_access_r <= 1'b1;
                                doc_we_n_r <= 1'b0;
                                doc_addr_r <= sound_ptr_lo_r;
                                doc_data_i_r <= a2bus_if.data;
                            end
                            if (auto_inc_w) begin
                                {sound_ptr_hi_r, sound_ptr_lo_r} <= {sound_ptr_hi_r, sound_ptr_lo_r} + 1'd1;
                            end
                        end
                        2'b10: sound_ptr_lo_r <= a2bus_if.data;
                        2'b11: sound_ptr_hi_r <= a2bus_if.data;
                    endcase
                end else begin
                    if (a2bus_if.addr[1:0] == 2'b01) begin
                        if (auto_inc_w) begin
                            {sound_ptr_hi_r, sound_ptr_lo_r} <= {sound_ptr_hi_r, sound_ptr_lo_r} + 1'd1;
                        end
                    end
                end
            end

        end

    end

    // DOC Memory Interface
    // All DOC logic in the sound module is clocked by clk_logic

    wire [16:0] wave_addr_w;
    wire doc_mem_rd_w;

    reg [1:0] doc_mem_offset_r;

    always_ff @(posedge a2bus_if.clk_logic) begin
        if (doc_mem_rd_w) begin
            doc_mem_offset_r <= wave_addr_w[1:0];
        end
    end

    reg [7:0] wave_data_r;
    reg wave_data_ready_r;

    generate
        if (USE_BSRAM) begin : gen_doc_bsram
            // Drive DDR3 DOC port idle
            assign doc_mem_if.wr = '0;
            assign doc_mem_if.rd = '0;
            assign doc_mem_if.data = '0;
            assign doc_mem_if.byte_en = '0;
            assign doc_mem_if.addr = '0;
            assign doc_mem_if.burst = 1'b0;
            assign doc_mem_if.burst8 = 1'b0;

            // BSRAM instance for 64KB sound RAM
            wire [31:0] bsram_rd_data;
            wire        bsram_rd_valid;

            ensoniq_bsram ensoniq_bsram (
                .clk(a2bus_if.clk_logic),

                // Write port (GLU) - use registered signals from always_ff block
                .wr_en(glu_mem_wr_r),
                .wr_addr(glu_mem_addr_r[13:0]),
                .wr_data({sound_data_r, sound_data_r, sound_data_r, sound_data_r}),
                .wr_byte_en(glu_mem_byte_en_r),

                // Read port (DOC)
                .rd_en(ENABLE && doc_mem_rd_w),
                .rd_addr(wave_addr_w[15:2]),
                .rd_data(bsram_rd_data),
                .rd_valid(bsram_rd_valid)
            );

            // BSRAM read completes in 1 cycle (rd_valid is 1 cycle after rd_en)
            always_ff @(posedge a2bus_if.clk_logic) begin
                wave_data_ready_r <= 1'b0;
                if (bsram_rd_valid) begin
                    wave_data_r <= bsram_rd_data[8*doc_mem_offset_r +: 8];
                    wave_data_ready_r <= 1'b1;
                end
            end

        end else begin : gen_doc_ddr3
            // Original DDR3 path
            assign doc_mem_if.wr = '0;
            assign doc_mem_if.data = '0;
            assign doc_mem_if.byte_en = 4'b1111;
            assign doc_mem_if.addr = {
                6'b0,
                (SOUND_RAM_128K ? wave_addr_w[16] : 1'b0),
                wave_addr_w[15:2]
            };
            assign doc_mem_if.rd = ENABLE && doc_mem_rd_w;
            assign doc_mem_if.burst = 1'b0;
            assign doc_mem_if.burst8 = 1'b0;

            always_ff @(posedge a2bus_if.clk_logic) begin
                wave_data_ready_r <= 1'b0;
                if (doc_mem_if.ready) begin
                    wave_data_r <= doc_mem_if.q[8*doc_mem_offset_r +: 8];
                    wave_data_ready_r <= 1'b1;
                end
            end
        end
    endgenerate

    wire signed [15:0] mono_mix_w;
    wire signed [15:0] left_mix_w;
    wire signed [15:0] right_mix_w;
    wire signed [23:0] left_sum_w;
    wire signed [23:0] right_sum_w;
    wire signed [23:0] mono_sum_w;
    //wire signed [15:0] channel_w[15:0]; 

    // Debug: Capture and expose the oscillator enable register
    wire [7:0] debug_doc_osc_en_w;
    assign debug_osc_en_o = debug_doc_osc_en_w;

    wire [1:0] debug_osc_mode_w[8];
    assign debug_osc_mode_o = debug_osc_mode_w;
    wire [7:0] debug_osc_halt_w;
    assign debug_osc_halt_o = debug_osc_halt_w;

    doc5503 #(
    ) doc5503 (
        .clk_i(a2bus_if.clk_logic),
        .reset_n_i(a2bus_if.system_reset_n),
        .clk_en_i(a2bus_if.clk_7M_posedge),
        .cs_n_i(~doc_access_r),
        .we_n_i(doc_we_n_r),
        .addr_i(doc_addr_r),
        .data_i(doc_data_i_r),
        .data_o(doc_data_o_w),
        .wave_address_o(wave_addr_w),
        .wave_rd_o(doc_mem_rd_w),
        .wave_data_ready_i(wave_data_ready_r),
        .wave_data_i(wave_data_r),
        .left_mix_o(left_mix_w),
        .right_mix_o(right_mix_w),
        .mono_mix_o(mono_mix_w),
        .channel_o(),
        .ready_o(),
        .debug_osc_en_o(debug_doc_osc_en_w),
        .debug_osc_mode_o(debug_osc_mode_w),
        .debug_osc_halt_o(debug_osc_halt_w),
        .diag_fetches_o(diag_fetches_o),
        .diag_late_o(diag_late_o),
        .diag_mixes_o(diag_mixes_o),
        .diag_clips_o(diag_clips_o),
        .left_sum_o(left_sum_w),
        .right_sum_o(right_sum_w),
        .mono_sum_o(mono_sum_w),
        .turn_o(turn_o),
        .turn_osc_o(turn_osc_o),
        .turn_sound_o(turn_sound_o),
        .turn_last_o(turn_last_o)
    );

    
    // Output registers for audio with zero-centering preserved
    reg signed [15:0] audio_l_reg;
    reg signed [15:0] audio_r_reg;

    // The system volume, bits 3-0 of the Sound Control register ("$0 is low
    // volume, $F is high volume", IIgs Hardware Reference p. 105), scales the
    // DOC's whole sum by (volume + 1) / 16 before it is limited to 16 bits.
    // At $F, eight oscillators at full volume and amplitude on one side reach
    // the limit; the earlier fixed gain reached it with four.
    localparam int MIX_SHIFT = 7;
    function automatic logic signed [15:0] volume_scale(
        input logic signed [23:0] sum_i,
        input logic [3:0] volume_i
    );
        logic signed [29:0] prod;
        logic signed [29:0] out;
        prod = sum_i * $signed({2'b00, volume_i} + 6'sd1);
        out = prod >>> MIX_SHIFT;
        if (out > 30'sd32767)
            volume_scale = 16'sh7FFF;
        else if (out < -30'sd32768)
            volume_scale = 16'sh8000;
        else
            volume_scale = out[15:0];
    endfunction
    
    // Assign outputs from registers
    assign audio_l_o = audio_l_reg;
    assign audio_r_o = audio_r_reg;
    
    always_ff @(posedge a2bus_if.clk_logic or negedge a2bus_if.system_reset_n) begin
        if (!a2bus_if.system_reset_n) begin
            audio_l_reg <= '0;
            audio_r_reg <= '0;
        end else begin

            if (MONO_MIX) begin
                audio_l_reg <= volume_scale(mono_sum_w, volume_w);
                audio_r_reg <= volume_scale(mono_sum_w, volume_w);
            end else begin
                audio_l_reg <= volume_scale(left_sum_w, volume_w);
                audio_r_reg <= volume_scale(right_sum_w, volume_w);
            end
        end
    end

endmodule
