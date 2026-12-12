`timescale 1ns/1ps

// From the repository root (Verilator; Icarus 13 cannot parse the
// renderer's interface ports):
// $ verilator --binary --timing -Wno-fatal -Wno-lint -Wno-style \
//     --top-module indexed_line_fetch_tb -Mdir /tmp/indexed_line_fetch_tb \
//     hdl/bus/a2bus_if.sv hdl/memory/mem_port_if.sv \
//     hdl/video/enhanced_text_map.sv hdl/video/enhanced_text_attributes.sv \
//     hdl/video/enhanced_text_cell_fill.sv hdl/video/a2fpga_register_file.sv \
//     hdl/video/a2fpga_control_valid.sv hdl/video/enhanced_text_e1_capture.sv \
//     hdl/video/indexed_framebuffer_blitter.sv \
//     hdl/video/indexed_framebuffer_720p.sv \
//     boards/a2n20v2-GS/tests/indexed_line_fetch_tb.sv
// $ /tmp/indexed_line_fetch_tb/Vindexed_line_fetch_tb
//
// The renderer's line fetch against a port model that answers 9 logic
// clocks after a request (the ~175 ns round trip through mem_port_cdc and
// the SDRAM) and returns 8-word reads as one word per clock.  Every word it
// returns is its own word address, so a fetched row must hold consecutive
// addresses starting at a multiple of 8.  It prints the logic clocks from
// a line fetch's start to its completion for the 640x360 indexed mode and
// the 160x45 text mode, and checks that an Apple Reset in the middle of a
// burst leaves no beat for the next line to take.
//
// Single-word fetch, before 8-word reads (measured with this bench):
//   indexed row (160 words): 1922 clocks; 160x45 text row (160 words): 1922.

module indexed_line_fetch_tb;

    logic clk = 1'b0;
    logic clk_pixel = 1'b0;
    logic rst_n = 1'b0;
    wire mode_enable;
    wire ports_idle;
    wire [7:0] data_out;
    wire read_enable;
    wire [7:0] write_drops;
    wire e1_text_capture_armed;
    wire [7:0] r, g, b;
    logic [10:0] hdmi_cx = 11'd0;
    logic [9:0] hdmi_cy = 10'd0;
    integer failures = 0;

    a2bus_if a2bus();
    mem_port_if #(.PORT_ADDR_WIDTH(21), .DATA_WIDTH(32), .DQM_WIDTH(4),
                  .PORT_OUTPUT_WIDTH(32)) write_port();
    mem_port_if #(.PORT_ADDR_WIDTH(21), .DATA_WIDTH(32), .DQM_WIDTH(4),
                  .PORT_OUTPUT_WIDTH(32)) read_port();

    always #9.26 clk = ~clk;          // 54 MHz
    always #6.73 clk_pixel = ~clk_pixel;  // 74.25 MHz
    assign a2bus.clk_logic = clk;
    assign a2bus.clk_pixel = clk_pixel;

    // A 1650 x 750 raster, 1280 x 720 active.
    always @(posedge clk_pixel) begin
        if (hdmi_cx == 11'd1649) begin
            hdmi_cx <= 0;
            hdmi_cy <= (hdmi_cy == 10'd749) ? 10'd0 : hdmi_cy + 10'd1;
        end else begin
            hdmi_cx <= hdmi_cx + 11'd1;
        end
    end

    indexed_framebuffer_720p dut (
        .clk(clk), .clk_pixel(clk_pixel), .rst_n(rst_n),
        .port_enable_i(mode_enable), .access_enable_i(1'b1),
        .a2bus_if(a2bus), .fb_write_port(write_port), .fb_read_port(read_port),
        .hdmi_cx(hdmi_cx), .hdmi_cy(hdmi_cy),
        .r_o(r), .g_o(g), .b_o(b), .mode_enable_o(mode_enable),
        .data_o(data_out), .rd_en_o(read_enable),
        .write_drops_o(write_drops),
        .e1_text_capture_armed_o(e1_text_capture_armed),
        .ports_idle_o(ports_idle)
    );

    task automatic check(input logic condition, input string message);
        if (condition !== 1'b1) begin
            $error("%s", message);
            failures = failures + 1;
        end
    endtask

    task automatic write_register(input logic [15:0] address,
                                  input logic [7:0] value);
        @(negedge clk);
        a2bus.phi0 = 1'b1;
        a2bus.m2sel_n = 1'b0;
        a2bus.rw_n = 1'b0;
        a2bus.addr = address;
        a2bus.data = value;
        a2bus.data_in_strobe = 1'b1;
        @(posedge clk);
        #1;
        @(negedge clk);
        a2bus.phi0 = 1'b0;
        a2bus.m2sel_n = 1'b1;
        a2bus.rw_n = 1'b1;
        a2bus.data_in_strobe = 1'b0;
    endtask

    // ------------------------------------------------------------ port model
    localparam int LATENCY = 9;
    int          pending_beats = 0;   // beats still owed to the renderer
    int          countdown = 0;
    logic [20:0] next_addr;
    logic        rd_prev = 1'b0;
    int          stray_beats = 0;     // beats delivered with no fetch waiting
    logic        last_burst8 = 1'b0;

    always @(posedge clk) begin
        read_port.ready <= 1'b0;
        rd_prev <= read_port.rd;
        if (read_port.rd && !rd_prev) begin
            check(pending_beats == 0, "read issued while beats were owed");
            next_addr <= read_port.addr;
            pending_beats <= read_port.burst8 ? 8 : 1;
            last_burst8 <= read_port.burst8;
            countdown <= LATENCY;
            read_port.available <= 1'b0;
        end else if (pending_beats > 0) begin
            if (countdown > 1) begin
                countdown <= countdown - 1;
            end else begin
                read_port.q <= {11'd0, next_addr};
                read_port.ready <= 1'b1;
                next_addr <= next_addr + 21'd1;
                pending_beats <= pending_beats - 1;
                if (pending_beats == 1) read_port.available <= 1'b1;
            end
        end
    end

    // A beat that arrives while the line fetch is not waiting for one.
    always @(posedge clk) begin
        if (read_port.ready && dut.fetch_state_r != 3'd3 &&
            dut.overlay_fetch_state_r != 3'd3 && !dut.blitter_read_inflight_w)
            stray_beats <= stray_beats + 1;
    end

    // ------------------------------------------------- one line's fetch time
    longint cyc = 0;
    always @(posedge clk) cyc <= cyc + 1;

    // Waits for the next line fetch to start and complete; returns its
    // clocks and checks the row it stored.
    task automatic time_one_line(output longint clocks, input string what);
        longint start;
        logic [8:0] line;
        logic bank;
        int words;
        @(posedge clk);
        while (dut.fetch_state_r != 3'd0) @(posedge clk);
        while (dut.fetch_state_r == 3'd0) @(posedge clk);
        start = cyc;
        line = dut.fetch_line_r;
        bank = dut.fetch_bank_r;
        while (dut.fetch_state_r != 3'd0) @(posedge clk);
        clocks = cyc - start;
        words = dut.active_words_per_row_w;
        check(line[0] ? dut.completed_odd_r == line : dut.completed_even_r == line,
              $sformatf("%s: line %0d did not complete", what, line));
        check(dut.line_buffer[{bank, 8'd0}][2:0] == 3'd0,
              $sformatf("%s: row starts at word %h, not a multiple of 8", what,
                        dut.line_buffer[{bank, 8'd0}]));
        for (int w = 1; w < words; w++)
            check(dut.line_buffer[{bank, w[7:0]}] == dut.line_buffer[{bank, 8'd0}] + w,
                  $sformatf("%s: word %0d is %h, want %h", what, w,
                            dut.line_buffer[{bank, w[7:0]}],
                            dut.line_buffer[{bank, 8'd0}] + w));
    endtask

    longint t_indexed, t_text, t_dummy;

    initial begin
        a2bus.system_reset_n = 1'b1;
        a2bus.phi0 = 1'b0; a2bus.phi0_posedge = 1'b0; a2bus.phi0_negedge = 1'b0;
        a2bus.phi1 = 1'b0; a2bus.phi1_posedge = 1'b0; a2bus.phi1_negedge = 1'b0;
        a2bus.clk_q3 = 1'b0; a2bus.clk_q3_posedge = 1'b0; a2bus.clk_q3_negedge = 1'b0;
        a2bus.clk_7M = 1'b0; a2bus.clk_7M_posedge = 1'b0; a2bus.clk_7M_negedge = 1'b0;
        a2bus.clk_14M_posedge = 1'b0;
        a2bus.rw_n = 1'b1; a2bus.addr = 16'd0; a2bus.m2sel_n = 1'b1;
        a2bus.m2b0 = 1'b0; a2bus.data = 8'd0; a2bus.data_in_strobe = 1'b0;
        a2bus.sw_gs = 1'b1; a2bus.extended_cycle = 1'b0;
        a2bus.control_inh_n = 1'b1; a2bus.control_irq_n = 1'b1;
        a2bus.control_rdy_n = 1'b1; a2bus.control_dma_n = 1'b1;
        a2bus.control_nmi_n = 1'b1; a2bus.control_reset_n = 1'b1;
        write_port.q = 32'd0; write_port.available = 1'b1; write_port.ready = 1'b0;
        read_port.q = 32'd0; read_port.available = 1'b1; read_port.ready = 1'b0;

        repeat (3) @(posedge clk);
        @(negedge clk);
        rst_n = 1'b1;
        repeat (10) @(posedge clk);

        // 640x360 indexed, page 0 shown.
        write_register(16'hc0b0, 8'h88);
        repeat (2) time_one_line(t_dummy, "indexed warm-up");
        time_one_line(t_indexed, "indexed");

        // 160x45 text: arm the extended format (register $010A = $08), then
        // select format 7, as FGX's driver does.
        write_register(16'hc0bc, 8'h01);
        write_register(16'hc0b7, 8'h0a);
        write_register(16'hc0bd, 8'h08);
        write_register(16'hc0b0, 8'h8f);
        repeat (2) time_one_line(t_dummy, "text warm-up");
        time_one_line(t_text, "text");

        // Apple Reset after the third beat of a burst, then the next line.
        write_register(16'hc0b0, 8'h88);
        // In a burst, after its third beat; a single-word read, while owed.
        while (!(dut.fetch_state_r == 3'd3 &&
                 (last_burst8 ? pending_beats == 5 : pending_beats == 1)))
            @(posedge clk);
        a2bus.system_reset_n = 1'b0;
        repeat (4) @(posedge clk);
        a2bus.system_reset_n = 1'b1;
        repeat (40) @(posedge clk);
        check(pending_beats == 0, "beats still owed long after the reset");
        write_register(16'hc0b0, 8'h88);
        repeat (2) time_one_line(t_dummy, "after reset");
        check(stray_beats == 0, $sformatf("%0d beats arrived with no fetch waiting", stray_beats));

        $display("line fetch: indexed %0d clocks, 160x45 text %0d clocks", t_indexed, t_text);
        if (failures == 0) $display("PASS: line fetch");
        else $display("FAIL: %0d failures", failures);
        $finish;
    end

    initial begin
        #200_000_000;
        $display("FAIL: timeout");
        $finish;
    end
endmodule
