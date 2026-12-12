`timescale 1ns / 1ps

// From the repository root:
// iverilog -g2012 -s shr_display_select_tb -o /tmp/shr_display_select_tb.out \
//     hdl/video/shr_display_select.sv \
//     boards/a2n20v2-GS/tests/shr_display_select_tb.sv
// vvp /tmp/shr_display_select_tb.out
//
// The Apple II renderer latches its modes at vsync unless it is held.  When a
// program leaves SHR in the middle of a frame, the vsync that puts the Apple
// II picture back must find it running, or that frame is drawn in the
// renderer's power-on modes.

module shr_display_select_tb;
    logic clk = 0, reset_n = 0, vsync = 0, shrg = 0;
    wire use_shr, hold;
    int failures = 0, latches = 0;
    always #5 clk = ~clk;

    shr_display_select dut (
        .clk_i(clk), .reset_n_i(reset_n), .vsync_i(vsync), .shrg_i(shrg),
        .use_shr_o(use_shr), .hold_apple_o(hold)
    );

    always @(posedge clk) if (vsync && !hold) latches <= latches + 1;

    task check(input logic ok, input string what);
        if (!ok) begin failures++; $display("FAIL: %s", what); end
    endtask
    task frame;
        @(negedge clk) vsync = 1;
        @(negedge clk) vsync = 0;
        repeat (4) @(negedge clk);
    endtask

    initial begin
        repeat (2) @(negedge clk);
        reset_n = 1;
        frame;
        check(!use_shr && !hold && latches == 1, "Apple II picture at power-on");
        @(negedge clk) shrg = 1;
        @(negedge clk) check(!use_shr && !hold, "SHR on mid-frame waits for vsync");
        frame;
        check(use_shr && hold && latches == 2, "SHR shown, the other renderer held");
        frame;
        check(use_shr && hold && latches == 2, "still held a frame later");
        @(negedge clk) shrg = 0;
        @(negedge clk) check(use_shr && !hold, "SHR off mid-frame lets it run, the choice waits");
        frame;
        check(!use_shr && latches == 3, "it latched its modes at the vsync that shows it");
        if (failures == 0) $display("PASS: shr_display_select");
        $finish;
    end
endmodule
