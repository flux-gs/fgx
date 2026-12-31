`timescale 1ns/1ps

// From the repository root, with enhanced_text_font16.hex of hdl/video in the
// run directory:
// $ verilator --binary --timing -O3 -Wno-fatal -Wno-lint -Wno-style -Wno-MULTIDRIVEN \
//     --top-module picture_tb -Mdir /tmp/picture_tb \
//     hdl/bus/a2bus_if.sv hdl/memory/mem_port_if.sv \
//     hdl/sdram/sdram.sv hdl/sdram/sdram_ports.sv hdl/sdram/mem_port_cdc.sv \
//     hdl/video/enhanced_text_ring_row.sv hdl/video/enhanced_text_attributes.sv \
//     hdl/video/enhanced_text_cell_fill.sv hdl/video/a2fpga_register_file.sv \
//     hdl/video/a2fpga_control_valid.sv hdl/video/indexed_framebuffer_blitter.sv \
//     hdl/video/card_layers.sv hdl/video/sprite_hits.sv hdl/video/card_pointer.sv \
//     hdl/video/living.sv hdl/video/sound_wires.sv \
//     hdl/video/indexed_framebuffer_720p.sv \
//     boards/a2n20v2-GS/tests/sdram_model.sv boards/a2n20v2-GS/tests/picture_tb.sv
// cd hdl/video && /tmp/picture_tb/Vpicture_tb
//
// The console with the card's own SDRAM controller and all nine ports busy:
// whole frames of every kind of picture against one worked out here, at the
// HDMI output, set up through $C0B0-$C0BF as a program does it.

module picture_tb;
  logic c108 = 0, c54 = 0, cpx = 0, rst_n = 0;
  always #4.63 c108 = ~c108;
  logic half = 0; always @(posedge c108) begin half <= ~half; c54 <= ~half; end
  always #6.734 cpx = ~cpx;
  mem_port_if #(.PORT_ADDR_WIDTH(21), .DATA_WIDTH(32), .DQM_WIDTH(4), .PORT_OUTPUT_WIDTH(32)) p[8:0](), s[8:0]();
  wire [31:0] dq; wire [10:0] sa; wire [3:0] dqm; wire [1:0] ba; wire ncs, nwe, nras, ncas, cke, sclk, initc;
  sdram_ports #(.CLOCK_SPEED_MHZ(108), .NUM_PORTS(9), .PORT_ADDR_WIDTH(21), .PORT_OUTPUT_WIDTH(32),
    .PORT_BASE_ADDR('{21'h10000, 21'h0, 21'h0, 21'h180000, 21'h0, 21'h0, 21'h180000, 21'h10000, 21'h0}), .CAS_LATENCY(2),
    .SETTING_REFRESH_TIMER_NANO_SEC(15000), .SETTING_T_WR_MIN_WRITE_AUTO_PRECHARGE_RECOVERY_NANO_SEC(16),
    .SETTING_USE_FAST_INPUT_REGISTER(1), .BURST_LENGTH(2), .READ_BURST_LENGTH(8), .PORT_BURST_LENGTH(1),
    .DATA_WIDTH(32), .ROW_WIDTH(11), .COL_WIDTH(8), .PRECHARGE_BIT(10), .DQM_WIDTH(4)) sp(
    .clk(c108), .sdram_clk(c108), .reset(!rst_n), .init_complete(initc), .ports(s),
    .SDRAM_DQ(dq), .SDRAM_A(sa), .SDRAM_DQM(dqm), .SDRAM_BA(ba), .SDRAM_nCS(ncs), .SDRAM_nWE(nwe),
    .SDRAM_nRAS(nras), .SDRAM_nCAS(ncas), .SDRAM_CKE(cke), .SDRAM_CLK(sclk));
  sdram_model #(.ROWS(2048), .REPORT(0)) model(.clk(c108), .cke(cke), .ncs(ncs), .nras(nras), .ncas(ncas),
    .nwe(nwe), .ba(ba), .a(sa), .dqm(dqm), .dq(dq));
  for (genvar i = 0; i < 9; i++) begin : cdc
    mem_port_cdc #(.PORT_ADDR_WIDTH(21), .DATA_WIDTH(32), .DQM_WIDTH(4), .PORT_OUTPUT_WIDTH(32))
      u(.clk_client(c54), .clk_sdram(c108), .rst_n(rst_n), .client(p[i]), .sdram(s[i]));
  end
  // The others: the Ensoniq's reads (0), the IIgs's screen writes (5) and the
  // sound GLU's (7), each faster than the machine can go.
  for (genvar i = 0; i < 8; i++) if (i == 0 || i == 4 || i == 5 || i == 7) begin : others
    logic rq = 0, wq = 0, pend = 0; int gap = 0; logic [20:0] ad = 0;
    assign p[i].rd = rq, p[i].wr = wq, p[i].addr = ad, p[i].data = {$urandom}, p[i].byte_en = 4'b0011, p[i].burst = 0, p[i].burst8 = 0;
    if (i != 4) always @(posedge c54) begin
      rq <= 0; gap <= gap + 1; if (p[i].ready) begin pend <= 0; wq <= 0; end
      if (initc && !pend && gap > 45) begin if (i == 0) rq <= 1; else wq <= 1; pend <= 1; ad <= 21'($urandom_range(0, 32767)); gap <= $urandom_range(0, 6); end
    end
  end

  // One oscillator that sounds, 20,000 of 32,640.
  logic turn = 0, sounding = 0; int tc = 0; always @(posedge c54) begin tc <= tc == 2039 ? 0 : tc + 1; turn <= sounding && tc == 0; end
  int lived = 0, longest = 0, passes = 0; always @(posedge c54) if (con.living.busy_o) lived <= lived + 1; else begin if (lived > longest) longest <= lived; if (lived != 0) passes <= passes + 1; lived <= 0; end
  a2bus_if a2(); logic [15:0] addr = 0; logic [7:0] data = 0; logic wr = 0, strobe = 0;
  assign a2.clk_logic = c54, a2.system_reset_n = rst_n, a2.device_reset_n = rst_n, a2.addr = addr, a2.data = data,
         a2.rw_n = !wr, a2.m2b0 = 0, a2.m2sel_n = !wr, a2.data_in_strobe = strobe, a2.phi0 = 1, a2.clk_pixel = cpx;
  logic [10:0] cx = 0; logic [9:0] cy = 0;
  always @(posedge cpx) if (cx == 1649) begin cx <= 0; cy <= cy == 749 ? 0 : cy + 1; end else cx <= cx + 1;
  wire [7:0] r, g, b, dout, drops, late; wire on, rden, idle;
  indexed_framebuffer_720p con(.clk(c54), .clk_pixel(cpx), .rst_n(rst_n), .port_enable_i(on), .access_enable_i(1'b1), .a2bus_if(a2),
    .fb_write_port(p[6]), .fb_read_port(p[3]), .layer0_port(p[1]), .layer1_port(p[2]), .living_port(p[8]), .turn_i(turn), .turn_osc_i(5'd3), .turn_sound_i(18'sd20000), .turn_last_i(1'b0), .hdmi_cx(cx), .hdmi_cy(cy),
    .r_o(r), .g_o(g), .b_o(b), .mode_enable_o(on), .data_o(dout), .rd_en_o(rden), .write_drops_o(drops), .late_lines_o(late), .ports_idle_o(idle),
    .direct_valid_i(dv), .direct_data_i(dd), .direct_take_o(dt));

  // The SD card's sectors, as fast as they are taken, or n clocks apart.
  logic dv = 0; logic [31:0] dd = 0; wire dt;
  function automatic logic [31:0] sector_word(input int k); return 32'(k*32'h01030507 + 32'h11223344); endfunction
  task automatic direct(input int from, input int n, input int apart);
    #0.1; for (int k = from; k < from + n; k++) begin
      dd = sector_word(k); dv = 1; do @(posedge c54); while (!dt); #0.1 dv = 0; repeat (apart) @(posedge c54); #0.1; end
  endtask

  task automatic w(input [15:0] a, input [7:0] v);
    @(posedge c54); #0.1 addr = a; data = v; wr = 1; repeat (20) @(posedge c54); #0.1 strobe = 1; @(posedge c54); #0.1 strobe = 0;
    repeat (8) @(posedge c54); #0.1 wr = 0; repeat (23) @(posedge c54);
  endtask
  task automatic ri(input [15:0] i); w(16'hC0B7, i[7:0]); w(16'hC0BC, i[15:8]); endtask
  task automatic rw(input [15:0] i, input [7:0] v); ri(i); w(16'hC0BD, v); endtask
  task automatic at(input int a); w(16'hC0B3, a[7:0]); w(16'hC0B4, a[15:8]); w(16'hC0B6, {4'h0, a[19:16]}); endtask

  // What the program asked for, for the reference picture.
  bit scrolled = 0, near = 0; bit wide = 0, page = 0, over = 0, tpage = 0, words = 0; logic [5:0] layers = 1; int gain [0:15]; bit moving = 0; int ax = 0, ay = 0, bx = 0, by = 0, mx = 0, my = 0; bit mshow = 0, mshape = 0;
  logic [7:0] tab [0:2047], shape [0:2047], font [0:4095]; logic [11:0] pal [0:255];
  function automatic logic [7:0] m8(input int word, input int n); return model.mem[word + n/4][8*(n % 4) +: 8]; endfunction
  function automatic logic [7:0] tile_px(input int t, input int x, input int y); return m8('h0C0000 + t*64, y*16 + x); endfunction
  function automatic logic [7:0] layer_px(input int map, input int x, input int y);
    automatic int e = int'(model.mem[map + (y/16 % 64)*32 + (x/16 % 64)/2][16*((x/16) % 2) +: 16]);
    return e % 2048 == 0 ? 0 : tile_px(e % 2048, (e & 'h4000) != 0 ? 15 - x%16 : x%16, (e & 'h8000) != 0 ? 15 - y%16 : y%16);
  endfunction
  function automatic logic [7:0] sprite_px(input int x, input int y, input bit behind);
    for (int n = 0; n < 256; n++) begin
      automatic int sx = int'($signed({tab[n*8 + 1], tab[n*8]})), sy = int'($signed({tab[n*8 + 3], tab[n*8 + 2]})), f = int'(tab[n*8 + 5]), u = x - sx, v = y - sy, wd = int'(tab[n*8 + 6]) % 4 + 1, h = int'(tab[n*8 + 6]) / 4 % 4 + 1; logic [7:0] c;
      if ((f & 128) == 0 || (!wide && (f & 16) != 0) != behind || u < 0 || v < 0 || u >= wd*16 || v >= h*16) continue;
      if ((f & 64) != 0) u = wd*16 - 1 - u;
      if ((f & 32) != 0) v = h*16 - 1 - v;
      c = tile_px((int'(tab[n*8 + 4]) + (f & 7)*256 + v/16*wd + u/16) % 2048, u % 16, v % 16); if (c != 0) return c;
    end
    return 0;
  endfunction
  function automatic logic [7:0] want(input int x, input int y);
    logic [7:0] c; logic [31:0] cell_; logic ink; automatic int u = x - mx, v = y - my;
    if (mshow && u >= 0 && u < 32 && v >= 0 && v < 32) begin c = shape[mshape*1024 + v*32 + u]; if (c != 0) return c; end
    if (over || words) begin
      cell_ = model.mem[(tpage ? 'h1D4000 : 'h1D0000) + y/16*160 + x/8];       // raw glyphs, no other attribute but see-through
      ink = x % 8 != 7 && !font[int'(cell_[7:0])*16 + y%16][x % 8];
      if (ink) return cell_[15:8]; else if (words || !cell_[25]) return cell_[23:16];
    end
    if (wide) begin
      if (scrolled && y < 600) begin
        if (x < 32 || x >= 1248) return 0;
        if (layers[3]) begin c = sprite_px(x, y, 0); if (c != 0) return c; end
        return m8('h040000 + (y + 500) % 720*320, (x + 333) % 1280);
      end
      if (layers[3]) begin c = sprite_px(x, y, 0); if (c != 0) return c; end
      return m8((page || scrolled ? 'h080000 : 'h040000) + y*320, x);
    end
    if (near) begin x = (x + 320)/3; y = 60 + y/3; end else begin x /= 2; y /= 2; end
    if (layers[3]) begin c = sprite_px(x, y, 0); if (c != 0) return c; end
    if (layers[5]) begin c = m8('h160000 + y/2*80, x/2); if (c != 0) return c; end else if (layers[2]) begin c = layer_px('h0E0000, x + ax, y + ay); if (c != 0) return c; end
    if (layers[3]) begin c = sprite_px(x, y, 1); if (c != 0) return c; end
    if (layers[1]) begin c = layer_px('h0E0800, x + bx, y + by); if (c != 0) return c; end
    return layers[0] ? m8((page ? 'h1B0000 : 'h1A0000) + y*160, x) : 8'd0;
  endfunction

  int wrong = 0, errors = 0; bit cmp = 0; logic [7:0] at4 [0:7];
  always @(negedge cpx) begin
    automatic int x = cx >= 1648 ? cx - 1648 : cx + 2, y = cx >= 1648 ? (cy == 749 ? 0 : cy + 1) : cy;
    if (cmp && x < 1280 && y < 720 && ((x + y/2) % 2 == 0 || x < 40 || near)) begin
      automatic logic [11:0] c = pal[want(x, y)];
      automatic logic [23:0] e; automatic int hue = int'(want(x, y))/16;
      for (int k = 0; k < 3; k++) begin automatic int v = int'({c[4*k +: 4], c[4*k + 2 +: 2]})*(64 + gain[hue]) >> 6; if (v > 63) v = 63; e[8*k +: 8] = 8'({6'(v), 2'(v >> 2)}); end
      if (!moving && {r, g, b} !== e) begin if (wrong < 3) $display("  at %0d,%0d: %h%h%h, not %h", x, y, r, g, b, c); wrong++; end
    end
  end
  task automatic blank; @(posedge cpx iff (cy == 722 && cx == 0)); endtask
  // `still` waits out the writes; a blit may go on through the next frames.
  task automatic check(input string what);
    automatic int l = late, d = drops;
    blank(); blank(); wrong = 0; cmp = 1; blank(); cmp = 0;
    if (wrong != 0 || late != l || drops != 0) begin errors++; $display("bad: %s: %0d pixels, %0d late lines, %0d writes lost", what, wrong, late - l, drops); end
    else $display("ok   %s", what);
  endtask
  task automatic blit(input int dx, input int dy, input int wd, input int h, input int sx, input int sy, input [7:0] c, input [7:0] op);
    automatic logic [15:0] v [0:5] = '{16'(dx), 16'(dy), 16'(wd), 16'(h), 16'(sx), 16'(sy)};
    w(16'hC0B6, 8'h80); for (int k = 0; k < 12; k++) w(16'hC0B2, v[k/2][8*(k % 2) +: 8]); w(16'hC0B2, c); w(16'hC0B6, 8'hC0 | op);
  endtask
  function automatic bit dout_busy; return con.blitter_busy_w; endfunction

  // 40 sprites of random groups, in a heap or spread out: the pairs that the card found, and
  // who is at the probe, against the same worked out here a dot at a time.  In a heap it may
  // miss those that share very few dots.
  task automatic rd(input [15:0] i, output [7:0] v); ri(i); addr = 16'hC0BD; repeat (12) @(posedge c54); v = dout; endtask
  task automatic meets(input string what, input bit solid, input bit spread);
    int want_ [0:255][0:255]; bit got_ [0:255][0:255]; logic [9:0] own [0:399][0:399]; automatic int pairs = 0, twice = 0, missing = 0, extra = 0, few = 0, px, py, X, Y, gn; logic [7:0] n_, a_, b_, c;
    for (int n = 0; n < 256; n++) begin automatic int t = solid ? 100 : 128 + $urandom % 1900, x = 200 + $urandom % (spread ? 170 : 70), y = 150 + $urandom % (spread ? 150 : 50);
      {tab[n*8 + 1], tab[n*8]} = 16'(x); {tab[n*8 + 3], tab[n*8 + 2]} = 16'(y); tab[n*8 + 4] = 8'(t); tab[n*8 + 5] = 8'(t >> 8) | (n % 6 == 1 && n < 240 ? 8'h80 : 8'h00) | (8'($urandom) & 8'h60); tab[n*8 + 6] = 8'(($urandom % 4) << 5); tab[n*8 + 7] = 8'($urandom % 5 == 0 ? $urandom % 4 : 0); end
    for (int k = 0; k < 256; k++) model.mem['h0C0000 + 100*64 + k/4][8*(k % 4) +: 8] = (k%16 - 7)*(k%16 - 7) + (k/16 - 7)*(k/16 - 7) < 60 ? 8'(k | 1) : 8'd0;
    for (int y = 0; y < 400; y++) for (int x = 0; x < 400; x++) own[y][x] = 0;
    foreach (want_[p, u]) begin want_[p][u] = 0; got_[p][u] = 0; end
    for (int n = 255; n >= 0; n--) if (tab[n*8 + 5][7]) begin
      X = int'({tab[n*8 + 1], tab[n*8]}); Y = int'({tab[n*8 + 3], tab[n*8 + 2]}); gn = int'(tab[n*8 + 6][6:5]);
      for (int v = 0; v < 16; v++) for (int u = 0; u < 16; u++) begin
        c = tile_px(int'({tab[n*8 + 5][2:0], tab[n*8 + 4]}), tab[n*8 + 5][6] ? 15 - u : u, tab[n*8 + 5][5] ? 15 - v : v);
        if (c != 0 && gn != 0) begin automatic logic [9:0] w_ = own[Y + v][X + u];
          if (w_[9:8] != 0 && int'(w_[9:8]) != gn) begin if (want_[n][w_[7:0]] == 0) pairs++; want_[n][w_[7:0]]++; end
          own[Y + v][X + u] = {2'(gn), 8'(n)}; end end end
    px = 210 + $urandom % 60; py = 160 + $urandom % 40;
    ri(16'h0134); w(16'hC0BD, 8'(wide ? px : px*2 + 1)); w(16'hC0BD, 8'((wide ? px : px*2 + 1) >> 8)); w(16'hC0BD, 8'(wide ? py : py*2)); w(16'hC0BD, 8'((wide ? py : py*2) >> 8));
    ri(16'h3000); for (int k = 0; k < 2048; k++) w(16'hC0BD, tab[k]); rw(16'h0149, 0); blank(); blank(); blank(); blank();
    rd(16'h0138, n_);
    for (int k = 0; k < int'(n_); k++) begin rd(16'(16'h3800 + 2*k), a_); rd(16'(16'h3801 + 2*k), b_); if (got_[a_][b_]) twice++; got_[a_][b_] = 1; end
    foreach (want_[p, u]) begin if (want_[p][u] > 0 && !got_[p][u]) begin missing++; if (want_[p][u] > few) few = want_[p][u]; end if (got_[p][u] && want_[p][u] == 0) extra++; end
    rd(16'h0139, a_); rd(16'h013A, b_);
    if (few > (spread ? 0 : 6) || extra != 0 || n_ == 255 || pairs < (spread ? 1 : 5) || {b_[1:0], a_} !== own[py][px]) begin errors++; $display("bad: %s: %0d pairs, %0d not found, %0d that are none, %0d twice, the largest of those not found of %0d dots; the probe says %h, not %h", what, pairs, missing, extra, twice, few, {b_[1:0], a_}, own[py][px]); end
    else $display("ok   %s: %0d pairs, %0d twice, %0d of %0d dots at most not found; at the probe %0d", what, pairs, twice, missing, few, a_);
    // What is worked out for the other checks knows no modes.
    for (int n = 0; n < 256; n++) begin tab[n*8 + 7] = 0; rw(16'(16'h3007 + n*8), 0); end rw(16'h0149, 0); blank();
  endtask
  task automatic show_layers(input [5:0] v); ri(16'h0140);
    w(16'hC0BD, 8'(bx)); w(16'hC0BD, 8'(bx >> 8)); w(16'hC0BD, 8'(by)); w(16'hC0BD, 8'(by >> 8));
    w(16'hC0BD, 8'(ax)); w(16'hC0BD, 8'(ax >> 8)); w(16'hC0BD, 8'(ay)); w(16'hC0BD, 8'(ay >> 8)); w(16'hC0BD, 8'(v)); layers = v; endtask
  task automatic pointer(input int x, input int y, input bit show, input bit sh); ri(16'h0120);
    w(16'hC0BD, 8'(x)); w(16'hC0BD, 8'(x >> 8)); w(16'hC0BD, 8'(y)); w(16'hC0BD, 8'(y >> 8)); w(16'hC0BD, {6'd0, sh, show}); mx = x; my = y; mshow = show; mshape = sh; endtask

  initial begin
    $readmemh("enhanced_text_font16.hex", font); foreach (gain[k]) gain[k] = 0;
    repeat (20) @(posedge c54); rst_n = 1; wait (initc); repeat (50) @(posedge c54);
    for (int k = 'h040000; k < 'h1E0000; k++) model.mem[k] = $urandom;
    for (int k = 'h0C0000; k < 'h0E0000; k++) if (($urandom & 3) < 2) model.mem[k] = 0;
    for (int k = 'h1D0000; k < 'h1D8000; k++) model.mem[k] = {6'd0, 1'($urandom), 1'b1, 24'($urandom)};
    ri(16'h0200); for (int k = 0; k < 256; k++) begin pal[k] = 12'(k*'h01F + 'h123*(k % 7)); w(16'hC0BD, pal[k][7:0]); w(16'hC0BD, {4'd0, pal[k][11:8]}); end
    ri(16'h0800); for (int k = 0; k < 2048; k++) begin shape[k] = (k % 5 < 2) ? 0 : 8'($urandom); w(16'hC0BD, shape[k]); end
    rw(16'h010A, 8); w(16'hC0B0, 8'h8F); words = 1; check("text alone");
    w(16'hC0B0, 8'h88); words = 0; check("the 640x360 page");
    pointer(1000, 333, 1, 0); check("with a pointer"); pointer(-9, -20, 1, 1); check("the other shape, half off the top left"); pointer(1270, 711, 1, 1); check("off the bottom right");
    rw(16'h010D, 8'h01); over = 1; check("text over it"); rw(16'h010D, 8'h03); tpage = 1; check("the other page of text over it");
    ri(16'h0104); w(16'hC0BD, 158); w(16'hC0BD, 44); for (int k = 0; k < 4; k++) w(16'hC0BD, k == 3 ? 8'h01 : 8'h41 + 8'(k)); rw(16'h010D, 8'h01); tpage = 0; check("after a cell is written");
    if (model.mem['h1D0000 + 44*160 + 158] !== 32'h01434241) begin errors++; $display("bad: the cell holds %h", model.mem['h1D0000 + 44*160 + 158]); end
    // Through the stream: a tile, two map entries.
    rw(16'h0130, 1); at(5*256); for (int k = 0; k < 256; k++) w(16'hC0B2, 8'(k)); rw(16'h0130, 2); at(2*(64*3 + 7)); w(16'hC0B2, 5); w(16'hC0B2, 8'h40);
    rw(16'h0130, 3); at(8190); w(16'hC0B2, 5); w(16'hC0B2, 8'h80); repeat (200) @(posedge c54);
    if (model.mem['h0C0000 + 5*64 + 63] !== 32'hFFFEFDFC || model.mem['h0E0000 + 3*32 + 3][31:16] !== 16'h4005 || model.mem['h0E0800 + 2047][31:16] !== 16'h8005) begin errors++; $display("bad: the stream's tiles or maps"); end
    ax = 1000; ay = 33; bx = 7; by = 900; show_layers(6'b000111); check("bitmap, two layers, text and pointer");
    for (int n = 0; n < 256; n++) begin automatic int sx = (n % 16)*40 - 14, sy = (n/16)*23 - 5, t = $urandom % 2048;
      {tab[n*8 + 1], tab[n*8]} = 16'(sx); {tab[n*8 + 3], tab[n*8 + 2]} = 16'(sy); tab[n*8 + 4] = 8'(t); tab[n*8 + 5] = 8'(t >> 8) | 8'h80 | (8'($urandom) & 8'h70); tab[n*8 + 6] = 8'(n % 16 == 0 ? 10 : 0); tab[n*8 + 7] = 0; end
    ri(16'h3000); for (int k = 0; k < 2048; k++) w(16'hC0BD, tab[k]); rw(16'h0149, 0); show_layers(6'b001111); check("256 sprites as well");
    rw(16'h017E, 8); near = 1; check("three times as large, the text and the pointer as they were");
    blit(0, 0, 640, 360, 0, 0, 0, 8'h32); check("and while the blitter copies"); while (dout_busy()) @(posedge c54); rw(16'h017E, 0); near = 0; check("twice again");
    for (int k = 0; k < 6; k++) meets("sprites that meet at 640x360", k < 3, k % 3 == 2);
    // The SD card's, into tiles that nothing shows, while everything is shown and the blitter copies; and past the end.
    rw(16'h0130, 1); at('h7F000); blit(0, 0, 640, 360, 0, 0, 0, 8'h32); at('h7F000);
    fork direct(0, 768, 60); check("while the SD card's come in and the blitter copies"); join
    direct(768, 260, 0); repeat (3000) @(posedge c54);
    begin automatic int bad_ = 0; for (int k = 0; k < 1023; k++) if (model.mem['h0C0000 + 'h7F000/4 + k] !== sector_word(k)) bad_++;
      if (bad_ != 0 || con.pixel_pointer_r !== 20'h7FFFC || model.mem['h0E0000 + 0] === sector_word(1024)) begin errors++; $display("bad: %0d words of the SD card's, the pointer at %h", bad_, con.pixel_pointer_r); end end
    w(16'hC0B6, 8'h80); direct(0, 8, 0); at(16);
    if (con.pixel_pointer_r[19:16] !== 0) begin errors++; $display("bad: the pointer at %h", con.pixel_pointer_r); end
    while (dout_busy()) @(posedge c54);
    // The living layer: shown, then alive under all of it, each pass over within
    // its frame and no line late.
    rw(16'h0130, 7); at(57596); for (int k = 0; k < 4; k++) w(16'hC0B2, 8'h31 + 8'(k)); repeat (200) @(posedge c54);
    if (model.mem['h160000 + 14399] !== 32'h34333231) begin errors++; $display("bad: the stream's living cells"); end
    show_layers(6'b101011); check("the living layer in A's place");
    ri(16'h0180); for (int k = 0; k < 128; k++) w(16'hC0BD, k % 8 == 0 ? 8'h70 | 8'(k/8) : k % 8 == 1 ? 8'h0F : 8'h00);
    ri(16'h9000); for (int k = 0; k < 256; k++) w(16'hC0BD, 8'h00);
    ri(16'h9100); for (int k = 0; k < 128; k++) w(16'hC0BD, 8'h00);
    moving = 1; longest = 0; passes = 0; rw(16'h0170, 1); check("and alive"); rw(16'h0170, 0); blank(); moving = 0;
    if (passes < 2 || longest > 900000 || longest < 100000) begin errors++; $display("bad: %0d passes", passes); end
    $display("a pass of the living layer with everything shown: %0d of 900,000 clocks", longest);
    check("still again"); show_layers(6'b001111);
    // The sound brightens hue 3 and darkens hue 9.
    ri(16'h9200); for (int k = 0; k < 256; k++) w(16'hC0BD, k == 0 || k == 8 ? 8'h08 : k == 4 ? 8'h13 : k == 5 ? 8'd64 : k == 12 ? 8'h19 : k == 13 ? 8'hF0 : 8'h00);
    sounding = 1; rw(16'h0172, 1); blank(); gain[3] = 156; gain[9] = -39; check("hues that the sound moves"); rw(16'h0172, 0); sounding = 0; gain[3] = 0; gain[9] = 0; blank(); check("and lets go");
    // All of it while the blitter copies in the page that is not shown.
    blit(0, 0, 640, 360, 0, 0, 0, 8'h32); w(16'hC0BE, 1); check("and while the blitter copies");
    begin automatic longint t = $time; while (dout_busy()) @(posedge c54); t = $time;
      blit(0, 0, 640, 360, 0, 0, 0, 8'h22); while (dout_busy()) @(posedge c54); $display("a 640x360 copy with everything shown: %0d ms", ($time - t)/1000000);
      t = $time; blit(0, 0, 640, 360, 0, 0, 0, 8'h21); while (dout_busy()) @(posedge c54); $display("a 640x360 fill: %0d ms", ($time - t)/1000000); end
    // The format change puts the layers, the text and the pointer away, and the size.
    rw(16'h017E, 8);
    rw(16'h010A, 9); w(16'hC0B0, 8'h8F); wide = 1; over = 0; mshow = 0; layers = 1; check("the 1280x720 page");
    at(1280*719 + 1279); w(16'hC0B2, 8'h77); pointer(640, 360, 1, 0); rw(16'h010D, 1); over = 1; repeat (300) @(posedge c54); check("with text and a pointer");
    if (m8('h040000 + 719*320, 1279) !== 8'h77) begin errors++; $display("bad: the last pixel of 1280x720"); end
    blit(100, 100, 1000, 500, 0, 0, 0, 8'h22); check("and while the blitter copies"); while (dout_busy()) @(posedge c54);
    // The movable page: streamed to, and by the SD card; to the page that is shown, and from it.
    rw(16'h0132, 8'd179); rw(16'h0130, 8); at(1280*3 + 8); w(16'hC0B2, 8'h5A); w(16'hC0B2, 8'hA5); at(1280*4); direct(0, 320, 0); at('hFFFFC); direct(7, 2, 0); repeat (300) @(posedge c54);
    if (m8('h166000 + 3*320, 8) !== 8'h5A || m8('h166000 + 3*320, 9) !== 8'hA5 || model.mem['h166000 + 4*320 + 319] !== sector_word(319) || model.mem['h1A5FFF] !== sector_word(8) || model.mem['h1A6000] === sector_word(8)) begin errors++; $display("bad: the stream to the movable page"); end
    rw(16'h0131, 8'd179); rw(16'h0130, 0); blit(40, 200, 700, 400, 3, 32768 + 2, 0, 8'h02); while (dout_busy()) @(posedge c54); repeat (300) @(posedge c54);
    for (int k = 0; k < 400; k++) if (m8('h040000 + (200 + k)*320, 40 + k) !== m8('h166000 + (2 + k)*320, 3 + k)) begin errors++; $display("bad: row %0d from the movable page", k); break; end
    check("with a piece of the movable page"); rw(16'h0132, 8'd13);
    blit(1, 32768 + 80, 1279, 401, 0, 300, 0, 8'h02); check("and while a piece goes there"); while (dout_busy()) @(posedge c54); repeat (300) @(posedge c54);
    for (int k = 0; k < 401; k++) if (m8('h01A000 + (80 + k)*320, 1 + k) !== m8('h040000 + (300 + k)*320, k)) begin errors++; $display("bad: row %0d to the movable page", k); break; end
    rw(16'h0148, 8'h09); layers = 9; for (int k = 0; k < 6; k++) meets("sprites that meet at 1280x720", k < 3, k % 3 == 2);
    // 40 tile rows of sprites on each line, over a page that is scrolled and the
    // other one below it, with the text, the pointer and the blitter as well.
    for (int n = 0; n < 256; n++) begin automatic int t = 128 + $urandom % 1900;
      {tab[n*8 + 1], tab[n*8]} = 16'((n % 10)*130 - 20); {tab[n*8 + 3], tab[n*8 + 2]} = 16'((n/10)*64 - 9); tab[n*8 + 4] = 8'(t); tab[n*8 + 5] = 8'(t >> 8) | (n < 120 ? 8'h80 : 8'h00) | (8'($urandom) & 8'h70); tab[n*8 + 6] = 8'h0F; tab[n*8 + 7] = 0; end
    ri(16'h3000); for (int k = 0; k < 2048; k++) w(16'hC0BD, tab[k]); rw(16'h0149, 0); rw(16'h0148, 8'h09); layers = 9; check("with 40 strips of sprites on every line");
    ri(16'h0178); w(16'hC0BD, 8'(333)); w(16'hC0BD, 8'(333 >> 8)); w(16'hC0BD, 8'(500)); w(16'hC0BD, 8'(500 >> 8)); w(16'hC0BD, 8'(600)); w(16'hC0BD, 8'(600 >> 8)); w(16'hC0BD, 8'h43); scrolled = 1;
    check("scrolled, with margins and the other page below");
    blit(0, 0, 1200, 300, 0, 0, 0, 8'h22); check("and while the blitter copies"); while (dout_busy()) @(posedge c54);
    // Through the table: 10 more to each, over the last rows of the page below.
    ri(16'h0600); for (int k = 0; k < 256; k++) w(16'hC0BD, 8'(k + 10));
    for (int k = 0; k < 8; k++) at4[k] = m8('h080000 + 700*320, 1001 + k);
    begin automatic longint t = $time; blit(1001, 700, 200, 20, 1001, 700, 0, 8'h34); while (dout_busy()) @(posedge c54); $display("200x20 through the table with everything shown: %0d us", ($time - t)/1000); end
    repeat (300) @(posedge c54);
    for (int k = 0; k < 8; k++) if (m8('h080000 + 700*320, 1001 + k) !== 8'(at4[k] + 10)) begin errors++; $display("bad: byte %0d through the table: %h from %h", k, m8('h080000 + 700*320, 1001 + k), at4[k]); end
    check("a darkened piece"); rw(16'h017E, 0); scrolled = 0; rw(16'h0148, 1); layers = 1;
    w(16'hC0B0, 8'hAF); page = 1; repeat (8) blank(); check("its other page");
    if (model.errors != 0) begin errors++; $display("bad: %0d SDRAM timing errors", model.errors); end
    if (errors != 0) $fatal(1, "picture_tb: %0d errors", errors);
    $display("picture_tb: PASS"); $finish;
  end
endmodule
