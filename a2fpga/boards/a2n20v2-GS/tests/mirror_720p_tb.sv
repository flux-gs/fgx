`timescale 1ns/1ps

// From the repository root, with hdl/video/video.hex in the run directory:
// $ verilator --binary --timing -O3 -Wno-fatal -Wno-lint -Wno-style \
//     --top-module mirror_720p_tb -Mdir /tmp/mirror_720p_tb \
//     hdl/memory/a2mem_if.sv hdl/memory/mem_port_if.sv hdl/video/mirror_720p.sv \
//     boards/a2n20v2-GS/tests/mirror_720p_tb.sv
// cd hdl/video && /tmp/mirror_720p_tb/Vmirror_720p_tb [+points=N] [+dump=FILE]
//
// Whole frames of mirror_720p against a picture worked out here from the same
// memory, for every mode; then each mode change at N points of a frame.

module mirror_720p_tb;
  localparam int SHR = 'h18000, MAXLINE = 1800;
  logic clk = 0, px = 0, rst_n = 0, en = 1;
  always #9.26 clk = ~clk;
  always #6.734 px = ~px;

  logic [10:0] cx = 0; logic [9:0] cy = 700;
  always @(posedge px) if (cx == 1649) begin cx <= 0; cy <= cy == 749 ? 0 : cy + 1; end else cx <= cx + 1;

  a2mem_if am();
  logic sharp = 0, text = 1, mixed = 0, page2 = 0, store80 = 0, col80 = 1, alt = 0, shr = 0; logic [3:0] fg = 15, bg = 0, border = 0;
  assign am.TEXT_MODE = text, am.MIXED_MODE = mixed, am.PAGE2 = page2, am.STORE80 = store80, am.COL80 = col80,
         am.ALTCHAR = alt, am.SHRG_MODE = shr, am.TEXT_COLOR = fg, am.BACKGROUND_COLOR = bg, am.BORDER_COLOR = border;
  mem_port_if #(.PORT_ADDR_WIDTH(21), .DATA_WIDTH(32), .DQM_WIDTH(4), .PORT_OUTPUT_WIDTH(32)) m();
  logic [7:0] r, g, b, late;
  mirror_720p dut(.clk(clk), .clk_pixel(px), .rst_n(rst_n), .enable_i(en), .sharp_i(sharp), .a2mem_if(am), .mem_if(m),
                  .hdmi_cx(cx), .hdmi_cy(cy), .r_o(r), .g_o(g), .b_o(b), .late_lines_o(late));

  // Memory: 8 words, 20 clocks after the request.
  logic [31:0] mem [0:'h1FFFF]; logic [7:0] rom [0:4095];
  int wt = 0, beat = 8, stuck = 0, errors = 0; logic [20:0] at; logic prev = 0;
  initial begin m.ready = 0; m.available = 1; end
  always @(posedge clk) begin
    m.ready <= 0; prev <= m.rd;
    if (m.rd && !prev) begin
      if (wt != 0 || beat < 8) begin errors++; $display("a read before the last one ended"); end
      if (m.addr[2:0] != 0 || !m.burst8) begin errors++; $display("read %h is not 8 aligned words", m.addr); end
      at <= m.addr; wt <= 20; beat <= 8;
    end else if (wt > 0) begin wt <= wt - 1; if (wt == 1) beat <= 0; end
    else if (beat < 8) begin m.ready <= 1; m.q <= mem[at + beat]; beat <= beat + 1; end
    if (dut.state_r == dut.IDLE) stuck = 0; else if (++stuck == MAXLINE + 400) begin errors++; $display("a line never ended"); end
  end
  int lt = 0, longest = 0;
  always @(posedge clk) begin
    if (dut.ask_w) lt = 0; else lt++;
    if (dut.state_r != dut.IDLE && lt > longest) longest = lt;
  end

  // The picture, from the manuals' description of each mode.
  function automatic [11:0] pal(input [3:0] i);
    case (i) 0: return 'h000; 1: return 'hd03; 2: return 'h009; 3: return 'hd2d; 4: return 'h072; 5: return 'h555; 6: return 'h22f; 7: return 'h6af;
      8: return 'h850; 9: return 'hf60; 10: return 'haaa; 11: return 'hf98; 12: return 'h1d0; 13: return 'hff0; 14: return 'h4f9; default: return 'hfff; endcase
  endfunction
  function automatic [7:0] txt(input int a, input bit aux); return mem[a >> 1][8*((a & 1)*2 + int'(aux)) +: 8]; endfunction
  function automatic [7:0] shb(input int o); return mem[SHR + o/4][8*(o % 4) +: 8]; endfunction
  bit flash;
  // Is pixel p of a cell's row lit?  40 columns: a dot is 3 pixels.  80: dot d
  // is 2 pixels from 3d/2 on, in a cell of 10, drawn in the character's ink.
  function automatic bit lit(input [7:0] c, input int p, input int row, input bit wide);
    bit inv, ink; logic [7:0] as; int d;
    inv = c < 8'h80 && !(alt && c >= 8'h40 && c < 8'h60) && !(c >= 8'h40 && !alt && flash);
    // Where the set keeps it: $00-$3F inverse, $40-$5F MouseText, $60-$7F
    // inverse lower case, $80-$FF normal; flashing is $00-$3F or $80-$BF.
    as = c; if (!alt && c >= 8'h40 && c < 8'h80) as = flash ? 8'h80 | (c & 8'h3F) : c & 8'h3F;
    if (!wide) return !rom[int'(as)*8 + row][p / 3];
    ink = 0;
    for (d = 0; d < 7; d++) if (p == 3*d/2 || p == 3*d/2 + 1) ink |= (!rom[int'(as)*8 + row][d]) ^ inv;
    return ink ^ inv;
  endfunction
  logic [11:0] lc [0:639]; int lcy = -1;
  task automatic shrline(input int y);
    logic [7:0] s; int last, v; s = shb(32000 + y); last = 0;
    for (int x = 0; x < 640; x++) begin
      if (s[7]) begin v = (shb(y*160 + x/4) >> (6 - 2*(x % 4))) & 3; v += (x % 4 == 0) ? 8 : (x % 4 == 1) ? 12 : (x % 4 == 2) ? 0 : 4; end
      else begin v = (shb(y*160 + x/4) >> ((x/2) % 2 ? 0 : 4)) & 15; if (s[5] && v == 0) v = last; last = v; end
      lc[x] = 12'({shb(32256 + int'(s[3:0])*32 + v*2 + 1), shb(32256 + int'(s[3:0])*32 + v*2)});
    end
  endtask
  function automatic [23:0] full(input [11:0] c); return {{2{c[11:8]}}, {2{c[7:4]}}, {2{c[3:0]}}}; endfunction
  // SHR in its own shape: pixel n covers dots 0.8n to 0.8n + 0.8.
  function automatic [23:0] shaped(input int n);
    int a, part; logic [23:0] o; a = n*4/5; part = (a + 1)*5 - n*4; if (part > 4) part = 4;
    for (int k = 0; k < 3; k++) begin
      automatic int v = int'(lc[a][4*k +: 4])*part + (part < 4 ? int'(lc[a + 1][4*k +: 4])*(4 - part) : 0);
      o[8*k +: 8] = 8'(v*17/4);
    end
    return o;
  endfunction
  function automatic [23:0] want(input int x, input int y);
    int row, a, c, left;
    if (shr) begin
      left = sharp ? 320 : 240;
      if (y < 60 || y >= 660 || x < left || x >= 1280 - left) return full(pal(border));
      return sharp ? full(lc[x - left]) : shaped(x - left);
    end
    left = col80 ? 240 : 220; row = (y - 72) / 24;
    if (y < 72 || y >= 648 || x < left || x >= 1280 - left || (!text && !(mixed && row >= 20))) return full(pal(border));
    a = ((page2 && !store80) ? 'h800 : 'h400) + (row % 8)*128 + (row / 8)*40;
    x -= left; c = x / (col80 ? 10 : 21);
    return full(lit(col80 ? txt(a + c/2, c % 2 == 0) : txt(a + c, 0), x % (col80 ? 10 : 21), (y - 72) / 3 % 8, col80) ? pal(fg) : pal(bg));
  endfunction

  int wrong = 0, df = 0; bit cmp = 0, dumping = 0;
  always @(negedge px) begin
    automatic int x = cx >= 1648 ? cx - 1648 : cx + 2;
    automatic int y = cx >= 1648 ? (cy == 749 ? 0 : cy + 1) : cy;
    if (cmp && x < 1280 && y < 720) begin
      if (shr && y >= 60 && y < 660 && lcy != (y - 60)/3) begin lcy = (y - 60)/3; shrline(lcy); end
      if ({r, g, b} !== want(x, y)) begin
        if (wrong < 4) $display("  at %0d,%0d: %h%h%h, not %h", x, y, r, g, b, want(x, y)); wrong++; end
      if (dumping) $fwrite(df, "%06h\n", {r, g, b});
    end
  end
  task automatic next_frame; @(posedge px iff (cy == 745 && cx == 0)); endtask
  task automatic one_frame; lcy = -1; @(posedge px iff (cy == 749 && cx == 1640)); cmp = 1; next_frame(); cmp = 0; endtask
  task automatic check(input string s);
    next_frame(); wrong = 0; flash = dut.flash_r; if (dut.frame_r == 15) flash = !flash; one_frame();
    if (wrong != 0) begin errors++; $display("bad: %s: %0d pixels", s, wrong); end else $display("ok   %s", s);
  endtask

  int points; string file;
  initial begin
    if (!$value$plusargs("points=%d", points)) points = 12;
    $readmemh("video.hex", rom);
    for (int k = 0; k < 'h20000; k++) mem[k] = 0;
    if ($value$plusargs("mem=%s", file)) $readmemh(file, mem);
    else begin
      for (int a = 'h400; a < 'hC00; a++) for (int x = 0; x < 2; x++)
        mem[a >> 1][8*((a & 1)*2 + x) +: 8] = 8'(a*2 + (x ? 0 : 1) + (a >> 7)*5 + (a >= 'h800 ? 77 : 0));
      for (int o = 0; o < 32000; o++) mem[SHR + o/4][8*(o % 4) +: 8] = (o % 7 < 3) ? 8'h00 : 8'((o*73 + (o >> 7)*19) ^ (o >> 3));
      for (int y = 0; y < 200; y++) mem[SHR + 8000 + y/4][8*(y % 4) +: 8] = 8'({1'(y / 3), 1'b0, 1'(y / 5), 1'b0, 4'(y)});
      for (int p = 0; p < 256; p++) mem[SHR + 8064 + p/2][16*(p % 2) +: 16] = 16'(p*'h135 + 'h123) & 16'hFFF;
    end
    repeat (5) @(posedge clk); rst_n = 1;
    if ($value$plusargs("dump=%s", file)) begin
      void'($value$plusargs("shr=%d", shr)); void'($value$plusargs("sharp=%d", sharp)); void'($value$plusargs("alt=%d", alt)); void'($value$plusargs("col80=%d", col80));
      df = $fopen(file, "w"); dumping = 1; check("dump"); $fclose(df); $finish; end
    check("80 columns"); fg = 4; bg = 13; border = 6; check("80 columns in color");
    alt = 1; check("80 columns, alternate set"); col80 = 0; check("40 columns, alternate set"); alt = 0; check("40 columns");
    page2 = 1; check("40 columns, page 2"); col80 = 1; check("80 columns, page 2"); store80 = 1; check("page 2 with 80STORE"); page2 = 0; store80 = 0;
    dut.flash_r = !dut.flash_r; dut.frame_r = 3; check("the other half of the flash");
    text = 0; check("graphics"); mixed = 1; check("mixed"); text = 1; mixed = 0;
    shr = 1; check("SHR"); border = 9; check("SHR, another border"); sharp = 1; check("SHR, sharp"); sharp = 0;
    for (int kind = 0; kind < 5; kind++) begin
      wrong = 0;
      for (int k = 0; k < points; k++) begin
        automatic int l = (k*750)/points; shr = (kind == 1 || kind == 4); col80 = 0; page2 = 0; en = 1;
        next_frame(); @(posedge px iff (cy == 10'(l) && cx == 11'((k*397) % 1650)));
        case (kind) 0: shr = 1; 1: shr = 0; 2: col80 = 1; 3: page2 = 1;
          4: begin en = 0; repeat (200000) @(posedge clk); if (dut.state_r != dut.IDLE || wt != 0) begin errors++; $display("a line is left waiting"); end en = 1; end endcase
        next_frame(); next_frame(); flash = dut.flash_r; if (dut.frame_r == 15) flash = !flash; one_frame();
      end
      if (wrong != 0) errors++; $display("%s change %0d at %0d points: %0d pixels wrong", wrong != 0 ? "bad:" : "ok  ", kind, points, wrong);
    end
    if (longest > MAXLINE) errors++; if (late != 0) errors++;
    $display("%s errors=%0d, longest line %0d of 3600 clocks, late %0d", errors == 0 ? "PASS" : "FAIL", errors, longest, late); $finish;
  end
endmodule
