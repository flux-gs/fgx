`timescale 1ns/1ps

// From the repository root:
// $ verilator --binary --timing -O3 -Wno-fatal -Wno-lint -Wno-style \
//     --top-module card_layers_tb -Mdir /tmp/card_layers_tb \
//     hdl/memory/mem_port_if.sv hdl/video/card_layers.sv \
//     boards/a2n20v2-GS/tests/card_layers_tb.sv
// /tmp/card_layers_tb/Vcard_layers_tb [+wait=CLOCKS]
//
// Whole frames of card_layers against a picture worked out here pixel by
// pixel from the same memory and registers.

module card_layers_tb;
  logic clk = 0, px = 0, rst_n = 0;
  always #9.26 clk = ~clk;
  always #6.734 px = ~px;
  logic [10:0] cx = 0; logic [9:0] cy = 700;
  always @(posedge px) if (cx == 1649) begin cx <= 0; cy <= cy == 749 ? 0 : cy + 1; end else cx <= cx + 1;

  logic en = 1, wide = 0, page = 0, commit = 0, we = 0; logic [4:0] layers = 1;
  logic [9:0] ax = 0, ay = 0, bx = 0, by = 0; logic [10:0] sa = 0; logic [7:0] sd = 0, index, late; logic idle;
  logic cells = 0, aver = 0; int wl = 0, wr = 640, wt0 = 0, wb = 360; int cr [3], cc [3], cu [3], cv [3];
  wire [39:0] window = {10'(wb), 10'(wt0), 10'(wr), 10'(wl)};
  wire [71:0] cell_at = {5'(cv[2]), 10'(cr[2]), 4'(cc[2]), 5'(cu[2]), 5'(cv[1]), 10'(cr[1]), 4'(cc[1]), 5'(cu[1]), 5'(cv[0]), 10'(cr[0]), 4'(cc[0]), 5'(cu[0])};
  mem_port_if #(.PORT_ADDR_WIDTH(21), .DATA_WIDTH(32), .DQM_WIDTH(4), .PORT_OUTPUT_WIDTH(32)) m0(), m1();
  card_layers dut(.clk(clk), .clk_pixel(px), .rst_n(rst_n), .enable_i(en), .wide_i(wide), .page_i(page), .layers_i(layers),
    .a_x_i(ax), .a_y_i(ay), .b_x_i(bx), .b_y_i(by), .cells_i(cells), .a_average_i(aver), .window_i(window), .cell_at_i(cell_at), .sprite_we_i(we), .sprite_addr_i(sa), .sprite_data_i(sd), .sprite_commit_i(commit),
    .read0_if(m0), .read1_if(m1), .hdmi_cx(cx), .hdmi_cy(cy), .index_o(index), .late_lines_o(late), .idle_o(idle));

  // Memory: 8 words on each port, the first `lat` clocks after the request;
  // the SDRAM gives one port's words at a time, two to a clock.
  logic [31:0] mem [0:'h1FFFFF]; int lat = 14, errors = 0;
  int wt [2] = '{0, 0}, beat [2] = '{8, 8}; logic [20:0] at [2];
  task automatic port(input int p, input logic rd, input logic [20:0] addr, output logic rdy, output logic [31:0] q);
    rdy = 0; q = 'x;
    if (rd) begin
      if (wt[p] != 0 || beat[p] < 8) begin errors++; $display("port %0d: a read before the last one ended", p); end
      if (addr[2:0] != 0) begin errors++; $display("unaligned %h", addr); end
      at[p] = addr; wt[p] = lat; beat[p] = 8;
    end else if (wt[p] > 0) begin wt[p]--; if (wt[p] == 0) beat[p] = 0; end
    else if (beat[p] < 8) begin rdy = 1; q = mem[at[p] + 21'(beat[p])]; beat[p]++; end
  endtask
  logic r0, r1; logic [31:0] q0, q1;
  always @(posedge clk) begin
    port(0, m0.rd, m0.addr, r0, q0); port(1, m1.rd, m1.addr, r1, q1);
    m0.ready <= r0; m0.q <= q0; m1.ready <= r1; m1.q <= q1;
  end
  initial begin m0.ready = 0; m1.ready = 0; m0.available = 1; m1.available = 1; end
  int lt = 0, longest = 0;
  always @(posedge clk) begin if (dut.start_r) lt = 0; else lt++; if (dut.state_r != dut.L_IDLE && lt > longest) longest = lt; end

  // Sprites as the program wrote them, and as the frame should show them.
  logic [7:0] tab [0:2047];
  function automatic logic [7:0] byte_at(input int word, input int n); return mem[word + n/4][8*(n % 4) +: 8]; endfunction
  function automatic logic [7:0] tile_px(input int t, input int x, input int y); return byte_at((t < 2048 ? 'h0C0000 : 'h140000) + (t % 2048)*64, y*16 + x); endfunction
  function automatic logic [7:0] layer_px(input int map, input int x, input int y);
    automatic int e = int'(mem[map + (y/16 % 64)*32 + (x/16 % 64)/2][16*((x/16) % 2) +: 16]);
    if (e % 2048 == 0) return 0;
    return tile_px(e % 2048, (e & 'h4000) != 0 ? 15 - x%16 : x%16, (e & 'h8000) != 0 ? 15 - y%16 : y%16);
  endfunction
  // Cell layer n (B, A, C) at a place in the window.
  function automatic logic [7:0] cell_px(input int n, input int x, input int y);
    automatic int u = x - wl + cu[n], v = y - wt0 + cv[n], col = (cc[n] + u/24) % 16, row = (cr[n] + v/28) % 1024;
    automatic int e = int'(mem['h0E2000 + n*'h2000 + row*8 + col/2][16*(col % 2) +: 16]) % 1024;
    if (e == 0) return 0;
    return byte_at('h100000 + e*256, (v % 28)*32 + u % 24);
  endfunction
  // The sprites over c, back to front, each by its mode (descriptor byte 7).
  function automatic logic [7:0] sprites_over(input logic [7:0] c, input int x, input int y, input int depth);
    for (int s = 255; s >= 0; s--) begin
      automatic int sx = $signed({tab[s*8 + 1], tab[s*8]}), sy = $signed({tab[s*8 + 3], tab[s*8 + 2]});
      automatic int f, w, h, u, v, m; logic [7:0] p; logic [4:0] sum;
      sx = (sx << 16) >>> 16; sy = (sy << 16) >>> 16;
      f = int'(tab[s*8 + 5]); w = int'(tab[s*8 + 6]) % 4 + 1; h = int'(tab[s*8 + 6]) / 4 % 4 + 1;
      u = x - sx; v = y - sy;
      if ((f & 128) == 0 || (cells && (f & 24) == 24 ? 3 : (f & 16) != 0 ? 1 : cells && (f & 8) != 0 ? 2 : 0) != depth || u < 0 || v < 0 || u >= w*16 || v >= h*16) continue;
      if ((f & 64) != 0) u = w*16 - 1 - u;
      if ((f & 32) != 0) v = h*16 - 1 - v;
      p = tile_px((int'(tab[s*8 + 4]) + (f & 7)*256 + int'(tab[s*8 + 6][4])*2048 + v/16*w + u/16) % 4096, u % 16, v % 16);
      if (p == 0) continue;
      m = int'(tab[s*8 + 7]) % 4; sum = {1'b0, c[3:0]} + {1'b0, p[3:0]};
      case (m)
        1: c = {c[7:4], 1'b0, c[3:1]};
        2: c = {p[7:4], sum[4:1]};
        3: c = {tab[s*8 + 7][7:4], p[3:0] | {tab[s*8 + 7][3], 2'b00, tab[s*8 + 7][2]}};
        default: c = p;
      endcase
    end
    return c;
  endfunction
  bit sprites_fit = 1;
  function automatic logic [7:0] want(input int x, input int y);
    logic [7:0] c, l;
    if (wide) return byte_at((page ? 'h080000 : 'h040000) + y*320, x);
    x /= 2; y /= 2;
    c = layers[0] ? byte_at((page ? 'h1B0000 : 'h1A0000) + y*160, x) : 8'd0;
    if (cells) begin
      if (x < wl || x >= wr || y < wt0 || y >= wb) return c;
      if (layers[3]) c = sprites_over(c, x, y, 3);
      if (layers[1]) begin l = cell_px(0, x, y); if (l != 0) c = l; end
      if (layers[3]) c = sprites_over(c, x, y, 1);
      if (layers[2]) begin l = cell_px(1, x, y); if (l != 0) c = aver ? {l[7:4], 4'((int'(l[3:0]) + int'(c[3:0]))/2)} : l; end
      if (layers[3]) c = sprites_over(c, x, y, 2);
      if (layers[4]) begin l = cell_px(2, x, y); if (l != 0) c = l; end
      if (layers[3]) c = sprites_over(c, x, y, 0);
      return c;
    end
    if (layers[1]) begin l = layer_px('h0E0800, x + int'(bx), y + int'(by)); if (l != 0) c = l; end
    if (layers[3]) c = sprites_over(c, x, y, 1);
    if (layers[2]) begin l = layer_px('h0E0000, x + int'(ax), y + int'(ay)); if (l != 0) c = l; end
    if (layers[3]) c = sprites_over(c, x, y, 0);
    return c;
  endfunction

  int wrong = 0; bit cmp = 0;
  always @(negedge px) begin
    automatic int x = cx >= 1643 ? cx - 1643 : cx + 7, y = cx >= 1643 ? (cy == 749 ? 0 : cy + 1) : cy;
    // Every pixel of a 1280 row; every second one of a 640 row, on both lines.
    if (cmp && x < 1280 && y < 720 && (wide || x % 2 == y / 2 % 2) && index !== want(x, y)) begin
      if (wrong < 4) $display("  at %0d,%0d: %h, not %h", x, y, index, want(x, y)); wrong++; end
  end
  task automatic blank; @(posedge px iff (cy == 726 && cx == 0)); endtask
  task automatic check(input string s);
    automatic int l = late;
    blank(); longest = 0; wrong = 0; @(posedge px iff (cy == 749 && cx == 1640)); cmp = 1; blank(); cmp = 0;
    if (wrong != 0 || late != l) begin errors++; $display("bad: %s: %0d pixels, %0d late lines", s, wrong, late - l); end
    else $display("ok   %s (longest line %0d of %0d clocks)", s, longest, wide ? 1200 : 2400);
  endtask
  task automatic sprites(input bit send);
    for (int k = 0; k < 2048; k++) begin @(posedge clk); we <= 1; sa <= 11'(k); sd <= tab[k]; end
    @(posedge clk); we <= 0; commit <= send; @(posedge clk); commit <= 0;
  endtask
  task automatic one(input int s, input int x, input int y, input int tile, input int flags, input int w, input int h);
    {tab[s*8 + 1], tab[s*8]} = 16'(x); {tab[s*8 + 3], tab[s*8 + 2]} = 16'(y);
    tab[s*8 + 4] = 8'(tile); tab[s*8 + 5] = 8'(128 + flags + tile/256 % 8); tab[s*8 + 6] = 8'(w - 1 + (h - 1)*4 + tile/2048*16);
    tab[s*8 + 7] = 0;
  endtask

  initial begin
    void'($value$plusargs("wait=%d", lat));
    for (int k = 0; k < 'h200000; k++) mem[k] = $urandom;
    // Tiles: half see-through, in runs.
    for (int k = 'h0C0000; k < 'h0E0000; k++) if (($urandom & 3) < 2) mem[k] = 0; else if (($urandom & 3) == 0) mem[k] &= 32'hFF0000FF;
    for (int k = 'h140000; k < 'h160000; k++) if (($urandom & 3) < 2) mem[k] = 0; else if (($urandom & 3) == 0) mem[k] &= 32'hFF0000FF;
    for (int k = 0; k < 64; k++) mem['h0E0000 + k*37] = 0;
    foreach (tab[k]) tab[k] = 0;
    repeat (5) @(posedge clk); rst_n = 1; repeat (5) @(posedge clk); sprites(1);
    blank(); check("the 640x360 page"); page = 1; check("its second page");
    layers = 0; check("nothing"); wide = 1; check("the 1280x720 page"); page = 0; check("its first page"); wide = 0;
    layers = 2; check("layer B"); bx = 5; by = 9; check("layer B scrolled");
    layers = 4; ax = 1023; ay = 1000; check("layer A scrolled round its edges");
    layers = 7; ax = 333; ay = 77; bx = 14; check("bitmap and both layers");
    one(0, 100, 50, 64, 0, 1, 1); one(1, 104, 54, 100, 0, 4, 4); one(2, 90, 45, 200, 'h10, 4, 4);
    one(3, -20, 100, 300, 'h40, 4, 2); one(4, 630, 200, 1000, 'h20, 3, 3); one(5, 300, -33, 500, 'h60, 2, 4);
    one(6, 400, 350, 2040, 0, 4, 4); one(7, -32768, 0, 5, 0, 4, 4); one(8, 1000, 20, 5, 0, 4, 4); one(9, -64, 20, 5, 0, 4, 4);
    sprites(0); layers = 8; foreach (tab[k]) if (k % 8 == 5) tab[k] &= 8'h7F; check("sprites not yet committed");
    foreach (tab[k]) if (k % 8 == 5 && k < 80) tab[k] |= 8'h80; sprites(1); check("sprites"); layers = 15; check("sprites among the layers");
    for (int s = 0; s < 256; s++) one(s, (s % 16)*41 - 10, (s/16)*23, $urandom % 4096, int'($urandom & 'h70), 1, 1);
    sprites(1); check("256 small sprites");
    // 64 strips on every row: 16 sprites of 4 tiles across.
    for (int s = 0; s < 256; s++) one(s, (s % 16)*37 + 3, (s/16)*64 + (s & 1)*0, $urandom % 4096, int'($urandom & 'h70), 4, 4);
    sprites(1); check("64 strips on every line, both layers and the bitmap");
    // Modes: shadows, averages and recolourings over each other, over the
    // layers, and side by side on one line (each reads what the last wrote).
    for (int s = 0; s < 256; s++) begin
      // At most 2 rows of 16 sprites, 2 tiles wide, meet a line: 64 strips.
      one(s, (s % 16)*29 + (s / 16)*3, (s/16)*12, $urandom % 4096, int'($urandom & 'h70), 1 + s % 2, 1);
      tab[s*8 + 7] = 8'(($urandom & 'hFC) | s % 4);
    end
    sprites(1); check("sprites in all four modes, overlapping");
    for (int s = 0; s < 256; s++) begin
      one(s, s*2, 80 + s % 3, $urandom % 4096, 0, 1, 1); tab[s*8 + 7] = 8'(1 + s % 2);
      if (s >= 64) tab[s*8 + 5] = 0;
    end
    sprites(1); check("shadows and averages 2 pixels apart on one line");
    // Strips painted on consecutive clocks where one starts where the last
    // one's final four pixels are: each reads what the clock before wrote.
    // The highest number is painted first, so sprite s is 12 to the right of
    // s + 1.  (Run with +wait=1 for the painter never to wait for a read.)
    for (int s = 0; s < 256; s++) begin
      one(s, 20 + 12*(47 - s), 150 + s % 2, $urandom % 4096, 0, 1, 1); tab[s*8 + 7] = 8'(($urandom & 'hFC) | (1 + s % 3));
      if (s >= 48) tab[s*8 + 5] = 0;
    end
    sprites(1); check("modes on strips 12 apart, back to back");
    // Three cell layers in a window, at the worst place for reads (the last
    // cell just shows) and at the first pixel of a cell, with full lists.
    cells = 1; wl = 188; wr = 452; wt0 = 88; wb = 272; layers = 5'b10111;
    foreach (cr[n]) begin cr[n] = 100*n + 7; cc[n] = 5*n; cu[n] = 0; cv[n] = 0; end
    check("three cell layers");
    foreach (cr[n]) begin cr[n] = 1021 - 300*n; cc[n] = 15 - n; cu[n] = 23 - 9*n; cv[n] = 27 - 11*n; end
    check("three cell layers, scrolled and round their edges");
    aver = 1; check("layer A averaging"); aver = 0;
    layers = 5'b11111;
    for (int s = 0; s < 256; s++) begin
      one(s, 175 + (s % 16)*18, 80 + (s/16)*12, $urandom % 4096, int'($urandom & 'h78), 2, 1);
      tab[s*8 + 7] = 8'(($urandom & 'hFC) | ($urandom % 4));
    end
    sprites(1); check("cells with sprites at all four depths, clipped");
    aver = 1; for (int s = 0; s < 256; s++) one(s, 180 + (s % 16)*17, (s/16)*64, $urandom % 4096, int'($urandom & 'h78), 4, 4);
    sprites(1); check("cells and 64 strips on every line"); aver = 0;
    wl = 0; wr = 640; wt0 = 0; wb = 360; layers = 5'b10111; check("cells over the whole picture");
    wl = 101; wr = 102; wt0 = 50; wb = 51; layers = 5'b11111; check("a window of one pixel");
    wl = 300; wr = 300; check("an empty window");
    cells = 0; layers = 15;
    // Too many on a line: the first are whole and nothing is late.
    for (int s = 0; s < 256; s++) one(s, s, 100, 7, 0, 4, 4);
    sprites(1); longest = 0; blank(); blank(); if (late != 0) begin errors++; $display("bad: too many sprites made %0d lines late", late); end else $display("ok   1,024 strips on a line: longest %0d", longest);
    if (errors != 0) $fatal(1, "card_layers_tb: %0d errors", errors);
    $display("card_layers_tb: PASS"); $finish;
  end
endmodule
