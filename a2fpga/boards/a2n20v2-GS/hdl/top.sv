//
// Top module for Tang Nano 20K and A2N20v2 Apple II card
//
// (c) 2023,2024 Ed Anuff <ed@a2fpga.com> 
//
// Permission to use, copy, modify, and/or distribute this software for any
// purpose with or without fee is hereby granted, provided that the above
// copyright notice and this permission notice appear in all copies.
//
// THE SOFTWARE IS PROVIDED "AS IS" AND THE AUTHOR DISCLAIMS ALL WARRANTIES
// WITH REGARD TO THIS SOFTWARE INCLUDING ALL IMPLIED WARRANTIES OF
// MERCHANTABILITY AND FITNESS. IN NO EVENT SHALL THE AUTHOR BE LIABLE FOR
// ANY SPECIAL, DIRECT, INDIRECT, OR CONSEQUENTIAL DAMAGES OR ANY DAMAGES
// WHATSOEVER RESULTING FROM LOSS OF USE, DATA OR PROFITS, WHETHER IN AN
// ACTION OF CONTRACT, NEGLIGENCE OR OTHER TORTIOUS ACTION, ARISING OUT OF
// OR IN CONNECTION WITH THE USE OR PERFORMANCE OF THIS SOFTWARE.
//

`include "datetime.svh"

module top #(
    parameter int CLOCK_SPEED_HZ = 54_000_000,   // Logic clock
    parameter int SDRAM_SPEED_HZ = 108_000_000,  // SDRAM clock
    parameter int MEM_MHZ = SDRAM_SPEED_HZ / 1_000_000,

    parameter bit SCANLINES_ENABLE = 0,
    parameter bit APPLE_SPEAKER_ENABLE = 0,

    parameter bit SUPERSPRITE_ENABLE = 0,
    parameter bit [7:0] SUPERSPRITE_ID = 1,
    parameter bit SUPERSPRITE_FORCE_VDP_OVERLAY = 0,

    parameter bit MOCKINGBOARD_ENABLE = 0,
    parameter bit [7:0] MOCKINGBOARD_ID = 2,

    parameter bit SUPERSERIAL_ENABLE = 0,
    parameter bit SUPERSERIAL_IRQ_ENABLE = 1,
    parameter bit [7:0] SUPERSERIAL_ID = 3,

    parameter bit ENSONIQ_ENABLE = 1,
    parameter bit ENSONIQ_MONO_MIX = 0, // If true, mono mix is used instead of stereo
    parameter bit ENSONIQ_NATIVE_WINDOW_ENABLE = 1,
    parameter bit ENSONIQ_NATIVE_READ_ENABLE = 0,
    parameter bit ENSONIQ_SLOT_WINDOW_ENABLE = 1,
    parameter bit ENSONIQ_SOUND_RAM_128K = 1,
    parameter bit ENSONIQ_AUDIO_FILTER_ENABLE = 1,
    // The legacy parallel IIR consumes nearly every DSP block and physically
    // disturbs HDMI when its data toggles on this FPGA. Use the multiplier-free
    // shift/add replacement before the inexpensive 44.1 kHz DC blocker.
    parameter bit ENSONIQ_AUDIO_LEGACY_IIR_ENABLE = 0,
    parameter bit ENSONIQ_AUDIO_SHIFT_LOWPASS_ENABLE = 1,

    parameter bit INDEXED_640X360_ENABLE = 1,

    parameter bit DEBUG_OVERLAY_ENABLE = 0,
    parameter bit SHOW_OVERLAY_ON_STARTUP = 0,  // Show DebugOverlay on startup until a button is pressed
    parameter bit CLEAR_APPLE_VIDEO_RAM = 1,    // Clear video ram on startup
    // The IIgs slot clock monitor can momentarily report sleep while the GS
    // is active. Keep HDMI continuous, as on the Enhanced and a2p25 builds.
    parameter bit HDMI_SLEEP_ENABLE = 0,
    parameter bit IRQ_OUT_ENABLE = 1,           // Allow driving IRQ to Apple bus
    parameter bit BUS_DATA_OUT_ENABLE = 1,      // Allow driving data to Apple bus

    // Debug: override VRAM data with fixed characters (0=normal)
    parameter bit FORCE_VRAM = 0,

    parameter bit USE_DIRECT_DISPLAY = 0        // 0=framebuffer, 1=direct to HDMI (ghost isolation)

) (
    // fpga clocks
    input clk,

    // fpga buttons
    input s1,
    input s2,

    // A2 signals
    input a2_reset_n,
    input a2_phi1,
    input a2_7M,

    // A2Bridge signals
    output [2:0] a2_bridge_sel,
    output a2_bridge_bus_a_oe_n,
    output a2_bridge_bus_d_oe_n,
    output a2_bridge_rd_n,
    output a2_bridge_wr_n,
    inout [7:0] a2_bridge_d,

    // hdmi ports
    output tmds_clk_p,
    output tmds_clk_n,
    output [2:0] tmds_d_p,
    output [2:0] tmds_d_n,

    // leds
    output reg [4:0] led,

    // uart
    output  uart_tx,
    input  uart_rx,

    // "Magic" port names that the gowin compiler connects to the on-chip SDRAM
    output        O_sdram_clk,
    output        O_sdram_cke,
    output        O_sdram_cs_n,   // chip select
    output        O_sdram_cas_n,  // columns address select
    output        O_sdram_ras_n,  // row address select
    output        O_sdram_wen_n,  // write enable
    inout  [31:0] IO_sdram_dq,    // 32 bit bidirectional data bus
    output [10:0] O_sdram_addr,   // 11 bit multiplexed address bus
    output [ 1:0] O_sdram_ba,     // two banks
    output [ 3:0] O_sdram_dqm     // 32/4

);

    wire rst_n = ~s1;

    // Clocks

    wire clk_sdram_w;      // 108 MHz from PLL
    wire clk_sdram_p_w;    // 108 MHz phase-shifted (SDRAM data capture)
    wire clk_logic_w;      // 54 MHz from CLKDIV2
    wire clk_logic_lock_w;
    wire clk_audio_process_w;
    wire clk_pixel_w;
    wire clk_hdmi_w;
    wire clk_hdmi_lock_w;
    wire hdmi_rst_n_w;
    wire a2_2M;

    // PLL - 108MHz from 27
    clk_logic clk_logic_inst (
        .clkout(clk_sdram_w),  //output clkout (108 MHz)
        .lock(clk_logic_lock_w),  //output lock
        .clkoutp(clk_sdram_p_w),  //output clkoutp (108 MHz phase-shifted)
        .clkoutd(clk_audio_process_w),  //output clkoutd (27 MHz)
        .reset(~rst_n),  //input reset
        .clkin(clk)  //input clkin
    );

    // 108 MHz → 54 MHz logic clock
    CLKDIV clkdiv2_inst(
        .CLKOUT(clk_logic_w),
        .HCLKIN(clk_sdram_w),
        .RESETN(rst_n),
        .CALIB(1'b0)
    );
    defparam clkdiv2_inst.DIV_MODE = "2";
    defparam clkdiv2_inst.GSREN = "false";

    // PLL - 371.25 MHz TMDS serial clock from the board's 27 MHz oscillator.
    // This is the vendor-recommended Tang Nano 20K clock arrangement for
    // 1280x720: a dedicated CLKDIV5 below produces 74.25 MHz pixels.
    clk_hdmi clk_hdmi_inst (
        .clkout(clk_hdmi_w),  //output clkout
        .lock(clk_hdmi_lock_w),  //output lock
        .reset(~clk_logic_lock_w),  //input reset
        .clkin(clk)  //input clkin
    );

    CLKDIV clkdiv5_inst (
        .CLKOUT(clk_pixel_w),
        .HCLKIN(clk_hdmi_w),
        .RESETN(rst_n & clk_hdmi_lock_w),
        .CALIB(1'b0)
    );
    defparam clkdiv5_inst.DIV_MODE = "5";
    defparam clkdiv5_inst.GSREN = "false";

    // Reset

    wire device_reset_n_w = rst_n & clk_logic_lock_w & clk_hdmi_lock_w;

    wire a2_reset_cdc_w;
    cdc_fifo #(
        .WIDTH(1)
    ) cdc_a2reset (
        .clk(clk_logic_w),
        .i(a2_reset_n),
        .o(a2_reset_cdc_w)
    );

    wire system_reset_n_w = device_reset_n_w & a2_reset_cdc_w;

    // SDRAM Controller

    // SDRAM ports: lower number = higher priority
    localparam FB_READ_PORT      = 0;   // Framebuffer line reads (highest priority)
    localparam FB_WRITE_PORT     = 1;   // Framebuffer pixel writes
    localparam SHADOW_READ_PORT  = 2;   // Video gen reads from shadow memory
    localparam SHADOW_WRITE_PORT = 3;   // CPU writes to shadow memory
    localparam DOC_MEM_PORT      = 4;   // Ensoniq DOC read from sound memory
    localparam GLU_MEM_PORT      = 5;   // GLU write to sound memory
    localparam NUM_PORTS         = 6;

    localparam PORT_ADDR_WIDTH = 21;
    localparam DATA_WIDTH = 32;
    localparam DQM_WIDTH = 4;
    localparam PORT_OUTPUT_WIDTH = 32;

    // SDRAM memory map — word address offsets (32-bit word addressing)
    // Applied per-port inside sdram_ports via PORT_BASE_ADDR parameter.
    localparam [PORT_ADDR_WIDTH-1:0] SHADOW_WORD_BASE  = 21'h000000;  // 0MB
    localparam [PORT_ADDR_WIDTH-1:0] ENSONIQ_WORD_BASE = 21'h010000;  // 128KB
    localparam [PORT_ADDR_WIDTH-1:0] FB_WORD_BASE      = 21'h180000;  // 1.5MB (above shadow+ensoniq)

    // Client-side port interfaces (54 MHz logic domain)
    mem_port_if #(
        .PORT_ADDR_WIDTH(PORT_ADDR_WIDTH),
        .DATA_WIDTH(DATA_WIDTH),
        .DQM_WIDTH(DQM_WIDTH),
        .PORT_OUTPUT_WIDTH(PORT_OUTPUT_WIDTH)
    ) mem_ports[NUM_PORTS-1:0]();

    // SDRAM-side port interfaces (108 MHz SDRAM domain)
    mem_port_if #(
        .PORT_ADDR_WIDTH(PORT_ADDR_WIDTH),
        .DATA_WIDTH(DATA_WIDTH),
        .DQM_WIDTH(DQM_WIDTH),
        .PORT_OUTPUT_WIDTH(PORT_OUTPUT_WIDTH)
    ) mem_ports_sdram[NUM_PORTS-1:0]();

    wire sdram_init_complete_raw;  // from sdram_ports (108 MHz domain)

    sdram_ports #(
        .CLOCK_SPEED_MHZ(MEM_MHZ),
        .NUM_PORTS(NUM_PORTS),
        .PORT_ADDR_WIDTH(PORT_ADDR_WIDTH),
        .PORT_OUTPUT_WIDTH(PORT_OUTPUT_WIDTH),
        .PORT_BASE_ADDR('{
            FB_WORD_BASE,       // [0] FB read
            FB_WORD_BASE,       // [1] FB write
            SHADOW_WORD_BASE,   // [2] Shadow read
            SHADOW_WORD_BASE,   // [3] Shadow write
            ENSONIQ_WORD_BASE,  // [4] DOC read
            ENSONIQ_WORD_BASE   // [5] GLU write
        }),
        .CAS_LATENCY(2),
        .SETTING_REFRESH_TIMER_NANO_SEC(15000),
        .SETTING_T_WR_MIN_WRITE_AUTO_PRECHARGE_RECOVERY_NANO_SEC(16),
        .SETTING_USE_FAST_INPUT_REGISTER(1),
        .BURST_LENGTH(2),
        .READ_BURST_LENGTH(8),
        .PORT_BURST_LENGTH(1),
        .DATA_WIDTH(DATA_WIDTH),
        .ROW_WIDTH(11),
        .COL_WIDTH(8),
        .PRECHARGE_BIT(10),
        .DQM_WIDTH(DQM_WIDTH)
    ) sdram_ports (
        .clk(clk_sdram_w),            // 108 MHz
        .sdram_clk(clk_sdram_p_w),    // 108 MHz phase-shifted
        .reset(!device_reset_n_w),
        .init_complete(sdram_init_complete_raw),

        .ports(mem_ports_sdram),       // 108 MHz side

        .SDRAM_DQ(IO_sdram_dq),
        .SDRAM_A(O_sdram_addr),
        .SDRAM_DQM(O_sdram_dqm),
        .SDRAM_BA(O_sdram_ba),
        .SDRAM_nCS(O_sdram_cs_n),
        .SDRAM_nWE(O_sdram_wen_n),
        .SDRAM_nRAS(O_sdram_ras_n),
        .SDRAM_nCAS(O_sdram_cas_n),
        .SDRAM_CKE(O_sdram_cke),
        .SDRAM_CLK(O_sdram_clk)
    );

    // CDC wrappers: 54 MHz clients ↔ 108 MHz SDRAM
    generate
        for (genvar i = 0; i < NUM_PORTS; i++) begin : mem_cdc
            mem_port_cdc #(
                .PORT_ADDR_WIDTH(PORT_ADDR_WIDTH),
                .DATA_WIDTH(DATA_WIDTH),
                .DQM_WIDTH(DQM_WIDTH),
                .PORT_OUTPUT_WIDTH(PORT_OUTPUT_WIDTH)
            ) cdc_inst (
                .clk_client(clk_logic_w),   // 54 MHz
                .clk_sdram(clk_sdram_w),    // 108 MHz
                .rst_n(device_reset_n_w),
                .client(mem_ports[i]),
                .sdram(mem_ports_sdram[i])
            );
        end
    endgenerate

    // Sync sdram_init_complete from 108 MHz → 54 MHz (2FF synchronizer)
    reg sdram_init_sync1, sdram_init_sync2;
    always @(posedge clk_logic_w or negedge device_reset_n_w) begin
        if (!device_reset_n_w) begin
            {sdram_init_sync1, sdram_init_sync2} <= 2'b0;
        end else begin
            sdram_init_sync1 <= sdram_init_complete_raw;
            sdram_init_sync2 <= sdram_init_sync1;
        end
    end
    wire sdram_init_complete = sdram_init_sync2;

    // Interface to Apple II

    // data and address latches on input

    a2bus_if a2bus_if ();

    wire sleep_w;
    wire data_in_strobe_w;

    wire irq_n_w;

    wire data_out_en_w;
    wire [7:0] data_out_w;

    wire [7:0] a2_bridge_d_buf_w;
    wire [7:0] a2_bridge_d_o_w;
    wire a2_bridge_d_oe_w;

    wire [3:0] dip_switches_n_w;
    wire sw_scanlines_w = !dip_switches_n_w[0];
    wire sw_apple_speaker_w = !dip_switches_n_w[1];
    wire sw_slot_7_w = !dip_switches_n_w[2];
    wire sw_gs_w = !dip_switches_n_w[3];

    IOBUF a2_bridge_d_iobuf[7:0] (
        .O  (a2_bridge_d_buf_w),
        .IO (a2_bridge_d),
        .I  (a2_bridge_d_o_w),
        .OEN(!a2_bridge_d_oe_w)
    );

    // No onboard MCU in this build — stub the bus control interface so the
    // shared apple_bus starts immediately and never holds the Apple II reset.
    a2bus_control_if a2bus_control_if();
    assign a2bus_control_if.ready = 1'b1;
    assign a2bus_control_if.reset_hold = 1'b0;

    apple_bus #(
        .CLOCK_SPEED_HZ(CLOCK_SPEED_HZ),
        .BUS_DATA_OUT_ENABLE(BUS_DATA_OUT_ENABLE),
        .IRQ_OUT_ENABLE(IRQ_OUT_ENABLE),
        .INH_OUT_ENABLE(1'b0)
    ) apple_bus (
        .clk_logic_i(clk_logic_w),
        .clk_pixel_i(clk_logic_w),    // F18A runs on clk_logic (54 MHz) — no separate pixel clock
        .system_reset_n_i(system_reset_n_w),
        .device_reset_n_i(device_reset_n_w),
        .a2_phi1_i(a2_phi1),
        .a2_q3_i(1'b0),
        .a2_7M_i(a2_7M),

        .a2bus_if(a2bus_if),
        .a2bus_control_if(a2bus_control_if),

        .a2_bridge_sel_o(a2_bridge_sel),
        .a2_bridge_bus_a_oe_n_o(a2_bridge_bus_a_oe_n),
        .a2_bridge_bus_d_oe_n_o(a2_bridge_bus_d_oe_n),
        .a2_bridge_rd_n_o(a2_bridge_rd_n),
        .a2_bridge_wr_n_o(a2_bridge_wr_n),
        .a2_bridge_d_i(a2_bridge_d_buf_w),
        .a2_bridge_d_o(a2_bridge_d_o_w),
        .a2_bridge_d_oe_o(a2_bridge_d_oe_w),

        .data_out_en_i(data_out_en_w),
        .data_out_i(data_out_w),

        .irq_n_i(irq_n_w),
        .inh_n_i(1'b1),

        .dip_switches_n_o(dip_switches_n_w),

        .sleep_o(sleep_w)
    );

    // $C0B0-$C0BF overlaps the standard slot-3 device-I/O window. Keep every
    // A2FPGA extension in that range electrically silent until software sends
    // the explicit unlock key, and relock immediately on Apple reset.
    wire c0b_extension_access_w;
    wire c0b_signature_rd_w;
    wire [7:0] c0b_signature_d_w;
    c0b_extension_guard c0b_extension_guard (
        .clk_i(clk_logic_w),
        .reset_n_i(system_reset_n_w),
        .phi0_i(a2bus_if.phi0),
        .m2sel_n_i(a2bus_if.m2sel_n),
        .rw_n_i(a2bus_if.rw_n),
        .addr_i(a2bus_if.addr),
        .data_i(a2bus_if.data),
        .data_in_strobe_i(a2bus_if.data_in_strobe),
        .access_enabled_o(c0b_extension_access_w),
        .signature_rd_o(c0b_signature_rd_w),
        .signature_data_o(c0b_signature_d_w)
    );

    // Memory

    a2mem_if a2mem_if();

    wire [15:0] video_address_w;
    wire video_bank_w;
    wire video_rd_w;
    wire [31:0] video_data_w;
    wire video_ready_w;

    wire vgc_active_w;
    wire vgc_bank_w;
    wire [12:0] vgc_address_w;
    wire vgc_rd_w;
    wire [31:0] vgc_data_w;
    wire vgc_ready_w;
    wire voc_main_linearize_w;
    wire voc_write_page0_w;
    wire voc_aperture_only_w;
    wire voc_attribute_display_w;
    wire voc_attribute_write_w;
    wire indexed_e1_text_capture_armed_w;
    wire vgc_capture_disable_w =
        (c0b_extension_access_w && voc_attribute_write_w) ||
        indexed_e1_text_capture_armed_w;

    apple_memory_sdram #(
        .VGC_MEMORY(1),
        .VGC_DUAL_BANK(1),
        .VGC_IN_SDRAM(1)
    ) apple_memory (
        .a2bus_if(a2bus_if),
        .a2mem_if(a2mem_if),

        .main_mem_if(mem_ports[SHADOW_WRITE_PORT]),
        .video_mem_if(mem_ports[SHADOW_READ_PORT]),

        .video_address_i(video_address_w),
        .video_bank_i(video_bank_w),
        .video_rd_i(video_rd_w),
        .video_data_o(video_data_w),
        .video_ready_o(video_ready_w),

        .vgc_active_i(vgc_active_w),
        .vgc_bank_i(vgc_bank_w),
        .vgc_main_linearize_i(
            voc_main_linearize_w && c0b_extension_access_w
        ),
        .vgc_write_page0_i(
            voc_write_page0_w && c0b_extension_access_w
        ),
        .vgc_aperture_only_i(
            voc_aperture_only_w && c0b_extension_access_w
        ),
        .vgc_capture_disable_i(vgc_capture_disable_w),
        .vgc_address_i(vgc_address_w),
        .vgc_rd_i(vgc_rd_w),
        .vgc_data_o(vgc_data_w),
        .vgc_ready_o(vgc_ready_w),
        .wq_drops_o(),
        .aux_wr_cnt_o(),
        .m2b0_wr_cnt_o()
    );

    // Slots

    slot_if slot_if();
    slotmaker_config_if slotmaker_config_if();

    slotmaker slotmaker (
        .a2bus_if(a2bus_if),
        .a2mem_if(a2mem_if),

        .cfg_if(slotmaker_config_if),

        .slot_if(slot_if)
    );

    assign slotmaker_config_if.slot = 3'b0;
    assign slotmaker_config_if.wr = 1'b0;
    assign slotmaker_config_if.card_i = 8'b0;
    assign slotmaker_config_if.reconfig = 1'b0;

    // VOC-compatible progressive control in slot 3 device space. $C0BF is
    // the A2FPGA extension that selects alternating or stacked output.
    wire [2:0] voc_display_mode_w;
    wire [4:0] voc_crop_start_page0_w;
    wire [4:0] voc_crop_start_page1_w;
    wire [7:0] voc_d_w;
    wire voc_rd_w;
    wire indexed_mode_w;
    wire [7:0] indexed_d_w;
    wire indexed_rd_w;
    wire [7:0] indexed_write_drops_w;

    voc_control voc_control (
        .a2bus_if(a2bus_if),
        .access_enable_i(c0b_extension_access_w),
        .display_mode_o(voc_display_mode_w),
        .attribute_display_o(voc_attribute_display_w),
        .attribute_write_o(voc_attribute_write_w),
        .main_linearize_o(voc_main_linearize_w),
        .write_page0_o(voc_write_page0_w),
        .aperture_only_o(voc_aperture_only_w),
        .crop_start_page0_o(voc_crop_start_page0_w),
        .crop_start_page1_o(voc_crop_start_page1_w),
        .data_o(voc_d_w),
        .rd_en_o(voc_rd_w)
    );

    // Video

    video_control_if video_control_if();
    assign video_control_if.enable = 1'b0;
    assign video_control_if.TEXT_MODE = 1'b0;
    assign video_control_if.MIXED_MODE = 1'b0;
    assign video_control_if.PAGE2 = 1'b0;
    assign video_control_if.HIRES_MODE = 1'b0;
    assign video_control_if.AN3 = 1'b0;
    assign video_control_if.STORE80 = 1'b0;
    assign video_control_if.COL80 = 1'b0;
    assign video_control_if.ALTCHAR = 1'b0;
    assign video_control_if.TEXT_COLOR = 4'b0;
    assign video_control_if.BACKGROUND_COLOR = 4'b0;
    assign video_control_if.BORDER_COLOR = 4'b0;
    assign video_control_if.MONOCHROME_MODE = 1'b0;
    assign video_control_if.MONOCHROME_DHIRES_MODE = 1'b0;
    assign video_control_if.SHRG_MODE = 1'b0;

    // HDMI raster position (from HDMI encoder, pixel clock domain)
    wire [10:0] hdmi_x;
    wire [9:0] hdmi_y;

    // CDC HDMI raster counters to clk_logic domain.
    reg [10:0] hdmi_x_logic_r;
    reg [9:0] hdmi_y_logic_r;
    always @(posedge clk_logic_w) begin
        hdmi_x_logic_r <= hdmi_x;
        hdmi_y_logic_r <= hdmi_y;
    end

    // Scan timer — generates scanline/hsync/vsync from Apple II bus timing
    wire [8:0] scanline_w;
    wire hsync_w;
    wire vsync_w;
    wire [9:0] pixel_w;

    // Scan timer debug outputs for DebugOverlay
    wire [8:0] scan_dbg_delta_w;
    wire [8:0] scan_dbg_expected_w;
    wire [8:0] scan_dbg_actual_w;
    wire [7:0] scan_dbg_raw_data_w;
    wire [7:0] scan_dbg_vbl_correct_w;
    wire [7:0] scan_dbg_vertcnt_correct_w;
    wire [7:0] scan_dbg_c02e_cnt_w;
    wire [7:0] scan_dbg_c019_cnt_w;

    scan_timer #(
        .VGC_VERTCNT_LOCK(1),
        .VGC_VBL_LOCK(1),
        .RESYNC_THRESHOLD(2)
    ) scan_timer (
        .a2bus_if(a2bus_if),
        .scanline_o(scanline_w),
        .hsync_o(hsync_w),
        .vsync_o(vsync_w),
        .pixel_o(pixel_w),
        .dbg_last_delta_o(scan_dbg_delta_w),
        .dbg_last_expected_o(scan_dbg_expected_w),
        .dbg_last_actual_o(scan_dbg_actual_w),
        .dbg_last_raw_data_o(scan_dbg_raw_data_w),
        .dbg_vbl_correct_o(scan_dbg_vbl_correct_w),
        .dbg_vertcnt_correct_o(scan_dbg_vertcnt_correct_w),
        .dbg_c02e_count_o(scan_dbg_c02e_cnt_w),
        .dbg_c019_count_o(scan_dbg_c019_cnt_w)
    );

    // =========================================================================
    // Video Generators — pixel stream path
    // =========================================================================

    wire        fb_we_w;
    wire [17:0] fb_data_w;
    wire        fb_vsync_w;
    wire [7:0]  apple_fb_r_w;
    wire [7:0]  apple_fb_g_w;
    wire [7:0]  apple_fb_b_w;
    wire        apple_fb_active_w;
    wire        vgc_fb_we_w;
    wire [17:0] vgc_fb_data_w;
    wire        vgc_fb_vsync_w;

    wire [7:0] rgb_r_w;
    wire [7:0] rgb_g_w;
    wire [7:0] rgb_b_w;

    // Direct display output wires (clk_logic domain)
    wire [7:0] dd_r_w;
    wire [7:0] dd_g_w;
    wire [7:0] dd_b_w;

    // --- Apple II generator ---
    pixel_stream_if apple_ps();

    apple_video_gen #(
        .VRAM_READ_LATENCY(16),      // SDRAM via mem_port_cdc
        .PIXEL_START_TICK(10)        // Fixed delay for deterministic SSP overlay timing
    ) apple_video_gen (
        .clk_i(clk_logic_w),
        .reset_n_i(system_reset_n_w),

        .a2mem_if(a2mem_if),
        .video_control_if(video_control_if),
        .sw_gs_i(sw_gs_w),

        .pixel_stream(apple_ps),

        .video_address_o(video_address_w),
        .video_bank_o(video_bank_w),
        .video_rd_o(video_rd_w),
        .video_data_i(FORCE_VRAM ? 32'hC1_00_C1_00 : video_data_w),
        .video_ready_i(video_ready_w)
    );

    generate if (USE_DIRECT_DISPLAY) begin : gen_apple_direct
        // Direct display: bypass framebuffer, output to HDMI
        direct_display #(
            .PIX_CLK_DIV(2)
        ) apple_direct (
            .clk_i(clk_logic_w),
            .reset_n_i(system_reset_n_w),
            .pixel_stream(apple_ps),
            .cx_i(hdmi_x_logic_r),
            .cy_i(hdmi_y_logic_r),
            .border_r_i({border_rgb444_w[11:8], border_rgb444_w[11:8]}),
            .border_g_i({border_rgb444_w[7:4], border_rgb444_w[7:4]}),
            .border_b_i({border_rgb444_w[3:0], border_rgb444_w[3:0]}),
            .video_r_o(dd_r_w),
            .video_g_o(dd_g_w),
            .video_b_o(dd_b_w)
        );

        // Tie off framebuffer write signals
        assign fb_we_w = 1'b0;
        assign fb_data_w = 18'd0;
        assign fb_vsync_w = 1'b0;
        assign apple_fb_r_w = 8'd0;
        assign apple_fb_g_w = 8'd0;
        assign apple_fb_b_w = 8'd0;
        assign apple_fb_active_w = 1'b0;
    end else begin : gen_apple_fb
        framebuffer_writer #(
            .GAP_CYCLES(4)
        ) apple_fb_writer (
            .clk_i(clk_logic_w),
            .reset_n_i(system_reset_n_w),

            .pixel_stream(apple_ps),

            .scanline_i(scanline_w),
            .hsync_i(hsync_w),
            .vsync_i(vsync_w),

            .fb_we_o(fb_we_w),
            .fb_data_o(fb_data_w),
            .fb_vsync_o(fb_vsync_w),

            .apple_r_o(apple_fb_r_w),
            .apple_g_o(apple_fb_g_w),
            .apple_b_o(apple_fb_b_w),
            .apple_active_o(apple_fb_active_w),

            .ssp_r_i(rgb_r_w),
            .ssp_g_i(rgb_g_w),
            .ssp_b_i(rgb_b_w),
            .ssp_active_i(SUPERSPRITE_ENABLE)
        );

        // Tie off direct display output
        assign dd_r_w = 8'd0;
        assign dd_g_w = 8'd0;
        assign dd_b_w = 8'd0;
    end endgenerate

    // --- VGC generators ---
    // Standard SHR continues through the Apple-timed framebuffer. The two
    // 400-line modes use an HDMI-locked generator so all 400 distinct rows
    // fit in one progressive frame without changing Apple scan timing.
    reg [2:0] progressive_mode_r;
    reg [4:0] progressive_crop_start_page0_r;
    reg [4:0] progressive_crop_start_page1_r;
    always @(posedge clk_logic_w) begin
        if (!system_reset_n_w) begin
            progressive_mode_r <= 3'b000;
            progressive_crop_start_page0_r <= 5'd0;
            progressive_crop_start_page1_r <= 5'd0;
        end else if (vsync_w) begin
            progressive_mode_r <= voc_display_mode_w;
            progressive_crop_start_page0_r <= voc_crop_start_page0_w;
            progressive_crop_start_page1_r <= voc_crop_start_page1_w;
        end
    end

    wire progressive_producer_active_w;
    wire [2:0] progressive_producer_mode_w;
    wire [4:0] progressive_producer_crop_start_page0_w;
    wire [4:0] progressive_producer_crop_start_page1_w;
    wire progressive_generator_reset_n_w;
    wire progressive_pixel_clk_en_w;
    wire progressive_hsync_w;
    wire progressive_vsync_w;
    wire [8:0] progressive_scanline_w;
    wire progressive_mode_active_pixel_w;

    pixel_stream_if vgc_fb_ps();
    wire vgc_fb_active_w;
    wire vgc_fb_bank_w;
    wire [12:0] vgc_fb_address_w;
    wire vgc_fb_rd_w;

    vgc_gen vgc_fb_gen (
        .clk_i(clk_logic_w),
        .reset_n_i(system_reset_n_w && !progressive_producer_active_w),
        .display_mode_i(3'b000),
        .crop_start_page0_i(5'd0),
        .crop_start_page1_i(5'd0),
        .attribute_mode_i(1'b0),

        .a2mem_if(a2mem_if),
        .video_control_if(video_control_if),

        .pixel_stream(vgc_fb_ps),

        .vgc_active_o(vgc_fb_active_w),
        .vgc_bank_o(vgc_fb_bank_w),
        .vgc_address_o(vgc_fb_address_w),
        .vgc_rd_o(vgc_fb_rd_w),
        .vgc_data_i(vgc_data_w),
        .vgc_ready_i(vgc_ready_w),
        .attribute_word_i(32'd0),
        .attribute_line_ready_i(1'b0),
        .attribute_palette_rgb_i(12'd0),
        .dbg_missed_hsync_o(),
        .dbg_starved_o()
    );

    pixel_stream_if vgc_progressive_ps();
    wire vgc_progressive_active_w;
    wire vgc_progressive_bank_w;
    wire [12:0] vgc_progressive_address_w;
    wire vgc_progressive_rd_w;
    wire attribute_active_w;
    wire attribute_line_request_w;
    wire attribute_line_bank_w;
    wire [7:0] attribute_line_number_w;
    wire attribute_prefetch_request_w;
    wire attribute_prefetch_bank_w;
    wire [7:0] attribute_prefetch_line_w;
    wire [5:0] attribute_word_address_w;
    wire [31:0] attribute_word_w;
    wire attribute_line_ready_w;
    wire [8:0] attribute_palette_index_w;
    wire [11:0] attribute_palette_rgb_w;

    vgc_gen vgc_progressive_gen (
        .clk_i(clk_logic_w),
        .reset_n_i(progressive_generator_reset_n_w),
        .display_mode_i(progressive_producer_mode_w),
        .crop_start_page0_i(progressive_producer_crop_start_page0_w),
        .crop_start_page1_i(progressive_producer_crop_start_page1_w),
        .attribute_mode_i(voc_attribute_display_w),

        .a2mem_if(a2mem_if),
        .video_control_if(video_control_if),

        .pixel_stream(vgc_progressive_ps),

        .vgc_active_o(vgc_progressive_active_w),
        .vgc_bank_o(vgc_progressive_bank_w),
        .vgc_address_o(vgc_progressive_address_w),
        .vgc_rd_o(vgc_progressive_rd_w),
        .vgc_data_i(vgc_data_w),
        .vgc_ready_i(vgc_ready_w),
        .attribute_active_o(attribute_active_w),
        .attribute_line_request_o(attribute_line_request_w),
        .attribute_line_bank_o(attribute_line_bank_w),
        .attribute_line_number_o(attribute_line_number_w),
        .attribute_prefetch_request_o(attribute_prefetch_request_w),
        .attribute_prefetch_bank_o(attribute_prefetch_bank_w),
        .attribute_prefetch_line_o(attribute_prefetch_line_w),
        .attribute_word_address_o(attribute_word_address_w),
        .attribute_word_i(attribute_word_w),
        .attribute_line_ready_i(attribute_line_ready_w),
        .attribute_palette_index_o(attribute_palette_index_w),
        .attribute_palette_rgb_i(attribute_palette_rgb_w),
        .dbg_missed_hsync_o(),
        .dbg_starved_o()
    );

    assign vgc_progressive_ps.pixel_clk_en =
        progressive_pixel_clk_en_w;
    assign vgc_progressive_ps.hsync = progressive_hsync_w;
    assign vgc_progressive_ps.vsync = progressive_vsync_w;
    assign vgc_progressive_ps.scanline = progressive_scanline_w;

    assign vgc_active_w = progressive_producer_active_w ?
        vgc_progressive_active_w : vgc_fb_active_w;
    assign vgc_bank_w = progressive_producer_active_w ?
        vgc_progressive_bank_w : vgc_fb_bank_w;
    assign vgc_address_w = progressive_producer_active_w ?
        vgc_progressive_address_w : vgc_fb_address_w;
    assign vgc_rd_w = progressive_producer_active_w ?
        vgc_progressive_rd_w : vgc_fb_rd_w;

    wire [7:0] progressive_r_w;
    wire [7:0] progressive_g_w;
    wire [7:0] progressive_b_w;

    vgc_progressive_linebuffer vgc_progressive_display (
        .clk_logic_i(clk_logic_w),
        .clk_pixel_i(clk_pixel_w),
        .reset_n_i(system_reset_n_w),
        .display_mode_i(progressive_mode_r),
        .crop_start_page0_i(progressive_crop_start_page0_r),
        .crop_start_page1_i(progressive_crop_start_page1_r),
        .shrg_mode_i(a2mem_if.SHRG_MODE),
        .generator_reset_n_o(progressive_generator_reset_n_w),
        .producer_active_o(progressive_producer_active_w),
        .producer_mode_o(progressive_producer_mode_w),
        .producer_crop_start_page0_o(
            progressive_producer_crop_start_page0_w
        ),
        .producer_crop_start_page1_o(
            progressive_producer_crop_start_page1_w
        ),
        .pixel_clk_en_o(progressive_pixel_clk_en_w),
        .hsync_o(progressive_hsync_w),
        .vsync_o(progressive_vsync_w),
        .scanline_o(progressive_scanline_w),
        .stream_r_i(vgc_progressive_ps.r),
        .stream_g_i(vgc_progressive_ps.g),
        .stream_b_i(vgc_progressive_ps.b),
        .stream_active_i(vgc_progressive_ps.active),
        .hdmi_x_i(hdmi_x),
        .hdmi_y_i(hdmi_y),
        .border_r_i({border_rgb444_w[11:8], border_rgb444_w[11:8]}),
        .border_g_i({border_rgb444_w[7:4], border_rgb444_w[7:4]}),
        .border_b_i({border_rgb444_w[3:0], border_rgb444_w[3:0]}),
        .video_r_o(progressive_r_w),
        .video_g_o(progressive_g_w),
        .video_b_o(progressive_b_w),
        .mode_active_o(progressive_mode_active_pixel_w)
    );

    framebuffer_writer #(
        .GAP_CYCLES(4)
    ) vgc_fb_writer (
        .clk_i(clk_logic_w),
        .reset_n_i(system_reset_n_w),

        .pixel_stream(vgc_fb_ps),

        .scanline_i(scanline_w),
        .hsync_i(hsync_w),
        .vsync_i(vsync_w),

        .fb_we_o(vgc_fb_we_w),
        .fb_data_o(vgc_fb_data_w),
        .fb_vsync_o(vgc_fb_vsync_w),

        .apple_r_o(),
        .apple_g_o(),
        .apple_b_o(),
        .apple_active_o(),
        .ssp_r_i(8'd0),
        .ssp_g_i(8'd0),
        .ssp_b_i(8'd0),
        .ssp_active_i(1'b0)
    );

    // Framebuffer output mux — select apple or vgc based on SHRG_MODE
    // Latched at frame boundary for clean transitions
    reg use_vgc_r;
    always @(posedge clk_logic_w) begin
        if (!system_reset_n_w)
            use_vgc_r <= 1'b0;
        else if (vsync_w)
            use_vgc_r <= a2mem_if.SHRG_MODE &&
                (voc_display_mode_w == 3'b000);
    end

    wire fb_we_mux_w          = use_vgc_r ? vgc_fb_we_w    : fb_we_w;
    wire [17:0] fb_data_mux_w = use_vgc_r ? vgc_fb_data_w  : fb_data_w;
    wire fb_vsync_mux_w       = use_vgc_r ? vgc_fb_vsync_w : fb_vsync_w;

    wire [10:0] fb_width_w  = use_vgc_r ? 11'd640 : 11'd560;
    wire [9:0]  fb_height_w = use_vgc_r ? 10'd200 : 10'd192;

    // SuperSprite

    wire [0:7] ssp_d_w;
    wire ssp_rd;
    wire vdp_ext_video;
    wire [3:0] vdp_border_r_w, vdp_border_g_w, vdp_border_b_w;
    wire vdp_border_active_w;
    wire vdp_irq_n;
    wire [9:0] ssp_audio_w;
    wire vdp_unlocked_w;
    wire [3:0] vdp_gmode_w;
    wire scanlines_w;
    wire scanline_effect_w = SCANLINES_ENABLE | sw_scanlines_w;

    f18a_gpu_if f18a_gpu_if();
    assign f18a_gpu_if.running = 1'b0;
    assign f18a_gpu_if.pause_ack = 1'b1;
    assign f18a_gpu_if.vwe = 1'b0;
    assign f18a_gpu_if.vaddr = 14'b0;
    assign f18a_gpu_if.vdout = 8'b0;
    assign f18a_gpu_if.pwe = 1'b0;
    assign f18a_gpu_if.paddr = 6'b0;
    assign f18a_gpu_if.pdout = 12'b0;
    assign f18a_gpu_if.rwe = 1'b0;
    assign f18a_gpu_if.raddr = 13'b0;
    assign f18a_gpu_if.gstatus = 7'b0;

    // VDP Raster Counter — synced to Apple II scan_timer (clk_logic domain)
    // vdp_cx: horizontal counter advancing once per 4 clk_logic cycles
    // vdp_cy: uses scanline_w directly from scan_timer (0–261)
    localparam VDP_HMAX = 10'd856;  // matches custom f18a_vga_cont_fb HMAX=856

    reg [9:0] vdp_cx;
    reg [1:0] vdp_div;

    reg hsync_prev_r;
    always @(posedge a2bus_if.clk_logic) begin
        hsync_prev_r <= hsync_w;
    end

    always @(posedge a2bus_if.clk_logic) begin
        if (hsync_w) begin
            vdp_cx <= 10'd0;
            vdp_div <= 2'd0;
        end else begin
            vdp_div <= vdp_div + 2'd1;
            if (vdp_div == 2'd3 && vdp_cx < VDP_HMAX) begin
                vdp_cx <= vdp_cx + 10'd1;
            end
        end
    end

    SuperSprite #(
        .ENABLE(SUPERSPRITE_ENABLE),
        .ID(SUPERSPRITE_ID),
        .FORCE_VDP_OVERLAY(SUPERSPRITE_FORCE_VDP_OVERLAY)
    ) supersprite (
        .a2bus_if(a2bus_if),
        .slot_if(slot_if),

        .data_o(ssp_d_w),
        .rd_en_o(ssp_rd),
        .irq_n_o(vdp_irq_n),

        .screen_x_i(vdp_cx),
        .screen_y_i({1'b0, scanline_w}),
        .apple_vga_r_i(apple_fb_r_w),
        .apple_vga_g_i(apple_fb_g_w),
        .apple_vga_b_i(apple_fb_b_w),
        .apple_vga_active_i(apple_fb_active_w),

        .scanlines_i(SCANLINES_ENABLE | sw_scanlines_w),

        .ssp_r_o(rgb_r_w),
        .ssp_g_o(rgb_g_w),
        .ssp_b_o(rgb_b_w),

        .scanlines_o(scanlines_w),

        .vdp_ext_video_o(vdp_ext_video),
        .vdp_unlocked_o(vdp_unlocked_w),
        .vdp_gmode_o(vdp_gmode_w),

        .vdp_border_r_o(vdp_border_r_w),
        .vdp_border_g_o(vdp_border_g_w),
        .vdp_border_b_o(vdp_border_b_w),
        .vdp_border_active_o(vdp_border_active_w),

        .f18a_gpu_if(f18a_gpu_if),

        .ssp_audio_o(ssp_audio_w)
    );

    // Mockingboard

    wire [7:0] mb_d_w;
    wire mb_rd;
    wire mb_irq_n;
    wire [9:0] mb_audio_l;
    wire [9:0] mb_audio_r;

    Mockingboard #(
        .ENABLE(MOCKINGBOARD_ENABLE),
        .ID(MOCKINGBOARD_ID)
    ) mockingboard (
        .a2bus_if(a2bus_if),  // use system_reset_n
        .slot_if(slot_if),

        .data_o(mb_d_w),
        .rd_en_o(mb_rd),
        .irq_n_o(mb_irq_n),

        .audio_l_o(mb_audio_l),
        .audio_r_o(mb_audio_r)
    );

    // SuperSerial Card

    wire [7:0] ssc_d_w;
    wire ssc_rd;
    wire ssc_irq_n;
    wire ssc_rom_en;

    wire ssc_uart_rx;
    wire ssc_uart_tx;
    assign ssc_uart_rx = uart_rx;
    assign uart_tx = ssc_uart_tx;

    SuperSerial #(
        .CLOCK_SPEED_HZ(CLOCK_SPEED_HZ),
        .ENABLE(SUPERSERIAL_ENABLE),
        .IRQ_ENABLE(SUPERSERIAL_IRQ_ENABLE),
        .ID(SUPERSERIAL_ID)
    ) superserial (
        .a2bus_if(a2bus_if),
        .a2mem_if(a2mem_if),
        .slot_if(slot_if),

        .data_o(ssc_d_w),
        .rd_en_o(ssc_rd),
        .irq_n_o(ssc_irq_n),

        .rom_en_o(ssc_rom_en),
        .uart_rx_i(ssc_uart_rx),
        .uart_tx_o(ssc_uart_tx)
    );

    // Data output

    assign data_out_en_w = c0b_signature_rd_w ||
        indexed_rd_w || voc_rd_w || sg_rd_w ||
        ssp_rd || mb_rd || ssc_rd;

    assign data_out_w = c0b_signature_rd_w ? c0b_signature_d_w :
        indexed_rd_w ? indexed_d_w :
        voc_rd_w ? voc_d_w :
        sg_rd_w ? sg_d_w :
        ssc_rd ? ssc_d_w :
        ssp_rd ? ssp_d_w : 
        mb_rd ? mb_d_w : 
        a2bus_if.data;

    // Interrupts

    assign irq_n_w = mb_irq_n && vdp_irq_n && ssc_irq_n;

    // Audio

    wire speaker_audio_w;

    apple_speaker apple_speaker (
        .a2bus_if(a2bus_if),
        .enable(APPLE_SPEAKER_ENABLE | sw_apple_speaker_w),
        .speaker_o(speaker_audio_w)
    );

    // Ensoniq DOC5503 Sound

    wire [15:0] sg_audio_l;
    wire [15:0] sg_audio_r;
    wire [7:0] sg_d_w;
    wire sg_rd_w;
    wire [7:0] doc_osc_en_w;
    wire [1:0] doc_osc_mode_w[8];
    wire [7:0] doc_osc_halt_w;

    sound_glu #(
        .ENABLE(ENSONIQ_ENABLE),
        .MONO_MIX(ENSONIQ_MONO_MIX),
        .NATIVE_WINDOW_ENABLE(ENSONIQ_NATIVE_WINDOW_ENABLE),
        .NATIVE_READ_ENABLE(ENSONIQ_NATIVE_READ_ENABLE),
        .SLOT_WINDOW_ENABLE(ENSONIQ_SLOT_WINDOW_ENABLE),
        .SLOT_WINDOW_BASE(16'hC0B8),
        .SOUND_RAM_128K(ENSONIQ_SOUND_RAM_128K)
    ) sg (
        .a2bus_if(a2bus_if),
        .slot_window_access_i(c0b_extension_access_w),
        .data_o(sg_d_w),
        .rd_en_o(sg_rd_w),

        .audio_l_o(sg_audio_l),
        .audio_r_o(sg_audio_r),

        .debug_osc_en_o(doc_osc_en_w),
        .debug_osc_mode_o(doc_osc_mode_w),
        .debug_osc_halt_o(doc_osc_halt_w),

        .glu_mem_if(mem_ports[GLU_MEM_PORT]),
        .doc_mem_if(mem_ports[DOC_MEM_PORT])
    );

    // Extend all the unsigned audio signals to 13 bits
    wire [12:0] speaker_audio_ext_w = {speaker_audio_w, 12'b0};
    wire [12:0] ssp_audio_ext_w = {ssp_audio_w, 3'b0};
    wire [12:0] mb_audio_l_ext_w = {mb_audio_l, 3'b0};
    wire [12:0] mb_audio_r_ext_w = {mb_audio_r, 3'b0};

    // Combine all the audio sources into a single 16-bit signed audio signal
    // Registered to break timing path through 4-input addition chain
    reg signed [15:0] core_audio_l_r;
    reg signed [15:0] core_audio_r_r;
    always @(posedge clk_logic_w) begin
        core_audio_l_r <= sg_audio_l +
            (SUPERSPRITE_ENABLE ? ssp_audio_ext_w : 13'd0) +
            (MOCKINGBOARD_ENABLE ? mb_audio_l_ext_w : 13'd0) +
            ((APPLE_SPEAKER_ENABLE || sw_apple_speaker_w) ? speaker_audio_ext_w : 13'd0);
        core_audio_r_r <= sg_audio_r +
            (SUPERSPRITE_ENABLE ? ssp_audio_ext_w : 13'd0) +
            (MOCKINGBOARD_ENABLE ? mb_audio_r_ext_w : 13'd0) +
            ((APPLE_SPEAKER_ENABLE || sw_apple_speaker_w) ? speaker_audio_ext_w : 13'd0);
    end

    // Audio processing stays on the original 27 MHz PLL output. The IIR filter
    // has long combinational DSP paths and cannot run at the 74.25 MHz video
    // rate. 54→108→27 MHz is phase-related within the first PLL.
    reg signed [15:0] audio_l_sdram_r, audio_r_sdram_r;
    always @(posedge clk_sdram_w) begin
        audio_l_sdram_r <= core_audio_l_r;
        audio_r_sdram_r <= core_audio_r_r;
    end

    reg [15:0] cdc_audio_l, cdc_audio_r;
    always @(posedge clk_audio_process_w) begin
        cdc_audio_l <= audio_l_sdram_r;
        cdc_audio_r <= audio_r_sdram_r;
    end

    localparam [31:0] aflt_rate = 7_056_000;
    localparam [39:0] acx  = 4258969;
    localparam  [7:0] acx0 = 3;
    localparam  [7:0] acx1 = 3;
    localparam  [7:0] acx2 = 1;
    localparam [23:0] acy0 = -24'd6216759;
    localparam [23:0] acy1 =  24'd6143386;
    localparam [23:0] acy2 = -24'd2023767;

    localparam AUDIO_RATE = 44100;
    localparam AUDIO_BIT_WIDTH = 16;
    wire clk_audio_process_pulse_w;
    audio_timing #(
        .CLK_RATE(27_000_000),
        .AUDIO_RATE(AUDIO_RATE)
    ) audio_timing (
        .reset(~device_reset_n_w),
        .clk(clk_audio_process_w),
        .audio_clk(clk_audio_process_pulse_w),
        .i2s_bclk(),
        .i2s_lrclk(),
        .i2s_data_shift_strobe(),
        .i2s_data_load_strobe()
    );

    wire [15:0] processed_audio_sample_word[1:0];
    generate
        if (ENSONIQ_AUDIO_FILTER_ENABLE) begin : gen_filtered_audio
            audio_out #(
                .CLK_RATE(27_000_000),
                .AUDIO_RATE(AUDIO_RATE),
                .LOWPASS_ENABLE(ENSONIQ_AUDIO_LEGACY_IIR_ENABLE),
                .SHIFT_LOWPASS_ENABLE(ENSONIQ_AUDIO_SHIFT_LOWPASS_ENABLE)
            ) audio_out (
                // Clear filter history on an Apple IIgs reset as well as an
                // FPGA reset so stale PCM cannot bleed into the next program.
                .reset(~system_reset_n_w),
                .clk(clk_audio_process_w),

                .flt_rate(aflt_rate),
                .cx(acx),
                .cx0(acx0),
                .cx1(acx1),
                .cx2(acx2),
                .cy0(acy0),
                .cy1(acy1),
                .cy2(acy2),

                .is_signed(1'b1),
                .core_l(cdc_audio_l),
                .core_r(cdc_audio_r),

                .audio_clk(clk_audio_process_pulse_w),
                .audio_l(processed_audio_sample_word[0]),
                .audio_r(processed_audio_sample_word[1])
            );
        end else begin : gen_direct_audio
            assign processed_audio_sample_word[0] = cdc_audio_l;
            assign processed_audio_sample_word[1] = cdc_audio_r;
        end
    endgenerate

    // Transfer complete 44.1 kHz samples into the independent HDMI pixel
    // domain with a data-hold/toggle handshake. The payload remains stable for
    // an entire sample period while the toggle crosses two synchronizers.
    reg [15:0] audio_sample_hold_r[1:0];
    reg audio_sample_toggle_r;
    always @(posedge clk_audio_process_w or negedge device_reset_n_w) begin
        if (!device_reset_n_w) begin
            audio_sample_hold_r[0] <= 16'd0;
            audio_sample_hold_r[1] <= 16'd0;
            audio_sample_toggle_r <= 1'b0;
        end else if (clk_audio_process_pulse_w) begin
            audio_sample_hold_r[0] <= processed_audio_sample_word[0];
            audio_sample_hold_r[1] <= processed_audio_sample_word[1];
            audio_sample_toggle_r <= ~audio_sample_toggle_r;
        end
    end

    reg audio_toggle_sync1_r;
    reg audio_toggle_sync2_r;
    reg audio_toggle_seen_r;
    reg [15:0] audio_sample_meta_r[1:0];
    reg [15:0] audio_sample_sync_r[1:0];
    reg [15:0] audio_sample_word[1:0];
    reg clk_audio_w;
    always @(posedge clk_pixel_w or negedge device_reset_n_w) begin
        if (!device_reset_n_w) begin
            audio_toggle_sync1_r <= 1'b0;
            audio_toggle_sync2_r <= 1'b0;
            audio_toggle_seen_r <= 1'b0;
            audio_sample_meta_r[0] <= 16'd0;
            audio_sample_meta_r[1] <= 16'd0;
            audio_sample_sync_r[0] <= 16'd0;
            audio_sample_sync_r[1] <= 16'd0;
            audio_sample_word[0] <= 16'd0;
            audio_sample_word[1] <= 16'd0;
            clk_audio_w <= 1'b0;
        end else begin
            audio_toggle_sync1_r <= audio_sample_toggle_r;
            audio_toggle_sync2_r <= audio_toggle_sync1_r;
            audio_sample_meta_r[0] <= audio_sample_hold_r[0];
            audio_sample_meta_r[1] <= audio_sample_hold_r[1];
            audio_sample_sync_r[0] <= audio_sample_meta_r[0];
            audio_sample_sync_r[1] <= audio_sample_meta_r[1];
            clk_audio_w <= 1'b0;
            if (audio_toggle_sync2_r != audio_toggle_seen_r) begin
                audio_toggle_seen_r <= audio_toggle_sync2_r;
                audio_sample_word[0] <= audio_sample_sync_r[0];
                audio_sample_word[1] <= audio_sample_sync_r[1];
                clk_audio_w <= 1'b1;
            end
        end
    end

    // Border color: convert 4-bit palette index to RGB666
    wire border_gsp_w = a2bus_if.sw_gs;
    wire [4:0] border_idx_w = {border_gsp_w, a2mem_if.BORDER_COLOR};
    wire [11:0] border_palette_w [0:31];
    assign border_palette_w = '{
        12'h000, 12'h924, 12'h42a, 12'hd4e,   // Apple II  0-3
        12'h064, 12'h888, 12'h39e, 12'hcbf,   //           4-7
        12'h450, 12'hc73, 12'h888, 12'hfac,   //           8-11
        12'h3c2, 12'hcd6, 12'h7ec, 12'hfff,   //          12-15
        12'h000, 12'hd03, 12'h009, 12'hd2d,   // IIgs      0-3
        12'h072, 12'h555, 12'h22f, 12'h6af,   //           4-7
        12'h850, 12'hf60, 12'haaa, 12'hf98,   //           8-11
        12'h1d0, 12'hff0, 12'h4f9, 12'hfff    //          12-15
    };
    wire [11:0] border_rgb444_w = border_palette_w[border_idx_w];
    wire [17:0] apple_border_rgb666_w = {
        border_rgb444_w[11:8], 2'b00,
        border_rgb444_w[7:4],  2'b00,
        border_rgb444_w[3:0],  2'b00
    };

    // VDP border color: when the SuperSprite overlay is active, use the VDP
    // backdrop color for the display border. Uses the same overlay logic as
    // active pixels (non-black VDP backdrop overrides Apple II border).
    // Match active area path: SSP outputs {vdp_r, 4'b0}, framebuffer_writer
    // truncates to [7:2] = {vdp_r, 2'b00}. Use same expansion here.
    wire [17:0] vdp_border_rgb666_w = {vdp_border_r_w, 2'b00,
                                        vdp_border_g_w, 2'b00,
                                        vdp_border_b_w, 2'b00};
    wire [17:0] border_rgb666_w = vdp_border_active_w ? vdp_border_rgb666_w : apple_border_rgb666_w;

    // SDRAM Framebuffer
    wire [7:0] fb_r_w;
    wire [7:0] fb_g_w;
    wire [7:0] fb_b_w;
    wire [7:0] fb_dbg_fifo_level_w;
    wire [7:0] fb_dbg_fifo_highwater_w;
    wire [7:0] fb_dbg_fifo_overflow_w;
    wire [7:0] fb_dbg_fetch_start_w;
    wire [7:0] fb_dbg_fetch_done_w;
    wire [7:0] fb_dbg_read_blocked_w;
    wire [7:0] fb_dbg_yield_busy_w;
    wire [7:0] fb_dbg_late_line_w;
    wire [7:0] fb_dbg_line_not_ready_w;
    wire [7:0] fb_dbg_line_lag_max_w;
    wire [7:0] fb_dbg_ready_phase_err_w;
    wire [7:0] fb_dbg_vsync_raw_w;
    wire [7:0] fb_dbg_frame_start_accept_w;
    wire [7:0] fb_dbg_frame_start_reject_w;
    wire [7:0] fb_dbg_flags_w;

    // The legacy RGB565 framebuffer, indexed framebuffer, and enhanced-SHR
    // attribute cache share the existing two SDRAM ports.  Cascaded,
    // idle-aware handoffs avoid adding arbiter fan-in on the timing-critical
    // 108 MHz SDRAM controller.
    mem_port_if #(
        .PORT_ADDR_WIDTH(PORT_ADDR_WIDTH),
        .DATA_WIDTH(DATA_WIDTH),
        .DQM_WIDTH(DQM_WIDTH),
        .PORT_OUTPUT_WIDTH(PORT_OUTPUT_WIDTH)
    ) legacy_fb_read_if();
    mem_port_if #(
        .PORT_ADDR_WIDTH(PORT_ADDR_WIDTH),
        .DATA_WIDTH(DATA_WIDTH),
        .DQM_WIDTH(DQM_WIDTH),
        .PORT_OUTPUT_WIDTH(PORT_OUTPUT_WIDTH)
    ) legacy_fb_write_if();
    mem_port_if #(
        .PORT_ADDR_WIDTH(PORT_ADDR_WIDTH),
        .DATA_WIDTH(DATA_WIDTH),
        .DQM_WIDTH(DQM_WIDTH),
        .PORT_OUTPUT_WIDTH(PORT_OUTPUT_WIDTH)
    ) indexed_fb_read_if();
    mem_port_if #(
        .PORT_ADDR_WIDTH(PORT_ADDR_WIDTH),
        .DATA_WIDTH(DATA_WIDTH),
        .DQM_WIDTH(DQM_WIDTH),
        .PORT_OUTPUT_WIDTH(PORT_OUTPUT_WIDTH)
    ) indexed_fb_write_if();
    mem_port_if #(
        .PORT_ADDR_WIDTH(PORT_ADDR_WIDTH),
        .DATA_WIDTH(DATA_WIDTH),
        .DQM_WIDTH(DQM_WIDTH),
        .PORT_OUTPUT_WIDTH(PORT_OUTPUT_WIDTH)
    ) extended_fb_read_if();
    mem_port_if #(
        .PORT_ADDR_WIDTH(PORT_ADDR_WIDTH),
        .DATA_WIDTH(DATA_WIDTH),
        .DQM_WIDTH(DQM_WIDTH),
        .PORT_OUTPUT_WIDTH(PORT_OUTPUT_WIDTH)
    ) extended_fb_write_if();
    mem_port_if #(
        .PORT_ADDR_WIDTH(PORT_ADDR_WIDTH),
        .DATA_WIDTH(DATA_WIDTH),
        .DQM_WIDTH(DQM_WIDTH),
        .PORT_OUTPUT_WIDTH(PORT_OUTPUT_WIDTH)
    ) attribute_fb_read_if();
    mem_port_if #(
        .PORT_ADDR_WIDTH(PORT_ADDR_WIDTH),
        .DATA_WIDTH(DATA_WIDTH),
        .DQM_WIDTH(DQM_WIDTH),
        .PORT_OUTPUT_WIDTH(PORT_OUTPUT_WIDTH)
    ) attribute_fb_write_if();

    wire legacy_fb_ports_idle_w;
    wire indexed_fb_ports_idle_w;
    wire attribute_fb_ports_idle_w;
    wire extended_fb_owner_w;
    wire attribute_fb_owner_w;
    wire legacy_fb_selected_w;
    wire indexed_fb_port_selected_w;
    wire attribute_fb_selected_w;
    // Keep ownership continuous across the normal upload-to-display change
    // ($C0B1 $44 -> $BD). The raw display selector acquires the ports before
    // the frame-latched renderer starts; attribute_active_w retains them
    // through the corresponding frame-latched shutdown.
    wire attribute_fb_request_w =
        (voc_attribute_write_w && c0b_extension_access_w) ||
        voc_attribute_display_w ||
        attribute_active_w;

    // A mode write can arrive while either framebuffer has an accepted SDRAM
    // request in the CDC. Keep routing both response ports to the old client
    // until it has consumed every final ready pulse. Apple Reset drops both
    // requested extended owners immediately, but does not change the physical
    // mux until the outgoing client is idle.
    framebuffer_port_owner framebuffer_owner (
        .clk_i(clk_logic_w),
        .device_reset_n_i(device_reset_n_w),
        .system_reset_n_i(system_reset_n_w),
        .indexed_request_i(indexed_mode_w),
        .attribute_request_i(attribute_fb_request_w),
        .legacy_ports_idle_i(legacy_fb_ports_idle_w),
        .indexed_ports_idle_i(indexed_fb_ports_idle_w),
        .attribute_ports_idle_i(attribute_fb_ports_idle_w),
        .extended_owner_o(extended_fb_owner_w),
        .attribute_owner_o(attribute_fb_owner_w),
        .legacy_port_selected_o(legacy_fb_selected_w),
        .indexed_port_selected_o(indexed_fb_port_selected_w),
        .attribute_port_selected_o(attribute_fb_selected_w)
    );

    mem_if_mux fb_read_mux (
        .switch(extended_fb_owner_w),
        .controller(mem_ports[FB_READ_PORT]),
        .client_0(legacy_fb_read_if),
        .client_1(extended_fb_read_if)
    );

    mem_if_mux fb_write_mux (
        .switch(extended_fb_owner_w),
        .controller(mem_ports[FB_WRITE_PORT]),
        .client_0(legacy_fb_write_if),
        .client_1(extended_fb_write_if)
    );

    mem_if_mux extended_read_mux (
        .switch(attribute_fb_owner_w),
        .controller(extended_fb_read_if),
        .client_0(indexed_fb_read_if),
        .client_1(attribute_fb_read_if)
    );

    mem_if_mux extended_write_mux (
        .switch(attribute_fb_owner_w),
        .controller(extended_fb_write_if),
        .client_0(indexed_fb_write_if),
        .client_1(attribute_fb_write_if)
    );

    wire [7:0] indexed_r_w;
    wire [7:0] indexed_g_w;
    wire [7:0] indexed_b_w;

    // "YYYYMMDDhhmmss" -> packed BCD: each ASCII digit's low nibble.
    function automatic logic [55:0] datetime_bcd(input logic [111:0] text);
        for (int i = 0; i < 14; i++)
            datetime_bcd[4*i +: 4] = text[8*i +: 4];
    endfunction

    indexed_framebuffer_720p #(
        .ENABLE(INDEXED_640X360_ENABLE),
        .BUILD_BCD(datetime_bcd(`BUILD_DATETIME)),
        .PAGE0_WORD_BASE(21'h020000),
        .PAGE1_WORD_BASE(21'h030000),
        .OVERLAY_PAGE0_WORD_BASE(21'h050000),
        .OVERLAY_PAGE1_WORD_BASE(21'h058000)
    ) indexed_framebuffer (
        .clk(clk_logic_w),
        .clk_pixel(clk_pixel_w),
        .rst_n(device_reset_n_w),
        .port_enable_i(indexed_fb_port_selected_w),
        .access_enable_i(c0b_extension_access_w),
        .a2bus_if(a2bus_if),
        .fb_write_port(indexed_fb_write_if),
        .fb_read_port(indexed_fb_read_if),
        .hdmi_cx(hdmi_x),
        .hdmi_cy(hdmi_y),
        .r_o(indexed_r_w),
        .g_o(indexed_g_w),
        .b_o(indexed_b_w),
        .mode_enable_o(indexed_mode_w),
        .data_o(indexed_d_w),
        .rd_en_o(indexed_rd_w),
        .write_drops_o(indexed_write_drops_w),
        .e1_text_capture_armed_o(indexed_e1_text_capture_armed_w),
        .ports_idle_o(indexed_fb_ports_idle_w)
    );

    shr_attribute_plane #(
        .PAGE0_WORD_BASE(21'h040000),
        .PAGE1_WORD_BASE(21'h042000)
    ) shr_attribute_plane (
        .clk_i(clk_logic_w),
        .reset_n_i(device_reset_n_w),
        .port_enable_i(attribute_fb_selected_w),
        .a2bus_if(a2bus_if),
        .write_port(attribute_fb_write_if),
        .read_port(attribute_fb_read_if),
        .attribute_write_i(
            voc_attribute_write_w && c0b_extension_access_w
        ),
        .capture_disable_i(indexed_e1_text_capture_armed_w),
        .write_page0_i(voc_write_page0_w),
        .line_request_i(attribute_line_request_w),
        .line_bank_i(attribute_line_bank_w),
        .line_number_i(attribute_line_number_w),
        .prefetch_request_i(attribute_prefetch_request_w),
        .prefetch_bank_i(attribute_prefetch_bank_w),
        .prefetch_line_i(attribute_prefetch_line_w),
        .line_word_address_i(attribute_word_address_w),
        .line_word_o(attribute_word_w),
        .line_ready_o(attribute_line_ready_w),
        .palette_index_i(attribute_palette_index_w),
        .palette_rgb_o(attribute_palette_rgb_w),
        .write_drops_o(),
        .ports_idle_o(attribute_fb_ports_idle_w)
    );

    sdram_framebuffer #(
        .HDMI_WIDTH(1280),
        .HDMI_HEIGHT(720),
        .H_SCALE(2),
        .GS_ASPECT_4_3(1),
        .TEST_PATTERN(0),  // 0=normal operation
        .THRESHOLD_DIAG(0) // EXP 22: 0=normal colors, 1=binary threshold
    ) sdram_framebuffer (
        .clk(clk_logic_w),
        .clk_pixel(clk_pixel_w),
        .rst_n(device_reset_n_w),
        .port_enable_i(legacy_fb_selected_w),

        .fb_vsync(fb_vsync_mux_w),
        .fb_we(fb_we_mux_w),
        .fb_data(fb_data_mux_w),
        .fb_width(fb_width_w),
        .fb_height(fb_height_w),

        .fb_write_port(legacy_fb_write_if),
        .fb_read_port(legacy_fb_read_if),

        .hdmi_cx(hdmi_x),
        .hdmi_cy(hdmi_y),

        .r_o(fb_r_w),
        .g_o(fb_g_w),
        .b_o(fb_b_w),

        .border_color(border_rgb666_w),
        .scanline_en(scanline_effect_w),
        .sleep_i(sleep_w && HDMI_SLEEP_ENABLE),

        .dbg_fifo_level_o(fb_dbg_fifo_level_w),
        .dbg_fifo_highwater_o(fb_dbg_fifo_highwater_w),
        .dbg_fifo_overflow_o(fb_dbg_fifo_overflow_w),
        .dbg_fetch_start_o(fb_dbg_fetch_start_w),
        .dbg_fetch_done_o(fb_dbg_fetch_done_w),
        .dbg_read_blocked_o(fb_dbg_read_blocked_w),
        .dbg_yield_busy_o(fb_dbg_yield_busy_w),
        .dbg_late_line_o(fb_dbg_late_line_w),
        .dbg_line_not_ready_o(fb_dbg_line_not_ready_w),
        .dbg_line_lag_max_o(fb_dbg_line_lag_max_w),
        .dbg_ready_phase_err_o(fb_dbg_ready_phase_err_w),
        .dbg_vsync_raw_o(fb_dbg_vsync_raw_w),
        .dbg_frame_start_accept_o(fb_dbg_frame_start_accept_w),
        .dbg_frame_start_reject_o(fb_dbg_frame_start_reject_w),
        .dbg_flags_o(fb_dbg_flags_w),
        .ports_idle_o(legacy_fb_ports_idle_w)
    );

    // Optional Apple direct-display CDC. The progressive VGC line buffer
    // already produces RGB in clk_pixel_w and needs no raw multi-bit crossing.
    reg [7:0] dd_r_pixel_r;
    reg [7:0] dd_g_pixel_r;
    reg [7:0] dd_b_pixel_r;
    always @(posedge clk_pixel_w) begin
        dd_r_pixel_r <= dd_r_w;
        dd_g_pixel_r <= dd_g_w;
        dd_b_pixel_r <= dd_b_w;
    end

    // Select display source. Progressive E0/E1 SHR is line-buffered directly
    // into the HDMI pixel domain and changes ownership only at frame start.
    wire [7:0] base_display_r_w = USE_DIRECT_DISPLAY ? dd_r_pixel_r : fb_r_w;
    wire [7:0] base_display_g_w = USE_DIRECT_DISPLAY ? dd_g_pixel_r : fb_g_w;
    wire [7:0] base_display_b_w = USE_DIRECT_DISPLAY ? dd_b_pixel_r : fb_b_w;
    wire [7:0] legacy_display_r_w = progressive_mode_active_pixel_w ?
        progressive_r_w : base_display_r_w;
    wire [7:0] legacy_display_g_w = progressive_mode_active_pixel_w ?
        progressive_g_w : base_display_g_w;
    wire [7:0] legacy_display_b_w = progressive_mode_active_pixel_w ?
        progressive_b_w : base_display_b_w;

    // Port ownership and visible selection are deliberately separate. Reset
    // can hide indexed RGB immediately while a final accepted SDRAM response
    // still drains through the indexed client's physical port route.
    wire indexed_fb_visible_pixel_w;
    indexed_visible_select indexed_display_select (
        .clk_pixel_i(clk_pixel_w),
        .system_reset_n_i(system_reset_n_w),
        .indexed_port_selected_i(indexed_fb_port_selected_w),
        .indexed_mode_i(indexed_mode_w),
        .indexed_visible_o(indexed_fb_visible_pixel_w)
    );

    wire [7:0] display_r_w = indexed_fb_visible_pixel_w ?
        indexed_r_w : legacy_display_r_w;
    wire [7:0] display_g_w = indexed_fb_visible_pixel_w ?
        indexed_g_w : legacy_display_g_w;
    wire [7:0] display_b_w = indexed_fb_visible_pixel_w ?
        indexed_b_w : legacy_display_b_w;

    // HDMI

    reg show_debug_overlay_r = SHOW_OVERLAY_ON_STARTUP;

    wire [7:0] debug_r_w;
    wire [7:0] debug_g_w;
    wire [7:0] debug_b_w;
    DebugOverlay #(
        .VERSION(`BUILD_DATETIME),  // 14-digit timestamp version
        .ENABLE(DEBUG_OVERLAY_ENABLE)
    ) debug_overlay (
        .clk_i          (clk_pixel_w),
        .reset_n (device_reset_n_w),
        .enable_i(show_debug_overlay_r),

        .hex_values ({
            fb_dbg_fifo_level_w,
            fb_dbg_fifo_highwater_w,
            fb_dbg_fifo_overflow_w,
            fb_dbg_line_not_ready_w,
            fb_dbg_line_lag_max_w,
            fb_dbg_vsync_raw_w,
            fb_dbg_frame_start_accept_w,
            fb_dbg_frame_start_reject_w
        }),

        .debug_bits_0_i (fb_dbg_flags_w),
        .debug_bits_1_i ({
            1'b0,
            scanline_effect_w,
            use_vgc_r,
            a2mem_if.SHRG_MODE,
            a2mem_if.HIRES_MODE,
            a2mem_if.TEXT_MODE,
            sdram_init_complete,
            sleep_w
        }),

        .screen_x_i     (hdmi_x),
        .screen_y_i     (hdmi_y),

        .r_i            (display_r_w),
        .g_i            (display_g_w),
        .b_i            (display_b_w),

        .r_o            (debug_r_w),
        .g_o            (debug_g_w),
        .b_o            (debug_b_w)
    );  

    logic [2:0] tmds;
    wire tmdsClk;

    // Break the renderer/palette/mux path from the TMDS encoder. At 720p the
    // 74.25 MHz pixel period is too short for both halves in one cycle.
    reg [7:0] hdmi_input_r_r;
    reg [7:0] hdmi_input_g_r;
    reg [7:0] hdmi_input_b_r;
    always @(posedge clk_pixel_w) begin
        hdmi_input_r_r <= debug_r_w;
        hdmi_input_g_r <= debug_g_w;
        hdmi_input_b_r <= debug_b_w;
    end

    hdmi #(
        .VIDEO_ID_CODE(4),
        .DVI_OUTPUT(0),
        .TMDS_INPUT_PIPELINE(1),
        .VIDEO_REFRESH_RATE(60.0),
        .IT_CONTENT(1),
        .AUDIO_RATE(AUDIO_RATE),
        .AUDIO_BIT_WIDTH(AUDIO_BIT_WIDTH),
        .VENDOR_NAME({"Unknown", 8'd0}),  // Must be 8 bytes null-padded 7-bit ASCII
        .PRODUCT_DESCRIPTION({"FPGA", 96'd0}),  // Must be 16 bytes null-padded 7-bit ASCII
        .SOURCE_DEVICE_INFORMATION(8'h00), // See README.md or CTA-861-G for the list of valid codes
        .START_X(0),
        .START_Y(0)
    ) hdmi (
        .clk_pixel_x5(clk_hdmi_w),
        .clk_pixel(clk_pixel_w),
        .clk_audio(clk_audio_w),
        .rgb({
            hdmi_input_r_r,
            hdmi_input_g_r,
            hdmi_input_b_r
        }),
        .reset(~device_reset_n_w),
        .audio_sample_word(audio_sample_word),
        .tmds(tmds),
        .tmds_clock(tmdsClk),
        .cx(hdmi_x),
        .cy(hdmi_y),
        .frame_width(),
        .frame_height(),
        .screen_width(),
        .screen_height()
    );

    // Gowin LVDS output buffer
    ELVDS_TBUF tmds_bufds[3:0] (
        .I({clk_pixel_w, tmds}),
        .O({tmds_clk_p, tmds_d_p}),
        .OB({tmds_clk_n, tmds_d_n}),
        .OEN(sleep_w && HDMI_SLEEP_ENABLE)
    );

    wire s2_debounced_w;
    debounce #(
        .DEBOUNCE_TIME(10000)
    ) debounce_a2reset (
        .clk(clk_logic_w),
        .rst(~device_reset_n_w),
        .i(s2),
        .o(s2_debounced_w)
    );

    reg prev_button_s2 = 1'b0;
    wire button_s2_posedge_w = s2_debounced_w && !prev_button_s2;
    always @(posedge clk_logic_w) begin 
        prev_button_s2 <= s2_debounced_w;
        if (button_s2_posedge_w) begin
            show_debug_overlay_r <= !show_debug_overlay_r;
        end
        //led <= {4'b1111, !picosoc_led};
        //if (!s2) 
        led <= {!a2mem_if.TEXT_MODE, !a2mem_if.SHRG_MODE, !a2mem_if.HIRES_MODE, !a2mem_if.RAMWRT, !a2mem_if.STORE80};
        //if (!s2) led <= {!a2mem_if.TEXT_MODE, !a2mem_if.MIXED_MODE, !a2mem_if.HIRES_MODE, !a2mem_if.RAMWRT, !a2mem_if.STORE80};
        //if (!s2) led <= {!a2mem_if.TEXT_MODE, !a2mem_if.MIXED_MODE, !a2mem_if.HIRES_MODE, !a2mem_if.AN3, !a2mem_if.STORE80};
        //else led <= {!vdp_unlocked_w, ~vdp_gmode_w};
        //else led <= {!vdp_unlocked_w, dip_switches_n_w};
    end


endmodule
