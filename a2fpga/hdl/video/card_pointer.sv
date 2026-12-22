// The card's pointer: one of two 32x32 shapes of palette indices, drawn over
// the picture at a signed place on the 1280x720 screen.  Index 0 is
// see-through.  The place is taken by the caller once a frame, in blanking.

module card_pointer (
    input  logic        clk,
    input  logic        shape_we_i,
    input  logic [10:0] shape_addr_i,       // shape, row, column
    input  logic [7:0]  shape_data_i,

    input  logic        clk_pixel,
    input  logic        show_i,             // held through a frame
    input  logic        shape_i,
    input  logic signed [11:0] x_i, y_i,
    input  logic [10:0] hdmi_cx,
    input  logic [9:0]  hdmi_cy,
    output logic [7:0]  index_o             // the pixel at hdmi_cx + 5, or 0
);

    logic [7:0] shapes [0:2047] /* synthesis syn_ramstyle="block_ram" */;
    always_ff @(posedge clk)
        if (shape_we_i) shapes[shape_addr_i] <= shape_data_i;

    // Four registers from hdmi_cx to index_o.
    wire        wrap_w = hdmi_cx >= 11'd1641;
    wire [10:0] x_w = wrap_w ? hdmi_cx - 11'd1641 : hdmi_cx + 11'd9;
    wire [9:0]  y_w = !wrap_w ? hdmi_cy : hdmi_cy == 10'd749 ? 10'd0 : hdmi_cy + 10'd1;
    logic signed [12:0] across_r, down_r;
    logic [10:0] at_r;
    logic        on1_r, on2_r;
    logic [7:0]  q_r;
    always_ff @(posedge clk_pixel) begin
        across_r <= $signed({2'b0, x_w}) - x_i;
        down_r   <= $signed({3'b0, y_w}) - y_i;
        at_r     <= {shape_i, down_r[4:0], across_r[4:0]};
        on1_r    <= show_i && across_r[12:5] == 8'd0 && down_r[12:5] == 8'd0;
        q_r      <= shapes[at_r];
        on2_r    <= on1_r;
        index_o  <= on2_r ? q_r : 8'd0;
    end

endmodule
