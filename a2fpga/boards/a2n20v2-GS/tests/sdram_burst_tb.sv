`timescale 1ns / 1ps

// From the repository root:
// iverilog -g2012 -s sdram_burst_tb -o /tmp/sdram_burst_tb.out \
//     hdl/sdram/sdram.sv \
//     boards/a2n20v2-GS/tests/sdram_model.sv \
//     boards/a2n20v2-GS/tests/sdram_burst_tb.sv
// vvp /tmp/sdram_burst_tb.out
//
// Drives hdl/sdram/sdram.sv (two ports, the GS build's timing parameters)
// against sdram_model, checks every word read back, and writes each command
// the controller issues to /tmp/sdram_cmd_trace.txt as
// "cycle CMD bank row-or-column a10".  The first part of the script is the
// controller's baseline: its trace is kept in tests/golden/.  The commands
// and their order must not change; their cycles may.

module sdram_burst_tb;
    localparam int NP = 2;

    logic clk = 1'b0;
    logic reset = 1'b1;
    always #4.63 clk = ~clk;  // 108 MHz

    logic [20:0] port_addr   [NP-1:0];
    logic [31:0] port_data   [NP-1:0];
    logic [3:0]  port_byte_en[NP-1:0];
    wire  [31:0] port_q      [NP-1:0];
    logic        port_wr     [NP-1:0];
    logic        port_rd     [NP-1:0];
    logic        port_burst  [NP-1:0];
    logic        port_burst8 [NP-1:0];
    wire         port_available[NP-1:0];
    wire         port_ready  [NP-1:0];

    wire [31:0] dq;
    wire [10:0] sa;
    wire [3:0]  dqm;
    wire [1:0]  ba;
    wire ncs, nwe, nras, ncas, cke, sclk;
    wire init_complete;

    sdram #(
        .CLOCK_SPEED_MHZ(108),
        .NUM_PORTS(NP),
        .PORT_ADDR_WIDTH(21),
        .PORT_OUTPUT_WIDTH(32),
        .CAS_LATENCY(2),
        .SETTING_REFRESH_TIMER_NANO_SEC(15000),
        .SETTING_T_WR_MIN_WRITE_AUTO_PRECHARGE_RECOVERY_NANO_SEC(16),
        .SETTING_USE_FAST_INPUT_REGISTER(1),
        .BURST_LENGTH(2),
        .READ_BURST_LENGTH(8),
        .PORT_BURST_LENGTH(1),
        .DATA_WIDTH(32),
        .ROW_WIDTH(11),
        .COL_WIDTH(8),
        .PRECHARGE_BIT(10),
        .DQM_WIDTH(4)
    ) dut (
        .clk(clk), .sdram_clk(clk), .reset(reset),
        .init_complete(init_complete),
        .port_addr(port_addr), .port_data(port_data),
        .port_byte_en(port_byte_en), .port_q(port_q),
        .port_wr(port_wr), .port_rd(port_rd), .port_burst(port_burst),
        .port_burst8(port_burst8),
        .port_available(port_available), .port_ready(port_ready),
        .SDRAM_DQ(dq), .SDRAM_A(sa), .SDRAM_DQM(dqm), .SDRAM_BA(ba),
        .SDRAM_nCS(ncs), .SDRAM_nWE(nwe), .SDRAM_nRAS(nras),
        .SDRAM_nCAS(ncas), .SDRAM_CKE(cke), .SDRAM_CLK(sclk)
    );

    sdram_model model (
        .clk(clk), .cke(cke), .ncs(ncs), .nras(nras), .ncas(ncas),
        .nwe(nwe), .ba(ba), .a(sa), .dqm(dqm), .dq(dq)
    );

    // The controller's pins drive from a whole clock before a write's command on,
    // and never while the SDRAM's do.
    int  drive_errors = 0, writes_seen = 0;
    logic drove = 1'b0;
    always @(posedge clk) begin
        if (init_complete && !ncs && nras && !ncas && !nwe) begin
            writes_seen++;
            if (!drove) begin drive_errors++; $display("FAIL: DQ was not driven a clock before a write"); end
        end
        drove <= dut.dq_output;
    end
    always @(negedge clk) if (dut.dq_output && model.driving) begin
        drive_errors++; $display("FAIL: both ends drive DQ");
    end

    // ---------------------------------------------------------------- trace
    integer trace_fd;
    int chain_left = 0;
    longint chain_cycle = 0;
    logic [7:0] chain_col = 0;
    logic [1:0] chain_bank = 0;
    int long_reads = 0;
    longint cycle = 0;
    int errors = 0;
    always @(posedge clk) begin
        cycle <= cycle + 1;
        if (!reset && cke && !ncs) begin
            case ({nras, ncas, nwe})
                3'b011: $fdisplay(trace_fd, "%0d ACT %0d %0d -", cycle, ba, sa);
                3'b101: $fdisplay(trace_fd, "%0d RD %0d %0d %0d", cycle, ba, sa[7:0], sa[10]);
                3'b100: $fdisplay(trace_fd, "%0d WR %0d %0d %0d", cycle, ba, sa[7:0], sa[10]);
                3'b010: $fdisplay(trace_fd, "%0d PRE %0d - %0d", cycle, ba, sa[10]);
                3'b110: $fdisplay(trace_fd, "%0d BST - - -", cycle);
                3'b001: $fdisplay(trace_fd, "%0d REF - - -", cycle);
                3'b000: $fdisplay(trace_fd, "%0d MRS - %0d -", cycle, sa);
                default: ;
            endcase
        end
        // An 8-word read is four READs to columns c, c+2, c+4, c+6, two
        // cycles apart, only the last with auto-precharge.
        if (!reset && cke && !ncs && {nras, ncas, nwe} == 3'b101) begin
            if (chain_left > 0) begin
                if (cycle != chain_cycle + 2 || ba != chain_bank ||
                    sa[7:0] != chain_col + 2 || sa[10] != (chain_left == 1)) begin
                    errors++;
                    $error("cycle %0d: 8-word read chain broken (bank %0d col %0d a10 %0d)",
                           cycle, ba, sa[7:0], sa[10]);
                end
                chain_left <= chain_left - 1;
                chain_cycle <= cycle; chain_col <= sa[7:0];
            end else if (!sa[10]) begin
                if (sa[2:0] != 0) begin
                    errors++;
                    $error("cycle %0d: chained read starts at column %0d", cycle, sa[7:0]);
                end
                chain_left <= 3; chain_cycle <= cycle; chain_col <= sa[7:0];
                chain_bank <= ba; long_reads <= long_reads + 1;
            end
        end
        if (dut.dq_output && model.driving) begin
            errors++;
            $error("cycle %0d: controller and SDRAM both drive DQ", cycle);
        end
    end

    // ------------------------------------------------------------ requests
    function automatic [31:0] pattern(input [20:0] a);
        return {a, 11'h2A5};
    endfunction

    // An address in bank b, row r, column c.
    function automatic [20:0] addr(input int b, input int r, input int c);
        return {b[1:0], r[10:0], c[7:0]};
    endfunction

    task automatic issue(input int p, input bit wr, input [20:0] a,
                         input [31:0] d, input bit burst, input bit burst8);
        // Inputs change 1 ns after an edge, as a registered client's would:
        // the controller detects a request by its rising edge.
        @(posedge clk);
        #1;
        while (!port_available[p]) begin
            @(posedge clk);
            #1;
        end
        port_addr[p] = a; port_data[p] = d; port_byte_en[p] = 4'hF;
        port_burst[p] = burst;
        port_burst8[p] = burst8;
        if (wr) port_wr[p] = 1; else port_rd[p] = 1;
        @(posedge clk);
        #1;
        port_wr[p] = 0; port_rd[p] = 0;
    endtask

    task automatic do_write(input int p, input [20:0] a);
        issue(p, 1, a, pattern(a), 0, 0);
        while (!port_ready[p]) @(posedge clk);
        @(posedge clk);
    endtask

    // Reads `words` beats on port p and checks them against the pattern.
    task automatic do_read(input int p, input [20:0] a, input int words,
                           input bit burst, input bit burst8 = 0);
        longint last;
        issue(p, 0, a, 0, burst, burst8);
        for (int k = 0; k < words; k++) begin
            @(posedge clk);
            while (!port_ready[p]) @(posedge clk);
            if (k > 0 && burst8 && cycle != last + 1) begin
                errors++;
                $error("cycle %0d: 8-word read beat %0d not on the next cycle", cycle, k);
            end
            last = cycle;
            if (port_q[p] !== pattern(a + k)) begin
                errors++;
                $error("cycle %0d: port %0d read %h word %0d = %h, want %h",
                       cycle, p, a, k, port_q[p], pattern(a + k));
            end
        end
        @(posedge clk);
    endtask

    int sp;
    logic [20:0] sa_r;

    initial begin
        trace_fd = $fopen("/tmp/sdram_cmd_trace.txt", "w");
        for (int p = 0; p < NP; p++) begin
            port_addr[p] = 0; port_data[p] = 0; port_byte_en[p] = 0;
            port_wr[p] = 0; port_rd[p] = 0; port_burst[p] = 0;
            port_burst8[p] = 0;
        end
        repeat (4) @(posedge clk);
        reset = 0;
        wait (init_complete);
        repeat (4) @(posedge clk);

        // ---- baseline: request kinds the controller handles today ----
        // 32 single writes: bank 0 row 1, and bank 1 row 2.
        for (int i = 0; i < 16; i++) do_write(0, addr(0, 1, i));
        for (int i = 0; i < 16; i++) do_write(0, addr(1, 2, 2 * i));
        for (int i = 0; i < 16; i++) do_write(1, addr(1, 2, 2 * i + 1));
        // Single reads.
        for (int i = 0; i < 8; i++) do_read(0, addr(0, 1, 2 * i), 1, 0);
        // Two-word burst reads.
        for (int i = 0; i < 8; i++) do_read(1, addr(1, 2, 4 * i), 2, 1);
        // Alternating ports, reads and writes, across three refreshes.
        for (int i = 0; i < 2000; i++) begin
            sp = i & 1;
            sa_r = addr(i % 3, 3, (i * 7) & 8'hFE);
            if ((i % 4) < 2) do_write(sp, sa_r);
            else begin
                do_write(sp, sa_r);
                do_write(sp, sa_r + 1);
                do_read(sp, sa_r, 2, 1);
            end
        end
        $fdisplay(trace_fd, "END-BASELINE");

        // ---- 8-word reads ----
        // Bank 2 row 0 columns 0-255 hold the pattern.
        for (int c = 0; c < 256; c++) do_write(c & 1, addr(2, 0, c));
        for (int i = 0; i < 16; i++) do_read(0, addr(2, 0, 8 * i), 8, 0, 1);
        // A long read with a write from the other port queued behind it.
        fork
            do_read(0, addr(2, 0, 128), 8, 0, 1);
            begin
                repeat (2) @(posedge clk);
                do_write(1, addr(0, 2, 5));
            end
        join
        // Back to back, long enough to meet several refreshes.
        for (int i = 0; i < 200; i++) do_read(i & 1, addr(2, 0, (8 * i) & 8'hF8), 8, 0, 1);
        if (long_reads != 217) begin
            errors++;
            $error("saw %0d chained reads, want 217", long_reads);
        end
        if ($test$plusargs("misaligned")) do_read(0, addr(2, 0, 4), 8, 0, 1);

        $fclose(trace_fd);
        errors += drive_errors;
        if (writes_seen == 0) errors++;
        if (errors == 0 && model.errors == 0)
            $display("PASS: %0d cycles, controller and model agree (%0d margin warnings)",
                     cycle, model.margin_warnings);
        else
            $display("FAIL: %0d bench errors, %0d model errors", errors, model.errors);
        $finish;
    end

    initial begin
        #50_000_000;
        $display("FAIL: timeout");
        $finish;
    end
endmodule
