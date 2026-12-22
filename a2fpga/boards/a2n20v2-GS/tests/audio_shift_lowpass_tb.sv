`timescale 1ns/1ps

// From the repository root:
// iverilog -g2012 -s audio_shift_lowpass_tb \
//     -o /tmp/audio_shift_lowpass_tb.out \
//     boards/a2n20v2-GS/tests/audio_shift_lowpass_tb.sv \
//     hdl/sound/audio_out.v hdl/sound/shift_add_lowpass.sv \
//     hdl/support/iir_filter.v
// vvp /tmp/audio_shift_lowpass_tb.out

module audio_shift_lowpass_tb;

    localparam int AUDIO_DIV = 8;

    logic clk = 1'b0;
    logic reset = 1'b1;
    logic audio_clk = 1'b0;
    logic [15:0] core_l = 16'd0;
    logic [15:0] core_r = 16'd0;
    wire [15:0] audio_l;
    wire [15:0] audio_r;

    integer audio_div_count = 0;
    integer failures = 0;

    always #5 clk = ~clk;

    audio_out #(
        .CLK_RATE(1000),
        .AUDIO_RATE(125),
        .LOWPASS_ENABLE(1'b0),
        .SHIFT_LOWPASS_ENABLE(1'b1)
    ) dut (
        .reset(reset),
        .clk(clk),
        .flt_rate(32'd400),
        .cx(40'd0),
        .cx0(8'd0),
        .cx1(8'd0),
        .cx2(8'd0),
        .cy0(24'd0),
        .cy1(24'd0),
        .cy2(24'd0),
        .is_signed(1'b1),
        .core_l(core_l),
        .core_r(core_r),
        .audio_clk(audio_clk),
        .audio_l(audio_l),
        .audio_r(audio_r)
    );

    always @(posedge clk or posedge reset) begin
        if (reset) begin
            audio_div_count <= 0;
            audio_clk <= 1'b0;
        end else if (audio_div_count == AUDIO_DIV - 1) begin
            audio_div_count <= 0;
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

    integer cycle;
    integer shift_ce_count;
    integer active_peak;
    integer current_value;
    initial begin
        $display("A2N20v2-GS integrated shift/add audio self-check");

        repeat (3) @(posedge clk);
        #1;
        check(audio_l === 16'd0 && audio_r === 16'd0,
            "integrated outputs must be zero during reset");
        @(negedge clk);
        reset = 1'b0;

        shift_ce_count = 0;
        for (cycle = 0; cycle < 1000; cycle = cycle + 1) begin
            @(posedge clk);
            #1;
            if (dut.shift_lowpass_ce)
                shift_ce_count = shift_ce_count + 1;
        end
        check(shift_ce_count == 800,
            "alternating stereo CE is not exactly twice flt_rate");

        force dut.a_en2 = 1'b1;
        @(negedge clk);
        core_l = 16'h4000;
        core_r = 16'd0;

        active_peak = 0;
        for (cycle = 0; cycle < 400; cycle = cycle + 1) begin
            @(posedge clk);
            #1;
            current_value = $signed(audio_l);
            if (current_value > active_peak)
                active_peak = current_value;
            check($signed(audio_r) == 0,
                "left input leaked into integrated right channel");
            check(!$isunknown(audio_l) && !$isunknown(audio_r),
                "integrated shift/add path produced unknown data");
        end
        check(active_peak > 1000,
            "integrated shift/add path produced no positive transient");

        @(negedge clk);
        reset = 1'b1;
        #1;
        check(audio_l === 16'd0 && audio_r === 16'd0,
            "mid-stream reset did not immediately mute integrated audio");
        release dut.a_en2;

        if (failures == 0) begin
            $display("PASS: integrated shift/add audio path");
            $finish;
        end

        $fatal(1, "FAIL: %0d integrated audio check(s) failed", failures);
    end

endmodule
