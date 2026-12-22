`timescale 1ns/1ps

// From the repository root, with hdl/video/video.hex in the run directory:
// $ verilator --binary --timing -O3 -Wno-fatal -Wno-lint -Wno-style -Wno-MULTIDRIVEN \
//     --top-module mirror_scroll_tb -Mdir /tmp/mirror_scroll_tb \
//     hdl/bus/a2bus_if.sv hdl/memory/a2mem_if.sv hdl/memory/mem_port_if.sv \
//     hdl/sdram/sdram.sv hdl/sdram/sdram_ports.sv hdl/sdram/mem_port_cdc.sv \
//     hdl/video/iigs_capture.sv hdl/video/mirror_720p.sv \
//     boards/a2n20v2-GS/tests/sdram_model.sv boards/a2n20v2-GS/tests/mirror_scroll_tb.sv
// cd hdl/video && /tmp/mirror_scroll_tb/Vmirror_scroll_tb [+per=CLOCKS] [+points=N]
//
// The mirror with the real memory path, at the most the bus can do: one write
// every 1 MHz cycle, to the SHR page and then to bank $E0, with the Ensoniq
// reading its sound memory.  Every word the mirror takes is checked against
// what the bus wrote; a line that is late, or a write that is lost, fails.
// Then the console takes the display and gives it back at N points.

module mirror_scroll_tb;
  localparam int SHR = 'h18000;
  logic c108 = 0, c54 = 0, cpx = 0, rst_n = 0, sys_n = 0, en = 1;
  always #4.63 c108 = ~c108;
  logic half = 0; always @(posedge c108) begin half <= ~half; c54 <= ~half; end
  always #6.734 cpx = ~cpx;

  mem_port_if #(.PORT_ADDR_WIDTH(21), .DATA_WIDTH(32), .DQM_WIDTH(4), .PORT_OUTPUT_WIDTH(32)) p[5:0](), s[5:0]();
  wire [31:0] dq; wire [10:0] sa; wire [3:0] dqm; wire [1:0] ba; wire ncs, nwe, nras, ncas, cke, sclk, initc;
  sdram_ports #(.CLOCK_SPEED_MHZ(108), .NUM_PORTS(6), .PORT_ADDR_WIDTH(21), .PORT_OUTPUT_WIDTH(32),
    .PORT_BASE_ADDR('{21'h180000, 21'h180000, 21'h0, 21'h0, 21'h10000, 21'h10000}), .CAS_LATENCY(2),
    .SETTING_REFRESH_TIMER_NANO_SEC(15000), .SETTING_T_WR_MIN_WRITE_AUTO_PRECHARGE_RECOVERY_NANO_SEC(16),
    .SETTING_USE_FAST_INPUT_REGISTER(1), .BURST_LENGTH(2), .READ_BURST_LENGTH(8), .PORT_BURST_LENGTH(1),
    .DATA_WIDTH(32), .ROW_WIDTH(11), .COL_WIDTH(8), .PRECHARGE_BIT(10), .DQM_WIDTH(4)) sp(
    .clk(c108), .sdram_clk(c108), .reset(!rst_n), .init_complete(initc), .ports(s),
    .SDRAM_DQ(dq), .SDRAM_A(sa), .SDRAM_DQM(dqm), .SDRAM_BA(ba), .SDRAM_nCS(ncs), .SDRAM_nWE(nwe),
    .SDRAM_nRAS(nras), .SDRAM_nCAS(ncas), .SDRAM_CKE(cke), .SDRAM_CLK(sclk));
  sdram_model #(.ROWS(2048), .REPORT(0)) model(.clk(c108), .cke(cke), .ncs(ncs), .nras(nras), .ncas(ncas),
    .nwe(nwe), .ba(ba), .a(sa), .dqm(dqm), .dq(dq));
  for (genvar i = 0; i < 6; i++) begin : cdc
    mem_port_cdc #(.PORT_ADDR_WIDTH(21), .DATA_WIDTH(32), .DQM_WIDTH(4), .PORT_OUTPUT_WIDTH(32))
      u(.clk_client(c54), .clk_sdram(c108), .rst_n(rst_n), .client(p[i]), .sdram(s[i]));
  end
  for (genvar i = 0; i < 6; i++) if (i != 2 && i != 3) begin : idle
    logic rq = 0, pend = 0; int gap = 0; logic [20:0] ad = 0;
    assign p[i].rd = rq, p[i].wr = 0, p[i].addr = ad, p[i].data = 0, p[i].byte_en = 4'hF, p[i].burst = 0, p[i].burst8 = 0;
    // The Ensoniq: a read in every 8 clocks of 7.16 MHz, a little over.
    if (i == 4) always @(posedge c54) begin
      rq <= 0; gap <= gap + 1;
      if (initc && !pend && gap > 52) begin rq <= 1; pend <= 1; ad <= 21'($urandom_range(0, 32767)); gap <= $urandom_range(0, 6); end
      if (p[i].ready) pend <= 0;
    end
  end

  a2bus_if a2(); a2mem_if am();
  logic [15:0] addr = 0; logic [7:0] data = 0; logic wr = 0, b0 = 0, strobe = 0, p1 = 0;
  assign a2.clk_logic = c54, a2.system_reset_n = sys_n, a2.device_reset_n = rst_n, a2.addr = addr, a2.data = data,
         a2.rw_n = !wr, a2.m2b0 = b0, a2.m2sel_n = !wr, a2.data_in_strobe = strobe, a2.phi1_posedge = p1;
  wire [7:0] dropped, late, r, g, b;
  iigs_capture cap(.a2bus_if(a2), .a2mem_if(am), .mem_if(p[3]), .dropped_o(dropped));
  logic [10:0] cx = 0; logic [9:0] cy = 0;
  always @(posedge cpx) if (cx == 1649) begin cx <= 0; cy <= cy == 749 ? 0 : cy + 1; end else cx <= cx + 1;
  mirror_720p dut(.clk(c54), .clk_pixel(cpx), .rst_n(rst_n), .enable_i(en), .sharp_i(1'b0), .a2mem_if(am), .mem_if(p[2]),
    .hdmi_cx(cx), .hdmi_cy(cy), .r_o(r), .g_o(g), .b_o(b), .late_lines_o(late));

  // What the SHR page holds, and what it held: a write is on its way for a while.
  logic [7:0] tr [0:32767], old [0:32767]; longint when_ [0:32767]; longint now = 0;
  always @(posedge c54) now <= now + 1;
  task automatic bw(input [15:0] a, input [7:0] v, input bit bank, input int per);
    @(posedge c54); #0.1 addr = a; data = v; wr = 1; b0 = bank;
    repeat (20) @(posedge c54); #0.1 strobe = 1;
    if (bank && a >= 16'h2000 && a < 16'hA000) begin old[a - 16'h2000] = tr[a - 16'h2000]; tr[a - 16'h2000] = v; when_[a - 16'h2000] = now; end
    @(posedge c54); #0.1 strobe = 0; repeat (8) @(posedge c54); #0.1 p1 = 1; @(posedge c54); #0.1 p1 = 0;
    repeat (per - 31) @(posedge c54); #0.1 wr = 0;
  endtask

  int words = 0, wrong = 0, lines = 0, lt = 0, longest = 0; bit go = 0; logic [20:0] at = 0; int beat = 0; logic dprev = 0;
  always @(posedge c54) begin
    if (p[2].rd) begin at <= p[2].addr; beat <= 0; end
    if (p[2].ready) begin
      beat <= beat + 1;
      if (go && at >= SHR) begin
        automatic int w = (int'(at) - SHR + beat)*4; automatic bit ok = 1; words++;
        for (int k = 0; k < 4; k++)
          if (p[2].q[8*k +: 8] !== tr[w + k] && !(p[2].q[8*k +: 8] === old[w + k] && now - when_[w + k] < 400)) ok = 0;
        if (!ok) begin wrong++; if (wrong < 6) $display("word %0d is %h", w/4, p[2].q); end
      end
    end
    if (dut.ask_w) lt = 0; else lt++;
    if (go && dut.state_r != dut.IDLE && lt > longest) longest = lt;
    dprev <= dut.state_r == dut.DRAW; if (dprev && dut.state_r != dut.DRAW) lines++;
  end

  int per, points, bad = 0, e0w = 0;
  initial begin repeat (20) @(posedge c54); rst_n = 1; end
  initial begin
    if (!$value$plusargs("per=%d", per)) per = 53; if (!$value$plusargs("points=%d", points)) points = 12;
    for (int k = 0; k < 32768; k++) begin tr[k] = 0; old[k] = 0; when_[k] = 0; end
    wait (initc); repeat (50) @(posedge c54); sys_n = 1; bw(16'hC029, 8'hC1, 1, 60);
    for (int a = 0; a < 32768; a++) bw(16'h2000 + 16'(a), a < 32000 ? 8'((a*73 + (a >> 7)*19) ^ (a >> 3)) : a < 32200 ? 8'h80 : 8'(a*5), 1, 53);
    repeat (2000) @(posedge c54); go = 1; repeat (900000) @(posedge c54);
    $display("still:     words %0d wrong %0d, longest line %0d of 3600", words, wrong, longest);
    repeat (2) for (int a = 0; a < 30720; a++) bw(16'h2000 + 16'(a), tr[a + 1280], 1, per);
    $display("scrolling: words %0d wrong %0d, longest line %0d, late %0d, dropped %0d", words, wrong, longest, late, dropped);
    for (int a = 0; a < 40000; a++) bw(16'h2000 + 16'(a % 16384), 8'(a), 0, per);
    $display("bank E0:   words %0d wrong %0d, longest line %0d, late %0d, dropped %0d", words, wrong, longest, late, dropped);
    if (late != 0 || dropped != 0 || longest > 1800) bad++;
    for (int k = 0; k < points; k++) begin
      @(posedge cpx iff (cy == 10'((k*750)/points) && cx == 11'((k*397) % 1650)));
      en = 0; repeat (9000 + k*101) @(posedge c54); if (dut.state_r != dut.IDLE) bad++; en = 1;
      @(posedge cpx iff (cy == 745 && cx == 0)); #1 lines = 0; @(posedge cpx iff (cy == 745 && cx == 0));
      if (lines != 200) begin bad++; $display("point %0d: %0d lines in the frame after", k, lines); end
    end
    if (words < 50000) bad++;
    $display("%s wrong=%0d late=%0d dropped=%0d model errors=%0d", (bad != 0 || wrong != 0 || model.errors != 0) ? "FAIL" : "PASS", wrong, late, dropped, model.errors);
    $finish;
  end
endmodule
