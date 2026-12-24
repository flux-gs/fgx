`timescale 1ns/1ps

// From the repository root:
// iverilog -g2012 -s doc_halt_position_tb \
//     -o /tmp/doc_halt_position_tb.out \
//     boards/a2n20v2-GS/tests/doc_halt_position_tb.sv \
//     hdl/sound/doc5503.sv
// vvp /tmp/doc_halt_position_tb.out
//
// Where a halted oscillator starts again, as measured on a IIgs's DOC: after
// a halt with $01 it goes on from the byte it had reached, and after a halt
// with $03 (halted, one-shot) it starts at the first byte of its table.

module doc_halt_position_tb;

    logic clk = 1'b0, reset_n = 1'b0, clk_en = 1'b0;
    logic cs_n = 1'b1, we_n = 1'b1;
    logic [7:0] addr = 8'd0, data = 8'd0;
    logic [16:0] wave_address;
    logic wave_rd, wave_ready = 1'b0;
    logic [7:0] last_byte = 8'd0;
    integer failures = 0, en_count = 0;

    always #9 clk = ~clk;
    always @(posedge clk) begin
        clk_en <= (en_count == 6);
        en_count <= (en_count == 6) ? 0 : en_count + 1;
        wave_ready <= wave_rd;
        if (wave_rd) last_byte <= wave_address[7:0];
    end

    doc5503 dut (
        .clk_i(clk), .reset_n_i(reset_n), .clk_en_i(clk_en),
        .cs_n_i(cs_n), .we_n_i(we_n), .addr_i(addr), .data_i(data),
        .data_o(), .wave_address_o(wave_address), .wave_rd_o(wave_rd),
        .wave_data_ready_i(wave_ready), .wave_data_i(8'h90),
        .mono_mix_o(), .left_mix_o(), .right_mix_o(), .channel_o(),
        .ready_o(), .debug_osc_en_o(), .debug_osc_mode_o(),
        .debug_osc_halt_o(), .diag_fetches_o(), .diag_late_o(),
        .diag_mixes_o(), .diag_clips_o(), .left_sum_o(), .right_sum_o(),
        .mono_sum_o()
    );

    task automatic wr(input logic [7:0] a, input logic [7:0] d);
        begin
            @(negedge clk); addr = a; data = d; we_n = 1'b0; cs_n = 1'b0;
            repeat (4) @(negedge clk); cs_n = 1'b1; we_n = 1'b1;
            repeat (200) @(negedge clk);
        end
    endtask

    task automatic check(input logic [7:0] halt, input logic keeps);
        logic [7:0] pos0, pos1;
        begin
            wr(8'hA0, 8'h03);
            repeat (2000) @(negedge clk);
            wr(8'hA0, 8'h00);
            repeat (30000) @(negedge clk);
            wr(8'hA0, halt);
            repeat (2000) @(negedge clk);
            pos0 = last_byte;
            wr(8'hA0, 8'h00);
            pos1 = last_byte;
            if (pos0 < 8 || pos1 != (keeps ? pos0 + 8'd1 : 8'd0)) begin
                $display("  halt $%02x: byte %0d, then %0d", halt, pos0, pos1);
                failures++;
            end
        end
    endtask

    initial begin
        repeat (4) @(negedge clk);
        reset_n = 1'b1;
        repeat (20000) @(negedge clk);
        wr(8'hE1, 8'h00);           // one oscillator: 3 cycles a scan
        wr(8'h00, 8'h00); wr(8'h20, 8'h02);     // a byte a scan
        wr(8'h40, 8'hFF); wr(8'h80, 8'h00); wr(8'hC0, 8'h00);
        check(8'h01, 1'b1);
        check(8'h03, 1'b0);
        if (failures == 0) $display("PASS: doc halt position");
        else $display("FAIL: doc halt position");
        $finish;
    end
endmodule
