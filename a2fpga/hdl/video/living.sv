// The card's living layer: 320x180 cells that follow rules, four steps a frame.
//
// A cell is a byte, and a palette index as the sprite modes take one: the hue
// is what it is made of, the shade how it looks and how old it is.  The rules
// are a table of 16 materials (what each weighs, whether it moves, slides and
// flows, how it ages and into what), a table of what any two that touch turn
// each other into, and 16 sources that put cells in.  Nothing is special about
// a material: sand, water, fire and vines are what a program calls them.
//
// Every step takes the grid as blocks of two by two, each worked out from its
// own four cells alone, and the next step's blocks lie one cell off, so what is
// free falls a cell a step and what flows goes on in a straight line.
//
// One pass over the memory does all four steps.  Rows come in two at a time and
// step s works two rows that lie s above them, behind the step before it, so 8
// rows of block RAM hold all that is under way.  A cell that is not what it was
// is marked, and only those are written back.
//
// The arithmetic is emulation/mame/.../a2fpga_effects.ipp's, bit for bit.

module living #(
    parameter logic [20:0] BASE = 21'h160000,   // 180 rows of 80 words
    parameter logic [63:0] SEED = 64'h9E3779B97F4A7C15
) (
    input  logic        clk,
    input  logic        rst_n,
    input  logic        start_i,        // a frame has begun
    input  logic        run_i,          // and the layer is to live
    input  logic [7:0]  edge_i,         // what is beyond the edges
    output logic        busy_o,

    // One byte: of the materials' table (128), of the reactions' (256: self,
    // other), or of the sources' (128).
    input  logic        mat_we_i, react_we_i, emit_we_i,
    input  logic [7:0]  ram_addr_i,
    input  logic [7:0]  ram_data_i,
    input  logic        aim_we_i,       // what the wires add to a source's rate
    input  logic [3:0]  aim_addr_i,
    input  logic signed [11:0] aim_data_i,

    mem_port_if.client  mem_if
);

    // ------------------------------------------------------------------
    // The tables.  Small ones are copied, a copy to each reader.

    logic [6:0]  how [0:3][0:15];       // {flows, slides, moves, weight}
    logic [3:0]  ready_ram [0:3][0:15]; // how readily it does
    logic [7:0]  born [0:2][0:15], age_ram [0:15];
    logic [3:0]  dies_ram [0:15];
    logic [3:0]  empty_weight_r;
    wire  [3:0]  mat_w = ram_addr_i[6:3];
    always_ff @(posedge clk) begin
        if (mat_we_i) case (ram_addr_i[2:0])
            3'd0: begin
                for (int n = 0; n < 4; n++) how[n][mat_w] <= ram_data_i[6:0];
                if (mat_w == 4'd0) empty_weight_r <= ram_data_i[3:0];
            end
            3'd1: for (int n = 0; n < 4; n++) ready_ram[n][mat_w] <= ram_data_i[3:0];
            3'd2: for (int n = 0; n < 3; n++) born[n][mat_w] <= ram_data_i;
            3'd3: age_ram[mat_w] <= ram_data_i;
            3'd4: dies_ram[mat_w] <= ram_data_i[3:0];
            default: ;
        endcase
    end

    logic [7:0] react0 [0:255] /* synthesis syn_ramstyle="block_ram" */;
    logic [7:0] react1 [0:255] /* synthesis syn_ramstyle="block_ram" */;

    logic [7:0] emit0 [0:15] /* synthesis syn_ramstyle="distributed_ram" */;
    logic [7:0] emit1 [0:15] /* synthesis syn_ramstyle="distributed_ram" */;
    logic [7:0] emit2 [0:15] /* synthesis syn_ramstyle="distributed_ram" */;
    logic [7:0] emit3 [0:15] /* synthesis syn_ramstyle="distributed_ram" */;
    logic [7:0] emit4 [0:15] /* synthesis syn_ramstyle="distributed_ram" */;
    logic [7:0] emit5 [0:15] /* synthesis syn_ramstyle="distributed_ram" */;
    logic [7:0] emit6 [0:15] /* synthesis syn_ramstyle="distributed_ram" */;
    logic [7:0] emit7 [0:15] /* synthesis syn_ramstyle="distributed_ram" */;
    logic signed [11:0] aim [0:15] /* synthesis syn_ramstyle="distributed_ram" */;
    logic [3:0] source_r;
    logic [7:0] e_r [0:7];
    logic signed [11:0] e_aim_r;
    always_ff @(posedge clk) begin
        if (emit_we_i && ram_addr_i[2:0] == 3'd0) emit0[ram_addr_i[6:3]] <= ram_data_i;
        if (emit_we_i && ram_addr_i[2:0] == 3'd1) emit1[ram_addr_i[6:3]] <= ram_data_i;
        if (emit_we_i && ram_addr_i[2:0] == 3'd2) emit2[ram_addr_i[6:3]] <= ram_data_i;
        if (emit_we_i && ram_addr_i[2:0] == 3'd3) emit3[ram_addr_i[6:3]] <= ram_data_i;
        if (emit_we_i && ram_addr_i[2:0] == 3'd4) emit4[ram_addr_i[6:3]] <= ram_data_i;
        if (emit_we_i && ram_addr_i[2:0] == 3'd5) emit5[ram_addr_i[6:3]] <= ram_data_i;
        if (emit_we_i && ram_addr_i[2:0] == 3'd6) emit6[ram_addr_i[6:3]] <= ram_data_i;
        if (emit_we_i && ram_addr_i[2:0] == 3'd7) emit7[ram_addr_i[6:3]] <= ram_data_i;
        e_r <= '{emit0[source_r], emit1[source_r], emit2[source_r], emit3[source_r],
                 emit4[source_r], emit5[source_r], emit6[source_r], emit7[source_r]};
        if (aim_we_i) aim[aim_addr_i] <= aim_data_i;
        e_aim_r <= aim[source_r];
    end

    function automatic logic [7:0] new_cell(input logic [3:0] m, input logic [7:0] b, input logic [3:0] r);
        automatic logic [4:0] s = {1'b0, b[3:0]} + {1'b0, r & b[7:4]};
        return m == 4'd0 ? 8'd0 : {m, s[4] ? 4'd15 : s[3:0]};
    endfunction

    // xorshift64: one step for every block, and every word of a source.
    logic [63:0] rnd_r;
    logic        rnd_block_w, rnd_source_w;
    function automatic logic [63:0] rnd_next(input logic [63:0] v);
        v = v ^ (v << 13);
        v = v ^ (v >> 7);
        return v ^ (v << 17);
    endfunction
    always_ff @(posedge clk or negedge rst_n)
        if (!rst_n) rnd_r <= SEED;
        else if (rnd_block_w || rnd_source_w) rnd_r <= rnd_next(rnd_r);

    // ------------------------------------------------------------------
    // Eight rows of 80 words, a cell in 9 bits: the top one says it is new.

    logic [35:0] rows [0:1023] /* synthesis syn_ramstyle="block_ram" */;
    logic [9:0]  rd_addr_w, wr_addr_w;
    logic        wr_we_w;
    logic [35:0] wr_data_w, rd_q_r;
    always_ff @(posedge clk) begin
        if (wr_we_w) rows[wr_addr_w] <= wr_data_w;
        rd_q_r <= rows[rd_addr_w];
    end

    typedef enum logic [3:0] {
        V_IDLE, V_LOAD, V_BEATS, V_SOURCE, V_SOURCE2, V_SOURCE3, V_READ, V_CHANGE, V_NEXT, V_STEP, V_FLUSH,
        V_STORE, V_LOOK, V_TAKE, V_WRITE, V_MORE
    } state_t;
    state_t      state_r;
    logic signed [8:0] top_r;           // the row that came in first, 2i
    logic [6:0]  word_r;
    logic        second_r;              // the second of two rows
    logic [1:0]  step_r;
    logic [2:0]  beat_r;
    logic        rd_r, wr_r;
    logic [20:0] addr_r;
    logic [31:0] data_r;
    logic [3:0]  en_r;
    assign mem_if.rd = rd_r, mem_if.wr = wr_r, mem_if.addr = addr_r;
    assign mem_if.data = data_r, mem_if.byte_en = en_r;
    assign mem_if.burst = 1'b0, mem_if.burst8 = 1'b1;
    assign busy_o = state_r != V_IDLE;

    function automatic logic [20:0] row_addr(input logic [7:0] row);
        return BASE + {7'b0, row, 6'b0} + {9'b0, row, 4'b0};
    endfunction

    // The rows a step works on: 2i - s and the one below it.
    wire signed [8:0] pair_w = top_r - $signed({7'b0, step_r});
    wire         above_in_w = pair_w >= 0;
    wire         below_in_w = pair_w < 9'sd179;
    wire         pair_in_w = pair_w >= -9'sd1 && pair_w < 9'sd180;
    wire signed [8:0] store_w = top_r - 9'sd3 + $signed({8'b0, second_r});
    wire signed [8:0] load_w = top_r + $signed({8'b0, second_r});

    // ------------------------------------------------------------------
    // A source: is it on this row, and the words it covers.

    wire signed [12:0] rate_sum_w = $signed({5'b0, e_r[6]}) + 13'(e_aim_r);
    logic [7:0]  rate_r;
    logic [8:0]  left_r;
    logic [9:0]  right_r;
    logic        here_r;
    wire  [8:0]  below_w = {1'b0, load_w[7:0]} - {1'b0, e_r[2]};
    logic [35:0] changed_w;
    // The third copy of `born` serves the sources, and what dies in a step.
    logic [3:0]  dies_r;
    wire  [7:0]  born2_w = born[2][state_r == V_CHANGE ? e_r[5][7:4] : dies_r];
    always_comb begin
        changed_w = rd_q_r;
        for (int k = 0; k < 4; k++) begin
            automatic logic [9:0] x = {1'b0, word_r, 2'(k)};
            if (x >= {1'b0, left_r} && x < right_r && rnd_r[8*k +: 8] < rate_r &&
                (e_r[7][0] || rd_q_r[9*k + 4 +: 4] == 4'd0))
                changed_w[9*k +: 9] = {1'b1, e_r[7][1] ? new_cell(e_r[5][7:4], born2_w, rnd_r[32 + 4*k +: 4]) : e_r[5]};
        end
    end
    assign rnd_source_w = state_r == V_CHANGE;

    // ------------------------------------------------------------------
    // The steps, a block a clock.  Reading: the word of the row above, then
    // the same of the row below.  `read_r` counts clocks from a step's start.

    logic [8:0]  read_r;                // 2w: above, 2w + 1: below
    wire         reading_w = state_r == V_STEP && read_r < 9'd160;
    // Stage 0: words arrive.
    logic        q_above_r, q_below_r;
    logic [35:0] above_r;               // the row above's word, held a clock
    logic [35:0] hold_above_r, hold_below_r;
    logic [17:0] carry_r;               // {below, above}: cell 4w - 1
    logic        two_r;                 // the word's second block is next
    logic        tail_r;                // the block at the right edge
    logic [35:0] blk_r;                 // {d, c, b, a}, 9 bits each
    logic [3:0]  blk_in_r;
    logic        blk_go_r;
    wire  [8:0]  out_w = {1'b0, edge_i};
    wire         odd_w = step_r[1];
    wire  [35:0] qa_w = above_in_w ? above_r : {4{out_w}};
    wire  [35:0] qb_w = below_in_w ? rd_q_r : {4{out_w}};
    logic        first_r;               // the first word of a step
    logic [3:0]  drain_r;

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            {q_above_r, q_below_r, two_r, tail_r, blk_go_r, first_r} <= 6'b0;
        end else begin
            q_above_r <= reading_w && !read_r[0];
            q_below_r <= reading_w && read_r[0];
            two_r     <= q_below_r;
            tail_r    <= two_r && odd_w && read_r == 9'd161;
            blk_go_r  <= q_below_r || two_r || tail_r;
            if (state_r != V_STEP) first_r <= 1'b1;
            else if (q_below_r) first_r <= 1'b0;
        end
    end
    always_ff @(posedge clk) begin
        if (q_above_r) above_r <= rd_q_r;
        if (q_below_r) begin
            {hold_below_r, hold_above_r} <= {qb_w, qa_w};
            carry_r <= {qb_w[35:27], qa_w[35:27]};
            if (odd_w) begin
                blk_r <= {qb_w[8:0], first_r ? out_w : carry_r[17:9], qa_w[8:0], first_r ? out_w : carry_r[8:0]};
                blk_in_r <= {below_in_w, below_in_w && !first_r, above_in_w, above_in_w && !first_r};
            end else begin
                blk_r <= {qb_w[17:0], qa_w[17:0]};
                blk_in_r <= {{2{below_in_w}}, {2{above_in_w}}};
            end
        end else if (tail_r) begin
            blk_r <= {out_w, carry_r[17:9], out_w, carry_r[8:0]};
            blk_in_r <= {1'b0, below_in_w, 1'b0, above_in_w};
        end else begin
            blk_r <= odd_w ? {hold_below_r[26:9], hold_above_r[26:9]} : {hold_below_r[35:18], hold_above_r[35:18]};
            blk_in_r <= {{2{below_in_w}}, {2{above_in_w}}};
        end
    end
    assign rnd_block_w = blk_go_r;

    // Stage 1: what each cell is like.
    logic        go1_r, go2_r, go3_r, go4_r, go5_r, go6_r;
    logic [31:0] v1_r, v2_r, v3_r, v4_r, v5_r;
    logic [31:0] was1_r;                // what they were, kept until stage 5
    logic [3:0]  new1_r;
    logic [35:0] was [0:7] /* synthesis syn_ramstyle="distributed_ram" */;
    logic [2:0]  was_at_r;
    wire  [35:0] was5_w = was[was_at_r - 3'd4];
    always_ff @(posedge clk or negedge rst_n)
        if (!rst_n) was_at_r <= 3'd0; else was_at_r <= was_at_r + 3'd1;
    always_ff @(posedge clk) was[was_at_r] <= {new1_r, was1_r};
    logic [3:0]  in1_r, in2_r, in3_r, in4_r;
    logic [55:0] rnd1_r, rnd2_r, rnd3_r, rnd4_r, rnd5_r;
    logic [10:0] how_r [0:3];
    always_ff @(posedge clk or negedge rst_n)
        if (!rst_n) {go1_r, go2_r, go3_r, go4_r, go5_r, go6_r} <= 6'b0;
        else {go1_r, go2_r, go3_r, go4_r, go5_r, go6_r} <= {blk_go_r, go1_r, go2_r, go3_r, go4_r, go5_r};
    always_ff @(posedge clk) begin
        for (int k = 0; k < 4; k++) begin
            v1_r[8*k +: 8] <= blk_r[9*k +: 8];
            was1_r[8*k +: 8] <= blk_r[9*k +: 8];
            new1_r[k] <= blk_r[9*k + 8];
            how_r[k] <= {ready_ram[k][blk_r[9*k + 4 +: 4]], how[k][blk_r[9*k + 4 +: 4]]};
        end
        in1_r  <= blk_in_r;
        rnd1_r <= rnd_r[55:0];
    end

    // Stage 2: which two change places.
    logic [31:0] moved_w;
    always_comb begin
        automatic logic [3:0] w [0:3];
        automatic logic [3:0] moves, slides, flows, go, none;
        automatic logic can_l, can_r, down, up, across_t, across_b;
        for (int k = 0; k < 4; k++) begin
            w[k] = how_r[k][3:0];
            moves[k] = how_r[k][4];
            slides[k] = how_r[k][5];
            flows[k] = how_r[k][6];
            go[k] = rnd1_r[3:0] <= how_r[k][10:7];
            none[k] = v1_r[8*k + 4 +: 4] == 4'd0;
        end
        can_l = moves[0] && moves[2] && w[0] > w[2];
        can_r = moves[1] && moves[3] && w[1] > w[3];
        down = moves[0] && moves[3] && moves[1] && w[0] > w[3] && (none[0] ? slides[3] && go[3] : slides[0] && go[0]);
        up = moves[1] && moves[2] && moves[0] && w[1] > w[2] && (none[1] ? slides[2] && go[2] : slides[1] && go[1]);
        across_t = moves[0] && moves[1] && none[0] != none[1] &&
            (none[0] ? flows[1] && go[1] && w[1] > empty_weight_r : flows[0] && go[0] && w[0] > empty_weight_r);
        across_b = moves[2] && moves[3] && none[2] != none[3] &&
            (none[2] ? flows[3] && go[3] && w[3] < empty_weight_r : flows[2] && go[2] && w[2] < empty_weight_r);
        moved_w = v1_r;
        if (can_l || can_r) begin
            if (can_l && (none[0] ? go[2] : go[0])) {moved_w[23:16], moved_w[7:0]} = {v1_r[7:0], v1_r[23:16]};
            if (can_r && (none[1] ? go[3] : go[1])) {moved_w[31:24], moved_w[15:8]} = {v1_r[15:8], v1_r[31:24]};
        end else if (down) {moved_w[31:24], moved_w[7:0]} = {v1_r[7:0], v1_r[31:24]};
        else if (up)       {moved_w[23:16], moved_w[15:8]} = {v1_r[15:8], v1_r[23:16]};
        else begin
            if (across_t) moved_w[15:0] = {v1_r[7:0], v1_r[15:8]};
            if (across_b) moved_w[31:16] = {v1_r[23:16], v1_r[31:24]};
        end
    end
    // Which pair meets: a b, c d, a c or b d.
    function automatic logic [1:0] pair_p(input logic [1:0] n); return n == 2'd1 ? 2'd2 : n == 2'd3 ? 2'd1 : 2'd0; endfunction
    function automatic logic [1:0] pair_q(input logic [1:0] n); return n == 2'd0 ? 2'd1 : n == 2'd2 ? 2'd2 : 2'd3; endfunction
    always_ff @(posedge clk) begin
        v2_r <= moved_w;
        {in2_r, rnd2_r} <= {in1_r, rnd1_r};
    end

    // Stage 3: what they make of each other.
    logic [7:0] rule_p_r, rule_q_r;
    wire  [1:0] p2_w = pair_p(rnd2_r[5:4]), q2_w = pair_q(rnd2_r[5:4]);
    wire  [3:0] mp2_w = v2_r[8*p2_w + 4 +: 4], mq2_w = v2_r[8*q2_w + 4 +: 4];
    always_ff @(posedge clk) begin
        if (react_we_i) react0[ram_addr_i] <= ram_data_i;
        if (react_we_i) react1[ram_addr_i] <= ram_data_i;
        rule_p_r <= react0[{mp2_w, mq2_w}];
        rule_q_r <= react1[{mq2_w, mp2_w}];
        v3_r <= v2_r;
        {in3_r, rnd3_r} <= {in2_r, rnd2_r};
    end

    // Stage 4: done, if it is to be.
    function automatic logic fires(input logic [3:0] c, input logic [13:0] r);
        automatic logic [13:0] m = 14'((15'd1 << (4'd15 - c)) - 15'd1);
        return c != 4'd0 && (r & m) == 14'd0;
    endfunction
    wire  [1:0] p3_w = pair_p(rnd3_r[5:4]), q3_w = pair_q(rnd3_r[5:4]);
    wire        both3_w = in3_r[p3_w] && in3_r[q3_w];
    always_ff @(posedge clk) begin
        v4_r <= v3_r;
        if (both3_w && fires(rule_p_r[3:0], rnd3_r[19:6]))
            v4_r[8*p3_w +: 8] <= new_cell(rule_p_r[7:4], born[0][rule_p_r[7:4]], rnd3_r[37:34]);
        if (both3_w && fires(rule_q_r[3:0], rnd3_r[33:20]))
            v4_r[8*q3_w +: 8] <= new_cell(rule_q_r[7:4], born[1][rule_q_r[7:4]], rnd3_r[41:38]);
        {in4_r, rnd4_r} <= {in3_r, rnd3_r};
    end

    // Stages 5 and 6: one of the four grows older.
    logic       old_r;
    wire  [3:0] m4_w = v4_r[8*rnd4_r[43:42] + 4 +: 4];
    always_ff @(posedge clk) begin
        old_r  <= in4_r[rnd4_r[43:42]] && rnd4_r[51:44] < age_ram[m4_w];
        dies_r <= dies_ram[m4_w];
        v5_r   <= v4_r;
        rnd5_r <= rnd4_r;
    end
    logic [31:0] aged_w;
    wire  [7:0]  c5_w = v5_r[8*rnd5_r[43:42] +: 8];
    always_comb begin
        aged_w = v5_r;
        if (old_r) aged_w[8*rnd5_r[43:42] +: 8] = c5_w[3:0] != 4'd0 ? c5_w - 8'd1 :
            new_cell(dies_r, born2_w, rnd5_r[55:52]);
    end
    logic [35:0] done_r;
    always_ff @(posedge clk)
        for (int k = 0; k < 4; k++)
            done_r[9*k +: 9] <= {was5_w[32 + k] || aged_w[8*k +: 8] != was5_w[8*k +: 8], aged_w[8*k +: 8]};

    // Back into words, two blocks to one: the row above's is written at once,
    // the row below's the clock after.  In odd steps a word's last cell is the
    // next block's first.
    logic [17:0] half_a_r, half_b_r;    // the word's first two cells
    logic [8:0]  part_a_r, part_b_r;    // odd steps: its cell 0
    logic        which_r;               // the next block is a word's second
    logic [7:0]  back_r;                // the word that is next
    logic        put_b_r;
    logic [35:0] put_b_data_r;
    logic [6:0]  put_b_word_r;
    logic [35:0] whole_a_w, whole_b_w;
    logic        whole_w;
    // Odd steps: block n has cells 2n - 1 and 2n; a word ends with block 2w + 2.
    logic        any_r;                 // odd steps: the first block has gone by
    assign whole_w = go6_r && (odd_w ? any_r && !which_r : which_r);
    always_comb begin
        if (odd_w) begin
            whole_a_w = {done_r[8:0], half_a_r, part_a_r};
            whole_b_w = {done_r[26:18], half_b_r, part_b_r};
        end else begin
            whole_a_w = {done_r[17:0], half_a_r};
            whole_b_w = {done_r[35:18], half_b_r};
        end
    end
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            {which_r, put_b_r, any_r} <= 3'b0;
            back_r <= 8'd0;
        end else begin
            put_b_r <= whole_w;
            if (state_r == V_STEP && read_r == 9'd0) begin
                {which_r, any_r} <= 2'b0;
                back_r <= 8'd0;
            end else if (go6_r) begin
                which_r <= !which_r;
                any_r   <= 1'b1;
                if (whole_w) back_r <= back_r + 8'd1;
            end
        end
    end
    always_ff @(posedge clk) begin
        if (go6_r && (odd_w ? which_r : !which_r)) {half_b_r, half_a_r} <= done_r;
        if (go6_r && odd_w && !which_r) {part_b_r, part_a_r} <= {done_r[35:27], done_r[17:9]};
        if (whole_w) begin
            put_b_data_r <= whole_b_w;
            put_b_word_r <= back_r[6:0];
        end
    end

    // ------------------------------------------------------------------
    // The block RAM's two ports.

    always_comb begin
        case (state_r)
            V_STEP:  rd_addr_w = {pair_w[2:0] + {2'b0, read_r[0]}, read_r[7:1]};
            V_STORE, V_LOOK, V_TAKE, V_WRITE, V_MORE: rd_addr_w = {store_w[2:0], word_r};
            default: rd_addr_w = {load_w[2:0], word_r};
        endcase
        if (state_r == V_STEP || state_r == V_FLUSH) begin
            wr_we_w   = whole_w ? above_in_w : put_b_r && below_in_w;
            wr_addr_w = whole_w ? {pair_w[2:0], back_r[6:0]} : {pair_w[2:0] + 3'd1, put_b_word_r};
            wr_data_w = whole_w ? whole_a_w : put_b_data_r;
        end else if (state_r == V_CHANGE) begin
            wr_we_w   = 1'b1;
            wr_addr_w = {load_w[2:0], word_r};
            wr_data_w = changed_w;
        end else begin
            wr_we_w   = state_r == V_BEATS && mem_if.ready;
            wr_addr_w = {load_w[2:0], word_r};
            wr_data_w = {1'b0, mem_if.q[31:24], 1'b0, mem_if.q[23:16], 1'b0, mem_if.q[15:8], 1'b0, mem_if.q[7:0]};
        end
    end

    // ------------------------------------------------------------------
    // The pass.

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state_r  <= V_IDLE;
            top_r    <= 9'sd0;
            word_r   <= 7'd0;
            second_r <= 1'b0;
            step_r   <= 2'd0;
            beat_r   <= 3'd0;
            {rd_r, wr_r} <= 2'b0;
            addr_r   <= 21'd0;
            data_r   <= 32'd0;
            en_r     <= 4'd0;
            read_r   <= 9'd0;
            drain_r  <= 4'd0;
            source_r <= 4'd0;
            {rate_r, left_r, right_r, here_r} <= 28'd0;
        end else begin
            rd_r <= 1'b0;
            case (state_r)
                V_IDLE: if (start_i && run_i) begin
                    top_r    <= 9'sd0;
                    word_r   <= 7'd0;
                    second_r <= 1'b0;
                    step_r   <= 2'd0;
                    state_r  <= V_LOAD;
                end
                V_LOAD: begin
                    addr_r  <= row_addr(load_w[7:0]) + {14'b0, word_r};
                    rd_r    <= 1'b1;
                    beat_r  <= 3'd0;
                    state_r <= V_BEATS;
                end
                V_BEATS: if (mem_if.ready) begin
                    beat_r <= beat_r + 3'd1;
                    word_r <= word_r + 7'd1;
                    if (&beat_r) begin
                        state_r <= V_LOAD;
                        if (word_r == 7'd79) begin
                            word_r   <= 7'd0;
                            second_r <= !second_r;
                            source_r <= 4'd0;
                            if (second_r) state_r <= V_SOURCE;
                        end
                    end
                end
                // The sources, each on both rows in turn.
                V_SOURCE: state_r <= V_SOURCE2;             // reading it
                V_SOURCE2: begin
                    rate_r  <= rate_sum_w < 0 ? 8'd0 : rate_sum_w > 13'sd255 ? 8'd255 : rate_sum_w[7:0];
                    here_r  <= (e_r[6] != 8'd0 || e_aim_r > 0) && !below_w[8] && below_w[7:0] < e_r[4];
                    left_r  <= {e_r[1][0], e_r[0]};
                    right_r <= {1'b0, e_r[1][0], e_r[0]} + {2'b0, e_r[3]};
                    word_r  <= {e_r[1][0], e_r[0][7:2]};
                    state_r <= V_SOURCE3;
                end
                V_SOURCE3: state_r <= here_r && word_r < 7'd80 && {1'b0, word_r, 2'b0} < right_r ? V_READ : V_NEXT;
                V_READ:   state_r <= V_CHANGE;
                V_CHANGE: begin
                    word_r  <= word_r + 7'd1;
                    state_r <= V_SOURCE3;
                end
                V_NEXT: begin
                    source_r <= source_r + 4'd1;
                    state_r  <= V_SOURCE;
                    if (&source_r) begin
                        second_r <= !second_r;
                        if (second_r) begin
                            step_r  <= 2'd0;
                            read_r  <= 9'd0;
                            state_r <= V_STEP;
                        end
                    end
                end
                // 160 reads, the blocks they make, and what is under way.
                V_STEP: begin
                    if (!pair_in_w) state_r <= V_FLUSH;
                    read_r  <= read_r + 9'd1;
                    drain_r <= pair_in_w ? 4'd12 : 4'd0;
                    if (read_r == 9'd163) state_r <= V_FLUSH;
                end
                V_FLUSH: begin
                    drain_r <= drain_r - 4'd1;
                    if (drain_r == 4'd0) begin
                        step_r <= step_r + 2'd1;
                        read_r <= 9'd0;
                        word_r <= 7'd0;
                        second_r <= 1'b0;
                        state_r <= &step_r ? V_STORE : V_STEP;
                    end
                end
                // Two rows that all four steps are done with, what is new in them.
                V_STORE: state_r <= store_w < 0 || store_w > 9'sd179 ? V_MORE : V_LOOK;
                V_LOOK: state_r <= V_TAKE;
                V_TAKE: begin
                    addr_r <= row_addr(store_w[7:0]) + {14'b0, word_r};
                    data_r <= {rd_q_r[34:27], rd_q_r[25:18], rd_q_r[16:9], rd_q_r[7:0]};
                    en_r   <= {rd_q_r[35], rd_q_r[26], rd_q_r[17], rd_q_r[8]};
                    word_r <= word_r + 7'd1;
                    if (rd_q_r[35] || rd_q_r[26] || rd_q_r[17] || rd_q_r[8]) begin
                        wr_r    <= 1'b1;
                        state_r <= V_WRITE;
                    end else state_r <= word_r == 7'd79 ? V_MORE : V_LOOK;
                end
                V_WRITE: if (mem_if.ready) begin
                    wr_r    <= 1'b0;
                    state_r <= word_r == 7'd80 ? V_MORE : V_LOOK;
                end
                V_MORE: begin
                    word_r   <= 7'd0;
                    second_r <= !second_r;
                    state_r  <= V_STORE;
                    if (second_r) begin
                        top_r   <= top_r + 9'sd2;
                        step_r  <= 2'd0;
                        read_r  <= 9'd0;
                        state_r <= top_r == 9'sd182 ? V_IDLE : top_r >= 9'sd178 ? V_STEP : V_LOAD;
                    end
                end
                default: state_r <= V_IDLE;
            endcase
        end
    end

endmodule
