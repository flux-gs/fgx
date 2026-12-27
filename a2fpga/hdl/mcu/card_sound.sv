// Sound from the card's microcontroller: 16 bits, two channels, 44,100 a second.
//
// It comes through card_mailbox, in blocks of 64 samples of each channel, each
// left before right and low byte first.  Whoever has the sound sends the first
// block unasked.  From then on this asks, a block at a time, for as many as there is
// room for with those it has asked for already, so the far end's clock and this
// one's need not agree.  When none has come for 78 ms it is over, and nothing is asked
// for until a block comes unasked again.
//
// The sound begins when half of the 1,024 samples are there, 11.6 ms, and after
// running dry it begins so again.  In between there is silence.
//
// It takes 178 of the 200 KB a second that the wire carries this way.  Longer
// answers than the 22 left can pay for, one after the other, make holes in it.

module card_sound (
    input  logic               clk,         // 54 MHz
    input  logic               reset_i,     // synchronous

    input  logic [7:0]         data_i,      // from card_mailbox
    input  logic               valid_i,
    input  logic               start_i,     // a block begins
    input  logic               end_i,       // with the last byte of a block
    output logic               want_o,      // ask for a block
    input  logic               asked_i,     // it has been asked for

    input  logic               sample_i,    // one clock, 44,100 times a second
    output logic signed [15:0] left_o,
    output logic signed [15:0] right_o
);

    logic [31:0] mem [0:1023] /* synthesis syn_ramstyle="block_ram" */;
    logic [31:0] q_r;
    logic [23:0] hold_r;                    // three bytes of a sample
    logic [1:0]  byte_r;
    logic [10:0] in_r, out_r;               // samples, and one bit more
    logic [4:0]  asked_r;                   // blocks that are to come
    logic [22:0] quiet_r;                   // clocks since a byte
    logic        play_r, taken_r;

    wire [10:0] level_w = in_r - out_r;
    wire full_w  = level_w[10];
    wire empty_w = level_w == 11'd0;
    wire write_w = valid_i && (byte_r == 2'd3) && !start_i && !full_w;
    wire over_w  = quiet_r[22];

    // The blocks there are, one more for one that is not whole.
    wire [5:0] spoken_w = {1'b0, level_w[10:6]} + {1'b0, asked_r};

    always_ff @(posedge clk) begin
        if (write_w) mem[in_r[9:0]] <= {data_i, hold_r};
        q_r <= mem[out_r[9:0]];
    end

    always_ff @(posedge clk) begin
        if (reset_i) begin
            hold_r  <= 24'd0;
            byte_r  <= 2'd0;
            in_r    <= 11'd0;
            out_r   <= 11'd0;
            asked_r <= 5'd0;
            quiet_r <= 23'h400000;
            play_r  <= 1'b0;
            taken_r <= 1'b0;
            want_o  <= 1'b0;
            left_o  <= 16'sd0;
            right_o <= 16'sd0;
        end else begin
            if (start_i)      byte_r <= 2'd0;
            else if (valid_i) byte_r <= byte_r + 2'd1;
            if (valid_i) hold_r <= {data_i, hold_r[23:8]};
            if (write_w) in_r <= in_r + 11'd1;

            if (valid_i || start_i) quiet_r <= 23'd0;
            else if (!over_w)       quiet_r <= quiet_r + 23'd1;

            // What was asked for and has not come in 39 ms will not.
            if (quiet_r[21] || over_w)                    asked_r <= 5'd0;
            else if (asked_i && !end_i)                   asked_r <= asked_r + 5'd1;
            else if (end_i && !asked_i && asked_r != '0)  asked_r <= asked_r - 5'd1;
            want_o <= !over_w && !quiet_r[21] && !asked_i && (spoken_w < 6'd15);

            taken_r <= sample_i && play_r && !empty_w;
            if (sample_i) begin
                if (empty_w || !play_r) begin
                    left_o  <= 16'sd0;
                    right_o <= 16'sd0;
                end else begin
                    left_o  <= q_r[15:0];
                    right_o <= q_r[31:16];
                end
                if (empty_w) play_r <= 1'b0;
            end
            if (taken_r) out_r <= out_r + 11'd1;
            // A short sound, of which no more comes, is played as well.
            if (!empty_w && (level_w[9] || full_w || quiet_r[20])) play_r <= 1'b1;
        end
    end

endmodule
