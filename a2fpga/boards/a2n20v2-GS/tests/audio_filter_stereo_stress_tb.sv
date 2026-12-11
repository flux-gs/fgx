`timescale 1ns/1ps

// Asymmetric exact-rate stress test for the time-multiplexed stereo filter.
// The amplitudes mirror DOC128.SYSTEM's $20/$E0 square and
// $20/$60/$A0/$E0 four-step waves after volume $58 and the GLU's 2x gain.

module audio_filter_stereo_stress_tb;

    localparam int CLK_RATE = 27_000_000;
    localparam int AUDIO_RATE = 44_100;
    localparam int MEASURE_SAMPLES = 4_096;

    localparam int LOWER_TONE_HZ = 10_486;
    localparam int UPPER_TONE_HZ = 7_428;
    localparam int SLOW_TONE_HZ = 1_234;

    localparam int MODE_LOWER_LEFT = 0;
    localparam int MODE_UPPER_RIGHT = 1;
    localparam int MODE_BOTH = 2;
    localparam int MODE_SLOW_LEFT = 3;

    localparam logic [31:0] FILTER_RATE = 32'd7_056_000;
    localparam logic [39:0] COEFF_X = 40'd4_258_969;
    localparam logic [7:0] COEFF_X0 = 8'd3;
    localparam logic [7:0] COEFF_X1 = 8'd3;
    localparam logic [7:0] COEFF_X2 = 8'd1;
    localparam logic [23:0] COEFF_Y0 = -24'd6_216_759;
    localparam logic [23:0] COEFF_Y1 = 24'd6_143_386;
    localparam logic [23:0] COEFF_Y2 = -24'd2_023_767;

    logic clk = 1'b0;
    logic reset = 1'b1;
    logic signed [15:0] core_l = 16'sd0;
    logic signed [15:0] core_r = 16'sd0;
    wire audio_clk;
    wire signed [15:0] audio_l;
    wire signed [15:0] audio_r;

    logic signed [15:0] lower_left_reference[MEASURE_SAMPLES];
    logic signed [15:0] upper_right_reference[MEASURE_SAMPLES];

    always #1 clk = ~clk;

    audio_timing #(
        .CLK_RATE(CLK_RATE),
        .AUDIO_RATE(AUDIO_RATE)
    ) timing (
        .reset(reset),
        .clk(clk),
        .audio_clk(audio_clk),
        .i2s_bclk(),
        .i2s_lrclk(),
        .i2s_data_shift_strobe(),
        .i2s_data_load_strobe()
    );

    audio_out #(
        .CLK_RATE(CLK_RATE),
        .AUDIO_RATE(AUDIO_RATE)
    ) dut (
        .reset(reset),
        .clk(clk),

        .flt_rate(FILTER_RATE),
        .cx(COEFF_X),
        .cx0(COEFF_X0),
        .cx1(COEFF_X1),
        .cx2(COEFF_X2),
        .cy0(COEFF_Y0),
        .cy1(COEFF_Y1),
        .cy2(COEFF_Y2),

        .is_signed(1'b1),
        .core_l(core_l),
        .core_r(core_r),

        .audio_clk(audio_clk),
        .audio_l(audio_l),
        .audio_r(audio_r)
    );

    task automatic wait_audio_falling_half_cycle;
        begin : wait_loop
            forever begin
                @(negedge clk);
                if (audio_clk)
                    disable wait_loop;
            end
        end
    endtask

    task automatic reset_filter;
        begin
            release dut.a_en2;
            @(negedge clk);
            reset = 1'b1;
            core_l = 16'sd0;
            core_r = 16'sd0;
            repeat (4) @(posedge clk);
            @(negedge clk);
            reset = 1'b0;
            repeat (32) @(posedge clk);
            force dut.a_en2 = 1'b1;
        end
    endtask

    function automatic logic signed [15:0] square_value(input integer phase);
        square_value = (phase < AUDIO_RATE / 2) ? 16'sd2112 : -16'sd2112;
    endfunction

    function automatic logic signed [15:0] four_step_value(
        input integer phase
    );
        if (phase < AUDIO_RATE / 4)
            four_step_value = -16'sd2112;
        else if (phase < AUDIO_RATE / 2)
            four_step_value = -16'sd704;
        else if (phase < (3 * AUDIO_RATE) / 4)
            four_step_value = 16'sd704;
        else
            four_step_value = 16'sd2112;
    endfunction

    task automatic run_mode(input integer mode, input string mode_name);
        integer sample_index;
        integer lower_phase;
        integer upper_phase;
        integer slow_phase;
        integer left_value;
        integer right_value;
        integer left_min;
        integer left_max;
        integer right_min;
        integer right_max;
        integer left_first_nonzero;
        integer right_first_nonzero;
        integer unknown_samples;
        integer left_saturated;
        integer right_saturated;
        integer silent_channel_nonzero;
        integer both_reference_mismatches;
        begin
            $display("START %s", mode_name);
            reset_filter();
            lower_phase = 0;
            upper_phase = 0;
            slow_phase = 0;
            left_min = 32'h7fffffff;
            left_max = -32'h7fffffff;
            right_min = 32'h7fffffff;
            right_max = -32'h7fffffff;
            left_first_nonzero = -1;
            right_first_nonzero = -1;
            unknown_samples = 0;
            left_saturated = 0;
            right_saturated = 0;
            silent_channel_nonzero = 0;
            both_reference_mismatches = 0;

            for (sample_index = 0;
                    sample_index < MEASURE_SAMPLES;
                    sample_index = sample_index + 1) begin
                wait_audio_falling_half_cycle();
                case (mode)
                    MODE_LOWER_LEFT: begin
                        core_l = square_value(lower_phase);
                        core_r = 16'sd0;
                    end
                    MODE_UPPER_RIGHT: begin
                        core_l = 16'sd0;
                        core_r = four_step_value(upper_phase);
                    end
                    MODE_BOTH: begin
                        core_l = square_value(lower_phase);
                        core_r = four_step_value(upper_phase);
                    end
                    default: begin
                        core_l = square_value(slow_phase);
                        core_r = 16'sd0;
                    end
                endcase

                lower_phase = lower_phase + LOWER_TONE_HZ;
                if (lower_phase >= AUDIO_RATE)
                    lower_phase = lower_phase - AUDIO_RATE;
                upper_phase = upper_phase + UPPER_TONE_HZ;
                if (upper_phase >= AUDIO_RATE)
                    upper_phase = upper_phase - AUDIO_RATE;
                slow_phase = slow_phase + SLOW_TONE_HZ;
                if (slow_phase >= AUDIO_RATE)
                    slow_phase = slow_phase - AUDIO_RATE;

                @(posedge clk);
                #1;
                if ($isunknown(audio_l) || $isunknown(audio_r)) begin
                    unknown_samples = unknown_samples + 1;
                end else begin
                    left_value = audio_l;
                    right_value = audio_r;
                    if (left_value < left_min)
                        left_min = left_value;
                    if (left_value > left_max)
                        left_max = left_value;
                    if (right_value < right_min)
                        right_min = right_value;
                    if (right_value > right_max)
                        right_max = right_value;
                    if ((left_value == -32768) || (left_value == 32767))
                        left_saturated = left_saturated + 1;
                    if ((right_value == -32768) || (right_value == 32767))
                        right_saturated = right_saturated + 1;
                    if ((left_first_nonzero < 0) && (left_value != 0))
                        left_first_nonzero = sample_index;
                    if ((right_first_nonzero < 0) && (right_value != 0))
                        right_first_nonzero = sample_index;

                    if (mode == MODE_LOWER_LEFT) begin
                        lower_left_reference[sample_index] = audio_l;
                        if (right_value != 0)
                            silent_channel_nonzero =
                                silent_channel_nonzero + 1;
                    end else if (mode == MODE_UPPER_RIGHT) begin
                        upper_right_reference[sample_index] = audio_r;
                        if (left_value != 0)
                            silent_channel_nonzero =
                                silent_channel_nonzero + 1;
                    end else if (mode == MODE_BOTH) begin
                        if ((audio_l !== lower_left_reference[sample_index]) ||
                                (audio_r !==
                                upper_right_reference[sample_index]))
                            both_reference_mismatches =
                                both_reference_mismatches + 1;
                    end else if (right_value != 0) begin
                        silent_channel_nonzero = silent_channel_nonzero + 1;
                    end
                end
            end

            $display(
                {"RESULT %-12s L=[%0d,%0d] first=%0d sat=%0d ",
                "R=[%0d,%0d] first=%0d sat=%0d unknown=%0d ",
                "silent_nonzero=%0d both_ref_mismatch=%0d"},
                mode_name,
                left_min,
                left_max,
                left_first_nonzero,
                left_saturated,
                right_min,
                right_max,
                right_first_nonzero,
                right_saturated,
                unknown_samples,
                silent_channel_nonzero,
                both_reference_mismatches
            );
        end
    endtask

    initial begin
        $display("A2N20v2-GS exact-rate asymmetric stereo filter stress");
        run_mode(MODE_LOWER_LEFT, "lower_left");
        run_mode(MODE_UPPER_RIGHT, "upper_right");
        run_mode(MODE_BOTH, "both");
        run_mode(MODE_SLOW_LEFT, "slow_left");
        $finish;
    end

endmodule
