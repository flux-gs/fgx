// What the IIgs's screen shows, kept in the card's SDRAM, and the soft
// switches that say how to show it.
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
// The card sees every write to banks $E0 and $E1, and to $00 and $01 where
// they are shadowed.  Two areas are kept, as 32-bit word addresses:
//
// $00000-$07FFF, the flat area: $0400-$0BFF (text) of both banks and
// $2000-$5FFF (hi-res) of the main bank.  A word is addr[15:1]; its byte lane
// is {addr[0], aux}, so a word of text holds two neighboring columns of both
// banks.
//
// $18000-$19FFF, the SHR page: bank $E1 $2000-$9FFF, four bytes a word in
// the order the screen shows them.  With $C029 bits 7 and 6 off, the memory
// is not linear: $2000-$5FFF are the even bytes and $6000-$9FFF the odd.  The
// auxiliary half of double hi-res is therefore the even bytes here.
//
// Every bus write makes at most one memory write, so a program that scrolls
// takes no more memory time than the bus can ask for.

module iigs_capture (
    a2bus_if.slave a2bus_if,
    a2mem_if.master a2mem_if,
    mem_port_if.client mem_if,

    output logic [7:0] dropped_o            // writes lost to a full queue
);

    localparam logic [20:0] SHR_WORD_BASE = 21'h018000;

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

    // ------------------------------------------------------------------
    // Bus write -> queue entry.

    wire in_text_w   = a2bus_if.addr[15:10] inside {6'b000001, 6'b000010};
    wire in_hires_w  = a2bus_if.addr[15:13] inside {3'b001, 3'b010};
    wire in_shr_w    = a2bus_if.addr[15:13] inside {3'b001, 3'b010, 3'b011, 3'b100};
    wire aux_w       = aux_mem_r || a2bus_if.m2b0;

    logic        flat_r, shr_r;
    logic [15:0] addr_r;
    logic [7:0]  data_r;
    logic        aux_r, linear_r;

    always_ff @(posedge a2bus_if.clk_logic) begin
        flat_r <= a2bus_if.system_reset_n && write_strobe && !a2bus_if.m2sel_n &&
                  (in_text_w || (in_hires_w && !aux_w));
        shr_r  <= a2bus_if.system_reset_n && write_strobe &&
                  in_shr_w && aux_w;
        if (write_strobe) begin
            addr_r   <= a2bus_if.addr;
            data_r   <= a2bus_if.data;
            aux_r    <= aux_w;
            linear_r <= a2mem_if.LINEARIZE_MODE;
        end
    end

    // $2000-$9FFF -> 0-$7FFF, then to display order.
    wire [14:0] shr_offset_w = addr_r[14:0] - 15'h2000;
    wire [14:0] shr_byte_w = linear_r ? shr_offset_w :
                             {shr_offset_w[13:0], shr_offset_w[14]};

    // The text page is noise until the ROM clears it: fill page 1 of both
    // banks with spaces once, at the first release of reset after power-up.
    // It takes at most half the queue, so the bus's own writes still fit.
    logic       seed_done_r;
    logic [8:0] seed_r;

    logic [4:0]  count_r;               // entries in the queue below
    wire         room_w = !count_r[4];
    logic        push_w;
    logic [20:0] push_addr_w;
    logic [3:0]  push_be_w;
    logic [7:0]  push_data_w;
    always_comb begin
        push_w      = 1'b1;
        push_addr_w = {6'b0, addr_r[15:1]};
        push_be_w   = 4'(4'b1 << {addr_r[0], aux_r});
        push_data_w = data_r;
        if (shr_r) begin
            push_addr_w = SHR_WORD_BASE + {8'b0, shr_byte_w[14:2]};
            push_be_w   = 4'(4'b1 << shr_byte_w[1:0]);
        end else if (!flat_r) begin
            push_w      = !seed_done_r && !count_r[4] && !count_r[3];
            push_addr_w = {12'h001, seed_r};       // $0200-$03FF
            push_be_w   = 4'b1111;
            push_data_w = 8'hA0;
        end
    end

    always_ff @(posedge a2bus_if.clk_logic or negedge a2bus_if.device_reset_n) begin
        if (!a2bus_if.device_reset_n) begin
            seed_done_r <= 1'b0;
            seed_r      <= 9'd0;
        end else if (a2bus_if.system_reset_n && !flat_r && !shr_r && push_w) begin
            seed_r <= seed_r + 9'd1;
            if (&seed_r) seed_done_r <= 1'b1;
        end
    end

    // ------------------------------------------------------------------
    // The queue, and its requests: wr stays high until ready, then drops for
    // a clock, because the memory port takes a request on its rising edge.

    logic [32:0] queue_r [0:15];
    logic [3:0]  in_r, out_r;
    logic        wr_r;
    wire         pop_w = wr_r && mem_if.ready;
    wire [32:0]  head_w = queue_r[out_r];

    always_ff @(posedge a2bus_if.clk_logic)
        if (push_w && room_w) queue_r[in_r] <= {push_addr_w, push_be_w, push_data_w};

    always_ff @(posedge a2bus_if.clk_logic) begin
        if (!a2bus_if.system_reset_n) begin
            in_r      <= 4'd0;
            out_r     <= 4'd0;
            count_r   <= 5'd0;
            wr_r      <= 1'b0;
            dropped_o <= 8'd0;
        end else begin
            if (push_w && room_w) in_r <= in_r + 4'd1;
            if (push_w && !room_w) dropped_o <= dropped_o + 8'd1;
            if (pop_w) out_r <= out_r + 4'd1;
            count_r <= count_r + 5'(push_w && room_w) - 5'(pop_w);
            wr_r    <= wr_r ? !mem_if.ready : count_r != 5'd0;
        end
    end

    assign mem_if.rd      = 1'b0;
    assign mem_if.wr      = wr_r;
    assign mem_if.addr    = head_w[32:12];
    assign mem_if.data    = {4{head_w[7:0]}};
    assign mem_if.byte_en = head_w[11:8];
    assign mem_if.burst   = 1'b0;
    assign mem_if.burst8  = 1'b0;

endmodule
