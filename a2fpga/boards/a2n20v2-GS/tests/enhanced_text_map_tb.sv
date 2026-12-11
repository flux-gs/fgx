`timescale 1ns / 1ps

// From the repository root:
// iverilog -g2012 -s enhanced_text_map_tb \
//     -o /tmp/enhanced_text_map_tb.out \
//     hdl/video/enhanced_text_map.sv \
//     boards/a2n20v2-GS/tests/enhanced_text_map_tb.sv
// vvp /tmp/enhanced_text_map_tb.out

module enhanced_text_map_tb;

    logic [2:0] mode = 3'd0;
    logic [10:0] x = 11'd0;
    logic [9:0] y = 10'd0;
    wire active;
    wire [7:0] cell_column;
    wire [7:0] cell_row;
    wire [2:0] glyph_x;
    wire [3:0] glyph_y;

    integer failures = 0;
    integer px;
    integer py;
    integer source;
    integer expected_active;
    integer expected_column;
    integer expected_row;
    integer expected_glyph_x;
    integer expected_glyph_y;
    integer active_x_count;
    integer active_y_count;

    enhanced_text_map dut (
        .mode_i(mode),
        .x_i(x),
        .y_i(y),
        .active_o(active),
        .cell_column_o(cell_column),
        .cell_row_o(cell_row),
        .glyph_x_o(glyph_x),
        .glyph_y_o(glyph_y)
    );

    // The overlay's instance: 111 is its "none", never a tall mode.
    wire overlay_active;
    wire [7:0] overlay_row;
    enhanced_text_map #(.TALL_CELLS(1'b0)) overlay_dut (
        .mode_i(mode),
        .x_i(x),
        .y_i(y),
        .active_o(overlay_active),
        .cell_column_o(),
        .cell_row_o(overlay_row),
        .glyph_x_o(),
        .glyph_y_o()
    );

    logic [7:0] ring_row_in = 8'd0;
    logic [7:0] ring_origin = 8'd0;
    wire [7:0] ring_rows;
    wire [7:0] ring_columns;
    wire [7:0] ring_row_out;

    enhanced_text_ring_row ring (
        .mode_i(mode),
        .row_i(ring_row_in),
        .origin_i(ring_origin),
        .rows_o(ring_rows),
        .columns_o(ring_columns),
        .ring_row_o(ring_row_out)
    );

    task automatic check(
        input logic condition,
        input string message
    );
        if (condition !== 1'b1) begin
            $error("%s", message);
            failures = failures + 1;
        end
    endtask

    task automatic check_mode(
        input logic [2:0] checked_mode,
        input integer expected_columns,
        input integer expected_rows
    );
        begin
            mode = checked_mode;
            active_x_count = 0;
            active_y_count = 0;

            // Exhaust the complete encoded horizontal coordinate range at a
            // vertically active coordinate. This includes HDMI blanking as
            // well as every visible column.
            y = 10'd360;
            for (px = 0; px < 2048; px = px + 1) begin
                x = px;
                #1;
                case (checked_mode)
                    3'b001: begin
                        // 280 dots in the shared 800-pixel Apple window.
                        expected_active = (px >= 240) && (px < 1040);
                        source = ((7 * (px - 240)) / 10) >> 1;
                        expected_column = source / 7;
                        expected_glyph_x = source % 7;
                    end
                    3'b010: begin
                        // 560 dots in the shared 800-pixel Apple window.
                        expected_active = (px >= 240) && (px < 1040);
                        source = (7 * (px - 240)) / 10;
                        expected_column = source / 7;
                        expected_glyph_x = source % 7;
                    end
                    3'b011: begin
                        expected_active = px < 1280;
                        source = px >> 1;
                        expected_column = source >> 3;
                        expected_glyph_x = source & 7;
                    end
                    3'b111: begin
                        // 160x45 in 8x16 cells: 1x.
                        expected_active = px < 1280;
                        source = px;
                        expected_column = source >> 3;
                        expected_glyph_x = source & 7;
                    end
                    3'b101: begin
                        expected_active = px < 1280;
                        source = (3 * px + 1) >> 2;
                        expected_column = source >> 3;
                        expected_glyph_x = source & 7;
                    end
                    default: begin
                        expected_active = px < 1280;
                        source = (3 * px + 1) >> 1;
                        expected_column = source >> 3;
                        expected_glyph_x = source & 7;
                    end
                endcase

                if (expected_active) begin
                    active_x_count = active_x_count + 1;
                    check(active, "active HDMI column was rejected");
                    check(cell_column == expected_column,
                        "cell column mapping mismatch");
                    check(glyph_x == expected_glyph_x,
                        "glyph column mapping mismatch");
                    check(cell_column < expected_columns,
                        "cell column exceeded mode width");
                end else begin
                    check(!active, "border HDMI column was accepted");
                    check((cell_column == 0) && (cell_row == 0) &&
                        (glyph_x == 0) && (glyph_y == 0),
                        "inactive HDMI column did not produce zero coordinates");
                end
            end

            // Exhaust the complete encoded vertical coordinate range at a
            // horizontally active coordinate, including HDMI blanking.
            x = 11'd640;
            for (py = 0; py < 1024; py = py + 1) begin
                y = py;
                #1;
                case (checked_mode)
                    3'b001, 3'b010: begin
                        expected_active = (py >= 72) && (py < 648);
                        source = (py - 72) / 3;
                        expected_row = source >> 3;
                        expected_glyph_y = source & 7;
                    end
                    3'b011: begin
                        expected_active = py < 720;
                        source = py >> 1;
                        expected_row = source >> 3;
                        expected_glyph_y = source & 7;
                    end
                    3'b111: begin
                        expected_active = py < 720;
                        source = py;
                        expected_row = source >> 4;
                        expected_glyph_y = source & 15;
                    end
                    3'b101: begin
                        source = (3 * py + 1) >> 2;
                        expected_active = (py < 720) &&
                            (source >= 2) && (source < 538);
                        source = source - 2;
                        expected_row = source >> 3;
                        expected_glyph_y = source & 7;
                    end
                    default: begin
                        expected_active = py < 720;
                        source = (3 * py + 1) >> 1;
                        expected_row = source >> 3;
                        expected_glyph_y = source & 7;
                    end
                endcase

                if (expected_active) begin
                    active_y_count = active_y_count + 1;
                    check(active, "active HDMI row was rejected");
                    check(cell_row == expected_row,
                        "cell row mapping mismatch");
                    check(glyph_y == expected_glyph_y,
                        "glyph row mapping mismatch");
                    check(cell_row < expected_rows,
                        "cell row exceeded mode height");
                end else begin
                    check(!active, "border HDMI row was accepted");
                    check((cell_column == 0) && (cell_row == 0) &&
                        (glyph_x == 0) && (glyph_y == 0),
                        "inactive HDMI row did not produce zero coordinates");
                end
            end

            case (checked_mode)
                3'b001, 3'b010: begin
                    check(active_x_count == 800,
                        "stock text horizontal active width was not 800");
                    check(active_y_count == 576,
                        "stock text vertical active height was not 576");
                end
                3'b011: begin
                    check(active_x_count == 1280,
                        "80x45 did not fill the HDMI width");
                    check(active_y_count == 720,
                        "80x45 did not fill the HDMI height");
                end
                3'b111: begin
                    check(active_x_count == 1280,
                        "160x45 did not fill the HDMI width");
                    check(active_y_count == 720,
                        "160x45 did not fill the HDMI height");
                end
                3'b101: begin
                    check(active_x_count == 1280,
                        "120x67 did not fill the HDMI width");
                    check(active_y_count == 714,
                        "120x67 did not have symmetric three-row borders");
                end
                default: begin
                    check(active_x_count == 1280,
                        "240x135 did not fill the HDMI width");
                    check(active_y_count == 720,
                        "240x135 did not fill the HDMI height");
                end
            endcase
        end
    endtask

    task automatic check_ring(
        input logic [2:0] format,
        input integer origin,
        input integer row,
        input integer expected
    );
        begin
            mode = format;
            ring_origin = origin[7:0];
            ring_row_in = row[7:0];
            #1;
            if (ring_row_out !== expected[7:0]) begin
                $error("ring row mode %0d origin %0d row %0d: got %0d, expected %0d",
                    format, origin, row, ring_row_out, expected);
                failures = failures + 1;
            end
        end
    endtask

    task automatic check_geometry(
        input logic [2:0] format,
        input integer columns,
        input integer rows
    );
        begin
            mode = format;
            #1;
            check((ring_columns == columns) && (ring_rows == rows),
                "ring geometry columns/rows mismatch");
        end
    endtask

    task automatic check_ring_row;
        begin
            check_geometry(3'b001, 40, 24);
            check_geometry(3'b010, 80, 24);
            check_geometry(3'b011, 80, 45);
            check_geometry(3'b101, 120, 67);
            check_geometry(3'b110, 240, 135);
            check_geometry(3'b000, 0, 0);
            check_geometry(3'b100, 0, 0);
            check_geometry(3'b111, 160, 45);
            check_ring(3'b111, 0, 0, 0);
            check_ring(3'b111, 44, 1, 0);
            check_ring(3'b111, 10, 44, 9);
            check_ring(3'b011, 0, 0, 0);
            check_ring(3'b011, 44, 1, 0);
            check_ring(3'b011, 10, 44, 9);
            check_ring(3'b011, 44, 44, 43);
            check_ring(3'b110, 134, 134, 133);
            check_ring(3'b101, 66, 0, 66);
            // A stale origin from a taller mode acts as zero.
            check_ring(3'b010, 100, 5, 5);
            check_ring(3'b010, 24, 5, 5);
            check_ring(3'b010, 23, 1, 0);
        end
    endtask

    initial begin
        check_ring_row();
        check_mode(3'b001, 40, 24);
        check_mode(3'b010, 80, 24);
        check_mode(3'b011, 80, 45);
        check_mode(3'b101, 120, 67);
        check_mode(3'b110, 240, 135);
        check_mode(3'b111, 160, 45);

        mode = 3'b000;
        x = 11'd640;
        y = 10'd360;
        #1;
        check(!active, "indexed format was decoded as text");

        mode = 3'b100;
        #1;
        check(!active, "indexed palette-auto alias was decoded as text");

        // Without tall cells, 111 decodes as nothing at all.
        mode = 3'b111;
        x = 11'd640;
        y = 10'd360;
        #1;
        check(!overlay_active, "an instance without tall cells decoded 111");
        mode = 3'b011;
        #1;
        check(overlay_active && (overlay_row == 8'd22),
            "an instance without tall cells lost 80x45");

        if (failures == 0) begin
            $display("PASS: all six enhanced text coordinate maps");
            $finish;
        end

        $fatal(1, "FAIL: %0d enhanced text map check(s) failed", failures);
    end

endmodule
