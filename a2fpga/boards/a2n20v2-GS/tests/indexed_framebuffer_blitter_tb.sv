`timescale 1ns/1ps

// From the repository root:
// $ verilator --binary --timing -O3 -Wno-fatal -Wno-lint -Wno-style \
//     --top-module indexed_framebuffer_blitter_tb -Mdir /tmp/blitter_tb \
//     hdl/video/indexed_framebuffer_blitter.sv \
//     boards/a2n20v2-GS/tests/indexed_framebuffer_blitter_tb.sv
// /tmp/blitter_tb/Vindexed_framebuffer_blitter_tb
//
// Random rectangles on both page sizes and in two places of the movable page (pages
// 2 and 3 here), against the same operation done here a pixel at a time; then what is
// refused, and a reset during a read.

module indexed_framebuffer_blitter_tb;
  logic clk = 0, rst_n = 0, sys_n = 1, en = 1, wide = 0;
  always #5 clk = ~clk;
  logic pr = 0, pw = 0, cw = 0, clr = 0, wa, ra = 0, rr = 0; logic [7:0] pd = 0, cd = 0; logic [31:0] rd = 0;
  wire wq, rq, busy, err, inflight; wire [20:0] waddr, raddr; wire [31:0] wdata; wire [3:0] be, pi;
  logic tw = 0; logic [7:0] ta = 0, td = 0; logic [20:0] fp = 0, tp = 0;
  indexed_framebuffer_blitter dut(.clk_i(clk), .reset_n_i(rst_n), .system_reset_n_i(sys_n), .command_enable_i(en), .wide_i(wide),
    .from_place_i(fp), .to_place_i(tp), .same_place_i(fp == tp),
    .packet_reset_i(pr), .packet_write_i(pw), .packet_data_i(pd), .command_write_i(cw), .command_data_i(cd), .error_clear_i(clr), .table_we_i(tw), .table_addr_i(ta), .table_data_i(td),
    .write_request_o(wq), .write_word_address_o(waddr), .write_data_o(wdata), .write_byte_enable_o(be), .write_accept_i(wa),
    .read_request_o(rq), .read_word_address_o(raddr), .read_accept_i(ra), .read_ready_i(rr), .read_data_i(rd),
    .busy_o(busy), .error_o(err), .read_inflight_o(inflight), .packet_index_o(pi));

  logic [7:0] colors [0:255];
  logic [31:0] mem [0:'h1FFFFF]; logic [7:0] model [0:3][0:1048575];
  function automatic int base(input int p); return p == 2 ? 'h062000 : p == 3 ? 'h160000 : wide ? (p ? 'h100000 : 'h0C0000) : (p ? 'h030000 : 'h020000); endfunction
  function automatic int rows(input int p); return p > 1 ? (wide ? 819 : 1024) : (wide ? 720 : 360); endfunction
  function automatic logic [7:0] got(input int p, input int a); return mem[base(p) + a/4][8*(a % 4) +: 8]; endfunction

  // Memory: a write is taken at random; a read gives 8 words after a while.
  int errors = 0, wait_r = 0, beat = 8; logic [20:0] at; bit hold = 0;
  assign wa = wq && busy_n; logic busy_n = 1;
  always @(posedge clk) begin
    busy_n <= ($urandom % 4) != 0;
    if (wq && wa) for (int b = 0; b < 4; b++) if (be[b]) mem[waddr][8*b +: 8] <= wdata[8*b +: 8];
    ra <= rq && !ra && !inflight && ($urandom % 2) == 0;
    rr <= 0;
    if (rq && ra) begin at <= raddr; wait_r <= 12; beat <= 0; if (raddr[2:0] != 0) begin errors++; $display("unaligned read"); end end
    else if (wait_r > 0) begin if (!hold) wait_r <= wait_r - 1; end
    else if (beat < 8) begin rr <= 1; rd <= mem[at + beat]; beat <= beat + 1; end
  end
  task automatic send(input logic [15:0] v [0:5], input logic [7:0] c);
    @(negedge clk); pr = 1; @(negedge clk); pr = 0; pw = 1;
    for (int k = 0; k < 12; k++) begin pd = v[k/2][8*(k % 2) +: 8]; @(negedge clk); end
    pd = c; @(negedge clk); pw = 0; repeat (4) @(negedge clk);
  endtask
  task automatic start(input logic [7:0] c); @(negedge clk); cd = c; cw = 1; @(negedge clk); cw = 0; endtask
  task automatic go(input int op, input int sp, input int dp, input int dx, input int dy, input int w, input int h, input int sx, input int sy, input logic [7:0] c, input string s);
    logic [7:0] row [0:1279]; int stride, n, bad, y;
    stride = wide ? 1280 : 640;
    fp = sp > 1 ? 21'(base(sp)) : 21'($urandom); tp = dp > 1 ? 21'(base(dp)) : 21'($urandom);
    send('{16'(dx), 16'(dy) | {dp > 1, 15'd0}, 16'(w), 16'(h), 16'(sx), 16'(sy) | {sp > 1, 15'd0}}, c); start(8'hC0 | {2'b0, 1'(dp), 1'(sp), 4'(op)});
    n = 0; while (busy && n < 20_000_000) begin @(negedge clk); n++; end
    for (int k = 0; k < h; k++) begin
      y = (op != 1 && sp == dp && dy > sy) ? h - 1 - k : k;
      for (int x = 0; x < w; x++) row[x] = op == 1 ? c : op == 4 ? colors[model[sp][(sy + y)*stride + sx + x]] : model[sp][(sy + y)*stride + sx + x];
      for (int x = 0; x < w; x++) if (op != 3 || row[x] != c) model[dp][(dy + y)*stride + dx + x] = row[x];
    end
    bad = 0; repeat (2) @(negedge clk);
    for (int y = dy > 0 ? dy - 1 : 0; y <= dy + h && y < rows(dp); y++) for (int x = 0; x < stride; x++)
      if (got(dp, y*stride + x) !== model[dp][y*stride + x]) begin if (bad < 3) $display("  at %0d,%0d: %h not %h", x, y, got(dp, y*stride + x), model[dp][y*stride + x]); bad++; end
    if (bad != 0 || err || busy) begin errors++; $display("bad: %s op %0d %0dx%0d at %0d,%0d from %0d,%0d: %0d pixels, error %b", s, op, w, h, dx, dy, sx, sy, bad, err); end
    else if (s != "") $display("ok   %s: %0d clocks", s, n);
  endtask
  task automatic refused(input int dx, input int dy, input int w, input int h, input int sx, input int sy, input logic [7:0] c, input string s);
    send('{16'(dx), 16'(dy), 16'(w), 16'(h), 16'(sx), 16'(sy)}, 0); start(c);
    if (!err || busy) begin errors++; $display("bad: %s was not refused", s); end else $display("ok   refused: %s", s);
    @(negedge clk); clr = 1; @(negedge clk); clr = 0;
  endtask

  initial begin
    repeat (3) @(negedge clk); rst_n = 1;
    for (int k = 0; k < 256; k++) begin colors[k] = 8'($urandom); tw = 1; ta = 8'(k); td = colors[k]; @(negedge clk); end tw = 0;
    for (int size = 0; size < 2; size++) begin
      wide = size[0];
      for (int p = 0; p < 4; p++) for (int a = 0; a < (wide ? 1280 : 640)*rows(p); a++) begin
        model[p][a] = ($urandom % 4 == 0) ? 0 : 8'($urandom); mem[base(p) + a/4][8*(a % 4) +: 8] = model[p][a]; end
      go(1, 0, 0, 0, 0, wide ? 1280 : 640, wide ? 720 : 360, 0, 0, 8'h5A, "fill of a page");
      go(2, 1, 0, 0, 0, wide ? 1280 : 640, wide ? 720 : 360, 0, 0, 0, "copy of a page");
      go(2, 0, 0, 0, 0, wide ? 1280 : 640, 200, 0, 16, 0, "scroll up"); go(2, 0, 0, 0, 16, wide ? 1280 : 640, 200, 0, 0, 0, "scroll down");
      go(2, 1, 1, 101, 50, 300, 9, 100, 50, 0, "a pixel to the right"); go(2, 1, 1, 100, 50, 300, 9, 103, 50, 0, "three to the left");
      go(1, 0, 1, 5, 5, 1, 1, 0, 0, 3, "one pixel");
      go(4, 0, 0, 101, 40, 300, 200, 101, 40, 0, "300 by 200 through the table, where it is"); go(4, 0, 1, 7, 9, 301, 20, 100, 50, 0, "and to the other page");
      go(2, 2, 0, 0, 0, wide ? 1280 : 640, wide ? 720 : 360, 0, 0, 0, "a page from the movable one"); go(2, 0, 3, 0, wide ? 99 : 664, wide ? 1280 : 640, wide ? 720 : 360, 0, 0, 0, "and to its last rows");
      go(2, 2, 2, 0, 16, wide ? 1280 : 640, 200, 0, 0, 0, "scroll down in it"); go(2, 2, 3, 7, 16, 600, 200, 3, 0, 0, "from one place of it to another"); go(1, 0, 2, 5, rows(2) - 1, 9, 1, 0, 0, 7, "fill in its last row");
      for (int k = 0; k < 800; k++) begin
        automatic int w = 1 + $urandom % ($urandom % 8 == 0 ? (wide ? 1280 : 640) : 40), h = 1 + $urandom % 12, W = wide ? 1280 : 640, sp = $urandom % 4, dp = $urandom % 4;
        go(1 + $urandom % 4, sp, dp, $urandom % (W - w + 1), $urandom % (rows(dp) - h + 1), w, h, $urandom % (W - w + 1), $urandom % (rows(sp) - h + 1), ($urandom % 2) ? 0 : 8'($urandom), "");
      end
      $display("ok   800 random rectangles");
      refused(0, 32768 + rows(2) - 1, 4, 2, 0, 0, 8'hC1, "past the movable page's bottom"); refused(0, 0, 4, 2, 0, 32768 + rows(2) - 1, 8'hC2, "a source past it"); refused(0, 0, 4, 2, 0, wide ? 719 : 359, 8'hC2, "a source past the bottom");
      refused(wide ? 1279 : 639, 0, 2, 1, 0, 0, 8'hC1, "past the right edge"); refused(0, wide ? 719 : 359, 1, 2, 0, 0, 8'hC1, "past the bottom");
      refused(0, 0, 0, 1, 0, 0, 8'hC1, "no width"); refused(0, 0, 4, 4, wide ? 1277 : 637, 0, 8'hC2, "a source past the edge");
      refused(0, 0, 4, 4, 0, 0, 8'hC7, "an unknown command"); refused(65535, 0, 4, 4, 0, 0, 8'hC1, "an x that would wrap");
    end
    @(negedge clk); pr = 1; @(negedge clk); pr = 0; pw = 1; @(negedge clk); pw = 0; start(8'hC1);
    if (!err) begin errors++; $display("bad: a short packet"); end
    hold = 1; wide = 0; clr = 1; @(negedge clk); clr = 0; send('{16'd1, 16'd1, 16'd1, 16'd1, 16'd9, 16'd9}, 0); start(8'hC2);
    wait (inflight); @(negedge clk); sys_n = 0; repeat (4) @(negedge clk);
    if (!inflight) begin errors++; $display("bad: a reset dropped a read that is out"); end
    hold = 0; repeat (40) @(negedge clk); if (busy || inflight) begin errors++; $display("bad: the read never ended"); end
    sys_n = 1;
    if (errors != 0) $fatal(1, "indexed_framebuffer_blitter_tb: %0d errors", errors);
    $display("indexed_framebuffer_blitter_tb: PASS"); $finish;
  end
endmodule
