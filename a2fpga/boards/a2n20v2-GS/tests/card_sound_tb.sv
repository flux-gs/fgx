`timescale 1ns/1ps

// From the repository root:
// $ verilator --binary --timing -O3 -Wno-fatal -Wno-lint -Wno-style \
//     --top-module card_sound_tb -Mdir /tmp/card_sound_tb \
//     hdl/bus/a2bus_if.sv hdl/mcu/card_uart.sv hdl/mcu/card_mailbox.sv \
//     hdl/mcu/card_sound.sv boards/a2n20v2-GS/tests/card_sound_tb.sv
// /tmp/card_sound_tb/Vcard_sound_tb
//
// A far end that has music sends it when it is asked, and answers requests of
// all sizes meanwhile.  Every sample has to come out once, in its turn, with none
// missing between the first and the last, and every answer has to be right.

module card_sound_tb;
  localparam logic [15:0] DATA = 16'hC0B1, STAT = 16'hC0B5;
  logic clk = 0, rst_n = 0, strobe = 0, phi0 = 0, rw_n = 1;
  always #9.26 clk = ~clk;
  logic [15:0] addr = 0; logic [7:0] wdata = 0, rdata; logic card_tx, far_tx = 1;
  a2bus_if a2();
  assign a2.clk_logic = clk, a2.system_reset_n = rst_n, a2.device_reset_n = rst_n;
  assign a2.addr = addr, a2.data = wdata, a2.rw_n = rw_n, a2.m2sel_n = 0, a2.m2b0 = 0;
  assign a2.phi0 = phi0, a2.phi1 = !phi0, a2.data_in_strobe = strobe;

  logic [7:0] sd; logic sv, ss, se, want, asked, sample = 0; logic signed [15:0] l, r;
  card_mailbox mb (.clk, .rst_n, .system_reset_n_i(rst_n), .access_i(1'b1), .a2bus_if(a2), .data_o(rdata), .rd_en_o(),
    .sound_data_o(sd), .sound_valid_o(sv), .sound_start_o(ss), .sound_end_o(se), .sound_want_i(want), .sound_asked_o(asked),
    .uart_tx_o(card_tx), .uart_rx_i(far_tx));
  card_sound dut (.clk, .reset_i(!rst_n), .data_i(sd), .valid_i(sv), .start_i(ss), .end_i(se), .want_o(want), .asked_i(asked),
    .sample_i(sample), .left_o(l), .right_o(r));

  int errors = 0;
  function automatic void bad(input string s); errors++; if (errors < 20) $display("bad: %s", s); endfunction

  // 44,100 a second of 54,000,000 clocks.
  int acc = 0, next = 0, holes = 0, heard = 0, low = 2000; bit over = 0;
  always @(posedge clk) begin
    acc += 441; sample <= 0;
    if (acc >= 540000) begin acc -= 540000; sample <= 1; end
  end
  logic s1 = 0, s2 = 0;
  always @(posedge clk) begin
    s1 <= sample;
    if (s1) begin
      if (l !== 0 || r !== 0) begin
        if (l !== 16'(next + 1) || r !== ~16'(next + 1)) begin
          bad($sformatf("sample %0d is %h %h", next, l, r)); next = int'(l) - 1;
        end
        next = (next + 1) % 60000; heard++;
        if (int'(dut.level_w) < low && !over) low = int'(dut.level_w);
      end else if (heard != 0 && !over) holes++;
    end
  end

  // ---- The far end.
  real far_bit = 497.5;                   // half a percent fast
  int wants = 0, made = 0, blocks = 0, total = 0; bit music = 0;
  logic [7:0] inq [$]; int answer = 0; logic [7:0] seq = 0;
  initial forever begin
    logic [7:0] b; static int st = 0, left = 0;
    @(negedge card_tx); #(far_bit / 2);
    for (int k = 0; k < 8; k++) begin #(far_bit) b[k] = card_tx; end
    #(far_bit) if (card_tx !== 1) bad("framing");
    if (st == 0) begin
      if (b == 8'hC3) wants++; else if (b == 8'hA5) st = 1; else bad($sformatf("stray %h", b));
    end else if (st == 1) begin left = int'(b); st = 2; end
    else if (st == 2) begin left += int'(b) * 256 + 2; st = 3; inq = {}; end
    else begin
      inq.push_back(b); left--;
      if (left == 0) begin st = 0; seq = inq[0]; answer = int'(inq[1]) + int'(inq[2]) * 256; end
    end
  end
  task automatic put(input [7:0] b);
    far_tx = 0; #(far_bit); for (int k = 0; k < 8; k++) begin far_tx = b[k]; #(far_bit); end far_tx = 1; #(far_bit);
  endtask
  function automatic [15:0] crc(input [15:0] c, input [7:0] d);
    crc = c; for (int k = 7; k >= 0; k--) crc = {crc[14:0], 1'b0} ^ ((crc[15] ^ d[k]) ? 16'h1021 : 16'h0);
  endfunction
  task automatic block();
    put(8'hC3);
    for (int k = 0; k < 64; k++) begin
      logic [15:0] v; v = 16'(made + 1); made = (made + 1) % 60000; total++;
      put(v[7:0]); put(v[15:8]); put(~v[7:0]); put(~v[15:8]);
    end
    blocks++;
  endtask
  initial forever begin
    if (answer != 0) begin
      logic [15:0] c, n; n = 16'(answer); answer = 0; c = 16'hFFFF;
      put(8'hA5); put(n[7:0]); put(n[15:8]); c = crc(crc(c, n[7:0]), n[15:8]);
      for (int k = 0; k < int'(n); k++) begin put(8'(int'(seq) + k * 7)); c = crc(c, 8'(int'(seq) + k * 7)); end
      put(c[7:0]); put(c[15:8]);
    end else if (music && (wants > 0 || blocks == 0)) begin
      if (wants > 0) wants--; block();
    end else @(posedge clk);
  end

  // ---- The bus, as fast as it goes.
  task automatic cycle(input [15:0] a, input bit w, input [7:0] d, output [7:0] q);
    repeat (22) @(posedge clk); #1 addr = a; rw_n = !w; repeat (4) @(posedge clk); #1 phi0 = 1;
    repeat (12) @(posedge clk); #1 q = rdata; repeat (7) @(posedge clk); #1 wdata = d; strobe = 1;
    @(posedge clk); #1 strobe = 0; repeat (7) @(posedge clk); #1 phi0 = 0;
  endtask
  task automatic exchange(input int send, input int get);
    logic [7:0] q, id; int n; id = 8'($urandom);
    cycle(DATA, 1, id, q); cycle(DATA, 1, 8'(get), q); cycle(DATA, 1, 8'(get >> 8), q);
    for (int k = 3; k < send; k++) cycle(DATA, 1, 8'hC3, q);
    cycle(STAT, 1, 8'h01, q);
    do cycle(STAT, 0, 0, q); while (q[5]);
    if (q[4]) bad("an answer went wrong");
    for (n = 0; q[7] && n < 3000; n++) begin
      cycle(DATA, 0, 0, q); if (q !== 8'(int'(id) + n * 7)) begin bad($sformatf("answer byte %0d of %0d is %h", n, get, q)); break; end
      cycle(STAT, 0, 0, q);
    end
    if (n != get) bad($sformatf("%0d bytes, not %0d", n, get));
  endtask

  initial begin
    logic [7:0] q;
    repeat (20) @(posedge clk); rst_n = 1; repeat (20) @(posedge clk);
    #5ms if (wants != 0) bad("it asks with no music");
    exchange(20, 100);
    music = 1; #40ms;
    $display("alone: %0d heard, %0d holes, %0d at the least", heard, holes, low); low = 2000;
    for (int k = 0; k < 12; k++) begin exchange(460, 12); #15ms; end        // what mp3play does
    $display("with an MP3 going out: %0d heard, %0d holes, %0d at the least", heard, holes, low); low = 2000;
    // Sound takes 178 of the wire's 200 KB a second: these are what is left for them.
    for (int k = 0; k < 3; k++) begin exchange(2048, 60); #60ms; exchange(60, 2048); #160ms; end
    $display("with long requests and answers: %0d heard, %0d holes, %0d at the least", heard, holes, low);
    if (holes != 0) bad("there are holes");
    music = 0; #60ms;
    if (heard != total) bad($sformatf("%0d heard of %0d", heard, total));
    over = 1; #100ms wants = 0; #10ms if (wants != 0) bad("it still asks when it is over");
    // Again, and cut off in the middle of a block.
    heard = 0; blocks = 0; made = 0; next = 0; total = 0; music = 1; #30ms;
    if (heard < 500) bad("it does not begin again");
    $display("%s: %0d bad", errors ? "FAIL" : "PASS", errors);
    $finish;
  end
endmodule
