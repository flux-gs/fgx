`timescale 1ns/1ps

// From the repository root:
// iverilog -g2012 -s audio_filter_tb -o /tmp/audio_filter_tb.out \
//     boards/a2n20v2-GS/tests/audio_filter_tb.sv \
//     hdl/sound/audio_out.v hdl/support/iir_filter.v
// vvp /tmp/audio_filter_tb.out

module audio_filter_tb;

    localparam int CLK_PERIOD_NS = 10;
    localparam int AUDIO_DIV = 8;
    localparam int STARTUP_SAMPLE_MIN = 8192;
    localparam int STARTUP_TIMEOUT_CYCLES =
        (STARTUP_SAMPLE_MIN + 32) * AUDIO_DIV;

    localparam logic [31:0] FILTER_RATE = 32'd400;
    localparam logic [39:0] COEFF_X = 40'd4258969;
    localparam logic [7:0] COEFF_X0 = 8'd3;
    localparam logic [7:0] COEFF_X1 = 8'd3;
    localparam logic [7:0] COEFF_X2 = 8'd1;
    localparam logic [23:0] COEFF_Y0 = -24'd6216759;
    localparam logic [23:0] COEFF_Y1 = 24'd6143386;
    localparam logic [23:0] COEFF_Y2 = -24'd2023767;

    logic clk = 1'b0;
    logic reset = 1'b1;

    logic dc_ce = 1'b0;
    logic dc_mute = 1'b0;
    logic [15:0] dc_din = 16'd0;
    wire [15:0] dc_dout;

    logic [15:0] core_l = 16'd0;
    logic [15:0] core_r = 16'd0;
    logic audio_clk = 1'b0;
    wire [15:0] audio_l;
    wire [15:0] audio_r;

    integer failures = 0;
    integer audio_div_count = 0;
    integer audio_sample_count = 0;

    always #(CLK_PERIOD_NS / 2) clk = ~clk;

    DC_blocker dc_blocker_dut (
        .clk(clk),
        .reset(reset),
        .ce(dc_ce),
        .mute(dc_mute),
        .din(dc_din),
        .dout(dc_dout)
    );

    audio_out #(
        .CLK_RATE(1000),
        .AUDIO_RATE(125)
    ) audio_out_dut (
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

    always @(posedge clk, posedge reset) begin
        if (reset) begin
            audio_div_count <= 0;
            audio_sample_count <= 0;
            audio_clk <= 1'b0;
        end else if (audio_div_count == AUDIO_DIV - 1) begin
            audio_div_count <= 0;
            audio_sample_count <= audio_sample_count + 1;
            audio_clk <= 1'b1;
        end else begin
            audio_div_count <= audio_div_count + 1;
            audio_clk <= 1'b0;
        end
    end

    task automatic check(input logic condition, input string message);
        if (condition !== 1'b1) begin
            $error("%s", message);
            failures = failures + 1;
        end
    endtask

    task automatic apply_reset;
        begin
            @(negedge clk);
            reset = 1'b1;
            repeat (3) @(posedge clk);
            #1;
            check(dc_dout === 16'd0,
                "DC blocker output must be known zero during reset");
            check(audio_l === 16'd0 && audio_r === 16'd0,
                "audio_out channels must be known zero during reset");
            @(negedge clk);
            reset = 1'b0;
        end
    endtask

    task automatic test_dc_reset_and_polarity;
        integer value;
        begin
            $display("TEST: DC blocker reset and extreme-step polarity");
            dc_ce = 1'b1;
            dc_mute = 1'b0;
            dc_din = 16'd0;
            core_l = 16'd0;
            core_r = 16'd0;
            apply_reset();

            @(negedge clk);
            dc_din = 16'h7fff;
            @(posedge clk);
            #1;
            value = $signed(dc_dout);
            check(value > 32000,
                "positive full-scale step wrapped or lost polarity");

            @(negedge clk);
            dc_din = 16'h8000;
            @(posedge clk);
            #1;
            value = $signed(dc_dout);
            check(value < -32000,
                "negative transition must clamp negative, not wrap positive");

            @(negedge clk);
            dc_din = 16'h7fff;
            @(posedge clk);
            #1;
            value = $signed(dc_dout);
            check(value > 32000,
                "positive transition must clamp positive, not wrap negative");

            dc_mute = 1'b1;
            #1;
            check(dc_dout === 16'd0,
                "DC blocker mute must force a known zero");
            dc_mute = 1'b0;
        end
    endtask

    task automatic test_dc_removal;
        integer initial_value;
        integer settled_value;
        begin
            $display("TEST: DC blocker constant-input decay");
            dc_din = 16'd0;
            apply_reset();

            @(negedge clk);
            dc_din = 16'h4000;
            @(posedge clk);
            #1;
            initial_value = $signed(dc_dout);
            check(initial_value > 16000,
                "DC step must initially pass through the high-pass stage");

            repeat (7000) @(posedge clk);
            #1;
            settled_value = $signed(dc_dout);
            check(settled_value >= -4 && settled_value <= 4,
                "constant DC input did not decay close to zero");
        end
    endtask

    task automatic test_filter_ce_rate;
        integer cycles;
        integer ce_count;
        begin
            $display("TEST: exact two-channel filter CE rate");
            dc_ce = 1'b0;
            dc_din = 16'd0;
            core_l = 16'd0;
            core_r = 16'd0;
            apply_reset();

            ce_count = 0;
            for (cycles = 0; cycles < 1000; cycles = cycles + 1) begin
                @(posedge clk);
                #1;
                if (audio_out_dut.flt_ce)
                    ce_count = ce_count + 1;
            end

            check(ce_count == 800,
                "filter CE accumulator dropped or added a rate step");
        end
    endtask

    task automatic wait_for_filter_startup;
        integer cycles;
        begin
            cycles = 0;
            while ((audio_out_dut.a_en2 !== 1'b1) &&
                    (cycles < STARTUP_TIMEOUT_CYCLES)) begin
                @(posedge clk);
                #1;
                check(audio_l === 16'd0 && audio_r === 16'd0,
                    "audio_out produced data before startup mute expired");
                cycles = cycles + 1;
            end

            check(audio_out_dut.a_en2 === 1'b1,
                "audio_out startup mute did not expire");
            check(audio_sample_count >= STARTUP_SAMPLE_MIN,
                "audio_out startup mute expired too early");
        end
    endtask

    task automatic exercise_one_channel(
        input logic drive_left,
        input string channel_name
    );
        integer cycles;
        integer active_nonzero_count;
        integer active_value;
        integer silent_value;
        begin
            $display("TEST: full audio_out %s-channel isolation and startup",
                channel_name);
            dc_ce = 1'b0;
            dc_din = 16'd0;
            core_l = 16'd0;
            core_r = 16'd0;
            apply_reset();
            wait_for_filter_startup();

            @(negedge clk);
            if (drive_left)
                core_l = 16'h6000;
            else
                core_r = 16'h6000;

            active_nonzero_count = 0;
            for (cycles = 0; cycles < 4000; cycles = cycles + 1) begin
                @(posedge clk);
                #1;
                if (drive_left) begin
                    active_value = $signed(audio_l);
                    silent_value = $signed(audio_r);
                end else begin
                    active_value = $signed(audio_r);
                    silent_value = $signed(audio_l);
                end

                check(!$isunknown(active_value) && !$isunknown(silent_value),
                    "audio_out produced an unknown sample after startup");
                check(silent_value == 0,
                    "activity leaked into the nominally silent stereo channel");
                if (active_value != 0)
                    active_nonzero_count = active_nonzero_count + 1;
            end

            check(active_nonzero_count > 0,
                {channel_name, " channel did not produce a filtered transient"});
        end
    endtask

    initial begin
        $display("A2N20v2-GS audio filter self-check");

        test_dc_reset_and_polarity();
        test_dc_removal();
        test_filter_ce_rate();
        exercise_one_channel(1'b1, "left");
        exercise_one_channel(1'b0, "right");

        if (failures == 0) begin
            $display("PASS: all audio filter checks completed");
            $finish;
        end

        $fatal(1, "FAIL: %0d audio filter check(s) failed", failures);
    end

endmodule
