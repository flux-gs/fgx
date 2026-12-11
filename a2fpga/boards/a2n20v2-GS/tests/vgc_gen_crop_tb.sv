`timescale 1ns/1ps

// From the repository root:
// iverilog -g2012 -DVGC_GEN_MAP_ONLY -s vgc_gen_crop_tb \
//     -o /tmp/vgc_gen_crop_tb.out \
//     hdl/video/vgc_gen.sv \
//     boards/a2n20v2-GS/tests/vgc_gen_crop_tb.sv
// vvp /tmp/vgc_gen_crop_tb.out

module vgc_gen_crop_tb;

    localparam logic [2:0] MODE_STANDARD        = 3'b000;
    localparam logic [2:0] MODE_ALTERNATING    = 3'b001;
    localparam logic [2:0] MODE_STACKED        = 3'b010;
    localparam logic [2:0] MODE_ALT_CROP_360   = 3'b101;
    localparam logic [2:0] MODE_STACK_CROP_360 = 3'b110;

    logic [2:0] display_mode = MODE_STANDARD;
    logic standard_bank = 1'b1;
    logic [4:0] crop_start_page0 = 5'd0;
    logic [4:0] crop_start_page1 = 5'd0;
    logic [8:0] scanline = 9'd0;

    wire scanline_valid;
    wire bank;
    wire [7:0] physical_line;

    integer failures = 0;

    vgc_source_row_mapper dut (
        .display_mode_i(display_mode),
        .standard_bank_i(standard_bank),
        .crop_start_page0_i(crop_start_page0),
        .crop_start_page1_i(crop_start_page1),
        .scanline_i(scanline),
        .scanline_valid_o(scanline_valid),
        .bank_o(bank),
        .physical_line_o(physical_line)
    );

    task automatic check(input logic condition, input string message);
        if (condition !== 1'b1) begin
            $error("%s", message);
            failures = failures + 1;
        end
    endtask

    task automatic check_visible_line(
        input logic [2:0] mode,
        input logic [4:0] crop0,
        input logic [4:0] crop1,
        input logic [8:0] logical_line,
        input logic expected_bank,
        input logic [7:0] expected_physical_line
    );
        begin
            display_mode = mode;
            standard_bank = expected_bank;
            crop_start_page0 = crop0;
            crop_start_page1 = crop1;
            scanline = logical_line;
            #1;

            check(
                scanline_valid,
                $sformatf(
                    "mode %03b line %0d was not accepted",
                    mode,
                    logical_line
                )
            );
            check(
                bank == expected_bank,
                $sformatf(
                    "mode %03b line %0d selected bank %0d, expected %0d",
                    mode,
                    logical_line,
                    bank,
                    expected_bank
                )
            );
            check(
                physical_line == expected_physical_line,
                $sformatf(
                    "mode %03b line %0d mapped to row %0d, expected %0d",
                    mode,
                    logical_line,
                    physical_line,
                    expected_physical_line
                )
            );
        end
    endtask

    task automatic check_rejected_line(
        input logic [2:0] mode,
        input logic [8:0] logical_line
    );
        begin
            display_mode = mode;
            standard_bank = 1'b1;
            crop_start_page0 = 5'd0;
            crop_start_page1 = 5'd0;
            scanline = logical_line;
            #1;

            check(
                !scanline_valid,
                $sformatf(
                    "mode %03b incorrectly accepted line %0d",
                    mode,
                    logical_line
                )
            );
        end
    endtask

    initial begin
        // Standard and reserved modes keep the legacy E1, 200-row behavior.
        check_visible_line(
            MODE_STANDARD, 5'd0, 5'd0, 9'd0, 1'b1, 8'd0
        );
        check_visible_line(
            MODE_STANDARD, 5'd0, 5'd0, 9'd199, 1'b1, 8'd199
        );
        check_rejected_line(MODE_STANDARD, 9'd200);
        check_visible_line(
            MODE_STANDARD, 5'd0, 5'd0, 9'd42, 1'b0, 8'd42
        );
        check_visible_line(3'b111, 5'd0, 5'd0, 9'd199, 1'b1, 8'd199);
        check_rejected_line(3'b111, 9'd200);

        // Existing 400-line modes must retain their exact endpoint mappings.
        check_visible_line(
            MODE_ALTERNATING, 5'd0, 5'd0, 9'd0, 1'b0, 8'd0
        );
        check_visible_line(
            MODE_ALTERNATING, 5'd0, 5'd0, 9'd1, 1'b1, 8'd0
        );
        check_visible_line(
            MODE_ALTERNATING, 5'd0, 5'd0, 9'd398, 1'b0, 8'd199
        );
        check_visible_line(
            MODE_ALTERNATING, 5'd0, 5'd0, 9'd399, 1'b1, 8'd199
        );
        check_rejected_line(MODE_ALTERNATING, 9'd400);

        check_visible_line(
            MODE_STACKED, 5'd0, 5'd0, 9'd0, 1'b0, 8'd0
        );
        check_visible_line(
            MODE_STACKED, 5'd0, 5'd0, 9'd199, 1'b0, 8'd199
        );
        check_visible_line(
            MODE_STACKED, 5'd0, 5'd0, 9'd200, 1'b1, 8'd0
        );
        check_visible_line(
            MODE_STACKED, 5'd0, 5'd0, 9'd399, 1'b1, 8'd199
        );
        check_rejected_line(MODE_STACKED, 9'd400);

        // Alternating 360 mode independently crops each page before weaving.
        check_visible_line(
            MODE_ALT_CROP_360, 5'd5, 5'd20, 9'd0, 1'b0, 8'd5
        );
        check_visible_line(
            MODE_ALT_CROP_360, 5'd5, 5'd20, 9'd1, 1'b1, 8'd20
        );
        check_visible_line(
            MODE_ALT_CROP_360, 5'd5, 5'd20, 9'd358, 1'b0, 8'd184
        );
        check_visible_line(
            MODE_ALT_CROP_360, 5'd5, 5'd20, 9'd359, 1'b1, 8'd199
        );
        check_rejected_line(MODE_ALT_CROP_360, 9'd360);

        // Stacked 360 mode maps two independently cropped 180-row halves.
        check_visible_line(
            MODE_STACK_CROP_360, 5'd20, 5'd3, 9'd0, 1'b0, 8'd20
        );
        check_visible_line(
            MODE_STACK_CROP_360, 5'd20, 5'd3, 9'd179, 1'b0, 8'd199
        );
        check_visible_line(
            MODE_STACK_CROP_360, 5'd20, 5'd3, 9'd180, 1'b1, 8'd3
        );
        check_visible_line(
            MODE_STACK_CROP_360, 5'd20, 5'd3, 9'd359, 1'b1, 8'd182
        );
        check_rejected_line(MODE_STACK_CROP_360, 9'd360);

        // Defensive local clamp: invalid control starts cannot exceed row 199.
        check_visible_line(
            MODE_ALT_CROP_360, 5'd31, 5'd31, 9'd358, 1'b0, 8'd199
        );
        check_visible_line(
            MODE_STACK_CROP_360, 5'd31, 5'd31, 9'd359, 1'b1, 8'd199
        );

        if (failures == 0) begin
            $display("PASS: VGC 360-row crop mappings and legacy endpoints");
        end else begin
            $fatal(1, "FAIL: %0d VGC crop mapping checks failed", failures);
        end

        $finish;
    end

endmodule
