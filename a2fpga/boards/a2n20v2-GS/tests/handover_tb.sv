`timescale 1ns/1ps

// From the repository root, with video.hex and enhanced_text_font16.hex of
// hdl/video in the run directory:
// $ verilator --binary --timing -O3 -Wno-fatal -Wno-lint -Wno-style -Wno-MULTIDRIVEN \
//     --top-module handover_tb -Mdir /tmp/handover_tb \
//     hdl/bus/a2bus_if.sv hdl/memory/a2mem_if.sv hdl/memory/mem_port_if.sv \
//     hdl/sdram/sdram.sv hdl/sdram/sdram_ports.sv hdl/sdram/mem_port_cdc.sv \
//     hdl/video/iigs_capture.sv hdl/video/mirror_720p.sv \
//     hdl/video/enhanced_text_ring_row.sv hdl/video/enhanced_text_attributes.sv \
//     hdl/video/enhanced_text_cell_fill.sv hdl/video/a2fpga_register_file.sv \
//     hdl/video/a2fpga_control_valid.sv hdl/video/indexed_framebuffer_blitter.sv \
//     hdl/video/card_layers.sv hdl/video/living.sv hdl/video/sound_wires.sv hdl/video/card_pointer.sv \
//     hdl/video/indexed_framebuffer_720p.sv hdl/video/indexed_visible_select.sv \
//     boards/a2n20v2-GS/tests/sdram_model.sv boards/a2n20v2-GS/tests/handover_tb.sv
// cd hdl/video && /tmp/handover_tb/Vhandover_tb [+points=N] [+format=N]
//
// The console takes HDMI from the mirror and gives it back, at N points of a
// frame, in the text format or (1) 640x360 with its layers or (2) 1280x720: by $48, by an Apple reset, and by $48 with a cell fill under way.
// The modules are the card's own, with a copy of top.sv's console_on_r.  Each
// picture must be whole again, by a hash of its pixels, in the second frame.

module handover_tb;
  localparam int SHR = 'h18000;
  logic c108 = 0, c54 = 0, cpx = 0, rst_n = 0, sys_n = 0, en = 1;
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
  for (genvar i = 0; i < 8; i++) if (i == 0 || i == 7) begin : idle
    logic rq = 0, pend = 0; int gap = 0; logic [20:0] ad = 0;
    assign p[i].rd = rq, p[i].wr = 0, p[i].addr = ad, p[i].data = 0, p[i].byte_en = 4'hF, p[i].burst = 0, p[i].burst8 = 0;
    // The Ensoniq: a read in every 8 clocks of 7.16 MHz, a little over.
    if (i == 0) always @(posedge c54) begin
      rq <= 0; gap <= gap + 1;
      if (initc && !pend && gap > 52) begin rq <= 1; pend <= 1; ad <= 21'($urandom_range(0, 32767)); gap <= $urandom_range(0, 6); end
      if (p[i].ready) pend <= 0;
    end
  end

  a2bus_if a2(); a2mem_if am();
  logic [15:0] addr = 0; logic [7:0] data = 0; logic wr = 0, b0 = 0, strobe = 0, p1 = 0;
  assign a2.clk_logic = c54, a2.system_reset_n = sys_n, a2.device_reset_n = rst_n, a2.addr = addr, a2.data = data,
         a2.rw_n = !wr, a2.m2b0 = b0, a2.m2sel_n = !wr, a2.data_in_strobe = strobe, a2.phi1_posedge = p1, a2.phi0 = 1, a2.clk_pixel = c54;
  wire [7:0] dropped, late, r, g, b;
  iigs_capture cap(.a2bus_if(a2), .a2mem_if(am), .mem_if(p[5]), .dropped_o(dropped));
  logic [10:0] cx = 0; logic [9:0] cy = 0;
  always @(posedge cpx) if (cx == 1649) begin cx <= 0; cy <= cy == 749 ? 0 : cy + 1; end else cx <= cx + 1;
  mirror_720p dut(.clk(c54), .clk_pixel(cpx), .rst_n(rst_n), .enable_i(!console_on_r), .sharp_i(1'b0), .a2mem_if(am), .mem_if(p[4]),
    .hdmi_cx(cx), .hdmi_cy(cy), .r_o(r), .g_o(g), .b_o(b), .late_lines_o(late));

  // What the SHR page holds, and what it held: a write is on its way for a while.
  logic [7:0] tr [0:32767], old [0:32767]; longint when_ [0:32767]; longint now = 0;
  always @(posedge c54) now <= now + 1;
  task automatic bw(input [15:0] a, input [7:0] v, input bit bank, input int per);
    @(posedge c54); #0.1 addr = a; data = v; wr = 1; b0 = bank;
    repeat (20) @(posedge c54); #0.1 strobe = 1;
    if (bank && a >= 16'h2000 && a < 16'hA000) begin old[a - 16'h2000] = tr[a - 16'h2000]; tr[a - 16'h2000] = v; when_[a - 16'h2000] = now; end
    @(posedge c54); #0.1 strobe = 0; repeat (8) @(posedge c54); #0.1 p1 = 1; @(posedge c54); #0.1 p1 = 0;
    repeat (per - 31) @(posedge c54); #0.1 wr = 0;
  endtask

  int words = 0, wrong = 0, lines = 0, lt = 0, longest = 0; bit go = 0; logic [20:0] at = 0; int beat = 0; logic dprev = 0;
  always @(posedge c54) begin
    if (p[4].rd) begin at <= p[4].addr; beat <= 0; end
    if (p[4].ready) begin
      beat <= beat + 1;
      if (go && at >= SHR) begin
        automatic int w = (int'(at) - SHR + beat)*4; automatic bit ok = 1; words++;
        for (int k = 0; k < 4; k++)
          if (p[4].q[8*k +: 8] !== tr[w + k] && !(p[4].q[8*k +: 8] === old[w + k] && now - when_[w + k] < 400)) ok = 0;
        if (!ok) begin wrong++; if (wrong < 6) $display("word %0d is %h", w/4, p[4].q); end
      end
    end
    if (dut.ask_w) lt = 0; else lt++;
    if (go && dut.state_r != dut.IDLE && lt > longest) longest = lt;
    dprev <= dut.state_r == dut.DRAW; if (dprev && dut.state_r != dut.DRAW) lines++;
  end


  wire [7:0] ir,ig,ib,ido,idrop,clate; wire imode,ird,idle_w,vis; reg console_on_r;
  wire want_w = sys_n && imode;
  always @(posedge c54 or negedge rst_n) if (!rst_n) console_on_r <= 0; else if (want_w || idle_w) console_on_r <= want_w;
  indexed_framebuffer_720p con(.clk(c54), .clk_pixel(cpx), .rst_n(rst_n),
    .port_enable_i(console_on_r), .access_enable_i(1'b1), .a2bus_if(a2), .fb_write_port(p[6]), .fb_read_port(p[3]), .layer0_port(p[1]), .layer1_port(p[2]), .living_port(p[8]), .turn_i(1'b0), .turn_osc_i(5'd0), .turn_sound_i(18'sd0), .turn_last_i(1'b0), .hdmi_cx(cx), .hdmi_cy(cy),
    .r_o(ir), .g_o(ig), .b_o(ib), .mode_enable_o(imode), .data_o(ido), .rd_en_o(ird), .write_drops_o(idrop), .late_lines_o(clate), .ports_idle_o(idle_w), .direct_valid_i(1'b0), .direct_data_i(32'd0), .direct_take_o());
  indexed_visible_select sel(.clk_pixel_i(cpx), .system_reset_n_i(sys_n), .indexed_port_selected_i(console_on_r), .indexed_mode_i(imode), .indexed_visible_o(vis));
  wire [23:0] out = vis ? {ir,ig,ib} : {r,g,b};
  longint h = 0, done = 0; int colors = 0; logic [23:0] last = 0;
  always @(negedge cpx) begin
    // out is the pixel at cx+2
    if (cx == 1600 && cy == 749) begin h = 64'hcbf29ce484222325; colors = 0; end
    else if (cx == 1600 && cy == 720) done = h;
    else if ((cx >= 1648 ? (cy == 749 || cy < 719) : cy < 720) && (cx >= 1648 || cx < 1278)) begin h = (h ^ longint'(out)) * 64'h100000001b3; if (out != last) colors++; last = out; end
  end
  task automatic frames(input int n); repeat (n) @(posedge cpx iff (cy == 725 && cx == 0)); endtask
  task automatic ri(input [15:0] i); bw(16'hC0B7, i[7:0], 0, 53); bw(16'hC0BC, i[15:8], 0, 53); endtask
  int format = 0;
  task automatic consol(input bit fill);
    if (format == 1) begin                // 640x360, both tile layers, a page copy under way
      bw(16'hC0B0, 8'h88, 0, 53); ri(16'h0148); bw(16'hC0BD, 8'h0F, 0, 53); bw(16'hC0B6, 8'h80, 0, 53);
      for (int k = 0; k < 13; k++) bw(16'hC0B2, k == 4 ? 8'h80 : k == 5 ? 8'h02 : k == 6 ? 8'h68 : k == 7 ? 8'h01 : 8'h00, 0, 53);
      bw(16'hC0B6, 8'hF2, 0, 53); return; end
    ri(16'h010A); bw(16'hC0BD, format == 2 ? 9 : 8, 0, 53); bw(16'hC0B0, 8'h8F, 0, 53);
    if (format == 2) return;
    if (fill) begin
      for (int y = 0; y < 45; y++) begin ri(16'h0104); bw(16'hC0BD, 0, 0, 53); bw(16'hC0BD, 8'(y), 0, 53);
        for (int x = 0; x < 160; x++) begin bw(16'hC0BD, 8'(x*3+y), 0, 53); bw(16'hC0BD, 8'(x+16), 0, 53); bw(16'hC0BD, 8'(y+1), 0, 53); bw(16'hC0BD, 8'h05, 0, 53); end end
    end
  endtask
  int bad = 0, points; longint hm, hc;
  initial begin repeat (20) @(posedge c54); rst_n = 1; end
  initial begin
    if (!$value$plusargs("points=%d", points)) points = 24;
    void'($value$plusargs("format=%d", format));
    wait (initc); repeat (50) @(posedge c54); sys_n = 1; repeat (80000) @(posedge c54);
    for (int a = 'h400; a < 'h800; a++) bw(16'(a), 8'hA0 + 8'(a % 96), 0, 53);
    frames(3); hm = done; $display("mirror hash %h changes %0d", hm, colors);
    consol(1); frames(4); hc = done; $display("console hash %h changes %0d drops %0d", hc, colors, idrop);
    if (hm == hc) bad++;
    for (int k = 0; k < points; k++) begin
      @(posedge cpx iff (cy == 10'((k*750)/points + k%3) && cx == 11'((k*397) % 1650)));
      case (k % 3)
        0: bw(16'hC0B0, 8'h48, 0, 53);
        1: begin sys_n = 0; repeat (k*37 + 3) @(posedge c54); sys_n = 1; end
        2: begin // a cell fill and text writes under way when reset strikes
             ri(16'h0104); bw(16'hC0BD,0,0,53); bw(16'hC0BD,8'd44,0,53); ri(16'h010B); bw(16'hC0BD,8'd1,0,53); bw(16'hC0BD,0,0,53);
             bw(16'hC0B0, 8'h48, 0, 53); end
      endcase
      frames(1); frames(1); if (done !== hm) begin bad++; $display("point %0d kind %0d: mirror wrong, console_on %0d", k, k%3, console_on_r); end
      consol(k % 3 == 2); frames(3); if (done !== hc) begin bad++; $display("point %0d: console wrong", k); end
    end
    if (clate != 0) bad++; $display("%s late %0d %0d dropped %0d model %0d", bad ? "FAIL" : "PASS", late, clate, dropped, model.errors); $finish;
  end
endmodule
