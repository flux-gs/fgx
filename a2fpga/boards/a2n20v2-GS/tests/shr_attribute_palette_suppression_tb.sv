`timescale 1ns / 1ps

// From the repository root:
// iverilog -g2012 -DSHR_ATTRIBUTE_PLANE_IVERILOG \
//     -s shr_attribute_palette_suppression_tb \
//     -o /tmp/shr_attribute_palette_suppression_tb.out \
//     hdl/video/enhanced_text_e1_capture.sv \
//     hdl/video/shr_attribute_plane.sv \
//     boards/a2n20v2-GS/tests/shr_attribute_palette_suppression_tb.sv
// vvp /tmp/shr_attribute_palette_suppression_tb.out

module shr_attribute_palette_suppression_tb;

    logic clk = 1'b0;
    logic reset_n = 1'b0;
    logic system_reset_n = 1'b1;

    logic text_enable = 1'b1;
    logic [2:0] text_format = 3'b110;
    logic text_draw_page = 1'b0;
    logic status_write = 1'b0;
    logic [7:0] status_write_data = 8'd0;

    logic bus_m2b0 = 1'b0;
    logic bus_rw_n = 1'b1;
    logic [15:0] bus_addr = 16'd0;
    logic [7:0] bus_data = 8'd0;
    logic bus_data_in_strobe = 1'b0;

    wire text_capture_armed;
    wire text_write_request;
    wire [20:0] text_write_word_address;
    wire [31:0] text_write_data;
    wire [3:0] text_write_byte_enable;

    logic port_enable = 1'b1;
    logic attribute_write = 1'b1;
    logic write_page0 = 1'b1;
    logic line_request = 1'b0;
    logic line_bank = 1'b0;
    logic [7:0] line_number = 8'd0;
    logic prefetch_request = 1'b0;
    logic prefetch_bank = 1'b0;
    logic [7:0] prefetch_line = 8'd1;
    logic [5:0] line_word_address = 6'd0;
    logic [8:0] palette_index = 9'd0;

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

    always #5 clk = ~clk;

    enhanced_text_e1_capture text_capture_dut (
        .clk_i(clk),
        .reset_n_i(reset_n),
        .system_reset_n_i(system_reset_n),
        .text_enable_i(text_enable),
        .format_i(text_format),
        .draw_page_i(text_draw_page),
        .status_write_i(status_write),
        .status_write_data_i(status_write_data),
        .bus_m2b0_i(bus_m2b0),
        .bus_rw_n_i(bus_rw_n),
        .bus_addr_i(bus_addr),
        .bus_data_i(bus_data),
        .bus_data_in_strobe_i(bus_data_in_strobe),
        .capture_armed_o(text_capture_armed),
        .write_request_o(text_write_request),
        .write_word_address_o(text_write_word_address),
        .write_data_o(text_write_data),
        .write_byte_enable_o(text_write_byte_enable)
    );

    shr_attribute_plane attribute_dut (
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
        .capture_disable_i(text_capture_armed),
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

    task automatic check(
        input logic condition,
        input string message
    );
        if (condition !== 1'b1) begin
            $error("%s", message);
            failures = failures + 1;
        end
    endtask

    task automatic write_status(
        input logic [7:0] value
    );
        begin
            @(negedge clk);
            status_write_data = value;
            status_write = 1'b1;
            @(posedge clk);
            #1;
            @(negedge clk);
            status_write = 1'b0;
            status_write_data = 8'd0;
            #1;
        end
    endtask

    task automatic write_e1_byte(
        input logic [15:0] address,
        input logic [7:0] value,
        input logic expect_text_request
    );
        begin
            @(negedge clk);
            bus_m2b0 = 1'b1;
            bus_rw_n = 1'b0;
            bus_addr = address;
            bus_data = value;
            bus_data_in_strobe = 1'b1;
            #1;
            check(text_write_request == expect_text_request,
                $sformatf(
                    "text request mismatch for E1:$%04h", address
                ));
            @(posedge clk);
            #1;
            @(negedge clk);
            bus_m2b0 = 1'b0;
            bus_rw_n = 1'b1;
            bus_addr = 16'd0;
            bus_data = 8'd0;
            bus_data_in_strobe = 1'b0;
            #1;
        end
    endtask

    task automatic expect_palette(
        input logic [8:0] index,
        input logic [11:0] expected,
        input string message
    );
        begin
            @(negedge clk);
            palette_index = index;
            @(posedge clk);
            #1;
            check(palette_rgb == expected, message);
        end
    endtask

    initial begin
        repeat (3) @(posedge clk);
        @(negedge clk);
        reset_n = 1'b1;
        @(posedge clk);
        #1;
        check(!text_capture_armed,
            "device reset did not leave text capture disarmed");
        check(ports_idle,
            "attribute ports were not idle after reset");

        // Establish known values in both palette banks through the ordinary
        // E1 palette observer while planar text capture is disarmed.
        write_page0 = 1'b1;
        write_e1_byte(16'h9E00, 8'h5A, 1'b0);
        write_e1_byte(16'h9E01, 8'h0C, 1'b0);
        expect_palette(9'd0, 12'hC5A,
            "page-0 palette entry 0 seed failed");

        // $9E8E/$9E8F are both normal palette bytes and the final two bytes
        // of the 32,400-byte 240x135 E1 text plane.
        write_e1_byte(16'h9E8E, 8'h7B, 1'b0);
        write_e1_byte(16'h9E8F, 8'h0D, 1'b0);
        expect_palette(9'd71, 12'hD7B,
            "page-0 palette overlap-tail seed failed");

        write_page0 = 1'b0;
        write_e1_byte(16'h9E00, 8'h66, 1'b0);
        write_e1_byte(16'h9E01, 8'h0B, 1'b0);
        expect_palette(9'd256, 12'hB66,
            "page-1 palette entry 0 seed failed");
        expect_palette(9'd0, 12'hC5A,
            "page-1 seed disturbed page-0 palette");

        // Character capture in 240x135 mode consumes the overlapping bytes
        // as text cells. Its armed output must suppress both palette banks.
        write_page0 = 1'b1;
        write_status(8'h80);
        check(text_capture_armed,
            "240x135 character capture did not arm");

        write_e1_byte(16'h9E00, 8'hA5, 1'b1);
        write_e1_byte(16'h9E01, 8'h03, 1'b1);
        write_e1_byte(16'h9E8E, 8'h24, 1'b1);
        write_e1_byte(16'h9E8F, 8'h01, 1'b1);
        expect_palette(9'd0, 12'hC5A,
            "armed text capture corrupted palette entry 0");
        expect_palette(9'd71, 12'hD7B,
            "armed text capture corrupted palette overlap tail");

        write_page0 = 1'b0;
        write_e1_byte(16'h9E00, 8'h99, 1'b1);
        write_e1_byte(16'h9E01, 8'h02, 1'b1);
        expect_palette(9'd256, 12'hB66,
            "armed text capture corrupted page-1 palette");

        // The same suppression signal must stop the legacy packed-attribute
        // queue from observing an overlapping E1 upload cycle.
        write_e1_byte(16'h2000, 8'hE1, 1'b1);
        repeat (3) @(posedge clk);
        #1;
        check(!write_wr,
            "attribute queue issued a write during text capture");
        check(write_drops == 8'd0,
            "attribute queue reported a drop during suppressed capture");
        check(ports_idle,
            "attribute ports became busy during suppressed text capture");

        // Disarming restores the ordinary palette observer immediately.
        write_status(8'h00);
        check(!text_capture_armed,
            "text capture did not disarm before palette restore");
        write_page0 = 1'b1;
        write_e1_byte(16'h9E00, 8'hA5, 1'b0);
        write_e1_byte(16'h9E01, 8'h03, 1'b0);
        expect_palette(9'd0, 12'h3A5,
            "palette observer did not resume after text disarm");
        write_e1_byte(16'h9E8E, 8'h24, 1'b0);
        write_e1_byte(16'h9E8F, 8'h01, 1'b0);
        expect_palette(9'd71, 12'h124,
            "palette overlap tail did not resume after text disarm");

        write_page0 = 1'b0;
        write_e1_byte(16'h9E00, 8'h99, 1'b0);
        write_e1_byte(16'h9E01, 8'h02, 1'b0);
        expect_palette(9'd256, 12'h299,
            "page-1 palette observer did not resume after disarm");

        if (failures == 0) begin
            $display(
                "PASS: planar text capture suppresses SHR attribute palette"
            );
            $finish;
        end

        $fatal(
            1,
            "FAIL: %0d attribute palette-suppression check(s) failed",
            failures
        );
    end

endmodule
