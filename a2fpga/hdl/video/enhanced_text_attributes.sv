// Per-pixel enhanced-text attributes and hardware cursor.
//
// Cell flags (byte 3): bit 2 eighth glyph column, bit 3 bold, bit 4
// underline, bit 5 inverse, bit 6 blink. Bold ORs the glyph with itself
// shifted one pixel right; underline lights glyph rows 6 and 7 of an 8-row
// cell, so it survives 240x135's row decimation, which never drops two
// adjacent source rows, and rows 14 and 15 of a 16-row cell (tall_i); blink
// hides every lit pixel during the off phase. The cursor (direct text only)
// swaps colors as a block, on top of inverse, or lights the underline rows. Overlay transparency stays with the caller: !glyph_on_o with
// flag bit 1 selects the passthrough pixel.
//
// The work is split so the HDMI pipeline can register between the halves:
// the prep stage needs only the cell and glyph row, the pixel stage adds the
// font row and glyph column.

module enhanced_text_attribute_prep (
    input  logic [7:0] flags_i,
    input  logic [3:0] glyph_y_i,
    input  logic       tall_i,
    input  logic [7:0] fg_i,
    input  logic [7:0] bg_i,
    input  logic       blink_off_i,
    input  logic       cursor_here_i,
    input  logic       cursor_hidden_i,
    input  logic       cursor_underline_i,

    output logic [7:0] fg_o,
    output logic [7:0] bg_o,
    output logic       bold_o,
    output logic       eighth_column_o,
    output logic       hide_o,
    output logic       cell_force_o,
    output logic       cursor_force_o
);

    wire underline_row_w = tall_i ? (&glyph_y_i[3:1])
                                  : (glyph_y_i[2] & glyph_y_i[1]);
    wire cursor_w = cursor_here_i && !cursor_hidden_i;
    wire swap_w = flags_i[5] ^ (cursor_w && !cursor_underline_i);

    assign fg_o = swap_w ? bg_i : fg_i;
    assign bg_o = swap_w ? fg_i : bg_i;
    assign bold_o = flags_i[3];
    assign eighth_column_o = flags_i[2];
    assign hide_o = flags_i[6] && blink_off_i;
    assign cell_force_o = flags_i[4] && underline_row_w;
    assign cursor_force_o = cursor_w && cursor_underline_i && underline_row_w;

endmodule

module enhanced_text_attribute_pixel (
    input  logic [7:0] font_row_i,
    input  logic [2:0] glyph_x_i,
    input  logic       bold_i,
    input  logic       eighth_column_i,
    input  logic       hide_i,
    input  logic       cell_force_i,
    input  logic       cursor_force_i,

    output logic       glyph_on_o
);

    // Column 7 holds stored glyph data only when flag bit 2 enables it.
    wire [7:0] row_w = {font_row_i[7] & eighth_column_i, font_row_i[6:0]};
    wire pixel_w = row_w[glyph_x_i];
    wire left_pixel_w = (glyph_x_i != 3'd0) && row_w[glyph_x_i - 3'd1];

    assign glyph_on_o = cursor_force_i ||
        (!hide_i && (pixel_w || (bold_i && left_pixel_w) || cell_force_i));

endmodule

module enhanced_text_attributes (
    input  logic [7:0] font_row_i,
    input  logic [2:0] glyph_x_i,
    input  logic [3:0] glyph_y_i,
    input  logic       tall_i,
    input  logic [7:0] flags_i,
    input  logic [7:0] fg_i,
    input  logic [7:0] bg_i,
    input  logic       blink_off_i,
    input  logic       cursor_here_i,
    input  logic       cursor_hidden_i,
    input  logic       cursor_underline_i,

    output logic       glyph_on_o,
    output logic [7:0] fg_o,
    output logic [7:0] bg_o
);

    wire bold_w;
    wire eighth_column_w;
    wire hide_w;
    wire cell_force_w;
    wire cursor_force_w;

    enhanced_text_attribute_prep prep (
        .flags_i(flags_i),
        .glyph_y_i(glyph_y_i),
        .tall_i(tall_i),
        .fg_i(fg_i),
        .bg_i(bg_i),
        .blink_off_i(blink_off_i),
        .cursor_here_i(cursor_here_i),
        .cursor_hidden_i(cursor_hidden_i),
        .cursor_underline_i(cursor_underline_i),
        .fg_o(fg_o),
        .bg_o(bg_o),
        .bold_o(bold_w),
        .eighth_column_o(eighth_column_w),
        .hide_o(hide_w),
        .cell_force_o(cell_force_w),
        .cursor_force_o(cursor_force_w)
    );

    enhanced_text_attribute_pixel pixel (
        .font_row_i(font_row_i),
        .glyph_x_i(glyph_x_i),
        .bold_i(bold_w),
        .eighth_column_i(eighth_column_w),
        .hide_i(hide_w),
        .cell_force_i(cell_force_w),
        .cursor_force_i(cursor_force_w),
        .glyph_on_o(glyph_on_o)
    );

endmodule
