`timescale 1ns / 1ps

// From the repository root:
// iverilog -g2012 -DSHR_ATTRIBUTE_PLANE_IVERILOG \
//     -s shr_attribute_plane_prefetch_tb \
//     -o /tmp/shr_attribute_plane_prefetch_tb.out \
//     hdl/video/shr_attribute_plane.sv \
//     boards/a2n20v2-GS/tests/shr_attribute_plane_prefetch_tb.sv
// vvp /tmp/shr_attribute_plane_prefetch_tb.out

module shr_attribute_plane_prefetch_tb;

    localparam logic [7:0] TARGET_LINE = 8'd12;
    localparam logic [20:0] TARGET_WORD_ADDRESS = 21'h0401E0;
    localparam logic [7:0] FINAL_EDGE_LINE = 8'd13;
    localparam logic [20:0] FINAL_EDGE_WORD_ADDRESS = 21'h040208;

    logic clk = 1'b0;
    logic reset_n = 1'b0;
    logic port_enable = 1'b1;
    logic attribute_write = 1'b0;
    logic write_page0 = 1'b1;
    logic line_request = 1'b0;
    logic line_bank = 1'b0;
    logic [7:0] line_number = TARGET_LINE;
    logic prefetch_request = 1'b0;
    logic prefetch_bank = 1'b0;
    logic [7:0] prefetch_line = TARGET_LINE;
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
    integer target_launch_count = 0;
    integer final_edge_launch_count = 0;
    integer timeout_count;
    logic selected_buffer_after_ready;

    always #5 clk = ~clk;

    function automatic logic [31:0] memory_word(
        input logic [20:0] address
    );
        memory_word = 32'hA500_0000 | {11'd0, address};
    endfunction

    // Return each accepted SDRAM read one clock later.
    always @(posedge clk) begin
        read_ready <= read_rd;

        if (read_rd) begin
            read_q <= memory_word(read_addr);
            read_issue_count <= read_issue_count + 1;
            if (read_addr == TARGET_WORD_ADDRESS)
                target_launch_count <= target_launch_count + 1;
            if (read_addr == FINAL_EDGE_WORD_ADDRESS)
                final_edge_launch_count <= final_edge_launch_count + 1;
        end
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

    initial begin
        repeat (3) @(posedge clk);
        @(negedge clk);
        reset_n = 1'b1;
        @(posedge clk);
        #1;
        check(ports_idle, "attribute ports were not idle after reset");

        // Queue the speculative row, but present the matching current-row
        // request on the exact clock that the idle fetcher consumes it.
        @(negedge clk);
        prefetch_request = 1'b1;
        @(posedge clk);
        #1;
        check(dut.pending_prefetch_valid_r,
            "attribute prefetch was not queued");

        @(negedge clk);
        prefetch_request = 1'b0;
        line_request = 1'b1;
        @(posedge clk);
        #1;
        check(dut.fetch_state_r == 3'd1,
            "queued attribute prefetch did not launch");
        check(!dut.pending_current_valid_r,
            "matching current request was left queued behind prefetch");
        check(!line_ready,
            "current row became ready before its prefetch completed");

        @(negedge clk);
        line_request = 1'b0;

        timeout_count = 0;
        while ((line_ready !== 1'b1) && (timeout_count < 500)) begin
            @(posedge clk);
            #1;
            timeout_count = timeout_count + 1;
        end

        check(line_ready, "prefetched current row never became ready");
        check(read_issue_count == 40,
            "attribute row did not complete with exactly 40 reads");
        check(target_launch_count == 1,
            "attribute row launched more than once");
        check(ports_idle,
            "attribute fetcher retained work after publishing the row");

        selected_buffer_after_ready = dut.selected_buffer_r;

        @(negedge clk);
        line_word_address = 6'd0;
        @(posedge clk);
        #1;
        check(line_word == memory_word(TARGET_WORD_ADDRESS),
            "attribute row word 0 came from the wrong cache buffer");

        @(negedge clk);
        line_word_address = 6'd39;
        @(posedge clk);
        #1;
        check(line_word == memory_word(TARGET_WORD_ADDRESS + 21'd39),
            "attribute row word 39 contained the wrong data");

        repeat (8) begin
            @(posedge clk);
            #1;
            check(line_ready,
                "published attribute row lost its ready indication");
            check(dut.selected_buffer_r == selected_buffer_after_ready,
                "selected attribute cache buffer flipped after ready");
        end

        check(read_issue_count == 40,
            "matching current request relaunched the completed prefetch");
        check(target_launch_count == 1,
            "duplicate attribute row fetch was accepted");
        check(ports_idle,
            "attribute fetcher was not idle after completed prefetch");

        // Start another speculative row without changing the current tag.
        // Present its current-row request only after word 39 is accepted, so
        // the request and final read response reach the DUT on the same edge.
        @(negedge clk);
        prefetch_line = FINAL_EDGE_LINE;
        prefetch_request = 1'b1;
        @(posedge clk);
        #1;
        @(negedge clk);
        prefetch_request = 1'b0;

        wait (read_rd &&
              (read_addr == FINAL_EDGE_WORD_ADDRESS + 21'd39));
        @(posedge clk);
        #1;
        check(read_issue_count == 80,
            "final-edge row did not issue all 40 reads");

        @(negedge clk);
        line_number = FINAL_EDGE_LINE;
        line_request = 1'b1;
        @(posedge clk);
        #1;
        check(line_ready,
            "current request on final response missed row-ready publish");
        check(!dut.pending_current_valid_r,
            "final-response current request left duplicate work queued");
        check(ports_idle,
            "final-response current request did not leave fetcher idle");
        check(final_edge_launch_count == 1,
            "final-edge attribute row launched more than once");

        selected_buffer_after_ready = dut.selected_buffer_r;

        @(negedge clk);
        line_request = 1'b0;
        line_word_address = 6'd0;
        @(posedge clk);
        #1;
        check(line_word == memory_word(FINAL_EDGE_WORD_ADDRESS),
            "final-edge row word 0 came from the wrong cache buffer");

        @(negedge clk);
        line_word_address = 6'd39;
        @(posedge clk);
        #1;
        check(line_word ==
              memory_word(FINAL_EDGE_WORD_ADDRESS + 21'd39),
            "final-edge row word 39 contained the wrong data");

        repeat (8) begin
            @(posedge clk);
            #1;
            check(line_ready,
                "final-edge row lost its ready indication");
            check(dut.selected_buffer_r == selected_buffer_after_ready,
                "final-edge row changed cache buffers after publish");
        end

        check(read_issue_count == 80,
            "final-response current request relaunched its row");
        check(final_edge_launch_count == 1,
            "duplicate final-edge attribute row fetch was accepted");
        check(ports_idle,
            "attribute fetcher retained final-edge row work");

        if (failures == 0) begin
            $display(
                "PASS: attribute prefetch/current request races coalesced"
            );
            $finish;
        end

        $fatal(1, "FAIL: %0d attribute prefetch check(s) failed", failures);
    end

endmodule
