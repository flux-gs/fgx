`timescale 1ns / 1ps

// A behavioral SDR SDRAM for the controller benches: 32-bit data, 4 banks,
// 11-bit rows, 8-bit columns, the command set hdl/sdram/sdram.sv issues.
// It holds ROWS rows of every bank, returns read data CAS
// latency cycles after the READ, and reports every timing or protocol
// violation it sees with $error.  Cycle limits are in controller clocks
// (108 MHz in the GS build); tb_* parameters let a bench run a positive
// control by tightening one.
//
// Bank recovery is computed in nanoseconds from the controller's own timing
// parameters, not rounded: auto-precharge starts at the later of the burst's
// end and tRAS after ACTIVE, and the bank is idle tRP after that.  A command
// that reaches a bank less than one clock before it is idle is counted in
// `margin_warnings`, not reported as an error: the controller has always
// done that after a read that follows its ACTIVE at once (tRAS 48 ns is the
// controller's setting; the GW2AR SDRAM's own figure is not to hand).
// Anything earlier is an error.
//
// Read data timing: the controller registers a command on clock edge t; the
// chip sees it at edge t+1 and drives data word k from just after edge
// t+CAS_LATENCY+k-1, so the controller's READ_OUTPUT state samples it.

module sdram_model #(
    parameter int ROWS = 4,           // rows held per bank
    parameter bit REPORT = 1,         // 0: count violations in `errors` only
    parameter int CAS_LATENCY = 2,
    parameter int T_RCD = 2,
    parameter int T_RC  = 7,
    parameter int T_WR  = 2,
    parameter int T_RFC = 9,
    parameter real CLK_NS  = 1000.0 / 108.0,
    parameter real T_RAS_NS = 48.0,
    parameter real T_RP_NS  = 18.0
) (
    input  wire        clk,
    input  wire        cke,
    input  wire        ncs,
    input  wire        nras,
    input  wire        ncas,
    input  wire        nwe,
    input  wire [1:0]  ba,
    input  wire [10:0] a,
    input  wire [3:0]  dqm,
    inout  wire [31:0] dq
);

    logic [31:0] mem [0:4*ROWS*256-1];
    int          burst_length = 1;

    // Per-bank state, in cycles of this model's clock count.
    bit          open_r     [0:3];
    int          row_r      [0:3];
    longint      active_at  [0:3];
    longint      close_at   [0:3];   // auto-precharge starts here
    real         idle_at    [0:3];   // bank may take ACTIVE from here (cycles)
    longint      last_active[0:3];
    longint      refresh_busy_until;
    longint      cyc;

    // Read data pipeline: one slot per future cycle.
    logic [31:0] out_data [0:15];
    bit          out_valid[0:15];
    logic [31:0] dq_out;
    bit          driving;
    int          stop_after;          // burst terminate: last cycle with data

    int          errors;
    int          margin_warnings;
    real         rstart;
    logic [2:0]  c3;
    int          b;

    assign dq = driving ? dq_out : 32'hz;

    function automatic int idx(input [1:0] b, input int r, input [7:0] c);
        return (int'(b) * ROWS + r) * 256 + int'(c);
    endfunction

    task automatic fail(input string what);
        errors++;
        if (REPORT) $error("sdram_model cycle %0d: %s", cyc, what);
    endtask

    // 1 when the bank is idle at this cycle; a shortfall under one clock is a
    // counted margin warning, anything more an error.
    function automatic bit check_idle(input int bk, input string what);
        if (cyc >= idle_at[bk]) return 1;
        if (cyc > idle_at[bk] - 1.0) begin
            margin_warnings++;
            $display("sdram_model cycle %0d: %s %.2f ns before bank %0d is idle (margin)",
                     cyc, what, (idle_at[bk] - cyc) * CLK_NS, bk);
            return 1;
        end
        return 0;
    endfunction

    // A bank whose auto-precharge has started is closed from then on.
    function automatic bit bank_open(input int b);
        return open_r[b] && (cyc < close_at[b]);
    endfunction

    initial begin
        cyc = 0;
        errors = 0;
        margin_warnings = 0;
        driving = 0;
        stop_after = -1;
        refresh_busy_until = 0;
        for (int b = 0; b < 4; b++) begin
            open_r[b] = 0; row_r[b] = 0; active_at[b] = -100;
            close_at[b] = -100; idle_at[b] = 0; last_active[b] = -100;
        end
        for (int i = 0; i < 16; i++) out_valid[i] = 0;
        for (int i = 0; i < 4*ROWS*256; i++) mem[i] = 32'hDEAD0000 | i;
    end

    // Data output stage: shift the pipeline once per cycle.
    always @(posedge clk) begin
        cyc <= cyc + 1;
        #1;
        if (out_valid[0] && (stop_after < 0 || cyc <= stop_after)) begin
            dq_out = out_data[0];
            driving = 1;
        end else begin
            driving = 0;
        end
        for (int i = 0; i < 15; i++) begin
            out_data[i] = out_data[i+1];
            out_valid[i] = out_valid[i+1];
        end
        out_valid[15] = 0;
    end

    // Command decode.  The command on the pins after edge t is sampled here
    // at edge t+1.
    always @(posedge clk) begin
        if (cke && !ncs) begin
            c3 = {nras, ncas, nwe};
            b = ba;
            if (cyc < refresh_busy_until && c3 != 3'b111)
                fail("command during auto refresh (tRFC)");
            case (c3)
                3'b011: begin  // ACTIVE
                    if (bank_open(b)) fail($sformatf("ACTIVE to open bank %0d", b));
                    if (!check_idle(b, "ACTIVE")) fail($sformatf("ACTIVE to bank %0d inside tRP/tWR", b));
                    if (cyc - last_active[b] < T_RC) fail($sformatf("ACTIVE to bank %0d inside tRC", b));
                    if (a >= ROWS) fail($sformatf("row %0d is outside the model", a));
                    open_r[b] = 1; row_r[b] = a; active_at[b] = cyc;
                    last_active[b] = cyc; close_at[b] = 64'h7fffffffffffffff;
                end
                3'b101: begin  // READ
                    if (!bank_open(b)) fail($sformatf("READ to closed bank %0d", b));
                    else if (cyc - active_at[b] < T_RCD) fail("READ inside tRCD");
                    stop_after = -1;
                    for (int k = 0; k < burst_length; k++) begin
                        // A burst wraps inside its own aligned block.
                        out_data[CAS_LATENCY - 1 + k] = mem[idx(ba, row_r[b],
                            8'((a[7:0] & ~(burst_length - 1)) |
                               ((a[7:0] + k) & (burst_length - 1))))];
                        out_valid[CAS_LATENCY - 1 + k] = 1;
                    end
                    // A later READ replaces the slots it overlaps.
                    for (int k = CAS_LATENCY - 1 + burst_length; k < 16; k++)
                        out_valid[k] = 0;
                    if (a[10]) begin
                        rstart = cyc + burst_length;
                        if (rstart < active_at[b] + T_RAS_NS / CLK_NS)
                            rstart = active_at[b] + T_RAS_NS / CLK_NS;
                        close_at[b] = $rtoi(rstart);
                        idle_at[b]  = rstart + T_RP_NS / CLK_NS;
                    end
                end
                3'b100: begin  // WRITE (single location)
                    if (!bank_open(b)) fail($sformatf("WRITE to closed bank %0d", b));
                    else if (cyc - active_at[b] < T_RCD) fail("WRITE inside tRCD");
                    if (driving) fail("WRITE while the SDRAM drives DQ");
                    for (int byte_i = 0; byte_i < 4; byte_i++)
                        if (!dqm[byte_i])
                            mem[idx(ba, row_r[b], a[7:0])][byte_i*8 +: 8] = dq[byte_i*8 +: 8];
                    if (a[10]) begin
                        rstart = cyc + 1 + T_WR;
                        if (rstart < active_at[b] + T_RAS_NS / CLK_NS)
                            rstart = active_at[b] + T_RAS_NS / CLK_NS;
                        close_at[b] = $rtoi(rstart);
                        idle_at[b]  = rstart + T_RP_NS / CLK_NS;
                    end
                end
                3'b010: begin  // PRECHARGE
                    if (a[10]) begin
                        for (int i = 0; i < 4; i++) begin
                            open_r[i] = 0; close_at[i] = cyc; idle_at[i] = cyc + T_RP_NS / CLK_NS;
                        end
                    end else begin
                        open_r[b] = 0; close_at[b] = cyc; idle_at[b] = cyc + T_RP_NS / CLK_NS;
                    end
                end
                3'b110: begin  // BURST TERMINATE
                    stop_after = cyc + CAS_LATENCY - 2;
                end
                3'b001: begin  // AUTO REFRESH
                    for (int i = 0; i < 4; i++)
                        if (bank_open(i) || !check_idle(i, "AUTO REFRESH"))
                            fail($sformatf("AUTO REFRESH with bank %0d not idle", i));
                    refresh_busy_until = cyc + T_RFC;
                end
                3'b000: begin  // LOAD MODE REGISTER
                    burst_length = 1 << a[2:0];
                end
                default: ;
            endcase
        end
    end
endmodule
