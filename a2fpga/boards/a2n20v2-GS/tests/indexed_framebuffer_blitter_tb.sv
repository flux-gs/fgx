`timescale 1ns/1ps

// From the repository root:
// iverilog -g2012 -s indexed_framebuffer_blitter_tb \
//     -o /tmp/indexed_framebuffer_blitter_tb.out \
//     hdl/video/indexed_framebuffer_blitter.sv \
//     boards/a2n20v2-GS/tests/indexed_framebuffer_blitter_tb.sv
// vvp /tmp/indexed_framebuffer_blitter_tb.out

module indexed_framebuffer_blitter_tb;

    localparam logic [20:0] PAGE0_WORD_BASE = 21'h000000;
    localparam logic [20:0] PAGE1_WORD_BASE = 21'h010000;

    logic clk = 1'b0;
    logic reset_n = 1'b0;
    logic system_reset_n = 1'b1;
    logic command_enable = 1'b1;
    logic packet_reset = 1'b0;
    logic packet_write = 1'b0;
    logic [7:0] packet_data = 8'd0;
    logic command_write = 1'b0;
    logic [7:0] command_data = 8'd0;
    logic error_clear = 1'b0;

    wire write_request;
    wire [20:0] write_word_address;
    wire [31:0] write_data;
    wire [3:0] write_byte_enable;
    logic write_accept = 1'b0;

    wire read_request;
    wire [20:0] read_word_address;
    logic read_accept = 1'b0;
    logic read_ready = 1'b0;
    logic [31:0] read_data = 32'd0;

    wire busy;
    wire error;
    wire read_inflight;
    wire [3:0] packet_index;

    logic [31:0] memory [0:131071];
    logic pending_read_r;
    logic [20:0] pending_read_address_r;
    logic hold_read_response = 1'b0;
    integer failures = 0;

    always #5 clk = ~clk;

    indexed_framebuffer_blitter #(
        .PAGE0_WORD_BASE(PAGE0_WORD_BASE),
        .PAGE1_WORD_BASE(PAGE1_WORD_BASE)
    ) dut (
        .clk_i(clk),
        .reset_n_i(reset_n),
        .system_reset_n_i(system_reset_n),
        .command_enable_i(command_enable),
        .packet_reset_i(packet_reset),
        .packet_write_i(packet_write),
        .packet_data_i(packet_data),
        .command_write_i(command_write),
        .command_data_i(command_data),
        .error_clear_i(error_clear),
        .write_request_o(write_request),
        .write_word_address_o(write_word_address),
        .write_data_o(write_data),
        .write_byte_enable_o(write_byte_enable),
        .write_accept_i(write_accept),
        .read_request_o(read_request),
        .read_word_address_o(read_word_address),
        .read_accept_i(read_accept),
        .read_ready_i(read_ready),
        .read_data_i(read_data),
        .busy_o(busy),
        .error_o(error),
        .read_inflight_o(read_inflight),
        .packet_index_o(packet_index)
    );

    task automatic check(input logic condition, input string message);
        if (condition !== 1'b1) begin
            $error("%s", message);
            failures = failures + 1;
        end
    endtask

    function automatic logic [20:0] pixel_word_address(
        input logic page,
        input integer x,
        input integer y
    );
        integer byte_address;
        begin
            byte_address = (y * 640) + x;
            return (page ? PAGE1_WORD_BASE : PAGE0_WORD_BASE) +
                byte_address[17:2];
        end
    endfunction

    function automatic logic [1:0] pixel_byte_select(
        input integer x,
        input integer y
    );
        integer byte_address;
        begin
            byte_address = (y * 640) + x;
            return byte_address[1:0];
        end
    endfunction

    function automatic logic [7:0] get_pixel(
        input logic page,
        input integer x,
        input integer y
    );
        logic [31:0] word;
        begin
            word = memory[pixel_word_address(page, x, y)];
            case (pixel_byte_select(x, y))
                2'd0: return word[7:0];
                2'd1: return word[15:8];
                2'd2: return word[23:16];
                default: return word[31:24];
            endcase
        end
    endfunction

    task automatic set_pixel(
        input logic page,
        input integer x,
        input integer y,
        input logic [7:0] value
    );
        logic [20:0] address;
        begin
            address = pixel_word_address(page, x, y);
            case (pixel_byte_select(x, y))
                2'd0: memory[address][7:0] = value;
                2'd1: memory[address][15:8] = value;
                2'd2: memory[address][23:16] = value;
                2'd3: memory[address][31:24] = value;
            endcase
        end
    endtask

    task automatic pulse_packet_reset;
        begin
            @(negedge clk);
            packet_reset = 1'b1;
            @(posedge clk);
            #1;
            @(negedge clk);
            packet_reset = 1'b0;
        end
    endtask

    task automatic write_packet_byte(input logic [7:0] value);
        begin
            @(negedge clk);
            packet_data = value;
            packet_write = 1'b1;
            @(posedge clk);
            #1;
            @(negedge clk);
            packet_write = 1'b0;
        end
    endtask

    task automatic load_packet(
        input integer destination_x,
        input integer destination_y,
        input integer width,
        input integer height,
        input integer source_x,
        input integer source_y,
        input logic [7:0] color
    );
        begin
            pulse_packet_reset();
            write_packet_byte(destination_x[7:0]);
            write_packet_byte(destination_x[15:8]);
            write_packet_byte(destination_y[7:0]);
            write_packet_byte(destination_y[15:8]);
            write_packet_byte(width[7:0]);
            write_packet_byte(width[15:8]);
            write_packet_byte(height[7:0]);
            write_packet_byte(height[15:8]);
            write_packet_byte(source_x[7:0]);
            write_packet_byte(source_x[15:8]);
            write_packet_byte(source_y[7:0]);
            write_packet_byte(source_y[15:8]);
            write_packet_byte(color);
            check(packet_index == 4'd13,
                "parameter packet did not stop at 13 bytes");
        end
    endtask

    task automatic start_command(input logic [7:0] value);
        begin
            @(negedge clk);
            command_data = value;
            command_write = 1'b1;
            @(posedge clk);
            #1;
            @(negedge clk);
            command_write = 1'b0;
        end
    endtask

    task automatic clear_error;
        begin
            @(negedge clk);
            error_clear = 1'b1;
            @(posedge clk);
            #1;
            @(negedge clk);
            error_clear = 1'b0;
        end
    endtask

    task automatic wait_for_idle;
        integer cycles;
        begin
            cycles = 0;
            while (busy && (cycles < 20000)) begin
                @(posedge clk);
                cycles = cycles + 1;
            end
            #1;
            check(!busy, "blitter did not become idle");
        end
    endtask

    always_ff @(posedge clk) begin
        write_accept <= write_request;
        read_accept <= read_request && !pending_read_r;
        read_ready <= 1'b0;

        if (write_request && write_accept) begin
            if (write_byte_enable[0])
                memory[write_word_address][7:0] <= write_data[7:0];
            if (write_byte_enable[1])
                memory[write_word_address][15:8] <= write_data[15:8];
            if (write_byte_enable[2])
                memory[write_word_address][23:16] <= write_data[23:16];
            if (write_byte_enable[3])
                memory[write_word_address][31:24] <= write_data[31:24];
        end

        if (read_request && !pending_read_r) begin
            pending_read_r <= 1'b1;
            pending_read_address_r <= read_word_address;
        end

        if (pending_read_r && !hold_read_response) begin
            read_data <= memory[pending_read_address_r];
            read_ready <= 1'b1;
            pending_read_r <= 1'b0;
        end
    end

    initial begin
        for (integer i = 0; i < 131072; i = i + 1)
            memory[i] = 32'd0;
        pending_read_r = 1'b0;
        pending_read_address_r = 21'd0;

        repeat (3) @(posedge clk);
        @(negedge clk);
        reset_n = 1'b1;

        // Incomplete packets and out-of-range rectangles are rejected.
        pulse_packet_reset();
        write_packet_byte(8'h01);
        start_command(8'hC1);
        check(error && !busy,
            "incomplete fill packet was not rejected");
        clear_error();
        load_packet(639, 359, 2, 1, 0, 0, 8'h22);
        start_command(8'hC1);
        check(error && !busy,
            "out-of-range fill rectangle was not rejected");
        clear_error();

        // Page-0 rectangle fill.
        set_pixel(1'b0, 1, 3, 8'h19);
        set_pixel(1'b0, 5, 4, 8'h29);
        load_packet(2, 3, 3, 2, 0, 0, 8'hA5);
        start_command(8'hC1);
        wait_for_idle();
        for (integer y = 3; y < 5; y = y + 1)
            for (integer x = 2; x < 5; x = x + 1)
                check(get_pixel(1'b0, x, y) == 8'hA5,
                    "rectangle fill pixel mismatch");
        check(get_pixel(1'b0, 1, 3) == 8'h19,
            "rectangle fill changed left neighbor");
        check(get_pixel(1'b0, 5, 4) == 8'h29,
            "rectangle fill changed right neighbor");

        // Cross-page copy.
        for (integer y = 0; y < 2; y = y + 1)
            for (integer x = 0; x < 4; x = x + 1)
                set_pixel(1'b0, 10 + x, 8 + y,
                    8'h30 + (y * 4) + x);
        load_packet(20, 12, 4, 2, 10, 8, 8'h00);
        start_command(8'hE2);
        wait_for_idle();
        for (integer y = 0; y < 2; y = y + 1)
            for (integer x = 0; x < 4; x = x + 1)
                check(get_pixel(1'b1, 20 + x, 12 + y) ==
                      8'h30 + (y * 4) + x,
                    "cross-page copy pixel mismatch");

        // Transparent copy leaves destination pixels unchanged when source
        // equals the key.
        for (integer x = 0; x < 4; x = x + 1) begin
            set_pixel(1'b0, 30 + x, 20, (x[0] ? 8'h00 : 8'h60 + x));
            set_pixel(1'b1, 40 + x, 25, 8'h77);
        end
        load_packet(40, 25, 4, 1, 30, 20, 8'h00);
        start_command(8'hE3);
        wait_for_idle();
        check(get_pixel(1'b1, 40, 25) == 8'h60,
            "transparent copy lost first opaque pixel");
        check(get_pixel(1'b1, 41, 25) == 8'h77,
            "transparent copy overwrote first keyed pixel");
        check(get_pixel(1'b1, 42, 25) == 8'h62,
            "transparent copy lost second opaque pixel");
        check(get_pixel(1'b1, 43, 25) == 8'h77,
            "transparent copy overwrote second keyed pixel");

        // Same-page rightward overlap must traverse backward.
        for (integer x = 0; x < 5; x = x + 1)
            set_pixel(1'b0, 50 + x, 30, 8'h80 + x);
        load_packet(51, 30, 4, 1, 50, 30, 8'h00);
        start_command(8'hC2);
        wait_for_idle();
        for (integer x = 0; x < 4; x = x + 1)
            check(get_pixel(1'b0, 51 + x, 30) == 8'h80 + x,
                "overlapping copy did not preserve source ordering");

        // A packet overrun is sticky until explicitly cleared.
        load_packet(0, 0, 1, 1, 0, 0, 8'h11);
        write_packet_byte(8'hFF);
        check(error, "packet overrun did not set error");
        clear_error();

        // System reset aborts a pending copy only after its accepted read
        // response returns, keeping memory-port ownership transactional.
        hold_read_response = 1'b1;
        load_packet(100, 100, 1, 1, 50, 30, 8'h00);
        start_command(8'hC2);
        wait (read_inflight);
        @(negedge clk);
        system_reset_n = 1'b0;
        @(posedge clk);
        #1;
        check(busy && read_inflight,
            "system reset abandoned an accepted blitter read");
        @(negedge clk);
        hold_read_response = 1'b0;
        @(posedge clk);
        @(posedge clk);
        #1;
        check(!busy && !read_inflight,
            "blitter read did not retire during system reset");
        system_reset_n = 1'b1;

        if (failures == 0) begin
            $display(
                "PASS: indexed fill, copy, transparent copy, overlap, reset"
            );
            $finish;
        end

        $fatal(1, "FAIL: %0d blitter check(s) failed", failures);
    end

endmodule
