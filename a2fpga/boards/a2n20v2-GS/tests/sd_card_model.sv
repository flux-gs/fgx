`timescale 1ns/1ps
// An SD card in SPI mode, as far as sd_card.sv and a driver's start need it: strict
// about CRCs, about the order of things and about being spoken to while busy.  It puts
// a bit out 14 ns after the falling edge, the latest the specification allows.

module sd_card_model #(parameter int SECTORS = 4096) (
  input logic clk, input logic cs_n, input logic mosi, output logic miso);
  typedef logic [7:0] byte_t;
  byte_t mem [0:SECTORS*512-1];
  int errors = 0, commands = 0, reads_opened = 0, writes_opened = 0, sectors_read = 0, sectors_written = 0;
  bit idle = 1, app = 0, crc_on = 0, high_capacity = 1;
  int read_delay = 20, busy_bytes = 30;         // in bytes
  int spoil_read = 0;                           // the n'th sector from now has a bad CRC
  bit refuse_write = 0, dead = 0, stuck = 0;
  string last = "";

  function automatic void bad(string s); errors++; if (errors < 20) $display("  card model: %s (after %s)", s, last); endfunction
  function automatic logic [6:0] crc7(logic [6:0] c, byte_t d);
    for (int k = 7; k >= 0; k--) c = {c[5:0], 1'b0} ^ ((c[6] ^ d[k]) ? 7'h09 : 7'h00); return c; endfunction
  function automatic logic [15:0] crc16(logic [15:0] c, byte_t d);
    for (int k = 7; k >= 0; k--) c = {c[14:0], 1'b0} ^ ((c[15] ^ d[k]) ? 16'h1021 : 16'h0000); return c; endfunction

  byte_t out [$];                               // what is to go out, from the next byte on
  byte_t in, sh = 8'hFF; int bits = 0;
  logic so = 1;
  assign #14 miso = (cs_n || dead) ? 1'b1 : so;

  byte_t cmd [0:5]; int cn = 0;
  enum { CMDS, WTOKEN, WDATA } mode = CMDS;
  bit reading = 0; int rlba, wlba, wn; logic [15:0] wcrc; byte_t wbuf [0:513];
  int busy = 0;

  function automatic void sector(int lba);
    logic [15:0] c = 0;
    repeat (read_delay == 0 ? 0 : $urandom_range(1, read_delay)) out.push_back(8'hFF);
    if (lba >= SECTORS) begin out.push_back(8'h08); reading = 0; return; end
    out.push_back(8'hFE);
    for (int k = 0; k < 512; k++) begin out.push_back(mem[lba*512+k]); c = crc16(c, mem[lba*512+k]); end
    if (spoil_read > 0) begin spoil_read--; if (spoil_read == 0) c ^= 16'h0100; end
    out.push_back(c[15:8]); out.push_back(c[7:0]); sectors_read++;
  endfunction

  function automatic void command();
    logic [6:0] c = 0; int n = cmd[0][5:0]; logic [31:0] arg = {cmd[1], cmd[2], cmd[3], cmd[4]}; bit was_app = app;
    byte_t r1 = {7'd0, idle};
    for (int k = 0; k < 5; k++) c = crc7(c, cmd[k]);
    last = $sformatf("%sCMD%0d(%h)", app ? "A" : "", n, arg); commands++; app = 0;
    if ((crc_on || n == 0 || n == 8) && {c, 1'b1} != cmd[5]) begin bad("a command with a wrong CRC"); out.push_back(8'h08); return; end
    if (reading && n != 12) bad("a command in the middle of reading");
    if (n == 12) begin out = {}; end
    out.push_back(8'hFF); if (n == 12) out.push_back(8'hFF);
    repeat ($urandom_range(0, 5)) out.push_back(8'hFF);
    case (n)
      0: begin idle = 1; crc_on = 0; out.push_back(8'h01); end
      8: begin out.push_back(r1); out.push_back(0); out.push_back(0); out.push_back(1); out.push_back(arg[7:0]); end
      55: begin app = 1; out.push_back(r1); end
      41: if (was_app) begin out.push_back(idle && $urandom_range(0, 2) != 0 ? 8'h01 : 8'h00); if (out[$] == 0) idle = 0; end else out.push_back(r1 | 4);
      58: begin out.push_back(r1); out.push_back({!idle, high_capacity, 6'd0}); out.push_back(8'hFF); out.push_back(8'h80); out.push_back(0); end
      59: begin crc_on = arg[0]; out.push_back(r1); end
      12: begin if (!reading) out.push_back(r1 | 4); else begin out.push_back(r1); repeat ($urandom_range(0, 20)) out.push_back(0); end reading = 0; end
      18: if (idle || arg >= SECTORS) out.push_back(r1 | 8'h40); else begin out.push_back(r1); reading = 1; rlba = arg; reads_opened++; sector(rlba); end
      25: if (idle || arg >= SECTORS) out.push_back(r1 | 8'h40); else begin out.push_back(r1); mode = WTOKEN; wlba = arg; writes_opened++; end
      default: begin bad("a command not known here"); out.push_back(r1 | 4); end
    endcase
  endfunction

  function automatic void take(byte_t d);
    case (mode)
      CMDS: if (cn != 0 || d[7:6] == 2'b01) begin
          if (busy > 0) bad("a command while it is busy");
          cmd[cn] = d; cn++; if (cn == 6) begin cn = 0; command(); end
        end else if (d != 8'hFF) bad($sformatf("a byte %h that begins nothing", d));
      WTOKEN: if (d == 8'hFC) begin if (busy > 0) bad("data while it is busy"); mode = WDATA; wn = 0; wcrc = 0; end
        else if (d == 8'hFD) begin if (busy > 0) bad("a stop while it is busy"); mode = CMDS; out.push_back(8'hFF); busy = $urandom_range(1, busy_bytes); end
        else if (d[7:6] == 2'b01) begin mode = CMDS; cmd[0] = d; cn = 1; reading = 0; end
        else if (d != 8'hFF) bad($sformatf("a byte %h where a token should be", d));
      WDATA: begin
          wbuf[wn] = d; wn++;
          if (wn <= 512) wcrc = crc16(wcrc, d);
          if (wn == 514) begin
            mode = WTOKEN;
            if ({wbuf[512], wbuf[513]} != wcrc) begin bad("data with a wrong CRC"); out.push_back(8'hEB); end
            else if (refuse_write) out.push_back(8'hED);
            else begin for (int k = 0; k < 512; k++) mem[wlba*512+k] = wbuf[k]; wlba++; sectors_written++; out.push_back(8'hE5); busy = $urandom_range(1, busy_bytes); end
          end
        end
    endcase
  endfunction

  always @(posedge clk) if (!cs_n) begin
    in = {in[6:0], mosi}; bits++;
    if (bits == 8) begin bits = 0; take(in); end
  end
  always @(negedge clk) if (!cs_n) begin
    if (bits == 0) begin
      if (out.size() != 0) sh = out.pop_front();
      else if (stuck && busy > 0) sh = 8'h00;
      else if (busy > 0) begin busy--; sh = 8'h00; end
      else if (reading) begin rlba++; sector(rlba); sh = out.pop_front(); end
      else sh = 8'hFF;
    end else sh = {sh[6:0], 1'b1};
    so = sh[7];
  end
  always @(posedge cs_n) begin
    if (bits != 0) bad("let go in the middle of a byte");
    if (reading || mode != CMDS) bad("let go in the middle of a stream");
    bits = 0; cn = 0;
  end
  initial for (int k = 0; k < SECTORS*512; k++) mem[k] = byte_t'((k * 7) ^ (k >> 9) ^ (k >> 5));
endmodule
