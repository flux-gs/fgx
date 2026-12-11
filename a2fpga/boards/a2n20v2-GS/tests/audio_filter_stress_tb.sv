`timescale 1ns/1ps

// Exact-rate numerical stress test for the a2n20v2-GS audio filter.
//
// From the repository root:
// iverilog -g2012 -s audio_filter_stress_tb \
//     -o /tmp/audio_filter_stress_tb.out \
//     boards/a2n20v2-GS/tests/audio_filter_stress_tb.sv \
//     hdl/sound/audio_out.v hdl/support/iir_filter.v \
//     hdl/sound/audio_timing.sv
// vvp /tmp/audio_filter_stress_tb.out

module audio_filter_stress_tb;

    localparam int CLK_RATE = 27_000_000;
    localparam int AUDIO_RATE = 44_100;
    localparam int MEASURE_SAMPLES = 8_192;
    localparam int STEADY_SAMPLES = 2_048;
    localparam bit WAIT_FOR_STARTUP_MUTE = 1'b0;

    localparam logic [31:0] FILTER_RATE = 32'd7_056_000;
    localparam logic [39:0] COEFF_X = 40'd4_258_969;
    localparam logic [7:0] COEFF_X0 = 8'd3;
    localparam logic [7:0] COEFF_X1 = 8'd3;
    localparam logic [7:0] COEFF_X2 = 8'd1;
    localparam logic [23:0] COEFF_Y0 = -24'd6_216_759;
    localparam logic [23:0] COEFF_Y1 = 24'd6_143_386;
    localparam logic [23:0] COEFF_Y2 = -24'd2_023_767;

    localparam int PATTERN_POSITIVE_DC = 0;
    localparam int PATTERN_NEGATIVE_DC = 1;
    localparam int PATTERN_SQUARE_1KHZ = 2;
    localparam int PATTERN_IMPULSE = 3;
    localparam int PATTERN_ALTERNATING = 4;

    logic clk = 1'b0;
    logic reset = 1'b1;
    logic [15:0] core_l = 16'd0;
    logic [15:0] core_r = 16'd0;
    wire audio_clk;
    wire [15:0] audio_l;
    wire [15:0] audio_r;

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

    task automatic reset_and_wait_for_unmute;
        integer watchdog;
        begin
            release dut.a_en2;
            @(negedge clk);
            reset = 1'b1;
            core_l = 16'd0;
            core_r = 16'd0;
            repeat (4) @(posedge clk);
            @(negedge clk);
            reset = 1'b0;

            if (WAIT_FOR_STARTUP_MUTE) begin
                watchdog = 0;
                while ((dut.a_en2 !== 1'b1) &&
                        (watchdog < 5_100_000)) begin
                    @(posedge clk);
                    #0;
                    if ($isunknown(audio_l) || $isunknown(audio_r)) begin
                        $fatal(1, "unknown output during startup mute");
                    end
                    watchdog = watchdog + 1;
                end
                if (dut.a_en2 !== 1'b1)
                    $fatal(1, "startup mute did not expire");
            end else begin
                // Startup timing is covered by audio_filter_tb. Bypass only
                // its output mute here so each numerical stress vector does
                // not spend 8,192 samples at known zero.
                repeat (32) @(posedge clk);
                force dut.a_en2 = 1'b1;
            end
        end
    endtask

    task automatic drive_pattern_sample(
        input integer pattern,
        input integer sample_index,
        inout integer square_accumulator,
        inout logic square_level
    );
        logic [15:0] value;
        begin
            case (pattern)
                PATTERN_POSITIVE_DC: value = 16'h7fff;
                PATTERN_NEGATIVE_DC: value = 16'h8000;
                PATTERN_SQUARE_1KHZ: begin
                    value = square_level ? 16'h7fff : 16'h8000;
                    square_accumulator = square_accumulator + 2_000;
                    if (square_accumulator >= AUDIO_RATE) begin
                        square_accumulator = square_accumulator - AUDIO_RATE;
                        square_level = ~square_level;
                    end
                end
                PATTERN_IMPULSE:
                    value = (sample_index == 0) ? 16'h7fff : 16'h0000;
                default:
                    value = sample_index[0] ? 16'h8000 : 16'h7fff;
            endcase
            core_l = value;
            core_r = value;
        end
    endtask

    task automatic run_pattern(
        input integer pattern,
        input string pattern_name
    );
        integer sample_index;
        integer square_accumulator;
        logic square_level;
        integer pre_value;
        integer post_value;
        integer right_value;
        integer pre_min;
        integer pre_max;
        integer post_min;
        integer post_max;
        integer steady_min;
        integer steady_max;
        integer pre_saturated;
        integer post_saturated;
        integer unknown_samples;
        integer stereo_mismatches;
        integer steady_nonzero;
        integer steady_sign_changes;
        integer previous_steady;
        longint signed steady_sum;
        begin
            $display("START %s", pattern_name);
            reset_and_wait_for_unmute();

            square_accumulator = 0;
            square_level = 1'b1;
            pre_min = 32'h7fffffff;
            pre_max = -32'h7fffffff;
            post_min = 32'h7fffffff;
            post_max = -32'h7fffffff;
            steady_min = 32'h7fffffff;
            steady_max = -32'h7fffffff;
            pre_saturated = 0;
            post_saturated = 0;
            unknown_samples = 0;
            stereo_mismatches = 0;
            steady_nonzero = 0;
            steady_sign_changes = 0;
            previous_steady = 0;
            steady_sum = 0;

            for (sample_index = 0;
                    sample_index < MEASURE_SAMPLES;
                    sample_index = sample_index + 1) begin
                wait_audio_falling_half_cycle();
                drive_pattern_sample(
                    pattern,
                    sample_index,
                    square_accumulator,
                    square_level
                );
                @(posedge clk);
                #1;

                if ($isunknown(dut.acl) ||
                        $isunknown(audio_l) ||
                        $isunknown(audio_r)) begin
                    unknown_samples = unknown_samples + 1;
                end else begin
                    pre_value = $signed(dut.acl);
                    post_value = $signed(audio_l);
                    right_value = $signed(audio_r);

                    if (pre_value < pre_min)
                        pre_min = pre_value;
                    if (pre_value > pre_max)
                        pre_max = pre_value;
                    if (post_value < post_min)
                        post_min = post_value;
                    if (post_value > post_max)
                        post_max = post_value;
                    if ((pre_value == -32768) || (pre_value == 32767))
                        pre_saturated = pre_saturated + 1;
                    if ((post_value == -32768) || (post_value == 32767))
                        post_saturated = post_saturated + 1;
                    if (post_value != right_value)
                        stereo_mismatches = stereo_mismatches + 1;

                    if (sample_index >= MEASURE_SAMPLES - STEADY_SAMPLES) begin
                        if (post_value < steady_min)
                            steady_min = post_value;
                        if (post_value > steady_max)
                            steady_max = post_value;
                        if (post_value != 0)
                            steady_nonzero = steady_nonzero + 1;
                        if ((sample_index > MEASURE_SAMPLES - STEADY_SAMPLES) &&
                                ((post_value < 0) != (previous_steady < 0)))
                            steady_sign_changes = steady_sign_changes + 1;
                        previous_steady = post_value;
                        steady_sum = steady_sum + post_value;
                    end
                end
            end

            $display(
                {"RESULT %-12s pre=[%0d,%0d] pre_sat=%0d/%0d ",
                "post=[%0d,%0d] post_sat=%0d/%0d ",
                "unknown=%0d stereo_mismatch=%0d"},
                pattern_name,
                pre_min,
                pre_max,
                pre_saturated,
                MEASURE_SAMPLES,
                post_min,
                post_max,
                post_saturated,
                MEASURE_SAMPLES,
                unknown_samples,
                stereo_mismatches
            );
            $display(
                {"STEADY %-12s post=[%0d,%0d] mean=%0d ",
                "nonzero=%0d/%0d sign_changes=%0d"},
                pattern_name,
                steady_min,
                steady_max,
                steady_sum / STEADY_SAMPLES,
                steady_nonzero,
                STEADY_SAMPLES,
                steady_sign_changes
            );
        end
    endtask

    initial begin
        $display("A2N20v2-GS exact-rate audio filter stress test");
        run_pattern(PATTERN_POSITIVE_DC, "positive_dc");
        run_pattern(PATTERN_NEGATIVE_DC, "negative_dc");
        run_pattern(PATTERN_SQUARE_1KHZ, "square_1khz");
        run_pattern(PATTERN_IMPULSE, "impulse");
        run_pattern(PATTERN_ALTERNATING, "alternating");
        $finish;
    end

endmodule
