`timescale 1ns / 1ps

// From the repository root:
// iverilog -g2012 -s a2fpga_register_file_tb \
//     -o /tmp/a2fpga_register_file_tb.out \
//     hdl/video/a2fpga_register_file.sv \
//     boards/a2n20v2-GS/tests/a2fpga_register_file_tb.sv
// vvp /tmp/a2fpga_register_file_tb.out

module a2fpga_register_file_tb;

    logic sound_split;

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
    wire font16_we;
    wire [11:0] font16_addr;
    wire [7:0] font16_data;
    wire [7:0] ext_format;
    wire fill_start;
    wire [15:0] fill_count;
    wire [383:0] row_map;                // one of the copies, whole
    logic [17:0] rings = 0; wire [17:0] shown;
    for (genvar n = 0; n < 64; n++) assign row_map[n*6 +: 6] = dut.row_map3[n];
    logic format_reset = 1'b0;
    wire [2:0] text_over;
    wire [3:0] stream_target;
    wire [15:0] places;
    wire [20:0] probe;
    wire [11:0] pointer_x, pointer_y;
    wire [1:0] pointer_ctl;
    wire [39:0] scrolls;
    wire [5:0] layers;
    wire [38:0] page_at; wire color_we; int color_bytes = 0, color_sum = 0;
    wire live, wires, mat_we, react_we, emit_we, wire_we; wire [7:0] live_edge; wire [39:0] wave;
    wire [39:0] window;
    wire [74:0] cell_at;
    wire [31:0] line_at; wire [3:0] lines; wire line_we, line_color_we; wire [8:0] line_addr; wire [47:0] line_data;
    logic [47:0] rows_seen [0:511], colors_seen [0:511]; int row_writes = 0, color_writes = 0;
    always @(posedge clk) begin
        if (line_we) begin rows_seen[line_addr] <= line_data; row_writes++; end
        if (line_color_we) begin colors_seen[line_addr] <= line_data; color_writes++; end
    end
    wire [2:0] cells;
    wire sprite_commit, pointer_we, sprite_we;
    wire [10:0] ram_addr;
    wire [7:0] ram_data;
    always @(posedge clk) if (color_we) begin color_bytes++; color_sum += int'(ram_data) * (int'(ram_addr[7:0]) + 1); end
    integer pointer_writes = 0, sprite_writes = 0, commits = 0;
    logic [18:0] last_ram;
    always @(posedge clk) begin
        if (pointer_we) pointer_writes <= pointer_writes + 1;
        if (sprite_we) sprite_writes <= sprite_writes + 1;
        if (sprite_commit) commits <= commits + 1;
        if (pointer_we || sprite_we) last_ram <= {ram_addr, ram_data};
    end
    integer fill_starts = 0;

    integer failures = 0;
    integer palette_writes = 0;
    integer cell_writes = 0;
    integer cell_drops = 0;
    integer font16_writes = 0;
    logic [11:0] last_font16_addr;
    logic [7:0] last_font16_data;
    logic [7:0] last_palette_index;
    logic [11:0] last_palette_rgb;
    logic [31:0] last_cell_data;
    logic [7:0] last_cell_col;
    logic [7:0] last_cell_row;

    always #5 clk = ~clk;

    a2fpga_register_file #(
        .BUILD_BCD(56'h20261029201155)
    ) dut (
        .clk_i(clk),
        .reset_n_i(reset_n),
        .clear_i(clear),
        .format_reset_i(format_reset),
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
        .font16_we_o(font16_we),
        .font16_addr_o(font16_addr),
        .font16_data_o(font16_data),
        .ext_format_o(ext_format),
        .fill_start_o(fill_start),
        .fill_count_o(fill_count),
        .row_map_i(rings), .row_map_o(shown),
        .text_over_o(text_over),
        .stream_target_o(stream_target),
        .places_o(places),
        .probe_o(probe),
        .probe_i(10'h2C7),
        .hits_count_i(8'd99),
        .hits_data_i(8'h5E ^ ram_addr[7:0]),
        .sound_split_o(sound_split),
        .pointer_x_o(pointer_x),
        .pointer_y_o(pointer_y),
        .pointer_ctl_o(pointer_ctl),
        .scrolls_o(scrolls),
        .layers_o(layers), .page_at_o(page_at), .color_we_o(color_we),
        .window_o(window),
        .cell_at_o(cell_at),
        .line_at_o(line_at),
        .lines_o(lines),
        .live_o(live), .live_edge_o(live_edge), .wires_o(wires), .wave_o(wave),
        .live_mat_we_o(mat_we), .live_react_we_o(react_we), .live_emit_we_o(emit_we), .wire_we_o(wire_we),
        .line_we_o(line_we),
        .line_color_we_o(line_color_we),
        .line_addr_o(line_addr),
        .line_data_o(line_data),
        .cells_o(cells),
        .sprite_commit_o(sprite_commit),
        .pointer_we_o(pointer_we),
        .sprite_we_o(sprite_we),
        .ram_addr_o(ram_addr),
        .ram_data_o(ram_data)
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

    // The bytes the four tables were sent, summed: materials, reactions, sources, wires.
    int table_writes = 0; logic [31:0] table_sums = 0;
    always @(posedge clk) begin
        if (mat_we) begin table_writes++; table_sums[31:24] += ram_data; end
        if (react_we) begin table_writes++; table_sums[23:16] += ram_data; end
        if (emit_we) begin table_writes++; table_sums[15:8] += ram_data; end
        if (wire_we) begin table_writes++; table_sums[7:0] += ram_data; end
    end

    task automatic check_identity;
        logic [7:0] expected [0:30];
        logic [7:0] value;
        integer i;
        begin
            expected = '{
                8'h41, 8'h32, 8'h46, 8'h47,       // A2FG
                8'h01,                            // format version
                8'h18,                            // mode table offset
                8'h20, 8'h26, 8'h10, 8'h29,       // build timestamp
                8'h20, 8'h11, 8'h55,
                8'hDF, 8'hFC,                     // feature bitmap (default)
                8'h01,                            // mode count
                8'h06,                            // entry size
                8'hFF,                            // second feature byte
                8'hFF,                            // third feature byte
                8'h01,                            // fourth feature byte
                8'h00, 8'h00,                     // reserved $14-$17
                8'h00, 8'h00,
                // extended mode 8, 160x45 in 8x16 cells
                8'h08, 8'd160, 8'd45, 8'd8, 8'd16, 8'h07,
                8'h00                             // past the table
            };
            set_index(16'h0000);
            for (i = 0; i < 31; i = i + 1) begin
                bus_read(16'hC0BD, value);
                if (value !== expected[i]) begin
                    $error("identity byte $%02h: got $%02h, expected $%02h",
                        i, value, expected[i]);
                    failures = failures + 1;
                end
            end
            check(current_index() == 16'h001F, "read did not advance the index");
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

    // Index bit 14 makes $C0BC a data port until $C0B7 is written: a 16-bit
    // store there is two bytes in a row.
    task automatic check_wide;
        logic [7:0] value;
        integer before_palette, before_sprites;
        begin
            before_palette = palette_writes;
            set_index(16'h4200 + 16'd20);
            check(current_index() == 16'h0214, "bit 14 went into the index");
            bus_read(16'hC0BC, value);
            check(value === 8'h42, "the wide port does not read back");
            bus_write(16'hC0BC, 8'h21);
            bus_write(16'hC0BD, 8'h03);
            @(negedge clk);
            check(palette_writes == before_palette + 1, "wide pair did not commit an entry");
            check(last_palette_index === 8'd10 && last_palette_rgb === 12'h321, "wide pair");
            bus_write(16'hC0BC, 8'h54);
            bus_write(16'hC0BD, 8'h06);
            @(negedge clk);
            check(last_palette_index === 8'd11 && last_palette_rgb === 12'h654, "second wide pair");
            check(current_index() == 16'h0218, "wide writes did not advance the index");
            // A data byte with bit 6 or 7 set is data, not another index.
            before_sprites = sprite_writes;
            set_index(16'h7000);
            for (int i = 0; i < 8; i++) begin
                bus_write(16'hC0BC, 8'hF0 + 8'(i));
                @(negedge clk);
                check(last_ram === {11'(2 * i), 8'(8'hF0 + i)}, "wide sprite byte, even");
                bus_write(16'hC0BD, 8'h00);
                @(negedge clk);
                check(last_ram === {11'(2 * i + 1), 8'h00}, "wide sprite byte, odd");
            end
            check(sprite_writes == before_sprites + 16, "wide sprite bytes");
            check(current_index() == 16'h3010, "wide sprite index");
            // $C0B7 ends it, and $C0BC is the index again.
            bus_write(16'hC0B7, 8'h12);
            bus_write(16'hC0BC, 8'h02);
            check(current_index() == 16'h0212, "the wide port did not close");
            check(sprite_writes == before_sprites + 16, "a write after the wide port closed");
            // So does an Apple Reset.
            set_index(16'h7000);
            @(negedge clk); clear = 1'b1; @(negedge clk); clear = 1'b0;
            bus_write(16'hC0BC, 8'h01);
            check(current_index() == 16'h0100, "reset left the wide port open");
        end
    endtask

    // The font: index $2000 + glyph*16 + row takes a visible bitmap row with
    // the leftmost pixel in bit 7, and the font RAM receives it as it stores
    // glyphs -- active-low, the leftmost pixel in bit 0.
    task automatic check_font16;
        begin
            set_index(16'h2000 + 16'h0041 * 16 + 16'd15);   // 'A', row 15
            bus_write(16'hC0BD, 8'hC1);
            @(negedge clk);
            check(font16_writes == 1, "16-row font write did not reach its RAM");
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
            repeat (66) @(negedge clk);
            check(map_is_identity(), "row map not identity at start");
            set_index(16'h0402);
            bus_write(16'hC0BD, 8'd40);
            bus_write(16'hC0BD, 8'd2);
            check(row_map[2*6 +: 6] === 6'd40 && row_map[3*6 +: 6] === 6'd2,
                "row map writes did not land at entries 2 and 3");
            check(row_map[4*6 +: 6] === 6'd4, "row map write spilled");
            rings = {6'd3, 6'd2, 6'd4}; #1 check(shown === {6'd2, 6'd40, 6'd4}, "what the three readers see");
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
            repeat (66) @(negedge clk);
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
    task automatic check_sound_split;
        logic [7:0] value;
        begin
            check(sound_split === 1'b0, "the Ensoniq copy starts split");
            set_index(16'h00F0);
            bus_write(16'hC0BD, 8'h01);
            check(sound_split === 1'b1, "$00F0 did not split the Ensoniq copy");
            set_index(16'h00F0);
            bus_read(16'hC0BD, value);
            check(value == 8'h01, "$00F0 does not read back");
            @(negedge clk);
            clear = 1'b1;
            @(negedge clk);
            clear = 1'b0;
            check(sound_split === 1'b1, "Apple Reset joined the Ensoniq copy");
            set_index(16'h00F0);
            bus_write(16'hC0BD, 8'h00);
            check(sound_split === 1'b0, "$00F0 did not join the Ensoniq copy");
        end
    endtask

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

    // The picture's registers: places wait for their commit, RAM writes name
    // the byte, and a new format puts all but the pointer's shape away.
    task automatic check_picture;
        begin
            check(layers === 6'b000001, "the bitmap is not shown at power-on");
            set_index(16'h0120);
            bus_write(16'hC0BD, 8'h34); bus_write(16'hC0BD, 8'h02);
            bus_write(16'hC0BD, 8'hF0); bus_write(16'hC0BD, 8'hFF);
            check(pointer_x === 12'd0, "the pointer moved before its commit");
            bus_write(16'hC0BD, 8'h03);
            @(negedge clk);
            check({pointer_x, pointer_y, pointer_ctl} === {12'h234, 12'hFF0, 2'b11}, "the pointer's place");
            set_index(16'h0140);
            for (int k = 0; k < 8; k++) bus_write(16'hC0BD, 8'(k[0] ? 1 : 8'h10 + k));
            check(scrolls === 40'd0, "the layers moved before their commit");
            bus_write(16'hC0BD, 8'h1E);
            @(negedge clk);
            check(scrolls === {10'h116, 10'h114, 10'h112, 10'h110} && layers === 6'h1E, "the layers' places");
            bus_write(16'hC0BD, 8'h00);
            set_index(16'h0BFE);
            bus_write(16'hC0BD, 8'h5A); bus_write(16'hC0BD, 8'hA5);
            repeat (2) @(negedge clk);
            check(pointer_writes == 2 && sprite_writes == 0 && last_ram === {11'h3FF, 8'hA5}, "a pointer shape byte");
            set_index(16'h37FF);
            bus_write(16'hC0BD, 8'h3C); bus_write(16'hC0BD, 8'h3D);
            repeat (2) @(negedge clk);
            check(pointer_writes == 2 && sprite_writes == 1 && last_ram === {11'h7FF, 8'h3C}, "a sprite table byte");
            check(commits == 1, "the sprite table's commit");
            set_index(16'h0150);
            for (int k = 0; k < 4; k++) begin bus_write(16'hC0BD, 8'(8'h21 + k)); bus_write(16'hC0BD, 8'(k)); end
            for (int k = 0; k < 3; k++) begin
                bus_write(16'hC0BD, 8'(20 + k)); bus_write(16'hC0BD, 8'(9 + k));
                bus_write(16'hC0BD, 8'(8'h70 + k)); bus_write(16'hC0BD, 8'((24 + k)*8 + k + 1));
            end
            check({window, cell_at, cells} === 118'd0, "the cells moved before their commit");
            bus_write(16'hC0BD, 8'h07);
            @(negedge clk);
            check(window === {10'h324, 10'h223, 10'h122, 10'h021} && cells === 3'b111, "the cells' window");
            check(cell_at === {5'd26, 10'h372, 5'd11, 5'd22, 5'd25, 10'h271, 5'd10, 5'd21, 5'd24, 10'h170, 5'd9, 5'd20}, "where the cells start");
            set_index(16'h0168);
            bus_write(16'hC0BD, 8'h34); bus_write(16'hC0BD, 8'h12); bus_write(16'hC0BD, 8'h56); bus_write(16'hC0BD, 8'h78);
            @(negedge clk) check({line_at, lines} === 36'd0, "the rows' effects before their commit");
            set_index(16'h016C); bus_write(16'hC0BD, 8'h03);
            @(negedge clk) check(line_at === 32'h78561234 && lines === 4'b0011, "the rows' effects");
            // Rows 0 and 359 of the table, whole; row 5 but for its last byte.
            set_index(16'h8000); for (int k = 0; k < 8; k++) bus_write(16'hC0BD, 8'(8'hA0 + k));
            set_index(16'h8B38); for (int k = 0; k < 8; k++) bus_write(16'hC0BD, 8'(8'hB0 + k));
            set_index(16'h8028); for (int k = 0; k < 5; k++) bus_write(16'hC0BD, 8'(8'hC0 + k));
            repeat (2) @(negedge clk);
            check(row_writes == 2 && rows_seen[0] === 48'hA5A4A3A2A1A0 && rows_seen[359] === 48'hB5B4B3B2B1B0, "the rows' table");
            // Two of the colors, through the wide port.
            set_index(16'hCC00); bus_write(16'hC0BC, 8'h21); bus_write(16'hC0BD, 8'hF3); bus_write(16'hC0BC, 8'h54); bus_write(16'hC0BD, 8'h06);
            set_index(16'h8ECE); bus_write(16'hC0BD, 8'h87); bus_write(16'hC0BD, 8'h09);
            repeat (2) @(negedge clk);
            check(color_writes == 3 && row_writes == 2 && colors_seen[0][11:0] === 12'h321 && colors_seen[1][11:0] === 12'h654 && colors_seen[359][11:0] === 12'h987, "the rows' colors");
            // The page's place, all six at its commit; and the blitter's table.
            set_index(16'h0178);
            bus_write(16'hC0BD, 8'hFE); bus_write(16'hC0BD, 8'h04); bus_write(16'hC0BD, 8'hC5); bus_write(16'hC0BD, 8'h02); bus_write(16'hC0BD, 8'h67); bus_write(16'hC0BD, 8'h02);
            @(negedge clk) check(page_at === 39'd0, "the page moved before its commit");
            bus_write(16'hC0BD, 8'h4F);
            @(negedge clk) check(page_at === {2'b11, 4'h4, 2'b11, 10'h267, 10'h2C5, 11'h4FE}, "the page's place, three times as large");
            begin
                logic [7:0] v;
                set_index(16'h017E); bus_read(16'hC0BD, v); check(v === 8'h4F, "PAGE_AT does not read back");
                set_index(16'h0013); bus_read(16'hC0BD, v); check(v === 8'h01, "the fourth feature byte");
                set_index(16'h017E); bus_write(16'hC0BD, 8'h47);
                @(negedge clk) check(page_at === {2'b01, 4'h4, 2'b11, 10'h267, 10'h2C5, 11'h4FE}, "and not");
                set_index(16'h017E); bus_write(16'hC0BD, 8'h08);
                @(negedge clk) check(page_at === {2'b10, 4'h0, 2'b00, 10'h267, 10'h2C5, 11'h4FE}, "alone");
            end
            set_index(16'h0600); for (int k = 0; k < 256; k++) bus_write(16'hC0BD, 8'(k == 0 ? 3 : k == 255 ? 1 : 0));
            bus_write(16'hC0BD, 8'h55);
            repeat (2) @(negedge clk);
            check(color_bytes == 256 && color_sum == 3 + 256, "the blitter's table");
            // The living layer, the wires, and the ends of their tables.
            set_index(16'h0170); for (int k = 0; k < 8; k++) bus_write(16'hC0BD, 8'(8'h81 + 2*k));
            @(negedge clk) check(live && live_edge === 8'h83 && wires && wave === 40'h878F8D8B89, "the living layer and the wires");
            check(table_writes == 0, "a table was written by them");
            set_index(16'h017F); bus_write(16'hC0BD, 8'h11); bus_write(16'hC0BD, 8'h12);
            set_index(16'h01FF); bus_write(16'hC0BD, 8'h13);
            set_index(16'h8FFF); bus_write(16'hC0BD, 8'h14); bus_write(16'hC0BD, 8'h15);
            set_index(16'h90FF); bus_write(16'hC0BD, 8'h16); bus_write(16'hC0BD, 8'h17);
            set_index(16'h917F); bus_write(16'hC0BD, 8'h18); bus_write(16'hC0BD, 8'h19);
            set_index(16'h91FF); bus_write(16'hC0BD, 8'h1A); bus_write(16'hC0BD, 8'h1B);
            set_index(16'h92FF); bus_write(16'hC0BD, 8'h1C); bus_write(16'hC0BD, 8'h1D);
            repeat (2) @(negedge clk);
            check(table_writes == 8 && table_sums === 32'h25_2B_2F_37, "the four tables");
            set_index(16'h010D); bus_write(16'hC0BD, 8'h05);
            set_index(16'h0130); bus_write(16'hC0BD, 8'h08); bus_write(16'hC0BD, 8'h9C); bus_write(16'hC0BD, 8'h3D);
            @(negedge clk);
            check(text_over === 3'b101 && stream_target === 4'd8 && places === 16'h3D9C, "text over, the stream's target and the movable page's places");
            // The probe, all four at the last; and what is found.
            set_index(16'h0134);
            bus_write(16'hC0BD, 8'hFE); bus_write(16'hC0BD, 8'h04); bus_write(16'hC0BD, 8'hC5);
            @(negedge clk) check(probe === 21'd0, "the probe moved before its commit");
            bus_write(16'hC0BD, 8'h02);
            @(negedge clk) check(probe === {10'h2C5, 11'h4FE}, "the probe's place");
            begin
                logic [7:0] v [0:3];
                for (int k = 0; k < 3; k++) bus_read(16'hC0BD, v[k]);
                set_index(16'h39A3); repeat (3) @(negedge clk); bus_read(16'hC0BD, v[3]);
                check({v[0], v[1], v[2], v[3]} === {8'd99, 8'hC7, 8'h02, 8'h5E ^ 8'hA3}, "what was found");
            end
            @(negedge clk) format_reset = 1'b1;
            @(negedge clk) format_reset = 1'b0;
            check(page_at === 39'd0, "the page's place after a format change");
            check({text_over, stream_target, places, pointer_ctl, scrolls, layers, window, cell_at, cells, line_at, lines, live, live_edge, wires, wave} === {3'd0, 4'd0, 16'd0, 2'd0, 40'd0, 6'd1, 204'd0}, "a new format did not put them away");
        end
    endtask

    initial begin
        repeat (2) @(negedge clk);
        reset_n = 1'b1;
        check_picture();

        check_identity();
        check_palette();
        check_font16();
        check_ext_format();
        check_fill();
        check_row_map();
        check_cursor_and_origin();
        check_cell_write();
        check_side_effects();
        check_locked();
        check_sound_split();
        check_wide();
        check_apple_reset();
        check_reset();

        if (failures == 0)
            $display("PASS: a2fpga register file");
        else
            $fatal(1, "FAIL: %0d a2fpga register file checks", failures);
        $finish;
    end

endmodule
