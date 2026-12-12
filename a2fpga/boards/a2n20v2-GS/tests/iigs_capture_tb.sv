`timescale 1ns/1ps

// From the repository root:
// $ verilator --binary --timing -O3 -Wno-fatal -Wno-lint -Wno-style \
//     --top-module iigs_capture_tb -Mdir /tmp/iigs_capture_tb \
//     hdl/bus/a2bus_if.sv hdl/memory/a2mem_if.sv hdl/memory/mem_port_if.sv \
//     hdl/video/iigs_capture.sv boards/a2n20v2-GS/tests/iigs_capture_tb.sv
// /tmp/iigs_capture_tb/Viigs_capture_tb
//
// Bus writes through iigs_capture into a memory that answers each request
// after DELAY clocks: where each byte lands, how many writes it takes, and
// the soft switches.

module iigs_capture_tb;
  localparam int DELAY = 40;
  localparam int SHR = 'h18000;
  logic clk = 0, rst_n = 0, sys_n = 0;
  always #9.26 clk = ~clk;

  a2bus_if a2();
  a2mem_if am();
  mem_port_if #(.PORT_ADDR_WIDTH(21), .DATA_WIDTH(32), .DQM_WIDTH(4), .PORT_OUTPUT_WIDTH(32)) m();
  logic [7:0] dropped;
  iigs_capture dut(.a2bus_if(a2), .a2mem_if(am), .mem_if(m), .dropped_o(dropped));

  logic [15:0] addr = 0; logic [7:0] data = 0; logic wr = 0, b0 = 0, strobe = 0, p1 = 0, m2 = 0;
  assign a2.clk_logic = clk, a2.system_reset_n = sys_n, a2.device_reset_n = rst_n;
  assign a2.addr = addr, a2.data = data, a2.rw_n = !wr, a2.m2b0 = b0, a2.m2sel_n = !m2;
  assign a2.data_in_strobe = strobe && m2, a2.phi1_posedge = p1;

  // One bus cycle of 53 clocks.  Bank $E1 shows as m2b0.
  task automatic cycle(input [15:0] a, input [7:0] d, input bit w, input bit bank);
    @(posedge clk); #1 addr = a; data = d; wr = w; b0 = bank; m2 = 1;
    repeat (20) @(posedge clk); #1 strobe = 1;
    @(posedge clk); #1 strobe = 0;
    repeat (8) @(posedge clk); #1 p1 = 1;
    @(posedge clk); #1 p1 = 0;
    repeat (22) @(posedge clk); #1 wr = 0; m2 = 0;
  endtask
  task automatic w(input [15:0] a, input [7:0] d, input bit bank = 0); cycle(a, d, 1, bank); endtask
  task automatic r(input [15:0] a); cycle(a, 8'h00, 0, 0); endtask
  task automatic drain; repeat (3000) @(posedge clk); endtask

  logic [31:0] mem [0:'h1FFFF];
  int writes = 0, wait_r = 0; bit busy = 0, prev = 0;
  assign m.q = 0, m.available = !busy;
  initial m.ready = 0;
  always @(posedge clk) begin
    m.ready <= 0; prev <= m.wr;
    if (m.wr && !prev) begin
      busy <= 1; wait_r <= DELAY; writes++;
      for (int k = 0; k < 4; k++) if (m.byte_en[k]) mem[m.addr][8*k +: 8] <= m.data[8*k +: 8];
    end else if (busy) begin
      wait_r <= wait_r - 1;
      if (wait_r == 1) begin m.ready <= 1; busy <= 0; end
    end
    if (m.rd || m.burst || m.burst8) bad("the capture port read");
  end

  int errors = 0;
  function automatic void bad(input string s); errors++; if (errors < 12) $display("bad: %s", s); endfunction
  // The flat copy: word addr[15:1], lane {addr[0], aux}.
  task automatic flat(input [15:0] a, input bit aux, input [7:0] want, input string s);
    if (mem[a >> 1][8*{a[0], aux} +: 8] !== want)
      bad($sformatf("%s: flat %0d/%h is %h, not %h", s, aux, a, mem[a >> 1][8*{a[0], aux} +: 8], want));
  endtask
  task automatic sw(input logic got, input bit want, input string s); if (got !== want) bad({s, " is wrong"}); endtask
  function automatic [7:0] pic(input int o); return 8'((o * 73 + (o >> 7) * 19) ^ (o >> 3)); endfunction
  task automatic check_shr(input string s);
    int n; n = 0;
    for (int o = 0; o < 32768; o++) if (mem[SHR + o / 4][8*(o % 4) +: 8] !== pic(o)) n++;
    if (n != 0) bad($sformatf("%s: %0d SHR bytes wrong", s, n));
  endtask
  task automatic clear_shr; for (int o = 0; o < 8192; o++) mem[SHR + o] = 32'hDEADBEEF; endtask

  int t0;
  initial begin
    for (int k = 0; k < 'h20000; k++) mem[k] = 32'h0;
    repeat (5) @(posedge clk); rst_n = 1; repeat (5) @(posedge clk); sys_n = 1;
    @(posedge clk);
    sw(am.TEXT_MODE, 1, "TEXT at reset"); sw(am.PAGE2, 0, "PAGE2 at reset"); sw(am.COL80, 0, "COL80 at reset");
    sw(am.SHRG_MODE, 0, "SHR at reset");
    if (am.TEXT_COLOR !== 4'hF || am.BACKGROUND_COLOR !== 4'h0) bad("text colors at power-up");
    repeat (60000) @(posedge clk);
    // The text page starts as spaces, both banks.
    for (int a = 'h400; a < 'h800; a++) begin flat(16'(a), 0, 8'hA0, "power-up"); flat(16'(a), 1, 8'hA0, "power-up"); end
    if (writes != 512) bad($sformatf("power-up fill took %0d writes", writes));

    // Text, through each way to reach the auxiliary bank.
    w(16'h0400, 8'h11); w(16'h0401, 8'h12); w(16'h0BFF, 8'h13); w(16'h0400, 8'h21, 1); w(16'h0401, 8'h22, 1);
    w(16'hC001, 0); r(16'hC055); w(16'h0402, 8'h31); r(16'hC054); w(16'h0402, 8'h32); w(16'hC000, 0);
    w(16'hC005, 0); w(16'h0403, 8'h41); w(16'hC004, 0); w(16'h0403, 8'h42);
    w(16'h0300, 8'h55); w(16'h0C00, 8'h55); w(16'h1FFF, 8'h55); w(16'h6000, 8'h55);
    drain();
    flat(16'h0400, 0, 8'h11, "main"); flat(16'h0401, 0, 8'h12, "main"); flat(16'h0BFF, 0, 8'h13, "main");
    flat(16'h0400, 1, 8'h21, "bank E1"); flat(16'h0401, 1, 8'h22, "bank E1");
    flat(16'h0402, 1, 8'h31, "80STORE"); flat(16'h0402, 0, 8'h32, "80STORE");
    flat(16'h0403, 1, 8'h41, "RAMWRT"); flat(16'h0403, 0, 8'h42, "RAMWRT");
    flat(16'h0300, 0, 0, "outside"); flat(16'h0C00, 0, 0, "outside"); flat(16'h1FFF, 0, 0, "outside"); flat(16'h6000, 0, 0, "outside");

    // The soft switches, one at a time.
    r(16'hC050); sw(am.TEXT_MODE, 0, "C050"); r(16'hC051); sw(am.TEXT_MODE, 1, "C051");
    r(16'hC053); sw(am.MIXED_MODE, 1, "C053"); r(16'hC052); sw(am.MIXED_MODE, 0, "C052");
    r(16'hC055); sw(am.PAGE2, 1, "C055"); r(16'hC054); sw(am.PAGE2, 0, "C054");
    r(16'hC057); sw(am.HIRES_MODE, 1, "C057"); r(16'hC056); sw(am.HIRES_MODE, 0, "C056");
    r(16'hC05E); sw(am.AN3, 0, "C05E"); r(16'hC05F); sw(am.AN3, 1, "C05F");
    w(16'hC00D, 0); sw(am.COL80, 1, "C00D"); r(16'hC00C); sw(am.COL80, 1, "a read of C00C");
    w(16'hC00C, 0); sw(am.COL80, 0, "C00C"); w(16'hC00F, 0); sw(am.ALTCHAR, 1, "C00F"); w(16'hC00E, 0);
    w(16'hC068, 8'h70); sw(am.PAGE2, 1, "C068 bit 6"); sw(am.RAMRD, 1, "C068 bit 5"); sw(am.RAMWRT, 1, "C068 bit 4");
    w(16'hC068, 8'h00); sw(am.PAGE2, 0, "C068 bit 6"); sw(am.RAMWRT, 0, "C068 bit 4");
    w(16'hC022, 8'hF6); w(16'hC034, 8'h05);
    if (am.TEXT_COLOR !== 4'hF || am.BACKGROUND_COLOR !== 4'h6) bad("C022"); if (am.BORDER_COLOR !== 4'h5) bad("C034");

    // The hi-res pages of both banks.
    w(16'h2000, 8'h61); w(16'h5FFF, 8'h62); t0 = writes; w(16'h2001, 8'h63, 1); drain();
    flat(16'h2000, 0, 8'h61, "hi-res"); flat(16'h5FFF, 0, 8'h62, "hi-res");
    if (mem[SHR][23:16] !== 8'h63) bad("double hi-res: an auxiliary byte is not among the SHR page's even bytes");
    if (writes - t0 != 1) bad("a bank E1 hi-res byte took more than one write");

    // The same SHR picture, written three ways.
    w(16'hC029, 8'hC1); clear_shr(); t0 = writes;
    for (int o = 0; o < 32768; o++) w(16'h2000 + 16'(o), pic(o), 1);
    drain(); check_shr("SHR on"); if (writes - t0 != 32768) bad($sformatf("SHR took %0d writes", writes - t0));
    w(16'hC029, 8'h41); clear_shr();
    for (int o = 0; o < 32768; o++) w(16'h2000 + 16'(o), pic(o), 1);
    drain(); check_shr("linear, SHR off");
    w(16'hC029, 8'h01); clear_shr();
    // Bit 6 off: the even bytes are at $2000-$5FFF, the odd at $6000-$9FFF.
    for (int o = 0; o < 32768; o++) w(16'h2000 + 16'(o / 2) + (o % 2 ? 16'h4000 : 16'h0), pic(o), 1);
    drain(); check_shr("not linear");

    // Bank $E0 with SHR on: one write a byte, and the SHR page unharmed.
    w(16'hC029, 8'hC1); t0 = writes;
    for (int o = 0; o < 400; o++) w(16'h2000 + 16'(o), 8'(o));
    drain(); if (writes - t0 != 400) bad($sformatf("400 bank E0 bytes took %0d writes", writes - t0));
    check_shr("after bank E0"); flat(16'h2005, 0, 8'h05, "bank E0");
    if (dropped !== 0) bad("writes were dropped");

    sys_n = 0; repeat (5) @(posedge clk); sys_n = 1; @(posedge clk);
    sw(am.SHRG_MODE, 0, "SHR after reset"); sw(am.TEXT_MODE, 1, "TEXT after reset");
    t0 = writes; repeat (60000) @(posedge clk); if (writes != t0) bad("the power-up fill ran again");
    $display("%s errors=%0d dropped=%0d", errors == 0 ? "PASS" : "FAIL", errors, dropped); $finish;
  end
endmodule
