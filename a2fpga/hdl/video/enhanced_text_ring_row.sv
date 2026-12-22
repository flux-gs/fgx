// The text grid and the hardware-scroll ring.  Screen row r shows memory row
// (r + origin) mod rows; an origin past the last row acts as zero.  The pixel
// formats report a 0x0 grid.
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
        columns_o = (mode_i == 3'b111) ? 8'd160 : 8'd0;
        rows_o = (mode_i == 3'b111) ? 8'd45 : 8'd0;
        origin = (origin_i < 8'd45) ? origin_i : 8'd0;
        sum = {1'b0, row_i} + {1'b0, origin};
        ring_row_o = (sum >= 9'd45) ? 8'(sum - 9'd45) : sum[7:0];
    end

endmodule
