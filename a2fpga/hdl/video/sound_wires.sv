// Wires from the sound to the picture.
//
// The card has its own copy of the Ensoniq, so it knows what each oscillator
// gives out.  Here is how loud each of the 32 is, risen at once and falling
// away in some 40 ms, and 32 wires: each takes the loudest of the oscillators
// it is told to, above a threshold, times an amount, and moves something of the
// picture by it.  A program says once what is wired to what; from then on the
// picture follows the sound with nothing sent.
//
// At start_i every frame all of it is worked out, about 1,700 clocks, and then
// given out one number a clock on the aim port: whoever is moved by a number
// keeps it.
//
//     $10-$1F  how bright hue n is         $30-$3F  a source of the living layer
//     $20      pan                          $40-$4F  16 sprites, across
//     $21      the sine's phase             $50-$5F  and down
//     $22      the waves' size              $60-$6F  and which picture on
//     $24-$29  B across, down, A, C
//
// It also keeps a picture of the sound itself, 256 samples from where it last
// rose through zero, for the rows to be moved by in place of the sine.
//
// The arithmetic is emulation/mame/.../a2fpga_effects.ipp's, bit for bit.

module sound_wires (
    input  logic        clk,
    input  logic        rst_n,
    input  logic        start_i,        // vertical blanking has begun
    input  logic        on_i,

    input  logic        sound_we_i,     // an oscillator's turn: what it gives
    input  logic [4:0]  sound_osc_i,
    input  logic signed [17:0] sound_i,
    input  logic        scan_i,         // all of them have had a turn

    input  logic        wire_we_i,      // a byte of the wires' table, 8 a wire
    input  logic [7:0]  ram_addr_i,
    input  logic [7:0]  ram_data_i,

    output logic        aim_we_o,
    output logic [6:0]  aim_addr_o,
    output logic signed [11:0] aim_data_o,

    input  logic [7:0]  wave_ctl_i,     // 2:0 how large, 7:4 turns a sample less one
    input  logic [31:0] wave_mask_i,    // of which oscillators
    input  logic [7:0]  wave_addr_i,
    output logic signed [7:0] wave_o
);

    // ------------------------------------------------------------------
    // How loud each is.

    logic [15:0] level [0:31] /* synthesis syn_ramstyle="distributed_ram" */;
    logic [4:0]  osc_r, look_r;
    logic        turn_r;
    logic [7:0]  loud_r;
    wire  [17:0] size_w = sound_i[17] ? -sound_i : sound_i;
    wire  [15:0] level_w = level[turn_r ? osc_r : look_r];
    wire  [15:0] less_w = level_w - {10'b0, level_w[15:10]};
    wire  [15:0] fallen_w = less_w == 16'd0 ? 16'd0 : less_w - 16'd1;
    always_ff @(posedge clk or negedge rst_n)
        if (!rst_n) turn_r <= 1'b0;
        else        turn_r <= sound_we_i;
    always_ff @(posedge clk) begin
        osc_r  <= sound_osc_i;
        loud_r <= size_w[17:15] != 3'd0 ? 8'd255 : size_w[14:7];
        if (turn_r) level[osc_r] <= {loud_r, 8'd0} > fallen_w ? {loud_r, 8'd0} : fallen_w;
    end

    // ------------------------------------------------------------------
    // The wires.

    // Bytes 3 and 7 of a wire store the four up to them.
    logic [31:0] wire_ram [0:63] /* synthesis syn_ramstyle="block_ram" */;
    logic [31:0] table_q_r;
    logic [23:0] low_r;
    logic [5:0]  table_at_w;
    always_ff @(posedge clk) begin
        if (wire_we_i) low_r <= {ram_data_i, low_r[23:8]};
        if (wire_we_i && &ram_addr_i[1:0]) wire_ram[ram_addr_i[7:2]] <= {ram_data_i, low_r};
        table_q_r <= wire_ram[table_at_w];
    end

    typedef enum logic [3:0] {
        W_IDLE, W_CLEAR, W_MASK, W_REST, W_PEAK, W_OVER, W_TIMES, W_HOLD, W_KEEP, W_ADD, W_PUT, W_GIVE, W_LAST
    } state_t;
    state_t      state_r;
    logic [6:0]  count_r;
    logic [4:0]  wire_r;
    logic [31:0] mask_r;
    logic [7:0]  peak_r;
    logic [6:0]  what_r;
    logic signed [7:0]  amount_r;
    logic [7:0]  least_r, how_r;
    logic signed [16:0] product_r;
    logic signed [15:0] held [0:31] /* synthesis syn_ramstyle="distributed_ram" */;
    logic signed [15:0] held_r;
    logic signed [15:0] next_r;
    logic signed [11:0] sums [0:127] /* synthesis syn_ramstyle="block_ram" */;
    logic signed [11:0] sum_q_r;
    logic        sum_we_w;
    logic [6:0]  sum_at_w;
    logic signed [11:0] sum_in_w;

    assign look_r = count_r[4:0];
    assign table_at_w = {wire_r, state_r == W_MASK};
    always_ff @(posedge clk) begin
        if (sum_we_w) sums[sum_at_w] <= sum_in_w;
        sum_q_r <= sums[state_r == W_GIVE ? count_r : what_r];
    end
    wire signed [12:0] total_w = 13'(sum_q_r) + 13'($signed(next_r[15:4]));
    assign sum_we_w = state_r == W_CLEAR || state_r == W_PUT;
    assign sum_at_w = state_r == W_CLEAR ? count_r : what_r;
    assign sum_in_w = state_r == W_CLEAR ? 12'sd0 :
                      total_w > 13'sd2047 ? 12'sd2047 : total_w < -13'sd2048 ? -12'sd2048 : total_w[11:0];

    wire signed [10:0] value_w = 11'(product_r >>> 6);
    wire signed [15:0] value16_w = {value_w[10], value_w, 4'b0};
    wire signed [15:0] eased_w = held_r - (held_r >>> how_r[2:0]);
    wire signed [15:0] lower_w = eased_w > 0 && how_r[2:0] != 3'd0 ? eased_w - 16'sd1 : eased_w;
    wire         take_w = how_r[2:0] == 3'd0 ||
                          (!value16_w[15] ? value16_w >= lower_w && !lower_w[15] : value16_w <= lower_w && lower_w <= 0) ||
                          (value16_w != 0 && (value16_w > 0) != (lower_w > 0));

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state_r <= W_IDLE;
            count_r <= 7'd0;
            wire_r  <= 5'd0;
            mask_r  <= 32'd0;
            peak_r  <= 8'd0;
            what_r  <= 7'd0;
            {amount_r, least_r, how_r} <= 24'd0;
            product_r <= 17'sd0;
            held_r  <= 16'sd0;
            next_r  <= 16'sd0;
            {aim_we_o, aim_addr_o} <= 8'd0;
        end else begin
            aim_we_o <= state_r == W_GIVE;
            aim_addr_o <= count_r;
            case (state_r)
                W_IDLE: if (start_i) begin
                    count_r <= 7'd0;
                    wire_r  <= 5'd0;
                    state_r <= W_CLEAR;
                end
                W_CLEAR: begin
                    count_r <= count_r + 7'd1;
                    if (&count_r) state_r <= W_KEEP;
                end
                W_KEEP: state_r <= W_MASK;              // reading the mask
                W_MASK: begin                           // and the rest
                    mask_r  <= table_q_r;
                    peak_r  <= 8'd0;
                    count_r <= 7'd0;
                    state_r <= W_REST;
                end
                W_REST: begin
                    {how_r, least_r, amount_r, what_r} <= {table_q_r[31:8], table_q_r[6:0]};
                    held_r  <= held[wire_r];
                    state_r <= W_PEAK;
                end
                W_PEAK: if (!turn_r) begin
                    if (mask_r[count_r[4:0]] && level_w[15:8] > peak_r) peak_r <= level_w[15:8];
                    count_r <= count_r + 7'd1;
                    if (count_r == 7'd31) state_r <= W_OVER;
                end
                W_OVER: begin
                    peak_r  <= peak_r > least_r ? peak_r - least_r : 8'd0;
                    state_r <= W_TIMES;
                end
                W_TIMES: begin
                    product_r <= $signed({1'b0, peak_r}) * amount_r;
                    state_r   <= W_HOLD;
                end
                W_HOLD: begin
                    next_r  <= !on_i ? 16'sd0 : how_r[7] ? held_r + 16'(value_w) : take_w ? value16_w : lower_w;
                    state_r <= W_ADD;
                end
                W_ADD: state_r <= W_PUT;                // what_r's sum is read by now
                W_PUT: begin
                    wire_r  <= wire_r + 5'd1;
                    count_r <= 7'd0;
                    state_r <= &wire_r ? W_GIVE : W_KEEP;
                end
                W_GIVE: begin
                    count_r <= count_r + 7'd1;
                    if (&count_r) state_r <= W_IDLE;
                end
                default: state_r <= W_IDLE;
            endcase
        end
    end
    always_ff @(posedge clk) if (state_r == W_ADD) held[wire_r] <= next_r;
    assign aim_data_o = sum_q_r;

    // ------------------------------------------------------------------
    // The sound's picture: the one shown, and the one being taken.

    logic [7:0]  waves [0:511] /* synthesis syn_ramstyle="block_ram" */;
    logic        shown_r, done_r, filling_r;
    logic signed [22:0] mix_r;
    logic [3:0]  turns_r;
    logic [7:0]  at_r;
    logic        was_low_r, sample_we_r;
    logic signed [7:0] sample_r;
    wire signed [22:0] sized_w = mix_r >>> (4'd10 - {1'b0, wave_ctl_i[2:0]});
    always_ff @(posedge clk) begin
        if (sample_we_r && filling_r) waves[{!shown_r, at_r}] <= sample_r;
        wave_o <= waves[{shown_r, wave_addr_i}];
    end
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            {shown_r, done_r, filling_r, was_low_r, sample_we_r} <= 5'b0;
            mix_r    <= 23'sd0;
            turns_r  <= 4'd0;
            at_r     <= 8'd0;
            sample_r <= 8'sd0;
        end else begin
            sample_we_r <= 1'b0;
            if (scan_i) begin
                mix_r   <= 23'sd0;
                turns_r <= turns_r == wave_ctl_i[7:4] ? 4'd0 : turns_r + 4'd1;
                if (turns_r == wave_ctl_i[7:4]) begin
                    sample_we_r <= 1'b1;
                    sample_r <= sized_w > 23'sd127 ? 8'sd127 : sized_w < -23'sd127 ? -8'sd127 : sized_w[7:0];
                end
            end else if (sound_we_i && wave_mask_i[sound_osc_i]) mix_r <= mix_r + 23'(sound_i);
            // From the first rise through zero, or after as long as it takes
            // to fill it if there is none.
            if (sample_we_r && !done_r) begin
                was_low_r <= sample_r[7];
                at_r <= at_r + 8'd1;
                if (filling_r) begin
                    if (&at_r) {done_r, filling_r} <= 2'b10;
                end else if ((was_low_r && !sample_r[7]) || &at_r) begin
                    filling_r <= 1'b1;
                    at_r      <= 8'd0;
                end
            end
            if (start_i && done_r) begin
                shown_r <= !shown_r;
                {done_r, was_low_r} <= 2'b0;
                at_r    <= 8'd0;
            end
        end
    end

endmodule
