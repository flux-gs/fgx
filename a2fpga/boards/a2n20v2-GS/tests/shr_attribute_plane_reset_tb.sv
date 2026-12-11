`timescale 1ns / 1ps

// From the repository root:
// iverilog -g2012 -DSHR_ATTRIBUTE_PLANE_IVERILOG \
//     -s shr_attribute_plane_reset_tb \
//     -o /tmp/shr_attribute_plane_reset_tb.out \
//     hdl/video/shr_attribute_plane.sv \
//     boards/a2n20v2-GS/tests/shr_attribute_plane_reset_tb.sv
// vvp /tmp/shr_attribute_plane_reset_tb.out

module shr_attribute_plane_reset_tb;

    logic clk = 1'b0;
    logic reset_n = 1'b0;
    logic port_enable = 1'b1;
    logic attribute_write = 1'b1;
    logic write_page0 = 1'b1;
    logic line_request = 1'b0;
    logic line_bank = 1'b0;
    logic [7:0] line_number = 8'd7;
    logic prefetch_request = 1'b0;
    logic prefetch_bank = 1'b0;
    logic [7:0] prefetch_line = 8'd8;
    logic [5:0] line_word_address = 6'd0;
    logic [8:0] palette_index = 9'd0;

    logic system_reset_n = 1'b1;
    logic bus_m2b0 = 1'b0;
    logic bus_rw_n = 1'b1;
    logic [15:0] bus_addr = 16'd0;
    logic [7:0] bus_data = 8'd0;
    logic bus_data_in_strobe = 1'b0;

    wire [20:0] write_addr;
    wire [31:0] write_data;
    wire [3:0] write_byte_en;
    wire write_wr;
    wire write_rd;
    wire write_burst;
    logic write_available = 1'b1;
    logic write_ready = 1'b0;

    wire [20:0] read_addr;
    wire [31:0] read_data;
    wire [3:0] read_byte_en;
    wire read_wr;
    wire read_rd;
    wire read_burst;
    logic [31:0] read_q = 32'd0;
    logic read_available = 1'b1;
    logic read_ready = 1'b0;

    wire [31:0] line_word;
    wire line_ready;
    wire [11:0] palette_rgb;
    wire [7:0] write_drops;
    wire ports_idle;

    integer failures = 0;
    integer read_issue_count = 0;

    always #5 clk = ~clk;

    always @(posedge clk) begin
        if (read_rd)
            read_issue_count <= read_issue_count + 1;
    end

    shr_attribute_plane dut (
        .clk_i(clk),
        .reset_n_i(reset_n),
        .port_enable_i(port_enable),
        .system_reset_n_i(system_reset_n),
        .bus_m2b0_i(bus_m2b0),
        .bus_rw_n_i(bus_rw_n),
        .bus_addr_i(bus_addr),
        .bus_data_i(bus_data),
        .bus_data_in_strobe_i(bus_data_in_strobe),
        .write_addr_o(write_addr),
        .write_data_o(write_data),
        .write_byte_en_o(write_byte_en),
        .write_wr_o(write_wr),
        .write_rd_o(write_rd),
        .write_burst_o(write_burst),
        .write_available_i(write_available),
        .write_ready_i(write_ready),
        .read_addr_o(read_addr),
        .read_data_o(read_data),
        .read_byte_en_o(read_byte_en),
        .read_wr_o(read_wr),
        .read_rd_o(read_rd),
        .read_burst_o(read_burst),
        .read_q_i(read_q),
        .read_available_i(read_available),
        .read_ready_i(read_ready),
        .attribute_write_i(attribute_write),
        .capture_disable_i(1'b0),
        .write_page0_i(write_page0),
        .line_request_i(line_request),
        .line_bank_i(line_bank),
        .line_number_i(line_number),
        .prefetch_request_i(prefetch_request),
        .prefetch_bank_i(prefetch_bank),
        .prefetch_line_i(prefetch_line),
        .line_word_address_i(line_word_address),
        .line_word_o(line_word),
        .line_ready_o(line_ready),
        .palette_index_i(palette_index),
        .palette_rgb_o(palette_rgb),
        .write_drops_o(write_drops),
        .ports_idle_o(ports_idle)
    );

    task automatic check(input logic condition, input string message);
        if (condition !== 1'b1) begin
            $error("%s", message);
            failures = failures + 1;
        end
    endtask

    task automatic write_attribute_byte(
        input logic [15:0] address,
        input logic [7:0] value
    );
        begin
            @(negedge clk);
            bus_m2b0 = 1'b1;
            bus_rw_n = 1'b0;
            bus_addr = address;
            bus_data = value;
            bus_data_in_strobe = 1'b1;
            @(posedge clk);
            #1;
            @(negedge clk);
            bus_m2b0 = 1'b0;
            bus_rw_n = 1'b1;
            bus_data_in_strobe = 1'b0;
            @(posedge clk);
            #1;
        end
    endtask

    initial begin
        repeat (3) @(posedge clk);
        @(negedge clk);
        reset_n = 1'b1;
        @(posedge clk);
        #1;
        check(ports_idle, "attribute ports were not idle after device reset");

        // Accept the first word of a row read, then reset before its delayed
        // response. The accepted request must drain, but words 1..39 must not
        // be issued after the reset pulse is released.
        @(negedge clk);
        line_request = 1'b1;
        @(posedge clk);
        #1;
        @(negedge clk);
        line_request = 1'b0;
        wait (read_rd === 1'b1);
        @(posedge clk);
        #1;
        check(!ports_idle, "accepted attribute read was not reported busy");
        check(read_issue_count == 1,
            "attribute row issued an unexpected number of initial reads");

        @(negedge clk);
        system_reset_n = 1'b0;
        #1;
        check(!read_rd, "attribute read was issued during Apple reset");
        repeat (3) begin
            @(posedge clk);
            #1;
            check(!ports_idle,
                "attribute read was abandoned before its response");
            check(!read_rd,
                "attribute row continued issuing reads during reset");
        end

        // Release reset before the memory response to prove the cancellation
        // is latched rather than relying on reset remaining asserted.
        @(negedge clk);
        system_reset_n = 1'b1;
        repeat (2) begin
            @(posedge clk);
            #1;
            check(!ports_idle,
                "attribute read was abandoned after reset release");
            check(!read_rd,
                "attribute row resumed before the delayed response");
        end

        @(negedge clk);
        read_q = 32'h0123_4567;
        read_ready = 1'b1;
        @(posedge clk);
        #1;
        check(ports_idle,
            "attribute fetch did not become idle after delayed response");
        @(negedge clk);
        read_ready = 1'b0;
        repeat (3) @(posedge clk);
        #1;
        check(read_issue_count == 1,
            "attribute fetch continued the cancelled 40-word row");
        check(!line_ready,
            "cancelled attribute row was incorrectly published");

        // Queue two writes and let the first become active. Reset must discard
        // the queued second write while retaining the active request until its
        // write-completion pulse.
        write_attribute_byte(16'h2000, 8'h5A);
        write_attribute_byte(16'h2001, 8'hA5);
        wait (write_wr === 1'b1);
        #1;
        check(!ports_idle, "active attribute write was not reported busy");

        @(negedge clk);
        system_reset_n = 1'b0;
        @(posedge clk);
        #1;
        check(write_wr && !ports_idle,
            "Apple reset abandoned the active attribute write");

        // As with the read, release reset before completion. The retained
        // request must finish, but no queued write may follow it.
        @(negedge clk);
        system_reset_n = 1'b1;
        @(negedge clk);
        write_ready = 1'b1;
        @(posedge clk);
        #1;
        check(!write_wr && ports_idle,
            "attribute write did not drain cleanly after reset");
        @(negedge clk);
        write_ready = 1'b0;
        repeat (3) @(posedge clk);
        #1;
        check(!write_wr && ports_idle,
            "queued attribute write survived Apple reset");

        if (failures == 0) begin
            $display("PASS: enhanced SHR attribute Apple-reset drain");
            $finish;
        end

        $fatal(1, "FAIL: %0d attribute reset check(s) failed", failures);
    end

endmodule
