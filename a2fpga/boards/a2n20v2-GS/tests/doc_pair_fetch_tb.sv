`timescale 1ns/1ps

// From the repository root:
// iverilog -g2012 -s doc_pair_fetch_tb \
//     -o /tmp/doc_pair_fetch_tb.out \
//     boards/a2n20v2-GS/tests/doc_pair_fetch_tb.sv \
//     hdl/sound/doc5503.sv
// vvp /tmp/doc_pair_fetch_tb.out
//
// Two one-shot oscillators, left and right, play the same 32K table a
// sample a scan (frequency 512, resolution 7), from a memory that answers
// each fetch after a varying delay.  Every scan's left and right sums must
// be the table's next byte times the volume.  A single oscillator is run
// first as a control.

module doc_pair_fetch_tb;

    logic clk = 1'b0;
    logic reset_n = 1'b0;
    logic clk_en = 1'b0;
    logic cs_n = 1'b1, we_n = 1'b1;
    logic [7:0] addr = 8'd0, data = 8'd0;
    logic [16:0] wave_address;
    logic wave_rd;
    logic wave_ready = 1'b0;
    logic [7:0] wave_data = 8'h80;
    logic [23:0] mixes;
    logic signed [23:0] left_sum, right_sum;
    integer failures = 0;

    always #9 clk = ~clk;               // ~54 MHz

    // 7.159 MHz enable: alternately every 7 and 8 clocks.
    integer en_count = 0, en_period = 7;
    always @(posedge clk) begin
        clk_en <= 1'b0;
        en_count <= en_count + 1;
        if (en_count + 1 >= en_period) begin
            en_count <= 0;
            clk_en <= 1'b1;
            en_period <= (en_period == 7) ? 8 : 7;
        end
    end

    // Sound RAM: a sine in the lower bank.  A fetch is answered after 3 to
    // 17 clocks, varying, as the SDRAM's other traffic would make it.
    logic [7:0] mem [0:131071];
    integer lat = 0, lat_seed = 1;
    logic [16:0] pend_addr;
    always @(posedge clk) begin
        wave_ready <= 1'b0;
        if (wave_rd) begin
            pend_addr <= wave_address;
            lat_seed = (lat_seed * 1103515245 + 12345) & 32'h7fffffff;
            lat <= 3 + (lat_seed >> 8) % 15;
        end else if (lat > 0) begin
            lat <= lat - 1;
            if (lat == 1) begin
                wave_ready <= 1'b1;
                wave_data <= mem[pend_addr];
            end
        end
    end

    doc5503 dut (
        .clk_i(clk), .reset_n_i(reset_n), .clk_en_i(clk_en),
        .cs_n_i(cs_n), .we_n_i(we_n), .addr_i(addr), .data_i(data),
        .data_o(),
        .wave_address_o(wave_address), .wave_rd_o(wave_rd),
        .wave_data_ready_i(wave_ready), .wave_data_i(wave_data),
        .mono_mix_o(), .left_mix_o(), .right_mix_o(), .channel_o(),
        .ready_o(), .debug_osc_en_o(), .debug_osc_mode_o(),
        .debug_osc_halt_o(), .diag_fetches_o(), .diag_late_o(),
        .diag_mixes_o(mixes), .diag_clips_o(),
        .left_sum_o(left_sum), .right_sum_o(right_sum), .mono_sum_o()
    );

    task automatic wr(input logic [7:0] a, input logic [7:0] d);
        begin
            @(negedge clk);
            addr = a; data = d; we_n = 1'b0; cs_n = 1'b0;
            repeat (4) @(negedge clk);
            cs_n = 1'b1; we_n = 1'b1;
            repeat (200) @(negedge clk);   // let the host access be served
        end
    endtask

    // Play n scans and compare; both = start the right oscillator too.
    task automatic run(input string name, input logic both);
        integer scans, bad_l, bad_r, k, first, started;
        logic [23:0] last_mix;
        logic signed [23:0] want;
        begin
            for (k = 0; k < 16; k++) wr(8'hA0 + k, 8'h03);   // halt, at the start
            for (k = 4; k <= 5; k++) begin
                wr(8'h00 + k, 8'h00);
                wr(8'h20 + k, 8'h02);       // 512: a byte a scan
                wr(8'h40 + k, 8'hFF);
                wr(8'h80 + k, 8'h00);
                wr(8'hC0 + k, 8'h3F);       // 32K, resolution 7
            end
            wr(8'hA4, 8'h02);               // one-shot, channel 0 (left)
            if (both) wr(8'hA5, 8'h12);     // one-shot, channel 1 (right)
            // Find the table's position from the first nonzero left sum,
            // then follow it a byte a scan.
            scans = 0; bad_l = 0; bad_r = 0; first = -1; started = 0;
            last_mix = mixes;
            while (scans < 3000) begin
                @(posedge clk);
                if (mixes != last_mix) begin
                    last_mix = mixes;
                    if (!started) begin
                        for (k = 0; k < 64; k++)
                            if (first < 0 && left_sum == ($signed({1'b0, mem[k]}) - 128) * 255)
                                first = k;
                        if (first >= 0) started = 1;
                    end else begin
                        first = first + 1;
                        want = ($signed({1'b0, mem[first]}) - 128) * 255;
                        if (left_sum != want) begin
                            if (bad_l < 4) $display("  %s scan %0d left %0d want %0d", name, scans, left_sum, want);
                            bad_l++;
                        end
                        if (both && right_sum != want) begin
                            if (bad_r < 4) $display("  %s scan %0d right %0d want %0d", name, scans, right_sum, want);
                            bad_r++;
                        end
                        scans++;
                    end
                end
            end
            $display("%s: %0d scans, %0d left and %0d right samples wrong", name, scans, bad_l, bad_r);
            if (bad_l || bad_r) failures++;
        end
    endtask

    initial begin
        integer i;
        for (i = 0; i < 131072; i++)
            mem[i] = 8'd128 + $rtoi(100.0 * $sin(2.0 * 3.14159265 * 440.0 * i / 26320.0));
        for (i = 0; i < 131072; i++) if (mem[i] == 0) mem[i] = 1;
        repeat (4) @(negedge clk);
        reset_n = 1'b1;
        repeat (20000) @(negedge clk);
        wr(8'hE1, 8'h0E);                    // 8 oscillators: a short scan
        run("one oscillator ", 1'b0);
        run("two oscillators", 1'b1);
        if (failures == 0) $display("PASS: doc pair fetch");
        else $display("FAIL: doc pair fetch");
        $finish;
    end
endmodule
