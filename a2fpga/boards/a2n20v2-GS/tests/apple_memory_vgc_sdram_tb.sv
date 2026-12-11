`timescale 1ns/1ps

// From the repository root:
// Run with Verilator:
// $ verilator --binary --timing -Wall -Wno-fatal \
//     --top-module apple_memory_vgc_sdram_tb \
//     -Mdir /tmp/apple_memory_vgc_sdram_tb_obj \
//     hdl/bus/a2bus_if.sv hdl/memory/a2mem_if.sv \
//     hdl/memory/mem_port_if.sv hdl/support/sdpram32.sv \
//     hdl/memory/apple_memory_sdram.sv \
//     boards/a2n20v2-GS/tests/apple_memory_vgc_sdram_tb.sv
// /tmp/apple_memory_vgc_sdram_tb_obj/Vapple_memory_vgc_sdram_tb

module apple_memory_vgc_sdram_tb;

    localparam [20:0] VGC_AUX_BASE = 21'h018000;
    localparam [20:0] VGC_MAIN_BASE = 21'h01A000;
    localparam logic [20:0] SDRAM_LAST = 21'h01BFFF;

    logic clk = 1'b0;
    integer failures = 0;
    integer read_count = 0;
    integer video_ready_count = 0;
    integer vgc_ready_count = 0;
    logic [31:0] last_video_data = 32'd0;
    logic [31:0] last_vgc_data = 32'd0;
    logic main_seen_r = 1'b0;
    logic video_seen_r = 1'b0;
    logic [31:0] sdram [0:17'h1BFFF];
    logic [20:0] read_addr_log [0:15];

    logic [15:0] video_address = 16'd0;
    logic video_bank = 1'b0;
    logic video_rd = 1'b0;
    wire [31:0] video_data;
    wire video_ready;

    logic vgc_active = 1'b1;
    logic vgc_bank = 1'b1;
    logic vgc_main_linearize = 1'b0;
    logic vgc_write_page0 = 1'b0;
    logic vgc_aperture_only = 1'b0;
    logic vgc_capture_disable = 1'b0;
    logic [12:0] vgc_address = 13'd0;
    logic vgc_rd = 1'b0;
    wire [31:0] vgc_data;
    wire vgc_ready;
    wire [7:0] wq_drops;
    wire [7:0] aux_wr_cnt;
    wire [7:0] m2b0_wr_cnt;

    a2bus_if a2bus();
    a2mem_if a2mem();
    mem_port_if #(
        .PORT_ADDR_WIDTH(21),
        .DATA_WIDTH(32),
        .DQM_WIDTH(4),
        .PORT_OUTPUT_WIDTH(32)
    ) main_mem();
    mem_port_if #(
        .PORT_ADDR_WIDTH(21),
        .DATA_WIDTH(32),
        .DQM_WIDTH(4),
        .PORT_OUTPUT_WIDTH(32)
    ) video_mem();

    always #5 clk = ~clk;
    assign a2bus.clk_logic = clk;
    assign a2bus.clk_pixel = clk;

    apple_memory_sdram #(
        .VGC_MEMORY(1),
        .VGC_DUAL_BANK(1),
        .VGC_IN_SDRAM(1)
    ) dut (
        .a2bus_if(a2bus),
        .a2mem_if(a2mem),
        .main_mem_if(main_mem),
        .video_mem_if(video_mem),
        .video_address_i(video_address),
        .video_bank_i(video_bank),
        .video_rd_i(video_rd),
        .video_data_o(video_data),
        .video_ready_o(video_ready),
        .vgc_active_i(vgc_active),
        .vgc_bank_i(vgc_bank),
        .vgc_main_linearize_i(vgc_main_linearize),
        .vgc_write_page0_i(vgc_write_page0),
        .vgc_aperture_only_i(vgc_aperture_only),
        .vgc_capture_disable_i(vgc_capture_disable),
        .vgc_address_i(vgc_address),
        .vgc_rd_i(vgc_rd),
        .vgc_data_o(vgc_data),
        .vgc_ready_o(vgc_ready),
        .wq_drops_o(wq_drops),
        .aux_wr_cnt_o(aux_wr_cnt),
        .m2b0_wr_cnt_o(m2b0_wr_cnt)
    );

    task automatic check(input logic condition, input string message);
        if (condition !== 1'b1) begin
            $error("%s", message);
            failures = failures + 1;
        end
    endtask

    task automatic apply_sdram_write(
        input logic [20:0] address,
        input logic [31:0] data,
        input logic [3:0] byte_en
    );
        integer lane;
        begin
            for (lane = 0; lane < 4; lane = lane + 1) begin
                if (byte_en[lane])
                    sdram[address[16:0]][lane*8 +: 8] =
                        data[lane*8 +: 8];
            end
        end
    endtask

    // Minimal variable-latency SDRAM model. Each held request is accepted
    // exactly once; ready returns on the next logic edge.
    always @(posedge clk) begin
        main_mem.ready <= 1'b0;
        if (main_mem.wr && !main_seen_r) begin
            check(main_mem.addr <= SDRAM_LAST,
                "write escaped the modeled SDRAM range");
            if (main_mem.addr <= SDRAM_LAST)
                apply_sdram_write(
                    main_mem.addr, main_mem.data, main_mem.byte_en);
            main_mem.ready <= 1'b1;
            main_seen_r <= 1'b1;
        end else if (!main_mem.wr) begin
            main_seen_r <= 1'b0;
        end

        video_mem.ready <= 1'b0;
        if (video_mem.rd && !video_seen_r) begin
            check(video_mem.addr <= SDRAM_LAST,
                "read escaped the modeled SDRAM range");
            if (video_mem.addr <= SDRAM_LAST)
                video_mem.q <= sdram[video_mem.addr[16:0]];
            read_addr_log[read_count] <= video_mem.addr;
            read_count <= read_count + 1;
            video_mem.ready <= 1'b1;
            video_seen_r <= 1'b1;
        end else if (!video_mem.rd) begin
            video_seen_r <= 1'b0;
        end
    end

    always @(negedge clk) begin
        if (video_ready) begin
            video_ready_count = video_ready_count + 1;
            last_video_data = video_data;
        end
        if (vgc_ready) begin
            vgc_ready_count = vgc_ready_count + 1;
            last_vgc_data = vgc_data;
        end
    end

    task automatic write_bus_byte(
        input logic bank_e1,
        input logic [15:0] address,
        input logic [7:0] data
    );
        begin
            @(negedge clk);
            a2bus.m2b0 = bank_e1;
            a2bus.m2sel_n = 1'b0;
            a2bus.rw_n = 1'b0;
            a2bus.addr = address;
            a2bus.data = data;
            a2bus.data_in_strobe = 1'b1;
            @(posedge clk);
            @(negedge clk);
            a2bus.m2b0 = 1'b0;
            a2bus.m2sel_n = 1'b1;
            a2bus.rw_n = 1'b1;
            a2bus.addr = 16'd0;
            a2bus.data_in_strobe = 1'b0;
            // The physical IIgs slot bus supplies at most one write about
            // every 53 clk_logic cycles. Preserve that cadence so this
            // mapping test does not manufacture impossible queue overflow.
            repeat (50) @(posedge clk);
        end
    endtask

    task automatic wait_write_queue;
        begin
            wait (dut.wr_seq.seed_done_r);
            wait ((dut.wr_seq.wq_cnt_r == 0) && !dut.wr_seq.wr_r);
            repeat (2) @(posedge clk);
        end
    endtask

    task automatic read_vgc_word(
        input logic bank_e1,
        input logic [12:0] address,
        input logic [31:0] expected
    );
        begin
            @(negedge clk);
            vgc_bank = bank_e1;
            vgc_address = address;
            vgc_rd = 1'b1;
            @(negedge clk);
            vgc_rd = 1'b0;
            wait (vgc_ready);
            #1;
            check(vgc_data == expected,
                "VGC SDRAM read returned incorrect interleaved data");
            @(posedge clk);
        end
    endtask

    initial begin
        main_mem.available = 1'b1;
        main_mem.ready = 1'b0;
        video_mem.available = 1'b1;
        video_mem.ready = 1'b0;
        video_mem.q = 32'd0;

        a2bus.system_reset_n = 1'b0;
        a2bus.device_reset_n = 1'b0;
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

        repeat (3) @(posedge clk);
        @(negedge clk);
        a2bus.device_reset_n = 1'b1;
        a2bus.system_reset_n = 1'b1;

        // Let the one-time text-page seed drain before testing page writes.
        wait_write_queue();

        // Normal SHR page 1: the two source halves must reconstruct the
        // exact 32-bit words formerly produced by interleave_mux.
        write_bus_byte(1'b1, 16'h2000, 8'h10);
        write_bus_byte(1'b1, 16'h6000, 8'h20);
        write_bus_byte(1'b1, 16'h2001, 8'h11);
        write_bus_byte(1'b1, 16'h6001, 8'h21);
        write_bus_byte(1'b1, 16'h2002, 8'h12);
        write_bus_byte(1'b1, 16'h6002, 8'h22);
        write_bus_byte(1'b1, 16'h2003, 8'h13);
        write_bus_byte(1'b1, 16'h6003, 8'h23);
        wait_write_queue();

        check(sdram[VGC_AUX_BASE[16:0]] == 32'h2111_2010,
            "page-1 low VGC word was not pre-interleaved correctly");
        check(sdram[VGC_AUX_BASE[16:0] + 1] == 32'h2313_2212,
            "page-1 high VGC word was not pre-interleaved correctly");
        read_vgc_word(1'b1, 13'd0, 32'h2111_2010);
        read_vgc_word(1'b1, 13'd1, 32'h2313_2212);

        // Page 0 uses the same layout at its own private SDRAM base.
        write_bus_byte(1'b0, 16'h2000, 8'h80);
        write_bus_byte(1'b0, 16'h6000, 8'h90);
        write_bus_byte(1'b0, 16'h2001, 8'h81);
        write_bus_byte(1'b0, 16'h6001, 8'h91);
        write_bus_byte(1'b0, 16'h2002, 8'h82);
        write_bus_byte(1'b0, 16'h6002, 8'h92);
        write_bus_byte(1'b0, 16'h2003, 8'h83);
        write_bus_byte(1'b0, 16'h6003, 8'h93);
        wait_write_queue();

        check(sdram[VGC_MAIN_BASE[16:0]] == 32'h9181_9080,
            "page-0 low VGC word was not pre-interleaved correctly");
        check(sdram[VGC_MAIN_BASE[16:0] + 1] == 32'h9383_9282,
            "page-0 high VGC word was not pre-interleaved correctly");
        read_vgc_word(1'b0, 13'd0, 32'h9181_9080);
        read_vgc_word(1'b0, 13'd1, 32'h9383_9282);

        // E1 upload redirection must populate page 0 without disturbing page
        // 1, matching the progressive/attribute loader contract.
        vgc_write_page0 = 1'b1;
        write_bus_byte(1'b1, 16'h2000, 8'hA0);
        write_bus_byte(1'b1, 16'h6000, 8'hB0);
        wait_write_queue();
        check(sdram[VGC_MAIN_BASE[16:0]][15:0] == 16'hB0A0,
            "E1 page-0 aperture did not redirect both source halves");
        check(sdram[VGC_AUX_BASE[16:0]] == 32'h2111_2010,
            "page-0 aperture write altered page 1");
        vgc_write_page0 = 1'b0;

        // Capture suppression is used while attribute/text payloads share E1.
        vgc_capture_disable = 1'b1;
        write_bus_byte(1'b1, 16'h2000, 8'hEE);
        wait_write_queue();
        check(sdram[VGC_AUX_BASE[16:0]] == 32'h2111_2010,
            "capture-disable write altered VGC page 1");
        vgc_capture_disable = 1'b0;

        // Linearized IIgs writes arrive in display order. The private SDRAM
        // copy must preserve that order for both VGC pages.
        write_bus_byte(1'b0, 16'hC029, 8'h40);
        write_bus_byte(1'b1, 16'h2010, 8'hC0);
        write_bus_byte(1'b1, 16'h2011, 8'hC1);
        write_bus_byte(1'b1, 16'h2012, 8'hC2);
        write_bus_byte(1'b1, 16'h2013, 8'hC3);
        write_bus_byte(1'b1, 16'h2014, 8'hC4);
        write_bus_byte(1'b1, 16'h2015, 8'hC5);
        write_bus_byte(1'b1, 16'h2016, 8'hC6);
        write_bus_byte(1'b1, 16'h2017, 8'hC7);
        write_bus_byte(1'b0, 16'h2020, 8'hD0);
        write_bus_byte(1'b0, 16'h2021, 8'hD1);
        write_bus_byte(1'b0, 16'h2022, 8'hD2);
        write_bus_byte(1'b0, 16'h2023, 8'hD3);
        write_bus_byte(1'b0, 16'h2024, 8'hD4);
        write_bus_byte(1'b0, 16'h2025, 8'hD5);
        write_bus_byte(1'b0, 16'h2026, 8'hD6);
        write_bus_byte(1'b0, 16'h2027, 8'hD7);
        wait_write_queue();
        check(sdram[VGC_AUX_BASE[16:0] + 4] == 32'hC3C2_C1C0,
            "linearized page-1 low word was reordered");
        check(sdram[VGC_AUX_BASE[16:0] + 5] == 32'hC7C6_C5C4,
            "linearized page-1 high word was reordered");
        check(sdram[VGC_MAIN_BASE[16:0] + 8] == 32'hD3D2_D1D0,
            "linearized page-0 low word was reordered");
        check(sdram[VGC_MAIN_BASE[16:0] + 9] == 32'hD7D6_D5D4,
            "linearized page-0 high word was reordered");
        read_vgc_word(1'b1, 13'd4, 32'hC3C2_C1C0);
        read_vgc_word(1'b0, 13'd8, 32'hD3D2_D1D0);
        write_bus_byte(1'b0, 16'hC029, 8'h00);

        // Aperture-only mode protects page 0 from ordinary bank-00 writes.
        write_bus_byte(1'b0, 16'h2030, 8'h5A);
        wait_write_queue();
        check(sdram[VGC_MAIN_BASE[16:0] + 24][7:0] == 8'h5A,
            "baseline page-0 capture missed a direct main write");
        vgc_aperture_only = 1'b1;
        write_bus_byte(1'b0, 16'h2030, 8'hA5);
        wait_write_queue();
        check(sdram[VGC_MAIN_BASE[16:0] + 24][7:0] == 8'h5A,
            "aperture-only mode allowed direct page-0 corruption");
        vgc_aperture_only = 1'b0;

        // When conventional Apple video and SHR request together, the shared
        // port must return both transactions, with visible SHR first. The
        // conventional Apple renderer is hidden while SHRG is fullscreen;
        // making it wait must never consume VGC's one-word lookahead margin.
        read_count = 0;
        video_ready_count = 0;
        vgc_ready_count = 0;
        sdram[17'h00246] = 32'hC001_C0DE;
        @(negedge clk);
        video_bank = 1'b0;
        video_address = 16'h048C;
        video_rd = 1'b1;
        vgc_bank = 1'b1;
        vgc_address = 13'd0;
        vgc_rd = 1'b1;
        @(negedge clk);
        video_rd = 1'b0;
        vgc_rd = 1'b0;
        wait ((read_count == 2) &&
              (video_ready_count == 1) &&
              (vgc_ready_count == 1));
        repeat (2) @(posedge clk);
        check(read_addr_log[0] == VGC_AUX_BASE,
            "shared SDRAM port did not prioritize visible VGC");
        check(read_addr_log[1] == 21'h000246,
            "shared SDRAM port lost the simultaneous VGC request");
        check(last_video_data == 32'hC001_C0DE,
            "Apple video received the VGC response");
        check(last_vgc_data == 32'h2111_2010,
            "VGC received the Apple-video response");

        check(wq_drops == 8'd0,
            "VGC SDRAM write queue dropped a test write");
        check(aux_wr_cnt >= 8'd8,
            "aux SHR write diagnostic did not observe page-1 writes");
        check(m2b0_wr_cnt >= 8'd8,
            "M2B0 diagnostic did not observe bank-E1 writes");

        if (failures == 0) begin
            $display("PASS: dual-page SDRAM VGC storage and shared reads");
            $finish;
        end else begin
            $fatal(1,
                "FAIL: %0d dual-page SDRAM VGC check(s) failed",
                failures);
        end
    end

    initial begin
        #1000000;
        $fatal(1, "FAIL: dual-page SDRAM VGC regression timed out");
    end

endmodule
