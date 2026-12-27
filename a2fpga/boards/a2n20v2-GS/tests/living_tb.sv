`timescale 1ns/1ps

// From the repository root:
// $ verilator --binary --timing -O3 -Wno-fatal -Wno-lint -Wno-style \
//     -CFLAGS -I$PWD/emulation/mame/overlay/src/devices/bus/a2bus \
//     --top-module living_tb -Mdir /tmp/living_tb \
//     hdl/memory/mem_port_if.sv hdl/video/living.sv \
//     boards/a2n20v2-GS/tests/living_tb.sv $PWD/boards/a2n20v2-GS/tests/effects_tb.c
// /tmp/living_tb/Vliving_tb
//
// Whole frames of the living layer against a2fpga_effects.ipp, cell by cell:
// any tables at all, and then ones that are of some use.

module living_tb;
  import "DPI-C" function void far_put(input int what, input int at, input int value);
  import "DPI-C" function void far_live();
  import "DPI-C" function int far_cell(input int at);
  logic clk = 0, rst_n = 0; always #9.26 clk = ~clk;
  logic start = 0, run = 1, mwe = 0, rwe = 0, ewe = 0, awe = 0, busy; logic [7:0] ra = 0, rd = 0, edge_b = 0; logic [3:0] aa = 0; logic signed [11:0] ad = 0;
  mem_port_if #(.PORT_ADDR_WIDTH(21), .DATA_WIDTH(32), .DQM_WIDTH(4), .PORT_OUTPUT_WIDTH(32)) m();
  living dut(.clk, .rst_n, .start_i(start), .run_i(run), .edge_i(edge_b), .busy_o(busy), .mat_we_i(mwe), .react_we_i(rwe), .emit_we_i(ewe),
    .ram_addr_i(ra), .ram_data_i(rd), .aim_we_i(awe), .aim_addr_i(aa), .aim_data_i(ad), .mem_if(m));

  logic [31:0] mem [0:14399]; int wt = 0, beat = 8, errors = 0, writes = 0; logic [20:0] at; bit wp = 0;
  always @(posedge clk) begin
    m.ready <= 0; m.q <= 'x;
    if (m.rd) begin if (wt != 0 || beat < 8 || m.addr[2:0] != 0) begin errors++; $display("a bad read at %h", m.addr); end at = m.addr - 21'h160000; wt = $urandom_range(3, 30); beat = 8; end
    else if (wt > 0) begin wt--; if (wt == 0) begin if (wp) begin wp = 0; m.ready <= 1; end else beat = 0; end end
    else if (beat < 8) begin m.ready <= 1; m.q <= mem[int'(at) + beat]; beat++; end
    else if (m.wr && !m.ready) begin
      if (m.addr - 21'h160000 >= 14400) begin errors++; $display("a write at %h", m.addr); end
      for (int k = 0; k < 4; k++) if (m.byte_en[k]) mem[m.addr - 21'h160000][8*k +: 8] = m.data[8*k +: 8];
      writes++; wp = 1; wt = $urandom_range(2, 12);
    end
  end
  initial begin m.ready = 0; m.available = 1; end

  task automatic put(input int what, input int a, input int v);       // 0 materials, 1 reactions, 2 sources, 3 the edge, 4 a wire's aim
    @(posedge clk); ra <= 8'(a); rd <= 8'(v); mwe <= what == 0; rwe <= what == 1; ewe <= what == 2; awe <= what == 4; aa <= 4'(a); ad <= 12'(v);
    if (what == 3) edge_b <= 8'(v);
    @(posedge clk); {mwe, rwe, ewe, awe} <= 0; far_put(what, a, v);
  endtask
  task automatic cells(input int kind);
    for (int k = 0; k < 57600; k++) begin
      automatic logic [7:0] v = kind == 0 ? 8'($urandom) : ($urandom % 3 == 0) ? 8'($urandom % 7 * 16 + $urandom % 16) : 8'd0;
      mem[k/4][8*(k % 4) +: 8] = v; far_put(5, k, int'(v));
    end
  endtask
  task automatic frames(input string s, input int n);
    automatic int bad = 0, changed = 0, c = 0, longest = 0;
    for (int f = 0; f < n && bad == 0; f++) begin
      @(posedge clk); start <= 1; @(posedge clk); start <= 0; c = 0; writes = 0;
      do begin @(posedge clk); c++; end while (busy || c < 4);
      if (c > longest) longest = c;
      far_live(); changed += writes;
      for (int k = 0; k < 57600; k++) if (int'(mem[k/4][8*(k % 4) +: 8]) != far_cell(k)) begin
        if (bad < 4) $display("  frame %0d, %0d,%0d: %h, not %h", f, k % 320, k/320, mem[k/4][8*(k % 4) +: 8], far_cell(k)); bad++; end
    end
    if (bad != 0) begin errors++; $display("bad: %s: %0d cells", s, bad); end
    else $display("ok   %s (%0d frames, %0d words written, at most %0d of 900,000 clocks)", s, n, changed, longest);
  endtask
  initial begin
    far_put(6, 0, 0);
    repeat (4) @(posedge clk); rst_n = 1;
    for (int k = 0; k < 128; k++) put(0, k, 0);
    for (int k = 0; k < 256; k++) put(1, k, 0);
    for (int k = 0; k < 128; k++) put(2, k, 0);
    for (int k = 0; k < 16; k++) put(4, k, 0);
    cells(0); frames("nothing moves", 1);
    // Sand 1, water 2, gas 3, stone 4.
    put(0, 0, 'h14); put(0, 1, 15); put(0, 8, 'h3C); put(0, 9, 15); put(0, 16, 'h78); put(0, 17, 15); put(0, 24, 'h72); put(0, 25, 11); put(3, 0, 'h40);
    cells(1); frames("sand, water, gas and stone", 12);
    for (int s = 0; s < 16; s++) begin
      put(2, s*8, $urandom); put(2, s*8 + 1, s % 2); put(2, s*8 + 2, $urandom % 200); put(2, s*8 + 3, $urandom % 90); put(2, s*8 + 4, 1 + $urandom % 9);
      put(2, s*8 + 5, $urandom % 80); put(2, s*8 + 6, s == 3 ? 0 : $urandom); put(2, s*8 + 7, s % 4); put(4, s, int'($urandom % 600) - 300);
    end
    frames("and sources, driven by the wires", 6);
    for (int t = 0; t < 12; t++) begin
      for (int k = 0; k < 128; k++) put(0, k, $urandom);
      if (t % 2 == 1) for (int k = 0; k < 16; k++) put(0, k*8 + 1, 15);
      for (int k = 0; k < 256; k++) put(1, k, t % 3 == 0 ? $urandom | 15 : $urandom);
      put(3, 0, $urandom); cells(t % 2); frames("any rules at all", 4);
    end
    run = 0; @(posedge clk); start <= 1; @(posedge clk); start <= 0; repeat (20) @(posedge clk); if (busy) begin errors++; $display("bad: it runs when it is not to"); end
    if (errors != 0) $fatal(1, "living_tb: %0d errors", errors);
    $display("living_tb: PASS"); $finish;
  end
endmodule
