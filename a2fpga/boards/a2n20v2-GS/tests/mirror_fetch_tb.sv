`timescale 1ns/1ps

// From the repository root:
// $ verilator --binary --timing -O3 -Wno-fatal -Wno-lint -Wno-style --top-module mirror_fetch_tb \
//     -Mdir /tmp/mirror_fetch_tb hdl/memory/mem_port_if.sv hdl/memory/mem_if_mux.sv \
//     hdl/sdram/sdram.sv hdl/sdram/sdram_ports.sv hdl/sdram/mem_port_cdc.sv \
//     hdl/video/framebuffer_aspect_map.sv hdl/video/sdram_framebuffer.sv \
//     boards/a2n20v2-GS/tests/sdram_model.sv boards/a2n20v2-GS/tests/mirror_fetch_tb.sv
// /tmp/mirror_fetch_tb/Vmirror_fetch_tb +skew=2 +dv=9
//
// The HDMI mirror's framebuffer through its mux, the clock crossings, the
// SDRAM controller and a chip model, with the other four ports busy.  Every
// pixel of every fetched line is compared.  +skew is the 54 MHz clock's lag
// behind the 108 MHz clock and +dv the read strobe's late arrival, both in ns:
// a strobe sampled before it settles starts a read nobody asked for and the
// rest of the burst lands 4 pixels to the right.  A line that cannot be
// fetched in time fails too, so this also guards the mirror's bandwidth, and
// so does any command the chip model finds too early.

module mirror_fetch_tb;
  logic c108=0, c54=0, cpx=0, rst_n=0;
  always #4.63 c108=~c108;
  real sk; initial if (!$value$plusargs("skew=%f",sk)) sk=0.0;
  logic half=0; always @(posedge c108) begin half<=~half; c54 <= #(sk) ~half; end
  always #6.734 cpx=~cpx;
  mem_port_if #(.PORT_ADDR_WIDTH(21),.DATA_WIDTH(32),.DQM_WIDTH(4),.PORT_OUTPUT_WIDTH(32)) p[5:0](), s[5:0](), leg_r(), leg_w(), idx_r(), idx_w();
  wire [31:0] dq; wire [10:0] sa; wire [3:0] dqm; wire [1:0] ba; wire ncs,nwe,nras,ncas,cke,sclk,initc;
  sdram_ports #(.CLOCK_SPEED_MHZ(108),.NUM_PORTS(6),.PORT_ADDR_WIDTH(21),.PORT_OUTPUT_WIDTH(32),
   .PORT_BASE_ADDR('{21'h180000,21'h180000,21'h0,21'h0,21'h10000,21'h10000}),.CAS_LATENCY(2),
   .SETTING_REFRESH_TIMER_NANO_SEC(15000),.SETTING_T_WR_MIN_WRITE_AUTO_PRECHARGE_RECOVERY_NANO_SEC(16),
   .SETTING_USE_FAST_INPUT_REGISTER(1),.BURST_LENGTH(2),.READ_BURST_LENGTH(8),.PORT_BURST_LENGTH(1),
   .DATA_WIDTH(32),.ROW_WIDTH(11),.COL_WIDTH(8),.PRECHARGE_BIT(10),.DQM_WIDTH(4)) sp(
   .clk(c108),.sdram_clk(c108),.reset(!rst_n),.init_complete(initc),.ports(s),
   .SDRAM_DQ(dq),.SDRAM_A(sa),.SDRAM_DQM(dqm),.SDRAM_BA(ba),.SDRAM_nCS(ncs),.SDRAM_nWE(nwe),.SDRAM_nRAS(nras),.SDRAM_nCAS(ncas),.SDRAM_CKE(cke),.SDRAM_CLK(sclk));
  sdram_model #(.ROWS(2048), .REPORT(0)) model(.clk(c108),.cke(cke),.ncs(ncs),.nras(nras),.ncas(ncas),.nwe(nwe),.ba(ba),.a(sa),.dqm(dqm),.dq(dq));
  for (genvar i=0;i<6;i++) begin: cdc
    mem_port_cdc #(.PORT_ADDR_WIDTH(21),.DATA_WIDTH(32),.DQM_WIDTH(4),.PORT_OUTPUT_WIDTH(32)) u(.clk_client(c54),.clk_sdram(c108),.rst_n(rst_n),.client(p[i]),.sdram(s[i]));
  end
  // The read request as routed: 'available' reaches the strobe dv ns after the
  // fetch state does, so the strobe can be high for part of a cycle in which
  // the fetcher does not issue.
  real dv; initial if (!$value$plusargs("dv=%f",dv)) dv=0.0;
  logic av_late=0; always @(leg_r.available) av_late <= #(dv) leg_r.available;
  mem_port_if #(.PORT_ADDR_WIDTH(21),.DATA_WIDTH(32),.DQM_WIDTH(4),.PORT_OUTPUT_WIDTH(32)) raw();
  mem_if_mux mr(.switch(1'b0),.controller(raw),.client_0(leg_r),.client_1(idx_r));
  assign p[0].addr=raw.addr, p[0].data=raw.data, p[0].byte_en=raw.byte_en, p[0].wr=raw.wr, p[0].burst=raw.burst, p[0].burst8=raw.burst8;
  assign p[0].rd = (fb.fetch_state_r==fb.FETCH_READ) && !fb.fifo_busy_w && fb.rd_fifo_room_w && av_late;
  assign raw.q=p[0].q, raw.available=p[0].available, raw.ready=p[0].ready;
  mem_if_mux mw(.switch(1'b0),.controller(p[1]),.client_0(leg_w),.client_1(idx_w));
  assign idx_r.rd=0, idx_r.wr=0, idx_r.addr=0, idx_r.data=0, idx_r.byte_en=0, idx_r.burst=1;
  assign idx_w.rd=0, idx_w.wr=0, idx_w.addr=0, idx_w.data=0, idx_w.byte_en=0, idx_w.burst=0;
  // other ports: each raises rd/wr for one client clock, then waits for ready
  int gap[6]; logic [5:0] rq=0, pend=0; logic [20:0] ad[6]; int served[6];
  // Clocks between requests, a little busier than the machine can be: video
  // reads (an SHR line is 40 words in 63.5 us), writes (the slot bus is 1 MHz,
  // for shadow and sound RAM together, so port 5 gets none), sound reads (one
  // per 8 clocks of 7.16 MHz).
  int PER[6]='{0,0,85,50,52,1000000};
  for (genvar i=2;i<6;i++) begin: load
    assign p[i].rd = rq[i] && (i==2||i==4), p[i].wr = rq[i] && (i==3||i==5);
    assign p[i].addr=ad[i], p[i].data={11'd0,ad[i]}, p[i].byte_en=4'hF, p[i].burst=0;
    assign p[i].burst8=0;
    always @(posedge c54) begin rq[i]<=0; gap[i]<=gap[i]+1;
      if (initc && !pend[i] && p[i].available && gap[i]>PER[i]) begin rq[i]<=1; pend[i]<=1; ad[i]<=21'($urandom_range(0,60000)); gap[i]<=$urandom_range(0,PER[i]/8); end
      if (p[i].ready) begin pend[i]<=0; served[i]<=served[i]+1; end end
  end
  assign idx_r.burst8=1, idx_w.burst8=0;   // the indexed renderer's request idles high here: the mux must hide it
  // Apple-timed pixels: 262 lines, 3432 clocks, one pixel every 4 clocks
  int ac=0, al=0, fr=0; logic we=0, vs=0; logic [17:0] d=0;
  function automatic [15:0] pat(input int x,input int y); return 16'(x*37 + y*1031 + 16'h1234); endfunction
  function automatic [17:0] to666(input [15:0] c); return {c[15:11],c[15],c[10:5],c[4:0],c[4]}; endfunction
  always @(posedge c54) begin we<=0; vs<=0;
    if (initc) begin
      if (ac==3436) begin ac<=0; if (al==261) begin al<=0; fr<=fr+1; end else al<=al+1; end else ac<=ac+1;
      if (al==200 && ac==0) vs<=1;
      if (al<192 && ac>=300 && ac<300+2240 && (ac%4)==0) begin we<=1; d<=to666(pat((ac-300)/4, al)); end
    end end
  // HDMI raster 1650x750
  logic [10:0] cx=0; logic [9:0] cy=0;
  always @(posedge cpx) if (cx==1649) begin cx<=0; cy<= cy==749?0:cy+1; end else cx<=cx+1;
  wire [7:0] r,g,b,perr,late,nrdy,ovf;
  sdram_framebuffer #(.HDMI_WIDTH(1280),.HDMI_HEIGHT(720),.H_SCALE(2),.GS_ASPECT_4_3(1)) fb(.clk(c54),.clk_pixel(cpx),.rst_n(rst_n),.port_enable_i(1'b1),
    .fb_vsync(vs),.fb_we(we),.fb_data(d),.fb_width(11'd560),.fb_height(10'd192),.fb_write_port(leg_w),.fb_read_port(leg_r),
    .hdmi_cx(cx),.hdmi_cy(cy),.r_o(r),.g_o(g),.b_o(b),.border_color(18'd0),.scanline_en(1'b0),.sleep_i(1'b0),
    .dbg_ready_phase_err_o(perr),.dbg_late_line_o(late),.dbg_line_not_ready_o(nrdy),.dbg_fifo_overflow_o(ovf));
  int lines=0, bad=0, stray=0, beats=0, maxlat=0, lat=0;
  logic [8:0] ln; logic bk; int chk=-1;
  always @(posedge c54) begin
    if (leg_r.ready) begin beats++; if (fb.fetch_state_r!=fb.FETCH_WAIT) stray++; end
    if (fb.fetch_state_r==fb.FETCH_IDLE) lat=0; else begin lat++; if(lat>maxlat) maxlat=lat; end
    if (fb.fetch_done_pulse_w) begin chk<=40; ln<=fb.last_fetched_line_r; bk<=fb.fetch_bank_r; end
    else if (chk>0) chk<=chk-1;
    else if (chk==0) begin chk<=-1;
      if (fr>=2) begin automatic int e=0, f=-1; lines++;
        for (int x=0;x<560;x++) if (fb.line_buf[{bk,10'(x)}]!==to666(pat(x,int'(ln)))) begin e++; if(f<0) f=x; end
        if (e>0) begin bad++; if (bad<6) $display("line %0d: %0d wrong pixels from x=%0d, got %h want %h",ln,e,f,fb.line_buf[{bk,10'(f)}],to666(pat(f,int'(ln)))); end end
    end end
  initial begin repeat(20) @(posedge c54); rst_n=1; wait(fr==5);
    $display("%s lines=%0d bad=%0d stray=%0d overflow=%0d late=%0d notready=%0d longest fetch=%0d clk model errors=%0d | other ports served %0d %0d %0d %0d", bad||stray||model.errors!=0?"FAIL":"PASS",lines,bad,stray,ovf,late,nrdy,maxlat,model.errors,served[2],served[3],served[4],served[5]); $finish; end
endmodule
