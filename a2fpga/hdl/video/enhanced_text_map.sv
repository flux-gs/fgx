// HDMI-to-cell coordinate mapping for the A2FPGA enhanced text formats.
//
// The mapping is split into normalization and cell-decode stages so the HDMI
// pixel path can register between them. The combined enhanced_text_map wrapper
// remains useful for the slower scan-line fetch domain and for verification.

module enhanced_text_source_map (
    input  logic [2:0]  mode_i,
    input  logic [10:0] x_i,
    input  logic [9:0]  y_i,

    output logic        active_o,
    output logic        seven_pixel_cells_o,
    output logic        tall_cells_o,
    output logic [10:0] source_x_o,
    output logic [10:0] source_y_o
);

    localparam logic [2:0] MODE_TEXT_40X24   = 3'b001;
    localparam logic [2:0] MODE_TEXT_80X24   = 3'b010;
    localparam logic [2:0] MODE_TEXT_80X45   = 3'b011;
    localparam logic [2:0] MODE_TEXT_120X67  = 3'b101;
    localparam logic [2:0] MODE_TEXT_240X135 = 3'b110;
    localparam logic [2:0] MODE_TEXT_160X45  = 3'b111;

    function automatic logic [8:0] divide_by_3(
        input logic [9:0] value
    );
        logic [19:0] product;
        begin
            // floor(value / 3) == floor(value * 683 / 2048)
            // for every value in the required 0..575 range.
            product = value * 10'd683;
            return product[19:11];
        end
    endfunction

    logic [9:0] y_offset;
    logic [11:0] scaled_x;
    logic [11:0] scaled_y;
    // 40x24 and 80x24 share the stock Apple II 800x576 window at (240,72).
    // floor(7x/10) maps its 800 columns onto 560 seven-pixel-cell dots; the
    // constant form is exact over 0..799. 40x24 halves it to 280 dots.
    logic [22:0] apple_x_scaled;

    always_comb begin
        active_o = 1'b0;
        seven_pixel_cells_o = 1'b0;
        tall_cells_o = 1'b0;
        source_x_o = 11'd0;
        source_y_o = 11'd0;
        y_offset = 10'd0;
        scaled_x = 12'd0;
        scaled_y = 12'd0;
        apple_x_scaled = ({12'd0, x_i - 11'd240} * 23'd2867) + 23'd158;

        case (mode_i)
            MODE_TEXT_40X24: begin
                if ((x_i >= 11'd240) && (x_i < 11'd1040) &&
                    (y_i >= 10'd72) && (y_i < 10'd648)) begin
                    active_o = 1'b1;
                    seven_pixel_cells_o = 1'b1;
                    y_offset = y_i - 10'd72;
                    source_x_o = {2'd0, apple_x_scaled[21:13]};
                    source_y_o = {2'd0, divide_by_3(y_offset)};
                end
            end

            MODE_TEXT_80X24: begin
                if ((x_i >= 11'd240) && (x_i < 11'd1040) &&
                    (y_i >= 10'd72) && (y_i < 10'd648)) begin
                    active_o = 1'b1;
                    seven_pixel_cells_o = 1'b1;
                    y_offset = y_i - 10'd72;
                    source_x_o = {1'd0, apple_x_scaled[21:12]};
                    source_y_o = {2'd0, divide_by_3(y_offset)};
                end
            end

            MODE_TEXT_80X45: begin
                if ((x_i < 11'd1280) && (y_i < 10'd720)) begin
                    active_o = 1'b1;
                    source_x_o = x_i[10:1];
                    source_y_o = y_i[9:1];
                end
            end

            MODE_TEXT_160X45: begin
                // 8x16 cells at 1x: 160 x 8 = 1280, 45 x 16 = 720.
                if ((x_i < 11'd1280) && (y_i < 10'd720)) begin
                    active_o = 1'b1;
                    tall_cells_o = 1'b1;
                    source_x_o = x_i;
                    source_y_o = {1'b0, y_i};
                end
            end

            MODE_TEXT_120X67: begin
                if ((x_i < 11'd1280) && (y_i < 10'd720)) begin
                    // Map 1280x720 into a 960x540 virtual canvas. The
                    // 960x536 text field occupies virtual rows 2..537.
                    scaled_x = ({1'b0, x_i} * 2'd3) + 12'd1;
                    scaled_y = ({2'b00, y_i} * 2'd3) + 12'd1;
                    if ((scaled_y[11:2] >= 10'd2) &&
                        (scaled_y[11:2] < 10'd538)) begin
                        active_o = 1'b1;
                        source_x_o = scaled_x[11:2];
                        source_y_o = scaled_y[11:2] - 10'd2;
                    end
                end
            end

            MODE_TEXT_240X135: begin
                if ((x_i < 11'd1280) && (y_i < 10'd720)) begin
                    // Endpoint-preserving 1920x1080 to 1280x720 nearest
                    // neighbor mapping: floor((3*d + 1) / 2).
                    scaled_x = ({1'b0, x_i} * 2'd3) + 12'd1;
                    scaled_y = ({2'b00, y_i} * 2'd3) + 12'd1;
                    active_o = 1'b1;
                    source_x_o = scaled_x[11:1];
                    source_y_o = scaled_y[11:1];
                end
            end

            default: begin
            end
        endcase
    end

endmodule

module enhanced_text_cell_map (
    input  logic        active_i,
    input  logic        seven_pixel_cells_i,
    input  logic        tall_cells_i,
    input  logic [10:0] source_x_i,
    input  logic [10:0] source_y_i,

    output logic        active_o,
    output logic [7:0]  cell_column_o,
    output logic [7:0]  cell_row_o,
    output logic [2:0]  glyph_x_o,
    output logic [3:0]  glyph_y_o
);

    function automatic logic [7:0] divide_by_7(
        input logic [9:0] value
    );
        logic [18:0] product;
        begin
            // floor(value / 7) == floor(value * 293 / 2048)
            // for every value in the required 0..559 range.
            product = value * 10'd293;
            return product[18:11];
        end
    endfunction

    logic [7:0] seven_pixel_column;
    logic [9:0] seven_pixel_remainder;

    always_comb begin
        active_o = active_i;
        cell_column_o = 8'd0;
        cell_row_o = 8'd0;
        glyph_x_o = 3'd0;
        glyph_y_o = 4'd0;
        seven_pixel_column = 8'd0;
        seven_pixel_remainder = 10'd0;

        if (active_i) begin
            if (tall_cells_i) begin
                cell_row_o = {1'b0, source_y_i[10:4]};
                glyph_y_o = source_y_i[3:0];
            end else begin
                cell_row_o = source_y_i[10:3];
                glyph_y_o = {1'b0, source_y_i[2:0]};
            end
            if (seven_pixel_cells_i) begin
                seven_pixel_column = divide_by_7(source_x_i[9:0]);
                seven_pixel_remainder = source_x_i[9:0] -
                    (seven_pixel_column * 10'd7);
                cell_column_o = seven_pixel_column;
                glyph_x_o = seven_pixel_remainder[2:0];
            end else begin
                cell_column_o = source_x_i[10:3];
                glyph_x_o = source_x_i[2:0];
            end
        end
    end

endmodule

// TALL_CELLS = 0 builds an instance for which 111 is no format at all, as
// the overlay uses it ("none"): its scan row then carries no tall-cell logic.
module enhanced_text_map #(
    parameter bit TALL_CELLS = 1'b1
) (
    input  logic [2:0]  mode_i,
    input  logic [10:0] x_i,
    input  logic [9:0]  y_i,

    output logic        active_o,
    output logic [7:0]  cell_column_o,
    output logic [7:0]  cell_row_o,
    output logic [2:0]  glyph_x_o,
    output logic [3:0]  glyph_y_o
);

    wire source_active_w;
    wire seven_pixel_cells_w;
    wire tall_cells_w;
    wire [10:0] source_x_w;
    wire [10:0] source_y_w;

    enhanced_text_source_map source_map (
        .mode_i(mode_i),
        .x_i(x_i),
        .y_i(y_i),
        .active_o(source_active_w),
        .seven_pixel_cells_o(seven_pixel_cells_w),
        .tall_cells_o(tall_cells_w),
        .source_x_o(source_x_w),
        .source_y_o(source_y_w)
    );

    wire mode_known_w = TALL_CELLS || (mode_i != 3'b111);

    enhanced_text_cell_map cell_map (
        .active_i(source_active_w && mode_known_w),
        .seven_pixel_cells_i(seven_pixel_cells_w),
        .tall_cells_i(tall_cells_w && TALL_CELLS),
        .source_x_i(source_x_w),
        .source_y_i(source_y_w),
        .active_o(active_o),
        .cell_column_o(cell_column_o),
        .cell_row_o(cell_row_o),
        .glyph_x_o(glyph_x_o),
        .glyph_y_o(glyph_y_o)
    );

endmodule

// Text-format geometry and the hardware-scroll ring. Screen row r shows
// memory row (r + origin) mod rows; an origin left over from a taller
// format acts as zero. Non-text formats report a 0x0 grid.
module enhanced_text_ring_row (
    input  logic [2:0] mode_i,
    input  logic [7:0] row_i,
    input  logic [7:0] origin_i,

    output logic [7:0] rows_o,
    output logic [7:0] columns_o,
    output logic [7:0] ring_row_o
);

    logic [7:0] origin;
    logic [8:0] sum;

    always_comb begin
        case (mode_i)
            3'b001:  begin columns_o = 8'd40;  rows_o = 8'd24;  end
            3'b010:  begin columns_o = 8'd80;  rows_o = 8'd24;  end
            3'b011:  begin columns_o = 8'd80;  rows_o = 8'd45;  end
            3'b101:  begin columns_o = 8'd120; rows_o = 8'd67;  end
            3'b110:  begin columns_o = 8'd240; rows_o = 8'd135; end
            3'b111:  begin columns_o = 8'd160; rows_o = 8'd45;  end
            default: begin columns_o = 8'd0;   rows_o = 8'd0;   end
        endcase

        origin = (origin_i < rows_o) ? origin_i : 8'd0;
        sum = {1'b0, row_i} + {1'b0, origin};
        ring_row_o = (sum >= {1'b0, rows_o}) ?
            8'(sum - {1'b0, rows_o}) : sum[7:0];
    end

endmodule
