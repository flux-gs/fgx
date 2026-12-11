`timescale 1ns / 1ps

// From the repository root:
// iverilog -g2012 -DSDRAM_FRAMEBUFFER_IVERILOG \
//     -s sdram_framebuffer_reentry_tb \
//     -o /tmp/sdram_framebuffer_reentry_tb.out \
//     hdl/video/framebuffer_aspect_map.sv \
//     hdl/video/sdram_framebuffer.sv \
//     boards/a2n20v2-GS/tests/sdram_framebuffer_reentry_tb.sv
// vvp /tmp/sdram_framebuffer_reentry_tb.out

module sdram_framebuffer_reentry_tb;

    logic clk = 1'b0;
    logic clk_pixel = 1'b0;
    logic rst_n = 1'b0;
    logic port_enable = 1'b1;
    logic fb_vsync = 1'b0;
    logic fb_we = 1'b0;
    logic [17:0] fb_data = 18'h15555;
    logic [10:0] fb_width = 11'd560;
    logic [9:0] fb_height = 10'd192;
    logic [10:0] hdmi_cx = 11'd0;
    logic [9:0] hdmi_cy = 10'd200;

    wire [7:0] r;
    wire [7:0] g;
    wire [7:0] b;
    wire [7:0] fifo_level;
    wire ports_idle;
    wire [20:0] write_addr;
    wire [31:0] write_data;
    wire [3:0] write_byte_en;
    wire write_wr;
    wire write_rd;
    wire write_burst;
    logic [31:0] write_q = 32'd0;
    logic write_available = 1'b0;
    logic write_ready = 1'b0;
    wire [20:0] read_addr;
    wire [31:0] read_data;
    wire [3:0] read_byte_en;
    wire read_wr;
    wire read_rd;
    wire read_burst;
    logic [31:0] read_q = 32'd0;
    logic read_available = 1'b0;
    logic read_ready = 1'b0;
    integer failures = 0;
    integer issue_wait;
    integer output_row;
    integer expected_source_row;

    always #5 clk = ~clk;
    always #3 clk_pixel = ~clk_pixel;

    sdram_framebuffer #(
        .HDMI_WIDTH(1280),
        .HDMI_HEIGHT(720),
        .H_SCALE(2),
        .GS_ASPECT_4_3(1)
    ) dut (
        .clk(clk),
        .clk_pixel(clk_pixel),
        .rst_n(rst_n),
        .port_enable_i(port_enable),
        .fb_vsync(fb_vsync),
        .fb_we(fb_we),
        .fb_data(fb_data),
        .fb_width(fb_width),
        .fb_height(fb_height),
        .fb_write_addr_o(write_addr),
        .fb_write_data_o(write_data),
        .fb_write_byte_en_o(write_byte_en),
        .fb_write_wr_o(write_wr),
        .fb_write_rd_o(write_rd),
        .fb_write_burst_o(write_burst),
        .fb_write_q_i(write_q),
        .fb_write_available_i(write_available),
        .fb_write_ready_i(write_ready),
        .fb_read_addr_o(read_addr),
        .fb_read_data_o(read_data),
        .fb_read_byte_en_o(read_byte_en),
        .fb_read_wr_o(read_wr),
        .fb_read_rd_o(read_rd),
        .fb_read_burst_o(read_burst),
        .fb_read_q_i(read_q),
        .fb_read_available_i(read_available),
        .fb_read_ready_i(read_ready),
        .hdmi_cx(hdmi_cx),
        .hdmi_cy(hdmi_cy),
        .r_o(r),
        .g_o(g),
        .b_o(b),
        .border_color(18'd0),
        .scanline_en(1'b0),
        .sleep_i(1'b0),
        .dbg_fifo_level_o(fifo_level),
        .dbg_fifo_highwater_o(),
        .dbg_fifo_overflow_o(),
        .dbg_fetch_start_o(),
        .dbg_fetch_done_o(),
        .dbg_read_blocked_o(),
        .dbg_yield_busy_o(),
        .dbg_late_line_o(),
        .dbg_flags_o(),
        .dbg_line_not_ready_o(),
        .dbg_line_lag_max_o(),
        .dbg_ready_phase_err_o(),
        .dbg_vsync_raw_o(),
        .dbg_frame_start_accept_o(),
        .dbg_frame_start_reject_o(),
        .ports_idle_o(ports_idle)
    );

    task automatic check(input logic condition, input string message);
        if (condition !== 1'b1) begin
            $error("%s", message);
            failures = failures + 1;
        end
    endtask

    task automatic check_row_counter(
        input logic [9:0] height,
        input integer top
    );
        integer line;
        begin
            fb_height = height;
            // Let the registered border settle on both clock domains.
            repeat (8) @(posedge clk);
            repeat (8) @(posedge clk_pixel);
            for (output_row = 0; output_row < 750 + 10; output_row++) begin
                line = (top + output_row) % 750;
                @(negedge clk_pixel);
                hdmi_cx = 11'd1280;
                hdmi_cy = 10'((line + 749) % 750);
                @(posedge clk_pixel);
                #1;
                if (output_row < height * 3) begin
                    expected_source_row = output_row / 3;
                    check(dut.row_bank_r == expected_source_row[0],
                        $sformatf(
                            "height %0d line %0d selected bank %0d, expected %0d",
                            height, line, dut.row_bank_r,
                            expected_source_row[0]
                        ));
                end
                check(dut.row_phase_r == output_row % 3,
                    $sformatf(
                        "height %0d line %0d had scanline phase %0d, expected %0d",
                        height, line, dut.row_phase_r, output_row % 3
                    ));
                @(negedge clk_pixel);
                hdmi_cx = 11'd1;
            end
        end
    endtask

    // The line-buffer read address registered at each pixel clock must hold
    // the source column for the pixel four clocks ahead (hdmi_cx + 4), the
    // pipeline alignment that the output stages assume.
    task automatic check_column_map(input logic [10:0] width);
        integer display;
        integer expected_x;
        begin
            fb_width = width;
            fb_height = (width == 11'd560) ? 10'd192 : 10'd200;
            repeat (8) @(posedge clk);
            repeat (8) @(posedge clk_pixel);
            @(negedge clk_pixel);
            hdmi_cy = 10'd100;
            hdmi_cx = 11'd200;
            for (integer cx = 200; cx < 1100; cx++) begin
                @(posedge clk_pixel);
                #1;
                display = cx + 4 - 240;
                if (display >= 0 && display < 800) begin
                    expected_x = (width == 11'd560) ?
                        (7 * display) / 10 : (4 * display) / 5;
                    check(dut.lb_rd_addr[9:0] == expected_x,
                        $sformatf(
                            "width %0d cx %0d read column %0d, expected %0d",
                            width, cx, dut.lb_rd_addr[9:0], expected_x
                        ));
                end
                @(negedge clk_pixel);
                hdmi_cx = 11'(cx + 1);
            end
        end
    endtask

    initial begin
        repeat (3) @(posedge clk);
        @(negedge clk);
        rst_n = 1'b1;
        fb_we = 1'b1;

        // Build an unaccepted legacy write backlog while the framebuffer
        // still owns its ports.
        repeat (200) @(posedge clk);
        #1;
        check(fifo_level >= 8'd90,
            "test setup did not build a legacy write backlog");
        check(ports_idle,
            "unaccepted write backlog was incorrectly reported in flight");

        // If ownership is requested on the exact cycle that an available
        // port launches a queued write, idle must be false immediately. The
        // owner must retain routing until the delayed completion arrives.
        @(negedge clk);
        write_available = 1'b1;
        #1;
        check(write_wr,
            "queued legacy write did not issue when the port became available");
        check(!ports_idle,
            "write-issue cycle was incorrectly reported idle");
        @(posedge clk);
        #1;
        check(!write_wr,
            "legacy writer issued a second request while one was pending");
        check(!ports_idle,
            "accepted legacy write was not retained as pending");

        // Ownership leaves. The backlog was never accepted by SDRAM and must
        // be flushed, while more than a full FIFO's worth of renderer pixels
        // continue to arrive and keep the write coordinates advancing.
        @(negedge clk);
        port_enable = 1'b0;
        write_available = 1'b0;
        #1;
        check(!ports_idle,
            "disabled framebuffer abandoned an accepted write before ready");
        repeat (3) @(posedge clk);
        #1;
        check(!ports_idle,
            "accepted write did not keep ownership while ready was delayed");
        @(negedge clk);
        write_ready = 1'b1;
        @(posedge clk);
        @(negedge clk);
        write_ready = 1'b0;
        repeat (700) @(posedge clk);
        #1;
        check(fifo_level == 8'd0,
            "hidden framebuffer retained or enqueued stale writes");
        check(ports_idle,
            "hidden framebuffer did not become idle after backlog flush");

        // Return ownership during the line-0 prefetch window. A clean FIFO
        // must let the read side issue promptly instead of yielding forever.
        hdmi_cy = 10'd60;  // 72-line top border less 12 prefetch lines
        read_available = 1'b1;
        repeat (8) @(posedge clk);
        @(negedge clk);
        port_enable = 1'b1;

        issue_wait = 0;
        while (!read_rd && issue_wait < 32) begin
            @(posedge clk);
            #1;
            issue_wait = issue_wait + 1;
        end
        check(read_rd,
            "legacy line fetch did not resume after port re-entry");
        check(issue_wait < 32,
            "legacy line fetch exceeded the bounded re-entry interval");
        check(fifo_level < 8'd64,
            "write backlog still blocked reads after port re-entry");

        // The pixel-domain row counter supplies each line's source-line
        // parity (line-buffer bank) and scanline phase. Every source line is
        // exactly three output rows. The state must be ready before x=0, so
        // it advances in the previous line's horizontal blanking, and it
        // continues through the borders, blanking, and the next frame's top
        // border with an even three-row cadence.
        check_row_counter(10'd192, 72);
        check_row_counter(10'd200, 60);
        check_column_map(11'd560);
        check_column_map(11'd640);

        if (failures == 0) begin
            $display(
                "PASS: hidden legacy backlog flush and bounded re-entry"
            );
            $finish;
        end

        $fatal(1, "FAIL: %0d framebuffer re-entry check(s) failed", failures);
    end

endmodule
