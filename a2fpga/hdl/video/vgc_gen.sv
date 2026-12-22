`timescale 1ns / 1ps
//
// Apple IIgs Video Graphics Controller — Unified Generator
//
// (c) 2023,2024,2025 Ed Anuff <ed@a2fpga.com>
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
// Description:
//
// Unified IIgs Super Hi-Res generator using the pixel stream interface.
// Based on vgc_fb.sv adapted to use pixel_clk_en gating.
//
// State machine: IDLE -> FETCH_SCB -> FETCH_PAL -> RENDER
// Supports physical 320x200 (4-bit, doubled to 640) and 640x200 (2-bit) SHR
// pages, plus 400-line and cropped 360-line E0/E1 progressive composition.
// Per-physical-scanline palette loading from VGC blockram.
//
// Outputs 640 pixels per visible scanline through pixel_stream_if.
//

// Pure logical-to-physical row mapper kept separate from the renderer state
// machine so the 360-line crop boundaries can be checked in isolation.
module vgc_source_row_mapper (
    input  logic [2:0] display_mode_i,
    input  logic       standard_bank_i,
    input  logic [4:0] crop_start_page0_i,
    input  logic [4:0] crop_start_page1_i,
    input  logic [8:0] scanline_i,
    output logic       scanline_valid_o,
    output logic       bank_o,
    output logic [7:0] physical_line_o
);

    localparam [2:0] MODE_ALTERNATING     = 3'b001;
    localparam [2:0] MODE_STACKED         = 3'b010;
    localparam [2:0] MODE_ALT_CROP_360    = 3'b101;
    localparam [2:0] MODE_STACK_CROP_360  = 3'b110;

    // The control block clamps these values to 0..20. Clamp again locally so
    // an unknown or partially-updated valid value cannot select beyond
    // physical SHR row 199.
    logic [4:0] crop_start_page0_safe_w;
    logic [4:0] crop_start_page1_safe_w;

    assign crop_start_page0_safe_w =
        (crop_start_page0_i > 5'd20) ? 5'd20 : crop_start_page0_i;
    assign crop_start_page1_safe_w =
        (crop_start_page1_i > 5'd20) ? 5'd20 : crop_start_page1_i;

    always @* begin
        scanline_valid_o = 1'b0;
        bank_o = 1'b1;
        physical_line_o = 8'd0;

        case (display_mode_i)
            MODE_ALTERNATING: begin
                scanline_valid_o = scanline_i < 9'd400;
                if (scanline_i < 9'd400) begin
                    physical_line_o = scanline_i[8:1];
                    bank_o = scanline_i[0];
                end
            end

            MODE_STACKED: begin
                scanline_valid_o = scanline_i < 9'd400;
                if (scanline_i < 9'd200) begin
                    physical_line_o = scanline_i[7:0];
                    bank_o = 1'b0;
                end else if (scanline_i < 9'd400) begin
                    physical_line_o = 8'(scanline_i - 9'd200);
                    bank_o = 1'b1;
                end
            end

            MODE_ALT_CROP_360: begin
                scanline_valid_o = scanline_i < 9'd360;
                if (scanline_i < 9'd360) begin
                    bank_o = scanline_i[0];
                    if (scanline_i[0]) begin
                        physical_line_o =
                            {3'b000, crop_start_page1_safe_w} +
                            scanline_i[8:1];
                    end else begin
                        physical_line_o =
                            {3'b000, crop_start_page0_safe_w} +
                            scanline_i[8:1];
                    end
                end
            end

            MODE_STACK_CROP_360: begin
                scanline_valid_o = scanline_i < 9'd360;
                if (scanline_i < 9'd180) begin
                    physical_line_o =
                        {3'b000, crop_start_page0_safe_w} +
                        scanline_i[7:0];
                    bank_o = 1'b0;
                end else if (scanline_i < 9'd360) begin
                    physical_line_o =
                        {3'b000, crop_start_page1_safe_w} +
                        8'(scanline_i - 9'd180);
                    bank_o = 1'b1;
                end
            end

            default: begin
                // Standard and reserved modes use the normal IIgs page select.
                // Crop inputs are deliberately unused in this path.
                scanline_valid_o = scanline_i < 9'd200;
                if (scanline_i < 9'd200) begin
                    bank_o = standard_bank_i;
                    physical_line_o = scanline_i[7:0];
                end
            end
        endcase
    end

endmodule

// Pure packed-nibble decoder for enhanced 320-mode SHR.  Keeping this small
// block independent makes byte/nibble ordering directly regression-testable.
module vgc_attribute_index_decoder (
    input  logic [31:0] pixel_word_i,
    input  logic [31:0] attribute_word_i,
    input  logic [3:0]  pixel_sub_count_i,
    input  logic        color_fill_i,
    input  logic [7:0]  previous_index_i,
    output logic [7:0]  index_o
);

    logic [7:0] pixel_byte_w;
    logic [7:0] attribute_byte_w;
    logic [3:0] pixel_nibble_w;
    logic [3:0] palette_nibble_w;
    logic [7:0] raw_index_w;

    always_comb begin
        case (pixel_sub_count_i[3:2])
            2'd0: begin
                pixel_byte_w = pixel_word_i[7:0];
                attribute_byte_w = attribute_word_i[7:0];
            end
            2'd1: begin
                pixel_byte_w = pixel_word_i[15:8];
                attribute_byte_w = attribute_word_i[15:8];
            end
            2'd2: begin
                pixel_byte_w = pixel_word_i[23:16];
                attribute_byte_w = attribute_word_i[23:16];
            end
            default: begin
                pixel_byte_w = pixel_word_i[31:24];
                attribute_byte_w = attribute_word_i[31:24];
            end
        endcase

        if (pixel_sub_count_i[1]) begin
            pixel_nibble_w = pixel_byte_w[3:0];
            palette_nibble_w = attribute_byte_w[3:0];
        end else begin
            pixel_nibble_w = pixel_byte_w[7:4];
            palette_nibble_w = attribute_byte_w[7:4];
        end

        raw_index_w = {palette_nibble_w, pixel_nibble_w};
        index_o = (color_fill_i && (pixel_nibble_w == 4'd0)) ?
            previous_index_i : raw_index_w;
    end

endmodule

`ifndef VGC_GEN_MAP_ONLY

module vgc_gen #(
    // Upper bound (in clk_i cycles) on any single wait for a memory response.
    // A lost SDRAM-port grant — e.g. while the framebuffer-owner handoff is in
    // flight — would otherwise leave a fetch/render wait hanging forever and
    // freeze the display. On expiry the current line is dropped and the state
    // machine re-arms on the next hsync. Any memory response or emitted pixel
    // continuously rearms the watchdog, so healthy rendering never trips it.
    parameter [15:0] STALL_LIMIT = 16'hFFFF
) (
    input wire clk_i,
    input wire reset_n_i,
    // 000 = standard 200-line SHR
    // 001 = 400-line progressive, alternating E0/E1
    // 010 = 400-line progressive, stacked E0 then E1
    // 101 = 360-line progressive, alternating cropped E0/E1
    // 110 = 360-line progressive, stacked cropped E0 then E1
    // Other values retain standard 200-line behavior.
    input wire [2:0] display_mode_i,
    input wire [4:0] crop_start_page0_i,
    input wire [4:0] crop_start_page1_i,
    input wire attribute_mode_i,

    // Apple II bus interfaces
    a2mem_if.slave a2mem_if,
    video_control_if.display video_control_if,

    // Pixel stream interface
    pixel_stream_if.generator pixel_stream,

    // VGC memory interface (to apple_memory DDR3 unified region)
    output        vgc_active_o,
    output        vgc_bank_o,       // 0 = E0/main, 1 = E1/aux
    output reg [12:0] vgc_address_o,
    output reg        vgc_rd_o,
    input [31:0]      vgc_data_i,
    input             vgc_ready_i,

    // Optional enhanced-SHR attribute row and palette cache.
    output             attribute_active_o,
    output reg         attribute_line_request_o,
    output reg         attribute_line_bank_o,
    output reg [7:0]   attribute_line_number_o,
    output reg         attribute_prefetch_request_o,
    output reg         attribute_prefetch_bank_o,
    output reg [7:0]   attribute_prefetch_line_o,
    output [5:0]       attribute_word_address_o,
    input [31:0]       attribute_word_i,
    input              attribute_line_ready_i,
    output [8:0]       attribute_palette_index_o,
    input [11:0]       attribute_palette_rgb_i,

    // Diagnostic: count of hsync events that arrived while we were
    // still rendering a previous line (i.e. silently dropped lines).
    // Resets on vsync; saturates at 8'hFF.
    output reg [7:0]  dbg_missed_hsync_o,

    // Diagnostic: pixel-word swaps that happened while the prefetched word
    // had NOT landed (next_word_rdy_r low) — each one repeats a stale word
    // AND phase-slips the rest of the line (the moving horizontal smear on
    // static SHR screens). Resets on vsync; saturates at 8'hFF.
    output reg [7:0]  dbg_starved_o
);

    // =========================================================================
    // VGC active signal — tells apple_memory to route aux BRAM to VGC
    // =========================================================================

    assign vgc_active_o = a2mem_if.SHRG_MODE;

    // =========================================================================
    // State machine
    // =========================================================================

    localparam ST_IDLE      = 3'd0;
    localparam ST_FETCH_SCB = 3'd1;
    localparam ST_FETCH_PAL = 3'd2;
    localparam ST_RENDER    = 3'd3;
    localparam ST_WAIT_ATTR = 3'd4;

    reg [2:0] state_r;
    reg [2:0] fetch_step_r;
    // Bounds any single wait on a memory response; see STALL_LIMIT above.
    reg [15:0] stall_watchdog_r;

    // =========================================================================
    // VRAM address constants
    // =========================================================================

    localparam [12:0] SCB_BASE     = 13'd8000;
    localparam [12:0] PALETTE_BASE = 13'd8064;

    // =========================================================================
    // Registers
    // =========================================================================

    reg shrg_mode_r;
    reg [2:0] display_mode_r;
    reg attribute_mode_r;
    reg attribute_line_active_r;
    reg [7:0] render_line_r;
    reg render_bank_r;
    reg [12:0] pix_addr_r;

    assign vgc_bank_o = render_bank_r;

    // Map the logical progressive scanline to the physical SHR page and row.
    // render_line_r registers this result before the existing row * 40 pixel
    // address path, keeping crop arithmetic out of that timing path. The same
    // physical row subsequently selects pixel data, the SCB, and its palette.
    wire render_scanline_valid_w;
    wire mapped_render_bank_w;
    wire [7:0] mapped_render_line_w;
    wire standard_render_bank_w = a2mem_if.PAGE2 ? 1'b0 : 1'b1;

    vgc_source_row_mapper source_row_mapper (
        .display_mode_i(display_mode_r),
        .standard_bank_i(standard_render_bank_w),
        .crop_start_page0_i(crop_start_page0_i),
        .crop_start_page1_i(crop_start_page1_i),
        .scanline_i(pixel_stream.scanline),
        .scanline_valid_o(render_scanline_valid_w),
        .bank_o(mapped_render_bank_w),
        .physical_line_o(mapped_render_line_w)
    );

    wire [8:0] next_scanline_w = pixel_stream.scanline + 9'd1;
    wire next_scanline_valid_w;
    wire next_render_bank_w;
    wire [7:0] next_render_line_w;

    vgc_source_row_mapper next_source_row_mapper (
        .display_mode_i(display_mode_r),
        .standard_bank_i(standard_render_bank_w),
        .crop_start_page0_i(crop_start_page0_i),
        .crop_start_page1_i(crop_start_page1_i),
        .scanline_i(next_scanline_w),
        .scanline_valid_o(next_scanline_valid_w),
        .bank_o(next_render_bank_w),
        .physical_line_o(next_render_line_w)
    );

    // SCB fields
    reg [7:0] scan_ctl_r;
    wire PIX640_w      = scan_ctl_r[7];
    wire COLOR_FILL_w  = scan_ctl_r[5];
    wire [3:0] palette_select_w = scan_ctl_r[3:0];

    // Palette
    reg [11:0] palette_rgb_r [0:15];
    reg [3:0] pal_fetch_cnt_r;

    // Pixel rendering
    reg [31:0] pixel_word_r;     // word currently being shifted out (16 pixels)
    reg [5:0] pix_word_cnt_r;
    reg [3:0] pix_sub_cnt_r;
    reg [3:0] prev_palette_r;
    reg [7:0] prev_attribute_index_r;
    reg attribute_palette_valid_r;

    // Pixel output counter
    reg [9:0] pix_out_cnt_r;

    // -------------------------------------------------------------------------
    // Render prefetch engine
    // -------------------------------------------------------------------------
    // The original render loop fetched a pixel word, emitted its 16 pixels, then
    // stalled to fetch the next word. That stall is invisible behind a
    // framebuffer_writer (which decouples generation rate from the display) but
    // is fatal for direct_display, which is real-time: each stall drops `active`
    // (border-colored gap) and consumes display ticks (horizontal stretch).
    //
    // To sustain exactly one pixel per pixel_clk_en, prefetch the next word into
    // next_word_r while the current word is being emitted, mirroring the
    // double-buffered chunk fetch in apple_video_gen.
    reg        render_primed_r;  // first word loaded, pixel output running
    reg [31:0] next_word_r;      // prefetched next pixel word
    reg        next_word_rdy_r;  // next_word_r holds valid data
    reg [6:0]  fetch_idx_r;      // word index the fetch engine is reading
    reg [1:0]  fe_step_r;        // fetch engine step
    reg        fe_busy_r;        // fetch engine running
    reg        word_stall_r;     // waiting at a word boundary for late data

    // =========================================================================
    // Pixel decode logic (from vgc_fb.sv)
    // =========================================================================

    wire [7:0] pix_byte_w = pix_sub_cnt_r[3:2] == 2'd3 ? pixel_word_r[31:24] :
                             pix_sub_cnt_r[3:2] == 2'd2 ? pixel_word_r[23:16] :
                             pix_sub_cnt_r[3:2] == 2'd1 ? pixel_word_r[15:8]  :
                             pixel_word_r[7:0];

    wire [3:0] pix320_w = pix_sub_cnt_r[1] ? pix_byte_w[3:0] : pix_byte_w[7:4];

    wire [1:0] pix640_w = pix_sub_cnt_r[1:0] == 2'd3 ? pix_byte_w[1:0] :
                           pix_sub_cnt_r[1:0] == 2'd2 ? pix_byte_w[3:2] :
                           pix_sub_cnt_r[1:0] == 2'd1 ? pix_byte_w[5:4] :
                           pix_byte_w[7:6];

    wire [1:0] pix640_palette_select_w = pix_sub_cnt_r[1:0] == 2'd3 ? 2'b01 :
                                          pix_sub_cnt_r[1:0] == 2'd2 ? 2'b00 :
                                          pix_sub_cnt_r[1:0] == 2'd1 ? 2'b11 :
                                          2'b10;

    wire [3:0] pix_palette_w = PIX640_w ? {pix640_palette_select_w, pix640_w} : pix320_w;

    wire [3:0] pix_fill_w = (COLOR_FILL_w && (pix_palette_w == 4'b0000)) ?
                             prev_palette_r : pix_palette_w;

    wire [7:0] attribute_index_w;

    vgc_attribute_index_decoder attribute_index_decoder (
        .pixel_word_i(pixel_word_r),
        .attribute_word_i(attribute_word_i),
        .pixel_sub_count_i(pix_sub_cnt_r),
        .color_fill_i(COLOR_FILL_w),
        .previous_index_i(prev_attribute_index_r),
        .index_o(attribute_index_w)
    );

    wire [11:0] pix_rgb_w = attribute_line_active_r ?
        attribute_palette_rgb_i : palette_rgb_r[pix_fill_w];

    assign attribute_active_o = attribute_mode_r;
    assign attribute_palette_index_o = {
        render_bank_r,
        attribute_index_w
    };

    // The line cache is synchronous.  Present the following word on the
    // final pixel of the current word (and hold it through any color-word
    // stall), so its registered output changes atomically with pixel_word_r.
    assign attribute_word_address_o =
        (word_stall_r ||
         ((state_r == ST_RENDER) &&
          render_primed_r &&
          pixel_stream.pixel_clk_en &&
          (pix_sub_cnt_r == 4'd15) &&
          (pix_word_cnt_r < 6'd39))) ?
            (pix_word_cnt_r + 6'd1) : pix_word_cnt_r;

    // RGB888 output
    assign pixel_stream.r = {pix_rgb_w[11:8], 4'h0};
    assign pixel_stream.g = {pix_rgb_w[7:4], 4'h0};
    assign pixel_stream.b = {pix_rgb_w[3:0], 4'h0};

    // Active is high throughout the rendered line once primed. With the
    // prefetch engine keeping next_word_r filled, a valid pixel is present on
    // every cycle (advancing on pixel_clk_en), so there are no inter-word gaps.
    wire render_pixel_active_w =
        (state_r == ST_RENDER) && render_primed_r && !word_stall_r;
    assign pixel_stream.active = attribute_line_active_r ?
        attribute_palette_valid_r : render_pixel_active_w;

    // =========================================================================
    // Main state machine
    // =========================================================================

    // Forward progress rearms the stall watchdog: any main-memory response,
    // any attribute-row response, or an actually-emitted render pixel.
    wire forward_progress_w =
        vgc_ready_i || attribute_line_ready_i ||
        ((state_r == ST_RENDER) && render_primed_r &&
         !word_stall_r && pixel_stream.pixel_clk_en);

    always @(posedge clk_i) begin
        if (!reset_n_i) begin
            state_r <= ST_IDLE;
            fetch_step_r <= 3'd0;
            vgc_rd_o <= 1'b0;
            vgc_address_o <= 13'd0;
            shrg_mode_r <= 1'b0;
            display_mode_r <= display_mode_i;
            attribute_mode_r <= 1'b0;
            attribute_line_active_r <= 1'b0;
            render_line_r <= 8'd0;
            render_bank_r <= 1'b1;
            pix_addr_r <= 13'd0;
            scan_ctl_r <= 8'd0;
            pal_fetch_cnt_r <= 4'd0;
            pixel_word_r <= 32'd0;
            pix_word_cnt_r <= 6'd0;
            pix_sub_cnt_r <= 4'd0;
            prev_palette_r <= 4'd0;
            prev_attribute_index_r <= 8'd0;
            attribute_palette_valid_r <= 1'b0;
            pix_out_cnt_r <= 10'd0;
            dbg_missed_hsync_o <= 8'd0;
            dbg_starved_o <= 8'd0;
            render_primed_r <= 1'b0;
            next_word_r <= 32'd0;
            next_word_rdy_r <= 1'b0;
            fetch_idx_r <= 7'd0;
            fe_step_r <= 2'd0;
            fe_busy_r <= 1'b0;
            word_stall_r <= 1'b0;
            attribute_line_request_o <= 1'b0;
            attribute_line_bank_o <= 1'b0;
            attribute_line_number_o <= 8'd0;
            attribute_prefetch_request_o <= 1'b0;
            attribute_prefetch_bank_o <= 1'b0;
            attribute_prefetch_line_o <= 8'd0;
            stall_watchdog_r <= 16'd0;
        end else begin
            vgc_rd_o <= 1'b0;
            attribute_line_request_o <= 1'b0;
            attribute_prefetch_request_o <= 1'b0;
            attribute_palette_valid_r <= 1'b0;

            // Frame boundary
            if (pixel_stream.vsync) begin
                shrg_mode_r <= video_control_if.shrg_mode(a2mem_if.SHRG_MODE);
                display_mode_r <= display_mode_i;
                attribute_mode_r <= attribute_mode_i;
                // Reset per-frame missed-hsync counter on vsync
                dbg_missed_hsync_o <= 8'd0;
                dbg_starved_o <= 8'd0;
            end

            // Diagnostic: detect hsync arriving while we are NOT in
            // ST_IDLE (i.e. still rendering the previous line). Such
            // hsyncs are silently ignored, dropping a line.
            // Only count when SHRG mode is actually active.
            if (pixel_stream.hsync && shrg_mode_r && state_r != ST_IDLE) begin
                if (dbg_missed_hsync_o != 8'hFF)
                    dbg_missed_hsync_o <= dbg_missed_hsync_o + 8'd1;
            end

            case (state_r)

            // -----------------------------------------------------------------
            // IDLE — wait for hsync on a visible SHR scanline
            // -----------------------------------------------------------------
            ST_IDLE: begin
                if (pixel_stream.hsync && shrg_mode_r &&
                    render_scanline_valid_w) begin
                    render_line_r <= mapped_render_line_w;
                    render_bank_r <= mapped_render_bank_w;
                    prev_palette_r <= 4'd0;
                    prev_attribute_index_r <= 8'd0;
                    attribute_line_active_r <= 1'b0;
                    fetch_step_r <= 3'd0;
                    pix_out_cnt_r <= 10'd0;
                    state_r <= ST_FETCH_SCB;
                end
            end

            // -----------------------------------------------------------------
            // FETCH SCB — issue read, wait for ready, capture
            // -----------------------------------------------------------------
            ST_FETCH_SCB: begin
                case (fetch_step_r)
                    3'd0: begin
                        pix_addr_r <=
                            {5'b00000, render_line_r} * 13'd40;
                        vgc_address_o <= SCB_BASE + {5'b0, render_line_r[7:2]};
                        vgc_rd_o <= 1'b1;
                        fetch_step_r <= 3'd1;
                    end
                    3'd1: begin
                        if (vgc_ready_i) begin
                            case (render_line_r[1:0])
                                2'd0: scan_ctl_r <= vgc_data_i[7:0];
                                2'd1: scan_ctl_r <= vgc_data_i[15:8];
                                2'd2: scan_ctl_r <= vgc_data_i[23:16];
                                2'd3: scan_ctl_r <= vgc_data_i[31:24];
                            endcase
                            pal_fetch_cnt_r <= 4'd0;
                            fetch_step_r <= 3'd0;
                            if (attribute_mode_r &&
                                !(render_line_r[1:0] == 2'd0 ?
                                    vgc_data_i[7] :
                                  render_line_r[1:0] == 2'd1 ?
                                    vgc_data_i[15] :
                                  render_line_r[1:0] == 2'd2 ?
                                    vgc_data_i[23] :
                                    vgc_data_i[31])) begin
                                attribute_line_active_r <= 1'b1;
                                attribute_line_request_o <= 1'b1;
                                attribute_line_bank_o <= render_bank_r;
                                attribute_line_number_o <= render_line_r;
                                pix_word_cnt_r <= 6'd0;
                                pix_sub_cnt_r <= 4'd0;
                                state_r <= ST_WAIT_ATTR;
                            end else begin
                                attribute_line_active_r <= 1'b0;
                                state_r <= ST_FETCH_PAL;
                            end
                        end
                    end
                    default: fetch_step_r <= 3'd0;
                endcase
            end

            // -----------------------------------------------------------------
            // WAIT ATTRIBUTE — row 0 waits for SDRAM; subsequent rows normally
            // hit the cache populated during rendering of the preceding row.
            // -----------------------------------------------------------------
            ST_WAIT_ATTR: begin
                // The request pulse is still high on the first WAIT cycle.
                // Do not consume the previous row's held-ready value before
                // the cache has sampled the new tag.
                if (!attribute_line_request_o &&
                    attribute_line_ready_i) begin
                    render_primed_r <= 1'b0;
                    next_word_rdy_r <= 1'b0;
                    fetch_idx_r <= 7'd0;
                    fe_busy_r <= 1'b1;
                    fe_step_r <= 2'd0;
                    word_stall_r <= 1'b0;
                    state_r <= ST_RENDER;

                    if (next_scanline_valid_w) begin
                        attribute_prefetch_request_o <= 1'b1;
                        attribute_prefetch_bank_o <= next_render_bank_w;
                        attribute_prefetch_line_o <= next_render_line_w;
                    end
                end
            end

            // -----------------------------------------------------------------
            // FETCH PALETTE — 8 iterations, ready-based
            // -----------------------------------------------------------------
            ST_FETCH_PAL: begin
                case (fetch_step_r)
                    3'd0: begin
                        vgc_address_o <= PALETTE_BASE + {palette_select_w, 3'b000} + {9'b0, pal_fetch_cnt_r[2:0]};
                        vgc_rd_o <= 1'b1;
                        fetch_step_r <= 3'd1;
                    end
                    3'd1: begin
                        if (vgc_ready_i) begin
                            palette_rgb_r[{pal_fetch_cnt_r[2:0], 1'b0}] <= vgc_data_i[11:0];
                            pixel_word_r <= vgc_data_i;
                            fetch_step_r <= 3'd2;
                        end
                    end
                    3'd2: begin
                        palette_rgb_r[{pal_fetch_cnt_r[2:0], 1'b1}] <= pixel_word_r[27:16];

                        if (pal_fetch_cnt_r == 4'd7) begin
                            pix_word_cnt_r <= 6'd0;
                            pix_sub_cnt_r <= 4'd0;
                            fetch_step_r <= 3'd0;
                            // Kick the prefetch engine for word 0 and enter
                            // RENDER unprimed; output begins once word 0 lands.
                            render_primed_r <= 1'b0;
                            next_word_rdy_r <= 1'b0;
                            fetch_idx_r <= 7'd0;
                            fe_busy_r <= 1'b1;
                            fe_step_r <= 2'd0;
                            state_r <= ST_RENDER;
                        end else begin
                            pal_fetch_cnt_r <= pal_fetch_cnt_r + 4'd1;
                            fetch_step_r <= 3'd0;
                        end
                    end
                    default: fetch_step_r <= 3'd0;
                endcase
            end

            // -----------------------------------------------------------------
            // RENDER — prefetch engine keeps next_word_r filled; output engine
            // emits one pixel per pixel_clk_en with no inter-word stalls.
            // -----------------------------------------------------------------
            ST_RENDER: begin

                // --- Prefetch engine: read word[fetch_idx_r] into next_word_r ---
                if (fe_busy_r) begin
                    case (fe_step_r)
                        2'd0: begin
                            vgc_address_o <= pix_addr_r + {6'b0, fetch_idx_r};
                            vgc_rd_o <= 1'b1;
                            fe_step_r <= 2'd1;
                        end
                        2'd1: fe_step_r <= 2'd2;
                        2'd2: if (vgc_ready_i) begin
                            next_word_r <= vgc_data_i;
                            next_word_rdy_r <= 1'b1;
                            fe_busy_r <= 1'b0;
                        end
                        default: fe_busy_r <= 1'b0;
                    endcase
                end

                // --- Output engine ---
                if (!render_primed_r) begin
                    // Wait for word 0, then start emitting and prefetch word 1.
                    if (next_word_rdy_r) begin
                        pixel_word_r <= next_word_r;
                        next_word_rdy_r <= 1'b0;
                        pix_sub_cnt_r <= 4'd0;
                        pix_word_cnt_r <= 6'd0;
                        render_primed_r <= 1'b1;
                        fetch_idx_r <= 7'd1;
                        fe_busy_r <= 1'b1;
                        fe_step_r <= 2'd0;
                    end
                end else if (word_stall_r) begin
                    // Stalled at a word boundary: the next word was late.
                    // pixel_stream.active is LOW (framebuffer_writer pauses —
                    // position is implied by accepted pixels, so the stall is
                    // invisible in the framebuffer). Resume the moment data
                    // lands. This restores the pre-direct_display semantics
                    // for latency-real memories: the never-stall redesign
                    // emitted the STALE word here and phase-slipped the rest
                    // of the line (the moving horizontal smear on static SHR
                    // screens over DDR3). BSRAM-backed boards never stall.
                    if (next_word_rdy_r) begin
                        pixel_word_r <= next_word_r;
                        next_word_rdy_r <= 1'b0;
                        pix_sub_cnt_r <= 4'd0;
                        pix_word_cnt_r <= pix_word_cnt_r + 6'd1;
                        if ((pix_word_cnt_r + 6'd2) <= 6'd39) begin
                            fetch_idx_r <= {1'b0, pix_word_cnt_r} + 7'd2;
                            fe_busy_r <= 1'b1;
                            fe_step_r <= 2'd0;
                        end
                        word_stall_r <= 1'b0;
                    end
                end else if (pixel_stream.pixel_clk_en) begin
                    prev_palette_r <= pix_fill_w;
                    prev_attribute_index_r <= attribute_index_w;
                    attribute_palette_valid_r <=
                        attribute_line_active_r;
                    pix_out_cnt_r <= pix_out_cnt_r + 10'd1;

                    if (pix_sub_cnt_r == 4'd15) begin
                        if (pix_word_cnt_r == 6'd39) begin
                            state_r <= ST_IDLE;
                            render_primed_r <= 1'b0;
                        end else if (!next_word_rdy_r) begin
                            // Pixel 15 was emitted on this tick; the next
                            // word is late — stall instead of emitting stale
                            // data (counted for the debug register).
                            if (dbg_starved_o != 8'hFF)
                                dbg_starved_o <= dbg_starved_o + 8'd1;
                            word_stall_r <= 1'b1;
                        end else begin
                            // Swap in the prefetched word and prefetch the
                            // word after it.
                            pixel_word_r <= next_word_r;
                            next_word_rdy_r <= 1'b0;
                            pix_sub_cnt_r <= 4'd0;
                            pix_word_cnt_r <= pix_word_cnt_r + 6'd1;
                            if ((pix_word_cnt_r + 6'd2) <= 6'd39) begin
                                fetch_idx_r <= {1'b0, pix_word_cnt_r} + 7'd2;
                                fe_busy_r <= 1'b1;
                                fe_step_r <= 2'd0;
                            end
                        end
                    end else begin
                        pix_sub_cnt_r <= pix_sub_cnt_r + 4'd1;
                    end
                end
            end

            default: state_r <= ST_IDLE;

            endcase

            // Stall watchdog. Runs only while a line is in flight (not IDLE)
            // and rearms on any forward progress. If a memory response never
            // arrives — e.g. a read was issued in the cycle the framebuffer
            // port ownership changed and its completion routed elsewhere —
            // abandon the line and re-arm on the next hsync rather than
            // hanging forever. Assigned after the case so an expiry cleanly
            // overrides the stalled state.
            if ((state_r == ST_IDLE) || pixel_stream.vsync ||
                forward_progress_w) begin
                stall_watchdog_r <= 16'd0;
            end else if (stall_watchdog_r == STALL_LIMIT) begin
                stall_watchdog_r <= 16'd0;
                state_r <= ST_IDLE;
                fetch_step_r <= 3'd0;
                vgc_rd_o <= 1'b0;
                attribute_line_active_r <= 1'b0;
                render_primed_r <= 1'b0;
                next_word_rdy_r <= 1'b0;
                fe_busy_r <= 1'b0;
                word_stall_r <= 1'b0;
            end else begin
                stall_watchdog_r <= stall_watchdog_r + 16'd1;
            end
        end
    end

endmodule

`endif
