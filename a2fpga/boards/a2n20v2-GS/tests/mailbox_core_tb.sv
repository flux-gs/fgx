`timescale 1ns/1ps

// From the repository root:
// $ verilator --binary --timing -O3 -Wno-fatal -Wno-lint -Wno-style -CFLAGS -I$PWD/mcu/core -CFLAGS -I$PWD/mcu/monocypher \
//     --top-module mailbox_core_tb -Mdir /tmp/mailbox_core_tb \
//     hdl/bus/a2bus_if.sv hdl/mcu/card_uart.sv hdl/mcu/card_mailbox.sv \
//     boards/a2n20v2-GS/tests/mailbox_core_tb.sv \
//     $PWD/boards/a2n20v2-GS/tests/mailbox_core_tb.c $PWD/mcu/core/[acgsu]*.c $PWD/mcu/monocypher/*.c
// /tmp/mailbox_core_tb/Vmailbox_core_tb
//
// The mailbox with the real far end, mcu/core, on its wires: published
// digests, and 2,048 bytes there and back, through $C0B1 and $C0B5 alone.

module mailbox_core_tb;
  import "DPI-C" function void far_init();
  import "DPI-C" function void far_byte(input int b);
  import "DPI-C" function int far_next();
  logic clk = 0, rst_n = 0; always #9.26 clk = ~clk;
  a2bus_if a2(); logic [15:0] addr = 0; logic [7:0] wdata = 0; logic rw_n = 1, strobe = 0, phi0 = 0;
  assign a2.clk_logic = clk, a2.system_reset_n = rst_n, a2.device_reset_n = rst_n, a2.addr = addr, a2.data = wdata,
         a2.rw_n = rw_n, a2.m2sel_n = 0, a2.m2b0 = 0, a2.phi0 = phi0, a2.phi1 = !phi0, a2.data_in_strobe = strobe;
  logic [7:0] rdata; logic rd_en, card_tx, far_tx = 1;
  card_mailbox dut(.clk, .rst_n, .system_reset_n_i(rst_n), .access_i(1'b1), .a2bus_if(a2), .data_o(rdata), .rd_en_o(rd_en), .sound_data_o(), .sound_valid_o(), .sound_start_o(), .sound_end_o(), .sound_want_i(1'b0), .sound_asked_o(), .uart_tx_o(card_tx), .uart_rx_i(far_tx));

  // The far end's UART, 1% slow.
  always begin
    automatic logic [7:0] b; @(negedge card_tx); #757;
    for (int k = 0; k < 8; k++) begin b[k] = card_tx; #505; end
    far_byte(int'(b));
  end
  always begin
    automatic int b = far_next(); if (b < 0) #2000;
    else begin far_tx = 0; #505; for (int k = 0; k < 8; k++) begin far_tx = b[k]; #505; end far_tx = 1; #505; end
  end

  task automatic cyc(input [15:0] a, input bit w, input [7:0] d, output [7:0] q);
    repeat (4) @(posedge clk); #1 addr = a; rw_n = !w; wdata = d; repeat (4) @(posedge clk); #1 phi0 = 1;
    repeat (12) @(posedge clk); q = rdata; repeat (8) @(posedge clk); #1 strobe = 1; @(posedge clk); #1 strobe = 0;
    repeat (6) @(posedge clk); #1 phi0 = 0; rw_n = 1;
  endtask
  logic [7:0] ans [$], q; int errors = 0;
  task automatic ask(input logic [7:0] r [$]);
    cyc(16'hC0B5, 1, 2, q); foreach (r[k]) cyc(16'hC0B1, 1, r[k], q); cyc(16'hC0B5, 1, 1, q);
    do cyc(16'hC0B5, 0, 0, q); while (q[5]);
    if (q[4] || !q[6] || !q[7]) begin errors++; $display("bad: status %h", q); end
    ans = {}; forever begin cyc(16'hC0B5, 0, 0, q); if (!q[7]) break; cyc(16'hC0B1, 0, 0, q); ans.push_back(q); end
  endtask
  task automatic digest(input logic [7:0] r [$], input logic [511:0] want, input int n, input string s);
    automatic bit ok = 1; ask(r); if (ans.size() != n + 2 || ans[0] != r[0] || ans[1] != 0) ok = 0;
    else for (int k = 0; k < n; k++) if (ans[k + 2] != want[8*(n - 1 - k) +: 8]) ok = 0;
    if (!ok) begin errors++; $display("bad: %s", s); end else $display("ok   %s", s);
  endtask
  initial begin
    automatic logic [7:0] r [$]; far_init(); repeat (5) @(posedge clk); rst_n = 1;
    digest('{1, 8'h13, 2, "a", "b", "c"}, 512'hba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad, 32, "SHA-256");
    digest('{2, 8'h13, 3, "a", "b", "c"}, 512'hddaf35a193617abacc417349ae20413112e6fa4e89a97ea20a9eeee64b55d39a2192992a274fc1a836ba3c23a3feebbd454d4423643ce80e2a9ac94fa54ca49f, 64, "SHA-512");
    r = '{3, 0}; for (int k = 0; k < 2046; k++) r.push_back(8'($urandom)); ask(r);
    r[1] = 0; if (ans != r) begin errors++; $display("bad: 2,048 bytes there and back: %0d came", ans.size()); end else $display("ok   2,048 bytes there and back");
    ask('{4, 8'h12, 0}); if (ans.size() != 2 || ans[0] != 4 || ans[1] != 3) begin errors++; $display("bad: a slot with nothing in it"); end else $display("ok   a slot with nothing in it is refused");
    if (errors != 0) $fatal(1, "mailbox_core_tb: %0d errors", errors); $display("mailbox_core_tb: PASS"); $finish;
  end
endmodule
