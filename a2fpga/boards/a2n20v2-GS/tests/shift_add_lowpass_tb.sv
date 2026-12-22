`timescale 1ns/1ps

// From the repository root:
// iverilog -g2012 -s shift_add_lowpass_tb \
//     -o /tmp/shift_add_lowpass_tb.out \
//     boards/a2n20v2-GS/tests/shift_add_lowpass_tb.sv \
//     hdl/sound/shift_add_lowpass.sv
// vvp /tmp/shift_add_lowpass_tb.out

module shift_add_lowpass_tb;

    logic clk = 1'b0;
    logic reset = 1'b1;
    logic ce = 1'b0;
    logic signed [15:0] left_i = '0;
    logic signed [15:0] right_i = '0;
    logic signed [15:0] left_o;
    logic signed [15:0] right_o;

    longint signed left_ref0;
    longint signed left_ref1;
    longint signed left_ref2;
    longint signed right_ref0;
    longint signed right_ref1;
    longint signed right_ref2;
    integer failures = 0;

    always #5 clk = ~clk;

    shift_add_lowpass dut (
        .clk_i(clk),
        .reset_i(reset),
        .ce_i(ce),
        .left_i(left_i),
        .right_i(right_i),
        .left_o(left_o),
        .right_o(right_o)
    );

    function automatic longint signed input_q(
        input logic signed [15:0] sample_i
    );
        input_q = $signed(sample_i) * 256;
    endfunction

    function automatic longint signed alpha_step_ref(
        input longint signed delta_i
    );
        alpha_step_ref = (delta_i * 9) >>> 8;
    endfunction

    task automatic check(input logic condition, input string message);
        if (condition !== 1'b1) begin
            $error("%s", message);
            failures = failures + 1;
        end
    endtask

    task automatic clear_reference;
        begin
            left_ref0 = 0;
            left_ref1 = 0;
            left_ref2 = 0;
            right_ref0 = 0;
            right_ref1 = 0;
            right_ref2 = 0;
        end
    endtask

    task automatic apply_reset;
        begin
            @(negedge clk);
            reset = 1'b1;
            ce = 1'b0;
            repeat (2) @(posedge clk);
            #1;
            clear_reference();
            check(left_o === 16'sd0 && right_o === 16'sd0,
                "outputs must be known zero during reset");
            check(dut.left_state0_r === 25'sd0 &&
                    dut.left_state1_r === 25'sd0 &&
                    dut.left_state2_r === 25'sd0 &&
                    dut.right_state0_r === 25'sd0 &&
                    dut.right_state1_r === 25'sd0 &&
                    dut.right_state2_r === 25'sd0,
                "all filter states must clear on reset");
            @(negedge clk);
            reset = 1'b0;
        end
    endtask

    task automatic update_and_check;
        longint signed left_next0;
        longint signed left_next1;
        longint signed left_next2;
        longint signed right_next0;
        longint signed right_next1;
        longint signed right_next2;
        logic selected_channel;
        begin
            selected_channel = dut.channel_r;
            left_next0 = left_ref0;
            left_next1 = left_ref1;
            left_next2 = left_ref2;
            right_next0 = right_ref0;
            right_next1 = right_ref1;
            right_next2 = right_ref2;

            if (selected_channel) begin
                right_next0 = right_ref0 +
                    alpha_step_ref(input_q(right_i) - right_ref0);
                right_next1 = right_ref1 +
                    alpha_step_ref(right_ref0 - right_ref1);
                right_next2 = right_ref2 +
                    alpha_step_ref(right_ref1 - right_ref2);
            end else begin
                left_next0 = left_ref0 +
                    alpha_step_ref(input_q(left_i) - left_ref0);
                left_next1 = left_ref1 +
                    alpha_step_ref(left_ref0 - left_ref1);
                left_next2 = left_ref2 +
                    alpha_step_ref(left_ref1 - left_ref2);
            end

            @(posedge clk);
            #1;
            left_ref0 = left_next0;
            left_ref1 = left_next1;
            left_ref2 = left_next2;
            right_ref0 = right_next0;
            right_ref1 = right_next1;
            right_ref2 = right_next2;

            check($signed(dut.left_state0_r) == left_ref0 &&
                    $signed(dut.left_state1_r) == left_ref1 &&
                    $signed(dut.left_state2_r) == left_ref2,
                "left filter state diverged from shift/add reference");
            check($signed(dut.right_state0_r) == right_ref0 &&
                    $signed(dut.right_state1_r) == right_ref1 &&
                    $signed(dut.right_state2_r) == right_ref2,
                "right filter state diverged from shift/add reference");
            check($signed(left_o) == (left_ref2 >>> 8) &&
                    $signed(right_o) == (right_ref2 >>> 8),
                "PCM output diverged from Q16.8 reference");
            check(left_ref0 >= -8388608 && left_ref0 <= 8388352 &&
                    left_ref1 >= -8388608 && left_ref1 <= 8388352 &&
                    left_ref2 >= -8388608 && left_ref2 <= 8388352 &&
                    right_ref0 >= -8388608 && right_ref0 <= 8388352 &&
                    right_ref1 >= -8388608 && right_ref1 <= 8388352 &&
                    right_ref2 >= -8388608 && right_ref2 <= 8388352,
                "filter state escaped the signed PCM bounds");
            check(!$isunknown(left_o) && !$isunknown(right_o),
                "filter produced an unknown PCM sample");
        end
    endtask

    integer sample_index;
    initial begin
        $display("A2N20v2-GS multiplier-free low-pass self-check");
        apply_reset();

        left_i = 16'sh7fff;
        right_i = 16'sh8000;
        repeat (16) @(posedge clk);
        #1;
        check(left_o == 0 && right_o == 0,
            "filter state changed while CE was low");

        ce = 1'b1;
        left_i = 16'sh4000;
        right_i = 16'shc000;
        for (sample_index = 0; sample_index < 1024;
                sample_index = sample_index + 1)
            update_and_check();
        check(left_o > 0 && right_o < 0,
            "asymmetric DC inputs lost channel polarity");

        apply_reset();
        ce = 1'b1;
        left_i = 16'sh7fff;
        right_i = 16'sh8000;
        for (sample_index = 0; sample_index < 1200;
                sample_index = sample_index + 1)
            update_and_check();
        check(left_o > 16'sd32000 && right_o < -16'sd32000,
            "constant full-scale input wrapped or lost polarity");

        apply_reset();
        ce = 1'b1;
        for (sample_index = 0; sample_index < 4096;
                sample_index = sample_index + 1) begin
            left_i = sample_index[4] ? 16'sh2000 : -16'sh2000;
            right_i = 16'sd0;
            update_and_check();
            check(right_o == 0,
                "left-channel square wave leaked into right channel");
        end

        apply_reset();
        ce = 1'b1;
        for (sample_index = 0; sample_index < 2048;
                sample_index = sample_index + 1) begin
            left_i = sample_index[0] ? 16'sh7fff : 16'sh8000;
            right_i = sample_index[1] ? 16'sh6000 : -16'sh6000;
            update_and_check();
        end

        if (failures == 0) begin
            $display("PASS: multiplier-free low-pass");
            $finish;
        end

        $fatal(1, "FAIL: %0d low-pass check(s) failed", failures);
    end

endmodule
