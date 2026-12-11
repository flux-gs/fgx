// Enhanced-text cell fill: count copies of one 32-bit cell from (col, row)
// on, across row ends, clipped at the last row.
//
// The parent maps row_o through the scroll ring and the row map and answers
// with the word address of that row's first cell on row_address_i, three
// registered steps later, as it does for a single-cell write; the engine
// waits those out
// whenever its row changes, then counts the address up a cell at a time.
//
// request_o asks for the write queue with address_o and data_o; the parent
// grants it with accept_i only when no bus write or blitter write wants the
// queue, so a fill never makes a bus write drop.  active_o stays high from
// start_i to the last accepted cell, which is what lets a driver wait for the
// fill before its next cell write and never be overtaken by it.

module enhanced_text_cell_fill (
    input  logic        clk_i,
    input  logic        reset_n_i,
    input  logic        abort_i,         // Apple Reset, or not a text format

    input  logic        start_i,
    input  logic [15:0] count_i,
    input  logic [7:0]  col_i,
    input  logic [7:0]  row_i,
    input  logic [31:0] data_i,
    input  logic [7:0]  columns_i,
    input  logic [7:0]  rows_i,

    input  logic [20:0] row_address_i,   // row_o's first cell, 3 clocks on
    input  logic        accept_i,

    output logic [7:0]  row_o,
    output logic        request_o,
    output logic [20:0] address_o,
    output logic [31:0] data_o,
    output logic        active_o
);

    localparam logic [2:0] IDLE = 3'd0;
    localparam logic [2:0] ROW  = 3'd1;   // the ring row settling
    localparam logic [2:0] MAP  = 3'd5;   // the mapped row settling
    localparam logic [2:0] ADDR = 3'd2;   // the row's address settling
    localparam logic [2:0] LOAD = 3'd3;   // the cell's address
    localparam logic [2:0] RUN  = 3'd4;

    logic [2:0] state_r;
    logic [7:0] col_r;
    logic [15:0] left_r;

    assign request_o = state_r == RUN;
    assign active_o = state_r != IDLE;

    always_ff @(posedge clk_i or negedge reset_n_i) begin
        if (!reset_n_i) begin
            state_r <= IDLE;
            col_r <= 8'd0;
            row_o <= 8'd0;
            left_r <= 16'd0;
            data_o <= 32'd0;
            address_o <= 21'd0;
        end else if (abort_i) begin
            state_r <= IDLE;
        end else begin
            case (state_r)
                IDLE: begin
                    if (start_i && (count_i != 16'd0) &&
                        (col_i < columns_i) && (row_i < rows_i)) begin
                        col_r <= col_i;
                        row_o <= row_i;
                        left_r <= count_i;
                        data_o <= data_i;
                        state_r <= ROW;
                    end
                end
                ROW:  state_r <= MAP;
                MAP:  state_r <= ADDR;
                ADDR: state_r <= LOAD;
                LOAD: begin
                    address_o <= row_address_i + {13'd0, col_r};
                    state_r <= RUN;
                end
                RUN: begin
                    if (accept_i) begin
                        address_o <= address_o + 21'd1;
                        left_r <= left_r - 16'd1;
                        if (left_r == 16'd1) begin
                            state_r <= IDLE;
                        end else if (col_r == columns_i - 8'd1) begin
                            col_r <= 8'd0;
                            if (row_o == rows_i - 8'd1) begin
                                state_r <= IDLE;
                            end else begin
                                row_o <= row_o + 8'd1;
                                state_r <= ROW;
                            end
                        end else begin
                            col_r <= col_r + 8'd1;
                        end
                    end
                end
                default: state_r <= IDLE;
            endcase
        end
    end

endmodule
