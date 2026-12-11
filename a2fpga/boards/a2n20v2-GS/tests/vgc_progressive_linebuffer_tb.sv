`timescale 1ps / 1ps

module vgc_progressive_linebuffer_tb;

    localparam integer FRAME_WIDTH = 1650;
    localparam integer FRAME_HEIGHT = 750;
    localparam integer SCREEN_WIDTH = 1280;
    localparam integer SCREEN_HEIGHT = 720;

    localparam logic [7:0] BORDER_R = 8'h12;
    localparam logic [7:0] BORDER_G = 8'h34;
    localparam logic [7:0] BORDER_B = 8'h56;

    logic clk_logic;
    logic clk_pixel;
    logic reset_n;
    logic [2:0] display_mode;
    logic [4:0] crop_start_page0;
    logic [4:0] crop_start_page1;
    logic shrg_mode;

    logic generator_reset_n;
    logic producer_active;
    logic [2:0] producer_mode;
    logic [4:0] producer_crop_start_page0;
    logic [4:0] producer_crop_start_page1;
    logic pixel_clk_en;
    logic hsync;
    logic vsync;
    logic [8:0] scanline;

    logic [7:0] stream_r;
    logic [7:0] stream_g;
    logic [7:0] stream_b;
    logic stream_active;

    logic [10:0] hdmi_x;
    logic [9:0] hdmi_y;
    logic [7:0] video_r;
    logic [7:0] video_g;
    logic [7:0] video_b;
    logic mode_active;

    integer pixel_phase_ps;
    integer slow_line_enable;
    integer test_mode_value;
    integer errors;
    logic stall_stream;

    initial begin
        clk_logic = 1'b0;
        forever #9259 clk_logic = ~clk_logic;
    end

    initial begin
        pixel_phase_ps = 1733;
        if (!$value$plusargs("PIXEL_PHASE_PS=%d", pixel_phase_ps))
            pixel_phase_ps = 1733;
        clk_pixel = 1'b0;
        #(pixel_phase_ps);
        forever #6734 clk_pixel = ~clk_pixel;
    end

    initial begin
        slow_line_enable = 0;
        if (!$value$plusargs("SLOW_LINE=%d", slow_line_enable))
            slow_line_enable = 0;
    end

    vgc_progressive_linebuffer dut (
        .clk_logic_i(clk_logic),
        .clk_pixel_i(clk_pixel),
        .reset_n_i(reset_n),
        .display_mode_i(display_mode),
        .crop_start_page0_i(crop_start_page0),
        .crop_start_page1_i(crop_start_page1),
        .shrg_mode_i(shrg_mode),
        .generator_reset_n_o(generator_reset_n),
        .producer_active_o(producer_active),
        .producer_mode_o(producer_mode),
        .producer_crop_start_page0_o(producer_crop_start_page0),
        .producer_crop_start_page1_o(producer_crop_start_page1),
        .pixel_clk_en_o(pixel_clk_en),
        .hsync_o(hsync),
        .vsync_o(vsync),
        .scanline_o(scanline),
        .stream_r_i(stream_r),
        .stream_g_i(stream_g),
        .stream_b_i(stream_b),
        .stream_active_i(stream_active),
        .hdmi_x_i(hdmi_x),
        .hdmi_y_i(hdmi_y),
        .border_r_i(BORDER_R),
        .border_g_i(BORDER_G),
        .border_b_i(BORDER_B),
        .video_r_o(video_r),
        .video_g_o(video_g),
        .video_b_o(video_b),
        .mode_active_o(mode_active)
    );

    // 720p raster in the independent HDMI clock domain.
    always_ff @(posedge clk_pixel or negedge reset_n) begin
        if (!reset_n) begin
            hdmi_x <= 11'd0;
            hdmi_y <= 10'd0;
        end else if (hdmi_x == FRAME_WIDTH - 1) begin
            hdmi_x <= 11'd0;
            if (hdmi_y == FRAME_HEIGHT - 1)
                hdmi_y <= 10'd0;
            else
                hdmi_y <= hdmi_y + 10'd1;
        end else begin
            hdmi_x <= hdmi_x + 11'd1;
        end
    end

    // Deterministic RGB444 pattern. It exposes both source coordinates while
    // remaining lossless through vgc_gen's RGB888-to-RGB444 line capture.
    function automatic [11:0] source_pattern(
        input logic [8:0] source_y,
        input logic [9:0] source_x
    );
        logic [3:0] red;
        begin
            red = source_y[3:0] ^ {2'b00, source_x[9:8]};
            source_pattern = {red, source_x[7:4], source_x[3:0]};
        end
    endfunction

    logic fake_vsync_seen;
    logic fake_waiting;
    logic fake_emitting;
    logic [8:0] fake_line;
    logic [9:0] fake_x;
    integer fake_delay;
    logic [11:0] fake_rgb444;

    assign fake_rgb444 = source_pattern(fake_line, fake_x);
    assign stream_r = {fake_rgb444[11:8], 4'h0};
    assign stream_g = {fake_rgb444[7:4], 4'h0};
    assign stream_b = {fake_rgb444[3:0], 4'h0};
    assign stream_active = fake_emitting && !stall_stream;

    // Flattened behavioral producer with vgc_gen's relevant contract:
    // vsync must arm it after reset, hsync starts a delayed line, and exactly
    // 640 pixels are accepted on active && pixel_clk_en. The optional slow
    // line completes just after x=0 of its first display row, exercising the
    // row-latched readiness rule.
    always_ff @(posedge clk_logic or negedge generator_reset_n) begin
        if (!generator_reset_n) begin
            fake_vsync_seen <= 1'b0;
            fake_waiting <= 1'b0;
            fake_emitting <= 1'b0;
            fake_line <= 9'd0;
            fake_x <= 10'd0;
            fake_delay <= 0;
        end else begin
            if (vsync)
                fake_vsync_seen <= 1'b1;

            if (hsync) begin
                if (!fake_vsync_seen) begin
                    $display("FAIL: hsync preceded an accepted post-reset vsync");
                    errors = errors + 1;
                end
                if (fake_waiting || fake_emitting) begin
                    $display("FAIL: hsync arrived while fake producer busy");
                    errors = errors + 1;
                end
                fake_line <= scanline;
                fake_x <= 10'd0;
                fake_waiting <= 1'b1;
                fake_delay <= 49 +
                    ((slow_line_enable != 0 && scanline == 9'd4) ?
                     (producer_mode[2] ? 1800 : 640) : 0);
            end else if (fake_waiting) begin
                if (fake_delay == 0) begin
                    fake_waiting <= 1'b0;
                    fake_emitting <= 1'b1;
                    fake_x <= 10'd0;
                end else begin
                    fake_delay <= fake_delay - 1;
                end
            end else if (fake_emitting && pixel_clk_en) begin
                if (fake_x == 10'd639) begin
                    fake_emitting <= 1'b0;
                    fake_x <= 10'd0;
                end else begin
                    fake_x <= fake_x + 10'd1;
                end
            end
        end
    end

    integer producer_frame_count;
    integer expected_scanline;
    integer requests_in_frame;
    integer expected_requests_in_frame;

    // Check that line requests are ordered, unique, and complete once the
    // initial mode-entry frame has passed.
    always @(posedge clk_logic or negedge reset_n) begin
        if (!reset_n) begin
            producer_frame_count = 0;
            expected_scanline = 0;
            requests_in_frame = 0;
        end else begin
            if (vsync) begin
                expected_requests_in_frame =
                    producer_mode[2] ? 360 : 400;
                if ((stall_stream == 1'b0) &&
                    producer_frame_count >= 2 &&
                    requests_in_frame != expected_requests_in_frame) begin
                    $display(
                        "FAIL: producer frame %0d mode %03b requested %0d lines, expected %0d",
                        producer_frame_count, producer_mode,
                        requests_in_frame, expected_requests_in_frame
                    );
                    errors = errors + 1;
                end
                producer_frame_count = producer_frame_count + 1;
                expected_scanline = 0;
                requests_in_frame = 0;
            end
            if (hsync) begin
                if (scanline !== expected_scanline[8:0]) begin
                    $display("FAIL: expected source line %0d, got %0d",
                        expected_scanline, scanline);
                    errors = errors + 1;
                end
                expected_scanline = expected_scanline + 1;
                requests_in_frame = requests_in_frame + 1;
            end
        end
    end

    // Model the downstream pipeline that the module's +4 lookahead targets:
    // DebugOverlay stage 1, DebugOverlay stage 2, top HDMI-input register, and
    // the HDMI block's RGB capture. The HDMI raster describes the pixel one
    // position ahead of that captured RGB, hence sample_x/y = raster - 1.
    logic [7:0] overlay_r_s1;
    logic [7:0] overlay_g_s1;
    logic [7:0] overlay_b_s1;
    logic [7:0] overlay_r_s2;
    logic [7:0] overlay_g_s2;
    logic [7:0] overlay_b_s2;
    logic [7:0] top_r;
    logic [7:0] top_g;
    logic [7:0] top_b;
    logic [7:0] captured_r;
    logic [7:0] captured_g;
    logic [7:0] captured_b;
    logic [10:0] sample_x;
    logic [9:0] sample_y;
    logic [10:0] event_raster_x;
    logic [9:0] event_raster_y;
    logic sample_valid;

    always_ff @(posedge clk_pixel or negedge reset_n) begin
        if (!reset_n) begin
            overlay_r_s1 <= BORDER_R;
            overlay_g_s1 <= BORDER_G;
            overlay_b_s1 <= BORDER_B;
            overlay_r_s2 <= BORDER_R;
            overlay_g_s2 <= BORDER_G;
            overlay_b_s2 <= BORDER_B;
            top_r <= BORDER_R;
            top_g <= BORDER_G;
            top_b <= BORDER_B;
            captured_r <= BORDER_R;
            captured_g <= BORDER_G;
            captured_b <= BORDER_B;
            sample_x <= 11'd0;
            sample_y <= 10'd0;
            event_raster_x <= 11'd0;
            event_raster_y <= 10'd0;
            sample_valid <= 1'b0;
        end else begin
            overlay_r_s1 <= video_r;
            overlay_g_s1 <= video_g;
            overlay_b_s1 <= video_b;
            overlay_r_s2 <= overlay_r_s1;
            overlay_g_s2 <= overlay_g_s1;
            overlay_b_s2 <= overlay_b_s1;
            top_r <= overlay_r_s2;
            top_g <= overlay_g_s2;
            top_b <= overlay_b_s2;
            captured_r <= top_r;
            captured_g <= top_g;
            captured_b <= top_b;

            event_raster_x <= hdmi_x;
            event_raster_y <= hdmi_y;
            if (hdmi_x == 0) begin
                sample_x <= FRAME_WIDTH - 1;
                if (hdmi_y == 0)
                    sample_y <= FRAME_HEIGHT - 1;
                else
                    sample_y <= hdmi_y - 10'd1;
            end else begin
                sample_x <= hdmi_x - 11'd1;
                sample_y <= hdmi_y;
            end
            sample_valid <= 1'b1;
        end
    end

    integer sampled_frame_count;
    integer validated_pixels;
    integer source_x_expected;
    integer source_y_expected;
    integer alias_validated_pixels;
    logic [11:0] rgb444_expected;
    logic [7:0] expected_r;
    logic [7:0] expected_g;
    logic [7:0] expected_b;
    logic mode_active_previous;
    logic saw_mode_enable;
    logic saw_mode_disable;
    integer mode_enable_count;
    integer mode_disable_count;
    integer stalled_write_x;
    logic validation_fullscreen;
    logic [2:0] initial_test_mode;
    logic [2:0] switched_test_mode;
    integer fullscreen_first_pixel_checks;
    integer fullscreen_top_row_checks;
    integer fullscreen_horizontal_pair_checks;
    integer fullscreen_vertical_pair_checks;
    logic [23:0] fullscreen_even_pixel;
    logic [23:0] fullscreen_even_row [0:SCREEN_WIDTH-1];

    // Check final, physically aligned RGB after all downstream stages.
    always @(posedge clk_pixel) begin
        #1;
        if (!reset_n) begin
            sampled_frame_count = 0;
            validated_pixels = 0;
            alias_validated_pixels = 0;
            mode_active_previous = 1'b0;
            saw_mode_enable = 1'b0;
            saw_mode_disable = 1'b0;
            mode_enable_count = 0;
            mode_disable_count = 0;
            fullscreen_first_pixel_checks = 0;
            fullscreen_top_row_checks = 0;
            fullscreen_horizontal_pair_checks = 0;
            fullscreen_vertical_pair_checks = 0;
        end else if (sample_valid) begin
            if (mode_active != mode_active_previous) begin
                if ((event_raster_x != 0) ||
                    (event_raster_y != SCREEN_HEIGHT)) begin
                    $display("FAIL: mode_active changed away from first vblank pixel");
                    errors = errors + 1;
                end
                if (mode_active) begin
                    saw_mode_enable = 1'b1;
                    mode_enable_count = mode_enable_count + 1;
                end else begin
                    saw_mode_disable = 1'b1;
                    mode_disable_count = mode_disable_count + 1;
                end
                mode_active_previous = mode_active;
            end

            if ((sample_x == 0) && (sample_y == 0))
                sampled_frame_count = sampled_frame_count + 1;

            if ((sampled_frame_count == 3) &&
                (sample_x < SCREEN_WIDTH) &&
                (sample_y < SCREEN_HEIGHT)) begin
                expected_r = BORDER_R;
                expected_g = BORDER_G;
                expected_b = BORDER_B;

                if (mode_active &&
                    ((validation_fullscreen &&
                      !((slow_line_enable != 0) &&
                        (sample_y == 8))) ||
                     (!validation_fullscreen &&
                      (sample_x >= 214) && (sample_x < 1067) &&
                      (sample_y >= 60) && (sample_y < 660) &&
                      !((slow_line_enable != 0) &&
                        (sample_y == 66))))) begin
                    if (validation_fullscreen) begin
                        source_x_expected = sample_x / 2;
                        source_y_expected = sample_y / 2;
                    end else begin
                        source_x_expected =
                            (((sample_x - 214) * 3) + 1) / 4;
                        source_y_expected =
                            ((sample_y - 60) * 2) / 3;
                    end
                    rgb444_expected = source_pattern(
                        source_y_expected[8:0],
                        source_x_expected[9:0]
                    );
                    expected_r = {
                        rgb444_expected[11:8],
                        rgb444_expected[11:8]
                    };
                    expected_g = {
                        rgb444_expected[7:4],
                        rgb444_expected[7:4]
                    };
                    expected_b = {
                        rgb444_expected[3:0],
                        rgb444_expected[3:0]
                    };
                end

                if ({captured_r, captured_g, captured_b} !==
                    {expected_r, expected_g, expected_b}) begin
                    if (errors < 20)
                        $display(
                            "FAIL: frame3 (%0d,%0d) got %02x%02x%02x expected %02x%02x%02x",
                            sample_x, sample_y,
                            captured_r, captured_g, captured_b,
                            expected_r, expected_g, expected_b
                        );
                    errors = errors + 1;
                end
                validated_pixels = validated_pixels + 1;

                // Pointwise source-coordinate checking above proves the 2x
                // mapping. These independent pair checks make failures at the
                // full-screen left/top edges especially easy to diagnose.
                if (validation_fullscreen && mode_active) begin
                    if ((sample_x == 0) && (sample_y == 0))
                        fullscreen_first_pixel_checks =
                            fullscreen_first_pixel_checks + 1;
                    if (sample_y < 2)
                        fullscreen_top_row_checks =
                            fullscreen_top_row_checks + 1;

                    if (!sample_x[0]) begin
                        fullscreen_even_pixel = {
                            captured_r, captured_g, captured_b
                        };
                    end else begin
                        if ({captured_r, captured_g, captured_b} !==
                            fullscreen_even_pixel) begin
                            if (errors < 20)
                                $display(
                                    "FAIL: horizontal 2x pair split at (%0d,%0d)",
                                    sample_x, sample_y
                                );
                            errors = errors + 1;
                        end
                        fullscreen_horizontal_pair_checks =
                            fullscreen_horizontal_pair_checks + 1;
                    end

                    if (!sample_y[0]) begin
                        fullscreen_even_row[sample_x] = {
                            captured_r, captured_g, captured_b
                        };
                    end else begin
                        if (!((slow_line_enable != 0) &&
                              ((sample_y == 9))) &&
                            ({captured_r, captured_g, captured_b} !==
                             fullscreen_even_row[sample_x])) begin
                            if (errors < 20)
                                $display(
                                    "FAIL: vertical 2x pair split at (%0d,%0d)",
                                    sample_x, sample_y
                                );
                            errors = errors + 1;
                        end
                        fullscreen_vertical_pair_checks =
                            fullscreen_vertical_pair_checks + 1;
                    end
                end
            end

            // Frame 6 deliberately aliases frame 4's one-bit epoch while the
            // producer is stalled on line 0. Every visible pixel must remain
            // border; otherwise a committed tag from two frames earlier was
            // allowed to resurrect stale parity-buffer contents.
            if ((sampled_frame_count == 6) &&
                (sample_x < SCREEN_WIDTH) &&
                (sample_y < SCREEN_HEIGHT)) begin
                if (!mode_active) begin
                    if (alias_validated_pixels == 0) begin
                        $display("FAIL: alias-test frame did not enter mode");
                        errors = errors + 1;
                    end
                end else if ({captured_r, captured_g, captured_b} !==
                             {BORDER_R, BORDER_G, BORDER_B}) begin
                    if (errors < 20)
                        $display(
                            "FAIL: stale epoch tag exposed pixel at (%0d,%0d): %02x%02x%02x",
                            sample_x, sample_y,
                            captured_r, captured_g, captured_b
                        );
                    errors = errors + 1;
                end
                alias_validated_pixels = alias_validated_pixels + 1;
            end
        end
    end

    initial begin
        errors = 0;
        reset_n = 1'b0;
        test_mode_value = 1;
        if (!$value$plusargs("TEST_MODE=%d", test_mode_value))
            test_mode_value = 1;
        if ((test_mode_value != 1) && (test_mode_value != 2) &&
            (test_mode_value != 5) && (test_mode_value != 6)) begin
            $display("FAIL: TEST_MODE must be 1, 2, 5, or 6");
            $fatal(1);
        end
        initial_test_mode = test_mode_value[2:0];
        validation_fullscreen = initial_test_mode[2];
        switched_test_mode = initial_test_mode[1:0] == 2'b01 ?
            {initial_test_mode[2], 2'b10} :
            {initial_test_mode[2], 2'b01};
        display_mode = initial_test_mode;
        crop_start_page0 = 5'd3;
        crop_start_page1 = 5'd17;
        shrg_mode = 1'b1;
        stall_stream = 1'b0;

        repeat (12) @(posedge clk_logic);
        reset_n = 1'b1;

        // The initial cohort must arrive together after the first vblank.
        wait (producer_active);
        @(posedge clk_logic);
        if ({producer_mode,
             producer_crop_start_page0,
             producer_crop_start_page1} !==
            {initial_test_mode, 5'd3, 5'd17}) begin
            $display(
                "FAIL: initial producer cohort mode=%03b crops=%0d/%0d",
                producer_mode,
                producer_crop_start_page0,
                producer_crop_start_page1
            );
            errors = errors + 1;
        end

        // Change all cohort inputs in the middle of validated frame 3. None may
        // reach vgc_gen before vblank, then all must change together. Page 0's
        // out-of-range request also exercises the line-buffer clamp.
        wait (sampled_frame_count == 3);
        wait ((hdmi_y == 10'd300) && (hdmi_x > 11'd500));
        @(posedge clk_logic);
        display_mode <= switched_test_mode;
        crop_start_page0 <= 5'd31;
        crop_start_page1 <= 5'd13;

        wait ((hdmi_y == 10'd719) && (hdmi_x > 11'd1200));
        if ({producer_mode,
             producer_crop_start_page0,
             producer_crop_start_page1} !==
            {initial_test_mode, 5'd3, 5'd17}) begin
            $display(
                "FAIL: producer cohort changed before vblank: %03b %0d/%0d",
                producer_mode,
                producer_crop_start_page0,
                producer_crop_start_page1
            );
            errors = errors + 1;
        end

        wait ({producer_mode,
               producer_crop_start_page0,
               producer_crop_start_page1} ==
              {switched_test_mode, 5'd20, 5'd13});
        if (hdmi_y < SCREEN_HEIGHT) begin
            $display("FAIL: producer cohort changed during visible raster");
            errors = errors + 1;
        end

        // Validate one complete, settled frame, then stop the producer partway
        // through a line. NEWVIDEO=0 is represented by shrg_mode falling and
        // must retire the progressive display even when ENGINE_CAPTURE can no
        // longer reach pixel 639.
        wait (sampled_frame_count >= 4);
        wait (fake_emitting && (fake_x == 10'd100));
        @(negedge clk_logic);
        stall_stream = 1'b1;
        stalled_write_x = dut.write_x_r;
        repeat (12) @(posedge clk_logic);
        if (dut.write_x_r != stalled_write_x) begin
            $display(
                "FAIL: stalled producer advanced write_x from %0d to %0d",
                stalled_write_x, dut.write_x_r
            );
            errors = errors + 1;
        end

        wait ((hdmi_y == 10'd100) && (hdmi_x > 11'd500));
        @(posedge clk_logic);
        shrg_mode <= 1'b0;

        wait (saw_mode_disable);
        repeat (8) @(posedge clk_logic);
        if (producer_active || generator_reset_n || pixel_clk_en ||
            hsync || vsync) begin
            $display(
                "FAIL: NEWVIDEO=0 did not retire a stalled progressive producer"
            );
            errors = errors + 1;
        end

        // Re-enter during the disabled frame, but prevent the producer from
        // publishing any new completion. The next active frame has the same
        // one-bit epoch as the last active frame and therefore detects missing
        // per-frame tag invalidation.
        wait ((hdmi_y == 10'd100) && (hdmi_x > 11'd500));
        stall_stream = 1'b1;
        @(posedge clk_logic);
        shrg_mode <= 1'b1;

        wait (sampled_frame_count >= 7);
        repeat (20) @(posedge clk_pixel);

        if (!saw_mode_enable) begin
            $display("FAIL: progressive mode never became active");
            errors = errors + 1;
        end
        if (validated_pixels != SCREEN_WIDTH * SCREEN_HEIGHT) begin
            $display("FAIL: validated %0d visible pixels, expected %0d",
                validated_pixels, SCREEN_WIDTH * SCREEN_HEIGHT);
            errors = errors + 1;
        end
        if (alias_validated_pixels != SCREEN_WIDTH * SCREEN_HEIGHT) begin
            $display("FAIL: alias test validated %0d visible pixels, expected %0d",
                alias_validated_pixels, SCREEN_WIDTH * SCREEN_HEIGHT);
            errors = errors + 1;
        end
        if ((mode_enable_count < 2) || (mode_disable_count < 1)) begin
            $display("FAIL: mode transitions enable=%0d disable=%0d",
                mode_enable_count, mode_disable_count);
            errors = errors + 1;
        end
        if (validation_fullscreen) begin
            if (fullscreen_first_pixel_checks != 1) begin
                $display("FAIL: checked first full-screen pixel %0d times",
                    fullscreen_first_pixel_checks);
                errors = errors + 1;
            end
            if (fullscreen_top_row_checks != SCREEN_WIDTH * 2) begin
                $display("FAIL: checked %0d top-row pixels, expected %0d",
                    fullscreen_top_row_checks, SCREEN_WIDTH * 2);
                errors = errors + 1;
            end
            if (fullscreen_horizontal_pair_checks !=
                (SCREEN_WIDTH / 2) * SCREEN_HEIGHT) begin
                $display(
                    "FAIL: checked %0d horizontal pairs, expected %0d",
                    fullscreen_horizontal_pair_checks,
                    (SCREEN_WIDTH / 2) * SCREEN_HEIGHT
                );
                errors = errors + 1;
            end
            if (fullscreen_vertical_pair_checks !=
                SCREEN_WIDTH * (SCREEN_HEIGHT / 2)) begin
                $display(
                    "FAIL: checked %0d vertical pairs, expected %0d",
                    fullscreen_vertical_pair_checks,
                    SCREEN_WIDTH * (SCREEN_HEIGHT / 2)
                );
                errors = errors + 1;
            end
        end

        // top.sv connects reset_n_i to the IIgs system-reset signal.  Unlike
        // an ordinary mode change, reset must hide progressive output
        // immediately rather than waiting for the next vertical blank.
        if (!mode_active || !producer_active) begin
            $display("FAIL: reset check did not begin in progressive mode");
            errors = errors + 1;
        end
        @(negedge clk_pixel);
        reset_n = 1'b0;
        #1;
        if (mode_active || producer_active || generator_reset_n ||
            pixel_clk_en || hsync || vsync) begin
            $display(
                "FAIL: system reset left progressive display or producer active"
            );
            errors = errors + 1;
        end
        if ({video_r, video_g, video_b} !==
            {BORDER_R, BORDER_G, BORDER_B}) begin
            $display("FAIL: system reset did not restore progressive border");
            errors = errors + 1;
        end

        if (errors != 0) begin
            $display("FAIL: vgc_progressive_linebuffer (%0d errors)", errors);
            $fatal(1);
        end

        $display(
            "PASS: vgc_progressive_linebuffer mode=%0d phase=%0dps slow_line=%0d",
            test_mode_value, pixel_phase_ps, slow_line_enable
        );
        $finish;
    end

    initial begin
        #150000000000;
        $display("FAIL: timeout");
        $fatal(1);
    end

endmodule
