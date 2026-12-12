`timescale 1ns/1ps

// From the repository root (video.hex is read from the run directory):
// $ verilator --binary --timing -O3 -Wno-fatal -Wno-lint -Wno-style -Wno-MULTIDRIVEN \
//     --top-module shr_scroll_tb -Mdir /tmp/shr_scroll_tb \
//     hdl/bus/a2bus_if.sv hdl/memory/a2mem_if.sv hdl/video/video_control_if.sv \
//     hdl/video/pixel_stream_if.sv hdl/memory/mem_port_if.sv hdl/memory/mem_if_mux.sv \
//     hdl/support/sdpram32.sv hdl/memory/apple_memory_sdram.sv hdl/sdram/sdram.sv \
//     hdl/sdram/sdram_ports.sv hdl/sdram/mem_port_cdc.sv hdl/video/framebuffer_aspect_map.sv \
//     hdl/video/sdram_framebuffer.sv hdl/video/vgc_gen.sv hdl/video/apple_video_gen.sv \
//     hdl/video/framebuffer_writer.sv boards/a2n20v2-GS/tests/sdram_model.sv \
//     boards/a2n20v2-GS/tests/shr_scroll_tb.sv
// /tmp/shr_scroll_tb/Vshr_scroll_tb
//
// A full-screen SHR scroll on the HDMI mirror: one E1 write per 1 MHz bus
// cycle through apple_memory_sdram, vgc_gen, the framebuffer and the SDRAM
// controller, with the DOC reading.  Checks every word the SHR reader takes
// against what the bus wrote, every fetched line against the pixels last
// drawn, and that a line's fetch fits in the 3,600 clocks it has.

module shr_scroll_tb;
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
  mem_port_if #(.PORT_ADDR_WIDTH(21),.DATA_WIDTH(32),.DQM_WIDTH(4),.PORT_OUTPUT_WIDTH(32)) raw();
  mem_if_mux mr(.switch(1'b0),.controller(raw),.client_0(leg_r),.client_1(idx_r));
  assign p[0].addr=raw.addr, p[0].data=raw.data, p[0].byte_en=raw.byte_en, p[0].wr=raw.wr, p[0].burst=raw.burst, p[0].burst8=raw.burst8;
  assign p[0].rd = raw.rd;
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
  for (genvar i=4;i<6;i++) begin: load
    assign p[i].rd = rq[i] && (i==4), p[i].wr = rq[i] && (i==3||i==5);
    assign p[i].addr=ad[i], p[i].data={11'd0,ad[i]}, p[i].byte_en=4'hF, p[i].burst=0;
    assign p[i].burst8=0;
    always @(posedge c54) begin rq[i]<=0; gap[i]<=gap[i]+1;
      if (initc && !pend[i] && p[i].available && gap[i]>PER[i]) begin rq[i]<=1; pend[i]<=1; ad[i]<=21'($urandom_range(0,32767)); gap[i]<=$urandom_range(0,PER[i]/8); end
      if (p[i].ready) begin pend[i]<=0; served[i]<=served[i]+1; end end
  end
  assign idx_r.burst8=1, idx_w.burst8=0;   // the indexed renderer's request idles high here: the mux must hide it

  int ac=0, al=0, fr=0; logic hs=0, vs=0; wire we; wire [17:0] d; logic rs=0;
  always @(posedge c54) begin hs<=0; vs<=0; if (initc && rs) begin
      if (ac==3436) begin ac<=0; if (al==261) begin al<=0; fr<=fr+1; end else al<=al+1; end else ac<=ac+1;
      if (ac==0) hs<=1; if (al==200 && ac==1) vs<=1; end end
  a2bus_if a2(); a2mem_if am(); video_control_if vc(); pixel_stream_if ps(), aps();
  assign vc.enable=0;
  assign a2.clk_logic=c54, a2.clk_pixel=c54, a2.system_reset_n=rs, a2.device_reset_n=rst_n;
  // bus: one write per 53 clocks when the script has one
  logic [15:0] ba_=0; logic [7:0] bd=0; logic bw=0, bm=0, bs=0, p1=0; assign a2.addr=ba_, a2.data=bd, a2.rw_n=!bw, a2.m2b0=bm, a2.m2sel_n=!bw, a2.data_in_strobe=bs, a2.phi1_posedge=p1;
  task automatic busw(input [15:0] a, input [7:0] v, input m, input int per); 
     @(posedge c54); #0.1 ba_=a; bd=v; bw=1; bm=m; repeat(20) @(posedge c54); #0.1 bs=1; if (m&&a>=16'h2000&&a<16'hA000) begin old[a-16'h2000]=tr[a-16'h2000]; tr[a-16'h2000]=v; wt[a-16'h2000]=now; end
     @(posedge c54); #0.1 bs=0; repeat(8) @(posedge c54); #0.1 p1=1; @(posedge c54); #0.1 p1=0; repeat(per-31) @(posedge c54); #0.1 bw=0; endtask
  logic [7:0] tr[0:32767], old[0:32767]; longint wt[0:32767]; longint now=0; always @(posedge c54) now<=now+1;
  wire [15:0] va; wire vb,vr,vrdy; wire [31:0] vd; wire ga,gb,gr,grdy; wire [12:0] gad; wire [31:0] gd; wire [7:0] drops, starv, miss;
  apple_memory_sdram #(.VGC_MEMORY(1),.VGC_DUAL_BANK(1),.VGC_IN_SDRAM(1)) mem(.a2bus_if(a2),.a2mem_if(am),.main_mem_if(p[3]),.video_mem_if(p[2]),
    .video_address_i(va),.video_bank_i(vb),.video_rd_i(vr),.video_data_o(vd),.video_ready_o(vrdy),.vgc_active_i(ga),.vgc_bank_i(gb),.vgc_main_linearize_i(1'b0),.vgc_write_page0_i(1'b0),.vgc_aperture_only_i(1'b0),.vgc_capture_disable_i(1'b0),.vgc_address_i(gad),.vgc_rd_i(gr),.vgc_data_o(gd),.vgc_ready_o(grdy),.wq_drops_o(drops),.aux_wr_cnt_o(),.m2b0_wr_cnt_o());
  apple_video_gen #(.VRAM_READ_LATENCY(16),.PIXEL_START_TICK(10)) avg(.clk_i(c54),.reset_n_i(rs && !am.SHRG_MODE),.a2mem_if(am),.video_control_if(vc),.sw_gs_i(1'b1),.pixel_stream(aps),.video_address_o(va),.video_bank_o(vb),.video_rd_o(vr),.video_data_i(vd),.video_ready_i(vrdy));
  assign aps.hsync=hs, aps.vsync=vs, aps.scanline=9'(al), aps.pixel_clk_en=ps.pixel_clk_en;
  vgc_gen vg(.clk_i(c54),.reset_n_i(rs),.display_mode_i(3'd0),.crop_start_page0_i(5'd0),.crop_start_page1_i(5'd0),.attribute_mode_i(1'b0),.a2mem_if(am),.video_control_if(vc),.pixel_stream(ps),
    .vgc_active_o(ga),.vgc_bank_o(gb),.vgc_address_o(gad),.vgc_rd_o(gr),.vgc_data_i(gd),.vgc_ready_i(grdy),.attribute_word_i(32'd0),.attribute_line_ready_i(1'b0),.attribute_palette_rgb_i(12'd0),.dbg_missed_hsync_o(miss),.dbg_starved_o(starv));
  framebuffer_writer #(.GAP_CYCLES(4)) fw(.clk_i(c54),.reset_n_i(rs),.pixel_stream(ps),.scanline_i(9'(al)),.hsync_i(hs),.vsync_i(vs),.fb_we_o(we),.fb_data_o(d),.fb_vsync_o(),.ssp_r_i(8'd0),.ssp_g_i(8'd0),.ssp_b_i(8'd0),.ssp_active_i(1'b0));
  // every word the SHR reader takes, against what the bus wrote
  logic [12:0] qa; logic pendr=0; int words=0, wrong=0, starved=0, missed=0, wrongs=0, gl=0, glmax=0; bit scroll=0; logic [7:0] spv=0, mpv=0;
  always @(posedge c54) begin
    if (gr) begin qa<=gad; pendr<=1; gl<=0; end else if (pendr) gl<=gl+1;
    if (starv>spv) starved+=int'(starv-spv); spv<=starv; if (miss>mpv) missed+=int'(miss-mpv); mpv<=miss;
    if (grdy) begin pendr<=0; if (gl>glmax) glmax=gl; if (go) begin automatic bit ok=1; words++;
      for (int k=0;k<4;k++) begin automatic int x=int'(qa)*4+k; if (gd[8*k+:8]!==tr[x] && !(gd[8*k+:8]===old[x] && now-wt[x]<400)) ok=0; end
      if (!ok) begin wrong++; if (scroll) wrongs++; if (wrong<9) $display("scroll=%0d line %0d: word %0d got %h want %h",scroll,al,qa,gd,{tr[qa*4+3],tr[qa*4+2],tr[qa*4+1],tr[qa*4]}); end end end
  end
  // the mirror's line fetch, against the pixels last written to the frame
  logic [17:0] px[0:255][0:639], pxo[0:255][0:639]; int wx=0, wy=0; bit pend_f=0;
  always @(posedge c54) begin if (vs) pend_f<=1;
    if (we) begin if (pend_f) begin pend_f<=0; pxo[0][0]=px[0][0]; px[0][0]=d; wx<=1; wy<=0; end else begin pxo[wy][wx]=px[wy][wx]; px[wy][wx]=d; if (wx==639) begin wx<=0; wy<=wy+1; end else wx<=wx+1; end end end
  function automatic [17:0] q(input [17:0] c); return {c[17:13],c[17],c[11:6],c[5:1],c[5]}; endfunction
  int L[2], B[2], lateN[2], nr[2], mxf[2], fl=0, hw[2], ovr[2]; logic [8:0] ln; logic bk; int chk=-1; logic [7:0] lp=0,np=0,op=0;
  initial for (int k=0;k<2;k++) begin L[k]=0;B[k]=0;lateN[k]=0;nr[k]=0;mxf[k]=0;hw[k]=0;ovr[k]=0; end
  always @(posedge c54) if (go) begin
    if (late>lp) lateN[scroll]+=int'(late-lp); lp<=late; if (nrdy>np) nr[scroll]+=int'(nrdy-np); np<=nrdy; if (ovf>op) ovr[scroll]+=int'(ovf-op); op<=ovf;
    if (int'(fb.fifo_count_w)>hw[scroll]) hw[scroll]=int'(fb.fifo_count_w);
    if (fb.fetch_state_r==fb.FETCH_IDLE) fl=0; else begin fl++; if (fl>mxf[scroll]) mxf[scroll]=fl; end
    if (fb.fetch_done_pulse_w) begin chk<=70; ln<=fb.last_fetched_line_r; bk<=fb.fetch_bank_r; end else if (chk>0) chk<=chk-1;
    else if (chk==0) begin automatic int e=0; chk<=-1; L[scroll]++;
      for (int x=0;x<640;x++) if (fb.line_buf[{bk,10'(x)}]!==q(px[ln][x]) && fb.line_buf[{bk,10'(x)}]!==q(pxo[ln][x])) e++; if (e>0) B[scroll]++; end end
  bit go=0; int per; initial if (!$value$plusargs("per=%d",per)) per=53;
  initial begin for (int k=0;k<32768;k++) begin tr[k]=0; old[k]=0; wt[k]=0; end
    wait(initc); repeat(50) @(posedge c54); rs=1; busw(16'hC029,8'h80,1,60); repeat(20000) @(posedge c54);
    for (int a=0;a<32768;a++) busw(16'h2000+16'(a), a<32000 ? 8'((a*73+(a>>7)*19)^(a>>3)) : a<32200 ? 8'h80 : 8'(a*5), 1, 53);
    repeat(2000) @(posedge c54); go=1; repeat(900000) @(posedge c54); $display("still picture: words %0d wrong %0d",words,wrong);
    repeat(2) begin scroll=1; for (int a=0;a<30720;a++) busw(16'h2000+16'(a), tr[a+1280], 1, per); scroll=0; repeat(900000) @(posedge c54); end
    for (int k=0;k<2;k++) $display("%s: lines fetched %0d, wrong %0d, started late %0d, shown before ready %0d, longest fetch %0d of 3600 clk, write FIFO peak %0d/256, dropped %0d", k?"scrolling":"still    ",L[k],B[k],lateN[k],nr[k],mxf[k],hw[k],ovr[k]);
    $display("%s words=%0d wrong=%0d (scrolling %0d) starved=%0d missed lines=%0d slowest read=%0d clk, writes dropped=%0d model errors=%0d", (wrong!=0||B[0]!=0||B[1]!=0||mxf[1]>3600||drops!=0||model.errors!=0)?"FAIL":"PASS",words,wrong,wrongs,starved,missed,glmax,drops,model.errors); $finish; end
  // HDMI raster 1650x750
  logic [10:0] cx=0; logic [9:0] cy=0;
  always @(posedge cpx) if (cx==1649) begin cx<=0; cy<= cy==749?0:cy+1; end else cx<=cx+1;
  wire [7:0] r,g,b,perr,late,nrdy,ovf;
  sdram_framebuffer #(.HDMI_WIDTH(1280),.HDMI_HEIGHT(720),.H_SCALE(2),.GS_ASPECT_4_3(1)) fb(.clk(c54),.clk_pixel(cpx),.rst_n(rst_n),.port_enable_i(1'b1),
    .fb_vsync(vs),.fb_we(we),.fb_data(d),.fb_width(11'd640),.fb_height(10'd200),.fb_write_port(leg_w),.fb_read_port(leg_r),
    .hdmi_cx(cx),.hdmi_cy(cy),.r_o(r),.g_o(g),.b_o(b),.border_color(18'd0),.scanline_en(1'b0),.sleep_i(1'b0),
    .dbg_ready_phase_err_o(perr),.dbg_late_line_o(late),.dbg_line_not_ready_o(nrdy),.dbg_fifo_overflow_o(ovf));
  initial begin repeat(20) @(posedge c54); rst_n=1; end
endmodule
