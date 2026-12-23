// The card's picture layers: a bitmap, tile layers and 256 sprites, as
// 8-bit palette indices.
//
// A line is painted back to front into one line buffer while the other shows:
//
//   bitmap      the 640x360 page, or the 1280x720 page
//   layer B     16x16 tiles from a 64x64 map, scrolled
//   sprites     those marked to go behind layer A
//   layer A     a second map of the same tiles
//   sprites     the rest; of two that meet, the lower number is in front
//
// With cells_i the layers are instead made of 24x28 cells, there is a third,
// layer C, in front of A with sprites that go behind it, sprites can go behind B
// too, and layers and sprites show only inside a window.  A layer's map is then
// 1,024 rows of 16 cells, so a whole level is on the card and a scroll is only
// where the window starts: its first cell, and the pixel of that cell.
//
// A sprite's mode says what its pixels do to what is already there: cover it,
// darken it (a shadow), average with it, or cover it in another hue.  Indices
// are taken as 16 hues of 16 shades, hue in the high nibble.  Painting back to
// front, what is already there is what lies under the sprite.
//
// Index 0 in a tile is see-through; where nothing is painted the line holds 0.
// All but the 1280x720 page are 640x360, shown twice as large, so a line has
// 2,400 clocks; the 1280x720 page has 1,200, and is shown alone.
//
// Pixels come from the SDRAM 8 words at a time on two ports turn about, two
// reads ahead of the painter on each.  The painter puts down four pixels a
// clock at any x: the line buffer is four RAMs, one to a column of four.
//
// Everything that changes the picture is taken during vertical blanking, the
// sprite table by a copy, so a frame is never half of two.

module card_layers #(
    // Absolute word addresses.
    parameter logic [20:0] PAGE0_BASE  = 21'h1A0000,   // 640x360
    parameter logic [20:0] PAGE1_BASE  = 21'h1B0000,
    parameter logic [20:0] WIDE0_BASE  = 21'h040000,   // 1280x720
    parameter logic [20:0] WIDE1_BASE  = 21'h080000,
    parameter logic [20:0] TILE_BASE   = 21'h0C0000,   // 2,048 of 64 words
    parameter logic [20:0] TILE2_BASE  = 21'h140000,   // tiles 2,048 to 4,095, for sprites
    parameter logic [20:0] MAP_A_BASE  = 21'h0E0000,   // 64 rows of 32 words
    parameter logic [20:0] MAP_B_BASE  = 21'h0E0800,
    parameter logic [20:0] CELL_MAP_BASE = 21'h0E2000, // B, A, C: 1,024 rows of 8 words
    parameter logic [20:0] CELL_BASE   = 21'h100000    // 1,024 of 256 words, 8 a row
) (
    input  logic        clk,            // 54 MHz
    input  logic        clk_pixel,      // 74.25 MHz
    input  logic        rst_n,

    input  logic        enable_i,       // low: start no new line
    input  logic        wide_i,         // the 1280x720 page
    input  logic        page_i,
    input  logic [4:0]  layers_i,       // bitmap, B, A, sprites, C
    input  logic [9:0]  a_x_i, a_y_i, b_x_i, b_y_i,
    input  logic        cells_i,        // 24x28 cells and the window
    input  logic        a_average_i,    // layer A's cells average, as a sprite can
    input  logic [39:0] window_i,       // bottom, top, right, left; ends excluded
    input  logic [71:0] cell_at_i,      // C, A, B: pixel down, row, column, pixel across

    // The sprite table, 8 bytes a sprite: x and y (16 bits each, signed); tile
    // low; tile bits 10:8, behind C (3), behind A (4), behind B (both), flip
    // down (5), flip across (6), show (7); width and height in tiles less one, 2
    // bits each, tile bit 11 (4); the mode (1:0: 0 cover, 1 shadow, 2 average, 3
    // recolour), what recolouring adds to the shade (3: 8, 2: 1; ORed in) and
    // its hue (7:4).
    input  logic        sprite_we_i,
    input  logic [10:0] sprite_addr_i,
    input  logic [7:0]  sprite_data_i,
    input  logic        sprite_commit_i,

    mem_port_if.client  read0_if,
    mem_port_if.client  read1_if,

    input  logic [10:0] hdmi_cx,
    input  logic [9:0]  hdmi_cy,
    output logic [7:0]  index_o,        // the pixel at hdmi_cx + 7
    output logic [7:0]  late_lines_o,
    output logic        idle_o
);

    // ------------------------------------------------------------------
    // Pixel clock: in the blanking after each line, ask for another.

    logic [9:0] line_px_r;
    logic       ask_px_r;
    always_ff @(posedge clk_pixel or negedge rst_n) begin
        if (!rst_n) begin
            line_px_r <= 10'd0;
            ask_px_r  <= 1'b0;
        end else if (hdmi_cx == 11'd1500) begin
            line_px_r <= hdmi_cy;
            ask_px_r  <= !ask_px_r;
        end
    end

    (* syn_preserve = 1 *) logic ask_s1_r, ask_s2_r;
    logic ask_seen_r, ask_r;
    logic [9:0] line_r;                 // the line that has just been shown
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            {ask_s1_r, ask_s2_r, ask_seen_r, ask_r} <= 4'b0;
            line_r <= 10'd0;
        end else begin
            {ask_s1_r, ask_s2_r, ask_seen_r} <= {ask_px_r, ask_s1_r, ask_s2_r};
            ask_r <= ask_s2_r != ask_seen_r;
            if (ask_s2_r != ask_seen_r) line_r <= line_px_r;
        end
    end

    // ------------------------------------------------------------------
    // What the frame shows.

    logic        wide_r, page_r;
    logic [4:0]  layers_r;
    logic        cells_r, a_average_r;
    logic [9:0]  left_edge_r, right_edge_r, top_r, bottom_r;
    logic [23:0] cell_at_r [0:2];
    logic [9:0]  a_x_r, a_y_r, b_x_r, b_y_r;
    wire         frame_w = ask_r && line_r == 10'd738;
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            {wide_r, page_r, layers_r} <= 7'b0;
            {cells_r, a_average_r} <= 2'b0;
            {bottom_r, top_r, right_edge_r, left_edge_r} <= 40'b0;
            for (int n = 0; n < 3; n++) cell_at_r[n] <= 24'b0;
            {a_x_r, a_y_r, b_x_r, b_y_r} <= 40'b0;
        end else if (frame_w) begin
            wide_r   <= wide_i;
            page_r   <= page_i;
            layers_r <= wide_i ? 5'b00001 : layers_i;
            cells_r  <= cells_i && !wide_i;
            a_average_r <= a_average_i;
            {bottom_r, top_r, right_edge_r, left_edge_r} <= window_i;
            for (int n = 0; n < 3; n++) cell_at_r[n] <= cell_at_i[24*n +: 24];
            {a_x_r, a_y_r, b_x_r, b_y_r} <= {a_x_i, a_y_i, b_x_i, b_y_i};
        end
    end

    // After line c a 1280x720 row is started for line c + 2, a 640x360 row
    // after every odd line, for lines c + 3 and c + 4.
    logic       start_r;
    logic [9:0] row_r;
    wire  [9:0] next_wide_w = line_r >= 10'd748 ? line_r - 10'd748 : line_r + 10'd2;
    wire  [9:0] after3_w = line_r >= 10'd747 ? line_r - 10'd747 : line_r + 10'd3;
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            start_r <= 1'b0;
            row_r   <= 10'd0;
        end else begin
            start_r <= 1'b0;
            if (ask_r && enable_i) begin
                if (wide_r) begin
                    start_r <= next_wide_w < 10'd720;
                    row_r   <= next_wide_w;
                end else if (line_r[0]) begin
                    start_r <= after3_w < 10'd720;
                    row_r   <= {1'b0, after3_w[9:1]};
                end
            end
        end
    end

    // ------------------------------------------------------------------
    // The sprite table: one the program writes, one the frame uses.

    logic [7:0] table_w0 [0:511], table_w1 [0:511], table_w2 [0:511], table_w3 [0:511];
    logic [31:0] table_q_r, live_q_r;
    logic [31:0] live [0:511];
    logic        commit_r, copy_r, copy_we_r;
    logic [8:0]  copy_addr_r, copy_to_r, live_addr_w;
    always_ff @(posedge clk) begin
        if (sprite_we_i && sprite_addr_i[1:0] == 2'd0) table_w0[sprite_addr_i[10:2]] <= sprite_data_i;
        if (sprite_we_i && sprite_addr_i[1:0] == 2'd1) table_w1[sprite_addr_i[10:2]] <= sprite_data_i;
        if (sprite_we_i && sprite_addr_i[1:0] == 2'd2) table_w2[sprite_addr_i[10:2]] <= sprite_data_i;
        if (sprite_we_i && sprite_addr_i[1:0] == 2'd3) table_w3[sprite_addr_i[10:2]] <= sprite_data_i;
        table_q_r <= {table_w3[copy_addr_r], table_w2[copy_addr_r],
                      table_w1[copy_addr_r], table_w0[copy_addr_r]};
        if (copy_we_r) live[copy_to_r] <= table_q_r;
        live_q_r <= live[live_addr_w];
    end
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            {commit_r, copy_r, copy_we_r} <= 3'b0;
            copy_addr_r <= 9'd0;
            copy_to_r   <= 9'd0;
        end else begin
            copy_we_r <= copy_r;
            copy_to_r <= copy_addr_r;
            if (sprite_commit_i) commit_r <= 1'b1;
            if (copy_r) begin
                copy_addr_r <= copy_addr_r + 9'd1;
                if (&copy_addr_r) copy_r <= 1'b0;
            end else if (frame_w && commit_r) begin
                commit_r <= sprite_commit_i;
                copy_r   <= 1'b1;
                copy_addr_r <= 9'd0;
            end
        end
    end

    // Which sprites cross a row, found while the row before it is painted.  An
    // entry of the list is one tile's row: 64 to a line, the lowest-numbered
    // sprites first.
    typedef enum logic [1:0] {M_COVER, M_SHADOW, M_AVERAGE, M_RECOLOUR} mode_t;
    typedef enum logic [1:0] {BEHIND_A, BEHIND_C, FRONT, BEHIND_B} depth_t;
    typedef struct packed {
        logic [3:0]  hue;
        logic [1:0]  bright;
        mode_t       mode;
        depth_t      depth;
        logic        flip;
        logic [11:0] tile;
        logic [3:0]  row;
        logic [10:0] x;                 // signed
    } strip_t;

    typedef enum logic [2:0] {S_IDLE, S_ADDR, S_PLACE, S_SHAPE, S_TEST, S_STRIPS} scan_t;
    scan_t       scan_r;
    logic [9:0]  scan_row_r;
    logic [7:0]  sprite_r;
    logic [31:0] place_r, shape_r;
    logic [1:0]  strip_r;
    logic [6:0]  count_r [0:1];         // strips found, for even and odd rows
    logic [2:0]  behind_r [0:1];        // are any behind A, behind C, behind B?
    logic signed [16:0] down_r;         // the row less the sprite's top
    logic [5:0]  within_r;
    // Plain bits: Gowin makes registers of an array of these structs.
    logic [$bits(strip_t)-1:0] strips [0:127] /* synthesis syn_ramstyle="block_ram" */;
    logic [$bits(strip_t)-1:0] strip_bits_r;
    strip_t      strip_q_r;
    assign strip_q_r = strip_t'(strip_bits_r);
    logic [6:0]  strip_addr_w;

    assign live_addr_w = {sprite_r, scan_r == S_PLACE};
    wire [1:0]  across_w = shape_r[17:16], height_w = shape_r[19:18];
    wire [6:0]  tall_w = {1'b0, height_w, 4'b0} + 7'd16;
    wire [1:0]  column_w = shape_r[14] ? across_w - strip_r : strip_r;
    wire [3:0]  stride_w = {2'b0, across_w} + 4'd1;
    wire [11:0] strip_tile_w = {shape_r[20], shape_r[10:0]} + {10'b0, column_w} +
                               12'(within_r[5:4] * stride_w);
    wire        scan_bank_w = scan_row_r[0];
    wire depth_t depth_w = cells_r && shape_r[12:11] == 2'b11 ? BEHIND_B :
                            shape_r[12] ? BEHIND_A : cells_r && shape_r[11] ? BEHIND_C : FRONT;
    strip_t     strip_w;
    assign strip_w = '{hue: shape_r[31:28], bright: shape_r[27:26], mode: mode_t'(shape_r[25:24]), depth: depth_w, flip: shape_r[14], tile: strip_tile_w,
                       row: within_r[3:0], x: place_r[10:0] + {5'b0, strip_r, 4'b0}};
    // On screen (in the window) at all?  x is 16 bits; a strip is worth keeping
    // from 15 before the left edge.
    wire signed [16:0] strip_x_w = $signed({place_r[15], place_r[15:0]}) +
                                   $signed({11'b0, strip_r, 4'b0});
    wire signed [16:0] first_x_w = cells_r ? $signed({7'b0, left_edge_r}) - 17'sd16 : -17'sd16;
    wire signed [16:0] last_x_w = cells_r ? $signed({7'b0, right_edge_r}) : 17'sd640;
    wire        strip_seen_w = strip_x_w > first_x_w && strip_x_w < last_x_w;
    wire        strip_we_w = scan_r == S_STRIPS && strip_seen_w && !count_r[scan_bank_w][6];

    always_ff @(posedge clk) begin
        if (strip_we_w) strips[{scan_bank_w, count_r[scan_bank_w][5:0]}] <= strip_w;
        strip_bits_r <= strips[strip_addr_w];
    end
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            scan_r     <= S_IDLE;
            scan_row_r <= 10'd0;
            sprite_r   <= 8'd0;
            place_r    <= 32'd0;
            shape_r    <= 32'd0;
            strip_r    <= 2'd0;
            count_r[0] <= 7'd0;
            count_r[1] <= 7'd0;
            behind_r[0] <= 3'b0;
            behind_r[1] <= 3'b0;
            down_r     <= 17'd0;
            within_r   <= 6'd0;
        end else if (ask_r && !wide_r && line_r[0]) begin
            // The row after the one that starts now.
            scan_row_r <= {1'b0, after3_w[9:1]} == 10'd374 ? 10'd0 : {1'b0, after3_w[9:1]} + 10'd1;
            count_r[{1'b0, after3_w[9:1]} == 10'd374 ? 1'b0 : !after3_w[1]] <= 7'd0;
            behind_r[{1'b0, after3_w[9:1]} == 10'd374 ? 1'b0 : !after3_w[1]] <= 3'b0;
            sprite_r   <= 8'd0;
            scan_r     <= enable_i && layers_r[3] && !copy_r ? S_ADDR : S_IDLE;
        end else begin
            case (scan_r)
                S_ADDR:  scan_r <= S_PLACE;             // reading place
                S_PLACE: begin place_r <= live_q_r; scan_r <= S_SHAPE; end
                S_SHAPE: begin
                    shape_r <= live_q_r;
                    down_r  <= $signed({7'b0, scan_row_r}) - $signed({place_r[31], place_r[31:16]});
                    scan_r  <= S_TEST;
                end
                S_TEST: begin
                    strip_r  <= 2'd0;
                    within_r <= shape_r[13] ? 6'(tall_w - 7'd1 - down_r[6:0]) : down_r[5:0];
                    if (shape_r[15] && !down_r[16] && down_r < $signed({10'b0, tall_w}))
                        scan_r <= S_STRIPS;
                    else begin
                        sprite_r <= sprite_r + 8'd1;
                        scan_r   <= &sprite_r ? S_IDLE : S_ADDR;
                    end
                end
                S_STRIPS: begin
                    if (strip_we_w) begin
                        count_r[scan_bank_w] <= count_r[scan_bank_w] + 7'd1;
                        if (depth_w == BEHIND_A) behind_r[scan_bank_w][0] <= 1'b1;
                        if (depth_w == BEHIND_C) behind_r[scan_bank_w][1] <= 1'b1;
                        if (depth_w == BEHIND_B) behind_r[scan_bank_w][2] <= 1'b1;
                    end
                    strip_r <= strip_r + 2'd1;
                    if (strip_r == across_w) begin
                        sprite_r <= sprite_r + 8'd1;
                        scan_r   <= &sprite_r ? S_IDLE : S_ADDR;
                    end
                end
                default: ;
            endcase
        end
    end

    // ------------------------------------------------------------------
    // The line: which reads to make, in painting order.

    typedef enum logic [3:0] {
        L_IDLE, L_BITMAP, L_CLEAR, L_MAP, L_MAPWAIT, L_TILES, L_CELLS, L_LIST, L_STRIP, L_PUT,
        L_DRAIN, L_DONE
    } line_t;
    line_t       state_r;
    logic [2:0]  step_r;                // the next: 0 sprites, 1 B, 2 sprites, 3 A, 4 sprites, 5 C, 6 sprites
    logic [9:0]  now_r;                 // the row being painted
    logic [5:0]  count_reads_r;
    logic [20:0] bitmap_r;
    logic [9:0]  scroll_x_r, tile_y_r;
    logic [6:0]  left_r;                // strips still to paint
    // The cell layers, B, A, C: the row of the map and of its cells that now_r
    // is, counted down the window.
    logic [9:0]  cell_row_r [0:2];
    logic [4:0]  cell_down_r [0:2];
    logic        in_window_r;           // now_r is; without cells, always
    logic signed [11:0] cell_x_r;       // the next cell's left edge
    wire  [1:0]  layer_w = step_r == 3'd2 ? 2'd0 : step_r == 3'd4 ? 2'd1 : 2'd2;
    wire signed [11:0] cell_end_w = cell_x_r + 12'sd24;

    // A read: where, what to do with it, and where on the line it starts.
    typedef enum logic [1:0] {PIXELS, TILE, MAP, CELL} kind_t;
    logic        want_r;
    kind_t       want_kind_r;
    logic [20:0] want_addr_r;           // a multiple of 8
    logic        want_half_r, want_flip_r;  // a tile's row is half of a read
    mode_t       want_mode_r;
    logic [3:0]  want_hue_r;
    logic [1:0]  want_bright_r;
    logic signed [11:0] want_x_r;
    wire         taken_w;
    wire         free_w = !want_r || taken_w;

    logic [31:0] map_words [0:31];
    wire  [5:0]  map_sum_w = scroll_x_r[9:4] + count_reads_r;
    wire  [5:0]  map_column_w = cells_r ? {2'b0, map_sum_w[3:0]} : map_sum_w;
    wire  [31:0] map_word_w = map_words[map_column_w[5:1]];
    wire  [15:0] map_entry_w = map_column_w[0] ? map_word_w[31:16] : map_word_w[15:0];
    wire  [3:0]  map_row_w = tile_y_r[3:0] ^ {4{map_entry_w[15]}};
    wire         all_free_w, painted_w;

    function automatic logic [20:0] tile_addr(input logic [11:0] tile, input logic [3:0] row);
        return (tile[11] ? TILE2_BASE : TILE_BASE) + {4'b0, tile[10:0], row[3:1], 3'b0};
    endfunction

    wire sprites_w = layers_r[3] && in_window_r;
    assign strip_addr_w = {now_r[0], 6'(left_r - 7'd1)};

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state_r       <= L_IDLE;
            step_r        <= 3'd0;
            now_r         <= 10'd0;
            count_reads_r <= 6'd0;
            bitmap_r      <= 21'd0;
            scroll_x_r    <= 10'd0;
            tile_y_r      <= 10'd0;
            left_r        <= 7'd0;
            in_window_r   <= 1'b0;
            cell_x_r      <= 12'd0;
            for (int n = 0; n < 3; n++) begin
                cell_row_r[n]  <= 10'd0;
                cell_down_r[n] <= 5'd0;
            end
            want_r        <= 1'b0;
            want_kind_r   <= PIXELS;
            want_addr_r   <= 21'd0;
            want_half_r   <= 1'b0;
            want_flip_r   <= 1'b0;
            want_mode_r   <= M_COVER;
            want_hue_r    <= 4'd0;
            want_bright_r <= 2'd0;
            want_x_r      <= 12'd0;
            late_lines_o  <= 8'd0;
        end else begin
            if (taken_w) want_r <= 1'b0;
            case (state_r)
                L_IDLE: ;
                L_BITMAP: if (free_w) begin
                    want_r      <= 1'b1;
                    want_kind_r <= PIXELS;
                    want_addr_r <= bitmap_r;
                    want_flip_r <= 1'b0;
                    want_mode_r <= M_COVER;
                    want_x_r    <= {1'b0, count_reads_r, 5'b0};
                    bitmap_r    <= bitmap_r + 21'd8;
                    count_reads_r <= count_reads_r + 6'd1;
                    if (count_reads_r == (wide_r ? 6'd39 : 6'd19)) begin
                        step_r  <= 3'd0;
                        state_r <= wide_r ? L_DRAIN : L_DONE;
                    end
                end
                L_CLEAR: begin
                    count_reads_r <= count_reads_r + 6'd1;
                    if (clear_done_w) begin
                        step_r  <= 3'd0;
                        state_r <= L_DONE;
                    end
                end
                // Between layers: what is next?
                L_DONE: begin
                    count_reads_r <= 6'd0;
                    left_r <= count_r[now_r[0]];
                    step_r <= step_r + 3'd1;
                    case (step_r)
                        3'd1: if (layers_r[1] && in_window_r) begin
                            scroll_x_r <= cells_r ? {2'b0, cell_at_r[0][8:5], 4'b0} : b_x_r;
                            tile_y_r   <= now_r + b_y_r;
                            state_r    <= L_MAP;
                        end
                        3'd0: if (sprites_w && behind_r[now_r[0]][2]) state_r <= L_LIST;
                        3'd2: if (sprites_w && behind_r[now_r[0]][0]) state_r <= L_LIST;
                        3'd4: if (sprites_w && behind_r[now_r[0]][1]) state_r <= L_LIST;
                        3'd6: if (sprites_w && count_r[now_r[0]] != 7'd0) state_r <= L_LIST;
                        3'd5: if (layers_r[4] && cells_r && in_window_r) begin
                            scroll_x_r <= {2'b0, cell_at_r[2][8:5], 4'b0};
                            state_r    <= L_MAP;
                        end
                        3'd3: if (layers_r[2] && in_window_r) begin
                            scroll_x_r <= cells_r ? {2'b0, cell_at_r[1][8:5], 4'b0} : a_x_r;
                            tile_y_r   <= now_r + a_y_r;
                            state_r    <= L_MAP;
                        end
                        default: state_r <= L_DRAIN;
                    endcase
                end
                L_MAP: if (free_w) begin
                    want_r      <= 1'b1;
                    want_kind_r <= MAP;
                    want_addr_r <= cells_r ?
                        CELL_MAP_BASE + {6'b0, layer_w, cell_row_r[layer_w], 3'b0} :
                        (step_r == 3'd2 ? MAP_B_BASE : MAP_A_BASE) +
                                   {10'b0, tile_y_r[9:4], count_reads_r[1:0], 3'b0};
                    want_x_r    <= {7'b0, count_reads_r[1:0], 3'b0};
                    count_reads_r <= count_reads_r + 6'd1;
                    if (cells_r || count_reads_r == 6'd3) state_r <= L_MAPWAIT;
                end
                L_MAPWAIT: if (free_w && !want_r && all_free_w) begin
                    count_reads_r <= 6'd0;
                    cell_x_r <= $signed({2'b0, left_edge_r}) - $signed({7'b0, cell_at_r[layer_w][4:0]});
                    state_r <= cells_r ? L_CELLS : L_TILES;
                end
                // 41 tiles cover 640 pixels at any scroll.  Tile 0 is empty.
                L_TILES: if (free_w) begin
                    want_r      <= map_entry_w[10:0] != 11'd0;
                    want_kind_r <= TILE;
                    want_addr_r <= tile_addr({1'b0, map_entry_w[10:0]}, map_row_w);
                    want_half_r <= map_row_w[0];
                    want_flip_r <= map_entry_w[14];
                    want_mode_r <= M_COVER;
                    want_x_r    <= {2'b0, count_reads_r, 4'b0} - {8'b0, scroll_x_r[3:0]};
                    count_reads_r <= count_reads_r + 6'd1;
                    if (count_reads_r == 6'd40) state_r <= L_DONE;
                end
                // Cells to the window's right edge.  Cell 0 is empty.
                L_CELLS: if (free_w) begin
                    want_r      <= map_entry_w[9:0] != 10'd0;
                    want_kind_r <= CELL;
                    want_addr_r <= CELL_BASE + {3'b0, map_entry_w[9:0], cell_down_r[layer_w], 3'b0};
                    want_flip_r <= 1'b0;
                    want_mode_r <= a_average_r && layer_w == 2'd1 ? M_AVERAGE : M_COVER;
                    want_x_r    <= cell_x_r;
                    cell_x_r    <= cell_end_w;
                    count_reads_r <= count_reads_r + 6'd1;
                    if (cell_end_w >= $signed({2'b0, right_edge_r}) || count_reads_r == 6'd31)
                        state_r <= L_DONE;
                end
                // The list runs backwards: the first sprite is painted last.
                L_LIST: state_r <= L_STRIP;             // reading a strip
                L_STRIP: begin
                    if (strip_q_r.depth == (step_r == 3'd1 ? BEHIND_B : step_r == 3'd3 ? BEHIND_A :
                                            step_r == 3'd5 ? BEHIND_C : FRONT))
                        state_r <= L_PUT;
                    else begin
                        left_r  <= left_r - 7'd1;
                        state_r <= left_r == 7'd1 ? L_DONE : L_LIST;
                    end
                end
                L_PUT: if (free_w) begin
                    want_r      <= 1'b1;
                    want_kind_r <= TILE;
                    want_addr_r <= tile_addr(strip_q_r.tile, strip_q_r.row);
                    want_half_r <= strip_q_r.row[0];
                    want_flip_r <= strip_q_r.flip;
                    want_mode_r <= strip_q_r.mode;
                    want_hue_r  <= strip_q_r.hue;
                    want_bright_r <= strip_q_r.bright;
                    want_x_r    <= {strip_q_r.x[10], strip_q_r.x};
                    left_r      <= left_r - 7'd1;
                    state_r     <= left_r == 7'd1 ? L_DONE : L_LIST;
                end
                L_DRAIN: if (!want_r && all_free_w && painted_w) state_r <= L_IDLE;
                default: state_r <= L_IDLE;
            endcase

            // A line that is not finished when the next one starts is left as
            // it is; the reads already made are let finish.
            if (start_r) begin
                in_window_r <= !cells_r || (row_r >= top_r && row_r < bottom_r);
                for (int n = 0; n < 3; n++)
                    if (row_r == top_r) begin
                        cell_row_r[n]  <= cell_at_r[n][18:9];
                        cell_down_r[n] <= cell_at_r[n][23:19];
                    end else if (cell_down_r[n] == 5'd27) begin
                        cell_row_r[n]  <= cell_row_r[n] + 10'd1;
                        cell_down_r[n] <= 5'd0;
                    end else
                        cell_down_r[n] <= cell_down_r[n] + 5'd1;
                if (state_r != L_IDLE) begin
                    late_lines_o <= late_lines_o + 8'd1;
                    want_r  <= want_r && !taken_w;
                    state_r <= L_DRAIN;
                end else begin
                    now_r         <= row_r;
                    step_r        <= 3'd0;
                    count_reads_r <= 6'd0;
                    bitmap_r <= wide_r ?
                        (page_r ? WIDE1_BASE : WIDE0_BASE) + {3'b0, row_r, 8'b0} + {5'b0, row_r, 6'b0} :
                        (page_r ? PAGE1_BASE : PAGE0_BASE) + {4'b0, row_r, 7'b0} + {6'b0, row_r, 5'b0};
                    state_r <= layers_r[0] ? L_BITMAP : L_CLEAR;
                end
            end
        end
    end
    assign idle_o = state_r == L_IDLE && all_free_w;

    // ------------------------------------------------------------------
    // Four reads under way or waiting to be painted, two on each port, used in
    // turn.  A port has one read out at a time.

    typedef enum logic [1:0] {EMPTY, READING, FULL} slot_t;
    slot_t       slot_r [0:3];
    kind_t       kind_r [0:3];
    logic [3:0]  half_r, flip_r;
    mode_t       mode_r [0:3];
    logic [3:0]  hue_r [0:3];
    logic [1:0]  bright_r [0:3];
    logic signed [11:0] x_r [0:3];
    logic [1:0]  fill_r, paint_r;       // the next slot to fill, and to paint
    logic [1:0]  out_r;                 // per port: a read is out
    logic [1:0]  out_slot_r;            // and which of its two slots it fills
    logic [2:0]  beat_r [0:1];
    logic [1:0]  rd_r;
    logic [20:0] addr_r [0:1];
    logic [31:0] words0 [0:15], words1 [0:15];

    wire  fill_port_w = fill_r[0];
    assign taken_w = want_r && slot_r[fill_r] == EMPTY && !out_r[fill_port_w];
    assign all_free_w = slot_r[0] == EMPTY && slot_r[1] == EMPTY &&
                        slot_r[2] == EMPTY && slot_r[3] == EMPTY;

    assign read0_if.rd = rd_r[0], read0_if.addr = addr_r[0];
    assign read1_if.rd = rd_r[1], read1_if.addr = addr_r[1];
    assign read0_if.wr = 1'b0, read0_if.data = 32'b0, read0_if.byte_en = 4'b1111;
    assign read1_if.wr = 1'b0, read1_if.data = 32'b0, read1_if.byte_en = 4'b1111;
    assign read0_if.burst = 1'b0, read0_if.burst8 = 1'b1;
    assign read1_if.burst = 1'b0, read1_if.burst8 = 1'b1;
    wire [1:0] ready_w = {read1_if.ready, read0_if.ready};

    logic [2:0] word_r;                 // the word of the slot being painted
    logic       last_word_w;
    wire        paint_w = slot_r[paint_r] == FULL;

    always_ff @(posedge clk) begin
        if (read0_if.ready) words0[{out_slot_r[0], beat_r[0]}] <= read0_if.q;
        if (read1_if.ready) words1[{out_slot_r[1], beat_r[1]}] <= read1_if.q;
    end
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            for (int i = 0; i < 4; i++) begin
                slot_r[i] <= EMPTY;
                kind_r[i] <= PIXELS;
                mode_r[i] <= M_COVER;
                hue_r[i]  <= 4'd0;
                bright_r[i] <= 2'd0;
                x_r[i]    <= 12'd0;
            end
            {half_r, flip_r} <= 8'b0;
            {fill_r, paint_r} <= 4'b0;
            {out_r, out_slot_r, rd_r} <= 6'b0;
            beat_r[0] <= 3'd0;
            beat_r[1] <= 3'd0;
            addr_r[0] <= 21'd0;
            addr_r[1] <= 21'd0;
            word_r    <= 3'd0;
        end else begin
            rd_r <= 2'b00;
            for (int p = 0; p < 2; p++)
                if (ready_w[p]) begin
                    beat_r[p] <= beat_r[p] + 3'd1;
                    if (&beat_r[p]) begin
                        out_r[p] <= 1'b0;
                        slot_r[{out_slot_r[p], 1'(p)}] <= FULL;
                    end
                end
            if (taken_w) begin
                slot_r[fill_r] <= READING;
                kind_r[fill_r] <= want_kind_r;
                half_r[fill_r] <= want_half_r;
                flip_r[fill_r] <= want_flip_r;
                mode_r[fill_r] <= want_mode_r;
                hue_r[fill_r]  <= want_hue_r;
                bright_r[fill_r] <= want_bright_r;
                x_r[fill_r]    <= want_x_r;
                addr_r[fill_port_w] <= want_addr_r;
                rd_r[fill_port_w]   <= 1'b1;
                out_r[fill_port_w]  <= 1'b1;
                out_slot_r[fill_port_w] <= fill_r[1];
                fill_r <= fill_r + 2'd1;
            end
            if (paint_w) begin
                word_r <= word_r + 3'd1;
                if (last_word_w) begin
                    word_r <= 3'd0;
                    slot_r[paint_r] <= EMPTY;
                    paint_r <= paint_r + 2'd1;
                end
            end
        end
    end

    // ------------------------------------------------------------------
    // The painter.  Stage 1: the next four pixels, turned round if flipped.

    wire         tile_w = kind_r[paint_r] == TILE;
    wire         cell_w = kind_r[paint_r] == CELL;
    assign last_word_w = tile_w ? word_r == 3'd3 : cell_w ? word_r == 3'd5 : word_r == 3'd7;
    wire  [2:0]  from_w = tile_w ? {half_r[paint_r], word_r[1:0] ^ {2{flip_r[paint_r]}}} : word_r;
    wire  [31:0] read_w = paint_r[0] ? words1[{paint_r[1], from_w}] : words0[{paint_r[1], from_w}];

    logic [7:0]  clear_r;               // clearing: four pixels a clock
    wire         clear_done_w = clear_r == 8'd159;
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n)                    clear_r <= 8'd0;
        else if (state_r != L_CLEAR)   clear_r <= 8'd0;
        else                           clear_r <= clear_r + 8'd1;
    end

    always_ff @(posedge clk)
        if (paint_w && kind_r[paint_r] == MAP) map_words[{x_r[paint_r][4:3], word_r}] <= read_w;

    logic        put1_r, solid1_r, clip1_r;
    mode_t       mode1_r;
    logic [3:0]  hue1_r;
    logic [1:0]  bright1_r;
    logic [31:0] four1_r;
    logic signed [11:0] x1_r;
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) put1_r <= 1'b0;
        else        put1_r <= state_r == L_CLEAR ||
                              (paint_w && kind_r[paint_r] != MAP && state_r != L_IDLE);
    end
    always_ff @(posedge clk) begin
        solid1_r <= !(tile_w || cell_w) || state_r == L_CLEAR;
        clip1_r  <= cells_r && (tile_w || cell_w) && state_r != L_CLEAR;
        mode1_r  <= state_r == L_CLEAR ? M_COVER : mode_r[paint_r];
        hue1_r   <= hue_r[paint_r];
        bright1_r <= bright_r[paint_r];
        four1_r  <= state_r == L_CLEAR ? 32'd0 :
                    tile_w && flip_r[paint_r] ?
                        {read_w[7:0], read_w[15:8], read_w[23:16], read_w[31:24]} : read_w;
        x1_r     <= state_r == L_CLEAR ? {2'b0, clear_r, 2'b0} :
                    x_r[paint_r] + {7'b0, word_r, 2'b0};
    end

    // Stage 2: each of the four is placed in the RAM for its column, and what
    // is there now is read from a copy of the line buffer.
    logic [3:0]  we2_r;
    logic [7:0]  pixel2_r [0:3];
    logic [8:0]  at2_r [0:3];
    mode_t       mode2_r;
    logic [3:0]  hue2_r;
    logic [1:0]  bright2_r;
    wire signed [9:0] group_w = x1_r[11:2];
    always_ff @(posedge clk) begin
        mode2_r <= mode1_r;
        hue2_r  <= hue1_r;
        bright2_r <= bright1_r;
        for (int c = 0; c < 4; c++) begin
            automatic logic [1:0] n = 2'(c) - x1_r[1:0];
            automatic logic signed [9:0] at = group_w + $signed({9'b0, 2'(c) < x1_r[1:0]});
            pixel2_r[c] <= four1_r[8*n +: 8];
            at2_r[c]    <= at[8:0];
            we2_r[c]    <= put1_r && !at[9] && at[8:0] < (wide_r ? 9'd320 : 9'd160) &&
                           (!clip1_r || ({at[7:0], 2'(c)} >= left_edge_r &&
                                         {at[7:0], 2'(c)} < right_edge_r)) &&
                           (solid1_r || four1_r[8*n +: 8] != 8'd0);
        end
    end
    logic put2_r, put3_r;
    always_ff @(posedge clk or negedge rst_n)
        if (!rst_n) {put2_r, put3_r} <= 2'b0; else {put2_r, put3_r} <= {put1_r, put2_r};
    assign painted_w = !put1_r && !put2_r && !put3_r;

    // Stage 3: the pixel as the mode makes it, written to both copies.  The
    // copy's read sees every write but the one made in the same clock, which
    // is taken from the register beside it.
    logic [7:0] under0 [0:1023], under1 [0:1023], under2 [0:1023], under3 [0:1023];
    logic [7:0]  under3_q [0:3];
    logic [3:0]  we3_r;
    logic [7:0]  pixel3_r [0:3];
    logic [8:0]  at3_r [0:3];
    mode_t       mode3_r;
    logic [3:0]  hue3_r;
    logic [1:0]  bright3_r;
    logic [3:0]  wrote_r;               // the last clock's writes, per column
    logic [8:0]  wrote_at_r [0:3];
    logic [7:0]  wrote_px_r [0:3];
    always_ff @(posedge clk) begin
        under3_q[0] <= under0[{now_r[0], at2_r[0]}];
        under3_q[1] <= under1[{now_r[0], at2_r[1]}];
        under3_q[2] <= under2[{now_r[0], at2_r[2]}];
        under3_q[3] <= under3[{now_r[0], at2_r[3]}];
        we3_r    <= we2_r;
        pixel3_r <= pixel2_r;
        at3_r    <= at2_r;
        mode3_r  <= mode2_r;
        hue3_r   <= hue2_r;
        bright3_r <= bright2_r;
    end
    logic [7:0] out3_w [0:3];
    always_comb
        for (int c = 0; c < 4; c++) begin
            automatic logic [7:0] u = wrote_r[c] && wrote_at_r[c] == at3_r[c] ? wrote_px_r[c] : under3_q[c];
            automatic logic [7:0] p = pixel3_r[c];
            automatic logic [4:0] sum = {1'b0, u[3:0]} + {1'b0, p[3:0]};
            case (mode3_r)
                M_SHADOW:   out3_w[c] = {u[7:4], 1'b0, u[3:1]};
                M_AVERAGE:  out3_w[c] = {p[7:4], sum[4:1]};
                M_RECOLOUR: out3_w[c] = {hue3_r, p[3:0] | {bright3_r[1], 2'b00, bright3_r[0]}};
                default:    out3_w[c] = p;
            endcase
        end
    always_ff @(posedge clk) begin
        wrote_r <= we3_r;
        for (int c = 0; c < 4; c++) begin
            wrote_at_r[c] <= at3_r[c];
            wrote_px_r[c] <= out3_w[c];
        end
    end

    logic [7:0] buffer0 [0:1023], buffer1 [0:1023], buffer2 [0:1023], buffer3 [0:1023];
    always_ff @(posedge clk) begin
        if (we3_r[0]) begin buffer0[{now_r[0], at3_r[0]}] <= out3_w[0]; under0[{now_r[0], at3_r[0]}] <= out3_w[0]; end
        if (we3_r[1]) begin buffer1[{now_r[0], at3_r[1]}] <= out3_w[1]; under1[{now_r[0], at3_r[1]}] <= out3_w[1]; end
        if (we3_r[2]) begin buffer2[{now_r[0], at3_r[2]}] <= out3_w[2]; under2[{now_r[0], at3_r[2]}] <= out3_w[2]; end
        if (we3_r[3]) begin buffer3[{now_r[0], at3_r[3]}] <= out3_w[3]; under3[{now_r[0], at3_r[3]}] <= out3_w[3]; end
    end

    // ------------------------------------------------------------------
    // Pixel clock: three registers from hdmi_cx to the index.

    logic        bank_px_r;
    logic [10:0] x_px_r;
    logic [1:0]  column_px_r;
    logic [7:0]  q0_r, q1_r, q2_r, q3_r;
    wire         wrap_w = hdmi_cx >= 11'd1640;
    wire  [9:0]  y_w = !wrap_w ? hdmi_cy : hdmi_cy == 10'd749 ? 10'd0 : hdmi_cy + 10'd1;
    wire  [10:0] ahead_w = wrap_w ? hdmi_cx - 11'd1640 : hdmi_cx + 11'd10;
    always_ff @(posedge clk_pixel) begin
        x_px_r    <= wide_r ? ahead_w : {1'b0, ahead_w[10:1]};
        bank_px_r <= wide_r ? y_w[0] : y_w[1];
        q0_r <= buffer0[{bank_px_r, x_px_r[10:2]}];
        q1_r <= buffer1[{bank_px_r, x_px_r[10:2]}];
        q2_r <= buffer2[{bank_px_r, x_px_r[10:2]}];
        q3_r <= buffer3[{bank_px_r, x_px_r[10:2]}];
        column_px_r <= x_px_r[1:0];
        case (column_px_r)
            2'd0: index_o <= q0_r;
            2'd1: index_o <= q1_r;
            2'd2: index_o <= q2_r;
            2'd3: index_o <= q3_r;
        endcase
    end

endmodule
