// Transfers the indexed-framebuffer visible-source request into the HDMI
// pixel domain.  Port ownership and visible RGB selection are intentionally
// separate: an Apple reset hides indexed video immediately while its SDRAM
// client retains ownership long enough to consume any delayed response.

module indexed_visible_select (
    input  logic clk_pixel_i,
    input  logic system_reset_n_i,
    input  logic indexed_port_selected_i,
    input  logic indexed_mode_i,
    output logic indexed_visible_o
);

    wire visible_request_w =
        indexed_port_selected_i && indexed_mode_i;

    (* async_reg = "true" *) logic visible_meta_r;
    (* async_reg = "true" *) logic visible_sync_r;

    always_ff @(posedge clk_pixel_i or negedge system_reset_n_i) begin
        if (!system_reset_n_i) begin
            visible_meta_r <= 1'b0;
            visible_sync_r <= 1'b0;
        end else begin
            visible_meta_r <= visible_request_w;
            visible_sync_r <= visible_meta_r;
        end
    end

    assign indexed_visible_o = visible_sync_r;

endmodule
