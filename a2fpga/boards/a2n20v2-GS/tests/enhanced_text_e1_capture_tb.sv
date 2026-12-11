`timescale 1ns / 1ps

// From the repository root:
// iverilog -g2012 -s enhanced_text_e1_capture_tb \
//     -o /tmp/enhanced_text_e1_capture_tb.out \
//     hdl/video/enhanced_text_e1_capture.sv \
//     boards/a2n20v2-GS/tests/enhanced_text_e1_capture_tb.sv
// vvp /tmp/enhanced_text_e1_capture_tb.out

module enhanced_text_e1_capture_tb;

    localparam logic [20:0] PAGE0_WORD_BASE = 21'h020000;
    localparam logic [20:0] PAGE1_WORD_BASE = 21'h030000;
    localparam logic [20:0] OVERLAY_PAGE0_WORD_BASE = 21'h050000;
    localparam logic [20:0] OVERLAY_PAGE1_WORD_BASE = 21'h058000;

    localparam logic [2:0] MODE_INDEXED          = 3'b000;
    localparam logic [2:0] MODE_TEXT_40X24       = 3'b001;
    localparam logic [2:0] MODE_TEXT_80X24       = 3'b010;
    localparam logic [2:0] MODE_TEXT_80X45       = 3'b011;
    localparam logic [2:0] MODE_INDEXED_AUTO     = 3'b100;
    localparam logic [2:0] MODE_TEXT_120X67      = 3'b101;
    localparam logic [2:0] MODE_TEXT_240X135     = 3'b110;
    localparam logic [2:0] MODE_RESERVED         = 3'b111;

    localparam logic [7:0] ARM_CHARACTER = 8'h80;
    localparam logic [7:0] ARM_PAIRED    = 8'h90;
    localparam logic [7:0] ARM_PACKED    = 8'hA0;
    localparam logic [7:0] ARM_FG8       = 8'hB0;
    localparam logic [7:0] ARM_BG8       = 8'hC0;
    localparam logic [7:0] ARM_FLAGS     = 8'hD0;

    logic clk = 1'b0;
    logic reset_n = 1'b0;
    logic system_reset_n = 1'b1;

    logic text_enable = 1'b1;
    logic overlay_store = 1'b0;
    logic [2:0] format = MODE_TEXT_40X24;
    logic draw_page = 1'b0;
    logic status_write = 1'b0;
    logic [7:0] status_write_data = 8'd0;

    logic bus_m2b0 = 1'b0;
    logic bus_rw_n = 1'b1;
    logic [15:0] bus_addr = 16'd0;
    logic [7:0] bus_data = 8'd0;
    logic bus_data_in_strobe = 1'b0;

    wire capture_armed;
    wire write_request;
    wire [20:0] write_word_address;
    wire [31:0] write_data;
    wire [3:0] write_byte_enable;

    integer failures = 0;
    integer page_number;

    always #5 clk = ~clk;

    enhanced_text_e1_capture #(
        .PAGE0_WORD_BASE(PAGE0_WORD_BASE),
        .PAGE1_WORD_BASE(PAGE1_WORD_BASE),
        .OVERLAY_PAGE0_WORD_BASE(OVERLAY_PAGE0_WORD_BASE),
        .OVERLAY_PAGE1_WORD_BASE(OVERLAY_PAGE1_WORD_BASE)
    ) dut (
        .clk_i(clk),
        .reset_n_i(reset_n),
        .system_reset_n_i(system_reset_n),
        .text_enable_i(text_enable),
        .overlay_store_i(overlay_store),
        .format_i(format),
        .draw_page_i(draw_page),
        .status_write_i(status_write),
        .status_write_data_i(status_write_data),
        .bus_m2b0_i(bus_m2b0),
        .bus_rw_n_i(bus_rw_n),
        .bus_addr_i(bus_addr),
        .bus_data_i(bus_data),
        .bus_data_in_strobe_i(bus_data_in_strobe),
        .capture_armed_o(capture_armed),
        .write_request_o(write_request),
        .write_word_address_o(write_word_address),
        .write_data_o(write_data),
        .write_byte_enable_o(write_byte_enable)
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

    task automatic clear_bus;
        begin
            bus_m2b0 = 1'b0;
            bus_rw_n = 1'b1;
            bus_addr = 16'd0;
            bus_data = 8'd0;
            bus_data_in_strobe = 1'b0;
            #1;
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

    task automatic drive_e1_write(
        input logic [15:0] address,
        input logic [7:0] value
    );
        begin
            bus_m2b0 = 1'b1;
            bus_rw_n = 1'b0;
            bus_addr = address;
            bus_data = value;
            bus_data_in_strobe = 1'b1;
            #1;
        end
    endtask

    task automatic expect_request(
        input logic [14:0] plane_offset,
        input logic [14:0] expected_cell_offset,
        input logic [7:0] value,
        input logic [31:0] expected_data,
        input logic [3:0] expected_byte_enable,
        input string message
    );
        logic [20:0] expected_base;
        begin
            expected_base = overlay_store ?
                (draw_page ?
                 OVERLAY_PAGE1_WORD_BASE : OVERLAY_PAGE0_WORD_BASE) :
                (draw_page ? PAGE1_WORD_BASE : PAGE0_WORD_BASE);
            drive_e1_write(
                16'h2000 + {1'b0, plane_offset},
                value
            );
            check(capture_armed,
                $sformatf("%s: capture was not armed", message));
            check(write_request,
                $sformatf("%s: write request was missing", message));
            check(write_word_address ==
                  expected_base + {6'd0, expected_cell_offset},
                $sformatf("%s: word address mismatch", message));
            check(write_data == expected_data,
                $sformatf("%s: write data mismatch", message));
            check(write_byte_enable == expected_byte_enable,
                $sformatf("%s: byte enable mismatch", message));
            clear_bus();
        end
    endtask

    task automatic expect_repeated_request(
        input logic [14:0] plane_offset,
        input logic [14:0] expected_cell_offset,
        input logic [7:0] value,
        input logic [3:0] expected_byte_enable,
        input string message
    );
        begin
            expect_request(
                plane_offset,
                expected_cell_offset,
                value,
                {value, value, value, value},
                expected_byte_enable,
                message
            );
        end
    endtask

    task automatic expect_no_request_at(
        input logic [15:0] address,
        input string message
    );
        begin
            drive_e1_write(address, 8'hD7);
            check(!write_request,
                $sformatf("%s: unexpected write request", message));
            check(write_byte_enable == 4'b0000,
                $sformatf("%s: byte enable was nonzero", message));
            clear_bus();
        end
    endtask

    task automatic check_mode(
        input logic [2:0] checked_format,
        input logic [15:0] cell_count,
        input string mode_name
    );
        logic [14:0] last_cell;
        logic [14:0] first_invalid_cell;
        logic [14:0] paired_last_byte;
        logic [14:0] paired_first_invalid;
        begin
            format = checked_format;
            text_enable = 1'b1;
            last_cell = cell_count - 16'd1;
            first_invalid_cell = cell_count;
            paired_last_byte = (cell_count << 1) - 16'd1;
            paired_first_invalid = cell_count << 1;

            for (page_number = 0;
                 page_number < 2;
                 page_number = page_number + 1) begin
                draw_page = page_number[0];

                write_status(ARM_CHARACTER);
                check(capture_armed,
                    $sformatf("%s page %0d character target did not arm",
                        mode_name, page_number));
                expect_repeated_request(
                    15'd0, 15'd0, 8'h81, 4'b0001,
                    $sformatf("%s page %0d character first",
                        mode_name, page_number));
                expect_repeated_request(
                    last_cell, last_cell, 8'hFE, 4'b0001,
                    $sformatf("%s page %0d character last",
                        mode_name, page_number));
                expect_no_request_at(
                    16'h2000 + {1'b0, first_invalid_cell},
                    $sformatf("%s page %0d character first invalid",
                        mode_name, page_number));

                write_status(ARM_PAIRED);
                check(capture_armed,
                    $sformatf("%s page %0d paired target did not arm",
                        mode_name, page_number));
                if (checked_format == MODE_TEXT_240X135) begin
                    expect_no_request_at(
                        16'h2000,
                        $sformatf("%s page %0d paired first was accepted",
                            mode_name, page_number));
                    expect_no_request_at(
                        16'h2000 + {1'b0, last_cell},
                        $sformatf("%s page %0d paired middle was accepted",
                            mode_name, page_number));
                    expect_no_request_at(
                        16'h9FFF,
                        $sformatf("%s page %0d paired E1 end was accepted",
                            mode_name, page_number));
                end else begin
                    expect_repeated_request(
                        15'd0, 15'd0, 8'h12, 4'b0010,
                        $sformatf("%s page %0d paired FG first",
                            mode_name, page_number));
                    expect_repeated_request(
                        15'd1, 15'd0, 8'h34, 4'b0100,
                        $sformatf("%s page %0d paired BG first",
                            mode_name, page_number));
                    expect_repeated_request(
                        paired_last_byte, last_cell, 8'hE7, 4'b0100,
                        $sformatf("%s page %0d paired BG last",
                            mode_name, page_number));
                    expect_no_request_at(
                        16'h2000 + {1'b0, paired_first_invalid},
                        $sformatf("%s page %0d paired first invalid",
                            mode_name, page_number));
                end

                write_status(ARM_PACKED);
                check(capture_armed,
                    $sformatf("%s page %0d packed target did not arm",
                        mode_name, page_number));
                expect_request(
                    15'd0, 15'd0, 8'hA5, 32'h0005_0A00, 4'b0110,
                    $sformatf("%s page %0d packed first",
                        mode_name, page_number));
                expect_request(
                    last_cell, last_cell, 8'h3C,
                    32'h000C_0300, 4'b0110,
                    $sformatf("%s page %0d packed last",
                        mode_name, page_number));
                expect_no_request_at(
                    16'h2000 + {1'b0, first_invalid_cell},
                    $sformatf("%s page %0d packed first invalid",
                        mode_name, page_number));

                write_status(ARM_FG8);
                check(capture_armed,
                    $sformatf("%s page %0d FG8 target did not arm",
                        mode_name, page_number));
                expect_repeated_request(
                    15'd0, 15'd0, 8'h56, 4'b0010,
                    $sformatf("%s page %0d FG8 first",
                        mode_name, page_number));
                expect_repeated_request(
                    last_cell, last_cell, 8'hA9, 4'b0010,
                    $sformatf("%s page %0d FG8 last",
                        mode_name, page_number));
                expect_no_request_at(
                    16'h2000 + {1'b0, first_invalid_cell},
                    $sformatf("%s page %0d FG8 first invalid",
                        mode_name, page_number));

                write_status(ARM_BG8);
                check(capture_armed,
                    $sformatf("%s page %0d BG8 target did not arm",
                        mode_name, page_number));
                expect_repeated_request(
                    15'd0, 15'd0, 8'h67, 4'b0100,
                    $sformatf("%s page %0d BG8 first",
                        mode_name, page_number));
                expect_repeated_request(
                    last_cell, last_cell, 8'hBA, 4'b0100,
                    $sformatf("%s page %0d BG8 last",
                        mode_name, page_number));
                expect_no_request_at(
                    16'h2000 + {1'b0, first_invalid_cell},
                    $sformatf("%s page %0d BG8 first invalid",
                        mode_name, page_number));

                write_status(ARM_FLAGS);
                check(capture_armed,
                    $sformatf("%s page %0d flags target did not arm",
                        mode_name, page_number));
                expect_repeated_request(
                    15'd0, 15'd0, 8'h01, 4'b1000,
                    $sformatf("%s page %0d flags first",
                        mode_name, page_number));
                expect_repeated_request(
                    last_cell, last_cell, 8'h80, 4'b1000,
                    $sformatf("%s page %0d flags last",
                        mode_name, page_number));
                expect_no_request_at(
                    16'h2000 + {1'b0, first_invalid_cell},
                    $sformatf("%s page %0d flags first invalid",
                        mode_name, page_number));
            end
        end
    endtask

    initial begin
        clear_bus();
        repeat (3) @(posedge clk);
        @(negedge clk);
        reset_n = 1'b1;
        @(posedge clk);
        #1;
        check(!capture_armed, "device reset did not leave capture disarmed");

        // The six documented status encodings cover every target and both
        // draw pages. Each mode check also proves its exact upper bound.
        check_mode(MODE_TEXT_40X24, 16'd960, "40x24");
        check_mode(MODE_TEXT_80X24, 16'd1920, "80x24");
        check_mode(MODE_TEXT_80X45, 16'd3600, "80x45");
        check_mode(MODE_TEXT_120X67, 16'd8040, "120x67");
        check_mode(MODE_TEXT_240X135, 16'd32400, "240x135");

        // Overlay uploads use the same plane formats and bounds but land in
        // their own two SDRAM pages, leaving both graphics pages untouched.
        overlay_store = 1'b1;
        format = MODE_TEXT_80X45;
        draw_page = 1'b0;
        write_status(ARM_CHARACTER);
        expect_repeated_request(
            15'd0, 15'd0, 8'h41, 4'b0001,
            "overlay page 0 character first");
        draw_page = 1'b1;
        write_status(ARM_FLAGS);
        expect_repeated_request(
            15'd3599, 15'd3599, 8'h06, 4'b1000,
            "overlay page 1 flags last");
        overlay_store = 1'b0;

        // The largest valid planes stop at $9E8F. The remaining E1 bytes and
        // both bytes outside the global aperture must be rejected.
        format = MODE_TEXT_240X135;
        draw_page = 1'b0;
        write_status(ARM_CHARACTER);
        expect_no_request_at(16'h9E90,
            "240x135 byte immediately after final cell");
        expect_no_request_at(16'h9FFF,
            "240x135 unused E1 tail");
        expect_no_request_at(16'h1FFF,
            "address below E1 text aperture");
        expect_no_request_at(16'hA000,
            "address above E1 text aperture");

        // Only a strobed E1 write qualifies. Ordinary main-bank writes,
        // reads, and unstrobed cycles must never become text updates.
        format = MODE_TEXT_80X45;
        write_status(ARM_CHARACTER);
        bus_addr = 16'h2000;
        bus_data = 8'h99;
        bus_rw_n = 1'b0;
        bus_data_in_strobe = 1'b1;
        bus_m2b0 = 1'b0;
        #1;
        check(!write_request, "main-bank write was captured as E1 text");
        bus_m2b0 = 1'b1;
        bus_rw_n = 1'b1;
        #1;
        check(!write_request, "E1 read was captured as E1 text");
        bus_rw_n = 1'b0;
        bus_data_in_strobe = 1'b0;
        #1;
        check(!write_request, "unstrobed E1 write was captured");
        clear_bus();

        // Non-text format encodings have a zero cell count even if their
        // caller mistakenly leaves text_enable asserted.
        write_status(ARM_CHARACTER);
        format = MODE_INDEXED;
        expect_no_request_at(16'h2000, "indexed format");
        format = MODE_INDEXED_AUTO;
        expect_no_request_at(16'h2000, "indexed-auto format");
        format = MODE_RESERVED;
        expect_no_request_at(16'h2000, "reserved format");

        // Arm commands are exact. In particular, a status readback value with
        // busy/queued bits set must not accidentally become a capture command.
        // Encodings above target $D0 are invalid and must also disarm.
        format = MODE_TEXT_40X24;
        write_status(8'h8F);
        check(!capture_armed, "non-exact target $8F armed capture");
        expect_no_request_at(16'h2000, "E1 write after $8F");
        write_status(8'h81);
        check(!capture_armed, "non-exact target $81 armed capture");
        write_status(8'hC1);
        check(!capture_armed, "status-like value $C1 armed capture");
        write_status(8'hD0);
        check(capture_armed, "flags target $D0 did not arm");
        expect_repeated_request(
            15'd0, 15'd0, 8'h01, 4'b1000,
            "flags target after exact $D0");
        write_status(8'hE0);
        check(!capture_armed, "invalid target $E0 armed capture");
        write_status(8'hF0);
        check(!capture_armed, "invalid target $F0 armed capture");

        // Every status write without bit 7 is an explicit disarm, including
        // the normal $C0BE=$01 write used to clear the queue-drop diagnostic.
        write_status(ARM_FG8);
        check(capture_armed, "FG8 target did not arm before disarm checks");
        write_status(8'h01);
        check(!capture_armed, "$C0BE=$01 did not disarm capture");
        expect_no_request_at(16'h2000,
            "E1 write after $C0BE=$01 disarm");
        write_status(ARM_BG8);
        write_status(8'h00);
        check(!capture_armed, "$C0BE=$00 did not disarm capture");

        // Dropping text_enable releases capture immediately and clears the
        // stored target on the following clock. A status write while text is
        // disabled cannot leave a latent arm for a later mode.
        write_status(ARM_PACKED);
        check(capture_armed, "packed target did not arm before text disable");
        text_enable = 1'b0;
        #1;
        check(!capture_armed,
            "text disable did not immediately release capture");
        write_status(ARM_CHARACTER);
        check(!capture_armed,
            "status write armed capture while text was disabled");
        text_enable = 1'b1;
        @(posedge clk);
        #1;
        check(!capture_armed,
            "capture rearmed when text was re-enabled");

        // Apple system reset synchronously clears the arm and wins over a
        // simultaneous status write. It remains disarmed after reset release.
        write_status(ARM_CHARACTER);
        check(capture_armed,
            "character target did not arm before system reset");
        @(negedge clk);
        system_reset_n = 1'b0;
        status_write = 1'b1;
        status_write_data = ARM_BG8;
        @(posedge clk);
        #1;
        check(!capture_armed, "system reset did not clear capture");
        @(negedge clk);
        status_write = 1'b0;
        status_write_data = 8'd0;
        system_reset_n = 1'b1;
        @(posedge clk);
        #1;
        check(!capture_armed,
            "capture armed after system-reset release");

        // Device reset is asynchronous and must release capture without
        // waiting for another clock edge.
        write_status(ARM_BG8);
        check(capture_armed,
            "BG8 target did not arm before device reset");
        @(negedge clk);
        reset_n = 1'b0;
        #1;
        check(!capture_armed,
            "device reset did not asynchronously release capture");
        reset_n = 1'b1;
        @(posedge clk);
        #1;
        check(!capture_armed,
            "capture armed after device-reset release");

        if (failures == 0) begin
            $display(
                "PASS: enhanced text E1 capture targets, bounds, and reset"
            );
            $finish;
        end

        $fatal(1, "FAIL: %0d E1 capture check(s) failed", failures);
    end

endmodule
