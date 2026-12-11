`timescale 1ns/1ps

// From the repository root:
// iverilog -g2012 -s framebuffer_aspect_map_tb \
//     -o /tmp/framebuffer_aspect_map_tb.out \
//     hdl/video/framebuffer_aspect_map.sv \
//     boards/a2n20v2-GS/tests/framebuffer_aspect_map_tb.sv
// vvp /tmp/framebuffer_aspect_map_tb.out

module framebuffer_aspect_map_tb;

    logic [10:0] source_width;
    logic [9:0] source_height;
    logic [10:0] display_x;
    logic [9:0] display_y;
    wire [10:0] gs_display_width;
    wire [9:0] gs_display_height;
    wire [10:0] gs_h_border;
    wire [9:0] gs_v_border;
    wire [9:0] gs_source_x;
    wire [8:0] gs_source_y;
    wire [1:0] gs_source_y_phase;
    wire [10:0] legacy_display_width;
    wire [9:0] legacy_display_height;
    wire [10:0] legacy_h_border;
    wire [9:0] legacy_v_border;
    wire [9:0] legacy_source_x;
    wire [8:0] legacy_source_y;
    wire [1:0] legacy_source_y_phase;
    wire [10:0] enhanced_display_width;
    wire [9:0] enhanced_display_height;
    wire [10:0] enhanced_h_border;
    wire [9:0] enhanced_v_border;
    wire [9:0] enhanced_source_x;
    wire [8:0] enhanced_source_y;
    integer failures = 0;
    integer coordinate;
    integer expected_source;

    framebuffer_aspect_map #(
        .HDMI_WIDTH(1280),
        .HDMI_HEIGHT(720),
        .H_SCALE(2),
        .GS_ASPECT_4_3(1)
    ) gs_map (
        .source_width_i(source_width),
        .source_height_i(source_height),
        .display_x_i(display_x),
        .display_y_i(display_y),
        .display_width_o(gs_display_width),
        .display_height_o(gs_display_height),
        .h_border_o(gs_h_border),
        .v_border_o(gs_v_border),
        .source_x_o(gs_source_x),
        .source_y_o(gs_source_y),
        .source_y_phase_o(gs_source_y_phase)
    );

    framebuffer_aspect_map #(
        .HDMI_WIDTH(1280),
        .HDMI_HEIGHT(720),
        .H_SCALE(2),
        .GS_ASPECT_4_3(0)
    ) legacy_map (
        .source_width_i(source_width),
        .source_height_i(source_height),
        .display_x_i(display_x),
        .display_y_i(display_y),
        .display_width_o(legacy_display_width),
        .display_height_o(legacy_display_height),
        .h_border_o(legacy_h_border),
        .v_border_o(legacy_v_border),
        .source_x_o(legacy_source_x),
        .source_y_o(legacy_source_y),
        .source_y_phase_o(legacy_source_y_phase)
    );

    framebuffer_aspect_map #(
        .HDMI_WIDTH(720),
        .HDMI_HEIGHT(480),
        .H_SCALE(1),
        .GS_ASPECT_4_3(0)
    ) enhanced_map (
        .source_width_i(source_width),
        .source_height_i(source_height),
        .display_x_i(display_x),
        .display_y_i(display_y),
        .display_width_o(enhanced_display_width),
        .display_height_o(enhanced_display_height),
        .h_border_o(enhanced_h_border),
        .v_border_o(enhanced_v_border),
        .source_x_o(enhanced_source_x),
        .source_y_o(enhanced_source_y),
        .source_y_phase_o()
    );

    task automatic check(input logic condition, input string message);
        if (condition !== 1'b1) begin
            $error("%s", message);
            failures = failures + 1;
        end
    endtask

    task automatic check_gs_mode(
        input integer width,
        input integer height,
        input integer scaled_width,
        input integer scaled_height,
        input integer left,
        input integer top,
        input logic stock_apple
    );
        begin
            source_width = width;
            source_height = height;
            display_x = 11'd0;
            display_y = 10'd0;
            #1;

            check(gs_display_width == scaled_width,
                $sformatf("width %0d scaled to %0d, expected %0d",
                    width, gs_display_width, scaled_width));
            check(gs_display_height == scaled_height,
                $sformatf("height %0d scaled to %0d, expected %0d",
                    height, gs_display_height, scaled_height));
            check(gs_h_border == left,
                $sformatf("left border was %0d, expected %0d",
                    gs_h_border, left));
            check(gs_v_border == top,
                $sformatf("top border was %0d, expected %0d",
                    gs_v_border, top));

            for (coordinate = 0; coordinate < scaled_width; coordinate++) begin
                display_x = coordinate;
                #1;
                expected_source = stock_apple ?
                    ((7 * coordinate) / 10) : ((4 * coordinate) / 5);
                check(gs_source_x == expected_source,
                    $sformatf("display x %0d mapped to %0d, expected %0d",
                        coordinate, gs_source_x, expected_source));
                check(gs_source_x < width,
                    $sformatf("display x %0d mapped outside source", coordinate));
            end

            for (coordinate = 0; coordinate < scaled_height; coordinate++) begin
                display_y = coordinate;
                #1;
                // Every source line is exactly three output rows.
                expected_source = coordinate / 3;
                check(gs_source_y == expected_source,
                    $sformatf("display y %0d mapped to %0d, expected %0d",
                        coordinate, gs_source_y, expected_source));
                check(gs_source_y_phase == coordinate % 3,
                    $sformatf("display y %0d had phase %0d, expected %0d",
                        coordinate, gs_source_y_phase, coordinate % 3));
            end

            display_x = scaled_width - 1;
            display_y = scaled_height - 1;
            #1;
            check(gs_source_x == width - 1,
                "last display column did not map to last source pixel");
            check(gs_source_y == height - 1,
                "last display line did not map to last source line");
        end
    endtask

    initial begin
        check_gs_mode(560, 192, 800, 576, 240, 72, 1'b1);
        check_gs_mode(640, 200, 800, 600, 240, 60, 1'b0);

        // Parameter-off behavior remains the original horizontal 2x and
        // vertical 2x mapping used before the GS-only opt-in.
        source_width = 11'd560;
        source_height = 10'd192;
        display_x = 11'd1119;
        display_y = 10'd383;
        #1;
        check(legacy_display_width == 1120,
            "legacy display width changed");
        check(legacy_display_height == 384,
            "legacy display height changed");
        check(legacy_h_border == 80,
            "legacy horizontal border changed");
        check(legacy_v_border == 168,
            "legacy vertical border changed");
        check(legacy_source_x == 559,
            "legacy horizontal coordinate mapping changed");
        check(legacy_source_y == 191,
            "legacy vertical coordinate mapping changed");
        check(legacy_source_y_phase == 1,
            "legacy scanline phase changed");

        // The Enhanced board does not opt in: retain its 720x480 geometry.
        display_x = 11'd559;
        #1;
        check(enhanced_display_width == 560,
            "Enhanced display width changed");
        check(enhanced_display_height == 384,
            "Enhanced display height changed");
        check(enhanced_h_border == 80,
            "Enhanced horizontal border changed");
        check(enhanced_v_border == 48,
            "Enhanced vertical border changed");
        check(enhanced_source_x == 559,
            "Enhanced horizontal coordinate mapping changed");
        check(enhanced_source_y == 191,
            "Enhanced vertical coordinate mapping changed");

        if (failures == 0) begin
            $display("PASS: GS 4:3 framebuffer aspect mapping");
            $finish;
        end

        $fatal(1, "FAIL: %0d aspect mapping check(s) failed", failures);
    end

endmodule
