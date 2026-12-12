// Indexed register file for the A2FPGA extension window.
//
// $C0B0-$C0BF is full, so newer card state sits behind three ports:
//
//     $C0B7  index bits 7:0
//     $C0BC  index bits 15:8
//     $C0BD  data; every read or write accesses reg[index], then index++
//
// Index map:
//     $0000-$00FF  read-only identity and capability table
//     $0100-$0109  console: cursor, scroll origin, single-cell write port
//     $010A        extended format: the extended mode an enabling write of
//                  format 111 shows (8 = 160x45 in 8x16 cells); 0 refuses it
//     $010B-$010C  cell fill count, low then high; writing the high byte
//                  starts a fill (feature bit 13)
//     $0400-$043F  row map: entry n is the memory row ring row n shows, so a
//                  scroll region moves by rewriting entries (feature bit 14)
//     $0200-$03FF  palette, entry n at $0200+2n (GB) and $0201+2n (R, commits)
//     $1000-$17FF  the 8-row font, glyph*8 + row, write-only
//     $2000-$2FFF  the 16-row font, glyph*16 + row, write-only
//
// Writing CELL_B3 ($0109) emits one 32-bit cell at (CELL_COL, CELL_ROW),
// advances CELL_COL and returns the index to $0106, so a run of characters
// costs four data writes each. Out-of-grid cells are dropped and reported.
//
// Writing CELL_FILL_HI ($010C) asks the parent to repeat the last stored cell
// CELL_FILL cells on from (CELL_COL, CELL_ROW), across row ends; fill_start_o
// pulses for one clock with the count on fill_count_o.
// The parent qualifies write_i/read_i as one-clock bus strobes, maps the
// screen row onto the scroll ring, and decides when the window is open.

module a2fpga_register_file #(
    parameter logic [55:0] BUILD_BCD = 56'h20261029201155,
    parameter logic [15:0] FEATURES  = 16'h7CFF
) (
    input  logic        clk_i,
    input  logic        reset_n_i,
    input  logic        clear_i,           // synchronous Apple Reset
    input  logic        access_i,
    input  logic        write_i,
    input  logic        read_i,
    input  logic [15:0] addr_i,
    input  logic [7:0]  data_i,
    input  logic [7:0]  columns_i,
    input  logic [7:0]  rows_i,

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
    output logic        font_we_o,         // one 8-row font byte
    output logic [10:0] font_addr_o,       //   glyph*8 + row
    output logic [7:0]  font_data_o,       //   as the font RAM stores it
    output logic        font16_we_o,       // one 16-row font byte
    output logic [11:0] font16_addr_o,     //   glyph*16 + row
    output logic [7:0]  font16_data_o,     //   as the font RAM stores it
    output logic [7:0]  ext_format_o,      // $010A
    output logic        fill_start_o,      // $010C written: start a fill
    output logic [15:0] fill_count_o,      //   of this many cells
    output logic [383:0] row_map_o         // $0400-$043F, 6 bits each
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
    // The fonts, write-only: a write is a visible bitmap row with the
    // leftmost pixel in bit 7, the order bitmap fonts are kept in; the font
    // RAMs store rows active-low with the leftmost pixel in bit 0 (the IIgs
    // character ROM's form), so the byte is reversed and inverted on the way
    // in.

    function automatic logic [7:0] font_byte(input logic [7:0] row);
        return ~{row[0], row[1], row[2], row[3], row[4], row[5], row[6], row[7]};
    endfunction

    logic [15:0] index_r;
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
            8'h0F: return 8'd6;    // mode count
            8'h10: return 8'd6;    // mode entry size
            // mode, columns, rows, cell width, cell height, mode flags
            8'h18: return 8'h01;  8'h19: return 8'd40;
            8'h1A: return 8'd24;  8'h1B: return 8'd7;
            8'h1C: return 8'd8;   8'h1D: return 8'h07;
            8'h1E: return 8'h02;  8'h1F: return 8'd80;
            8'h20: return 8'd24;  8'h21: return 8'd7;
            8'h22: return 8'd8;   8'h23: return 8'h07;
            8'h24: return 8'h03;  8'h25: return 8'd80;
            8'h26: return 8'd45;  8'h27: return 8'd8;
            8'h28: return 8'd8;   8'h29: return 8'h07;
            8'h2A: return 8'h05;  8'h2B: return 8'd120;
            8'h2C: return 8'd67;  8'h2D: return 8'd8;
            8'h2E: return 8'd8;   8'h2F: return 8'h07;
            8'h30: return 8'h06;  8'h31: return 8'd240;
            8'h32: return 8'd135; 8'h33: return 8'd8;
            8'h34: return 8'd8;   8'h35: return 8'h07;
            // Mode 8 and up are extended: write the number to $010A, then
            // enable format 111.
            8'h36: return 8'h08;  8'h37: return 8'd160;
            8'h38: return 8'd45;  8'h39: return 8'd8;
            8'h3A: return 8'd16;  8'h3B: return 8'h07;
            default: return 8'h00;
        endcase
    endfunction

    // The row map starts as identity: ring row n shows memory row n.
    function automatic logic [383:0] identity_row_map();
        logic [383:0] map;
        for (int n = 0; n < 64; n++)
            map[n*6 +: 6] = 6'(n);
        return map;
    endfunction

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
            default:           reg_read_w = row_map_index_w ?
                {2'b00, row_map_o[index_r[5:0]*6 +: 6]} :
                (index_r[15:8] == 8'h00) ?
                identity_byte(index_r[7:0]) : 8'h00;
        endcase
    end

    always_comb begin
        case (addr_i)
            INDEX_LO_ADDR: data_o = index_r[7:0];
            INDEX_HI_ADDR: data_o = index_r[15:8];
            default:       data_o = reg_read_w;
        endcase
    end

    wire data_write_w = access_i && write_i && (addr_i == DATA_ADDR);
    wire data_read_w = access_i && read_i && (addr_i == DATA_ADDR);
    wire [15:0] next_index_w =
        (index_r == REG_CELL_B3) ? REG_CELL_B0 : index_r + 16'd1;
    wire cell_in_grid_w =
        (cell_col_o < columns_i) && (cell_row_o < rows_i);

    always_ff @(posedge clk_i or negedge reset_n_i) begin
        if (!reset_n_i) begin
            index_r <= 16'd0;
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
            font_we_o <= 1'b0;
            font_addr_o <= 11'd0;
            font_data_o <= 8'd0;
            font16_we_o <= 1'b0;
            font16_addr_o <= 12'd0;
            font16_data_o <= 8'd0;
            ext_format_o <= 8'd0;
            fill_start_o <= 1'b0;
            fill_count_o <= 16'd0;
            row_map_o <= identity_row_map();
        end else if (clear_i) begin
            index_r <= 16'd0;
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
            font_we_o <= 1'b0;
            font_addr_o <= 11'd0;
            font_data_o <= 8'd0;
            font16_we_o <= 1'b0;
            font16_addr_o <= 12'd0;
            font16_data_o <= 8'd0;
            ext_format_o <= 8'd0;
            fill_start_o <= 1'b0;
            fill_count_o <= 16'd0;
            row_map_o <= identity_row_map();
        end else begin
            fill_start_o <= 1'b0;
            palette_we_o <= 1'b0;
            cell_we_o <= 1'b0;
            cell_drop_o <= 1'b0;
            font_we_o <= 1'b0;
            font16_we_o <= 1'b0;

            // Advance one clock after the commit so cell_col_o names the
            // committed cell while cell_we_o is high. Saturate so a long run
            // never wraps back into the grid.
            if ((cell_we_o || cell_drop_o) && (cell_col_o != 8'hFF))
                cell_col_o <= cell_col_o + 8'd1;

            if (access_i && write_i && (addr_i == INDEX_LO_ADDR))
                index_r[7:0] <= data_i;
            if (access_i && write_i && (addr_i == INDEX_HI_ADDR))
                index_r[15:8] <= data_i;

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
                    default: begin
                        if (row_map_index_w) begin
                            row_map_o[index_r[5:0]*6 +: 6] <= data_i[5:0];
                        end else if (index_r[15:9] == 7'b0000_001) begin
                            if (!index_r[0]) begin
                                palette_low_r <= data_i;
                            end else begin
                                palette_we_o <= 1'b1;
                                palette_index_o <= index_r[8:1];
                                palette_rgb_o <= {data_i[3:0], palette_low_r};
                            end
                        end else if (index_r[15:11] == 5'b0_0010) begin
                            font_we_o <= 1'b1;
                            font_addr_o <= index_r[10:0];
                            font_data_o <= font_byte(data_i);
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
