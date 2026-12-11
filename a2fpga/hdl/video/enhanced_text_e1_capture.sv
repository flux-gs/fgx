// Memory-mapped E1 upload path for enhanced-text cells.
//
// A write to the indexed framebuffer's $C0BE status register selects one of
// six planar interpretations for subsequent E1:$2000-$9FFF writes:
//
//   $80  character byte
//   $90  interleaved foreground/background bytes
//   $A0  packed 4-bit foreground/background
//   $B0  foreground byte
//   $C0  background byte
//   $D0  glyph-flags byte
//
// $E0 is reserved for the separate writable-font aperture in the indexed
// framebuffer. Any other unsupported encoding, or any write without bit 7
// set, disarms cell capture. The mapper translates each Apple bus byte into
// one write to either the direct-text or overlay 32-bit cell store.

module enhanced_text_e1_capture #(
    parameter logic [20:0] PAGE0_WORD_BASE = 21'h020000,
    parameter logic [20:0] PAGE1_WORD_BASE = 21'h030000,
    parameter logic [20:0] OVERLAY_PAGE0_WORD_BASE = 21'h050000,
    parameter logic [20:0] OVERLAY_PAGE1_WORD_BASE = 21'h058000
) (
    input  logic        clk_i,
    input  logic        reset_n_i,
    input  logic        system_reset_n_i,

    input  logic        text_enable_i,
    input  logic        overlay_store_i,
    input  logic [2:0]  format_i,
    input  logic        draw_page_i,
    input  logic        status_write_i,
    input  logic [7:0]  status_write_data_i,

    input  logic        bus_m2b0_i,
    input  logic        bus_rw_n_i,
    input  logic [15:0] bus_addr_i,
    input  logic [7:0]  bus_data_i,
    input  logic        bus_data_in_strobe_i,

    output logic        capture_armed_o,
    output logic        write_request_o,
    output logic [20:0] write_word_address_o,
    output logic [31:0] write_data_o,
    output logic [3:0]  write_byte_enable_o
);

    localparam logic [15:0] E1_FIRST_ADDR = 16'h2000;
    localparam logic [15:0] E1_LAST_ADDR  = 16'h9FFF;

    localparam logic [2:0] MODE_TEXT_40X24   = 3'b001;
    localparam logic [2:0] MODE_TEXT_80X24   = 3'b010;
    localparam logic [2:0] MODE_TEXT_80X45   = 3'b011;
    localparam logic [2:0] MODE_TEXT_120X67  = 3'b101;
    localparam logic [2:0] MODE_TEXT_240X135 = 3'b110;

    localparam logic [2:0] TARGET_CHARACTER = 3'd0;
    localparam logic [2:0] TARGET_FG_BG_8   = 3'd1;
    localparam logic [2:0] TARGET_FG_BG_4   = 3'd2;
    localparam logic [2:0] TARGET_FG_8      = 3'd3;
    localparam logic [2:0] TARGET_BG_8      = 3'd4;
    localparam logic [2:0] TARGET_FLAGS     = 3'd5;

    function automatic logic [15:0] mode_cell_count(
        input logic [2:0] format
    );
        case (format)
            MODE_TEXT_40X24:   return 16'd960;
            MODE_TEXT_80X24:   return 16'd1920;
            MODE_TEXT_80X45:   return 16'd3600;
            MODE_TEXT_120X67:  return 16'd8040;
            MODE_TEXT_240X135: return 16'd32400;
            default:           return 16'd0;
        endcase
    endfunction

    logic capture_armed_r;
    logic [2:0] capture_target_r;

    // Require the exact documented encodings. In particular, writing a
    // previously read status value back to $C0BE must not accidentally arm a
    // plane because its queue-full/active bits happened to be set.
    wire status_target_valid_w =
        (status_write_data_i[3:0] == 4'h0) &&
        (status_write_data_i[6:4] <= TARGET_FLAGS);

    always_ff @(posedge clk_i or negedge reset_n_i) begin
        if (!reset_n_i) begin
            capture_armed_r <= 1'b0;
            capture_target_r <= TARGET_CHARACTER;
        end else if (!system_reset_n_i || !text_enable_i) begin
            capture_armed_r <= 1'b0;
            capture_target_r <= TARGET_CHARACTER;
        end else if (status_write_i) begin
            capture_armed_r <= status_write_data_i[7] &&
                status_target_valid_w;
            capture_target_r <= status_target_valid_w ?
                status_write_data_i[6:4] : TARGET_CHARACTER;
        end
    end

    assign capture_armed_o = capture_armed_r && text_enable_i;

    wire bus_address_valid_w =
        (bus_addr_i >= E1_FIRST_ADDR) &&
        (bus_addr_i <= E1_LAST_ADDR);
    wire bus_write_w = capture_armed_o &&
        bus_m2b0_i &&
        !bus_rw_n_i &&
        bus_data_in_strobe_i &&
        bus_address_valid_w;
    wire [15:0] plane_byte_offset_full_w =
        bus_addr_i - E1_FIRST_ADDR;
    wire [14:0] plane_byte_offset_w =
        plane_byte_offset_full_w[14:0];
    wire [15:0] cell_count_w = mode_cell_count(format_i);
    wire [16:0] paired_byte_count_w = {1'b0, cell_count_w} << 1;
    wire cell_offset_valid_w =
        {1'b0, plane_byte_offset_w} < cell_count_w;
    wire paired_offset_valid_w =
        {2'b0, plane_byte_offset_w} < paired_byte_count_w;
    wire [20:0] selected_page_base_w = overlay_store_i ?
        (draw_page_i ?
         OVERLAY_PAGE1_WORD_BASE : OVERLAY_PAGE0_WORD_BASE) :
        (draw_page_i ? PAGE1_WORD_BASE : PAGE0_WORD_BASE);

    logic [14:0] selected_cell_offset;

    always_comb begin
        write_request_o = 1'b0;
        selected_cell_offset = 15'd0;
        write_data_o = {
            bus_data_i, bus_data_i, bus_data_i, bus_data_i
        };
        write_byte_enable_o = 4'b0000;

        if (bus_write_w) begin
            case (capture_target_r)
                TARGET_CHARACTER: begin
                    if (cell_offset_valid_w) begin
                        write_request_o = 1'b1;
                        selected_cell_offset = plane_byte_offset_w;
                        write_byte_enable_o = 4'b0001;
                    end
                end

                TARGET_FG_BG_8: begin
                    // The paired plane for 240x135 would require 64,800
                    // bytes, so that mode uses either packed attributes or
                    // separate foreground/background passes.
                    if ((format_i != MODE_TEXT_240X135) &&
                        paired_offset_valid_w) begin
                        write_request_o = 1'b1;
                        selected_cell_offset = {
                            1'b0, plane_byte_offset_w[14:1]
                        };
                        write_byte_enable_o =
                            plane_byte_offset_w[0] ?
                            4'b0100 : 4'b0010;
                    end
                end

                TARGET_FG_BG_4: begin
                    if (cell_offset_valid_w) begin
                        write_request_o = 1'b1;
                        selected_cell_offset = plane_byte_offset_w;
                        write_data_o = {
                            8'h00,
                            4'h0, bus_data_i[3:0],
                            4'h0, bus_data_i[7:4],
                            8'h00
                        };
                        write_byte_enable_o = 4'b0110;
                    end
                end

                TARGET_FG_8: begin
                    if (cell_offset_valid_w) begin
                        write_request_o = 1'b1;
                        selected_cell_offset = plane_byte_offset_w;
                        write_byte_enable_o = 4'b0010;
                    end
                end

                TARGET_BG_8: begin
                    if (cell_offset_valid_w) begin
                        write_request_o = 1'b1;
                        selected_cell_offset = plane_byte_offset_w;
                        write_byte_enable_o = 4'b0100;
                    end
                end

                TARGET_FLAGS: begin
                    if (cell_offset_valid_w) begin
                        write_request_o = 1'b1;
                        selected_cell_offset = plane_byte_offset_w;
                        write_byte_enable_o = 4'b1000;
                    end
                end

                default: begin
                end
            endcase
        end

        write_word_address_o =
            selected_page_base_w + {6'd0, selected_cell_offset};
    end

endmodule
