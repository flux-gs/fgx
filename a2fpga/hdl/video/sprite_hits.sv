// Which sprites meet.  card_layers says, four dots at a time, whose dots a sprite is
// painted over; here each pair of sprites that are of different groups is written down
// once, and when the frame is over the list can be read while the next is made.
//
// A sprite whose group is 0 is not there for this.  Of several under a dot only the
// nearest is known.  A pair can be in the list twice if its front sprite lies over more
// than two others: only the last two are remembered.
//
// One block RAM of 1,024 by 18: for each sprite the last two that it was found to cover,
// and the two lists.  It has one reader; the program's turn is when no pair needs it.

module sprite_hits (
    input  logic        clk,
    input  logic        rst_n,
    input  logic        frame_i,            // the last line has been painted

    input  logic [3:0]  put_i,              // four dots of a sprite: which are painted
    input  logic [9:0]  who_i,              // its group and number
    input  logic [9:0]  under_i [0:3],      // and those of what they cover

    input  logic [8:0]  addr_i,             // which pair; 0 the one in front, 1 the other
    output logic [7:0]  data_o,
    output logic [7:0]  count_o             // pairs in the list; 255: that many or more
);

    // Who meets whom: the first of the four that is not one of the two pairs just seen.
    logic [3:0]  met_r;
    logic [7:0]  front_r, back_r [0:3];
    logic [16:0] pair_r, before_r;          // the last two that were put down
    logic [3:0]  fresh_w;
    logic [7:0]  first_w;
    always_ff @(posedge clk) begin
        front_r <= who_i[7:0];
        for (int c = 0; c < 4; c++) begin
            met_r[c]  <= put_i[c] && who_i[9:8] != 2'd0 && under_i[c][9:8] != 2'd0 &&
                         who_i[9:8] != under_i[c][9:8];
            back_r[c] <= under_i[c][7:0];
        end
    end
    always_comb begin
        first_w = back_r[3];
        for (int c = 3; c >= 0; c--) begin
            fresh_w[c] = met_r[c] && pair_r != {1'b1, back_r[c], front_r} &&
                         before_r != {1'b1, back_r[c], front_r};
            if (fresh_w[c]) first_w = back_r[c];
        end
    end

    logic [15:0] queue_r [0:7];
    logic [2:0]  in_r, out_r;
    logic [3:0]  waiting_r;
    wire         push_w = fresh_w != 4'd0 && !waiting_r[3];
    wire  [15:0] head_w = queue_r[out_r];

    typedef enum logic [1:0] {IDLE, TEST, ADD, CLEAR} state_t;
    state_t      state_r;
    logic        bank_r, over_r;            // the list being made; the frame is over
    logic [7:0]  count_r, clear_r;
    wire         pop_w = state_r == ADD || (state_r == TEST && known_w);

    logic [17:0] ram [0:1023] /* synthesis syn_ramstyle="block_ram" */;
    logic [17:0] ram_q_r;
    logic        we_w;
    logic [9:0]  write_w, read_w;
    logic [17:0] data_w;
    wire         ask_w = state_r == IDLE && waiting_r != 4'd0;
    wire         known_w = ram_q_r[8:0] == {1'b1, head_w[15:8]} || ram_q_r[17:9] == {1'b1, head_w[15:8]};
    logic        mine_r;                    // what was read is the program's
    assign read_w = ask_w ? {2'b00, head_w[7:0]} : {1'b1, !bank_r, addr_i[8:1]};
    always_comb begin
        we_w = 1'b0;
        write_w = {2'b00, head_w[7:0]};
        data_w = {ram_q_r[8:0], 1'b1, head_w[15:8]};
        case (state_r)
            TEST:  we_w = !known_w;
            ADD: begin
                we_w = count_r != 8'd255;
                write_w = {1'b1, bank_r, count_r};
                data_w = {2'b00, head_w};
            end
            CLEAR: begin
                we_w = 1'b1;
                write_w = {2'b00, clear_r};
                data_w = 18'd0;
            end
            default: ;
        endcase
    end
    always_ff @(posedge clk) begin
        if (we_w) ram[write_w] <= data_w;
        ram_q_r <= ram[read_w];
        if (push_w) queue_r[in_r] <= {first_w, front_r};
        mine_r <= !ask_w;
        if (mine_r) data_o <= addr_i[0] ? ram_q_r[15:8] : ram_q_r[7:0];
    end

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state_r <= IDLE;
            {bank_r, over_r} <= 2'b0;
            {pair_r, before_r} <= 34'd0;
            {in_r, out_r} <= 6'd0;
            waiting_r <= 4'd0;
            {count_r, clear_r, count_o} <= 24'd0;
        end else begin
            if (push_w) begin
                in_r     <= in_r + 3'd1;
                pair_r   <= {1'b1, first_w, front_r};
                before_r <= pair_r;
            end
            if (pop_w) out_r <= out_r + 3'd1;
            waiting_r <= waiting_r + 4'(push_w) - 4'(pop_w);
            if (frame_i) over_r <= 1'b1;
            case (state_r)
                IDLE:
                    if (waiting_r != 4'd0) state_r <= TEST;     // its two are being read
                    else if (over_r) begin
                        over_r  <= 1'b0;
                        count_o <= count_r;
                        count_r <= 8'd0;
                        bank_r  <= !bank_r;
                        {pair_r[16], before_r[16]} <= 2'b00;
                        state_r <= CLEAR;
                    end
                TEST: state_r <= known_w ? IDLE : ADD;
                ADD: begin
                    if (count_r != 8'd255) count_r <= count_r + 8'd1;
                    state_r <= IDLE;
                end
                CLEAR: begin
                    clear_r <= clear_r + 8'd1;
                    if (&clear_r) state_r <= IDLE;
                end
                default: state_r <= IDLE;
            endcase
        end
    end

endmodule
