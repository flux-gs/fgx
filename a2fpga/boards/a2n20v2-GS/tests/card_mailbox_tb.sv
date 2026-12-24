`timescale 1ns/1ps

// From the repository root:
// $ verilator --binary --timing -O3 -Wno-fatal -Wno-lint -Wno-style \
//     --top-module card_mailbox_tb -Mdir /tmp/card_mailbox_tb \
//     hdl/bus/a2bus_if.sv hdl/mcu/card_uart.sv hdl/mcu/card_mailbox.sv \
//     boards/a2n20v2-GS/tests/card_mailbox_tb.sv
// /tmp/card_mailbox_tb/Vcard_mailbox_tb
//
// Bus cycles on one side of card_mailbox and a UART with its own idea of
// 2,000,000 baud on the other.  The bus side takes a byte where apple_bus
// does, 12 clocks into phi0, and data_in_strobe comes 8 clocks later.  The
// timeouts are cut to a few thousand clocks; the real ones are checked as
// numbers.

module card_mailbox_tb;
  localparam int TICK = 1024, ANSWER_TICKS = 200, HERE_TICKS = 60, GAP = 1 << 13;
  localparam real CLK_NS = 18.52;
  localparam logic [15:0] DATA = 16'hC0B1, STAT = 16'hC0B5, EVENT = 16'hC0BF;
  localparam logic [7:0] SEND = 8'h01, DROP = 8'h02, DROP_EVENT = 8'h04;
  typedef logic [7:0] bytes_t [$];

  logic clk = 0, rst_n = 0, sys_n = 0, access = 0;
  always #(CLK_NS / 2) clk = ~clk;

  a2bus_if a2();
  logic [15:0] addr = 0; logic [7:0] wdata = 0; logic rw_n = 1, m2 = 0, strobe = 0, phi0 = 0;
  assign a2.clk_logic = clk, a2.system_reset_n = sys_n, a2.device_reset_n = rst_n;
  assign a2.addr = addr, a2.data = wdata, a2.rw_n = rw_n, a2.m2sel_n = !m2, a2.m2b0 = 0;
  assign a2.phi0 = phi0, a2.phi1 = !phi0, a2.data_in_strobe = strobe;

  logic [7:0] rdata; logic rd_en, card_tx, far_tx = 1;
  card_mailbox #(.TICK_BITS(10), .ANSWER_TICKS(ANSWER_TICKS), .HERE_TICKS(HERE_TICKS), .GAP_BITS(3)) dut (
    .clk, .rst_n, .system_reset_n_i(sys_n), .access_i(access), .a2bus_if(a2),
    .data_o(rdata), .rd_en_o(rd_en), .sound_data_o(), .sound_valid_o(), .sound_start_o(), .sound_end_o(),
    .sound_want_i(1'b0), .sound_asked_o(), .uart_tx_o(card_tx), .uart_rx_i(far_tx));

  // Never clocked: here for its parameters.
  logic [7:0] d2; logic r2, t2;
  card_mailbox as_built (.clk(1'b0), .rst_n(1'b0), .system_reset_n_i(1'b0), .access_i(1'b0), .a2bus_if(a2),
    .data_o(d2), .rd_en_o(r2), .sound_data_o(), .sound_valid_o(), .sound_start_o(), .sound_end_o(),
    .sound_want_i(1'b0), .sound_asked_o(), .uart_tx_o(t2), .uart_rx_i(1'b1));

  int errors = 0; string now = "start";
  function automatic void bad(input string s);
    errors++; if (errors < 16) $display("bad: %s: %s", now, s);
  endfunction
  function automatic void is(input int got, input int want, input string s);
    if (got !== want) bad($sformatf("%s is %h, not %h", s, got, want));
  endfunction

  longint clocks = 0;
  always @(posedge clk) clocks++;

  // ---- The bus.  A cycle is 26 clocks of phi1 and 27 of phi0; the address
  // changes in phi1.
  int data_reads = 0;
  task automatic cycle(input [15:0] a, input bit write, input [7:0] d, input bit sel, output [7:0] q);
    logic [7:0] first; bit driven;
    repeat (22) @(posedge clk); #1 addr = a; rw_n = !write; m2 = sel; wdata = 8'hEE;
    if (rd_en) bad("drives the bus in phi1");
    repeat (4) @(posedge clk); #1 phi0 = 1;
    repeat (12) @(posedge clk); #1 q = rdata; first = rdata; driven = rd_en;
    if (driven !== (sel && !write && access && (a == DATA || a == STAT || a == EVENT))) bad("rd_en_o is wrong");
    repeat (7) @(posedge clk); #1 if (write) wdata = d; strobe = sel;
    @(posedge clk); #1 strobe = 0;
    for (int k = 0; k < 7; k++) begin
      if (driven && rdata !== first) bad($sformatf("the byte at %h changed while the bus held it", a));
      @(posedge clk); #1;
    end
    phi0 = 0;
    if (driven && a == DATA) data_reads++;
  endtask
  task automatic wr(input [15:0] a, input [7:0] d); logic [7:0] q; cycle(a, 1, d, 1, q); endtask
  task automatic rd(input [15:0] a, output [7:0] q); cycle(a, 0, 0, 1, q); endtask
  task automatic stat(input [7:0] want, input [7:0] mask, input string s);
    logic [7:0] q; rd(STAT, q);
    if ((q & mask) !== want) bad($sformatf("%s: status %h, wanted %h of %h", s, q, want, mask));
  endtask
  // Poll until busy is low.  Returns the status.
  task automatic wait_done(output [7:0] q);
    int n; n = 0; do begin rd(STAT, q); n++; end while (q[5] && n < 60000);
    if (q[5]) bad("busy for good");
  endtask

  // ---- The far end: a receiver and a sender of bytes.
  real far_bit = 500.04;
  bytes_t got; int far_framing = 0;
  initial forever begin
    logic [7:0] b;
    @(negedge card_tx); #(far_bit / 2);
    if (card_tx !== 0) begin far_framing++; continue; end
    for (int k = 0; k < 8; k++) begin #(far_bit) b[k] = card_tx; end
    #(far_bit) if (card_tx !== 1) far_framing++;
    got.push_back(b);
  end
  task automatic put(input [7:0] b, input bit stop = 1);
    far_tx = 0; #(far_bit);
    for (int k = 0; k < 8; k++) begin far_tx = b[k]; #(far_bit); end
    far_tx = stop; #(far_bit); far_tx = 1;
    if (!stop) #(far_bit);
  endtask
  task automatic puts(input bytes_t b); foreach (b[i]) put(b[i]); endtask

  // Written from the definition, a bit at a time.
  function automatic [15:0] crc16(input bytes_t b);
    crc16 = 16'hFFFF;
    foreach (b[i]) for (int k = 7; k >= 0; k--)
      crc16 = {crc16[14:0], 1'b0} ^ ((crc16[15] ^ b[i][k]) ? 16'h1021 : 16'h0);
  endfunction
  function automatic bytes_t frame(input bytes_t p);
    bytes_t f; logic [15:0] c, n;
    n = 16'(p.size()); f = {n[7:0], n[15:8], p}; c = crc16(f);
    return {8'hA5, f, c[7:0], c[15:8]};
  endfunction
  function automatic bytes_t event_(input [7:0] kind, input [7:0] seed);
    bytes_t e; logic [7:0] s;
    e = {8'h5A, kind}; s = 8'h5A + kind;
    for (int k = 0; k < 7; k++) begin e.push_back(8'(seed + k * 3)); s += 8'(seed + k * 3); end
    e.push_back(-s); return e;
  endfunction
  function automatic bytes_t some(input int n);
    bytes_t p; for (int k = 0; k < n; k++) p.push_back(8'($urandom)); return p;
  endfunction

  // ---- Both together.
  task automatic write_request(input bytes_t p); foreach (p[i]) wr(DATA, p[i]); endtask
  task automatic expect_wire(input bytes_t want, input string s);
    int n; n = 0;
    while (got.size() < want.size() && n < 700000) begin @(posedge clk); n++; end
    if (got.size() < want.size()) bad($sformatf("%s: %0d bytes on the wire, not %0d", s, got.size(), want.size()));
    foreach (want[i]) if (i < got.size() && got[i] !== want[i]) begin
      bad($sformatf("%s: wire byte %0d is %h, not %h", s, i, got[i], want[i])); break;
    end
    for (int k = 0; k < want.size() && got.size() > 0; k++) void'(got.pop_front());
  endtask
  task automatic silent(input int n, input string s);
    repeat (n) @(posedge clk);
    if (got.size() != 0) bad($sformatf("%s: %0d unexpected bytes on the wire", s, got.size()));
    got = {};
  endtask
  // Read until ready goes away: that takes one read a byte.
  task automatic read_answer(input bytes_t want, input string s);
    logic [7:0] q; int was, n; bytes_t r; n = 0;
    stat(8'h80, 8'hB0, s); was = data_reads;
    while (1) begin
      rd(STAT, q); if (!q[7] || n > 2100) break;
      rd(DATA, q); r.push_back(q); n++;
    end
    if (data_reads - was != want.size() || r.size() != want.size())
      bad($sformatf("%s: %0d bytes in %0d reads, not %0d", s, r.size(), data_reads - was, want.size()));
    foreach (want[i]) if (i < r.size() && r[i] !== want[i]) begin
      bad($sformatf("%s: answer byte %0d is %h, not %h", s, i, r[i], want[i])); break;
    end
  endtask
  task automatic ask(input bytes_t p, input string s);
    write_request(p); wr(STAT, SEND); stat(8'h20, 8'hB0, {s, ", sent"}); expect_wire(frame(p), s);
  endtask
  task automatic round_trip(input int out, input int back, input string s);
    bytes_t p, a; logic [7:0] q; p = some(out); a = some(back);
    ask(p, s); puts(frame(a)); wait_done(q); read_answer(a, s);
  endtask
  task automatic read_event(input bytes_t e, input string s);
    logic [7:0] q; stat(8'h08, 8'h08, s);
    for (int k = 0; k < 8; k++) begin rd(EVENT, q); is(q, e[k + 1], $sformatf("%s: event byte %0d", s, k)); end
  endtask
  task automatic apple_reset; #1 sys_n = 0; repeat (40) @(posedge clk); #1 sys_n = 1; endtask
  task automatic noise(input int n);
    for (int k = 0; k < n; k++) begin far_tx = 1'($urandom); #(($urandom % 1500) + 1); end
    far_tx = 1;
  endtask

  bytes_t p, a, b, e, r; logic [7:0] q; longint t0; int n;
  initial begin
    if (crc16({8'h31, 8'h32, 8'h33, 8'h34, 8'h35, 8'h36, 8'h37, 8'h38, 8'h39}) !== 16'h29B1) bad("the bench's own CRC");
    n = as_built.ANSWER_TICKS - 1;
    if (real'(n) * 2.0 ** as_built.TICK_BITS < 10.0 * 54e6 || real'(n) * 2.0 ** as_built.TICK_BITS > 10.03 * 54e6) bad("not 10 s");
    n = as_built.HERE_TICKS - 1;
    if (real'(n) * 2.0 ** as_built.TICK_BITS < 1.5 * 54e6 || real'(n) * 2.0 ** as_built.TICK_BITS > 1.53 * 54e6) bad("not 1.5 s");
    repeat (5) @(posedge clk); #1 rst_n = 1; repeat (5) @(posedge clk); #1 sys_n = 1;

    now = "window closed";
    wr(DATA, 8'h55); wr(STAT, SEND); rd(STAT, q); silent(4000, "closed"); access = 1;
    stat(8'h01, 8'hFF, "at reset"); rd(DATA, q); is(q, 0, "data with no answer"); rd(EVENT, q); is(q, 0, "event with none");
    stat(8'h01, 8'hFF, "after reading nothing");

    now = "empty request";
    wr(STAT, SEND); stat(8'h01, 8'hFF, "sent nothing"); silent(4000, "nothing");

    now = "round trips";
    for (int k = -2; k <= 2; k++) begin
      far_bit = 500.04 * (1.0 + k / 100.0);
      round_trip(1, 1, "1 byte"); round_trip(2, 3, "a few"); round_trip(17, 300, "more");
    end
    now = "full frames";
    far_bit = 500.04 * 1.02; round_trip(2048, 2048, "2,048 at +2%");
    far_bit = 500.04 * 0.98; round_trip(2048, 2048, "2,048 at -2%");
    // Bytes past 2,048 are not taken.
    p = some(2048); write_request(p); wr(DATA, 8'h77); wr(DATA, 8'h78); wr(STAT, SEND); expect_wire(frame(p), "2,050 written");
    a = some(2047); puts(frame(a)); wait_done(q); read_answer(a, "2,047 back");
    far_bit = 500.04;

    now = "back to back";
    for (int k = 0; k < 60; k++) begin
      far_bit = 500.04 * (1.0 + ($urandom_range(4) - 2.0) / 100.0);
      round_trip(1 + $urandom % 40, 1 + $urandom % 40, $sformatf("pair %0d", k));
    end
    far_bit = 500.04;

    now = "only a read of $C0B1 moves";
    a = some(6); ask(some(2), "ask"); puts(frame(a)); wait_done(q);
    rd(DATA, q); is(q, a[0], "first"); rd(16'hC0B0, q); rd(16'hC0B2, q); rd(16'hC0A1, q); rd(16'h00B1, q); rd(EVENT, q); rd(STAT, q);
    cycle(DATA, 0, 0, 0, q);              // a fast-RAM cycle: not for the card
    access = 0; rd(DATA, q); rd(DATA, q); access = 1;
    wr(DATA, 8'h11);                      // the next request; the answer stays
    for (int k = 1; k < 6; k++) begin rd(DATA, q); is(q, a[k], $sformatf("byte %0d", k)); end
    stat(8'h00, 8'h80, "read out"); rd(DATA, q); is(q, 0, "past the end"); rd(DATA, q); is(q, 0, "past the end");
    wr(STAT, SEND); expect_wire(frame({8'h11}), "written while an answer was read");
    // An unread answer goes when the next request is sent.
    puts(frame({8'h21, 8'h22})); wait_done(q); rd(DATA, q); is(q, 8'h21, "half read"); round_trip(3, 2, "after half an answer");

    now = "reading while the answer lands";
    // A read that got no byte must not use one up: the byte is nonzero here.
    for (int k = 0; k < 40; k++) begin
      a = {8'h31, 8'h32, 8'h33, 8'h34}; ask(some(1), "ask"); r = {};
      fork puts(frame(a)); repeat (100) begin rd(DATA, q); if (q != 0) r.push_back(q); end join
      if (r != a) bad($sformatf("%0d bytes of 4 arrived", r.size()));
      repeat ($urandom % 60) @(posedge clk);
    end

    now = "while busy";
    p = some(40); write_request(p); wr(STAT, SEND);
    wr(DATA, 8'h99); wr(STAT, SEND); wr(DATA, 8'h98); expect_wire(frame(p), "unharmed"); wr(DATA, 8'h97); wr(STAT, SEND);
    silent(4000, "sent twice"); a = some(4); puts(frame(a)); wait_done(q); read_answer(a, "busy");
    wr(STAT, SEND); stat(8'h00, 8'h20, "bytes written while busy were kept"); silent(1000, "busy bytes");

    now = "bad CRC";
    for (int k = 0; k < 2; k++) begin
      ask(some(3), "ask"); b = frame(some(5)); b[b.size() - 1 - k] ^= 8'h10; puts(b); wait_done(q); is(q & 8'hB0, 8'h10, "status");
      rd(DATA, q); is(q, 0, "a bad answer's byte");
    end
    ask(some(3), "ask"); b = frame(some(5)); b[5] ^= 8'h01; puts(b); wait_done(q); is(q & 8'hB0, 8'h10, "status, payload");
    wr(STAT, DROP); stat(8'h00, 8'hB0, "error dropped");
    ask(some(3), "ask"); b = frame(some(5)); b[5] ^= 8'h01; puts(b); wait_done(q);
    round_trip(3, 3, "a send clears the error");

    now = "bad length";
    for (int k = 0; k < 4; k++) begin
      case (k) 0: b = {8'hA5, 8'h00, 8'h00}; 1: b = {8'hA5, 8'h01, 8'h08}; 2: b = {8'hA5, 8'hFF, 8'hFF}; default: b = {8'hA5, 8'h02, 8'h10}; endcase
      // What follows looks like an event and an answer, and is neither.
      a = some(2); ask(some(2), "ask"); puts(b); stat(8'h10, 8'hB0, "at once"); puts({event_(1, 5), frame({8'h66})}); wait_done(q); is(q & 8'hB8, 8'h10, $sformatf("status %0d", k));
      round_trip(2, 5, "at once after it");
    end

    now = "no answer";
    ask(some(2), "ask"); t0 = clocks; wait_done(q); is(q & 8'hB0, 8'h10, "status");
    if (clocks - t0 < (ANSWER_TICKS - 1) * TICK - 600 || clocks - t0 > (ANSWER_TICKS + 1) * TICK)
      bad($sformatf("gave up after %0d clocks", clocks - t0));
    puts(frame(some(9))); stat(8'h10, 8'hB0, "a late answer"); round_trip(2, 2, "after no answer");
    // The answer that starts just in time is taken, however long it is.
    ask(some(2), "ask"); repeat ((ANSWER_TICKS - 4) * TICK) @(posedge clk); a = some(1500); puts(frame(a)); wait_done(q); read_answer(a, "just in time");

    now = "answer not asked for";
    a = some(5); ask(some(2), "ask"); puts(frame(a)); wait_done(q); rd(DATA, q); is(q, a[0], "first");
    puts(frame(some(30))); b = frame(some(30)); b[7] ^= 1; puts(b); stat(8'h80, 8'hB0, "still the first answer");
    for (int k = 1; k < 5; k++) begin rd(DATA, q); is(q, a[k], "kept"); end
    // One that comes while the request is still going out is for an earlier one.
    p = some(60); write_request(p); wr(STAT, SEND); puts(frame({8'h01})); stat(8'h20, 8'hB0, "early answer");
    expect_wire(frame(p), "early"); a = some(3); puts(frame(a)); wait_done(q); read_answer(a, "the real one");

    now = "events";
    apple_reset(); stat(8'h01, 8'hFF, "before");
    e = event_(8'd1, 8'd40); t0 = clocks; puts(e); t0 = clocks; stat(8'h49, 8'hFF, "one"); read_event(e, "one"); read_event(e, "the same again");
    wr(STAT, DROP); stat(8'h08, 8'h08, "$02 leaves events");
    rd(EVENT, q); rd(STAT, q); rd(EVENT, q); is(q, e[2], "second byte"); wr(STAT, DROP_EVENT); stat(8'h41, 8'hFF, "dropped"); wr(STAT, DROP_EVENT); stat(8'h41, 8'hFF, "dropped twice");
    do rd(STAT, q); while (q[6] && clocks - t0 < 1000000);
    if (clocks - t0 < (HERE_TICKS - 1) * TICK - 600 || clocks - t0 > (HERE_TICKS + 1) * TICK) bad($sformatf("gone after %0d clocks", clocks - t0));
    b = event_(2, 9); b[9] += 1; puts(b); stat(8'h01, 8'hFF, "bad sum"); b = event_(2, 9); b[4] ^= 8'h80; puts(b); stat(8'h01, 8'hFF, "bad byte");
    // Between frames, with no gap at all.
    ask(some(3), "ask"); a = some(20); puts({event_(1, 1), event_(0, 7), event_(2, 2), frame(a), event_(3, 3)}); wait_done(q); repeat (20) rd(STAT, q);
    read_answer(a, "among events");
    for (int k = 0; k < 3; k++) begin read_event(event_(8'(k + 1), 8'(k + 1)), "in order"); wr(STAT, DROP_EVENT); end
    stat(8'h00, 8'h08, "none left");
    for (int k = 0; k < 11; k++) puts(event_(8'(k + 1), 8'(k * 20)));
    for (int k = 0; k < 8; k++) begin
      read_event(event_(8'(k + 1), 8'(k * 20)), "the oldest 8"); wr(STAT, DROP_EVENT);
      if (k == 2) puts(event_(8'd99, 8'd7));
    end
    read_event(event_(8'd99, 8'd7), "after room was made"); wr(STAT, DROP_EVENT); stat(8'h00, 8'h08, "emptied");
    // A full queue still says the far end is there.
    puts(event_(0, 9)); stat(8'h40, 8'h48, "type 0 is not queued"); for (int k = 0; k < 8; k++) puts(event_(8'd4, 8'(k))); repeat (HERE_TICKS * TICK + 2 * TICK) @(posedge clk);
    stat(8'h08, 8'h48, "full and gone"); puts(event_(0, 50)); stat(8'h48, 8'h48, "full and here"); read_event(event_(4, 0), "unharmed");
    apple_reset(); stat(8'h01, 8'hFF, "events after reset");

    now = "$02 at every stage";
    write_request(some(5)); wr(STAT, DROP); p = some(2); ask(p, "half a request dropped");
    wr(STAT, DROP); stat(8'h01, 8'hFF, "while waiting"); puts(frame(some(3))); stat(8'h01, 8'hFF, "its answer"); round_trip(2, 3, "after it");
    ask(some(2), "ask"); puts(frame(some(3))); wait_done(q); wr(STAT, DROP); stat(8'h01, 8'hFF, "an answer dropped");
    // Mid-answer: the rest is passed over, though it holds a good event.
    ask(some(2), "ask"); b = frame({event_(1, 1), event_(1, 2), frame({8'h01, 8'h02}), some(30)});
    fork puts(b); begin repeat (3000) @(posedge clk); wr(STAT, DROP); stat(8'h01, 8'hFF, "mid-answer"); end join
    stat(8'h01, 8'hFF, "rest of the answer"); round_trip(4, 4, "after a dropped answer");
    // Mid-request: the frame keeps its length and its CRC is wrong, and the
    // next request follows it whole.
    for (int k = 0; k < 12; k++) begin
      p = some(6); b = frame(p); write_request(p); wr(STAT, SEND);
      repeat (k * 270) @(posedge clk);
      wr(STAT, DROP); p = some(3); write_request(p); wr(STAT, SEND); stat(8'h20, 8'hB0, "the next is under way");
      n = 0; while (got.size() < 11 + 8 && n < 12000) begin @(posedge clk); n++; end
      if (got.size() != 19) bad($sformatf("drop %0d: %0d bytes on the wire, not 19", k, got.size()));
      else begin
        for (int i = 0; i < 3; i++) if (got[i] !== b[i]) bad("the dropped request's header");
        r = got[1:8]; if (k < 8 && {got[10], got[9]} === crc16(r)) bad($sformatf("drop %0d: the dropped request has a good CRC", k));
        repeat (11) void'(got.pop_front());
      end
      expect_wire(frame(p), "the next"); a = some(3); puts(frame(a)); wait_done(q); read_answer(a, "the next one's");
    end

    now = "Apple reset";
    ask(some(2), "ask"); puts({frame(some(3)), event_(1, 1)}); wait_done(q); write_request(some(3)); apple_reset(); stat(8'h01, 8'hFF, "all dropped");
    rd(DATA, q); is(q, 0, "data"); wr(STAT, SEND); silent(3000, "request dropped");
    write_request(some(30)); wr(STAT, SEND); repeat (3000) @(posedge clk); apple_reset(); stat(8'h01, 8'hFF, "mid-request");
    write_request({8'h41, 8'h42}); wr(STAT, SEND); n = 0; while (got.size() < 35 + 7 && n < 20000) begin @(posedge clk); n++; end
    is(got.size(), 42, "bytes on the wire"); repeat (35) void'(got.pop_front()); expect_wire(frame({8'h41, 8'h42}), "after it");
    b = frame({some(6), event_(1, 1), frame({8'h01, 8'h02}), event_(1, 2), some(20)});
    fork puts(b); begin repeat (2000) @(posedge clk); apple_reset(); stat(8'h01, 8'hFF, "mid-answer"); end join
    stat(8'h01, 8'hFF, "rest of the answer"); round_trip(4, 4, "after it");
    fork puts(event_(1, 1)); begin repeat (1200) @(posedge clk); apple_reset(); end join
    stat(8'h00, 8'h08, "mid-event"); e = event_(2, 8); puts(e); read_event(e, "after it"); wr(STAT, DROP_EVENT);
    // In the middle of a read of the answer.
    ask(some(2), "ask"); puts(frame(some(3))); wait_done(q); fork rd(DATA, q); begin repeat (47) @(posedge clk); #1 sys_n = 0; end join
    repeat (5) @(posedge clk); #1 sys_n = 1; round_trip(1, 3, "mid-read");

    now = "a cut-off answer";
    // The rest never comes; a whole one that follows is taken.
    ask(some(2), "ask"); b = frame(some(40)); puts(b[0:19]); repeat (GAP + 100) @(posedge clk); stat(8'h20, 8'hB0, "still waiting");
    a = some(7); puts(frame(a)); wait_done(q); read_answer(a, "the second");

    now = "line faults";
    // Dips shorter than half a bit, while an answer is awaited.
    ask(some(2), "ask"); repeat (30) begin far_tx = 0; #(20 + $urandom % 180) far_tx = 1; #(600); end
    a = some(5); puts(frame(a)); wait_done(q); read_answer(a, "after dips");
    // A byte without its stop bit inside an answer.
    ask(some(2), "ask"); b = frame(some(6)); for (int i = 0; i < 6; i++) put(b[i], i != 5);
    stat(8'h10, 8'hB0, "no stop bit"); puts(b[6:$]); stat(8'h10, 8'hB0, "the rest of it");
    round_trip(2, 2, "after no stop bit");
    // The same, right up to the CRC: not an answer, whatever the bytes say.
    ask(some(2), "ask"); b = frame(some(6)); foreach (b[i]) put(b[i], i != b.size() - 1); wait_done(q); is(q & 8'hB0, 8'h10, "no last stop bit"); wr(STAT, DROP);
    // The line held low: one fault, then a clean start.
    far_tx = 0; #(20000); far_tx = 1; repeat (1100) @(posedge clk); e = event_(1, 77); puts(e); read_event(e, "after a break"); wr(STAT, DROP_EVENT);
    // However long it was low, one bit high is enough before the next byte.
    for (int k = 0; k < 10; k++) begin
      far_tx = 0; #((10.5 + k) * far_bit); far_tx = 1; #(1.5 * far_bit); e = event_(1, 8'(k)); puts(e); read_event(e, $sformatf("after a break of %0d", k)); wr(STAT, DROP_EVENT);
    end
    for (int k = 0; k < 40; k++) begin
      noise(200 + $urandom % 200); repeat (GAP + 400) @(posedge clk);
      rd(STAT, q); if (q & 8'hB0) bad("noise made an answer");
      apple_reset(); far_bit = 500.04 * (k[0] ? 1.02 : 0.98); round_trip(1 + $urandom % 30, 1 + $urandom % 30, "after noise");
      e = event_(1, 8'(k)); puts(e); read_event(e, "after noise");
    end
    far_bit = 500.04;
    // Noise on a waiting request: whatever it does, $02 and a new one work.
    for (int k = 0; k < 20; k++) begin
      ask(some(3), "ask"); noise(300); repeat (GAP + 400) @(posedge clk); wr(STAT, DROP); round_trip(5, 5, "asked again");
    end

    now = "at the end";
    silent(4000, "the wire"); if (far_framing != 0) bad($sformatf("%0d bytes without a stop bit from the card", far_framing));
    $display("%s errors=%0d reads=%0d clocks=%0d", errors == 0 ? "PASS" : "FAIL", errors, data_reads, clocks); $finish;
  end
  initial begin #2s; $display("FAIL: never finished (%s)", now); $finish; end
endmodule
