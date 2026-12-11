`timescale 1ns/1ps

// From the repository root:
// iverilog -g2012 -s indexed_framebuffer_reset_tb \
//     -o /tmp/indexed_framebuffer_reset_tb.out \
//     hdl/bus/a2bus_if.sv hdl/memory/mem_port_if.sv \
//     hdl/video/enhanced_text_map.sv \
//     hdl/video/enhanced_text_e1_capture.sv \
//     hdl/video/indexed_framebuffer_blitter.sv \
//     hdl/video/indexed_framebuffer_720p.sv \
//     boards/a2n20v2-GS/tests/indexed_framebuffer_reset_tb.sv
// vvp /tmp/indexed_framebuffer_reset_tb.out

module indexed_framebuffer_reset_tb;

    logic clk = 1'b0;
    logic clk_pixel = 1'b0;
    logic rst_n = 1'b0;
    wire mode_enable;
    wire ports_idle;
    wire [7:0] data_out;
    wire read_enable;
    wire [7:0] write_drops;
    wire e1_text_capture_armed;
    wire [7:0] r;
    wire [7:0] g;
    wire [7:0] b;
    logic [10:0] hdmi_cx = 11'd0;
    logic [9:0] hdmi_cy = 10'd0;
    integer failures = 0;
    localparam logic [31:0] OVERLAY_ROW0_POISON = 32'h0300_e033;
    integer tagged_read_count = 0;
    integer tagged_overlay_read_count = 0;
    integer tagged_overlay_lines_completed = 0;
    logic tagged_overlay_sequence_active = 1'b0;
    logic [8:0] tagged_overlay_sequence_line = 9'd0;
    logic [7:0] tagged_overlay_expected_word = 8'd0;
    logic missing_overlay_ready_probe_r = 1'b0;
    logic missing_overlay_ready_seen = 1'b0;

    a2bus_if a2bus();
    mem_port_if #(
        .PORT_ADDR_WIDTH(21),
        .DATA_WIDTH(32),
        .DQM_WIDTH(4),
        .PORT_OUTPUT_WIDTH(32)
    ) write_port();
    mem_port_if #(
        .PORT_ADDR_WIDTH(21),
        .DATA_WIDTH(32),
        .DQM_WIDTH(4),
        .PORT_OUTPUT_WIDTH(32)
    ) read_port();

    always #5 clk = ~clk;
    always #3 clk_pixel = ~clk_pixel;
    assign a2bus.clk_logic = clk;
    assign a2bus.clk_pixel = clk_pixel;

    // A missing overlay row is transparent, not a reason to blank an
    // otherwise ready graphics pixel. Sample the exact compositor condition
    // on one pixel edge and verify the registered stage on the next half
    // cycle, after nonblocking assignments have settled.
    always @(posedge clk_pixel) begin
        missing_overlay_ready_probe_r <= rst_n &&
            dut.overlay_p0_r && dut.overlay_pixel_active_w &&
            dut.requested_pixel_ready_w &&
            !dut.overlay_requested_pixel_ready_w;
    end

    always @(negedge clk_pixel) begin
        if (missing_overlay_ready_probe_r) begin
            check(dut.ready_s1_r,
                "missing overlay row deasserted graphics pixel readiness");
            check(!dut.overlay_s1_r,
                "missing overlay row selected stale overlay cell data");
            missing_overlay_ready_seen = 1'b1;
        end
    end

    indexed_framebuffer_720p dut (
        .clk(clk),
        .clk_pixel(clk_pixel),
        .rst_n(rst_n),
        .port_enable_i(mode_enable),
        .access_enable_i(1'b1),
        .a2bus_if(a2bus),
        .fb_write_port(write_port),
        .fb_read_port(read_port),
        .hdmi_cx(hdmi_cx),
        .hdmi_cy(hdmi_cy),
        .r_o(r),
        .g_o(g),
        .b_o(b),
        .mode_enable_o(mode_enable),
        .data_o(data_out),
        .rd_en_o(read_enable),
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

    task automatic write_register(
        input logic [15:0] address,
        input logic [7:0] value
    );
        begin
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
        end
    endtask

    task automatic check_card_vblank_status(
        input logic [9:0] scan_y,
        input logic expected
    );
        begin
            hdmi_cy = scan_y;
            // Allow the pixel Gray code, two synchronizers, and the stable
            // decoded-coordinate filter to reach the logic/status domain.
            repeat (8) @(posedge clk);
            @(negedge clk);
            a2bus.phi0 = 1'b1;
            a2bus.m2sel_n = 1'b0;
            a2bus.rw_n = 1'b1;
            a2bus.addr = 16'hc0be;
            #1;
            check(read_enable,
                "indexed status read did not enable the data bus");
            check(data_out[2] === expected,
                "indexed status bit 2 did not match HDMI VBL");
            @(negedge clk);
            a2bus.phi0 = 1'b0;
            a2bus.m2sel_n = 1'b1;
            a2bus.addr = 16'd0;
        end
    endtask

    task automatic write_e1_byte(
        input logic [15:0] address,
        input logic [7:0] value
    );
        begin
            @(negedge clk);
            a2bus.m2b0 = 1'b1;
            a2bus.rw_n = 1'b0;
            a2bus.addr = address;
            a2bus.data = value;
            a2bus.data_in_strobe = 1'b1;
            @(posedge clk);
            #1;
            @(negedge clk);
            a2bus.m2b0 = 1'b0;
            a2bus.rw_n = 1'b1;
            a2bus.addr = 16'd0;
            a2bus.data_in_strobe = 1'b0;
        end
    endtask

    task automatic service_overlay_row0;
        integer word_index;
        logic [20:0] expected_address;
        logic [31:0] expected_word;
        begin
            for (word_index = 0; word_index < 80;
                 word_index = word_index + 1) begin
                wait (read_port.rd && dut.overlay_read_accept_w);
                #1;
                expected_address = 21'h050000 + word_index[20:0];
                check(read_port.addr == expected_address,
                    "overlay row-0 fetch issued an incorrect address");
                check(dut.overlay_fetch_word_r == word_index[7:0],
                    "overlay row-0 fetch skipped or repeated a word");

                // Accept the request, then return one distinguishable word
                // on the following cycle.
                @(posedge clk);
                #1;
                check(dut.overlay_fetch_state_r == 3'd3,
                    "overlay row-0 request did not enter FETCH_WAIT");
                expected_word = 32'ha500_0000 | word_index;
                @(negedge clk);
                read_port.q = expected_word;
                read_port.ready = 1'b1;
                @(posedge clk);
                #1;
                check(dut.overlay_line_buffer[word_index] ==
                      expected_word,
                    "overlay row-0 response did not update its line word");
                if (word_index != 79)
                    check(!dut.overlay_completed_even_valid_r,
                        "overlay row 0 became valid before word 79");
                @(negedge clk);
                read_port.ready = 1'b0;
            end
        end
    endtask

    function automatic [31:0] tagged_read_data(
        input logic [20:0] address
    );
        integer overlay_offset;
        integer overlay_row;
        integer overlay_column;
        logic [7:0] tagged_character;
        logic [7:0] tagged_foreground;
        begin
            if ((address >= 21'h050000) &&
                (address < 21'h050e10)) begin
                overlay_offset = address - 21'h050000;
                overlay_row = overlay_offset / 80;
                overlay_column = overlay_offset % 80;
                tagged_character = 8'ha0 | overlay_row[5:0];
                tagged_foreground = 8'h80 | overlay_column[6:0];
                return {
                    8'h03, 8'h00, tagged_foreground, tagged_character
                };
            end

            // Match a real background band from OVERLAY.SYSTEM. If a main
            // response is ever consumed by the overlay fetcher, it becomes a
            // screen full of raw "3" glyphs and reproduces the hardware fault.
            return 32'h3333_3333;
        end
    endfunction

    task automatic service_tagged_read;
        logic accepted_main;
        logic accepted_overlay;
        logic accepted_blitter;
        logic [20:0] accepted_address;
        logic [8:0] accepted_overlay_line;
        logic [7:0] accepted_overlay_word;
        logic [31:0] response_data;
        integer owner_count;
        integer response_delay;
        begin
            wait (read_port.rd);
            #1;
            accepted_main = dut.fetch_issue_w;
            accepted_overlay = dut.overlay_read_accept_w;
            accepted_blitter = dut.blitter_read_accept_w;
            accepted_address = read_port.addr;
            accepted_overlay_line = dut.overlay_fetch_line_r;
            accepted_overlay_word = dut.overlay_fetch_word_r;
            response_data = tagged_read_data(accepted_address);
            owner_count = accepted_main + accepted_overlay +
                accepted_blitter;
            response_delay = accepted_address[1:0] + 1;

            if (owner_count != 1)
                $display(
                    "TRACE: bad owner main=%b overlay=%b blitter=%b states=%0d/%0d addr=%h time=%0t",
                    accepted_main, accepted_overlay, accepted_blitter,
                    dut.fetch_state_r, dut.overlay_fetch_state_r,
                    accepted_address, $time
                );
            check(owner_count == 1,
                "framebuffer read request did not have exactly one owner");
            if (accepted_main) begin
                check(dut.overlay_fetch_state_r == 3'd0,
                    "main read was accepted while overlay row lock was held");
                check(!tagged_overlay_sequence_active,
                    "main read interrupted a consecutive overlay row");
            end
            if (accepted_overlay) begin
                check(accepted_address ==
                      (21'h050000 +
                       (accepted_overlay_line * 9'd80) +
                       accepted_overlay_word),
                    "overlay request address did not match its row/word tag");
                tagged_overlay_read_count =
                    tagged_overlay_read_count + 1;

                if (accepted_overlay_word == 8'd0) begin
                    check(!tagged_overlay_sequence_active,
                        "new overlay row began before prior row completed");
                    tagged_overlay_sequence_active = 1'b1;
                    tagged_overlay_sequence_line = accepted_overlay_line;
                    tagged_overlay_expected_word = 8'd0;
                end
                check(tagged_overlay_sequence_active,
                    "overlay row did not begin at word zero");
                check(accepted_overlay_line ==
                      tagged_overlay_sequence_line,
                    "overlay fetch changed rows before word 79");
                check(accepted_overlay_word ==
                      tagged_overlay_expected_word,
                    "overlay row skipped or repeated a word");
            end
            tagged_read_count = tagged_read_count + 1;

            // Let the accepted request enter WAIT, then vary response latency.
            @(posedge clk);
            #1;
            if (accepted_main)
                check(dut.fetch_state_r == 3'd3,
                    "main request did not retain ownership through WAIT");
            if (accepted_overlay)
                check(dut.overlay_fetch_state_r == 3'd3,
                    "overlay request did not retain ownership through WAIT");
            repeat (response_delay) @(posedge clk);

            @(negedge clk);
            read_port.q = response_data;
            read_port.ready = 1'b1;
            #1;
            if (accepted_main) begin
                check(dut.fetch_state_r == 3'd3,
                    "main response arrived without a main WAIT owner");
                check(dut.overlay_fetch_state_r != 3'd3,
                    "main and overlay simultaneously owned one response");
            end
            if (accepted_overlay) begin
                check(dut.overlay_fetch_state_r == 3'd3,
                    "overlay response arrived without an overlay WAIT owner");
                check(dut.fetch_state_r != 3'd3,
                    "overlay and main simultaneously owned one response");
            end

            @(posedge clk);
            #1;
            if (accepted_overlay) begin
                check(
                    dut.overlay_line_buffer[{
                        accepted_overlay_line[0],
                        accepted_overlay_word
                    }] == response_data,
                    "overlay response was written to the wrong tagged cell"
                );
                if (accepted_overlay_word == 8'd79) begin
                    check(
                        accepted_overlay_line[0] ?
                        dut.overlay_completed_odd_valid_r :
                        dut.overlay_completed_even_valid_r,
                        "overlay row was not valid after word 79"
                    );
                    tagged_overlay_sequence_active = 1'b0;
                    tagged_overlay_lines_completed =
                        tagged_overlay_lines_completed + 1;
                end else begin
                    check(
                        !(accepted_overlay_line[0] ?
                          dut.overlay_completed_odd_valid_r :
                          dut.overlay_completed_even_valid_r),
                        "overlay row became valid before word 79"
                    );
                    tagged_overlay_expected_word =
                        tagged_overlay_expected_word + 8'd1;
                end
            end
            @(negedge clk);
            read_port.ready = 1'b0;
        end
    endtask

    task automatic service_until_overlay_line(
        input logic [8:0] target_line
    );
        integer request_guard;
        integer column_index;
        logic target_valid;
        logic [8:0] target_completed;
        logic [20:0] expected_address;
        begin
            request_guard = 0;
            if (target_line[0]) begin
                target_valid = dut.overlay_completed_odd_valid_r;
                target_completed = dut.overlay_completed_odd_r;
            end else begin
                target_valid = dut.overlay_completed_even_valid_r;
                target_completed = dut.overlay_completed_even_r;
            end

            while (!target_valid || (target_completed != target_line)) begin
                service_tagged_read();
                request_guard = request_guard + 1;
                check(request_guard < 1000,
                    "tagged model timed out waiting for overlay line");
                if (request_guard >= 1000)
                    $fatal(1,
                        "tagged model stalled waiting for overlay line");
                if (target_line[0]) begin
                    target_valid = dut.overlay_completed_odd_valid_r;
                    target_completed = dut.overlay_completed_odd_r;
                end else begin
                    target_valid = dut.overlay_completed_even_valid_r;
                    target_completed = dut.overlay_completed_even_r;
                end
            end

            // Check the complete line, with a dedicated column-zero assertion
            // matching the persistent hardware artifact.
            for (column_index = 0; column_index < 80;
                 column_index = column_index + 1) begin
                expected_address = 21'h050000 +
                    (target_line * 9'd80) + column_index;
                check(
                    dut.overlay_line_buffer[{
                        target_line[0], column_index[7:0]
                    }] == tagged_read_data(expected_address),
                    "completed overlay line contains a foreign response"
                );
            end
            expected_address = 21'h050000 + (target_line * 9'd80);
            check(
                dut.overlay_line_buffer[{target_line[0], 8'd0}] ==
                tagged_read_data(expected_address),
                "overlay column zero captured graphics poison"
            );
        end
    endtask

    initial begin
        a2bus.system_reset_n = 1'b1;
        a2bus.device_reset_n = 1'b1;
        a2bus.phi0 = 1'b0;
        a2bus.phi0_posedge = 1'b0;
        a2bus.phi0_negedge = 1'b0;
        a2bus.phi1 = 1'b0;
        a2bus.phi1_posedge = 1'b0;
        a2bus.phi1_negedge = 1'b0;
        a2bus.clk_q3 = 1'b0;
        a2bus.clk_q3_posedge = 1'b0;
        a2bus.clk_q3_negedge = 1'b0;
        a2bus.clk_7M = 1'b0;
        a2bus.clk_7M_posedge = 1'b0;
        a2bus.clk_7M_negedge = 1'b0;
        a2bus.clk_14M_posedge = 1'b0;
        a2bus.rw_n = 1'b1;
        a2bus.addr = 16'd0;
        a2bus.m2sel_n = 1'b1;
        a2bus.m2b0 = 1'b0;
        a2bus.data = 8'd0;
        a2bus.data_in_strobe = 1'b0;
        a2bus.sw_gs = 1'b1;
        a2bus.extended_cycle = 1'b0;
        a2bus.control_inh_n = 1'b1;
        a2bus.control_irq_n = 1'b1;
        a2bus.control_rdy_n = 1'b1;
        a2bus.control_dma_n = 1'b1;
        a2bus.control_nmi_n = 1'b1;
        a2bus.control_reset_n = 1'b1;

        write_port.q = 32'd0;
        write_port.available = 1'b1;
        write_port.ready = 1'b0;
        read_port.q = 32'd0;
        read_port.available = 1'b1;
        read_port.ready = 1'b0;

        repeat (3) @(posedge clk);
        @(negedge clk);
        rst_n = 1'b1;

        // Cell flag bit 0 selects the raw 256-glyph font address. This exposes
        // the $40-$5F MouseText bank without changing legacy cell behavior.
        check(dut.text_font_address(8'h40, 1'b0, 3'd3) == 11'h003,
            "stable mapping changed for screen code $40");
        check(dut.text_font_address(8'h40, 1'b1, 3'd3) == 11'h203,
            "raw mapping did not expose first MouseText glyph");
        check(dut.text_font_address(8'h5F, 1'b1, 3'd7) == 11'h2FF,
            "raw mapping did not expose final MouseText glyph");
        check(dut.text_font_pixel(8'b1000_0000, 3'd7, 1'b0) == 1'b0,
            "legacy seven-pixel glyph exposed font bit 7");
        check(dut.text_font_pixel(8'b1000_0000, 3'd7, 1'b1) == 1'b1,
            "eight-pixel glyph flag did not expose font bit 7");

        // Check untouched initialized bytes before exercising the live write
        // port. This catches the Gowin primitive's least-significant-byte-
        // first INIT_RAM packing, including addresses beyond the first block.
`ifdef GW_IDE
        force dut.font_address_s3_r = 11'h000;
        repeat (2) @(posedge clk_pixel);
        check(dut.text_font_data_w[7:0] == 8'h1c,
            "Gowin font INIT byte 0 was packed incorrectly");
        force dut.font_address_s3_r = 11'h007;
        repeat (2) @(posedge clk_pixel);
        check(dut.text_font_data_w[7:0] == 8'h00,
            "Gowin font INIT glyph-0 final row was packed incorrectly");
        force dut.font_address_s3_r = 11'h608;
        repeat (2) @(posedge clk_pixel);
        check(dut.text_font_data_w[7:0] == 8'hf7,
            "Gowin font INIT glyph $C1 first row was packed incorrectly");
        force dut.font_address_s3_r = 11'h60f;
        repeat (2) @(posedge clk_pixel);
        check(dut.text_font_data_w[7:0] == 8'hff,
            "Gowin font INIT glyph $C1 final row was packed incorrectly");
        release dut.font_address_s3_r;
`else
        check(dut.text_font[11'h000] == 8'h1c,
            "behavioral font INIT byte 0 was incorrect");
        check(dut.text_font[11'h007] == 8'h00,
            "behavioral font INIT glyph-0 final row was incorrect");
        check(dut.text_font[11'h608] == 8'hf7,
            "behavioral font INIT glyph $C1 first row was incorrect");
        check(dut.text_font[11'h60f] == 8'hff,
            "behavioral font INIT glyph $C1 final row was incorrect");
`endif

        // The overlay command has a dedicated marker and does not collide
        // with exact $80 blitter packet reset. Page/format state is private
        // from the indexed graphics display and draw pages.
        write_register(16'hc0b0, 8'hc8);
        write_register(16'hc0b6, 8'hbb);
        check(dut.overlay_control_r == {2'b11, 3'b011},
            "overlay page/format command was not decoded");
        write_register(16'hc0b6, 8'h80);
        check(dut.overlay_control_r == {2'b11, 3'b011},
            "blitter packet reset changed overlay control");
        write_register(16'hc0b6, 8'h8f);
        check(dut.overlay_control_r == {2'b00, 3'b111},
            "overlay disable command was not decoded");

        // Burst overlay cell bytes through the registered E1 queue boundary,
        // then immediately disarm and change the overlay draw page. Every
        // transaction, especially the final byte, must retain its old page-0
        // address and arrive once in order.
        write_register(16'hc0b6, 8'h8b);
        write_register(16'hc0be, 8'h80);
        write_e1_byte(16'h2000, 8'h11);
        write_e1_byte(16'h2001, 8'h22);
        write_e1_byte(16'h2002, 8'h33);
        write_e1_byte(16'h2003, 8'h44);
        write_register(16'hc0be, 8'h00);
        write_register(16'hc0b6, 8'hbb);
        repeat (3) @(posedge clk);
        check(dut.wq_write_pointer_r == 4,
            "registered overlay burst lost or duplicated a byte");
        check(dut.wq_addr_r[0] == 21'h050000 &&
              dut.wq_addr_r[1] == 21'h050001 &&
              dut.wq_addr_r[2] == 21'h050002 &&
              dut.wq_addr_r[3] == 21'h050003,
            "overlay burst did not retain ordered page-0 addresses");
        check(dut.wq_data_r[0] == 32'h11111111 &&
              dut.wq_data_r[1] == 32'h22222222 &&
              dut.wq_data_r[2] == 32'h33333333 &&
              dut.wq_data_r[3] == 32'h44444444,
            "overlay burst data changed across the registered boundary");
        check(dut.wq_byte_en_r[0] == 4'b0001 &&
              dut.wq_byte_en_r[1] == 4'b0001 &&
              dut.wq_byte_en_r[2] == 4'b0001 &&
              dut.wq_byte_en_r[3] == 4'b0001,
            "overlay character burst used an incorrect byte lane");
        @(negedge clk);
        write_port.ready = 1'b1;
        repeat (12) @(posedge clk);
        @(negedge clk);
        write_port.ready = 1'b0;
        repeat (2) @(posedge clk);
        check(dut.wq_count_r == 0 && !dut.write_active_r,
            "overlay regression queue did not drain");
        write_register(16'hc0b6, 8'h8f);

        // Reproduce the hardware-only first-row failure with an unmistakable
        // inverse-'3' poison value in overlay line-buffer bank 0. A row
        // number and generation may compare equal after frame wrap, but an
        // invalid bank must neither suppress the VBL refill nor become
        // pixel-ready before every one of its 80 words has returned.
        hdmi_cy = 10'd720;
        repeat (8) @(posedge clk);
        write_register(16'hc0b6, 8'h8b);
        repeat (3) @(posedge clk);
        check(dut.overlay_display_config_active_r == 4'b0011,
            "overlay row-0 regression did not commit 80x45 page 0");
        check(!dut.overlay_completed_even_valid_r &&
              !dut.overlay_completed_odd_valid_r,
            "overlay config commit did not invalidate both banks");

        for (integer poison_index = 0; poison_index < 80;
             poison_index = poison_index + 1)
            dut.overlay_line_buffer[poison_index] =
                OVERLAY_ROW0_POISON;

        // Isolate the overlay port while retaining normal indexed display,
        // which is the only state in which the compositor is enabled.
        force dut.fetch_start_w = 1'b0;
        write_register(16'hc0b0, 8'h88);
        wait (dut.overlay_display_enable_w);
        wait (dut.overlay_fetch_state_r != 3'd0);
        check(!dut.overlay_completed_even_valid_r,
            "overlay row 0 remained valid when its refill started");

        // Even if stale row/generation markers compare equal, the pixel
        // domain must reject the poisoned bank while its synchronized valid
        // bit is clear.
        force dut.overlay_completed_even_sync2_r = 9'd0;
        force dut.overlay_completed_even_generation_sync2_r =
            dut.overlay_generation_pixel_r;
        force dut.overlay_completed_even_valid_sync2_r = 1'b0;
        #1;
        check(!dut.overlay_requested_pixel_ready_w,
            "invalid overlay row 0 was accepted as pixel-ready");
        release dut.overlay_completed_even_sync2_r;
        release dut.overlay_completed_even_generation_sync2_r;
        release dut.overlay_completed_even_valid_sync2_r;

        service_overlay_row0();
        check(dut.overlay_completed_even_valid_r,
            "overlay row 0 was not marked valid after word 79");
        check(dut.overlay_completed_even_r == 9'd0,
            "overlay row-0 completion recorded the wrong row");
        check(dut.overlay_completed_even_generation_r ==
              dut.overlay_config_toggle_r,
            "overlay row-0 completion recorded the wrong generation");
        repeat (4) @(posedge clk_pixel);
        check(dut.overlay_requested_pixel_ready_w,
            "completed overlay row 0 did not become pixel-ready");

        // Run the real main and overlay schedulers together. Hold acceptance
        // off only while the Gray-coded scan position settles, then release
        // the earlier fetch suppressor permanently. At overlay row 1, both
        // the current row and row 2 are absent; catch-up must fetch row 2,
        // never rewrite the currently displayed odd bank.
        @(negedge clk);
        read_port.available = 1'b0;
        hdmi_cy = 10'd16;
        release dut.fetch_start_w;
        wait (dut.overlay_scan_active_w &&
              (dut.overlay_scan_line_logic_w == 9'd1));
        #1;
        check(dut.overlay_current_line_missing_w,
            "overlay row-1 setup was not missing its current row");
        check(dut.overlay_next_line_needed_w,
            "missing current overlay row did not request its successor");
        check(dut.overlay_requested_line_w == 9'd2,
            "missing current overlay row requested itself instead of row 2");
        @(negedge clk);
        read_port.available = 1'b1;
        service_until_overlay_line(9'd2);
        check(dut.overlay_fetch_line_r == 9'd2,
            "overlay catch-up fetched current row 1 instead of next row 2");

        // Continue across parity changes. The tagged memory returns
        // $33333333 for every graphics request and unique row/column payloads
        // for overlay requests, so any owner leak becomes the exact inverse-3
        // hardware signature. The service task additionally proves each
        // overlay row owns the port continuously from word 0 through word 79.
        for (integer tagged_target_line = 3;
             tagged_target_line <= 5;
             tagged_target_line = tagged_target_line + 1) begin
            @(negedge clk);
            read_port.available = 1'b0;
            hdmi_cy = (tagged_target_line - 1) * 16;
            wait (dut.overlay_scan_active_w &&
                  (dut.overlay_scan_line_logic_w ==
                   tagged_target_line - 1));
            #1;
            check(dut.overlay_requested_line_w == tagged_target_line,
                "overlay prefetch selected the wrong next row");
            @(negedge clk);
            read_port.available = 1'b1;
            service_until_overlay_line(tagged_target_line[8:0]);
        end

        check(!tagged_overlay_sequence_active,
            "tagged overlay row sequence did not retire at word 79");
        check(tagged_overlay_lines_completed == 4,
            "tagged scheduler did not complete four whole overlay rows");
        check(tagged_overlay_read_count == 4 * 80,
            "tagged scheduler did not issue exactly 80 words per row");
        check(tagged_read_count > tagged_overlay_read_count,
            "concurrent scheduler never accepted a main graphics read");
        check(missing_overlay_ready_seen,
            "missing-overlay transparency condition was never exercised");

        // Return to VBL and the built-in pattern, then verify that disabling
        // the overlay clears validity. No new request can be accepted while
        // the scan coordinate and requested configuration settle.
        @(negedge clk);
        read_port.available = 1'b0;
        hdmi_cy = 10'd720;
        repeat (8) @(posedge clk);
        // The even main bank currently holds an active-screen row, so VBL
        // legitimately requests main row zero. Drain that already-started
        // row before asking the configuration commit to observe FETCH_IDLE.
        @(negedge clk);
        read_port.available = 1'b1;
        while (dut.fetch_state_r != 3'd0)
            service_tagged_read();
        read_port.available = 1'b0;
        write_register(16'hc0b0, 8'hc8);
        wait (dut.display_test_active_w);
        write_register(16'hc0b6, 8'h8f);
        repeat (3) @(posedge clk);
        check(!dut.overlay_completed_even_valid_r &&
              !dut.overlay_completed_odd_valid_r,
            "overlay disable did not invalidate both banks");
        read_port.available = 1'b1;
        hdmi_cy = 10'd0;
        repeat (8) @(posedge clk);

        // $C0BE=$E0 maps only E1:$2000-$27FF to the font RAM. Exercise a
        // consecutive-byte burst so the physical dual-clock block-RAM write
        // port cannot regress to a one-write-only CDC approximation.
        write_register(16'hc0be, 8'he0);
        check(e1_text_capture_armed,
            "writable-font E1 aperture did not arm");
        write_e1_byte(16'h2340, 8'ha0);
        write_e1_byte(16'h2341, 8'ha1);
        write_e1_byte(16'h2342, 8'ha2);
        write_e1_byte(16'h2343, 8'ha3);
        write_e1_byte(16'h2344, 8'ha4);
        write_e1_byte(16'h2345, 8'ha5);
        write_e1_byte(16'h2346, 8'ha6);
        write_e1_byte(16'h2347, 8'ha7);
        repeat (3) @(posedge clk_pixel);
`ifdef GW_IDE
        // Exercise the exact Gowin primitive used in hardware.
        force dut.font_address_s3_r = 11'h340;
        repeat (2) @(posedge clk_pixel);
        check(dut.text_font_data_w[7:0] == 8'ha0,
            "Gowin font RAM burst lost its first byte");
        force dut.font_address_s3_r = 11'h343;
        repeat (2) @(posedge clk_pixel);
        check(dut.text_font_data_w[7:0] == 8'ha3,
            "Gowin font RAM burst lost an interior byte");
        force dut.font_address_s3_r = 11'h345;
        repeat (2) @(posedge clk_pixel);
        check(dut.text_font_data_w[7:0] == 8'ha5,
            "Gowin font RAM burst wrote an incorrect byte");
        force dut.font_address_s3_r = 11'h347;
        repeat (2) @(posedge clk_pixel);
        check(dut.text_font_data_w[7:0] == 8'ha7,
            "Gowin font RAM burst lost its last byte");
        release dut.font_address_s3_r;
`else
        check(dut.text_font[11'h340] == 8'ha0,
            "writable-font burst lost its first byte");
        check(dut.text_font[11'h343] == 8'ha3,
            "writable-font burst lost an interior byte");
        check(dut.text_font[11'h345] == 8'ha5,
            "writable-font burst wrote an incorrect byte");
        check(dut.text_font[11'h347] == 8'ha7,
            "writable-font burst lost its last byte");
`endif
        write_register(16'hc0be, 8'h00);
        check(!e1_text_capture_armed,
            "writable-font E1 aperture did not disarm");

        // $C0BE[2] reports the card's synchronized 720p blanking state rather
        // than the independent IIgs $C019 vertical-blank signal.
        check_card_vblank_status(10'd719, 1'b0);
        check_card_vblank_status(10'd720, 1'b1);
        check_card_vblank_status(10'd749, 1'b1);
        check_card_vblank_status(10'd0, 1'b0);

        // Enable normal indexed scanout and wait until its first read has
        // actually been issued into the memory-port CDC.
        write_register(16'hc0b0, 8'h88);
        hdmi_cy = 10'd720;
        repeat (8) @(posedge clk);
        hdmi_cy = 10'd0;
        wait (read_port.rd === 1'b1);
        @(posedge clk);
        #1;
        check(!ports_idle, "accepted indexed read was not reported busy");

        // Apple reset changes the desired display immediately, but must not
        // cancel the accepted read or claim that the ports are idle.
        @(negedge clk);
        a2bus.system_reset_n = 1'b0;
        @(posedge clk);
        #1;
        check(!mode_enable, "Apple reset did not disable indexed display");
        check(!ports_idle,
            "Apple reset abandoned an accepted indexed read");

        @(negedge clk);
        read_port.q = 32'h0123_4567;
        read_port.ready = 1'b1;
        @(posedge clk);
        #1;
        check(ports_idle,
            "indexed read did not become idle after its ready response");
        @(negedge clk);
        read_port.ready = 1'b0;
        a2bus.system_reset_n = 1'b1;

        // Test-pattern mode suppresses scanout reads so the same check can
        // isolate an accepted write.
        write_register(16'hc0b0, 8'hc8);
        write_register(16'hc0b2, 8'h5a);
        wait (write_port.wr === 1'b1);
        #1;
        check(!ports_idle, "accepted indexed write was not reported busy");

        @(negedge clk);
        a2bus.system_reset_n = 1'b0;
        @(posedge clk);
        #1;
        check(!mode_enable, "Apple reset did not disable write test mode");
        check(write_port.wr && !ports_idle,
            "Apple reset abandoned an accepted indexed write");

        // Release reset before the delayed completion. The retained queue
        // count must not underflow when that completion finally arrives.
        @(negedge clk);
        a2bus.system_reset_n = 1'b1;
        @(posedge clk);
        #1;
        check(write_port.wr && !ports_idle,
            "indexed write was abandoned after reset release");

        @(negedge clk);
        write_port.ready = 1'b1;
        @(posedge clk);
        #1;
        check(!write_port.wr && ports_idle,
            "indexed write did not drain its ready response");

        if (failures == 0) begin
            $display(
                "PASS: overlay row validity, tagged scheduler, HDMI VBL, and reset drain"
            );
            $finish;
        end else begin
            $fatal(1, "FAIL: %0d indexed reset check(s) failed", failures);
        end
    end

endmodule
