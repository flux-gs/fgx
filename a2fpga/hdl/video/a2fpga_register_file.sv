// Indexed register file for the A2FPGA extension window.
//
// $C0B0-$C0BF is full, so newer card state sits behind three ports:
//
//     $C0B7  index bits 7:0
//     $C0BC  index bits 15:8
//     $C0BD  data; every read or write accesses reg[index], then index++
//
// An index written with bit 14 set opens the wide port: $C0BC is data as well
// until $C0B7 is written, so that one 16-bit store to $C0BC sends two bytes
// (feature bit 15).  Bit 14 is not part of the index.
//
// Index map:
//     $0000-$00FF  read-only identity and capability table
//     $0100-$0109  console: cursor, scroll origin, single-cell write port
//     $010A        extended format: the extended mode an enabling write of
//                  format 111 shows (8 = 160x45 in 8x16 cells, 9 = 1280x720
//                  pixels); 0 refuses it
//     $010B-$010C  cell fill count, low then high; writing the high byte
//                  starts a fill (feature bit 13)
//     $0400-$043F  row map: entry n is the memory row ring row n shows, so a
//                  scroll region moves by rewriting entries (feature bit 14)
//     $0500-$0508  the SD card, which sd_card.sv answers and not this file
//     $010D        text over the picture, in the pixel formats: show (bit 0),
//                  page shown (1), page drawn on (2)
//     $0120-$0124  pointer: x low, high, y low, high (signed, 1280x720), then
//                  show (bit 0) and shape (1); the last takes all five
//     $0130        what $C0B2 writes in the pixel formats: 0 the page, 1 the
//                  tiles, 2 layer A's map, 3 layer B's map, 4 the cell
//                  layers' maps, 5 the cells, 6 tiles 2,048 to 4,095, 7 the
//                  living layer, 8 the movable page
//     $0131-$0132  where the movable page begins in the card's memory, in 32 KB:
//                  what the blitter reads, and what it and $C0B2 write
//     $0134-$0137  the probe: across, down, low byte first; the last takes all
//     $0138-$013A  pairs of sprites that met in the last frame, the sprite that
//                  was at the probe, and its group (0: none); read-only
//     $3800-$39FF  the pairs, in front and behind, a byte each; read-only
//     $0140-$0147  layer B's scroll x and y, then A's, low byte first
//     $0148        layers shown: bitmap (bit 0), B (1), A (2), sprites (3),
//                  C (4, with cells), the living layer in A's place (5);
//                  writing it takes the scrolls too
//     $0149        any write shows the sprite table as it now is
//     $0150-$0157  the cells' window: left, right, top, bottom, low byte first
//     $0158-$0163  where layers B, A and C start in it, 4 bytes each: pixel
//                  across (0-23), column, row low, row 9:8 with the pixel down
//                  (0-27) in bits 7:3
//     $0164        layers of 24x28 cells (bit 0), layer A averages (1), maps of
//                  32 columns (2); writing it takes $0150-$0163 too
//     $0168-$016B  the rows' effects: pan, low byte first, the sine's phase,
//                  and its step from row to row
//     $016C        each row moved by its table (bit 0), and with its own color
//                  for index 0 (1), the sound's picture for the sine (2), no
//                  waves but what the wires make (3); writing it takes
//                  $0168-$016B too
//     $0170        the living layer lives (bit 0)
//     $0171        what is beyond its edges
//     $0172        the wires from the sound (bit 0)
//     $0173-$0177  the sound's picture: its size and rate, and a bit for each
//                  oscillator in it, low byte first
//     $0180-$01FF  the living layer's materials, 8 bytes each, write-only
//     $9000-$90FF  what they make of each other, write-only
//     $9100-$917F  its sources, 8 bytes each, write-only
//     $9200-$92FF  the wires, 8 bytes each, write-only
//     $8000-$8B3F  the rows' table, 8 bytes a row, write-only; byte 5 stores the
//                  first six
//     $8C00-$8ECF  the rows' colors (GB, then R, which stores both), write-only
//     $0800-$0FFF  the pointer's two shapes, 32x32, write-only
//     $3000-$37FF  the sprite table, 8 bytes a sprite, write-only
//     $0200-$03FF  palette, entry n at $0200+2n (GB) and $0201+2n (R, commits)
//     $2000-$2FFF  the font, glyph*16 + row, write-only
//
// Writing CELL_B3 ($0109) emits one 32-bit cell at (CELL_COL, CELL_ROW),
// advances CELL_COL and returns the index to $0106, so a run of characters
// costs four data writes each. Out-of-grid cells are dropped and reported.
//
// Writing CELL_FILL_HI ($010C) asks the parent to repeat the last stored cell
// CELL_FILL cells on from (CELL_COL, CELL_ROW), across row ends; fill_start_o
// pulses for one clock with the count on fill_count_o.
// $010D-$0177 go back to their power-on values when the picture's format
// changes (format_reset_i): a program sets them after $C0B0.
//
// The parent qualifies write_i/read_i as one-clock bus strobes, maps the
// screen row onto the scroll ring, and decides when the window is open.

module a2fpga_register_file #(
    parameter logic [55:0] BUILD_BCD = 56'h20261029201155,
    // Bit 11 says the font is written through this file.  FGX's driver takes
    // no card without it.
    parameter logic [15:0] FEATURES  = 16'hFCDF
) (
    input  logic        clk_i,
    input  logic        reset_n_i,
    input  logic        clear_i,           // synchronous Apple Reset
    input  logic        format_reset_i,    // the picture's format changed
    input  logic        access_i,
    input  logic        write_i,
    input  logic        read_i,
    input  logic [15:0] addr_i,
    input  logic [7:0]  data_i,
    input  logic [7:0]  columns_i,
    input  logic [7:0]  rows_i,
    input  logic [127:0] sound_diag_i, // {mixes, clips, GLU drops, late, fetches}

    output logic [7:0]  data_o,
    output logic        palette_we_o,
    output logic [7:0]  palette_index_o,
    output logic [11:0] palette_rgb_o,
    output logic [7:0]  cursor_col_o,
    output logic [7:0]  cursor_row_o,
    output logic [2:0]  cursor_ctl_o,
    output logic [7:0]  scroll_origin_o,
    output logic [7:0]  cell_col_o,
    output logic [7:0]  cell_row_o,
    output logic        cell_we_o,
    output logic [31:0] cell_data_o,
    output logic        cell_drop_o,
    output logic        font16_we_o,       // one font byte
    output logic [11:0] font16_addr_o,     //   glyph*16 + row
    output logic [7:0]  font16_data_o,     //   as the font RAM stores it
    output logic [7:0]  ext_format_o,      // $010A
    output logic        fill_start_o,      // $010C written: start a fill
    output logic [15:0] fill_count_o,      //   of this many cells
    input  logic [17:0] row_map_i,         // three ring rows,
    output logic [17:0] row_map_o,         //   and the memory rows they show
    output logic [2:0]  text_over_o,       // $010D
    output logic [3:0]  stream_target_o,   // $0130
    output logic [15:0] places_o,          // $0131, and $0132 in the high byte
    output logic        sound_split_o,     // $00F0 bit 0: the card's DOC ignores $C03C-$C03F
    output logic [11:0] pointer_x_o,
    output logic [11:0] pointer_y_o,
    output logic [1:0]  pointer_ctl_o,
    output logic [39:0] scrolls_o,         // A's y and x, B's y and x
    output logic [5:0]  layers_o,
    output logic [38:0] page_at_o,         // $0178-$017E (card_layers.sv)
    output logic [39:0] window_o,          // bottom, top, right, left
    output logic [74:0] cell_at_o,         // C, A, B
    output logic [2:0]  cells_o,
    output logic [31:0] line_at_o,         // step, phase, pan
    output logic [3:0]  lines_o,
    output logic        live_o,            // $0170
    output logic [7:0]  live_edge_o,
    output logic        wires_o,           // $0172
    output logic [39:0] wave_o,            // $0173, then the mask
    output logic        live_mat_we_o,     // one byte of a table, at ram_addr_o
    output logic        live_react_we_o,
    output logic        live_emit_we_o,
    output logic        wire_we_o,
    output logic        color_we_o,        // the blitter's table
    output logic        line_we_o,         // a row of the rows' table
    output logic        line_color_we_o,   // or its color
    output logic [8:0]  line_addr_o,
    output logic [47:0] line_data_o,       // the color in its low 12 bits
    output logic        sprite_commit_o,
    output logic [20:0] probe_o,           // $0134-$0137: down, across
    input  logic [9:0]  probe_i,           // $0139, $013A in the high bits
    input  logic [7:0]  hits_count_i,      // $0138
    input  logic [7:0]  hits_data_i,       // $3800-$39FF, by ram_addr_o
    output logic        pointer_we_o,      // one byte of a shape
    output logic        sprite_we_o,       // or of the sprite table
    output logic [10:0] ram_addr_o,
    output logic [7:0]  ram_data_o
);

    localparam logic [15:0] INDEX_LO_ADDR = 16'hC0B7;
    localparam logic [15:0] INDEX_HI_ADDR = 16'hC0BC;
    localparam logic [15:0] DATA_ADDR     = 16'hC0BD;

    localparam logic [15:0] REG_CURSOR_COL    = 16'h0100;
    localparam logic [15:0] REG_CURSOR_ROW    = 16'h0101;
    localparam logic [15:0] REG_CURSOR_CTL    = 16'h0102;
    localparam logic [15:0] REG_SCROLL_ORIGIN = 16'h0103;
    localparam logic [15:0] REG_CELL_COL      = 16'h0104;
    localparam logic [15:0] REG_CELL_ROW      = 16'h0105;
    localparam logic [15:0] REG_CELL_B0       = 16'h0106;
    localparam logic [15:0] REG_CELL_B3       = 16'h0109;
    localparam logic [15:0] REG_EXT_FORMAT    = 16'h010A;
    localparam logic [15:0] REG_FILL_LO       = 16'h010B;
    localparam logic [15:0] REG_FILL_HI       = 16'h010C;
    localparam logic [15:0] REG_TEXT_OVER     = 16'h010D;
    localparam logic [15:0] REG_POINTER_CTL   = 16'h0124;
    localparam logic [15:0] REG_STREAM_TARGET = 16'h0130;
    localparam logic [15:0] REG_PLACE_FROM    = 16'h0131;
    localparam logic [15:0] REG_PLACE_TO      = 16'h0132;
    localparam logic [15:0] REG_LAYERS        = 16'h0148;
    localparam logic [15:0] REG_SPRITES       = 16'h0149;
    localparam logic [15:0] REG_CELLS         = 16'h0164;
    localparam logic [15:0] REG_LINES         = 16'h016C;
    localparam logic [15:0] REG_LIVE          = 16'h0170;
    localparam logic [15:0] REG_LIVE_EDGE     = 16'h0171;
    localparam logic [15:0] REG_WIRES         = 16'h0172;
    localparam logic [15:0] REG_PAGE_AT       = 16'h017E;
    // Text over, pointer, 1280x720, tiles, sprites, the microcontroller's
    // mailbox (card_mailbox.sv), the SD card (sd_card.sv, $0500-$0509), cells.
    localparam logic [7:0]  FEATURES2         = 8'hFF;
    // The rows' effects and wide maps; the wires from the sound; the living layer;
    // the page's place, and sprites at 1280x720; the blitter's table; the SD card's sectors
    // straight to the card's memory; the movable page; which sprites meet.
    localparam logic [7:0]  FEATURES3         = 8'hFF;
    // The middle of the picture three times as large.
    localparam logic [7:0]  FEATURES4         = 8'h01;
    // The font, write-only: a write is a visible bitmap row with the
    // leftmost pixel in bit 7, the order bitmap fonts are kept in; the font
    // RAM stores rows active-low with the leftmost pixel in bit 0 (the IIgs
    // character ROM's form), so the byte is reversed and inverted on the way
    // in.

    function automatic logic [7:0] font_byte(input logic [7:0] row);
        return ~{row[0], row[1], row[2], row[3], row[4], row[5], row[6], row[7]};
    endfunction

    logic [15:0] index_r;
    logic wide_r;                       // $C0BC is a data port
    wire row_map_index_w = index_r[15:6] == 10'b0000_0100_00;
    logic [7:0] cell_b0_r, cell_b1_r, cell_b2_r;
    logic [7:0] palette_low_r;

    function automatic logic [7:0] identity_byte(input logic [7:0] offset);
        case (offset)
            8'h00: return 8'h41;   // 'A'
            8'h01: return 8'h32;   // '2'
            8'h02: return 8'h46;   // 'F'
            8'h03: return 8'h47;   // 'G'
            8'h04: return 8'h01;   // interface format version
            8'h05: return 8'h18;   // mode table offset
            8'h06: return BUILD_BCD[55:48];
            8'h07: return BUILD_BCD[47:40];
            8'h08: return BUILD_BCD[39:32];
            8'h09: return BUILD_BCD[31:24];
            8'h0A: return BUILD_BCD[23:16];
            8'h0B: return BUILD_BCD[15:8];
            8'h0C: return BUILD_BCD[7:0];
            8'h0D: return FEATURES[7:0];
            8'h0E: return FEATURES[15:8];
            8'h0F: return 8'd1;    // mode count
            8'h10: return 8'd6;    // mode entry size
            8'h11: return FEATURES2;
            8'h12: return FEATURES3;
            8'h13: return FEATURES4;
            // mode, columns, rows, cell width, cell height, mode flags.
            // Mode 8 and up are extended: write the number to $010A, then
            // enable format 111.
            8'h18: return 8'h08;  8'h19: return 8'd160;
            8'h1A: return 8'd45;  8'h1B: return 8'd8;
            8'h1C: return 8'd16;  8'h1D: return 8'h07;
            default: return 8'h00;
        endcase
    endfunction

    wire  [5:0] row_map_read_w;
    // The sound counters, $00E0-$00EF low byte first: DOC fetches (4), late
    // fetches (4), GLU write drops (1), clipped mixes (4), mixes (3).  The copy
    // stands still while the index is in $00E0-$00EF, so the bytes of one read
    // belong together.
    logic [127:0] sound_diag_r;
    always_ff @(posedge clk_i)
        if (index_r[15:4] != 12'h00E) sound_diag_r <= sound_diag_i;

    logic [7:0] reg_read_w;
    always_comb begin
        case (index_r)
            REG_CURSOR_COL:    reg_read_w = cursor_col_o;
            REG_CURSOR_ROW:    reg_read_w = cursor_row_o;
            REG_CURSOR_CTL:    reg_read_w = {5'd0, cursor_ctl_o};
            REG_SCROLL_ORIGIN: reg_read_w = scroll_origin_o;
            REG_CELL_COL:      reg_read_w = cell_col_o;
            REG_CELL_ROW:      reg_read_w = cell_row_o;
            16'h0106:          reg_read_w = cell_b0_r;
            16'h0107:          reg_read_w = cell_b1_r;
            16'h0108:          reg_read_w = cell_b2_r;
            REG_EXT_FORMAT:    reg_read_w = ext_format_o;
            REG_FILL_LO:       reg_read_w = fill_count_o[7:0];
            REG_FILL_HI:       reg_read_w = fill_count_o[15:8];
            REG_TEXT_OVER:     reg_read_w = {5'd0, text_over_o};
            REG_POINTER_CTL:   reg_read_w = {6'd0, pointer_ctl_o};
            REG_STREAM_TARGET: reg_read_w = {4'd0, stream_target_o};
            REG_PLACE_FROM:    reg_read_w = places_o[7:0];
            REG_PLACE_TO:      reg_read_w = places_o[15:8];
            16'h0138:          reg_read_w = hits_count_i;
            16'h0139:          reg_read_w = probe_i[7:0];
            16'h013A:          reg_read_w = {6'd0, probe_i[9:8]};
            REG_LAYERS:        reg_read_w = {2'd0, layers_o};
            REG_CELLS:         reg_read_w = {5'd0, cells_o};
            REG_LINES:         reg_read_w = {4'd0, lines_o};
            REG_LIVE:          reg_read_w = {7'd0, live_o};
            REG_WIRES:         reg_read_w = {7'd0, wires_o};
            REG_PAGE_AT:       reg_read_w = {page_at_o[36:33], page_at_o[38:37], page_at_o[32:31]};
            16'h00F0:          reg_read_w = {7'd0, sound_split_o};
            16'h00E0, 16'h00E1, 16'h00E2, 16'h00E3, 16'h00E4, 16'h00E5,
            16'h00E6, 16'h00E7, 16'h00E8, 16'h00E9, 16'h00EA, 16'h00EB,
            16'h00EC, 16'h00ED, 16'h00EE, 16'h00EF:
                               reg_read_w = sound_diag_r[index_r[3:0]*8 +: 8];
            default:           reg_read_w = row_map_index_w ?
                {2'b00, row_map_read_w} :
                (index_r[15:9] == 7'b0011_100) ? hits_data_i :
                (index_r[15:8] == 8'h00) ?
                identity_byte(index_r[7:0]) : 8'h00;
        endcase
    end

    // Registered: the index settles a whole bus cycle before it is read through.
    logic [7:0] reg_read_r;
    always_ff @(posedge clk_i) reg_read_r <= reg_read_w;

    always_comb begin
        case (addr_i)
            INDEX_LO_ADDR: data_o = index_r[7:0];
            INDEX_HI_ADDR: data_o = {index_r[15], wide_r, index_r[13:8]};
            default:       data_o = reg_read_r;
        endcase
    end

    // The pointer's place and the scrolls, until their commits.
    logic [31:0] pointer_r;
    logic [18:0] probe_r;
    logic [63:0] scrolls_r;
    logic [159:0] cells_r;              // $0150-$0163, until $0164
    wire [15:0] cells_index_w = index_r - 16'h0150;
    logic [31:0] line_at_r;             // $0168-$016B, until $016C
    logic [47:0] page_at_r;             // $0178-$017D, until $017E
    logic [39:0] line_low_r;            // a row's first five bytes

    wire data_write_w = access_i && write_i &&
        ((addr_i == DATA_ADDR) || (wide_r && (addr_i == INDEX_HI_ADDR)));
    wire data_read_w = access_i && read_i && (addr_i == DATA_ADDR);
    wire [15:0] next_index_w =
        (index_r == REG_CELL_B3) ? REG_CELL_B0 : index_r + 16'd1;
    wire cell_in_grid_w =
        (cell_col_o < columns_i) && (cell_row_o < rows_i);

    // The row map: a copy to each reader.  After a reset it is written anew, 64
    // clocks: ring row n shows memory row n.
    logic [5:0] row_map0 [0:63] /* synthesis syn_ramstyle="distributed_ram" */;
    logic [5:0] row_map1 [0:63] /* synthesis syn_ramstyle="distributed_ram" */;
    logic [5:0] row_map2 [0:63] /* synthesis syn_ramstyle="distributed_ram" */;
    logic [5:0] row_map3 [0:63] /* synthesis syn_ramstyle="distributed_ram" */;
    logic [6:0] row_map_new_r;
    wire        row_map_we_w = !row_map_new_r[6] || (data_write_w && row_map_index_w);
    wire  [5:0] row_map_at_w = row_map_new_r[6] ? index_r[5:0] : row_map_new_r[5:0];
    wire  [5:0] row_map_in_w = row_map_new_r[6] ? data_i[5:0] : row_map_new_r[5:0];
    always_ff @(posedge clk_i) if (row_map_we_w) begin
        row_map0[row_map_at_w] <= row_map_in_w;
        row_map1[row_map_at_w] <= row_map_in_w;
        row_map2[row_map_at_w] <= row_map_in_w;
        row_map3[row_map_at_w] <= row_map_in_w;
    end
    always_ff @(posedge clk_i or negedge reset_n_i)
        if (!reset_n_i)             row_map_new_r <= 7'd0;
        else if (clear_i)           row_map_new_r <= 7'd0;
        else if (!row_map_new_r[6]) row_map_new_r <= row_map_new_r + 7'd1;
    assign row_map_o = {row_map2[row_map_i[17:12]], row_map1[row_map_i[11:6]], row_map0[row_map_i[5:0]]};
    assign row_map_read_w = row_map3[index_r[5:0]];

    always_ff @(posedge clk_i or negedge reset_n_i) begin
        if (!reset_n_i) begin
            sound_split_o <= 1'b0;
            index_r <= 16'd0;
            wide_r <= 1'b0;
            cell_b0_r <= 8'd0;
            cell_b1_r <= 8'd0;
            cell_b2_r <= 8'd0;
            palette_low_r <= 8'd0;
            palette_we_o <= 1'b0;
            palette_index_o <= 8'd0;
            palette_rgb_o <= 12'd0;
            cursor_col_o <= 8'd0;
            cursor_row_o <= 8'd0;
            cursor_ctl_o <= 3'd0;
            scroll_origin_o <= 8'd0;
            cell_col_o <= 8'd0;
            cell_row_o <= 8'd0;
            cell_we_o <= 1'b0;
            cell_data_o <= 32'd0;
            cell_drop_o <= 1'b0;
            font16_we_o <= 1'b0;
            font16_addr_o <= 12'd0;
            font16_data_o <= 8'd0;
            ext_format_o <= 8'd0;
            fill_start_o <= 1'b0;
            fill_count_o <= 16'd0;
            text_over_o <= 3'd0;
            stream_target_o <= 4'd0;
            places_o <= 16'd0;
            pointer_x_o <= 12'd0;
            pointer_y_o <= 12'd0;
            pointer_ctl_o <= 2'd0;
            pointer_r <= 32'd0;
            probe_r <= 19'd0;
            probe_o <= 21'd0;
            scrolls_o <= 40'd0;
            scrolls_r <= 64'd0;
            layers_o <= 6'b000001;
            window_o <= 40'd0;
            cell_at_o <= 75'd0;
            cells_o <= 3'd0;
            cells_r <= 160'd0;
            line_at_o <= 32'd0;
            line_at_r <= 32'd0;
            lines_o <= 4'd0;
            {live_o, live_edge_o, wires_o, wave_o} <= 50'd0;
            {page_at_o, page_at_r} <= 87'd0;
            sprite_commit_o <= 1'b0;
            pointer_we_o <= 1'b0;
            sprite_we_o <= 1'b0;
            line_we_o <= 1'b0;
            line_color_we_o <= 1'b0;
            {live_mat_we_o, live_react_we_o, live_emit_we_o, wire_we_o, color_we_o} <= 5'd0;
            ram_addr_o <= 11'd0;
            ram_data_o <= 8'd0;
        end else if (clear_i) begin
            index_r <= 16'd0;
            wide_r <= 1'b0;
            cell_b0_r <= 8'd0;
            cell_b1_r <= 8'd0;
            cell_b2_r <= 8'd0;
            palette_low_r <= 8'd0;
            palette_we_o <= 1'b0;
            palette_index_o <= 8'd0;
            palette_rgb_o <= 12'd0;
            cursor_col_o <= 8'd0;
            cursor_row_o <= 8'd0;
            cursor_ctl_o <= 3'd0;
            scroll_origin_o <= 8'd0;
            cell_col_o <= 8'd0;
            cell_row_o <= 8'd0;
            cell_we_o <= 1'b0;
            cell_data_o <= 32'd0;
            cell_drop_o <= 1'b0;
            font16_we_o <= 1'b0;
            font16_addr_o <= 12'd0;
            font16_data_o <= 8'd0;
            ext_format_o <= 8'd0;
            fill_start_o <= 1'b0;
            fill_count_o <= 16'd0;
            text_over_o <= 3'd0;
            stream_target_o <= 4'd0;
            places_o <= 16'd0;
            pointer_x_o <= 12'd0;
            pointer_y_o <= 12'd0;
            pointer_ctl_o <= 2'd0;
            pointer_r <= 32'd0;
            probe_r <= 19'd0;
            probe_o <= 21'd0;
            scrolls_o <= 40'd0;
            scrolls_r <= 64'd0;
            layers_o <= 6'b000001;
            window_o <= 40'd0;
            cell_at_o <= 75'd0;
            cells_o <= 3'd0;
            cells_r <= 160'd0;
            line_at_o <= 32'd0;
            line_at_r <= 32'd0;
            lines_o <= 4'd0;
            {live_o, live_edge_o, wires_o, wave_o} <= 50'd0;
            {page_at_o, page_at_r} <= 87'd0;
            sprite_commit_o <= 1'b0;
            pointer_we_o <= 1'b0;
            sprite_we_o <= 1'b0;
            line_we_o <= 1'b0;
            line_color_we_o <= 1'b0;
            {live_mat_we_o, live_react_we_o, live_emit_we_o, wire_we_o, color_we_o} <= 5'd0;
            ram_addr_o <= 11'd0;
            ram_data_o <= 8'd0;
        end else begin
            fill_start_o <= 1'b0;
            palette_we_o <= 1'b0;
            cell_we_o <= 1'b0;
            cell_drop_o <= 1'b0;
            font16_we_o <= 1'b0;
            sprite_commit_o <= 1'b0;
            pointer_we_o <= 1'b0;
            sprite_we_o <= 1'b0;
            line_we_o <= 1'b0;
            line_color_we_o <= 1'b0;
            {live_mat_we_o, live_react_we_o, live_emit_we_o, wire_we_o, color_we_o} <= 5'd0;
            ram_addr_o <= index_r[10:0];
            ram_data_o <= data_i;
            if (format_reset_i) begin
                text_over_o <= 3'd0;
                stream_target_o <= 4'd0;
                places_o <= 16'd0;
                pointer_ctl_o <= 2'd0;
                scrolls_o <= 40'd0;
                scrolls_r <= 64'd0;
                layers_o <= 6'b000001;
            window_o <= 40'd0;
            cell_at_o <= 75'd0;
            cells_o <= 3'd0;
            cells_r <= 160'd0;
            line_at_o <= 32'd0;
            line_at_r <= 32'd0;
            lines_o <= 4'd0;
            {live_o, live_edge_o, wires_o, wave_o} <= 50'd0;
            {page_at_o, page_at_r} <= 87'd0;
            end

            // Advance one clock after the commit so cell_col_o names the
            // committed cell while cell_we_o is high. Saturate so a long run
            // never wraps back into the grid.
            if ((cell_we_o || cell_drop_o) && (cell_col_o != 8'hFF))
                cell_col_o <= cell_col_o + 8'd1;

            if (access_i && write_i && (addr_i == INDEX_LO_ADDR)) begin
                index_r[7:0] <= data_i;
                wide_r <= 1'b0;
            end
            if (access_i && write_i && !wide_r && (addr_i == INDEX_HI_ADDR)) begin
                index_r[15:8] <= {data_i[7], 1'b0, data_i[5:0]};
                wide_r <= data_i[6];
            end

            if (data_read_w)
                index_r <= next_index_w;

            if (data_write_w) begin
                index_r <= next_index_w;
                case (index_r)
                    REG_CURSOR_COL:    cursor_col_o <= data_i;
                    REG_CURSOR_ROW:    cursor_row_o <= data_i;
                    REG_CURSOR_CTL:    cursor_ctl_o <= data_i[2:0];
                    REG_SCROLL_ORIGIN: scroll_origin_o <= data_i;
                    REG_CELL_COL:      cell_col_o <= data_i;
                    REG_CELL_ROW:      cell_row_o <= data_i;
                    16'h0106:          cell_b0_r <= data_i;
                    16'h0107:          cell_b1_r <= data_i;
                    16'h0108:          cell_b2_r <= data_i;
                    REG_EXT_FORMAT:    ext_format_o <= data_i;
                    REG_FILL_LO:       fill_count_o[7:0] <= data_i;
                    REG_FILL_HI: begin
                        fill_count_o[15:8] <= data_i;
                        fill_start_o <= 1'b1;
                    end
                    REG_CELL_B3: begin
                        cell_data_o <= {data_i, cell_b2_r, cell_b1_r, cell_b0_r};
                        cell_we_o <= cell_in_grid_w;
                        cell_drop_o <= !cell_in_grid_w;
                    end
                    REG_TEXT_OVER:     text_over_o <= data_i[2:0];
                    REG_STREAM_TARGET: stream_target_o <= data_i[3:0];
                    REG_PLACE_FROM:    places_o[7:0] <= data_i;
                    REG_PLACE_TO:      places_o[15:8] <= data_i;
                    16'h00F0:          sound_split_o <= data_i[0];
                    REG_POINTER_CTL: begin
                        pointer_x_o <= pointer_r[11:0];
                        pointer_y_o <= pointer_r[27:16];
                        pointer_ctl_o <= data_i[1:0];
                    end
                    REG_LAYERS: begin
                        scrolls_o <= {scrolls_r[57:48], scrolls_r[41:32],
                                      scrolls_r[25:16], scrolls_r[9:0]};
                        layers_o <= data_i[5:0];
                    end
                    REG_SPRITES:       sprite_commit_o <= 1'b1;
                    16'h0134:          probe_r[7:0] <= data_i;
                    16'h0135:          probe_r[10:8] <= data_i[2:0];
                    16'h0136:          probe_r[18:11] <= data_i;
                    16'h0137:          probe_o <= {data_i[1:0], probe_r};
                    REG_CELLS: begin
                        window_o <= {cells_r[57:48], cells_r[41:32],
                                     cells_r[25:16], cells_r[9:0]};
                        for (int n = 0; n < 3; n++)
                            cell_at_o[25*n +: 25] <= {
                                cells_r[64 + 32*n + 27 +: 5], cells_r[64 + 32*n + 16 +: 10],
                                cells_r[64 + 32*n + 8 +: 5], cells_r[64 + 32*n +: 5]};
                        cells_o <= data_i[2:0];
                    end
                    REG_LINES: begin
                        line_at_o <= line_at_r;
                        lines_o <= data_i[3:0];
                    end
                    REG_LIVE:          live_o <= data_i[0];
                    REG_LIVE_EDGE:     live_edge_o <= data_i;
                    REG_WIRES:         wires_o <= data_i[0];
                    REG_PAGE_AT:
                        page_at_o <= {data_i[3:2], data_i[7:4], data_i[1:0], page_at_r[41:32], page_at_r[25:16], page_at_r[10:0]};
                    16'h0173:          wave_o[39:32] <= data_i;
                    16'h0174:          wave_o[7:0] <= data_i;
                    16'h0175:          wave_o[15:8] <= data_i;
                    16'h0176:          wave_o[23:16] <= data_i;
                    16'h0177:          wave_o[31:24] <= data_i;
                    default: begin
                        if (cells_index_w < 16'd20)
                            cells_r[8*cells_index_w[4:0] +: 8] <= data_i;
                        if (index_r[15:2] == 14'h005A)
                            line_at_r[8*index_r[1:0] +: 8] <= data_i;
                        if (index_r[15:3] == 13'h002F && index_r[2:1] != 2'b11)
                            page_at_r[8*index_r[2:0] +: 8] <= data_i;
                        color_we_o <= index_r[15:8] == 8'h06;
                        live_mat_we_o <= index_r[15:7] == 9'h003;
                        live_react_we_o <= index_r[15:8] == 8'h90;
                        live_emit_we_o <= index_r[15:7] == 9'h122;
                        wire_we_o <= index_r[15:8] == 8'h92;
                        // $8000 on, 8 bytes a row; $8C00 on, 2.
                        line_we_o <= index_r[15:12] == 4'h8 && index_r[11:10] != 2'b11 && index_r[2:0] == 3'd5;
                        line_color_we_o <= index_r[15:10] == 6'b1000_11 && index_r[0];
                        if (index_r[15:12] == 4'h8) begin
                            line_addr_o <= index_r[11:10] == 2'b11 ? index_r[9:1] : index_r[11:3];
                            line_data_o <= index_r[11:10] == 2'b11 ? {36'd0, data_i[3:0], line_low_r[7:0]} : {data_i, line_low_r};
                            if (index_r[2:0] < 3'd5 && index_r[11:10] != 2'b11)
                                line_low_r[8*index_r[2:0] +: 8] <= data_i;
                            if (index_r[11:10] == 2'b11 && !index_r[0])
                                line_low_r[7:0] <= data_i;
                        end
                        pointer_we_o <= index_r[15:11] == 5'b0000_1;
                        sprite_we_o <= index_r[15:11] == 5'b0011_0;
                        if (index_r[15:2] == 14'h0048)
                            pointer_r[8*index_r[1:0] +: 8] <= data_i;
                        if (index_r[15:3] == 13'h0028)
                            scrolls_r[8*index_r[2:0] +: 8] <= data_i;
                        if (index_r[15:9] == 7'b0000_001) begin
                            if (!index_r[0]) begin
                                palette_low_r <= data_i;
                            end else begin
                                palette_we_o <= 1'b1;
                                palette_index_o <= index_r[8:1];
                                palette_rgb_o <= {data_i[3:0], palette_low_r};
                            end
                        end else if (index_r[15:12] == 4'h2) begin
                            font16_we_o <= 1'b1;
                            font16_addr_o <= index_r[11:0];
                            font16_data_o <= font_byte(data_i);
                        end
                    end
                endcase
            end
        end
    end

endmodule
