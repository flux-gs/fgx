`timescale 1ns/1ps

// From a2fpga/:
// $ verilator --binary --timing -O3 -Wno-fatal -Wno-lint -Wno-style --top-module sd_card_tb -Mdir /tmp/sd_tb \
//     hdl/bus/a2bus_if.sv hdl/sd/sd_spi.sv hdl/sd/sd_card.sv boards/a2n20v2-GS/tests/sd_card_model.sv \
//     boards/a2n20v2-GS/tests/sd_card_tb.sv && /tmp/sd_tb/Vsd_card_tb
//
// What a driver does, in IIgs bus cycles, on one side of sd_card and a strict card on the other.

module sd_card_tb;
  logic clk = 0, rst_n = 0, sys_n = 0, access = 0;
  always #9.26 clk = ~clk;

  a2bus_if a2();
  logic [15:0] addr = 0; logic [7:0] wdata = 0; logic rw_n = 1, m2 = 0, strobe = 0, phi0 = 0;
  assign a2.clk_logic = clk, a2.system_reset_n = sys_n, a2.device_reset_n = rst_n;
  assign a2.addr = addr, a2.data = wdata, a2.rw_n = rw_n, a2.m2sel_n = !m2, a2.m2b0 = 0;
  assign a2.phi0 = phi0, a2.phi1 = !phi0, a2.data_in_strobe = strobe;

  logic [7:0] rdata; logic rd_en, ports, sck, mosi, miso, cs_n;
  // The card's memory: it takes four bytes when it likes.
  logic dv, dt = 0; logic [31:0] dd; logic [7:0] got [0:262143]; int gn = 0; int slow = 0;
  always @(posedge clk) begin
    if (dv && dt) begin for (int k = 0; k < 4; k++) got[gn + k] = dd[8*k +: 8]; gn += 4; end
    dt <= dv && !dt && $urandom_range(0, slow) == 0;
  end
  // A millisecond is 1,000 clocks here, so that waiting is not what the run is made of.
  sd_card #(.MS(1000)) dut (.clk, .reset_n_i(rst_n), .system_reset_n_i(sys_n), .access_i(access), .a2bus_if(a2),
    .data_o(rdata), .rd_en_o(rd_en), .ports_o(ports), .direct_valid_o(dv), .direct_data_o(dd), .direct_take_i(dt), .sd_clk_o(sck), .sd_cmd_o(mosi), .sd_dat0_i(miso), .sd_dat3_o(cs_n));
  sd_card_model card (.clk(sck), .cs_n, .mosi, .miso);

  int errors = 0, checks = 0; string now = "start";
  function automatic void is(int got, int want, string s);
    checks++; if (got !== want) begin errors++; if (errors < 25) $display("bad: %s: %s is %h, not %h", now, s, got, want); end
  endfunction

  task automatic cycle(input [15:0] a, input bit write, input [7:0] d, output [7:0] q);
    repeat (18) @(posedge clk); #1 addr = a; rw_n = !write; m2 = (a[15:8] == 8'hC0); wdata = 8'hEE;
    repeat (8) @(posedge clk); #1 phi0 = 1;
    repeat (11) @(posedge clk); #1 q = rd_en ? rdata : 8'hA5;
    if (write) wdata = d;
    repeat (8) @(posedge clk); #1 strobe = 1; @(posedge clk); #1 strobe = 0;
    repeat (7) @(posedge clk); #1 phi0 = 0;
  endtask
  logic [7:0] junk;
  task automatic wr(input [15:0] a, input [7:0] d); cycle(a, 1, d, junk); endtask
  task automatic rd(input [15:0] a, output [7:0] q); cycle(a, 0, 0, q); endtask
  task automatic idx(input [15:0] i); wr(16'hC0B7, i[7:0]); wr(16'hC0BC, i[15:8]); endtask
  task automatic quiet(input int n); repeat (n) cycle(16'h1234, 0, 0, junk); endtask

  task automatic raw(input [7:0] d, output [7:0] q);
    idx(16'h0501); wr(16'hC0BD, d); idx(16'h0507);
    do rd(16'hC0BD, q); while (q[3]);
    idx(16'h0501); rd(16'hC0BD, q);
  endtask
  task automatic raw_cmd(input int n, input [31:0] arg, output [7:0] r);
    logic [7:0] q; logic [6:0] c = 0; logic [7:0] b [0:4];
    b = '{8'h40 | n[7:0], arg[31:24], arg[23:16], arg[15:8], arg[7:0]};
    raw(8'hFF, q);
    for (int k = 0; k < 5; k++) begin c = card.crc7(c, b[k]); raw(b[k], q); end
    raw({c, 1'b1}, q);
    for (int k = 0; k < 10; k++) begin raw(8'hFF, r); if (!r[7]) return; end
  endtask
  task automatic start_card(input [7:0] ctl);
    logic [7:0] r, q; int n = 0;
    idx(16'h0500); wr(16'hC0BD, 8'h00); repeat (10) raw(8'hFF, q);
    idx(16'h0500); wr(16'hC0BD, 8'h01);
    raw_cmd(0, 0, r); is(r, 1, "CMD0");
    raw_cmd(8, 32'h1AA, r); is(r, 1, "CMD8"); repeat (4) raw(8'hFF, q); is(q, 8'hAA, "CMD8's echo");
    raw_cmd(59, 1, r); is(r, 1, "CMD59");
    do begin raw_cmd(55, 0, r); raw_cmd(41, 32'h40000000, r); n++; end while (r != 0 && n < 50);
    is(r, 0, "ACMD41"); raw_cmd(58, 0, r); is(r, 0, "CMD58"); raw(8'hFF, q); is(q, 8'hC0, "OCR"); repeat (3) raw(8'hFF, q);
    raw(8'hFF, q);
    idx(16'h0500); wr(16'hC0BD, 8'h10 | ctl);
  endtask

  longint clocks = 0; always @(posedge clk) clocks++;
  int polls;
  task automatic command(input [31:0] lba, input [7:0] c, output [7:0] st);
    idx(16'h0502); for (int k = 0; k < 4; k++) wr(16'hC0BD, lba[8*k +: 8]); wr(16'hC0BD, c);
    polls = 0; do begin rd(16'hC0BD, st); polls++; end while (st[7] && polls < 200000);
    is(st[7], 0, "wait");
  endtask
  task automatic read_sector(input int lba, input bit check);
    logic [7:0] st, q; int wrong = 0;
    command(lba, 1, st); is(st[6], 0, "a read's error");
    for (int k = 0; k < 512; k++) begin rd(k[0] ? 16'hC0B3 : 16'hC0B2, q); if (q !== card.mem[lba*512+k]) wrong++; end
    repeat (3) @(posedge clk);
    if (check) is(wrong, 0, $sformatf("wrong bytes of sector %0d", lba));
    is(ports, 0, "the ports after a sector");
  endtask
  task automatic direct(input int lba, input int n, input int good);   // good: how many get there
    logic [7:0] st, q; int wrong = 0;
    gn = 0; idx(16'h0509); wr(16'hC0BD, 8'(n)); command(lba, 8, st);
    is(st[6], good != n, "a direct read's error"); is(gn, good * 512, "the bytes that got there");
    for (int k = 0; k < gn; k++) if (got[k] !== card.mem[lba*512+k]) wrong++;
    is(wrong, 0, $sformatf("wrong bytes of %0d sectors from %0d", n, lba)); is(ports, 0, "the ports after them");
    idx(16'h0509); rd(16'hC0BD, q); is(q, 8'(n - good), "the sectors left");
  endtask
  function automatic [7:0] pat(int lba, int k, int v); return 8'(lba * 13 + k * 3 + (k >> 8) + v); endfunction
  task automatic write_sector(input int lba, input int v);
    logic [7:0] st;
    command(lba, 2, st); is(st[6], 0, "a write's error");
    for (int k = 0; k < 512; k++) wr(k[0] ? 16'hC0B3 : 16'hC0B2, pat(lba, k, v));
  endtask
  task automatic finish(input bit good); logic [7:0] st; command(0, 4, st); if (good) is(st, 0, "status after finish"); endtask
  task automatic written(input int lba, input int v);
    int wrong = 0; for (int k = 0; k < 512; k++) if (card.mem[lba*512+k] !== pat(lba, k, v)) wrong++;
    is(wrong, 0, $sformatf("wrong bytes on the card, sector %0d", lba));
  endtask

  logic [7:0] st, q; longint t0; int opened;
  initial begin
    repeat (5) @(posedge clk); rst_n = 1; sys_n = 1; repeat (5) @(posedge clk);
    now = "shut"; idx(16'h0500); rd(16'hC0BD, q); is(q, 8'hA5, "a read with the window shut"); access = 1;
    now = "start"; start_card(8'h02);
    idx(16'h0500); rd(16'hC0BD, q); is(q, 8'h12, "control");

    for (int speed = 1; speed <= 2; speed++) begin
      now = $sformatf("speed %0d", speed); idx(16'h0500); wr(16'hC0BD, 8'h10 | 8'(speed << 1));
      opened = card.reads_opened; t0 = clocks;
      for (int s = 100; s < 120; s++) read_sector(s, 1);
      $display("speed %0d: 20 sectors in a row, %0d clocks each, %0d stream", speed, (clocks - t0) / 20, card.reads_opened - opened);
      is(card.reads_opened - opened, 1, "streams for sectors in a row");
      read_sector(119, 1); read_sector(7, 1); read_sector(8, 1); read_sector(4000, 1); read_sector(0, 1);
      for (int k = 0; k < 12; k++) begin read_sector($urandom_range(0, 4000), 1); if (k % 3 == 0) quiet($urandom_range(1, 3000)); end
      now = $sformatf("speed %0d, writing", speed);
      opened = card.writes_opened;
      for (int s = 200; s < 212; s++) write_sector(s, speed);
      finish(1); for (int s = 200; s < 212; s++) written(s, speed);
      is(card.writes_opened - opened, 1, "streams for writes in a row"); is(card.mode, 0, "the write stream's end");
      write_sector(300, speed); write_sector(302, speed); write_sector(301, speed); read_sector(301, 1); read_sector(302, 1);
      read_sector(303, 1); write_sector(304, speed); read_sector(304, 1); read_sector(305, 1); finish(1);
      for (int s = 300; s < 303; s++) written(s, speed); written(304, speed);
      now = $sformatf("speed %0d, mixed", speed);
      for (int k = 0; k < 40; k++) begin automatic int s = $urandom_range(500, 520);
        if ($urandom_range(0, 1)) begin write_sector(s, k); if ($urandom_range(0, 3) == 0) begin finish(1); written(s, k); end end
        else read_sector(s, 1);
        if (k % 4 == 0) quiet($urandom_range(1, 1500));
      end
      finish(1);
    end

    // The register file's wide port: what goes to $C0BC and $C0BD then is not for here, whatever it looks like.
    now = "the wide port"; idx(16'h0500); rd(16'hC0BD, st);
    idx(16'h7000); for (int k = 0; k < 32; k++) begin wr(16'hC0BC, 8'h05); wr(16'hC0BD, 8'(k)); end
    idx(16'h4500); for (int k = 0; k < 10; k++) wr(16'hC0BD, 8'h01);
    wr(16'hC0B7, 8'h00); idx(16'h0500); rd(16'hC0BD, q); is(q, st, "control after it"); is(ports, 0, "the ports after it");
    read_sector(20, 1); read_sector(21, 1);

    now = "left alone"; write_sector(600, 9); quiet(2500); is(card.mode, 0, "the write stream after 20 ms"); written(600, 9);
    now = "half read"; command(700, 1, st); for (int k = 0; k < 100; k++) rd(16'hC0B2, q); read_sector(700, 1); read_sector(701, 1);
    command(702, 1, st); rd(16'hC0B2, q); read_sector(50, 1);
    now = "apple reset"; command(702, 1, st); rd(16'hC0B2, q); sys_n = 0; repeat (50) @(posedge clk); sys_n = 1; is(ports, 0, "the ports"); read_sector(702, 1);
    now = "a spoiled sector"; read_sector(40, 1); card.spoil_read = 1; command(900, 1, st); is(st[6], 1, "the error");
    idx(16'h0508); rd(16'hC0BD, q); is(q, 5, "the reason"); quiet(50); read_sector(900, 1); read_sector(901, 1);
    now = "an error ahead"; command(60, 1, st); card.spoil_read = 2;     // in the ring by now, or soon
    for (int k = 0; k < 512; k++) begin rd(k[0] ? 16'hC0B3 : 16'hC0B2, q); if (q !== card.mem[60*512+k]) is(q, card.mem[60*512+k], "a byte"); end
    for (int s = 61; s < 70; s++) read_sector(s, 1);
    now = "past the end"; command(5000, 1, st); is(st[6], 1, "the error"); idx(16'h0508); rd(16'hC0BD, q); is(q, 2, "the reason"); quiet(50); read_sector(3, 1);
    command(4095, 1, st); for (int k = 0; k < 512; k++) rd(16'hC0B2, q); quiet(300); read_sector(4094, 1);
    now = "direct"; opened = card.reads_opened; t0 = clocks; direct(1000, 64, 64);
    $display("direct: 64 sectors, %0d clocks each", (clocks - t0) / 64);
    direct(1064, 1, 1); read_sector(1065, 1); direct(1066, 5, 5); is(card.reads_opened - opened, 1, "streams for all of it");
    slow = 200; direct(1071, 9, 9); slow = 0; direct(30, 256, 256); write_sector(310, 5); direct(309, 3, 3);
    is(ports, 0, "the ports"); quiet(500);
    now = "direct, an error ahead"; read_sector(1200, 1); quiet(3000); slow = 400; card.spoil_read = 2; opened = card.reads_opened; direct(1201, 12, 12); slow = 0; is(card.reads_opened - opened, 1, "streams more"); quiet(100);
    now = "direct, a spoiled sector"; read_sector(40, 1); card.spoil_read = 1; direct(1300, 4, 0); idx(16'h0508); rd(16'hC0BD, q); is(q, 5, "the reason"); quiet(100); direct(1300, 4, 4);
    now = "direct, past the end"; direct(4090, 12, 6); quiet(300); direct(4090, 6, 6); read_sector(3, 1);
    now = "direct, stopped"; idx(16'h0509); wr(16'hC0BD, 8'd200); idx(16'h0502); wr(16'hC0BD, 8'd9); for (int k = 0; k < 3; k++) wr(16'hC0BD, 0); wr(16'hC0BD, 8);
    quiet(700); finish(1); gn = 0; quiet(500); is(gn, 0, "bytes after a finish"); read_sector(12, 1); direct(13, 2, 2);
    now = "a refused write"; card.refuse_write = 1; write_sector(800, 1); quiet(600); command(801, 2, st); is(st[6], 1, "the error");
    idx(16'h0508); rd(16'hC0BD, q); is(q, 6, "the reason"); card.refuse_write = 0; quiet(50); write_sector(801, 3); finish(1); written(801, 3);
    now = "refused, seen at a finish"; card.refuse_write = 1; write_sector(800, 1); finish(0); idx(16'h0507); rd(16'hC0BD, q); card.refuse_write = 0;
    idx(16'h0508); rd(16'hC0BD, q); is(q, 6, "the reason"); read_sector(5, 1);
    is(card.errors, 0, "the card's complaints up to here");
    now = "busy for ever"; card.stuck = 1; write_sector(810, 1); finish(0); idx(16'h0508); rd(16'hC0BD, q); is(q, 7, "the reason"); card.stuck = 0; quiet(3000);
    read_sector(6, 1); opened = card.errors;
    now = "pulled out"; card.dead = 1; command(10, 1, st); is(st[6], 1, "the error"); idx(16'h0508); rd(16'hC0BD, q); is(q, 1, "the reason");
    $display("sd_card_tb: %0d checks, %0d bad; card: %0d commands, %0d sectors read, %0d written, %0d complaints", checks, errors, card.commands, card.sectors_read, card.sectors_written, card.errors);
    $display(errors == 0 ? "PASS" : "FAIL"); $finish;
  end
  initial begin #400ms; $display("FAIL: it hangs at %s, state %0d", now, dut.state_r); $finish; end
endmodule
