`timescale 1ns/1ps

// From the repository root:
// $ verilator --binary --timing -O3 -Wno-fatal -Wno-lint -Wno-style \
//     --top-module card_layers_tb -Mdir /tmp/card_layers_tb \
//     hdl/memory/mem_port_if.sv hdl/video/card_layers.sv hdl/video/sprite_hits.sv \
//     boards/a2n20v2-GS/tests/card_layers_tb.sv
// /tmp/card_layers_tb/Vcard_layers_tb [+wait=CLOCKS] [+parts=N +part=0 to N-1]
//
// With +parts only every Nth check is made, so that N can run side by side.
//
// Whole frames of card_layers against a picture worked out here pixel by
// pixel from the same memory and registers.

module card_layers_tb;
  logic clk = 0, px = 0, rst_n = 0;
  always #9.26 clk = ~clk;
  always #6.734 px = ~px;
  logic [10:0] cx = 0; logic [9:0] cy = 700;
  always @(posedge px) if (cx == 1649) begin cx <= 0; cy <= cy == 749 ? 0 : cy + 1; end else cx <= cx + 1;

  logic en = 1, wide = 0, page = 0, commit = 0, we = 0; logic [5:0] layers = 1;
  logic [9:0] ax = 0, ay = 0, bx = 0, by = 0; logic [10:0] sa = 0; logic [7:0] sd = 0, index, late; logic idle;
  logic cells = 0, aver = 0; int wl = 0, wr = 640, wt0 = 0, wb = 360; int cr [3], cc [3], cu [3], cv [3];
  wire [39:0] window = {10'(wb), 10'(wt0), 10'(wr), 10'(wl)};
  wire [74:0] cell_at = {5'(cv[2]), 10'(cr[2]), 5'(cc[2]), 5'(cu[2]), 5'(cv[1]), 10'(cr[1]), 5'(cc[1]), 5'(cu[1]), 5'(cv[0]), 10'(cr[0]), 5'(cc[0]), 5'(cu[0])};
  // The rows' table as it was written, and what moves with it.
  logic wmap = 0, lines = 0, lwe = 0; logic [8:0] la = 0; logic [47:0] ld = 0, ltab [0:511]; int pan = 0, phase = 0, step = 0;
  // The page's place.
  int pox = 0, poy = 0, below = 0, marg = 0; bit pon = 0, plow = 0, bare = 0, near = 0;
  // What the wires add, by number, and the sound's picture.
  logic snd = 0, still = 0, awe = 0; logic [6:0] aa = 0; logic signed [11:0] ad = 0; logic [7:0] wa; logic signed [7:0] wq, wram [0:255]; int aim [0:127];
  always @(posedge clk) wq <= wram[wa];
  mem_port_if #(.PORT_ADDR_WIDTH(21), .DATA_WIDTH(32), .DQM_WIDTH(4), .PORT_OUTPUT_WIDTH(32)) m0(), m1();
  card_layers dut(.clk(clk), .clk_pixel(px), .rst_n(rst_n), .enable_i(en), .wide_i(wide), .page_i(page), .layers_i(layers), .page_at_i({near, bare, 4'(marg), plow, pon, 10'(below), 10'(poy), 11'(pox)}),
    .a_x_i(ax), .a_y_i(ay), .b_x_i(bx), .b_y_i(by), .cells_i(cells), .a_average_i(aver), .window_i(window), .cell_at_i(cell_at), .wide_map_i(wmap), .lines_i(lines), .line_at_i({8'(step), 8'(phase), 16'(pan)}), .sounding_i(snd), .still_i(still), .wave_addr_o(wa), .wave_i(wq), .aim_we_i(awe), .aim_addr_i(aa), .aim_data_i(ad), .frame_o(), .line_we_i(lwe), .line_addr_i(la), .line_data_i(ld), .sprite_we_i(we), .sprite_addr_i(sa), .sprite_data_i(sd), .sprite_commit_i(commit),
    .read0_if(m0), .read1_if(m1), .hdmi_cx(cx), .hdmi_cy(cy), .index_o(index), .late_lines_o(late), .idle_o(idle), .probe_i(21'd0), .probe_o(), .hits_addr_i(9'd0), .hits_data_o(), .hits_count_o());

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
    automatic int cols = wmap ? 32 : 16, rows = wmap ? 512 : 1024;
    automatic int u = cu[n] + cc[n]*24, v = y - wt0 + cv[n] + cr[n]*28, col, row, e;
    if (lines) begin
      automatic logic [47:0] l = ltab[y];
      automatic int rate = (int'(l[8*n +: 8]) ^ 128) - 128, down = (int'(l[32:24]) ^ 256) - 256;
      automatic int sn = snd ? int'(wram[(phase + aim[33] + 256 + (step*y)/64) % 256]) : int'(127.0 * $sin(6.283185307179586 * real'((phase + aim[33] + 2560 + step*y) % 256) / 256.0));
      automatic int wave = (int'(l[47:40]) * ((sn * ((still ? 0 : 64) + aim[34])) >>> 6)) >>> 10;
      u += (rate * ((pan + aim[32]) & 65535)) >>> 6;
      if (l[33 + n]) v += down;
      if (l[36 + n]) begin u += wave; if (l[39]) v += wave >>> 1; end
    end
    u += aim[36 + 2*n]; v += aim[37 + 2*n];
    u = ((u % (cols*24)) + cols*24) % (cols*24) + x - wl; v = ((v % (rows*28)) + rows*28) % (rows*28);
    col = u/24 % cols; row = v/28;
    e = int'(mem['h0E2000 + n*'h2000 + row*(cols/2) + col/2][16*(col % 2) +: 16]) % 1024;
    if (e == 0) return 0;
    return byte_at('h100000 + e*256, (v % 28)*32 + u % 24);
  endfunction
  // The sprites over c, back to front, each by its mode (descriptor byte 7).
  function automatic logic [7:0] sprites_over(input logic [7:0] c, input int x, input int y, input int depth);
    if (bare && pon && y >= below) return c;
    for (int s = 255; s >= 0; s--) begin
      automatic int sx = $signed({tab[s*8 + 1], tab[s*8]}), sy = $signed({tab[s*8 + 3], tab[s*8 + 2]});
      automatic int f, w, h, u, v, m; logic [7:0] p; logic [4:0] sum;
      sx += aim[64 + s/16]; sy += aim[80 + s/16];
      sx = (sx << 16) >>> 16; sy = (sy << 16) >>> 16;
      f = int'(tab[s*8 + 5]); w = int'(tab[s*8 + 6]) % 4 + 1; h = int'(tab[s*8 + 6]) / 4 % 4 + 1;
      u = x - sx; v = y - sy;
      if ((f & 128) == 0 || (wide ? 0 : cells && (f & 24) == 24 ? 3 : (f & 16) != 0 ? 1 : cells && (f & 8) != 0 ? 2 : 0) != depth || u < 0 || v < 0 || u >= w*16 || v >= h*16) continue;
      if ((f & 64) != 0) u = w*16 - 1 - u;
      if ((f & 32) != 0) v = h*16 - 1 - v;
      p = tile_px(((int'(tab[s*8 + 4]) + (f & 7)*256 + aim[96 + s/16]*w*h + 4096) % 2048 + int'(tab[s*8 + 6][4])*2048 + v/16*w + u/16) % 4096, u % 16, v % 16);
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
  // Layer A, or the living layer in its place: a cell is 2 by 2.
  function automatic logic [7:0] live_px(input int x, input int y); return byte_at('h160000 + y/2*80, x/2); endfunction
  // The page, from its place on, round its edges; the one below lies as it is.
  function automatic logic [7:0] page_px(input int x, input int y);
    automatic int w = wide ? 1280 : 640, h = wide ? 720 : 360; automatic bit p = page;
    if (pon) if (y < below) begin x = (x + pox) % w; y = (y + poy) % h; end else p = plow;
    return byte_at((wide ? (p ? 'h080000 : 'h040000) : p ? 'h1B0000 : 'h1A0000) + y*w/4, x);
  endfunction
  function automatic logic [7:0] want(input int x, input int y);
    automatic int w = wide ? 1280 : 640;
    if (near && !wide) begin x = (x + 320)/3; y = 60 + y/3; end else if (!wide) begin x /= 2; y /= 2; end
    if (pon && y < below && (x < marg*8 || x >= w - marg*8)) return 0;
    if (wide) return layers[3] && !(bare && pon && y >= below) ? sprites_over(page_px(x, y), x, y, 0) : page_px(x, y);
    return painted(x, y);
  endfunction
  function automatic logic [7:0] painted(input int x, input int y);
    logic [7:0] c, l;
    c = layers[0] ? page_px(x, y) : 8'd0;
    if (cells) begin
      if (x < wl || x >= wr || y < wt0 || y >= wb) return c;
      if (layers[3]) c = sprites_over(c, x, y, 3);
      if (layers[1]) begin l = cell_px(0, x, y); if (l != 0) c = l; end
      if (layers[3]) c = sprites_over(c, x, y, 1);
      if (layers[5] || layers[2]) begin l = layers[5] ? live_px(x, y) : cell_px(1, x, y); if (l != 0) c = aver ? {l[7:4], 4'((int'(l[3:0]) + int'(c[3:0]))/2)} : l; end
      if (layers[3]) c = sprites_over(c, x, y, 2);
      if (layers[4]) begin l = cell_px(2, x, y); if (l != 0) c = l; end
      if (layers[3]) c = sprites_over(c, x, y, 0);
      return c;
    end
    if (layers[1]) begin l = layer_px('h0E0800, x + int'(bx), y + int'(by)); if (l != 0) c = l; end
    if (layers[3]) c = sprites_over(c, x, y, 1);
    if (layers[5] || layers[2]) begin l = layers[5] ? live_px(x, y) : layer_px('h0E0000, x + int'(ax), y + int'(ay)); if (l != 0) c = l; end
    if (layers[3]) c = sprites_over(c, x, y, 0);
    return c;
  endfunction

  int wrong = 0; bit cmp = 0;
  always @(negedge px) begin
    automatic int x = cx >= 1643 ? cx - 1643 : cx + 7, y = cx >= 1643 ? (cy == 749 ? 0 : cy + 1) : cy;
    // Every pixel of a 1280 row; every second one of a 640 row, on both lines.
    if (cmp && x < 1280 && y < 720 && (wide || near || x % 2 == y / 2 % 2) && index !== want(x, y)) begin
      if (wrong < 4) $display("  at %0d,%0d: %h, not %h", x, y, index, want(x, y)); wrong++; end
  end
  task automatic blank; @(posedge px iff (cy == 726 && cx == 0)); endtask
  int parts = 1, part = 0, checks = 0;
  task automatic check(input string s);
    automatic int l = late;
    blank(); if (checks++ % parts != part) return;
    longest = 0; wrong = 0; @(posedge px iff (cy == 749 && cx == 1640)); cmp = 1; blank(); cmp = 0;
    if (wrong != 0 || late != l) begin errors++; $display("bad: %s: %0d pixels, %0d late lines", s, wrong, late - l); end
    else $display("ok   %s (longest line %0d of %0d clocks)", s, longest, wide ? 1200 : near ? 3600 : 2400);
  endtask
  task automatic wired(input int n, input int v); @(posedge clk); awe <= 1; aa <= 7'(n); ad <= 12'(v); aim[n] = v; @(posedge clk); awe <= 0; endtask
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
    void'($value$plusargs("wait=%d", lat)); void'($value$plusargs("parts=%d", parts)); void'($value$plusargs("part=%d", part));
    for (int k = 0; k < 'h200000; k++) mem[k] = $urandom;
    // Tiles: half see-through, in runs.
    for (int k = 'h0C0000; k < 'h0E0000; k++) if (($urandom & 3) < 2) mem[k] = 0; else if (($urandom & 3) == 0) mem[k] &= 32'hFF0000FF;
    for (int k = 'h140000; k < 'h160000; k++) if (($urandom & 3) < 2) mem[k] = 0; else if (($urandom & 3) == 0) mem[k] &= 32'hFF0000FF;
    for (int k = 0; k < 64; k++) mem['h0E0000 + k*37] = 0;
    for (int k = 'h160000; k < 'h163840; k++) if (($urandom & 3) < 2) mem[k] = 0; else if (($urandom & 3) == 0) mem[k] &= 32'hFF0000FF;
    foreach (aim[k]) aim[k] = 0; foreach (wram[k]) wram[k] = 8'($urandom % 255 - 127);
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
    cells = 1; wl = 188; wr = 452; wt0 = 88; wb = 272; layers = 6'b010111;
    foreach (cr[n]) begin cr[n] = 100*n + 7; cc[n] = 5*n; cu[n] = 0; cv[n] = 0; end
    check("three cell layers");
    foreach (cr[n]) begin cr[n] = 1021 - 300*n; cc[n] = 15 - n; cu[n] = 23 - 9*n; cv[n] = 27 - 11*n; end
    check("three cell layers, scrolled and round their edges");
    aver = 1; check("layer A averaging"); aver = 0;
    layers = 6'b011111;
    for (int s = 0; s < 256; s++) begin
      one(s, 175 + (s % 16)*18, 80 + (s/16)*12, $urandom % 4096, int'($urandom & 'h78), 2, 1);
      tab[s*8 + 7] = 8'(($urandom & 'hFC) | ($urandom % 4));
    end
    sprites(1); check("cells with sprites at all four depths, clipped");
    aver = 1; for (int s = 0; s < 256; s++) one(s, 180 + (s % 16)*17, (s/16)*64, $urandom % 4096, int'($urandom & 'h78), 4, 4);
    sprites(1); check("cells and 64 strips on every line"); aver = 0;
    wl = 0; wr = 640; wt0 = 0; wb = 360; layers = 6'b010111; check("cells over the whole picture");
    wl = 101; wr = 102; wt0 = 50; wb = 51; layers = 6'b011111; check("a window of one pixel");
    wl = 300; wr = 300; check("an empty window");
    // The rows' effects: any table at all, then with everything over it.
    wl = 0; wr = 640; wt0 = 0; wb = 360; layers = 6'b010111;
    wmap = 1; foreach (cr[n]) begin cr[n] = 510 - 200*n; cc[n] = 31 - 13*n; cu[n] = 23 - 9*n; cv[n] = 27 - 11*n; end
    check("maps of 32 columns");
    for (int k = 0; k < 512; k++) begin ltab[k] = 48'({$urandom, $urandom}); @(posedge clk); lwe <= 1; la <= 9'(k); ld <= ltab[k]; end
    @(posedge clk); lwe <= 0; check("a table that is not used");
    lines = 1; pan = 0; phase = 0; step = 0; check("the rows' table, with nothing to move by but down");
    pan = 65535; phase = 200; step = 3; check("every row somewhere else, wide maps");
    wmap = 0; pan = 12345; phase = 255; step = 255; check("every row somewhere else, narrow maps");
    foreach (cr[n]) begin cr[n] = 1023*(n % 2); cc[n] = 15*(n % 2); cu[n] = 23*(n % 2); cv[n] = 27*(n % 2); end
    pan = 32768; check("the same from the maps' corners");
    layers = 6'b011111; aver = 1; wmap = 1; wl = 31; wr = 611; wt0 = 17; wb = 333; pan = 777; phase = 40; step = 9;
    sprites(1); check("effects, a window, and 64 strips on every line"); aver = 0; lines = 0; wmap = 0;
    near = 1; check("three times as large: effects, a window, and 64 strips on every line"); near = 0; check("and twice again");
    // The living layer in A's place, under everything else there is.
    wl = 0; wr = 640; wt0 = 0; wb = 360; layers = 6'b100000; check("the living layer alone");
    layers = 6'b111111; check("among the cells, with 64 strips on every line"); aver = 1; wl = 77; wr = 501; check("averaged, in a window"); aver = 0; wl = 0; wr = 640;
    // What the wires add.  Every register starts from nothing: nothing was sent.
    foreach (aim[k]) if (k > 31 && k < 112) wired(k, 0);
    layers = 6'b011110; check("wires that do nothing");
    for (int k = 36; k < 42; k++) wired(k, int'($urandom % 4096) - 2048); check("the layers' places");
    for (int s = 0; s < 256; s++) one(s, 180 + (s % 16)*17, (s/16)*64, $urandom % 4096, int'($urandom & 'h78), 2, 4);
    sprites(1);
    for (int k = 64; k < 112; k++) wired(k, int'($urandom % 80) - 40); check("sprites' places and tiles");
    lines = 1; wmap = 1; wired(32, -1500); wired(33, 77); wired(34, 100); check("pan, phase and size");
    wired(34, -300); check("waves the other way up"); still = 1; wired(34, 30); check("no waves but the wires'"); wired(34, 2047); check("as large as they get");
    snd = 1; step = 45; still = 0; wired(34, 0); check("rows moved by the sound's picture");
    for (int k = 32; k < 112; k++) wired(k, 0); lines = 0; snd = 0; wmap = 0;
    cells = 0; layers = 6'b101111; check("the living layer among tiles"); layers = 15;
    // Too many on a line: the first are whole and nothing is late.
    for (int s = 0; s < 256; s++) one(s, s, 100, 7, 0, 4, 4);
    sprites(1); longest = 0; blank(); blank(); if (late != 0) begin errors++; $display("bad: too many sprites made %0d lines late", late); end else $display("ok   1,024 strips on a line: longest %0d", longest);
    // The page from any pixel on, and the other below it.
    foreach (tab[k]) tab[k] = 0; sprites(1); layers = 1;
    near = 1; check("three times as large: the page"); page = 1; check("its second page"); page = 0;
    layers = 7; ax = 333; ay = 77; bx = 14; by = 9; check("both tile layers");
    for (int s = 0; s < 256; s++) begin one(s, (s % 16)*37 + 3, (s/16)*64, $urandom % 4096, int'($urandom & 'h70), 4, 4); tab[s*8 + 7] = 8'(($urandom & 'hFC) | s % 4); end
    sprites(1); layers = 15; check("64 strips on every line, in all modes");
    pon = 1; below = 200; pox = 639; poy = 359; plow = 1; marg = 15; check("a scrolled page with margins, another below"); bare = 1; check("and no sprites there"); bare = 0;
    wide = 1; layers = 1; check("not at 1280x720"); wide = 0; layers = 15; check("and three times again"); near = 0; check("twice");
    marg = 0; plow = 0; foreach (tab[k]) tab[k] = 0; sprites(1); layers = 1; pon = 1;
    for (int n = 0; n < 2; n++) begin
      wide = n[0]; below = wide ? 616 : 300; pox = wide ? 1279 : 639; poy = wide ? 719 : 359; check("the page from its last pixel on");
      pox = 32; poy = 1; plow = 1; marg = 4; check("from its second read on, margins, another page below");
      pox = wide ? 1001 : 501; poy = 333; marg = 15; page = 1; plow = 0; check("wide margins"); page = 0; plow = 1;
      below = 0; check("all of it the page below"); below = 1023; check("none of it");
    end
    // Sprites over the 1280x720 page: 10 of 4 tiles on each line at most, at any
    // depth, in all modes; and over a page that is somewhere else.
    layers = 9; pon = 0; marg = 0; pox = 0;
    for (int s = 0; s < 256; s++) begin one(s, (s % 10)*134 - 30, (s/10)*64 - 20, $urandom % 4096, int'($urandom & 'h78), 4, 4); tab[s*8 + 7] = 8'($urandom); if (s >= 120) tab[s*8 + 5] = 0; end
    sprites(1); check("40 strips on every 1280x720 line");
    pon = 1; marg = 4; below = 616; pox = 777; poy = 700; check("over a page that is scrolled, with margins");
    bare = 1; check("and none below it"); wide = 0; below = 300; pox = 77; poy = 200; check("nor at 640x360"); wide = 1; below = 616; pox = 777; poy = 700; bare = 0;
    for (int s = 0; s < 256; s++) begin one(s, int'($urandom % 1400) - 60, (s/10)*28, $urandom % 4096, int'($urandom & 'h78), 1 + s % 3, 1); tab[s*8 + 7] = 8'($urandom); end
    sprites(1); check("256 small ones over it"); layers = 8; check("the page is shown with bit 0 clear");
    for (int s = 0; s < 256; s++) one(s, s*3, 100 + s/64*200, 7, 0, 4, 4);
    sprites(1); longest = 0; begin automatic int l = late; blank(); blank(); if (late != l) begin errors++; $display("bad: too many sprites made %0d lines late", late - l); end else $display("ok   too many on a 1280x720 line: longest %0d", longest); end
    if (errors != 0) $fatal(1, "card_layers_tb: %0d errors", errors);
    $display("card_layers_tb: PASS"); $finish;
  end
endmodule
