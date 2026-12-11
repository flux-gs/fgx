`timescale 1ns/1ps

// From the repository root:
// iverilog -g2012 -s mem_port_handoff_tb \
//     -o /tmp/mem_port_handoff_tb.out \
//     boards/a2n20v2-GS/tests/mem_port_handoff_tb.sv \
//     hdl/memory/mem_port_handoff.sv
// vvp /tmp/mem_port_handoff_tb.out

module mem_port_handoff_tb;

    logic clk = 1'b0;
    logic rst_n = 1'b0;
    logic requested_owner = 1'b0;
    logic client_0_idle = 1'b1;
    logic client_1_idle = 1'b1;
    logic client_0_rd = 1'b0;
    logic client_1_rd = 1'b0;
    logic controller_available = 1'b1;
    logic controller_ready = 1'b0;
    logic [31:0] controller_q = 32'd0;
    wire owner;
    wire controller_rd = owner ? client_1_rd : client_0_rd;
    wire client_0_available = !owner && controller_available;
    wire client_1_available = owner && controller_available;
    wire client_0_ready = !owner && controller_ready;
    wire client_1_ready = owner && controller_ready;
    wire [31:0] client_0_q = owner ? 32'd0 : controller_q;
    wire [31:0] client_1_q = owner ? controller_q : 32'd0;
    integer failures = 0;

    always #5 clk = ~clk;

    mem_port_handoff dut (
        .clk(clk),
        .rst_n(rst_n),
        .requested_owner_i(requested_owner),
        .client_0_idle_i(client_0_idle),
        .client_1_idle_i(client_1_idle),
        .owner_o(owner)
    );

    task automatic check(input logic condition, input string message);
        if (condition !== 1'b1) begin
            $error("%s", message);
            failures = failures + 1;
        end
    endtask

    initial begin
        repeat (2) @(posedge clk);
        @(negedge clk);
        rst_n = 1'b1;
        @(posedge clk);
        #1;
        check(owner == 1'b0, "reset did not select client 0");

        // Client 0 starts a burst read, then software asks for client 1 before
        // either beat returns. Client 1 already holds its request high, as the
        // real incoming fetcher does while it waits for port availability.
        @(negedge clk);
        client_0_rd = 1'b1;
        client_0_idle = 1'b0;
        @(negedge clk);
        client_0_rd = 1'b0;
        requested_owner = 1'b1;
        client_1_rd = 1'b1;
        client_1_idle = 1'b0;
        #1;
        check(!controller_rd,
            "incoming client request reached the controller before handoff");
        @(posedge clk);
        #1;
        check(owner == 1'b0,
            "owner changed while client 0 read was in flight");
        check(client_0_available && !client_1_available,
            "availability was routed to the requested owner too early");

        @(negedge clk);
        controller_q = 32'hc001_c0de;
        controller_ready = 1'b1;
        #1;
        check(client_0_ready && (client_0_q == 32'hc001_c0de),
            "client 0 did not receive its delayed read response");
        check(!client_1_ready,
            "client 1 saw client 0's delayed read response");
        @(posedge clk);
        #1;
        check(owner == 1'b0,
            "owner changed after only the first burst response");
        @(negedge clk);
        controller_ready = 1'b0;
        @(posedge clk);
        @(negedge clk);
        controller_q = 32'hc002_c0de;
        controller_ready = 1'b1;
        #1;
        check(client_0_ready && (client_0_q == 32'hc002_c0de),
            "client 0 did not receive its second burst response");
        check(!client_1_ready,
            "client 1 saw client 0's second burst response");
        @(posedge clk);
        #1;
        check(owner == 1'b0,
            "owner changed before client 0 consumed the final response");
        client_0_idle = 1'b1;
        @(negedge clk);
        controller_ready = 1'b0;
        @(posedge clk);
        #1;
        check(owner == 1'b1,
            "owner did not change after client 0 drained");
        check(client_1_available && !client_0_available,
            "client 1 did not receive the port after handoff");
        check(controller_rd,
            "held incoming request was not presented after handoff");

        // Request a return to client 0, then reverse that request while client
        // 1 is still draining. The stale request must not force a later flip.
        @(negedge clk);
        client_1_rd = 1'b0;
        requested_owner = 1'b0;
        @(posedge clk);
        #1;
        check(owner == 1'b1,
            "owner changed while client 1 read was in flight");
        @(negedge clk);
        requested_owner = 1'b1;

        @(negedge clk);
        controller_q = 32'h1dea_f00d;
        controller_ready = 1'b1;
        #1;
        check(client_1_ready && (client_1_q == 32'h1dea_f00d),
            "client 1 did not receive its delayed read response");
        check(!client_0_ready,
            "client 0 saw client 1's delayed read response");
        @(posedge clk);
        #1;
        client_1_idle = 1'b1;
        @(negedge clk);
        controller_ready = 1'b0;
        @(posedge clk);
        #1;
        check(owner == 1'b1,
            "reversed owner request was applied after client 1 drained");

        requested_owner = 1'b0;
        @(posedge clk);
        #1;
        check(owner == 1'b0,
            "fresh owner request did not return the port to client 0");

        if (failures == 0) begin
            $display("PASS: transactional memory-port handoff");
            $finish;
        end

        $fatal(1, "FAIL: %0d handoff check(s) failed", failures);
    end

endmodule
