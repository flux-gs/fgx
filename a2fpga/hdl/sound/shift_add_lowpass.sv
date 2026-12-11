// Multiplier-free three-pole low-pass filter for signed stereo PCM.
//
// Each stage is a Q16.8 one-pole filter with alpha = 9/256:
//
//     state += ((input - state) * 9) >>> 8
//
// The multiply by nine is implemented as one shift and one add. With a
// 7.056 MHz per-channel update rate, three cascaded stages place the -3 dB
// corner near 20.5 kHz without consuming FPGA DSP blocks. The input CE runs
// at twice that rate so one arithmetic path can alternate stereo channels.
module shift_add_lowpass (
    input  logic               clk_i,
    input  logic               reset_i,
    input  logic               ce_i,
    input  logic signed [15:0] left_i,
    input  logic signed [15:0] right_i,
    output logic signed [15:0] left_o,
    output logic signed [15:0] right_o
);

    logic signed [24:0] left_input_q_w;
    logic signed [24:0] right_input_q_w;

    logic signed [24:0] left_state0_r;
    logic signed [24:0] left_state1_r;
    logic signed [24:0] left_state2_r;
    logic signed [24:0] right_state0_r;
    logic signed [24:0] right_state1_r;
    logic signed [24:0] right_state2_r;

    logic channel_r;
    logic signed [24:0] selected_input_q_w;
    logic signed [24:0] selected_state0_w;
    logic signed [24:0] selected_state1_w;
    logic signed [24:0] selected_state2_w;
    logic signed [24:0] selected_delta0_w;
    logic signed [24:0] selected_delta1_w;
    logic signed [24:0] selected_delta2_w;
    logic signed [24:0] selected_next0_w;
    logic signed [24:0] selected_next1_w;
    logic signed [24:0] selected_next2_w;

    assign left_input_q_w = {left_i[15], left_i, 8'd0};
    assign right_input_q_w = {right_i[15], right_i, 8'd0};

    // Share one three-stage arithmetic path between left and right. The input
    // CE is twice the desired per-channel rate; channel_r alternates the state
    // bank selected on each pulse.
    assign selected_input_q_w = channel_r ? right_input_q_w : left_input_q_w;
    assign selected_state0_w = channel_r ? right_state0_r : left_state0_r;
    assign selected_state1_w = channel_r ? right_state1_r : left_state1_r;
    assign selected_state2_w = channel_r ? right_state2_r : left_state2_r;
    assign selected_delta0_w = selected_input_q_w - selected_state0_w;
    assign selected_delta1_w = selected_state0_w - selected_state1_w;
    assign selected_delta2_w = selected_state1_w - selected_state2_w;

    function automatic logic signed [24:0] alpha_step(
        input logic signed [24:0] delta_i
    );
        logic signed [28:0] delta_ext;
        logic signed [28:0] product;
        begin
            delta_ext = {{4{delta_i[24]}}, delta_i};
            product = (delta_ext <<< 3) + delta_ext;
            alpha_step = product >>> 8;
        end
    endfunction

    assign selected_next0_w =
        selected_state0_w + alpha_step(selected_delta0_w);
    assign selected_next1_w =
        selected_state1_w + alpha_step(selected_delta1_w);
    assign selected_next2_w =
        selected_state2_w + alpha_step(selected_delta2_w);

    function automatic logic signed [15:0] q8_to_sample(
        input logic signed [24:0] value_i
    );
        begin
            if (!value_i[24] && value_i[23])
                q8_to_sample = 16'sh7fff;
            else if (value_i[24] && !value_i[23])
                q8_to_sample = 16'sh8000;
            else
                q8_to_sample = value_i[23:8];
        end
    endfunction

    always_ff @(posedge clk_i or posedge reset_i) begin
        if (reset_i) begin
            channel_r <= 1'b0;
            left_state0_r <= '0;
            left_state1_r <= '0;
            left_state2_r <= '0;
            right_state0_r <= '0;
            right_state1_r <= '0;
            right_state2_r <= '0;
        end else if (ce_i) begin
            channel_r <= ~channel_r;
            if (channel_r) begin
                right_state0_r <= selected_next0_w;
                right_state1_r <= selected_next1_w;
                right_state2_r <= selected_next2_w;
            end else begin
                left_state0_r <= selected_next0_w;
                left_state1_r <= selected_next1_w;
                left_state2_r <= selected_next2_w;
            end
        end
    end

    assign left_o = q8_to_sample(left_state2_r);
    assign right_o = q8_to_sample(right_state2_r);

endmodule
