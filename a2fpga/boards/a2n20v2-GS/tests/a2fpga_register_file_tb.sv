`timescale 1ns / 1ps

// From the repository root:
// iverilog -g2012 -s a2fpga_register_file_tb \
//     -o /tmp/a2fpga_register_file_tb.out \
//     hdl/video/a2fpga_register_file.sv \
//     boards/a2n20v2-GS/tests/a2fpga_register_file_tb.sv
// vvp /tmp/a2fpga_register_file_tb.out

module a2fpga_register_file_tb;

    logic clk = 1'b0;
    logic reset_n = 1'b0;
    logic clear = 1'b0;
    logic access = 1'b1;
    logic write = 1'b0;
    logic read = 1'b0;
    logic [15:0] addr = 16'd0;
    logic [7:0] data = 8'd0;
    logic [7:0] columns = 8'd80;
    logic [7:0] rows = 8'd45;

    wire [7:0] data_o;
    wire palette_we;
    wire [7:0] palette_index;
    wire [11:0] palette_rgb;
    wire [7:0] cursor_col;
    wire [7:0] cursor_row;
    wire [2:0] cursor_ctl;
    wire [7:0] scroll_origin;
    wire [7:0] cell_col;
    wire [7:0] cell_row;
    wire cell_we;
    wire [31:0] cell_data;
    wire cell_drop;
    wire font_we;
    wire [10:0] font_addr;
    wire [7:0] font_data;
    wire font16_we;
    wire [11:0] font16_addr;
    wire [7:0] font16_data;
    wire [7:0] ext_format;
    wire fill_start;
    wire [15:0] fill_count;
    wire [383:0] row_map;
    integer fill_starts = 0;

    integer failures = 0;
    integer palette_writes = 0;
    integer cell_writes = 0;
    integer cell_drops = 0;
    integer font_writes = 0;
    integer font16_writes = 0;
    logic [11:0] last_font16_addr;
    logic [7:0] last_font16_data;
    logic [10:0] last_font_addr;
    logic [7:0] last_font_data;
    logic [7:0] last_palette_index;
    logic [11:0] last_palette_rgb;
    logic [31:0] last_cell_data;
    logic [7:0] last_cell_col;
    logic [7:0] last_cell_row;

    always #5 clk = ~clk;

    a2fpga_register_file #(
        .BUILD_BCD(56'h20261029201155),
        .FEATURES(16'h7FFF)
    ) dut (
        .clk_i(clk),
        .reset_n_i(reset_n),
        .clear_i(clear),
        .access_i(access),
        .write_i(write),
        .read_i(read),
        .addr_i(addr),
        .data_i(data),
        .columns_i(columns),
        .rows_i(rows),
        .data_o(data_o),
        .palette_we_o(palette_we),
        .palette_index_o(palette_index),
        .palette_rgb_o(palette_rgb),
        .cursor_col_o(cursor_col),
        .cursor_row_o(cursor_row),
        .cursor_ctl_o(cursor_ctl),
        .scroll_origin_o(scroll_origin),
        .cell_col_o(cell_col),
        .cell_row_o(cell_row),
        .cell_we_o(cell_we),
        .cell_data_o(cell_data),
        .cell_drop_o(cell_drop),
        .font_we_o(font_we),
        .font_addr_o(font_addr),
        .font_data_o(font_data),
        .font16_we_o(font16_we),
        .font16_addr_o(font16_addr),
        .font16_data_o(font16_data),
        .ext_format_o(ext_format),
        .fill_start_o(fill_start),
        .fill_count_o(fill_count),
        .row_map_o(row_map)
    );

    always @(posedge clk) begin
        if (palette_we) begin
            palette_writes <= palette_writes + 1;
            last_palette_index <= palette_index;
            last_palette_rgb <= palette_rgb;
        end
        if (cell_we) begin
            cell_writes <= cell_writes + 1;
            last_cell_data <= cell_data;
            last_cell_col <= cell_col;
            last_cell_row <= cell_row;
        end
        if (cell_drop)
            cell_drops <= cell_drops + 1;
        if (font_we) begin
            font_writes <= font_writes + 1;
            last_font_addr <= font_addr;
            last_font_data <= font_data;
        end
        if (font16_we) begin
            font16_writes <= font16_writes + 1;
            last_font16_addr <= font16_addr;
            last_font16_data <= font16_data;
        end
    end

    task automatic check(input logic condition, input string message);
        if (condition !== 1'b1) begin
            $error("%s", message);
            failures = failures + 1;
        end
    endtask

    task automatic bus_write(input logic [15:0] address, input logic [7:0] value);
        begin
            @(negedge clk);
            addr = address;
            data = value;
            write = 1'b1;
            @(negedge clk);
            write = 1'b0;
        end
    endtask

    task automatic bus_read(input logic [15:0] address, output logic [7:0] value);
        begin
            @(negedge clk);
            addr = address;
            #1;
            value = data_o;
            read = 1'b1;
            @(negedge clk);
            read = 1'b0;
        end
    endtask

    task automatic set_index(input logic [15:0] index);
        begin
            bus_write(16'hC0B7, index[7:0]);
            bus_write(16'hC0BC, index[15:8]);
        end
    endtask

    function automatic logic [15:0] current_index;
        current_index = {dut_index_hi(), dut_index_lo()};
    endfunction

    // Reads the index through the bus-visible ports without side effects.
    function automatic logic [7:0] dut_index_lo;
        dut_index_lo = dut.index_r[7:0];
    endfunction
    function automatic logic [7:0] dut_index_hi;
        dut_index_hi = dut.index_r[15:8];
    endfunction

    task automatic check_identity;
        logic [7:0] expected [0:47];
        logic [7:0] value;
        integer i;
        begin
            expected = '{
                8'h41, 8'h32, 8'h46, 8'h47,       // A2FG
                8'h01,                            // format version
                8'h18,                            // mode table offset
                8'h20, 8'h26, 8'h10, 8'h29,       // build timestamp
                8'h20, 8'h11, 8'h55,
                8'hFF, 8'h7F,                     // feature bitmap
                8'h06,                            // mode count
                8'h06,                            // entry size
                8'h00, 8'h00, 8'h00, 8'h00,       // reserved $11-$17
                8'h00, 8'h00, 8'h00,
                8'h01, 8'd40, 8'd24, 8'd7, 8'd8, 8'h07,
                8'h02, 8'd80, 8'd24, 8'd7, 8'd8, 8'h07,
                8'h03, 8'd80, 8'd45, 8'd8, 8'd8, 8'h07,
                8'h05, 8'd120, 8'd67, 8'd8, 8'd8, 8'h07
            };
            set_index(16'h0000);
            for (i = 0; i < 48; i = i + 1) begin
                bus_read(16'hC0BD, value);
                if (value !== expected[i]) begin
                    $error("identity byte $%02h: got $%02h, expected $%02h",
                        i, value, expected[i]);
                    failures = failures + 1;
                end
            end
            // Last mode entry and the zero beyond the table.
            set_index(16'h0030);
            bus_read(16'hC0BD, value);
            check(value === 8'h06, "240x135 mode number");
            bus_read(16'hC0BD, value);
            check(value === 8'd240, "240x135 columns");
            bus_read(16'hC0BD, value);
            check(value === 8'd135, "240x135 rows");
            // The sixth entry: extended mode 8, 160x45 in 8x16 cells.
            set_index(16'h0036);
            bus_read(16'hC0BD, value);
            check(value === 8'h08, "160x45 mode number");
            bus_read(16'hC0BD, value);
            check(value === 8'd160, "160x45 columns");
            bus_read(16'hC0BD, value);
            check(value === 8'd45, "160x45 rows");
            bus_read(16'hC0BD, value);
            check(value === 8'd8, "160x45 cell width");
            bus_read(16'hC0BD, value);
            check(value === 8'd16, "160x45 cell height");
            bus_read(16'hC0BD, value);
            check(value === 8'h07, "160x45 mode flags");
            bus_read(16'hC0BD, value);
            check(value === 8'h00, "byte after mode table is not zero");
            check(current_index() == 16'h003D, "read did not advance the index");
        end
    endtask

    task automatic check_palette;
        begin
            set_index(16'h0200 + 16'd10);
            bus_write(16'hC0BD, 8'hBC);
            check(palette_writes == 0, "palette low byte committed early");
            bus_write(16'hC0BD, 8'h0A);
            @(negedge clk);
            check(palette_writes == 1, "palette high byte did not commit");
            check(last_palette_index === 8'd5, "palette index");
            check(last_palette_rgb === 12'hABC, "palette RGB444");
            check(current_index() == 16'h020C, "palette index did not advance");
        end
    endtask

    // The 8-row font, written through the register file: index $1000 +
    // glyph*8 + row takes a visible bitmap row with the leftmost pixel in
    // bit 7, and the font RAM receives it as it stores glyphs -- active-low,
    // the leftmost pixel in bit 0.
    task automatic check_font;
        begin
            set_index(16'h1000 + 16'h0041 * 8 + 16'd2);     // 'A', row 2
            bus_write(16'hC0BD, 8'hC1);                     // XX.....X
            @(negedge clk);
            check(font_writes == 1, "font write did not reach the font RAM");
            check(last_font_addr === 11'h20A, "font byte address");
            check(last_font_data === 8'h7C, "font byte not reversed and inverted");
            check(current_index() == 16'h120B, "font index did not advance");
            set_index(16'h17FF);                            // the last byte
            bus_write(16'hC0BD, 8'h01);
            @(negedge clk);
            check(font_writes == 2, "last font byte not written");
            check(last_font_addr === 11'h7FF, "last font byte address");
            check(last_font_data === 8'h7F, "last font byte data");
            set_index(16'h1800);                            // past the font
            bus_write(16'hC0BD, 8'hFF);
            @(negedge clk);
            check(font_writes == 2, "a write past $17FF reached the font");
        end
    endtask

    // The 16-row font: index $2000 + glyph*16 + row, the same visible-row
    // byte as the 8-row port, on its own strobe.
    task automatic check_font16;
        begin
            set_index(16'h2000 + 16'h0041 * 16 + 16'd15);   // 'A', row 15
            bus_write(16'hC0BD, 8'hC1);
            @(negedge clk);
            check(font16_writes == 1, "16-row font write did not reach its RAM");
            check(font_writes == 2, "a 16-row write strobed the 8-row font");
            check(last_font16_addr === 12'h41F, "16-row font byte address");
            check(last_font16_data === 8'h7C, "16-row byte not reversed and inverted");
            check(current_index() == 16'h2420, "16-row font index did not advance");
            set_index(16'h2FFF);                            // the last byte
            bus_write(16'hC0BD, 8'h01);
            @(negedge clk);
            check(font16_writes == 2, "last 16-row font byte not written");
            check(last_font16_addr === 12'hFFF, "last 16-row font byte address");
            set_index(16'h3000);                            // past the font
            bus_write(16'hC0BD, 8'hFF);
            @(negedge clk);
            check(font16_writes == 2, "a write past $2FFF reached the font");
        end
    endtask

    // $010A arms the extended format: a driver writes the extended mode's
    // number there before enabling format 111.  Reset and Apple Reset
    // clear it.
    task automatic check_ext_format;
        logic [7:0] value;
        begin
            check(ext_format === 8'h00, "extended format not clear at start");
            set_index(16'h010A);
            bus_write(16'hC0BD, 8'h08);
            check(ext_format === 8'h08, "extended format write");
            set_index(16'h010A);
            bus_read(16'hC0BD, value);
            check(value === 8'h08, "extended format read back");
            check(current_index() == 16'h010B, "extended format index did not advance");
        end
    endtask

    // CELL_FILL: the low byte, then the high byte starts one fill of that
    // many cells -- a single-clock fill_start_o -- and both read back.
    always @(posedge clk)
        if (fill_start)
            fill_starts = fill_starts + 1;

    task automatic check_fill;
        logic [7:0] value;
        begin
            check(fill_starts == 0 && !fill_start, "a fill started on its own");
            set_index(16'h010B);
            bus_write(16'hC0BD, 8'h9F);
            check(fill_starts == 0, "the fill count's low byte started a fill");
            bus_write(16'hC0BD, 8'h1C);
            @(negedge clk);
            check(fill_starts == 1, $sformatf("the high byte started %0d fills, want 1", fill_starts));
            check(fill_count === 16'h1C9F, "fill count");
            check(!fill_start, "fill_start_o held past one clock");
            set_index(16'h010B);
            bus_read(16'hC0BD, value);
            check(value === 8'h9F, "fill count low byte read back");
            bus_read(16'hC0BD, value);
            check(value === 8'h1C, "fill count high byte read back");
            check(fill_starts == 1, "reading the count started a fill");
        end
    endtask

    // The row map: identity from reset, written and read through $0400+n
    // with the index advancing, and identity again after Apple Reset.
    function automatic logic map_is_identity();
        for (int n = 0; n < 64; n++)
            if (row_map[n*6 +: 6] !== 6'(n))
                return 1'b0;
        return 1'b1;
    endfunction

    task automatic check_row_map;
        logic [7:0] value;
        begin
            check(map_is_identity(), "row map not identity at start");
            set_index(16'h0402);
            bus_write(16'hC0BD, 8'd40);
            bus_write(16'hC0BD, 8'd2);
            check(row_map[2*6 +: 6] === 6'd40 && row_map[3*6 +: 6] === 6'd2,
                "row map writes did not land at entries 2 and 3");
            check(row_map[4*6 +: 6] === 6'd4, "row map write spilled");
            set_index(16'h0402);
            bus_read(16'hC0BD, value);
            check(value === 8'd40, "row map entry 2 read back");
            bus_read(16'hC0BD, value);
            check(value === 8'd2, "row map entry 3 read back");
            set_index(16'h043F);
            bus_write(16'hC0BD, 8'hFF);
            check(row_map[63*6 +: 6] === 6'h3F, "row map entry 63 keeps 6 bits");
            @(negedge clk);
            clear = 1'b1;
            @(negedge clk);
            clear = 1'b0;
            check(map_is_identity(), "Apple Reset did not restore the row map");
        end
    endtask

    task automatic check_cursor_and_origin;
        logic [7:0] value;
        begin
            set_index(16'h0100);
            bus_write(16'hC0BD, 8'd12);
            bus_write(16'hC0BD, 8'd34);
            bus_write(16'hC0BD, 8'h07);
            bus_write(16'hC0BD, 8'd3);
            check(cursor_col === 8'd12, "cursor column");
            check(cursor_row === 8'd34, "cursor row");
            check(cursor_ctl === 3'b111, "cursor control");
            check(scroll_origin === 8'd3, "scroll origin");
            set_index(16'h0101);
            bus_read(16'hC0BD, value);
            check(value === 8'd34, "cursor row readback");
        end
    endtask

    task automatic check_cell_write;
        begin
            set_index(16'h0104);
            bus_write(16'hC0BD, 8'd79);
            bus_write(16'hC0BD, 8'd44);
            bus_write(16'hC0BD, 8'hC1);
            bus_write(16'hC0BD, 8'h0F);
            bus_write(16'hC0BD, 8'h00);
            check(cell_writes == 0, "cell committed before byte 3");
            bus_write(16'hC0BD, 8'h18);
            @(negedge clk);
            check(cell_writes == 1, "byte 3 did not commit the cell");
            check(last_cell_data === 32'h18000FC1, "cell data");
            check(last_cell_col === 8'd79, "cell column");
            check(last_cell_row === 8'd44, "cell row");
            check(cell_col === 8'd80, "cell column did not advance");
            check(current_index() == 16'h0106, "cell port did not wrap");

            // Column 80 of 80 is outside the grid (Review Focus 2).
            bus_write(16'hC0BD, 8'hC2);
            bus_write(16'hC0BD, 8'h0F);
            bus_write(16'hC0BD, 8'h00);
            bus_write(16'hC0BD, 8'h00);
            @(negedge clk);
            check(cell_writes == 1, "out-of-range column was written");
            check(cell_drops == 1, "out-of-range column was not dropped");

            set_index(16'h0104);
            bus_write(16'hC0BD, 8'd0);
            bus_write(16'hC0BD, 8'd45);
            bus_write(16'hC0BD, 8'h00);
            bus_write(16'hC0BD, 8'h00);
            bus_write(16'hC0BD, 8'h00);
            bus_write(16'hC0BD, 8'h00);
            @(negedge clk);
            check(cell_writes == 1, "out-of-range row was written");
            check(cell_drops == 2, "out-of-range row was not dropped");

            // CELL_COL saturates at $FF: a long run in 240x135 must never
            // wrap back into the grid and overwrite the start of the row.
            columns = 8'd240;
            rows = 8'd135;
            set_index(16'h0104);
            bus_write(16'hC0BD, 8'd254);
            bus_write(16'hC0BD, 8'd0);
            repeat (3) begin
                bus_write(16'hC0BD, 8'h00);
                bus_write(16'hC0BD, 8'h00);
                bus_write(16'hC0BD, 8'h00);
                bus_write(16'hC0BD, 8'h00);
            end
            @(negedge clk);
            check(cell_col === 8'hFF, "CELL_COL did not saturate at $FF");
            check(cell_writes == 1, "CELL_COL wrapped back into the grid");

            rows = 8'd0;
            columns = 8'd0;
            set_index(16'h0104);
            bus_write(16'hC0BD, 8'd0);
            bus_write(16'hC0BD, 8'd0);
            bus_write(16'hC0BD, 8'h00);
            bus_write(16'hC0BD, 8'h00);
            bus_write(16'hC0BD, 8'h00);
            bus_write(16'hC0BD, 8'h00);
            @(negedge clk);
            check(cell_writes == 1, "cell written while not in a text format");
            rows = 8'd45;
            columns = 8'd80;
        end
    endtask

    task automatic check_side_effects;
        logic [7:0] value;
        begin
            set_index(16'h0010);
            // A 16-bit LDA $C0BD also reads $C0BE; only $C0BD may advance.
            bus_read(16'hC0BE, value);
            check(current_index() == 16'h0010, "$C0BE read moved the index");
            bus_read(16'hC0B7, value);
            check(value === 8'h10, "$C0B7 does not read back the index");
            bus_read(16'hC0BC, value);
            check(value === 8'h00, "$C0BC does not read back the index");
            check(current_index() == 16'h0010, "index port read moved the index");
            bus_write(16'hC0BC, 8'h02);
            check(palette_writes == 1, "index write committed a palette entry");
            check(current_index() == 16'h0210, "index high write");
        end
    endtask

    task automatic check_locked;
        begin
            set_index(16'h0100);
            access = 1'b0;
            bus_write(16'hC0BD, 8'd77);
            bus_write(16'hC0B7, 8'h55);
            access = 1'b1;
            check(cursor_col === 8'd12, "locked write changed the cursor");
            check(current_index() == 16'h0100, "locked write changed the index");
        end
    endtask

    // Apple Reset arrives as a synchronous clear on the logic clock.
    task automatic check_apple_reset;
        begin
            set_index(16'h010A);
            bus_write(16'hC0BD, 8'h08);
            set_index(16'h0102);
            bus_write(16'hC0BD, 8'h07);
            bus_write(16'hC0BD, 8'd9);
            @(negedge clk);
            clear = 1'b1;
            @(negedge clk);
            clear = 1'b0;
            check(current_index() == 16'h0000, "Apple Reset did not clear the index");
            check(cursor_ctl === 3'b000, "Apple Reset did not disable the cursor");
            check(scroll_origin === 8'd0, "Apple Reset did not clear the origin");
            check(ext_format === 8'h00, "Apple Reset did not clear the extended format");
        end
    endtask

    task automatic check_reset;
        begin
            set_index(16'h010A);
            bus_write(16'hC0BD, 8'h08);
            @(negedge clk);
            reset_n = 1'b0;
            @(negedge clk);
            reset_n = 1'b1;
            check(current_index() == 16'h0000, "reset did not clear the index");
            check(cursor_ctl === 3'b000, "reset did not disable the cursor");
            check(scroll_origin === 8'd0, "reset did not clear the origin");
            check(ext_format === 8'h00, "reset did not clear the extended format");
            check(cursor_col === 8'd0 && cursor_row === 8'd0,
                "reset did not clear the cursor position");
        end
    endtask

    initial begin
        repeat (2) @(negedge clk);
        reset_n = 1'b1;

        check_identity();
        check_palette();
        check_font();
        check_font16();
        check_ext_format();
        check_fill();
        check_row_map();
        check_cursor_and_origin();
        check_cell_write();
        check_side_effects();
        check_locked();
        check_apple_reset();
        check_reset();

        if (failures == 0)
            $display("PASS: a2fpga register file");
        else
            $fatal(1, "FAIL: %0d a2fpga register file checks", failures);
        $finish;
    end

endmodule
