`timescale 1ns / 1ps
//
// IIgs 640-pixel progressive scan-line buffer.
//
// The VGC renderer runs in clk_logic_i while HDMI runs in the independent
// clk_pixel_i domain.  Two parity line buffers form the clock-domain boundary:
// the producer may replace line N-2 only after the HDMI reader has advanced to
// line N-1.  Completed lines are published with a held tag plus toggle, so the
// pixel side never reads a partially written line.
//
// The legacy 400-line output is a centered 4:3 image within 1280x720:
//   x = 214..1066 (853 pixels), source x = floor((3*x_local + 1) / 4)
//   y =  60..659  (600 lines),  source y = floor(2*y_local / 3)
//
// The cropped 360-line output fills 1280x720 exactly:
//   source x = floor(x / 2), source y = floor(y / 2)
//

module vgc_progressive_linebuffer (
    input  logic        clk_logic_i,
    input  logic        clk_pixel_i,
    input  logic        reset_n_i,

    input  logic [2:0]  display_mode_i,
    input  logic [4:0]  crop_start_page0_i,
    input  logic [4:0]  crop_start_page1_i,
    input  logic        shrg_mode_i,

    // Timing driven into vgc_gen (clk_logic_i domain).
    output logic        generator_reset_n_o,
    output logic        producer_active_o,
    output logic [2:0]  producer_mode_o,
    output logic [4:0]  producer_crop_start_page0_o,
    output logic [4:0]  producer_crop_start_page1_o,
    output logic        pixel_clk_en_o,
    output logic        hsync_o,
    output logic        vsync_o,
    output logic [8:0]  scanline_o,

    // Pixel stream returned by vgc_gen (clk_logic_i domain).
    input  logic [7:0]  stream_r_i,
    input  logic [7:0]  stream_g_i,
    input  logic [7:0]  stream_b_i,
    input  logic        stream_active_i,

    // HDMI raster and border color (clk_pixel_i domain).
    input  logic [10:0] hdmi_x_i,
    input  logic [9:0]  hdmi_y_i,
    input  logic [7:0]  border_r_i,
    input  logic [7:0]  border_g_i,
    input  logic [7:0]  border_b_i,

    // Pixel-domain output. mode_active_o changes only at the first vertical
    // blanking pixel, so it selects this source for every visible pixel of the
    // following HDMI frame.
    output logic [7:0]  video_r_o,
    output logic [7:0]  video_g_o,
    output logic [7:0]  video_b_o,
    output logic        mode_active_o
);

    localparam logic [10:0] H_TOTAL = 11'd1650;
    localparam logic [9:0]  V_TOTAL = 10'd750;
    localparam logic [10:0] SCREEN_WIDTH = 11'd1280;
    localparam logic [9:0]  SCREEN_HEIGHT = 10'd720;
    localparam logic [10:0] H_START = 11'd214;
    localparam logic [10:0] H_END   = 11'd1067;
    localparam logic [9:0]  V_START = 10'd60;
    localparam logic [9:0]  V_END   = 10'd660;
    localparam logic [2:0]  MODE_STANDARD = 3'b000;
    localparam logic [2:0]  MODE_ALTERNATING_400 = 3'b001;
    localparam logic [2:0]  MODE_STACKED_400 = 3'b010;
    localparam logic [2:0]  MODE_ALTERNATING_360 = 3'b101;
    localparam logic [2:0]  MODE_STACKED_360 = 3'b110;

    // Separate arrays make the two parity banks explicit and avoid the address
    // hole that would result from indexing a 1280-entry array with {bank,x}.
    logic [11:0] line_even_r [0:639]
        /* synthesis syn_ramstyle="block_ram" */;
    logic [11:0] line_odd_r [0:639]
        /* synthesis syn_ramstyle="block_ram" */;

    wire mode_request_w = shrg_mode_i &&
        ((display_mode_i == MODE_ALTERNATING_400) ||
         (display_mode_i == MODE_STACKED_400) ||
         (display_mode_i == MODE_ALTERNATING_360) ||
         (display_mode_i == MODE_STACKED_360));

    // =========================================================================
    // Pixel domain: frame/mode state and reader cursor publication
    // =========================================================================

    (* async_reg = "true" *) logic mode_request_meta_r;
    (* async_reg = "true" *) logic mode_request_sync_r;
    (* async_reg = "true" *) logic [2:0] display_mode_meta_r;
    (* async_reg = "true" *) logic [2:0] display_mode_sync_r;
    (* async_reg = "true" *) logic [4:0] crop_start_page0_meta_r;
    (* async_reg = "true" *) logic [4:0] crop_start_page0_sync_r;
    (* async_reg = "true" *) logic [4:0] crop_start_page1_meta_r;
    (* async_reg = "true" *) logic [4:0] crop_start_page1_sync_r;
    logic [2:0] display_mode_pixel_r;
    logic [4:0] crop_start_page0_pixel_r;
    logic [4:0] crop_start_page1_pixel_r;
    logic frame_epoch_pixel_r;

    logic [9:0] next_y_pixel_r;
    logic [8:0] prepared_source_line_pixel_r;
    logic       prepared_vertical_active_pixel_r;
    logic [8:0] source_line_pixel_r;
    logic       source_line_ready_pixel_r;
    logic       source_line_vertical_active_pixel_r;

    logic [9:0] cursor_hold_pixel_r;
    logic       cursor_valid_pixel_r;
    logic       cursor_publish_pending_pixel_r;
    logic       cursor_toggle_pixel_r;

    wire [4:0] crop_start_page0_request_w =
        (crop_start_page0_i > 5'd20) ? 5'd20 : crop_start_page0_i;
    wire [4:0] crop_start_page1_request_w =
        (crop_start_page1_i > 5'd20) ? 5'd20 : crop_start_page1_i;

    // Four pixel clocks of total-raster lookahead cover this module's two
    // stages plus the downstream overlay/top stages. Wrapping x and preparing
    // the following y row are required for a full-screen pixel at x=0; merely
    // adding four to x would turn the first four pixels of every row into border.
    wire [11:0] lookahead_x_sum_pixel_w =
        {1'b0, hdmi_x_i} + 12'd4;
    wire lookahead_wrap_pixel_w =
        lookahead_x_sum_pixel_w >= {1'b0, H_TOTAL};
    wire [10:0] lookahead_x_pixel_w = lookahead_wrap_pixel_w ?
        11'(lookahead_x_sum_pixel_w - {1'b0, H_TOTAL}) :
        lookahead_x_sum_pixel_w[10:0];

    wire cohort_commit_pixel_w =
        (hdmi_x_i == 11'd0) && (hdmi_y_i == SCREEN_HEIGHT);
    wire lookahead_line_start_pixel_w =
        lookahead_x_pixel_w == 11'd0;
    wire fullscreen_mode_pixel_w = display_mode_pixel_r[2];
    wire prepared_vertical_active_next_w = fullscreen_mode_pixel_w ?
        (next_y_pixel_r < SCREEN_HEIGHT) :
        ((next_y_pixel_r >= V_START) && (next_y_pixel_r < V_END));
    wire [9:0] prepared_vertical_offset_next_w =
        fullscreen_mode_pixel_w ?
            next_y_pixel_r : (next_y_pixel_r - V_START);
    wire [10:0] prepared_source_line_product_next_w =
        {prepared_vertical_offset_next_w, 1'b0};
    wire [8:0] prepared_source_line_next_w = fullscreen_mode_pixel_w ?
        prepared_vertical_offset_next_w[9:1] :
        9'(prepared_source_line_product_next_w / 11'd3);
    wire [9:0] mapped_source_tag_pixel_w = {
        frame_epoch_pixel_r,
        prepared_source_line_pixel_r
    };

    // Completed-line publication synchronizers are declared below in the
    // producer section; the committed copies live entirely in clk_pixel_i.
    logic [9:0] even_tag_committed_pixel_r;
    logic [9:0] odd_tag_committed_pixel_r;
    logic       even_tag_valid_pixel_r;
    logic       odd_tag_valid_pixel_r;

    wire mapped_line_ready_pixel_w =
        prepared_source_line_pixel_r[0] ?
            (odd_tag_valid_pixel_r &&
             (odd_tag_committed_pixel_r == mapped_source_tag_pixel_w)) :
            (even_tag_valid_pixel_r &&
             (even_tag_committed_pixel_r == mapped_source_tag_pixel_w));

    // At a wrapped lookahead line start, use the newly-mapped row immediately
    // for the BSRAM address stage while also latching it for the rest of that
    // row. Readiness remains row-atomic even if a tag arrives mid-row.
    wire [8:0] source_line_for_read_pixel_w =
        lookahead_line_start_pixel_w ?
            prepared_source_line_pixel_r : source_line_pixel_r;
    wire source_line_ready_for_read_pixel_w =
        lookahead_line_start_pixel_w ?
            mapped_line_ready_pixel_w : source_line_ready_pixel_r;
    wire source_line_vertical_active_for_read_pixel_w =
        lookahead_line_start_pixel_w ?
            prepared_vertical_active_pixel_r :
            source_line_vertical_active_pixel_r;

    always_ff @(posedge clk_pixel_i or negedge reset_n_i) begin
        if (!reset_n_i) begin
            mode_request_meta_r <= 1'b0;
            mode_request_sync_r <= 1'b0;
            display_mode_meta_r <= MODE_STANDARD;
            display_mode_sync_r <= MODE_STANDARD;
            crop_start_page0_meta_r <= 5'd0;
            crop_start_page0_sync_r <= 5'd0;
            crop_start_page1_meta_r <= 5'd0;
            crop_start_page1_sync_r <= 5'd0;
            display_mode_pixel_r <= MODE_STANDARD;
            crop_start_page0_pixel_r <= 5'd0;
            crop_start_page1_pixel_r <= 5'd0;
            mode_active_o <= 1'b0;
            frame_epoch_pixel_r <= 1'b0;
            next_y_pixel_r <= 10'd0;
            prepared_source_line_pixel_r <= 9'd0;
            prepared_vertical_active_pixel_r <= 1'b0;
            source_line_pixel_r <= 9'd0;
            source_line_ready_pixel_r <= 1'b0;
            source_line_vertical_active_pixel_r <= 1'b0;
            cursor_hold_pixel_r <= 10'd0;
            cursor_valid_pixel_r <= 1'b0;
            cursor_publish_pending_pixel_r <= 1'b0;
            cursor_toggle_pixel_r <= 1'b0;
        end else begin
            mode_request_meta_r <= mode_request_w;
            mode_request_sync_r <= mode_request_meta_r;
            display_mode_meta_r <= display_mode_i;
            display_mode_sync_r <= display_mode_meta_r;
            crop_start_page0_meta_r <= crop_start_page0_request_w;
            crop_start_page0_sync_r <= crop_start_page0_meta_r;
            crop_start_page1_meta_r <= crop_start_page1_request_w;
            crop_start_page1_sync_r <= crop_start_page1_meta_r;

            // Prepare the following raster row during horizontal blank. The
            // divide-by-three legacy map is registered long before wrapped
            // lookahead x=0, keeping it out of the tag/readiness critical path.
            if (hdmi_x_i == SCREEN_WIDTH) begin
                next_y_pixel_r <= (hdmi_y_i == V_TOTAL - 10'd1) ?
                    10'd0 : hdmi_y_i + 10'd1;
            end
            if (hdmi_x_i == SCREEN_WIDTH + 11'd1) begin
                prepared_source_line_pixel_r <=
                    prepared_source_line_next_w;
                prepared_vertical_active_pixel_r <=
                    prepared_vertical_active_next_w;
            end

            // Commit mode, crop, and epoch as one cohort at the start of
            // vertical blank. The 30 blank lines pre-render source lines 0/1,
            // which makes the following frame's full-screen top row available.
            if (cohort_commit_pixel_w) begin
                frame_epoch_pixel_r <= ~frame_epoch_pixel_r;
                mode_active_o <= mode_request_sync_r;
                display_mode_pixel_r <= mode_request_sync_r ?
                    display_mode_sync_r : MODE_STANDARD;
                crop_start_page0_pixel_r <= crop_start_page0_sync_r;
                crop_start_page1_pixel_r <= crop_start_page1_sync_r;
                source_line_ready_pixel_r <= 1'b0;
                source_line_vertical_active_pixel_r <= 1'b0;
                cursor_valid_pixel_r <= 1'b0;
                cursor_publish_pending_pixel_r <= 1'b0;
            end

            // Publish the held reader cursor one pixel after changing it.
            if (cursor_publish_pending_pixel_r &&
                !cohort_commit_pixel_w) begin
                cursor_toggle_pixel_r <= ~cursor_toggle_pixel_r;
                cursor_publish_pending_pixel_r <= 1'b0;
            end

            // Readiness is sampled at wrapped lookahead x=0 and held for the
            // complete output row.
            if (lookahead_line_start_pixel_w) begin
                if (prepared_vertical_active_pixel_r) begin
                    source_line_pixel_r <=
                        prepared_source_line_pixel_r;
                    source_line_ready_pixel_r <=
                        mapped_line_ready_pixel_w;
                    source_line_vertical_active_pixel_r <= 1'b1;

                    if (!cursor_valid_pixel_r ||
                        (cursor_hold_pixel_r !=
                         mapped_source_tag_pixel_w)) begin
                        cursor_hold_pixel_r <=
                            mapped_source_tag_pixel_w;
                        cursor_valid_pixel_r <= 1'b1;
                        cursor_publish_pending_pixel_r <= 1'b1;
                    end
                end else begin
                    source_line_ready_pixel_r <= 1'b0;
                    source_line_vertical_active_pixel_r <= 1'b0;
                end
            end
        end
    end

    // =========================================================================
    // Pixel-to-logic CDC: frame epoch, frame-latched mode, and reader cursor
    // =========================================================================

    (* async_reg = "true" *) logic frame_epoch_meta_r;
    (* async_reg = "true" *) logic frame_epoch_sync_r;
    (* async_reg = "true" *) logic frame_epoch_committed_logic_r;
    (* async_reg = "true" *) logic mode_active_meta_r;
    (* async_reg = "true" *) logic mode_active_sync_r;
    (* async_reg = "true" *) logic mode_active_committed_logic_r;
    (* async_reg = "true" *) logic [2:0] producer_mode_meta_r;
    (* async_reg = "true" *) logic [2:0] producer_mode_sync_r;
    (* async_reg = "true" *) logic [4:0] producer_crop_page0_meta_r;
    (* async_reg = "true" *) logic [4:0] producer_crop_page0_sync_r;
    (* async_reg = "true" *) logic [4:0] producer_crop_page1_meta_r;
    (* async_reg = "true" *) logic [4:0] producer_crop_page1_sync_r;
    (* async_reg = "true" *) logic cursor_toggle_meta_r;
    (* async_reg = "true" *) logic cursor_toggle_sync_r;
    logic cursor_toggle_seen_r;
    logic [9:0] cursor_payload_meta_r;
    logic [9:0] cursor_payload_sync_r;
    logic [9:0] cursor_logic_r;
    logic cursor_logic_valid_r;

    // Epoch/active use one more destination stage than the bundled mode/crop
    // payload. Thus the multi-bit payload has been stable for a full logic
    // cycle before an epoch can make the producer consume it as one cohort.
    always_ff @(posedge clk_logic_i or negedge reset_n_i) begin
        if (!reset_n_i) begin
            frame_epoch_meta_r <= 1'b0;
            frame_epoch_sync_r <= 1'b0;
            frame_epoch_committed_logic_r <= 1'b0;
            mode_active_meta_r <= 1'b0;
            mode_active_sync_r <= 1'b0;
            mode_active_committed_logic_r <= 1'b0;
            producer_mode_meta_r <= MODE_STANDARD;
            producer_mode_sync_r <= MODE_STANDARD;
            producer_crop_page0_meta_r <= 5'd0;
            producer_crop_page0_sync_r <= 5'd0;
            producer_crop_page1_meta_r <= 5'd0;
            producer_crop_page1_sync_r <= 5'd0;
            cursor_toggle_meta_r <= 1'b0;
            cursor_toggle_sync_r <= 1'b0;
            cursor_toggle_seen_r <= 1'b0;
            cursor_payload_meta_r <= 10'd0;
            cursor_payload_sync_r <= 10'd0;
            cursor_logic_r <= 10'd0;
            cursor_logic_valid_r <= 1'b0;
        end else begin
            frame_epoch_meta_r <= frame_epoch_pixel_r;
            frame_epoch_sync_r <= frame_epoch_meta_r;
            frame_epoch_committed_logic_r <= frame_epoch_sync_r;
            mode_active_meta_r <= mode_active_o;
            mode_active_sync_r <= mode_active_meta_r;
            mode_active_committed_logic_r <= mode_active_sync_r;
            producer_mode_meta_r <= display_mode_pixel_r;
            producer_mode_sync_r <= producer_mode_meta_r;
            producer_crop_page0_meta_r <= crop_start_page0_pixel_r;
            producer_crop_page0_sync_r <= producer_crop_page0_meta_r;
            producer_crop_page1_meta_r <= crop_start_page1_pixel_r;
            producer_crop_page1_sync_r <= producer_crop_page1_meta_r;

            cursor_toggle_meta_r <= cursor_toggle_pixel_r;
            cursor_toggle_sync_r <= cursor_toggle_meta_r;
            cursor_payload_meta_r <= cursor_hold_pixel_r;
            cursor_payload_sync_r <= cursor_payload_meta_r;
            if (cursor_toggle_sync_r != cursor_toggle_seen_r) begin
                cursor_toggle_seen_r <= cursor_toggle_sync_r;
                cursor_logic_r <= cursor_payload_sync_r;
                cursor_logic_valid_r <= 1'b1;
            end
        end
    end

    // =========================================================================
    // Logic domain: renderer pacing and line capture
    // =========================================================================

    typedef enum logic [2:0] {
        ENGINE_DISABLED,
        ENGINE_RESET,
        ENGINE_VSYNC,
        ENGINE_WAIT,
        ENGINE_HSYNC,
        ENGINE_CAPTURE
    } engine_state_t;

    engine_state_t engine_state_r;
    logic producer_active_r;
    logic [2:0] producer_mode_r;
    logic [4:0] producer_crop_start_page0_r;
    logic [4:0] producer_crop_start_page1_r;
    logic producer_epoch_r;
    logic [8:0] write_line_r;
    logic [9:0] write_x_r;

    logic [9:0] even_tag_hold_logic_r;
    logic [9:0] odd_tag_hold_logic_r;
    logic even_tag_publish_pending_logic_r;
    logic odd_tag_publish_pending_logic_r;
    logic even_tag_toggle_logic_r;
    logic odd_tag_toggle_logic_r;

    wire cursor_matches_frame_logic_w =
        cursor_logic_valid_r &&
        (cursor_logic_r[9] == producer_epoch_r);
    wire bank_safe_logic_w =
        (write_line_r < 9'd2) ||
        (cursor_matches_frame_logic_w &&
         (cursor_logic_r[8:0] >= (write_line_r - 9'd1)));
    wire [8:0] last_source_line_logic_w =
        producer_mode_r[2] ? 9'd359 : 9'd399;

    assign producer_active_o = producer_active_r;
    assign producer_mode_o = producer_mode_r;
    assign producer_crop_start_page0_o =
        producer_crop_start_page0_r;
    assign producer_crop_start_page1_o =
        producer_crop_start_page1_r;
    assign generator_reset_n_o = producer_active_r &&
        (engine_state_r != ENGINE_DISABLED) &&
        (engine_state_r != ENGINE_RESET);
    assign pixel_clk_en_o = generator_reset_n_o;
    assign hsync_o = generator_reset_n_o &&
        (engine_state_r == ENGINE_HSYNC);
    assign vsync_o = generator_reset_n_o &&
        (engine_state_r == ENGINE_VSYNC);
    assign scanline_o = write_line_r;

    always_ff @(posedge clk_logic_i or negedge reset_n_i) begin
        if (!reset_n_i) begin
            engine_state_r <= ENGINE_DISABLED;
            producer_active_r <= 1'b0;
            producer_mode_r <= MODE_STANDARD;
            producer_crop_start_page0_r <= 5'd0;
            producer_crop_start_page1_r <= 5'd0;
            producer_epoch_r <= 1'b0;
            write_line_r <= 9'd0;
            write_x_r <= 10'd0;
            even_tag_hold_logic_r <= 10'd0;
            odd_tag_hold_logic_r <= 10'd0;
            even_tag_publish_pending_logic_r <= 1'b0;
            odd_tag_publish_pending_logic_r <= 1'b0;
            even_tag_toggle_logic_r <= 1'b0;
            odd_tag_toggle_logic_r <= 1'b0;
        end else begin
            // The completion payload is stable for a full logic clock before
            // its toggle begins crossing to clk_pixel_i.
            if (even_tag_publish_pending_logic_r) begin
                even_tag_toggle_logic_r <= ~even_tag_toggle_logic_r;
                even_tag_publish_pending_logic_r <= 1'b0;
            end
            if (odd_tag_publish_pending_logic_r) begin
                odd_tag_toggle_logic_r <= ~odd_tag_toggle_logic_r;
                odd_tag_publish_pending_logic_r <= 1'b0;
            end

            // Drive vgc_gen only from the pixel-domain committed cohort. This
            // prevents a mid-frame mode/crop write from mixing new addressing
            // with old line tags.
            if (!mode_active_committed_logic_r) begin
                producer_active_r <= 1'b0;
                producer_mode_r <= MODE_STANDARD;
                producer_crop_start_page0_r <= 5'd0;
                producer_crop_start_page1_r <= 5'd0;
                engine_state_r <= ENGINE_DISABLED;
                write_line_r <= 9'd0;
                write_x_r <= 10'd0;
            end else if (!producer_active_r) begin
                producer_active_r <= 1'b1;
                producer_mode_r <= producer_mode_sync_r;
                producer_crop_start_page0_r <=
                    producer_crop_page0_sync_r;
                producer_crop_start_page1_r <=
                    producer_crop_page1_sync_r;
                producer_epoch_r <= frame_epoch_committed_logic_r;
                write_line_r <= 9'd0;
                write_x_r <= 10'd0;
                engine_state_r <= ENGINE_RESET;
            end else if (producer_active_r &&
                         (frame_epoch_committed_logic_r != producer_epoch_r)) begin
                // Abort any old-frame line, reset vgc_gen for one full logic
                // cycle, then send vsync before the first line hsync.
                producer_epoch_r <= frame_epoch_committed_logic_r;
                producer_mode_r <= producer_mode_sync_r;
                producer_crop_start_page0_r <=
                    producer_crop_page0_sync_r;
                producer_crop_start_page1_r <=
                    producer_crop_page1_sync_r;
                write_line_r <= 9'd0;
                write_x_r <= 10'd0;
                engine_state_r <= ENGINE_RESET;
            end else begin
                case (engine_state_r)
                    ENGINE_DISABLED: begin
                        if (mode_active_committed_logic_r) begin
                            producer_active_r <= 1'b1;
                            producer_mode_r <= producer_mode_sync_r;
                            producer_crop_start_page0_r <=
                                producer_crop_page0_sync_r;
                            producer_crop_start_page1_r <=
                                producer_crop_page1_sync_r;
                            producer_epoch_r <= frame_epoch_committed_logic_r;
                            write_line_r <= 9'd0;
                            write_x_r <= 10'd0;
                            engine_state_r <= ENGINE_RESET;
                        end
                    end

                    ENGINE_RESET: begin
                        engine_state_r <= ENGINE_VSYNC;
                    end

                    ENGINE_VSYNC: begin
                        engine_state_r <= ENGINE_WAIT;
                    end

                    ENGINE_WAIT: begin
                        if ((write_line_r <= last_source_line_logic_w) &&
                            bank_safe_logic_w)
                            engine_state_r <= ENGINE_HSYNC;
                    end

                    ENGINE_HSYNC: begin
                        write_x_r <= 10'd0;
                        engine_state_r <= ENGINE_CAPTURE;
                    end

                    ENGINE_CAPTURE: begin
                        if (stream_active_i) begin
                            if (write_line_r[0])
                                line_odd_r[write_x_r] <= {
                                    stream_r_i[7:4],
                                    stream_g_i[7:4],
                                    stream_b_i[7:4]
                                };
                            else
                                line_even_r[write_x_r] <= {
                                    stream_r_i[7:4],
                                    stream_g_i[7:4],
                                    stream_b_i[7:4]
                                };

                            if (write_x_r == 10'd639) begin
                                if (write_line_r[0]) begin
                                    odd_tag_hold_logic_r <= {
                                        producer_epoch_r,
                                        write_line_r
                                    };
                                    odd_tag_publish_pending_logic_r <= 1'b1;
                                end else begin
                                    even_tag_hold_logic_r <= {
                                        producer_epoch_r,
                                        write_line_r
                                    };
                                    even_tag_publish_pending_logic_r <= 1'b1;
                                end
                                write_line_r <= write_line_r + 9'd1;
                                write_x_r <= 10'd0;
                                engine_state_r <= ENGINE_WAIT;
                            end else begin
                                write_x_r <= write_x_r + 10'd1;
                            end
                        end
                    end

                    default: engine_state_r <= ENGINE_DISABLED;
                endcase
            end
        end
    end

    // =========================================================================
    // Logic-to-pixel CDC: completed line tags
    // =========================================================================

    (* async_reg = "true" *) logic even_toggle_meta_r;
    (* async_reg = "true" *) logic even_toggle_sync_r;
    (* async_reg = "true" *) logic odd_toggle_meta_r;
    (* async_reg = "true" *) logic odd_toggle_sync_r;
    logic even_toggle_seen_pixel_r;
    logic odd_toggle_seen_pixel_r;
    logic [9:0] even_tag_meta_pixel_r;
    logic [9:0] even_tag_sync_pixel_r;
    logic [9:0] odd_tag_meta_pixel_r;
    logic [9:0] odd_tag_sync_pixel_r;

    always_ff @(posedge clk_pixel_i or negedge reset_n_i) begin
        if (!reset_n_i) begin
            even_toggle_meta_r <= 1'b0;
            even_toggle_sync_r <= 1'b0;
            odd_toggle_meta_r <= 1'b0;
            odd_toggle_sync_r <= 1'b0;
            even_toggle_seen_pixel_r <= 1'b0;
            odd_toggle_seen_pixel_r <= 1'b0;
            even_tag_meta_pixel_r <= 10'd0;
            even_tag_sync_pixel_r <= 10'd0;
            odd_tag_meta_pixel_r <= 10'd0;
            odd_tag_sync_pixel_r <= 10'd0;
            even_tag_committed_pixel_r <= 10'd0;
            odd_tag_committed_pixel_r <= 10'd0;
            even_tag_valid_pixel_r <= 1'b0;
            odd_tag_valid_pixel_r <= 1'b0;
        end else begin
            even_toggle_meta_r <= even_tag_toggle_logic_r;
            even_toggle_sync_r <= even_toggle_meta_r;
            odd_toggle_meta_r <= odd_tag_toggle_logic_r;
            odd_toggle_sync_r <= odd_toggle_meta_r;
            even_tag_meta_pixel_r <= even_tag_hold_logic_r;
            even_tag_sync_pixel_r <= even_tag_meta_pixel_r;
            odd_tag_meta_pixel_r <= odd_tag_hold_logic_r;
            odd_tag_sync_pixel_r <= odd_tag_meta_pixel_r;

            // A one-bit epoch repeats every other frame. Invalidate both tags
            // at every cohort boundary so a stalled producer cannot expose a
            // same-epoch line left over from two frames earlier.
            if (cohort_commit_pixel_w) begin
                even_tag_valid_pixel_r <= 1'b0;
                odd_tag_valid_pixel_r <= 1'b0;
            end else begin
                if (even_toggle_sync_r != even_toggle_seen_pixel_r) begin
                    even_toggle_seen_pixel_r <= even_toggle_sync_r;
                    even_tag_committed_pixel_r <= even_tag_sync_pixel_r;
                    even_tag_valid_pixel_r <= 1'b1;
                end
                if (odd_toggle_sync_r != odd_toggle_seen_pixel_r) begin
                    odd_toggle_seen_pixel_r <= odd_toggle_sync_r;
                    odd_tag_committed_pixel_r <= odd_tag_sync_pixel_r;
                    odd_tag_valid_pixel_r <= 1'b1;
                end
            end
        end
    end

    // =========================================================================
    // Pixel-domain BSRAM read and output pipeline
    // =========================================================================

    // Match the existing sdram_framebuffer pipeline: two registered stages in
    // this module followed by DebugOverlay's two stages and the HDMI input
    // register. The wrapped +4 lookahead aligns both centered and full-screen
    // geometry at the encoder, including x=0.
    wire lookahead_active_pixel_w = fullscreen_mode_pixel_w ?
        (lookahead_x_pixel_w < SCREEN_WIDTH) :
        ((lookahead_x_pixel_w >= H_START) &&
         (lookahead_x_pixel_w < H_END));
    wire [10:0] display_x_pixel_w = lookahead_x_pixel_w - H_START;
    wire [11:0] source_x_numerator_pixel_w =
        ({1'b0, display_x_pixel_w} << 1) +
        {1'b0, display_x_pixel_w} +
        12'd1;
    wire [9:0] mapped_source_x_pixel_w = fullscreen_mode_pixel_w ?
        {1'b0, lookahead_x_pixel_w[10:1]} :
        source_x_numerator_pixel_w[11:2];

    logic [9:0] read_x_s1_r;
    logic read_bank_s1_r;
    logic read_active_s1_r;
    logic [11:0] read_data_s2_r;
    logic read_active_s2_r;

    always_ff @(posedge clk_pixel_i or negedge reset_n_i) begin
        if (!reset_n_i) begin
            read_x_s1_r <= 10'd0;
            read_bank_s1_r <= 1'b0;
            read_active_s1_r <= 1'b0;
            read_data_s2_r <= 12'd0;
            read_active_s2_r <= 1'b0;
        end else begin
            if (lookahead_active_pixel_w &&
                source_line_vertical_active_for_read_pixel_w) begin
                read_x_s1_r <= mapped_source_x_pixel_w;
                read_bank_s1_r <= source_line_for_read_pixel_w[0];
            end else begin
                read_x_s1_r <= 10'd0;
                read_bank_s1_r <= 1'b0;
            end

            read_active_s1_r <= mode_active_o &&
                source_line_ready_for_read_pixel_w &&
                lookahead_active_pixel_w &&
                source_line_vertical_active_for_read_pixel_w;

            if (read_bank_s1_r)
                read_data_s2_r <= line_odd_r[read_x_s1_r];
            else
                read_data_s2_r <= line_even_r[read_x_s1_r];
            read_active_s2_r <= read_active_s1_r;
        end
    end

    // Expand RGB444 to the full 0..255 range without losing any source bits.
    always_comb begin
        if (read_active_s2_r) begin
            video_r_o = {read_data_s2_r[11:8], read_data_s2_r[11:8]};
            video_g_o = {read_data_s2_r[7:4], read_data_s2_r[7:4]};
            video_b_o = {read_data_s2_r[3:0], read_data_s2_r[3:0]};
        end else begin
            video_r_o = border_r_i;
            video_g_o = border_g_i;
            video_b_o = border_b_i;
        end
    end

endmodule
