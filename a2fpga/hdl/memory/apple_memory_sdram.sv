// Tang Nano 20K SDRAM implementation of Apple II memory
//
// (c) 2023,2024,2025,2026 Ed Anuff <ed@a2fpga.com>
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
// Handle the writing of data to the shadow memory copy of the Apple II's
// memory that is kept in the FPGA's SDRAM. Text and hires main memory are
// in SDRAM to free BSRAM. VGC pages can either stay in BSRAM or use private,
// pre-interleaved SDRAM copies selected by VGC_IN_SDRAM.
//
// Shared by the SDRAM-based a2n20v2-family boards (a2n20v2-GS,
// a2n20v2-Enhanced). The BSRAM-only implementation used by other boards
// is hdl/memory/apple_memory.sv.
//

module apple_memory_sdram #(
    parameter VGC_MEMORY = 0,        // 1 = extend aux memory to 32KB for VGC, 0 = 16KB
    parameter VGC_DUAL_BANK = 0,     // 1 = also capture E0/main 32KB for 400-line modes
    parameter SHADOW_ALL_MEMORY = 0, // 1 = shadow all memory to SDRAM, 0 = only video pages
    parameter VGC_IN_SDRAM = 0       // 1 = SHR pages stored pre-interleaved in SDRAM
                                     //     (frees every VGC page BSRAM; fetches share
                                     //     video_mem_if via an internal arbiter)
) (
    a2bus_if.slave a2bus_if,
    a2mem_if.master a2mem_if,

    // SDRAM ports for shadow memory
    mem_port_if.client main_mem_if,    // CPU writes to SDRAM
    mem_port_if.client video_mem_if,   // video gen reads (shared with VGC when VGC_IN_SDRAM)

    input [15:0] video_address_i,
    input video_bank_i,
    input video_rd_i,
    output [31:0] video_data_o,
    output video_ready_o,

    input vgc_active_i,
    input vgc_bank_i,                // 0 = E0/main, 1 = E1/aux
    input vgc_main_linearize_i,      // VOC main-page linearization control
    input vgc_write_page0_i,         // redirect E1 SHR writes to VGC page 0
    input vgc_aperture_only_i,       // suppress direct E0/00 page-0 capture
    input vgc_capture_disable_i,     // attribute uploads must not alter color RAM
    input [12:0] vgc_address_i,
    input vgc_rd_i,
    output [31:0] vgc_data_o,
    output vgc_ready_o,                // read-data beat for vgc_gen (BSRAM mode: fixed
                                       // 2-cycle sdpram32 latency; SDRAM mode: port ready)
    output [7:0] wq_drops_o,           // shadow write-queue overflow drops (diagnostics)
    output [7:0] aux_wr_cnt_o,         // captured aux-region (SHR) writes (diagnostics)
    output [7:0] m2b0_wr_cnt_o         // captured writes with m2b0 asserted (diagnostics)

);

    // Pre-interleaved VGC regions (VGC_IN_SDRAM), in 32-bit word addresses:
    // page 1 = 0x18000-0x19FFF, page 0 = 0x1A000-0x1BFFF. Both sit above the
    // Ensoniq sound RAM and below the disk windows.
    //
    // NOTE the video-port address space is {bank, addr[15:1]}:
    // bank 0 = Apple shadow (words 0x0000-0x7FFF) and bank 1 = the MCU's
    // PRIVATE display space (words 0x8000-0xFFFF, OSD text page at 0x8200)
    // — this region originally sat at 0x8000 and corrupted the MCU menu /
    // was corrupted by it whenever an SHR game ran under the takeover.
    localparam [20:0] VGC_AUX_WORD_OFFSET  = 21'h018000;
    localparam [20:0] VGC_MAIN_WORD_OFFSET = 21'h01A000;

    wire write_strobe = !a2bus_if.rw_n && a2bus_if.data_in_strobe;
    wire read_strobe = a2bus_if.rw_n && a2bus_if.data_in_strobe;

   // II Soft switches
    reg SWITCHES_II[8];
    assign a2mem_if.TEXT_MODE = SWITCHES_II[0];
    assign a2mem_if.MIXED_MODE = SWITCHES_II[1];
    assign a2mem_if.PAGE2 = SWITCHES_II[2];
    assign a2mem_if.HIRES_MODE = SWITCHES_II[3];
    assign a2mem_if.AN0 = SWITCHES_II[4];
    assign a2mem_if.AN1 = SWITCHES_II[5];
    assign a2mem_if.AN2 = SWITCHES_II[6];
    assign a2mem_if.AN3 = SWITCHES_II[7];

    // ][e auxilary switches
    reg SWITCHES_IIE[8];
    assign a2mem_if.STORE80 = SWITCHES_IIE[0];
    assign a2mem_if.RAMRD = SWITCHES_IIE[1];
    assign a2mem_if.RAMWRT = SWITCHES_IIE[2];
    assign a2mem_if.INTCXROM = SWITCHES_IIE[3];
    assign a2mem_if.ALTZP = SWITCHES_IIE[4];
    assign a2mem_if.SLOTC3ROM = SWITCHES_IIE[5];
    assign a2mem_if.COL80 = SWITCHES_IIE[6];
    assign a2mem_if.ALTCHAR = SWITCHES_IIE[7];


    reg INTC8ROM;
    assign a2mem_if.INTC8ROM = INTC8ROM;

    reg [2:0] SLOTROM;
    assign a2mem_if.SLOTROM = SLOTROM;

    // capture the soft switches
    always @(posedge a2bus_if.clk_logic or negedge a2bus_if.system_reset_n) begin
        if (!a2bus_if.system_reset_n) begin
            SWITCHES_II <= '{1'b1, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b1};
        end else if ((a2bus_if.phi1_posedge) && (a2bus_if.addr[15:4] == 12'hC05) && !a2bus_if.m2sel_n) begin
            SWITCHES_II[a2bus_if.addr[3:1]] <= a2bus_if.addr[0];
        end else if (!a2bus_if.rw_n && (a2bus_if.phi1_posedge) && (a2bus_if.addr == 16'hC068) && !a2bus_if.m2sel_n) begin
            SWITCHES_II[2] <= a2bus_if.data[6];
        end
    end

    always @(posedge a2bus_if.clk_logic or negedge a2bus_if.system_reset_n) begin
        if (!a2bus_if.system_reset_n) begin
            SWITCHES_IIE <= '{8{1'b0}};
        end else if (!a2bus_if.rw_n && (a2bus_if.phi1_posedge) && (a2bus_if.addr[15:4] == 12'hC00) && !a2bus_if.m2sel_n) begin
            SWITCHES_IIE[a2bus_if.addr[3:1]] <= a2bus_if.addr[0];
        end else if (!a2bus_if.rw_n && (a2bus_if.phi1_posedge) && (a2bus_if.addr == 16'hC068) && !a2bus_if.m2sel_n) begin
            SWITCHES_IIE[1] <= a2bus_if.data[5];
            SWITCHES_IIE[2] <= a2bus_if.data[4];
            SWITCHES_IIE[3] <= a2bus_if.data[0];
        end
    end

    always @(posedge a2bus_if.clk_logic or negedge a2bus_if.device_reset_n) begin
        if (!a2bus_if.device_reset_n) begin
            a2mem_if.BACKGROUND_COLOR <= 4'h0;
            a2mem_if.TEXT_COLOR <= 4'hF;
        end else if (write_strobe && (a2bus_if.addr == 16'hC022)) begin
            a2mem_if.BACKGROUND_COLOR <= a2bus_if.data[3:0];
            a2mem_if.TEXT_COLOR <= a2bus_if.data[7:4];
        end
    end

    always @(posedge a2bus_if.clk_logic or negedge a2bus_if.device_reset_n) begin
        if (!a2bus_if.device_reset_n) begin
            a2mem_if.BORDER_COLOR <= 4'h0;
        end else if (write_strobe && (a2bus_if.addr == 16'hC034)) begin
            a2mem_if.BORDER_COLOR <= a2bus_if.data[3:0];
        end
    end

    always @(posedge a2bus_if.clk_logic or negedge a2bus_if.system_reset_n) begin
        if (!a2bus_if.system_reset_n) begin
            a2mem_if.MONOCHROME_MODE <= 1'b0;
        end else if (write_strobe && (a2bus_if.addr == 16'hC021)) begin
            a2mem_if.MONOCHROME_MODE <= a2bus_if.data[7];
        end
    end

    always @(posedge a2bus_if.clk_logic or negedge a2bus_if.system_reset_n) begin
        if (!a2bus_if.system_reset_n) begin
            a2mem_if.MONOCHROME_DHIRES_MODE <= 1'b0;
            a2mem_if.LINEARIZE_MODE <= 1'b0;
            a2mem_if.SHRG_MODE <= 1'b0;
        end else if (write_strobe && (a2bus_if.addr == 16'hC029)) begin
            a2mem_if.MONOCHROME_DHIRES_MODE <= a2bus_if.data[5];
            a2mem_if.LINEARIZE_MODE <= a2bus_if.data[6] | a2bus_if.data[7];
            a2mem_if.SHRG_MODE <= a2bus_if.data[7];
        end
    end

    always @(posedge a2bus_if.clk_logic or negedge a2bus_if.system_reset_n) begin
        if (!a2bus_if.system_reset_n) begin
            INTC8ROM <= 1'b0;
            SLOTROM <= 3'b0;
        end else if ((a2bus_if.phi1_posedge) && (a2bus_if.addr == 16'hCFFF) && !a2bus_if.m2sel_n) begin
            INTC8ROM <= 1'b0;
            SLOTROM <= 3'b0;
        end else if ((a2bus_if.phi1_posedge) && (a2bus_if.addr >= 16'hC100) && (a2bus_if.addr < 16'hC800) && !a2bus_if.m2sel_n) begin
            if (!a2mem_if.SLOTC3ROM && (a2bus_if.addr[15:8] == 8'hC3)) INTC8ROM <= 1'b1; // Slot C3 ROM
            SLOTROM <= a2bus_if.addr[10:8];
        end
    end

    reg [7:0] keycode_r;
    reg keypress_strobe_r;

    always @(posedge a2bus_if.clk_logic or negedge a2bus_if.system_reset_n) begin
        if (!a2bus_if.system_reset_n) begin
            keycode_r <= 8'h00;
            keypress_strobe_r <= 1'b0;
        end else begin
            keypress_strobe_r <= 1'b0;
            if (read_strobe && (a2bus_if.addr == 16'hC000)) begin
                if (a2bus_if.data[7] & !keycode_r[7]) begin
                    keycode_r <= a2bus_if.data;
                    keypress_strobe_r <= 1'b1;
                end
            end else if (a2bus_if.data_in_strobe && (a2bus_if.addr == 16'hC010)) begin
                keycode_r[7] <= 1'b0;
            end
        end
    end

    assign a2mem_if.keycode = keycode_r;
    assign a2mem_if.keypress_strobe = keypress_strobe_r;

    logic aux_mem_r;

    always_comb begin
        aux_mem_r = 1'b0;
        if (a2bus_if.addr[15:9] == 7'b0000000 | a2bus_if.addr[15:14] == 2'b11)		// Page 00,01,C0-FF
            aux_mem_r = a2mem_if.ALTZP;
        else if (a2bus_if.addr[15:10] == 6'b000001)		// Page 04-07
            aux_mem_r = (a2mem_if.STORE80 & a2mem_if.PAGE2) | ((~a2mem_if.STORE80) & (a2mem_if.RAMWRT & !a2bus_if.rw_n));
        else if (a2bus_if.addr[15:13] == 3'b001)		// Page 20-3F
            aux_mem_r = (a2mem_if.STORE80 & a2mem_if.PAGE2 & a2mem_if.HIRES_MODE) | (((~a2mem_if.STORE80) | (~a2mem_if.HIRES_MODE)) & (a2mem_if.RAMWRT & !a2bus_if.rw_n));
        else
            aux_mem_r = (a2mem_if.RAMWRT & !a2bus_if.rw_n);
    end
    assign a2mem_if.aux_mem = aux_mem_r;

    // Original 16-bit address space
    //                1111 1100 0000 0000
    //                5432 1098 7654 3210
    // 16'h0400 = 16'b0000_0100_0000_0000
    // 16'h0BFF = 16'b0000_1011_1111_1111
    // 16'h2000 = 16'b0010_0000_0000_0000
    // 16'h5FFF = 16'b0101_1111_1111_1111
    // 16'h6000 = 16'b0110_0000_0000_0000
    // 16'9FFFF = 16'b1001_1111_1111_1111

    wire E1 = aux_mem_r || a2bus_if.m2b0;

    wire [31:0] write_word = {a2bus_if.data, a2bus_if.data, a2bus_if.data, a2bus_if.data};

    // Apple II bus address ranges
    wire bus_addr_0400_0BFF = a2bus_if.addr[15:10] inside {6'b000001, 3'b000010};
    wire bus_addr_2000_5FFF = a2bus_if.addr[15:13] inside {3'b001, 3'b010};
    wire bus_addr_6000_9FFF = a2bus_if.addr[15:13] inside {3'b011, 3'b100};
    wire bus_addr_2000_9FFF = bus_addr_2000_5FFF || bus_addr_6000_9FFF;

    wire [14:0] hires_write_offset = 15'({3'(a2bus_if.addr[15:13] - 1'b1), a2bus_if.addr[12:0]});

    wire [31:0] hires_data_aux;
    wire [31:0] hires_data_main;

    function automatic [31:0] interleave_mux(input hi, input [31:0] data_a, input [31:0] data_b);
        logic [31:0] result = 0;
        if (hi) result = {data_b[31:24], data_a[31:24], data_b[23:16], data_a[23:16]};
        else result = {data_b[15:8], data_a[15:8], data_b[7:0], data_a[7:0]};
        return result;
    endfunction

    wire [3:0] hires_byte_enable = 4'(1 << hires_write_offset[1:0]);

    wire [31:0] hires_data_aux_6000_9FFF;
    wire [31:0] hires_data_main_6000_9FFF;

    // Diagnostics: are the machine's SHR/aux writes reaching us at all?
    // aux_wr_cnt ticks on every captured aux-region write; m2b0_wr_cnt on
    // every captured write cycle with M2B0 asserted (IIgs bank-E1 style).
    reg [7:0] aux_wr_cnt_r, m2b0_wr_cnt_r;
    assign aux_wr_cnt_o  = aux_wr_cnt_r;
    assign m2b0_wr_cnt_o = m2b0_wr_cnt_r;
    wire aux_wr_seen_w =
        (write_enable_aux_2000_5FFF && (hires_byte_enable_aux_2000_5FFF != 4'b0)) ||
        (write_enable_aux_6000_9FFF && (hires_byte_enable_aux_6000_9FFF != 4'b0));
    always @(posedge a2bus_if.clk_logic) begin
        if (!a2bus_if.system_reset_n) begin
            aux_wr_cnt_r  <= 8'd0;
            m2b0_wr_cnt_r <= 8'd0;
        end else begin
            if (aux_wr_seen_w)
                aux_wr_cnt_r <= aux_wr_cnt_r + 8'd1;
            if (write_strobe && a2bus_if.m2b0)
                m2b0_wr_cnt_r <= m2b0_wr_cnt_r + 8'd1;
        end
    end

    // VGC read offset into the BSRAM aux banks (unused when VGC_IN_SDRAM)
    logic [11:0] hires_aux_read_offset;

    always_comb begin
        if (!VGC_IN_SDRAM && VGC_MEMORY && vgc_active_i) begin
            hires_aux_read_offset = vgc_address_i[12:1];
        end else begin
            hires_aux_read_offset = 12'b0;
        end
    end

    generate
    if (VGC_IN_SDRAM) begin : vgc_sdram_read
        // VGC bytes live pre-interleaved in SDRAM (see the write path below),
        // so a fetch is a single 32-bit read — no interleave_mux needed.
        //
        // VGC fetches share video_mem_if with apple_video_gen through a
        // latch-and-replay arbiter rather than an extra controller port —
        // an 8th port fails 108 MHz timing in the controller's priority/mux
        // cone. Sharing is safe: both clients pulse a read and capture data
        // exactly on their ready beat, and only one generator's output is
        // ever displayed (SHRG is fullscreen), so the hidden client's added
        // latency is harmless. VGC has priority: once SHR is visible, its
        // one-word lookahead must not wait behind the unused Apple renderer.
        reg vid_pend_r, vgc_pend_r;
        reg [20:0] vid_addr_r, vgc_addr_r;
        reg busy_r, owner_vgc_r, rd_r;
        reg [20:0] addr_r;

        wire vid_req_w = video_rd_i;
        // Never gate the request on vgc_active_i: it is raw SHRG_MODE and
        // falls combinationally on a $C029 write, while vgc_gen's FSM runs
        // on a frame-latched copy and keeps fetching until the next vsync.
        // A swallowed request leaves vgc_gen waiting on vgc_ready_i forever
        // (stale-framebuffer garbage until the next Apple reset). A request
        // once issued must always complete.
        wire vgc_req_w = vgc_rd_i;

        always @(posedge a2bus_if.clk_logic) begin
            if (!a2bus_if.system_reset_n) begin
                vid_pend_r  <= 1'b0;
                vgc_pend_r  <= 1'b0;
                busy_r      <= 1'b0;
                owner_vgc_r <= 1'b0;
                rd_r        <= 1'b0;
            end else begin
                // Each client has at most one outstanding request
                if (vid_req_w) begin
                    vid_pend_r <= 1'b1;
                    vid_addr_r <= {5'b0, video_bank_i, video_address_i[15:1]};
                end
                if (vgc_req_w) begin
                    vgc_pend_r <= 1'b1;
                    vgc_addr_r <=
                        ((VGC_DUAL_BANK && !vgc_bank_i) ?
                         VGC_MAIN_WORD_OFFSET : VGC_AUX_WORD_OFFSET) +
                        {8'b0, vgc_address_i};
                end

                if (busy_r) begin
                    if (video_mem_if.ready) begin
                        busy_r <= 1'b0;
                        rd_r   <= 1'b0;   // one dead cycle before the next grant
                    end
                end else if (rd_r) begin
                    rd_r <= 1'b0;         // (defensive; rd_r falls with busy_r)
                end else if (vgc_pend_r) begin
                    busy_r      <= 1'b1;
                    owner_vgc_r <= 1'b1;
                    rd_r        <= 1'b1;
                    addr_r      <= vgc_addr_r;
                    vgc_pend_r  <= vgc_req_w;
                end else if (vid_pend_r) begin
                    busy_r      <= 1'b1;
                    owner_vgc_r <= 1'b0;
                    rd_r        <= 1'b1;
                    addr_r      <= vid_addr_r;
                    vid_pend_r  <= vid_req_w;  // don't lose a same-cycle new pulse
                end
            end
        end

        assign video_mem_if.rd = rd_r;
        assign video_mem_if.wr = 1'b0;
        assign video_mem_if.addr = addr_r;
        assign video_mem_if.data = 32'b0;
        assign video_mem_if.byte_en = 4'b1111;
        assign video_mem_if.burst = 1'b0;
        assign video_mem_if.burst8 = 1'b0;

        assign video_data_o  = video_mem_if.q;
        assign video_ready_o = video_mem_if.ready && busy_r && !owner_vgc_r;

        assign vgc_data_o  = vgc_active_i ? video_mem_if.q : 32'b0;
        assign vgc_ready_o = video_mem_if.ready && busy_r && owner_vgc_r;
    end else begin : vgc_bsram_read
        // Both banks use the same pre-interleaved BSRAM layout. A bank mux is
        // therefore the only read-path difference between standard E1 SHR and
        // the progressive E0/E1 modes.
        wire [31:0] vgc_aux_data_w = interleave_mux(
            vgc_address_i[0], hires_data_aux, hires_data_aux_6000_9FFF);
        wire [31:0] vgc_main_data_w = interleave_mux(
            vgc_address_i[0], hires_data_main, hires_data_main_6000_9FFF);
        assign vgc_data_o = vgc_active_i ?
            ((VGC_DUAL_BANK && !vgc_bank_i) ? vgc_main_data_w : vgc_aux_data_w) :
            32'b0;

        // Ready = fixed 2-cycle sdpram32 read latency after the read strobe.
        // Not gated on vgc_active_i — see vgc_req_w above: a fetch issued
        // just as SHRG falls must still get its ready or vgc_gen wedges.
        reg vgc_rd_d1_r, vgc_rd_d2_r;
        always @(posedge a2bus_if.clk_logic) begin
            vgc_rd_d1_r <= vgc_rd_i;
            vgc_rd_d2_r <= vgc_rd_d1_r;
        end
        assign vgc_ready_o = vgc_rd_d2_r;

        // video gen reads pass straight through to SDRAM
        assign video_mem_if.rd = video_rd_i;
        assign video_mem_if.wr = 1'b0;
        assign video_mem_if.addr = {5'b0, video_bank_i, video_address_i[15:1]};
        assign video_mem_if.data = 32'b0;
        assign video_mem_if.byte_en = 4'b1111;
        assign video_mem_if.burst = 1'b0;
        assign video_mem_if.burst8 = 1'b0;

        assign video_data_o  = video_mem_if.q;
        assign video_ready_o = video_mem_if.ready;
    end
    endgenerate

    // Aux memory writes — still go to BSRAM for VGC reads

    logic write_enable_aux_2000_5FFF;
    logic write_enable_aux_6000_9FFF;
    logic [11:0] write_offset_aux_2000_5FFF;
    logic [11:0] write_offset_aux_6000_9FFF;
    logic [3:0] hires_byte_enable_aux_2000_5FFF;
    logic [3:0] hires_byte_enable_aux_6000_9FFF;

    logic write_enable_main_2000_5FFF;
    logic write_enable_main_6000_9FFF;
    logic [11:0] write_offset_main_2000_5FFF;
    logic [11:0] write_offset_main_6000_9FFF;
    logic [3:0] hires_byte_enable_main_2000_5FFF;
    logic [3:0] hires_byte_enable_main_6000_9FFF;

    // E1 is also an upload aperture for private VGC page 0 in dual-page
    // builds. Software can load both pages through E1 and never touch the
    // IIgs E0/00 slow-RAM alias. Direct E0 capture remains the reset default
    // for compatibility, but can be disabled while an E1-only display is
    // active so ordinary bank-00 program writes cannot corrupt page 0.
    wire redirect_e1_to_page0_w = VGC_DUAL_BANK && vgc_write_page0_i && E1;
    wire capture_aux_w =
        E1 && !redirect_e1_to_page0_w && !vgc_capture_disable_i;
    wire capture_main_w =
        !vgc_capture_disable_i &&
        (redirect_e1_to_page0_w || (!E1 && !vgc_aperture_only_i));

    always_comb begin
        write_enable_aux_2000_5FFF = 1'b0;
        write_offset_aux_2000_5FFF = 12'b0;
        hires_byte_enable_aux_2000_5FFF = 4'b0;

        write_enable_aux_6000_9FFF = 1'b0;
        write_offset_aux_6000_9FFF = 12'b0;
        hires_byte_enable_aux_6000_9FFF = 4'b0;

        if (VGC_MEMORY || VGC_IN_SDRAM) begin
            if (a2mem_if.LINEARIZE_MODE) begin
                write_enable_aux_2000_5FFF = write_strobe && bus_addr_2000_9FFF && capture_aux_w;
                write_offset_aux_2000_5FFF = hires_write_offset[14:3];
                hires_byte_enable_aux_2000_5FFF = hires_write_offset[0] ? 4'b0 : 4'(1 << hires_write_offset[2:1]);

                write_enable_aux_6000_9FFF = write_strobe && bus_addr_2000_9FFF && capture_aux_w;
                write_offset_aux_6000_9FFF = hires_write_offset[14:3];
                hires_byte_enable_aux_6000_9FFF = hires_write_offset[0] ? 4'(1 << hires_write_offset[2:1]) : 4'b0;

            end else begin
                if (bus_addr_2000_5FFF) begin
                    write_enable_aux_2000_5FFF = write_strobe && bus_addr_2000_5FFF && capture_aux_w;
                    write_offset_aux_2000_5FFF = hires_write_offset[13:2];
                    hires_byte_enable_aux_2000_5FFF = hires_byte_enable;
                end else if (bus_addr_6000_9FFF) begin
                    write_enable_aux_6000_9FFF = write_strobe && bus_addr_6000_9FFF && capture_aux_w;
                    write_offset_aux_6000_9FFF = hires_write_offset[13:2];
                    hires_byte_enable_aux_6000_9FFF = hires_byte_enable;
                end
            end
        end else begin
            // only write to the aux 2000-5FFF bank when VGC_MEMORY is not set
            write_enable_aux_2000_5FFF = write_strobe && bus_addr_2000_5FFF && capture_aux_w;
            write_offset_aux_2000_5FFF = hires_write_offset[13:2];
            hires_byte_enable_aux_2000_5FFF = hires_byte_enable;
        end
    end

    // Page 0 capture mirrors the proven page 1 layout. Legacy E0 writes and
    // redirected E1 upload writes use the same IIgs linearized mapping.
    always_comb begin
        write_enable_main_2000_5FFF = 1'b0;
        write_offset_main_2000_5FFF = 12'b0;
        hires_byte_enable_main_2000_5FFF = 4'b0;

        write_enable_main_6000_9FFF = 1'b0;
        write_offset_main_6000_9FFF = 12'b0;
        hires_byte_enable_main_6000_9FFF = 4'b0;

        if (VGC_DUAL_BANK) begin
            if (a2mem_if.LINEARIZE_MODE || vgc_main_linearize_i) begin
                write_enable_main_2000_5FFF = write_strobe && bus_addr_2000_9FFF && capture_main_w;
                write_offset_main_2000_5FFF = hires_write_offset[14:3];
                hires_byte_enable_main_2000_5FFF = hires_write_offset[0] ?
                    4'b0 : 4'(1 << hires_write_offset[2:1]);

                write_enable_main_6000_9FFF = write_strobe && bus_addr_2000_9FFF && capture_main_w;
                write_offset_main_6000_9FFF = hires_write_offset[14:3];
                hires_byte_enable_main_6000_9FFF = hires_write_offset[0] ?
                    4'(1 << hires_write_offset[2:1]) : 4'b0;
            end else begin
                if (bus_addr_2000_5FFF) begin
                    write_enable_main_2000_5FFF = write_strobe && capture_main_w;
                    write_offset_main_2000_5FFF = hires_write_offset[13:2];
                    hires_byte_enable_main_2000_5FFF = hires_byte_enable;
                end else if (bus_addr_6000_9FFF) begin
                    write_enable_main_6000_9FFF = write_strobe && capture_main_w;
                    write_offset_main_6000_9FFF = hires_write_offset[13:2];
                    hires_byte_enable_main_6000_9FFF = hires_byte_enable;
                end
            end
        end
    end

    generate
    if (VGC_IN_SDRAM) begin : no_aux_bsram
        // Aux storage lives in SDRAM — no BSRAM banks
        assign hires_data_aux = 32'b0;
        assign hires_data_aux_6000_9FFF = 32'b0;
    end else begin : aux_bsram
        sdpram32 #(
            .ADDR_WIDTH(12)
        ) hires_aux_2000_5FFF (
            .clk(a2bus_if.clk_logic),
            .write_addr(write_offset_aux_2000_5FFF),
            .write_data(write_word),
            .write_enable(write_enable_aux_2000_5FFF),
            .byte_enable(hires_byte_enable_aux_2000_5FFF),
            .read_addr(hires_aux_read_offset),
            .read_enable(vgc_rd_i),
            .read_data(hires_data_aux)
        );

        if (VGC_MEMORY) begin
            sdpram32 #(
                .ADDR_WIDTH(12)
            ) hires_aux_6000_9FFF (
                .clk(a2bus_if.clk_logic),
                .write_addr(write_offset_aux_6000_9FFF),
                .write_data(write_word),
                .write_enable(write_enable_aux_6000_9FFF),
                .byte_enable(hires_byte_enable_aux_6000_9FFF),
                .read_addr(hires_aux_read_offset),
                .read_enable(vgc_rd_i),
                .read_data(hires_data_aux_6000_9FFF)
            );
        end else begin
            assign hires_data_aux_6000_9FFF = 32'b0;
        end
    end
    endgenerate

    generate
    if (VGC_DUAL_BANK && !VGC_IN_SDRAM) begin : main_vgc_bsram
        sdpram32 #(
            .ADDR_WIDTH(12)
        ) hires_main_2000_5FFF (
            .clk(a2bus_if.clk_logic),
            .write_addr(write_offset_main_2000_5FFF),
            .write_data(write_word),
            .write_enable(write_enable_main_2000_5FFF),
            .byte_enable(hires_byte_enable_main_2000_5FFF),
            .read_addr(hires_aux_read_offset),
            .read_enable(vgc_rd_i),
            .read_data(hires_data_main)
        );

        sdpram32 #(
            .ADDR_WIDTH(12)
        ) hires_main_6000_9FFF (
            .clk(a2bus_if.clk_logic),
            .write_addr(write_offset_main_6000_9FFF),
            .write_data(write_word),
            .write_enable(write_enable_main_6000_9FFF),
            .byte_enable(hires_byte_enable_main_6000_9FFF),
            .read_addr(hires_aux_read_offset),
            .read_enable(vgc_rd_i),
            .read_data(hires_data_main_6000_9FFF)
        );
    end else begin : no_main_vgc_bsram
        assign hires_data_main = 32'b0;
        assign hires_data_main_6000_9FFF = 32'b0;
    end
    endgenerate

    // SDRAM write path — CPU writes text and hires to SDRAM

    // While SHR is on, an E1 write to $2000-$5FFF is SHR pixels and is kept
    // in the VGC copy alone: the second, flat copy is for the hi-res renderer,
    // and storing both takes the memory time the display needs when a program
    // scrolls.  Hi-res pages drawn behind an SHR picture are not captured.
    wire shr_only_w = VGC_IN_SDRAM && a2mem_if.SHRG_MODE && E1;
    wire write_en = !a2bus_if.rw_n &&
        a2bus_if.data_in_strobe &&
        (SHADOW_ALL_MEMORY || (bus_addr_2000_5FFF && !shr_only_w) ||
         bus_addr_0400_0BFF) &&
        !a2bus_if.m2sel_n;

    generate
    if (VGC_IN_SDRAM) begin : wr_seq
        // Derive one private-page write from the BSRAM-era enables. Exactly
        // one of aux/main can be selected for a CPU write: ordinary E1 writes
        // update page 1, E0/00 writes update page 0, and redirected E1 writes
        // update page 0. Each selection identifies one 16 KiB source half,
        // one word offset, and one byte lane.
        wire aux_half_w =
            write_enable_aux_6000_9FFF &&
            (hires_byte_enable_aux_6000_9FFF != 4'b0);
        wire aux_wr_w = aux_half_w ||
            (write_enable_aux_2000_5FFF &&
             (hires_byte_enable_aux_2000_5FFF != 4'b0));
        wire [11:0] aux_off_w = aux_half_w ?
            write_offset_aux_6000_9FFF :
            write_offset_aux_2000_5FFF;
        wire [3:0] aux_be1h_w = aux_half_w ?
            hires_byte_enable_aux_6000_9FFF :
            hires_byte_enable_aux_2000_5FFF;

        wire main_half_w =
            write_enable_main_6000_9FFF &&
            (hires_byte_enable_main_6000_9FFF != 4'b0);
        wire main_wr_w = VGC_DUAL_BANK && (main_half_w ||
            (write_enable_main_2000_5FFF &&
             (hires_byte_enable_main_2000_5FFF != 4'b0)));
        wire [11:0] main_off_w = main_half_w ?
            write_offset_main_6000_9FFF :
            write_offset_main_2000_5FFF;
        wire [3:0] main_be1h_w = main_half_w ?
            hires_byte_enable_main_6000_9FFF :
            hires_byte_enable_main_2000_5FFF;

        wire vgc_wr_w = aux_wr_w || main_wr_w;
        wire vgc_page_main_w = main_wr_w;
        wire vgc_half_w = main_wr_w ? main_half_w : aux_half_w;
        wire [11:0] vgc_off_w = main_wr_w ? main_off_w : aux_off_w;
        wire [3:0] vgc_be1h_w = main_wr_w ?
            main_be1h_w : aux_be1h_w;
        wire [1:0] vgc_lane_w =
            vgc_be1h_w[3] ? 2'd3 :
            vgc_be1h_w[2] ? 2'd2 :
            vgc_be1h_w[1] ? 2'd1 : 2'd0;

        // Pre-interleaved layout: source byte (half s, word o, lane l)
        // lands at SDRAM word {o, l[1]}, byte lane {l[0], s}. This is exactly
        // the word interleave_mux assembled from the two old BSRAM halves.
        wire [20:0] vgc_word_addr_w =
            (vgc_page_main_w ?
             VGC_MAIN_WORD_OFFSET : VGC_AUX_WORD_OFFSET) +
            {8'b0, vgc_off_w, vgc_lane_w[1]};
        wire [3:0] vgc_byte_en_w =
            4'(1'b1 << {vgc_lane_w[0], vgc_half_w});

        // A single bus write can need two SDRAM writes: the flat shadow copy
        // (for apple_video_gen) and the pre-interleaved VGC copy (for the
        // VGC). Jobs go through a small FIFO rather than a blocking
        // two-step: under port contention (MCU track streaming, and the
        // framebuffer ports outrank this one in the FB config) a pair of
        // ready-waits can exceed one bus-write period (~53 logic cycles),
        // and a blocking sequencer silently dropped the next CPU write —
        // seen on hardware as stable wrong pixels in loaded screens.
        // Depth 8 rides out worst-case bursts; jobs arrive at most 2 per
        // ~53 cycles and drain in ~15-30 each.
        localparam WQ_DEPTH = 16;  // power of two — sized for worst-case
                                   // framebuffer-burst stalls of the main
                                   // port; overflow drops are counted
        reg [20:0] wq_addr_r [WQ_DEPTH-1:0];
        reg [31:0] wq_data_r [WQ_DEPTH-1:0];
        reg [3:0]  wq_be_r   [WQ_DEPTH-1:0];
        reg [$clog2(WQ_DEPTH)-1:0] wq_wp_r, wq_rp_r;
        reg [$clog2(WQ_DEPTH):0]   wq_cnt_r;
        reg wr_r;
        reg [7:0] wq_drop_cnt_r;
        assign wq_drops_o = wq_drop_cnt_r;

        // Overflow guard: dropping is still corruption, but silent corruption
        // is worse. If a write needs both the flat shadow and VGC copy, prefer
        // the VGC copy when only one FIFO slot remains; that keeps visible
        // stock SHR intact under a worst-case burst.
        wire wq_room1_w = wq_cnt_r < ($clog2(WQ_DEPTH)+1)'(WQ_DEPTH);
        wire wq_room2_w = wq_cnt_r <= ($clog2(WQ_DEPTH)+1)'(WQ_DEPTH - 2);
        wire wq_both_w = write_en && vgc_wr_w;
        wire wq_push_main_w =
            write_en && (wq_both_w ? wq_room2_w : wq_room1_w);
        wire wq_push_vgc_w = vgc_wr_w && wq_room1_w;
        wire wq_drop_w =
            (write_en && !wq_push_main_w) ||
            (vgc_wr_w && !wq_push_vgc_w);

        // Power-up seed: the shadow text page is SDRAM noise until the ROM
        // clears $0400, and the reset-hold makes that flash prominent. Fill
        // words 0x0200-0x03FF (main+aux text page 1, all four byte lanes)
        // with 0xA0 spaces once, starting at the first Apple reset release.
        // 512 word writes drain in ~200us — well inside the first frame.
        // Runs once per power-up (device-reset domain), not on Apple resets.
        reg seed_done_r;
        reg [9:0] seed_idx_r;
        wire seed_push_w = !seed_done_r && a2bus_if.system_reset_n &&
                           !write_en && !vgc_wr_w && wq_room1_w;
        always @(posedge a2bus_if.clk_logic or negedge a2bus_if.device_reset_n) begin
            if (!a2bus_if.device_reset_n) begin
                seed_done_r <= 1'b0;
                seed_idx_r  <= 10'd0;
            end else if (seed_push_w) begin
                seed_idx_r <= seed_idx_r + 10'd1;
                if (seed_idx_r == 10'd511) seed_done_r <= 1'b1;
            end
        end

        wire [1:0] wq_push_n_w =
                               {1'b0, wq_push_main_w} +
                               {1'b0, wq_push_vgc_w}
                               + {1'b0, seed_push_w};
        wire wq_pop_w = wr_r && main_mem_if.ready;

        always @(posedge a2bus_if.clk_logic) begin
            if (!a2bus_if.system_reset_n) begin
                wq_wp_r  <= '0;
                wq_rp_r  <= '0;
                wq_cnt_r <= '0;
                wr_r     <= 1'b0;
                wq_drop_cnt_r <= 8'd0;
            end else begin
                // Enqueue this bus write's job(s). Both fit: the FIFO never
                // approaches full at bus write rates.
                if (wq_push_main_w) begin
                    wq_addr_r[wq_wp_r] <= {6'b0, a2bus_if.addr[15:1]};
                    wq_data_r[wq_wp_r] <= write_word;
                    wq_be_r[wq_wp_r]   <= 4'(1'b1 << {a2bus_if.addr[0], aux_mem_r || a2bus_if.m2b0});
                end
                if (wq_push_vgc_w) begin
                    wq_addr_r[
                        wq_wp_r +
                        ($clog2(WQ_DEPTH))'(wq_push_main_w)
                    ] <= vgc_word_addr_w;
                    wq_data_r[
                        wq_wp_r +
                        ($clog2(WQ_DEPTH))'(wq_push_main_w)
                    ] <= write_word;
                    wq_be_r[
                        wq_wp_r +
                        ($clog2(WQ_DEPTH))'(wq_push_main_w)
                    ] <= vgc_byte_en_w;
                end
                if (seed_push_w) begin  // mutually exclusive with bus writes
                    wq_addr_r[wq_wp_r] <= 21'h000200 + {11'b0, seed_idx_r};
                    wq_data_r[wq_wp_r] <= 32'hA0A0A0A0;
                    wq_be_r[wq_wp_r]   <= 4'b1111;
                end
                wq_wp_r  <= wq_wp_r + ($clog2(WQ_DEPTH))'(wq_push_n_w);
                wq_cnt_r <= wq_cnt_r + ($clog2(WQ_DEPTH)+1)'(wq_push_n_w)
                                     - ($clog2(WQ_DEPTH)+1)'(wq_pop_w);

                // Drain: hold wr high until ready, one dead cycle between
                // jobs so the controller's edge detector sees a fresh edge.
                if (wq_drop_w)
                    wq_drop_cnt_r <= wq_drop_cnt_r + 8'd1;

                if (wr_r) begin
                    if (main_mem_if.ready) begin
                        wr_r    <= 1'b0;
                        wq_rp_r <= wq_rp_r + 1'b1;
                    end
                end else if (wq_cnt_r != 0) begin
                    wr_r <= 1'b1;
                end
            end
        end

        assign main_mem_if.rd = 1'b0;
        assign main_mem_if.wr = wr_r;
        assign main_mem_if.addr = wq_addr_r[wq_rp_r];
        assign main_mem_if.data = wq_data_r[wq_rp_r];
        assign main_mem_if.byte_en = wq_be_r[wq_rp_r];
        assign main_mem_if.burst = 1'b0;
        assign main_mem_if.burst8 = 1'b0;
    end else begin : wr_comb
        // The framebuffer and shadow-read ports have higher SDRAM priority.
        // A one-cycle Apple write pulse can therefore arrive while this port
        // is busy and be lost. This is especially visible when ROM HOME emits
        // a continuous burst of text-page writes: the real IIgs screen clears,
        // but the HDMI shadow retains stale characters. Queue every shadow
        // write and hold the memory request until its completion pulse.
        localparam WQ_DEPTH = 16;
        localparam WQ_PTR_BITS = $clog2(WQ_DEPTH);
        reg [20:0] wq_addr_r [WQ_DEPTH-1:0];
        reg [31:0] wq_data_r [WQ_DEPTH-1:0];
        reg [3:0] wq_be_r [WQ_DEPTH-1:0];
        reg [WQ_PTR_BITS-1:0] wq_wp_r, wq_rp_r;
        reg [WQ_PTR_BITS:0] wq_cnt_r;
        reg wr_r;
        reg [7:0] wq_drop_cnt_r;

        wire wq_room_w = wq_cnt_r < (WQ_PTR_BITS+1)'(WQ_DEPTH);
        wire wq_push_w = write_en && wq_room_w;
        wire wq_pop_w = wr_r && main_mem_if.ready;

        always @(posedge a2bus_if.clk_logic) begin
            if (!a2bus_if.system_reset_n) begin
                wq_wp_r <= '0;
                wq_rp_r <= '0;
                wq_cnt_r <= '0;
                wr_r <= 1'b0;
                wq_drop_cnt_r <= 8'd0;
            end else begin
                if (wq_push_w) begin
                    wq_addr_r[wq_wp_r] <= {6'b0, a2bus_if.addr[15:1]};
                    wq_data_r[wq_wp_r] <= write_word;
                    wq_be_r[wq_wp_r] <=
                        4'(1'b1 << {a2bus_if.addr[0], aux_mem_r || a2bus_if.m2b0});
                    wq_wp_r <= wq_wp_r + 1'b1;
                end else if (write_en) begin
                    wq_drop_cnt_r <= wq_drop_cnt_r + 8'd1;
                end

                wq_cnt_r <= wq_cnt_r + (WQ_PTR_BITS+1)'(wq_push_w)
                                     - (WQ_PTR_BITS+1)'(wq_pop_w);

                if (wr_r) begin
                    if (main_mem_if.ready) begin
                        wr_r <= 1'b0;
                        wq_rp_r <= wq_rp_r + 1'b1;
                    end
                end else if (wq_cnt_r != 0) begin
                    wr_r <= 1'b1;
                end
            end
        end

        assign wq_drops_o = wq_drop_cnt_r;
        assign main_mem_if.rd = 1'b0;
        assign main_mem_if.wr = wr_r;
        assign main_mem_if.addr = wq_addr_r[wq_rp_r];
        assign main_mem_if.data = wq_data_r[wq_rp_r];
        assign main_mem_if.byte_en = wq_be_r[wq_rp_r];
        assign main_mem_if.burst = 1'b0;
        assign main_mem_if.burst8 = 1'b0;
    end
    endgenerate

endmodule
