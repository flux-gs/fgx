`timescale 1ns/1ps

// From the repository root:
// $ verilator --binary --timing -O3 -Wno-fatal -Wno-lint -Wno-style \
//     -CFLAGS -I$PWD/emulation/mame/overlay/src/devices/bus/a2bus \
//     --top-module sound_wires_tb -Mdir /tmp/sound_wires_tb hdl/video/sound_wires.sv \
//     boards/a2n20v2-GS/tests/sound_wires_tb.sv $PWD/boards/a2n20v2-GS/tests/effects_tb.c
// /tmp/sound_wires_tb/Vsound_wires_tb
//
// Any wires at all under any sound, against a2fpga_effects.ipp; and the sound's
// picture against the samples that went in.

module sound_wires_tb;
  import "DPI-C" function void far_put(input int what, input int at, input int value);
  import "DPI-C" function void far_sound(input int osc, input int sound);
  import "DPI-C" function void far_wires(input int on);
  import "DPI-C" function int far_aim(input int at);
  logic clk = 0, rst_n = 0; always #9.26 clk = ~clk;
  logic start = 0, on = 1, swe = 0, scan = 0, we = 0, aim_we; logic [4:0] osc = 0; logic signed [17:0] snd = 0;
  logic [7:0] ra = 0, rd = 0, ctl = 8'h07, wa = 0; logic [31:0] mask = 0; logic [6:0] aa; logic signed [11:0] ad; logic signed [7:0] wv;
  sound_wires dut(.clk, .rst_n, .start_i(start), .on_i(on), .sound_we_i(swe), .sound_osc_i(osc), .sound_i(snd), .scan_i(scan),
    .wire_we_i(we), .ram_addr_i(ra), .ram_data_i(rd), .aim_we_o(aim_we), .aim_addr_o(aa), .aim_data_o(ad),
    .wave_ctl_i(ctl), .wave_mask_i(mask), .wave_addr_i(wa), .wave_o(wv));
  int got [0:127], given = 0, errors = 0, vol [0:31], t = 0; bit tone = 0;
  always @(posedge clk) if (aim_we) begin got[aa] = int'(ad); given++; end
  int mixes [$];
  // A turn every 60 clocks, 34 to a scan, as at 54 MHz.
  int slot = 0, n = 0, mix = 0;
  always @(posedge clk) begin
    swe <= 0; scan <= 0; n <= n == 59 ? 0 : n + 1;
    if (rst_n && n == 59) begin
      slot <= slot == 33 ? 0 : slot + 1;
      if (slot < 32) begin
        automatic int s = vol[slot] == 0 ? 0 : tone ? int'(vol[slot] * 127.0 * $sin(6.283185307179586 * t / 100.0)) : ($urandom % 256 - 128) * vol[slot];
        swe <= 1; osc <= 5'(slot); snd <= 18'(s); far_sound(slot, s); if (mask[slot]) mix = mix + s;
      end else if (slot == 32) begin scan <= 1; mixes.push_back(mix); mix = 0; t++; end
    end
  end
  task automatic put(input int a, input int v); @(posedge clk); we <= 1; ra <= 8'(a); rd <= 8'(v); @(posedge clk); we <= 0; far_put(7, a, v); endtask
  task automatic frames(input string s, input int k);
    automatic int bad = 0, some = 0;
    for (int f = 0; f < k; f++) begin
      repeat ($urandom % 60000 + 3000) @(posedge clk);
      foreach (vol[i]) if ($urandom % 4 == 0) vol[i] = $urandom % 3 == 0 ? 0 : $urandom % 256;
      // The sound goes on while they are worked out: compare in a silence.
      @(posedge clk iff (slot == 33 && n == 20)); force dut.sound_we_i = 0; force dut.scan_i = 0;
      n = 0; slot = 33; given = 0; start <= 1; @(posedge clk); start <= 0; far_wires(int'(on));
      for (int c = 0; c < 6000 && given < 128; c++) begin n = 0; @(posedge clk); end
      release dut.sound_we_i; release dut.scan_i;
      if (given != 128) begin errors++; $display("bad: %0d numbers given", given); end
      for (int i = 0; i < 128; i++) begin some += int'(got[i] != 0); if (got[i] != far_aim(i)) begin if (bad < 5) $display("  frame %0d, %h: %0d, not %0d", f, i, got[i], far_aim(i)); bad++; end end
    end
    if (bad != 0) begin errors++; $display("bad: %s: %0d", s, bad); end else $display("ok   %s (%0d frames, %0d numbers not 0)", s, k, some);
  endtask
  initial begin
    far_put(6, 0, 0); foreach (vol[i]) vol[i] = 0;
    for (int k = 0; k < 256; k++) far_put(7, k, 0);
    on = 0; repeat (4) @(posedge clk); rst_n = 1; repeat (4) @(posedge clk);
    for (int k = 0; k < 256; k++) put(k, 0);
    frames("not on", 2); on = 1;
    for (int r = 0; r < 6; r++) begin
      for (int k = 0; k < 256; k++) put(k, k % 8 == 7 ? $urandom % 8 + (r > 2 ? $urandom & 128 : 0) : k % 8 == 4 ? (r % 2 ? $urandom : $urandom % 4 + 'h20) : k % 8 == 6 ? $urandom % 80 : k % 8 < 4 && r % 2 ? $urandom & $urandom & $urandom : $urandom);
      frames("any wires", 25);
    end
    on = 0; frames("and not on again", 2); on = 1;
    // A tone of 100 samples a turn: 256 of them from where it rises.
    foreach (vol[i]) vol[i] = 0; vol[5] = 200; vol[9] = 90; mask = 32'h20; ctl = 8'h03; tone = 1;
    repeat (4) begin repeat (1400000) @(posedge clk); start <= 1; @(posedge clk); start <= 0; end
    begin
      automatic int bad = 0;
      repeat (6000) @(posedge clk);
      for (int k = 0; k < 256; k++) begin
        automatic int s = int'(200 * 127.0 * $sin(6.283185307179586 * (k + 1) / 100.0));
        s = s >>> 7; s = s > 127 ? 127 : s < -127 ? -127 : s;
        wa <= 8'(k); repeat (3) @(posedge clk); if (int'(wv) - s > 14 || s - int'(wv) > 14) begin if (bad < 4) $display("  sample %0d: %0d, not about %0d", k, wv, s); bad++; end
      end
      if (bad != 0) begin errors++; $display("bad: the sound's picture: %0d", bad); end else $display("ok   the sound's picture, from where it rises");
    end
    if (errors != 0) $fatal(1, "sound_wires_tb: %0d errors", errors);
    $display("sound_wires_tb: PASS"); $finish;
  end
endmodule
