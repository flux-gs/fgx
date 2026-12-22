`timescale 1ns / 1ps

// From the repository root:
// iverilog -g2012 -s enhanced_text_attributes_tb \
//     -o /tmp/enhanced_text_attributes_tb.out \
//     hdl/video/enhanced_text_attributes.sv \
//     boards/a2n20v2-GS/tests/enhanced_text_attributes_tb.sv
// vvp /tmp/enhanced_text_attributes_tb.out

module enhanced_text_attributes_tb;

    localparam logic [7:0] BOLD      = 8'h08;
    localparam logic [7:0] UNDERLINE = 8'h10;
    localparam logic [7:0] INVERSE   = 8'h20;
    localparam logic [7:0] BLINK     = 8'h40;
    localparam logic [7:0] FG        = 8'h1F;
    localparam logic [7:0] BG        = 8'h02;

    logic [7:0] font_row = 8'b0000_0100;
    logic [2:0] glyph_x = 3'd0;
    logic [3:0] glyph_y = 4'd0;
    logic tall = 1'b0;
    logic [7:0] flags = 8'h00;
    logic blink_off = 1'b0;
    logic cursor_here = 1'b0;
    logic cursor_hidden = 1'b0;
    logic cursor_underline = 1'b0;
    wire glyph_on;
    wire [7:0] fg;
    wire [7:0] bg;

    integer failures = 0;

    enhanced_text_attributes dut (
        .font_row_i(font_row),
        .glyph_x_i(glyph_x),
        .glyph_y_i(glyph_y),
        .tall_i(tall),
        .flags_i(flags),
        .fg_i(FG),
        .bg_i(BG),
        .blink_off_i(blink_off),
        .cursor_here_i(cursor_here),
        .cursor_hidden_i(cursor_hidden),
        .cursor_underline_i(cursor_underline),
        .glyph_on_o(glyph_on),
        .fg_o(fg),
        .bg_o(bg)
    );

    task automatic expect_pixel(
        input logic [7:0] cell_flags,
        input integer x,
        input integer y,
        input logic expected_on,
        input logic expected_swapped,
        input string message
    );
        begin
            flags = cell_flags;
            glyph_x = x[2:0];
            glyph_y = y[3:0];
            #1;
            if (glyph_on !== expected_on) begin
                $error("%s: glyph_on=%0b, expected %0b", message, glyph_on, expected_on);
                failures = failures + 1;
            end
            if ((fg !== (expected_swapped ? BG : FG)) ||
                (bg !== (expected_swapped ? FG : BG))) begin
                $error("%s: colors fg=%02h bg=%02h", message, fg, bg);
                failures = failures + 1;
            end
        end
    endtask

    initial begin
        // Plain glyph: only stored column 2 is lit.
        expect_pixel(8'h00, 2, 0, 1'b1, 1'b0, "plain x=2");
        expect_pixel(8'h00, 3, 0, 1'b0, 1'b0, "plain x=3");

        // Bold ORs the glyph with itself shifted one pixel right.
        expect_pixel(BOLD, 3, 0, 1'b1, 1'b0, "bold x=3");
        expect_pixel(BOLD, 2, 0, 1'b1, 1'b0, "bold x=2");
        expect_pixel(BOLD, 4, 0, 1'b0, 1'b0, "bold x=4");
        font_row = 8'b1000_0000;
        expect_pixel(BOLD, 0, 0, 1'b0, 1'b0, "bold x=0 does not wrap");
        font_row = 8'b0100_0000;
        expect_pixel(BOLD | 8'h04, 7, 0, 1'b1, 1'b0, "bold reaches column 7");
        expect_pixel(8'h00, 7, 0, 1'b0, 1'b0, "column 7 off without flag 2");
        font_row = 8'b0000_0100;

        // Underline lights glyph rows 6 and 7 across the whole cell.
        expect_pixel(UNDERLINE, 0, 6, 1'b1, 1'b0, "underline row 6");
        expect_pixel(UNDERLINE, 5, 7, 1'b1, 1'b0, "underline row 7");
        expect_pixel(UNDERLINE, 0, 5, 1'b0, 1'b0, "underline row 5");

        // Blink hides every lit pixel, underline and bold included.
        blink_off = 1'b1;
        expect_pixel(BLINK, 2, 0, 1'b0, 1'b0, "blink hidden x=2");
        expect_pixel(BLINK | UNDERLINE | BOLD, 0, 7, 1'b0, 1'b0,
            "blink hides underline");
        expect_pixel(8'h00, 2, 0, 1'b1, 1'b0, "blink phase leaves plain cells");
        blink_off = 1'b0;
        expect_pixel(BLINK, 2, 0, 1'b1, 1'b0, "blink visible phase");

        // Inverse swaps foreground and background.
        expect_pixel(INVERSE, 2, 0, 1'b1, 1'b1, "inverse lit pixel");
        expect_pixel(INVERSE, 3, 0, 1'b0, 1'b1, "inverse unlit pixel");

        // Block cursor swaps colors again, on top of inverse.
        cursor_here = 1'b1;
        expect_pixel(8'h00, 3, 0, 1'b0, 1'b1, "block cursor swaps");
        expect_pixel(INVERSE, 3, 0, 1'b0, 1'b0, "block cursor on inverse");
        cursor_hidden = 1'b1;
        expect_pixel(8'h00, 3, 0, 1'b0, 1'b0, "hidden cursor has no effect");
        cursor_hidden = 1'b0;

        // Underline cursor lights rows 6-7 without swapping colors.
        cursor_underline = 1'b1;
        expect_pixel(8'h00, 0, 7, 1'b1, 1'b0, "underline cursor row 7");
        expect_pixel(8'h00, 3, 0, 1'b0, 1'b0, "underline cursor row 0");
        cursor_hidden = 1'b1;
        expect_pixel(8'h00, 0, 7, 1'b0, 1'b0, "hidden underline cursor");
        cursor_hidden = 1'b0;
        cursor_underline = 1'b0;
        cursor_here = 1'b0;

        // 8x16 cells: underline and the underline cursor light rows 14
        // and 15, and rows 6 and 7 are ordinary glyph rows.
        tall = 1'b1;
        expect_pixel(UNDERLINE, 0, 14, 1'b1, 1'b0, "tall underline row 14");
        expect_pixel(UNDERLINE, 5, 15, 1'b1, 1'b0, "tall underline row 15");
        expect_pixel(UNDERLINE, 0, 13, 1'b0, 1'b0, "tall underline row 13");
        expect_pixel(UNDERLINE, 0, 6, 1'b0, 1'b0, "tall underline row 6");
        expect_pixel(UNDERLINE, 0, 7, 1'b0, 1'b0, "tall underline row 7");
        cursor_here = 1'b1;
        cursor_underline = 1'b1;
        expect_pixel(8'h00, 0, 15, 1'b1, 1'b0, "tall underline cursor row 15");
        expect_pixel(8'h00, 0, 7, 1'b0, 1'b0, "tall underline cursor row 7");
        cursor_underline = 1'b0;
        expect_pixel(8'h00, 3, 12, 1'b0, 1'b1, "tall block cursor swaps");
        cursor_here = 1'b0;
        tall = 1'b0;

        // Bit 7 is reserved and changes nothing.
        expect_pixel(8'h80, 2, 0, 1'b1, 1'b0, "reserved bit 7 x=2");
        expect_pixel(8'h80, 3, 6, 1'b0, 1'b0, "reserved bit 7 row 6");

        if (failures == 0)
            $display("PASS: enhanced text attributes");
        else
            $fatal(1, "FAIL: %0d enhanced text attribute checks", failures);
        $finish;
    end

endmodule
