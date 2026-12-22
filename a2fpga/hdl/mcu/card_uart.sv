// A UART for the card's microcontroller: 8 bits, no parity, one stop bit,
// CLKS_PER_BIT clocks a bit.  27 of 54 MHz is 2,000,000 baud.
//
// The line coming in belongs to no clock here, so it passes through two
// registers first.  A start bit has to stay low to its middle, or it was a
// dip and is passed over; every other bit is taken at its middle.  The
// receiver is ready for the next start bit from the middle of a stop bit, so
// a sender a little faster than this one is followed.  A byte whose stop bit
// is low is reported as an error, and nothing more is received until the line
// has been high.

module card_uart #(
    parameter int CLKS_PER_BIT = 27         // 4 to 32
) (
    input  logic       clk,
    input  logic       reset_i,             // synchronous

    input  logic       rx_i,
    output logic [7:0] rx_data_o,           // with rx_valid_o
    output logic       rx_valid_o,          // one clock: a byte
    output logic       rx_error_o,          // one clock: a byte with no stop bit

    output logic       tx_o,
    input  logic [7:0] tx_data_i,
    input  logic       tx_valid_i,          // taken while tx_ready_o
    output logic       tx_ready_o
);

    localparam logic [4:0] LAST = 5'(CLKS_PER_BIT - 1);
    localparam logic [4:0] HALF = 5'(CLKS_PER_BIT / 2 - 1);

    // ------------------------------------------------------------------
    // Receive.  rx_bit_r: 0 no byte, 1 the start bit, 2-9 data, 10 stop.

    logic [1:0] sync_r;
    logic [3:0] rx_bit_r;
    logic [4:0] rx_clk_r;
    logic       rx_stuck_r;                 // low since an error
    wire        rx_w = sync_r[1];

    always_ff @(posedge clk) begin
        if (reset_i) begin
            sync_r     <= 2'b11;
            rx_bit_r   <= 4'd0;
            rx_clk_r   <= 5'd0;
            rx_stuck_r <= 1'b0;
            rx_data_o  <= 8'd0;
            rx_valid_o <= 1'b0;
            rx_error_o <= 1'b0;
        end else begin
            sync_r     <= {sync_r[0], rx_i};
            rx_valid_o <= 1'b0;
            rx_error_o <= 1'b0;
            if (rx_w) rx_stuck_r <= 1'b0;
            if (rx_bit_r == 4'd0) begin
                rx_clk_r <= HALF;
                if (!rx_w && !rx_stuck_r) rx_bit_r <= 4'd1;
            end else if (rx_bit_r == 4'd1 && rx_w) begin
                rx_bit_r <= 4'd0;
            end else if (rx_clk_r != 5'd0) begin
                rx_clk_r <= rx_clk_r - 5'd1;
            end else begin
                rx_clk_r <= LAST;
                if (rx_bit_r == 4'd10) begin
                    rx_bit_r   <= 4'd0;
                    rx_valid_o <= rx_w;
                    rx_error_o <= !rx_w;
                    rx_stuck_r <= !rx_w;
                end else begin
                    rx_bit_r <= rx_bit_r + 4'd1;
                    if (rx_bit_r != 4'd1) rx_data_o <= {rx_w, rx_data_o[7:1]};
                end
            end
        end
    end

    // ------------------------------------------------------------------
    // Send.  The start bit, the byte and ones are shifted out; the last bit
    // of the register is the line itself.

    logic [8:0] tx_shift_r;
    logic [3:0] tx_left_r;                  // bits not finished
    logic [4:0] tx_clk_r;

    assign tx_o       = tx_shift_r[0];
    assign tx_ready_o = tx_left_r == 4'd0;

    always_ff @(posedge clk) begin
        if (reset_i) begin
            tx_shift_r <= 9'h1FF;
            tx_left_r  <= 4'd0;
            tx_clk_r   <= 5'd0;
        end else if (tx_ready_o) begin
            tx_clk_r <= LAST;
            if (tx_valid_i) begin
                tx_shift_r <= {tx_data_i, 1'b0};
                tx_left_r  <= 4'd10;
            end
        end else if (tx_clk_r != 5'd0) begin
            tx_clk_r <= tx_clk_r - 5'd1;
        end else begin
            tx_clk_r   <= LAST;
            tx_shift_r <= {1'b1, tx_shift_r[8:1]};
            tx_left_r  <= tx_left_r - 4'd1;
        end
    end

endmodule
