// Which renderer's pixels the HDMI mirror's framebuffer takes: the SHR
// reader's while SHR is on, the Apple II renderer's otherwise.  The choice
// changes only at the frame boundary.
//
// hold_apple_o resets the Apple II renderer while it would fetch for a
// picture nobody sees.  It ends as soon as SHR goes off, before the vsync that
// changes the choice: the renderer latches its modes (80 columns, page 2,
// colors) at that vsync, and would draw a frame without them if it missed it.

module shr_display_select (
    input  logic clk_i,
    input  logic reset_n_i,
    input  logic vsync_i,
    input  logic shrg_i,         // $C029 bit 7
    output logic use_shr_o,
    output logic hold_apple_o
);

    always_ff @(posedge clk_i) begin
        if (!reset_n_i)
            use_shr_o <= 1'b0;
        else if (vsync_i)
            use_shr_o <= shrg_i;
    end

    assign hold_apple_o = use_shr_o && shrg_i;

endmodule
