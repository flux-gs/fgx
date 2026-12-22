`timescale 1ns/1ps

// From the repository root:
// iverilog -g2012 -s doc_mixer_saturation_tb \
//     -o /tmp/doc_mixer_saturation_tb.out \
//     boards/a2n20v2-GS/tests/doc_mixer_saturation_tb.sv \
//     hdl/sound/doc5503.sv
// vvp /tmp/doc_mixer_saturation_tb.out

module doc_mixer_saturation_tb;

    logic clk = 1'b0;
    logic reset_n = 1'b0;
    logic [15:0] result;
    integer failures = 0;

    always #5 clk = ~clk;

    doc5503 doc_dut (
        .clk_i(clk),
        .reset_n_i(reset_n),
        .clk_en_i(1'b0),
        .cs_n_i(1'b1),
        .we_n_i(1'b1),
        .addr_i(8'd0),
        .data_i(8'd0),
        .data_o(),
        .wave_address_o(),
        .wave_rd_o(),
        .wave_data_ready_i(1'b0),
        .wave_data_i(8'h80),
        .mono_mix_o(),
        .left_mix_o(),
        .right_mix_o(),
        .channel_o(),
        .ready_o(),
        .debug_osc_en_o(),
        .debug_osc_mode_o(),
        .debug_osc_halt_o()
    );

    task automatic check_mix(
        input logic signed [23:0] input_value,
        input logic signed [15:0] expected_value,
        input string message
    );
        begin
            result = doc_dut.scale_mix_saturated(input_value);
            if ($signed(result) !== expected_value) begin
                $error("%s: input=%0d expected=%0d actual=%0d",
                    message, input_value, expected_value, $signed(result));
                failures = failures + 1;
            end
        end
    endtask

    initial begin
        $display("A2N20v2-GS DOC mixer saturation self-check");

        check_mix(24'sd0, 16'sd0, "zero");
        check_mix(24'sd8000, 16'sd1000, "ordinary positive");
        check_mix(-24'sd8000, -16'sd1000, "ordinary negative");
        check_mix(24'sd262143, 16'sd32767, "positive in-range boundary");
        check_mix(24'sd262144, 16'sd32767, "positive overload clamp");
        check_mix(-24'sd262144, -16'sd32768, "negative in-range boundary");
        check_mix(-24'sd262145, -16'sd32768, "negative overload clamp");
        check_mix(24'sd8388607, 16'sd32767, "positive full scale");
        check_mix(-24'sd8388608, -16'sd32768, "negative full scale");

        if (failures == 0) begin
            $display("PASS: DOC mixer scaling and saturation");
            $finish;
        end

        $fatal(1, "FAIL: %0d DOC mixer check(s) failed", failures);
    end

endmodule
