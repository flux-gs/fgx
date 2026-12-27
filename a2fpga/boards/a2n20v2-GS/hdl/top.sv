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

    parameter bit APPLE_SPEAKER_ENABLE = 0,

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
    // The IIgs slot clock monitor can momentarily report sleep while the GS
    // is active. Keep HDMI continuous, as on the Enhanced and a2p25 builds.
    parameter bit HDMI_SLEEP_ENABLE = 0,
    parameter bit IRQ_OUT_ENABLE = 1,           // Allow driving IRQ to Apple bus
    parameter bit BUS_DATA_OUT_ENABLE = 1       // Allow driving data to Apple bus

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

    // SD card, in SPI mode: CMD is its input, DAT0 its output, DAT3 its select.
    // DAT1 and DAT2 are only held up.
    output sd_clk,
    output sd_cmd,
    input  sd_dat0,
    input  sd_dat1,
    input  sd_dat2,
    output sd_dat3,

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
    localparam DOC_MEM_PORT      = 0;   // Ensoniq DOC read from sound memory
    localparam LAYER0_PORT       = 1;   // The picture: two ports turn about
    localparam LAYER1_PORT       = 2;
    localparam FB_READ_PORT      = 3;   // Text lines, and the blitter's reads
    localparam SHADOW_READ_PORT  = 4;   // Mirror reads of the IIgs's screen memory
    localparam SHADOW_WRITE_PORT = 5;   // The IIgs's writes to its screen memory
    localparam FB_WRITE_PORT     = 6;   // Text, pixel and tile writes
    localparam GLU_MEM_PORT      = 7;   // GLU write to sound memory
    localparam LIVING_PORT       = 8;   // The living layer, when nobody else asks
    localparam NUM_PORTS         = 9;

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
            ENSONIQ_WORD_BASE,  // [0] DOC read
            21'h000000,         // [1] picture, absolute
            21'h000000,         // [2] picture, absolute
            FB_WORD_BASE,       // [3] FB read
            SHADOW_WORD_BASE,   // [4] Shadow read
            SHADOW_WORD_BASE,   // [5] Shadow write
            FB_WORD_BASE,       // [6] FB write
            ENSONIQ_WORD_BASE,  // [7] GLU write
            21'h000000          // [8] living layer, absolute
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
    wire sw_sharp_shr_w = !dip_switches_n_w[0];
    wire sw_apple_speaker_w = !dip_switches_n_w[1];
    wire sw_slot_7_w = !dip_switches_n_w[2];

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

    // FGX runs on a IIgs alone.  Taken for a II or IIe, the card would read
    // fast-RAM traffic as screen data and switch settings.
    apple_bus #(
        .GS_ONLY(1'b1),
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

    wire [7:0] capture_drops_w;

    iigs_capture iigs_capture (
        .a2bus_if(a2bus_if),
        .a2mem_if(a2mem_if),
        .mem_if(mem_ports[SHADOW_WRITE_PORT]),
        .dropped_o(capture_drops_w)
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

    wire indexed_mode_w;
    wire [7:0] indexed_d_w;
    wire indexed_rd_w;
    wire [7:0] indexed_write_drops_w;

    // Video

    // HDMI raster position (from HDMI encoder, pixel clock domain)
    wire [10:0] hdmi_x;
    wire [9:0] hdmi_y;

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
    assign ssc_uart_rx = 1'b1;          // the pins are the microcontroller's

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

    // The microcontroller, on the UART pins (mcu/README.md)

    wire [7:0] mcu_d_w;
    wire mcu_rd_w;
    card_mailbox card_mailbox (
        .clk(clk_logic_w),
        .rst_n(device_reset_n_w),
        .system_reset_n_i(system_reset_n_w),
        .access_i(c0b_extension_access_w),
        .a2bus_if(a2bus_if),
        .data_o(mcu_d_w),
        .rd_en_o(mcu_rd_w),
        .sound_data_o(mcu_sound_d_w),
        .sound_valid_o(mcu_sound_valid_w),
        .sound_start_o(mcu_sound_start_w),
        .sound_end_o(mcu_sound_end_w),
        .sound_want_i(mcu_sound_want_w),
        .sound_asked_o(mcu_sound_asked_w),
        .uart_tx_o(uart_tx),
        .uart_rx_i(uart_rx)
    );

    // Sound that the microcontroller makes, which is added to the rest further
    // down.  Its samples are taken 44,100 times a second, at a pulse of the 27 MHz
    // clock, two of this one's long.
    wire [7:0] mcu_sound_d_w;
    wire mcu_sound_valid_w, mcu_sound_start_w, mcu_sound_end_w;
    wire mcu_sound_want_w, mcu_sound_asked_w;
    wire signed [15:0] mcu_sound_l_w, mcu_sound_r_w;
    wire clk_audio_process_pulse_w;
    reg mcu_sound_pulse_r, mcu_sound_pulse_was_r;
    reg mcu_sound_reset_r;
    always @(posedge clk_logic_w) begin
        mcu_sound_reset_r <= !device_reset_n_w || !system_reset_n_w;
        mcu_sound_pulse_r <= clk_audio_process_pulse_w;
        mcu_sound_pulse_was_r <= mcu_sound_pulse_r;
    end
    card_sound card_sound (
        .clk(clk_logic_w),
        .reset_i(mcu_sound_reset_r),
        .data_i(mcu_sound_d_w),
        .valid_i(mcu_sound_valid_w),
        .start_i(mcu_sound_start_w),
        .end_i(mcu_sound_end_w),
        .want_o(mcu_sound_want_w),
        .asked_i(mcu_sound_asked_w),
        .sample_i(mcu_sound_pulse_r && !mcu_sound_pulse_was_r),
        .left_o(mcu_sound_l_w),
        .right_o(mcu_sound_r_w)
    );

    // The SD card, whose sectors go through two addresses that are the picture's
    // otherwise.

    wire [7:0] sd_d_w;
    wire sd_rd_w;
    wire sd_ports_w;
    wire sd_direct_w;                       // straight to the picture's memory
    wire [31:0] sd_direct_d_w;
    wire sd_direct_take_w;
    sd_card sd_card (
        .clk(clk_logic_w),
        .reset_n_i(device_reset_n_w),
        .system_reset_n_i(system_reset_n_w),
        .access_i(c0b_extension_access_w),
        .a2bus_if(a2bus_if),
        .data_o(sd_d_w),
        .rd_en_o(sd_rd_w),
        .ports_o(sd_ports_w),
        .direct_valid_o(sd_direct_w),
        .direct_data_o(sd_direct_d_w),
        .direct_take_i(sd_direct_take_w),
        .sd_clk_o(sd_clk),
        .sd_cmd_o(sd_cmd),
        .sd_dat0_i(sd_dat0),
        .sd_dat3_o(sd_dat3)
    );
    wire picture_access_w = c0b_extension_access_w &&
        !(sd_ports_w && a2bus_if.addr[15:1] == 15'h6059);

    // Data output

    assign data_out_en_w = c0b_signature_rd_w || sd_rd_w ||
        indexed_rd_w || mcu_rd_w || sg_rd_w || mb_rd || ssc_rd;

    assign data_out_w = c0b_signature_rd_w ? c0b_signature_d_w :
        sd_rd_w ? sd_d_w :
        indexed_rd_w ? indexed_d_w :
        mcu_rd_w ? mcu_d_w :
        sg_rd_w ? sg_d_w :
        ssc_rd ? ssc_d_w :
        mb_rd ? mb_d_w : 
        a2bus_if.data;

    // Interrupts

    assign irq_n_w = mb_irq_n && ssc_irq_n;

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

    // The Ensoniq copy's counters, read through the register file at $00E0.
    wire [7:0] sg_wq_drops_w;
    wire [31:0] sg_fetches_w;
    wire [31:0] sg_late_w;
    wire [23:0] sg_mixes_w;
    wire [31:0] sg_clips_w;
    wire sg_split_w;              // $00F0 bit 0, from the register file
    wire sg_turn_w;               // each oscillator's turn, for sound_wires
    wire [4:0] sg_turn_osc_w;
    wire signed [17:0] sg_turn_sound_w;
    wire sg_turn_last_w;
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
        .split_i(sg_split_w),
        .data_o(sg_d_w),
        .rd_en_o(sg_rd_w),

        .audio_l_o(sg_audio_l),
        .audio_r_o(sg_audio_r),

        .debug_osc_en_o(doc_osc_en_w),
        .debug_osc_mode_o(doc_osc_mode_w),
        .debug_osc_halt_o(doc_osc_halt_w),

        .glu_mem_if(mem_ports[GLU_MEM_PORT]),
        .doc_mem_if(mem_ports[DOC_MEM_PORT]),
        .glu_wq_drops_o(sg_wq_drops_w),
        .turn_o(sg_turn_w),
        .turn_osc_o(sg_turn_osc_w),
        .turn_sound_o(sg_turn_sound_w),
        .turn_last_o(sg_turn_last_w),
        .diag_fetches_o(sg_fetches_w),
        .diag_late_o(sg_late_w),
        .diag_mixes_o(sg_mixes_w),
        .diag_clips_o(sg_clips_w)
    );

    // Extend all the unsigned audio signals to 13 bits
    wire [12:0] speaker_audio_ext_w = {speaker_audio_w, 12'b0};
    wire [12:0] mb_audio_l_ext_w = {mb_audio_l, 3'b0};
    wire [12:0] mb_audio_r_ext_w = {mb_audio_r, 3'b0};

    // Combine all the audio sources into a single 16-bit signed audio signal
    // Registered to break timing path through 4-input addition chain
    // The sum is taken in 18 bits and limited to 16, so a loud Ensoniq peak
    // with the speaker or Mockingboard on top clips instead of wrapping to the
    // opposite extreme.
    function automatic logic signed [15:0] clamp16(input logic signed [17:0] v);
        if (v > 18'sd32767)       clamp16 = 16'sh7FFF;
        else if (v < -18'sd32768) clamp16 = 16'sh8000;
        else                      clamp16 = v[15:0];
    endfunction
    wire signed [17:0] core_sum_l_w = $signed({{2{sg_audio_l[15]}}, sg_audio_l}) +
        $signed({5'd0, MOCKINGBOARD_ENABLE ? mb_audio_l_ext_w : 13'd0}) +
        $signed({5'd0, (APPLE_SPEAKER_ENABLE || sw_apple_speaker_w) ? speaker_audio_ext_w : 13'd0});
    wire signed [17:0] core_sum_r_w = $signed({{2{sg_audio_r[15]}}, sg_audio_r}) +
        $signed({5'd0, MOCKINGBOARD_ENABLE ? mb_audio_r_ext_w : 13'd0}) +
        $signed({5'd0, (APPLE_SPEAKER_ENABLE || sw_apple_speaker_w) ? speaker_audio_ext_w : 13'd0});
    reg signed [15:0] core_audio_l_r;
    reg signed [15:0] core_audio_r_r;
    always @(posedge clk_logic_w) begin
        core_audio_l_r <= clamp16(core_sum_l_w);
        core_audio_r_r <= clamp16(core_sum_r_w);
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
    // The toggle flips one audio clock after the payload changes, so the
    // payload has settled before the toggle can be seen: the pixel side takes
    // the payload through the same two-stage chain as the toggle, and with
    // both changing on one edge it could catch some bits old and some new.
    // The microcontroller's sound joins here, past the filter, which is for the
    // Ensoniq's.  It changes just after one pulse and is taken at the next.
    reg signed [15:0] mcu_sound_l_r, mcu_sound_r_r;
    reg signed [15:0] audio_sum_l_r, audio_sum_r_r;
    always @(posedge clk_audio_process_w) begin
        mcu_sound_l_r <= mcu_sound_l_w;
        mcu_sound_r_r <= mcu_sound_r_w;
        audio_sum_l_r <= clamp16({{2{processed_audio_sample_word[0][15]}}, processed_audio_sample_word[0]} +
            {{2{mcu_sound_l_r[15]}}, mcu_sound_l_r});
        audio_sum_r_r <= clamp16({{2{processed_audio_sample_word[1][15]}}, processed_audio_sample_word[1]} +
            {{2{mcu_sound_r_r[15]}}, mcu_sound_r_r});
    end

    reg [15:0] audio_sample_hold_r[1:0];
    reg audio_sample_toggle_r;
    reg audio_sample_pending_r;
    always @(posedge clk_audio_process_w or negedge device_reset_n_w) begin
        if (!device_reset_n_w) begin
            audio_sample_hold_r[0] <= 16'd0;
            audio_sample_hold_r[1] <= 16'd0;
            audio_sample_toggle_r <= 1'b0;
            audio_sample_pending_r <= 1'b0;
        end else if (clk_audio_process_pulse_w) begin
            audio_sample_hold_r[0] <= audio_sum_l_r;
            audio_sample_hold_r[1] <= audio_sum_r_r;
            audio_sample_pending_r <= 1'b1;
        end else if (audio_sample_pending_r) begin
            audio_sample_toggle_r <= ~audio_sample_toggle_r;
            audio_sample_pending_r <= 1'b0;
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

    // The picture: FGX's console, or the IIgs's own screen while the console
    // is off.
    // console_on_r follows the console's mode, and goes off only once its last
    // request is answered, so that its line fetch starts clean the next time.
    reg console_on_r;
    wire console_wanted_w = system_reset_n_w && indexed_mode_w;
    wire indexed_fb_ports_idle_w;
    always @(posedge clk_logic_w or negedge device_reset_n_w) begin
        if (!device_reset_n_w)
            console_on_r <= 1'b0;
        else if (console_wanted_w || indexed_fb_ports_idle_w)
            console_on_r <= console_wanted_w;
    end

    wire [7:0] indexed_r_w;
    wire [7:0] indexed_g_w;
    wire [7:0] indexed_b_w;
    wire [7:0] indexed_late_w;

    // "YYYYMMDDhhmmss" -> packed BCD: each ASCII digit's low nibble.
    function automatic logic [55:0] datetime_bcd(input logic [111:0] text);
        for (int i = 0; i < 14; i++)
            datetime_bcd[4*i +: 4] = text[8*i +: 4];
    endfunction

    indexed_framebuffer_720p #(
        .ENABLE(INDEXED_640X360_ENABLE),
        .BUILD_BCD(datetime_bcd(`BUILD_DATETIME)),
        .PORT_BASE(FB_WORD_BASE)
    ) indexed_framebuffer (
        .clk(clk_logic_w),
        .clk_pixel(clk_pixel_w),
        .rst_n(device_reset_n_w),
        .port_enable_i(console_on_r),
        .access_enable_i(picture_access_w),
        .a2bus_if(a2bus_if),
        .fb_write_port(mem_ports[FB_WRITE_PORT]),
        .fb_read_port(mem_ports[FB_READ_PORT]),
        .layer0_port(mem_ports[LAYER0_PORT]),
        .layer1_port(mem_ports[LAYER1_PORT]),
        .living_port(mem_ports[LIVING_PORT]),
        .hdmi_cx(hdmi_x),
        .hdmi_cy(hdmi_y),
        .r_o(indexed_r_w),
        .g_o(indexed_g_w),
        .b_o(indexed_b_w),
        .mode_enable_o(indexed_mode_w),
        .data_o(indexed_d_w),
        .rd_en_o(indexed_rd_w),
        .write_drops_o(indexed_write_drops_w),
        .late_lines_o(indexed_late_w),
        .ports_idle_o(indexed_fb_ports_idle_w),
        .direct_valid_i(sd_direct_w),
        .direct_data_i(sd_direct_d_w),
        .direct_take_o(sd_direct_take_w),
        .sound_diag_i({sg_mixes_w, sg_clips_w, sg_wq_drops_w, sg_late_w, sg_fetches_w}),
        .sound_split_o(sg_split_w),
        .turn_i(sg_turn_w),
        .turn_osc_i(sg_turn_osc_w),
        .turn_sound_i(sg_turn_sound_w),
        .turn_last_i(sg_turn_last_w)
    );

    wire [7:0] mirror_r_w;
    wire [7:0] mirror_g_w;
    wire [7:0] mirror_b_w;
    wire [7:0] mirror_late_w;

    mirror_720p mirror (
        .clk(clk_logic_w),
        .clk_pixel(clk_pixel_w),
        .rst_n(device_reset_n_w),
        .enable_i(!console_on_r),
        .sharp_i(sw_sharp_shr_w),
        .a2mem_if(a2mem_if),
        .mem_if(mem_ports[SHADOW_READ_PORT]),
        .hdmi_cx(hdmi_x),
        .hdmi_cy(hdmi_y),
        .r_o(mirror_r_w),
        .g_o(mirror_g_w),
        .b_o(mirror_b_w),
        .late_lines_o(mirror_late_w)
    );

    // The choice crosses to the pixel clock on its own: an Apple reset shows
    // the mirror at once, while the console's last request may still be out.
    wire indexed_fb_visible_pixel_w;
    indexed_visible_select indexed_display_select (
        .clk_pixel_i(clk_pixel_w),
        .system_reset_n_i(system_reset_n_w),
        .indexed_port_selected_i(console_on_r),
        .indexed_mode_i(indexed_mode_w),
        .indexed_visible_o(indexed_fb_visible_pixel_w)
    );

    wire [7:0] display_r_w = indexed_fb_visible_pixel_w ?
        indexed_r_w : mirror_r_w;
    wire [7:0] display_g_w = indexed_fb_visible_pixel_w ?
        indexed_g_w : mirror_g_w;
    wire [7:0] display_b_w = indexed_fb_visible_pixel_w ?
        indexed_b_w : mirror_b_w;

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
            capture_drops_w, mirror_late_w, indexed_write_drops_w,
            indexed_late_w, 8'd0, 8'd0, 8'd0, 8'd0
        }),

        .debug_bits_0_i (8'd0),
        .debug_bits_1_i ({
            2'b0,
            console_on_r,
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
    end


endmodule
