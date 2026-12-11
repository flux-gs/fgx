// Framebuffer display geometry and coordinate mapping
//
// Keeps the GS mapping separate from the SDRAM and clock-domain
// logic so it can be verified as a pure combinational block.

module framebuffer_aspect_map #(
    parameter integer HDMI_WIDTH = 720,
    parameter integer HDMI_HEIGHT = 480,
    parameter integer H_SCALE = 1,
    parameter integer GS_ASPECT_4_3 = 0
) (
    input  logic [10:0] source_width_i,
    input  logic [9:0]  source_height_i,
    input  logic [10:0] display_x_i,
    input  logic [9:0]  display_y_i,
    output logic [10:0] display_width_o,
    output logic [9:0]  display_height_o,
    output logic [10:0] h_border_o,
    output logic [9:0]  v_border_o,
    output logic [9:0]  source_x_o,
    output logic [8:0]  source_y_o,
    output logic [1:0]  source_y_phase_o
);

    localparam integer H_SCALE_SHIFT = (H_SCALE == 2) ? 1 : 0;

    // GS 4:3 viewport: every source line is exactly three output rows, so
    // scanline dimming is even. 200-line SHR is 800x600 (exact 4:3) and
    // 192-line Apple II modes share its 800-pixel width at 576 rows, as both
    // span the same width on a real IIgs display. Both are centered; the
    // borders are multiples of three so the row cadence spans the raster.
    // The constant multiply/shift forms equal the exact floor() ratios over
    // the whole viewport and avoid dividers in the pixel path.
    logic [22:0] stock_x_scaled;   // floor(7x/10): 560 -> 800
    logic [20:0] shr_x_scaled;     // floor(4x/5):  640 -> 800
    logic [20:0] third_y;          // floor(y/3)

    always @* begin
        stock_x_scaled = ({12'd0, display_x_i} * 23'd2867) + 23'd158;
        shr_x_scaled = ({10'd0, display_x_i} * 21'd819) + 21'd159;
        third_y = {11'd0, display_y_i} * 21'd683;

        if (GS_ASPECT_4_3 != 0) begin
            display_width_o = 11'd800;
            if (source_width_i == 11'd560)
                source_x_o = stock_x_scaled[21:12];
            else
                source_x_o = shr_x_scaled[19:10];
            h_border_o = (HDMI_WIDTH - display_width_o) >> 1;

            display_height_o = 10'(source_height_i * 3);
            v_border_o = (HDMI_HEIGHT - display_height_o) >> 1;
            source_y_o = third_y[19:11];

            // Dim the last of each source line's three output rows.
            source_y_phase_o = 2'(display_y_i -
                ({1'b0, source_y_o} + ({1'b0, source_y_o} << 1)));
        end else begin
            display_width_o = source_width_i << H_SCALE_SHIFT;
            display_height_o = {source_height_i[8:0], 1'b0};
            source_x_o = display_x_i >> H_SCALE_SHIFT;
            source_y_o = display_y_i[9:1];
            source_y_phase_o = {1'b0, display_y_i[0]};
            h_border_o = (HDMI_WIDTH - display_width_o) >> 1;
            v_border_o = (HDMI_HEIGHT - display_height_o) >> 1;
        end
    end

endmodule
