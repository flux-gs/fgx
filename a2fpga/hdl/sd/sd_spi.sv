// A byte out and a byte in over SPI mode 0, high bit first.
//
// MOSI changes when SCLK falls.  MISO is taken at the next falling edge and not at
// the rising one, so the card has a whole period for its answer: SD cards put a
// bit out on the falling edge, up to 14 ns late.  start_i in the clock of done_o
// makes the next byte follow with no gap but one clock.

module sd_spi (
    input  logic       clk_i,
    input  logic       reset_i,
    input  logic [6:0] half_i,              // clocks in half a period, less 1
    input  logic       start_i,
    input  logic [7:0] data_i,
    output logic [7:0] data_o,
    output logic       done_o,              // one clock; data_o is good
    output logic       busy_o,

    output logic       sclk_o,
    output logic       mosi_o,
    input  logic       miso_i
);
    logic [6:0] count_r;
    logic [3:0] bit_r;
    logic [7:0] out_r;
    logic       last_r, take_r, miso_r;

    assign mosi_o = out_r[7];

    always_ff @(posedge clk_i) begin
        miso_r <= miso_i;
        take_r <= 1'b0;
        last_r <= 1'b0;
        done_o <= last_r;
        if (take_r) data_o <= {data_o[6:0], miso_r};
        if (reset_i) begin
            busy_o <= 1'b0;
            sclk_o <= 1'b0;
            out_r  <= 8'hFF;
            done_o <= 1'b0;
        end else if (!busy_o) begin
            if (start_i) begin
                busy_o  <= 1'b1;
                out_r   <= data_i;
                bit_r   <= 4'd8;
                count_r <= half_i;
            end
        end else if (count_r != 7'd0) begin
            count_r <= count_r - 7'd1;
        end else begin
            count_r <= half_i;
            sclk_o  <= !sclk_o;
            if (sclk_o) begin               // the falling edge
                take_r <= 1'b1;
                bit_r  <= bit_r - 4'd1;
                out_r  <= {out_r[6:0], 1'b1};
                if (bit_r == 4'd1) begin
                    busy_o <= 1'b0;
                    last_r <= 1'b1;
                end
            end
        end
    end
endmodule
