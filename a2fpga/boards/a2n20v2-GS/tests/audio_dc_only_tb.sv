`timescale 1ns/1ps

// From the repository root:
// iverilog -g2012 -s audio_dc_only_tb -o /tmp/audio_dc_only_tb.out \
//     boards/a2n20v2-GS/tests/audio_dc_only_tb.sv \
//     hdl/sound/audio_out.v hdl/support/iir_filter.v
// vvp /tmp/audio_dc_only_tb.out

module audio_dc_only_tb;

    logic clk = 1'b0;
    logic reset = 1'b1;
    logic audio_clk = 1'b0;
    logic [15:0] core_l = 16'd0;
    logic [15:0] core_r = 16'd0;
    wire [15:0] audio_l;
    wire [15:0] audio_r;
    integer failures = 0;

    always #5 clk = ~clk;

    audio_out #(
        .CLK_RATE(1000),
        .AUDIO_RATE(125),
        .LOWPASS_ENABLE(1'b0)
    ) dut (
        .reset(reset),
        .clk(clk),
        // Prove the DC-only path has no hidden dependency on the bypassed
        // low-pass clock-enable generator.
        .flt_rate(32'd0),
        .cx(40'd4258969),
        .cx0(8'd3),
        .cx1(8'd3),
        .cx2(8'd1),
        .cy0(-24'd6216759),
        .cy1(24'd6143386),
        .cy2(-24'd2023767),
        .is_signed(1'b1),
        .core_l(core_l),
        .core_r(core_r),
        .audio_clk(audio_clk),
        .audio_l(audio_l),
        .audio_r(audio_r)
    );

    task automatic check(input logic condition, input string message);
        if (condition !== 1'b1) begin
            $error("%s", message);
            failures = failures + 1;
        end
    endtask

    task automatic pulse_audio_clock;
        begin
            @(negedge clk);
            audio_clk = 1'b1;
            @(posedge clk);
            #1;
            @(negedge clk);
            audio_clk = 1'b0;
        end
    endtask

    task automatic settle_input;
        repeat (4) @(posedge clk);
    endtask

    initial begin
        $display("A2N20v2-GS DC-blocker-only audio self-check");

        repeat (3) @(posedge clk);
        #1;
        check(audio_l === 16'd0 && audio_r === 16'd0,
            "DC-only outputs must be known zero during reset");

        @(negedge clk);
        reset = 1'b0;
        force dut.a_en2 = 1'b1;

        core_l = 16'h4000;
        core_r = 16'd0;
        settle_input();
        pulse_audio_clock();
        check($signed(audio_l) > 16000,
            "left positive step did not reach the DC blocker");
        check($signed(audio_r) == 0,
            "left step leaked into the right channel");

        core_l = 16'd0;
        core_r = 16'hc000;
        settle_input();
        pulse_audio_clock();
        check($signed(audio_r) < -16000,
            "right negative step lost polarity");

        core_l = 16'd0;
        core_r = 16'd0;
        settle_input();
        pulse_audio_clock();
        check(!$isunknown(audio_l) && !$isunknown(audio_r),
            "DC-only path produced an unknown output");

        release dut.a_en2;

        if (failures == 0) begin
            $display("PASS: DC-blocker-only audio path");
            $finish;
        end

        $fatal(1, "FAIL: %0d DC-only audio check(s) failed", failures);
    end

endmodule
