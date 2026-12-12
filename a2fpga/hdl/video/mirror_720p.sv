// The IIgs's own screen on HDMI: 40 and 80-column text and Super Hi-Res,
// drawn at 1280x720 from the memory iigs_capture keeps.
//
// The picture follows the HDMI raster, not the IIgs's beam.  The 720 lines
// are 240 groups of 3, and a group is one line of the source: while one shows,
// the next is read from SDRAM and drawn, as finished pixels, into the other of
// two line buffers.  Every mode is 3 pixels down to a dot.  Across:
//
//   text, 40 columns   3 to a dot                  840x576
//   text, 80 columns   10 to a 7-dot cell          800x576
//   SHR                5 to 4 dots, or with        800x600
//                      sharp_i 1 to a dot          640x600
//
// The IIgs's picture is about 782x576 for text and 800x600 for SHR on square
// pixels.  In 80 columns dot d of a character is 2 pixels from 3d/2 on, so
// every upright is the same weight; it is the character's ink that is drawn
// so, whether the cell is inverse or not.  SHR's 5 pixels take 4 dots by area:
// 0, then 1/4 of 0 and 3/4 of 1, halves of 1 and 2, 3/4 of 2 and 1/4 of 3,
// then 3.  The rest of the picture, and lo-res and hi-res, show the border
// color.
//
// The modes are taken once a frame, in vertical blanking, so a frame is all
// one mode.  SHR's scan-line control bytes and palettes are read line by line.

module mirror_720p (
    input  logic        clk,            // 54 MHz
    input  logic        clk_pixel,      // 74.25 MHz
    input  logic        rst_n,
    input  logic        enable_i,       // low: start no new line
    input  logic        sharp_i,        // SHR at one pixel a dot

    a2mem_if.slave      a2mem_if,
    mem_port_if.client  mem_if,

    input  logic [10:0] hdmi_cx,
    input  logic [9:0]  hdmi_cy,
    output logic [7:0]  r_o,            // the pixel at hdmi_cx + 2
    output logic [7:0]  g_o,
    output logic [7:0]  b_o,
    output logic [7:0]  late_lines_o
);

    localparam logic [20:0] SHR_WORD_BASE = 21'h018000;
    localparam logic [20:0] SCB_WORDS     = 21'd8000;
    localparam logic [20:0] PALETTE_WORDS = 21'd8064;
    localparam logic [7:0]  SHR_TOP       = 8'd20;     // groups above SHR
    localparam logic [7:0]  TEXT_TOP      = 8'd24;     // and above text

    function automatic logic [11:0] apple_color(input logic [3:0] index);
        case (index)
            4'h0: return 12'h000;  4'h1: return 12'hd03;
            4'h2: return 12'h009;  4'h3: return 12'hd2d;
            4'h4: return 12'h072;  4'h5: return 12'h555;
            4'h6: return 12'h22f;  4'h7: return 12'h6af;
            4'h8: return 12'h850;  4'h9: return 12'hf60;
            4'ha: return 12'haaa;  4'hb: return 12'hf98;
            4'hc: return 12'h1d0;  4'hd: return 12'hff0;
            4'he: return 12'h4f9;  default: return 12'hfff;
        endcase
    endfunction

    // ------------------------------------------------------------------
    // Pixel clock: the group to draw next, changed in horizontal blanking.
    // Group n shows while next_px_r is n + 1; group 0 is asked for 3 lines
    // before the picture starts.

    logic [7:0] next_px_r;
    logic [1:0] sub_px_r;
    logic       ask_px_r;
    always_ff @(posedge clk_pixel or negedge rst_n) begin
        if (!rst_n) begin
            next_px_r <= 8'd255;
            sub_px_r  <= 2'd0;
            ask_px_r  <= 1'b0;
        end else if (hdmi_cx == 11'd1500) begin
            if (hdmi_cy == 10'd746) begin
                next_px_r <= 8'd0;
                sub_px_r  <= 2'd0;
                ask_px_r  <= !ask_px_r;
            end else if (sub_px_r == 2'd2) begin
                sub_px_r <= 2'd0;
                if (next_px_r != 8'd255) next_px_r <= next_px_r + 8'd1;
                if (next_px_r < 8'd239) ask_px_r <= !ask_px_r;
            end else begin
                sub_px_r <= sub_px_r + 2'd1;
            end
        end
    end

    // ------------------------------------------------------------------
    // 54 MHz: a request for a group, with next_px_r long settled.

    (* syn_preserve = 1 *) logic ask_s1_r, ask_s2_r;
    logic ask_seen_r;
    wire  ask_w = ask_s2_r != ask_seen_r;
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) {ask_s1_r, ask_s2_r, ask_seen_r} <= 3'b000;
        else        {ask_s1_r, ask_s2_r, ask_seen_r} <= {ask_px_r, ask_s1_r, ask_s2_r};
    end

    logic       text_r, mixed_r, page2_r, col80_r, altchar_r, shr_r, sharp_r, flash_r;
    logic [3:0] frame_r;
    logic [11:0] border_r;
    logic [7:0] group_r;
    logic       pending_r;      // a group is waiting to be drawn

    wire shr_line_w  = shr_r && group_r >= SHR_TOP && group_r < SHR_TOP + 8'd200;
    wire [7:0] shr_y_w = group_r - SHR_TOP;
    wire [7:0] text_y_w = group_r - TEXT_TOP;   // {row, dot row}
    wire text_line_w = !shr_r && group_r >= TEXT_TOP && group_r < TEXT_TOP + 8'd192 &&
                       (text_r || (mixed_r && text_y_w[7:3] >= 5'd20));

    typedef enum logic [2:0] {IDLE, START, READ, WAIT, COLORS, DRAW} state_t;
    state_t state_r;
    logic [5:1] draw_r;                 // pixels still on their way
    wire take_w = state_r == IDLE && pending_r && draw_r == '0;

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            text_r <= 1'b1;
            {mixed_r, page2_r, col80_r, altchar_r, shr_r, sharp_r, flash_r} <= 7'b0;
            frame_r <= 4'd0;
            border_r <= 12'h000;
            group_r <= 8'd0;
            pending_r <= 1'b0;
            late_lines_o <= 8'd0;
        end else begin
            if (take_w) pending_r <= 1'b0;
            if (ask_w) begin
                group_r <= next_px_r;
                pending_r <= enable_i;
                if (pending_r || state_r != IDLE) late_lines_o <= late_lines_o + 8'd1;
                if (next_px_r == 8'd0) begin
                    text_r <= a2mem_if.TEXT_MODE;
                    mixed_r <= a2mem_if.MIXED_MODE;
                    page2_r <= a2mem_if.PAGE2 && !a2mem_if.STORE80;
                    col80_r <= a2mem_if.COL80;
                    altchar_r <= a2mem_if.ALTCHAR;
                    shr_r <= a2mem_if.SHRG_MODE;
                    sharp_r <= sharp_i;
                    border_r <= apple_color(a2mem_if.BORDER_COLOR);
                    frame_r <= frame_r + 4'd1;
                    if (&frame_r) flash_r <= !flash_r;
                end
            end
        end
    end

    // ------------------------------------------------------------------
    // The reads: 8 words each, at a multiple of 8.  SHR takes the line's
    // control byte, its palette and its 40 words of pixels; text takes the 24
    // words that hold its row of 20, which starts 0 or 4 into the first.

    logic        shr_now_r, bank_r, wide_r, fill_r;
    logic [3:0]  palette_r;
    logic [7:0]  y_r;
    logic [2:0]  read_r, beat_r;
    logic [20:0] text_row_r;
    logic [2:0]  text_dot_row_r;
    wire  [20:0] text_row_w = (page2_r ? 21'h400 : 21'h200) +
                              {12'b0, text_y_w[5:3], 6'b0} +
                              {14'b0, text_y_w[7:6], 4'b0} + {16'b0, text_y_w[7:6], 2'b0};

    logic [20:0] read_addr_w;
    logic [5:0]  store_w;               // where the read's first word goes
    always_comb begin
        if (!shr_now_r) begin
            read_addr_w = {text_row_r[20:3], 3'b0} + {15'b0, read_r, 3'b0};
            store_w = {read_r, 3'b0};
        end else if (read_r == 3'd0) begin
            read_addr_w = SHR_WORD_BASE + SCB_WORDS + {15'b0, y_r[7:5], 3'b0};
            store_w = 6'd40;
        end else if (read_r == 3'd1) begin
            read_addr_w = SHR_WORD_BASE + PALETTE_WORDS + {14'b0, palette_r, 3'b0};
            store_w = 6'd48;
        end else begin
            read_addr_w = SHR_WORD_BASE + {8'b0, y_r, 5'b0} + {10'b0, y_r, 3'b0} +
                          {15'b0, read_r - 3'd2, 3'b0};
            store_w = {read_r - 3'd2, 3'b0};
        end
    end
    wire last_read_w = read_r == (shr_now_r ? 3'd6 : 3'd2);

    logic rd_r;
    logic [20:0] addr_r;
    assign mem_if.rd = rd_r;
    assign mem_if.addr = addr_r;
    assign mem_if.wr = 1'b0;
    assign mem_if.data = 32'b0;
    assign mem_if.byte_en = 4'b1111;
    assign mem_if.burst = 1'b0;
    assign mem_if.burst8 = 1'b1;

    logic [31:0] words_r [0:63];
    logic [31:0] word_r;
    logic [5:0]  word_addr_w;
    always_ff @(posedge clk) begin
        if (mem_if.ready) words_r[store_w + {3'b0, beat_r}] <= mem_if.q;
        word_r <= words_r[word_addr_w];
    end

    // The pixel, or the color, on its way; and where it comes from: pixel
    // part_r of character cell_r, or part_r of the 5 from 4 dots, next dot dot_r.
    logic [9:0] x_r;
    logic [6:0] cell_r;
    logic [4:0] part_r;
    logic [9:0] dot_r;
    wire  shape_w = shr_now_r && !sharp_r;
    wire  [9:0] last_x_w = shr_now_r && sharp_r ? 10'd639 :
                           shr_now_r || col80_r ? 10'd799 : 10'd839;
    wire  last_part_w = part_r == (shr_now_r ? 5'd4 : col80_r ? 5'd9 : 5'd20);
    wire  take_dot_w = !(shape_w && part_r == 5'd4);

    typedef enum logic [1:0] {BLANK, LEFT220, LEFT240, LEFT320} place_t;
    place_t place_r [0:1];              // per line buffer: where it shows

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state_r <= IDLE;
            rd_r <= 1'b0;
            addr_r <= 21'd0;
            {shr_now_r, bank_r, wide_r, fill_r} <= 4'b0;
            palette_r <= 4'd0;
            y_r <= 8'd0;
            read_r <= 3'd0;
            beat_r <= 3'd0;
            text_row_r <= 21'd0;
            text_dot_row_r <= 3'd0;
            x_r <= 10'd0;
            cell_r <= 7'd0;
            part_r <= 5'd0;
            dot_r <= 10'd0;
            place_r[0] <= BLANK;
            place_r[1] <= BLANK;
        end else begin
            rd_r <= 1'b0;
            case (state_r)
                IDLE: if (take_w) begin
                    bank_r <= group_r[0];
                    shr_now_r <= shr_line_w;
                    y_r <= shr_y_w;
                    text_row_r <= text_row_w;
                    text_dot_row_r <= text_y_w[2:0];
                    read_r <= 3'd0;
                    place_r[group_r[0]] <=
                        shr_line_w ? (sharp_r ? LEFT320 : LEFT240) :
                        text_line_w ? (col80_r ? LEFT240 : LEFT220) : BLANK;
                    if (shr_line_w || text_line_w) state_r <= START;
                end
                START: begin
                    addr_r <= read_addr_w;
                    beat_r <= 3'd0;
                    state_r <= READ;
                end
                READ: begin
                    rd_r <= 1'b1;
                    state_r <= WAIT;
                end
                WAIT: if (mem_if.ready) begin
                    beat_r <= beat_r + 3'd1;
                    if (shr_now_r && read_r == 3'd0 && beat_r == y_r[4:2]) begin
                        wide_r <= mem_if.q[{y_r[1:0], 3'd7}];
                        fill_r <= mem_if.q[{y_r[1:0], 3'd5}] && !mem_if.q[{y_r[1:0], 3'd7}];
                        palette_r <= mem_if.q[{y_r[1:0], 3'd0} +: 4];
                    end
                    if (beat_r == 3'd7) begin
                        read_r <= read_r + 3'd1;
                        x_r <= 10'd0;
                        state_r <= last_read_w ? COLORS : START;
                    end
                end
                COLORS: begin
                    x_r <= x_r + 10'd1;
                    if (x_r == 10'd15) begin
                        x_r <= 10'd0;
                        cell_r <= 7'd0;
                        part_r <= 5'd0;
                        dot_r <= 10'd0;
                        state_r <= DRAW;
                    end
                end
                DRAW: begin
                    x_r <= x_r + 10'd1;
                    part_r <= last_part_w ? 5'd0 : part_r + 5'd1;
                    if (last_part_w) cell_r <= cell_r + 7'd1;
                    if (take_dot_w) dot_r <= dot_r + 10'd1;
                    if (x_r == last_x_w) state_r <= IDLE;
                end
                default: state_r <= IDLE;
            endcase
        end
    end

    // A word of text is two columns: main and auxiliary bytes of the even one,
    // then of the odd one.
    wire [5:0] column_w = col80_r ? cell_r[6:1] : cell_r[5:0];
    always_comb begin
        if (state_r == COLORS) word_addr_w = {3'b110, x_r[3:1]};
        else if (shr_now_r)    word_addr_w = dot_r[9:4];
        else                   word_addr_w = {1'b0, column_w[5:1]} + {3'b0, text_row_r[2:0]};
    end

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) draw_r <= '0;
        else        draw_r <= {draw_r[4:1], state_r == DRAW};
    end

    // Stage 1: the word is here.
    logic       color1_r, take1_r;
    logic [9:0] x1_r, dot1_r;
    logic [1:0] lane1_r;
    logic [4:0] part1_r;
    always_ff @(posedge clk or negedge rst_n)
        if (!rst_n) color1_r <= 1'b0; else color1_r <= state_r == COLORS;
    always_ff @(posedge clk) begin
        x1_r    <= x_r;
        dot1_r  <= dot_r;
        take1_r <= take_dot_w;
        part1_r <= part_r;
        lane1_r <= {column_w[0], col80_r && !cell_r[0]};
    end

    wire [7:0] code_w  = word_r[{lane1_r, 3'd0} +: 8];
    wire       flash_w = code_w[6] && flash_r && !altchar_r;    // codes $40-$7F
    wire       mouse_w = altchar_r && code_w[7:5] == 3'b010;

    wire [7:0] byte_w = word_r[{dot1_r[3:2], 3'd0} +: 8];
    logic [3:0] shr_w;
    always_comb begin
        if (wide_r)
            case (dot1_r[1:0])
                2'd0: shr_w = {2'b10, byte_w[7:6]};
                2'd1: shr_w = {2'b11, byte_w[5:4]};
                2'd2: shr_w = {2'b00, byte_w[3:2]};
                2'd3: shr_w = {2'b01, byte_w[1:0]};
            endcase
        else shr_w = dot1_r[1] ? byte_w[3:0] : byte_w[7:4];
    end

    // Stage 2: the character's dots, from the set in video.hex (active low,
    // the leftmost dot in bit 0).
    logic [7:0] glyphs [0:4095];
    initial $readmemh("video.hex", glyphs, 0);
    logic [7:0] glyph_r;
    always_ff @(posedge clk)
        glyph_r <= glyphs[{1'b0, code_w[7] | flash_w, code_w[6] & (altchar_r | code_w[7]),
                           code_w[5:0], text_dot_row_r}];

    logic       inverse2_r, take2_r, first2_r;
    logic [9:0] x2_r;
    logic [4:0] part2_r;
    logic [3:0] shr2_r;
    always_ff @(posedge clk) begin
        x2_r       <= x1_r;
        part2_r    <= part1_r;
        take2_r    <= take1_r;
        first2_r   <= dot1_r == 10'd0;
        shr2_r     <= shr_w;
        inverse2_r <= !code_w[7] && !flash_w && !mouse_w;
    end
    wire [6:0] ink_w = ~glyph_r[6:0] ^ {7{inverse2_r}};
    logic      lit_w;
    always_comb begin
        if (col80_r)
            case (part2_r[3:0])
                4'd0:    lit_w = ink_w[0];
                4'd1:    lit_w = ink_w[0] | ink_w[1];
                4'd2:    lit_w = ink_w[1];
                4'd3:    lit_w = ink_w[2];
                4'd4:    lit_w = ink_w[2] | ink_w[3];
                4'd5:    lit_w = ink_w[3];
                4'd6:    lit_w = ink_w[4];
                4'd7:    lit_w = ink_w[4] | ink_w[5];
                4'd8:    lit_w = ink_w[5];
                default: lit_w = ink_w[6];
            endcase
        else
            case (part2_r)
                5'd0,  5'd1,  5'd2:  lit_w = ink_w[0];
                5'd3,  5'd4,  5'd5:  lit_w = ink_w[1];
                5'd6,  5'd7,  5'd8:  lit_w = ink_w[2];
                5'd9,  5'd10, 5'd11: lit_w = ink_w[3];
                5'd12, 5'd13, 5'd14: lit_w = ink_w[4];
                5'd15, 5'd16, 5'd17: lit_w = ink_w[5];
                default:             lit_w = ink_w[6];
            endcase
        lit_w = lit_w ^ inverse2_r;
    end

    // Stage 3: the color numbers of the newest dot and the one before it, with
    // SHR's fill mode, and the older one's share of the pixel in quarters.
    logic [9:0] x3_r;
    logic [3:0] dot3_r, before3_r;
    logic [1:0] share3_r;
    always_ff @(posedge clk) begin
        x3_r     <= x2_r;
        share3_r <= shape_w && !part2_r[2] ? part2_r[1:0] : 2'd0;
        if (!shr_now_r) begin
            dot3_r <= {3'b0, lit_w};
        end else if (take2_r && draw_r[2]) begin
            before3_r <= dot3_r;
            if (!(fill_r && shr2_r == 4'd0 && !first2_r)) dot3_r <= shr2_r;
        end
    end

    // Stage 4: the colors.
    (* syn_ramstyle = "distributed_ram" *) logic [11:0] colors [0:15];
    wire [11:0] color_w =
        shr_now_r ? (x1_r[0] ? word_r[27:16] : word_r[11:0]) :
        apple_color(x1_r[0] ? a2mem_if.TEXT_COLOR : a2mem_if.BACKGROUND_COLOR);
    always_ff @(posedge clk) if (color1_r) colors[x1_r[3:0]] <= color_w;

    logic [9:0]  x4_r;
    logic [11:0] dot4_r, before4_r;
    logic [1:0]  share4_r;
    always_ff @(posedge clk) begin
        x4_r      <= x3_r;
        share4_r  <= share3_r;
        dot4_r    <= colors[dot3_r];
        before4_r <= colors[before3_r];
    end

    // Stage 5: the pixel, each color 0 to 60, into the line buffer.
    function automatic logic [5:0] mix(input logic [3:0] dot, input logic [3:0] prior, input logic [1:0] share);
        case (share)
            2'd0: return {dot, 2'b0};
            2'd1: return {1'b0, dot, 1'b0} + {2'b0, dot} + {2'b0, prior};
            2'd2: return {1'b0, dot, 1'b0} + {1'b0, prior, 1'b0};
            2'd3: return {2'b0, dot} + {1'b0, prior, 1'b0} + {2'b0, prior};
        endcase
    endfunction

    logic [9:0]  x5_r;
    logic [17:0] pixel_r;
    always_ff @(posedge clk) begin
        x5_r    <= x4_r;
        pixel_r <= {mix(dot4_r[11:8], before4_r[11:8], share4_r),
                    mix(dot4_r[7:4],  before4_r[7:4],  share4_r),
                    mix(dot4_r[3:0],  before4_r[3:0],  share4_r)};
    end

    logic [17:0] pixels [0:2047];
    always_ff @(posedge clk) if (draw_r[5]) pixels[{bank_r, x5_r}] <= pixel_r;

    // ------------------------------------------------------------------
    // Pixel clock: four registers from hdmi_cx to the color.

    wire         show_w = !next_px_r[0];    // the group before the next
    logic [10:0] x_px_r;
    logic [9:0]  at_px_r;
    logic        in_px_r, in2_px_r;
    logic [17:0] pixel_px_r;
    logic [10:0] left_w;
    always_comb
        case (place_r[show_w])
            LEFT220: left_w = 11'd220;
            LEFT320: left_w = 11'd320;
            default: left_w = 11'd240;
        endcase

    // 0-60 to 0-255: 17/4, so a color alone comes out as its digit twice.
    function automatic logic [7:0] level(input logic [5:0] v);
        logic [9:0] times17;
        times17 = {v, 4'b0} + {4'b0, v};
        return times17[9:2];
    endfunction

    always_ff @(posedge clk_pixel) begin
        x_px_r     <= hdmi_cx >= 11'd1644 ? hdmi_cx - 11'd1644 : hdmi_cx + 11'd6;
        at_px_r    <= 10'(x_px_r - left_w);
        in_px_r    <= place_r[show_w] != BLANK &&
                      x_px_r >= left_w && x_px_r < 11'd1280 - left_w;
        pixel_px_r <= pixels[{show_w, at_px_r}];
        in2_px_r   <= in_px_r;
        r_o <= in2_px_r ? level(pixel_px_r[17:12]) : {2{border_r[11:8]}};
        g_o <= in2_px_r ? level(pixel_px_r[11:6])  : {2{border_r[7:4]}};
        b_o <= in2_px_r ? level(pixel_px_r[5:0])   : {2{border_r[3:0]}};
    end

endmodule
