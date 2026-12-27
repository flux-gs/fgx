// The card's blitter: fills and copies rectangles of a picture page, 640x360
// or 1280x720, four pixels at a time.
//
// Software loads a 13-byte little-endian parameter packet:
//
//   0-1   destination x
//   2-3   destination y
//   4-5   width
//   6-7   height
//   8-9   source x
//   10-11 source y
//   12    fill color or transparent key
//
// A command byte then starts fill (1), copy (2), transparent copy (3) or a copy
// through the table (4), which makes byte b into the table's entry b: a rectangle
// copied so onto itself is darkened or tinted.  Its bits 4 and 5 are the source
// and destination pages.  Bit 15 of a y names the movable page in its stead, which
// begins where the software has said, and has 819 rows of 1280 or 1,024 of 640.
// A rectangle that is empty or leaves its page is refused.
//
// A copy reads a whole row into a row buffer, 8 words a read, then writes it,
// so a rectangle may be moved over itself sideways; moved down its own page it
// is taken from the bottom row up.  The surrounding framebuffer accepts writes
// when its queue has room and reads when no line of text is being fetched.

module indexed_framebuffer_blitter #(
    parameter logic [20:0] PAGE0_WORD_BASE = 21'h020000,    // 640x360
    parameter logic [20:0] PAGE1_WORD_BASE = 21'h030000,
    parameter logic [20:0] WIDE0_WORD_BASE = 21'h0C0000,    // 1280x720
    parameter logic [20:0] WIDE1_WORD_BASE = 21'h100000
) (
    input  logic        clk_i,
    input  logic        reset_n_i,
    input  logic        system_reset_n_i,
    input  logic        command_enable_i,
    input  logic        wide_i,
    input  logic [20:0] from_place_i,           // the movable page, to read
    input  logic [20:0] to_place_i,             //   and to write
    input  logic        same_place_i,

    input  logic        packet_reset_i,
    input  logic        packet_write_i,
    input  logic [7:0]  packet_data_i,
    input  logic        command_write_i,
    input  logic [7:0]  command_data_i,
    input  logic        error_clear_i,

    input  logic        table_we_i,             // the table, a byte
    input  logic [7:0]  table_addr_i,
    input  logic [7:0]  table_data_i,

    output logic        write_request_o,
    output logic [20:0] write_word_address_o,
    output logic [31:0] write_data_o,
    output logic [3:0]  write_byte_enable_o,
    input  logic        write_accept_i,

    output logic        read_request_o,         // 8 words
    output logic [20:0] read_word_address_o,
    input  logic        read_accept_i,
    input  logic        read_ready_i,
    input  logic [31:0] read_data_i,

    output logic        busy_o,
    output logic        error_o,
    output logic        read_inflight_o,
    output logic [3:0]  packet_index_o
);

    localparam logic [3:0] COMMAND_FILL        = 4'h1;
    localparam logic [3:0] COMMAND_COPY        = 4'h2;
    localparam logic [3:0] COMMAND_TRANSPARENT = 4'h3;
    localparam logic [3:0] COMMAND_TABLE       = 4'h4;
    localparam logic [3:0] PACKET_BYTE_COUNT   = 4'd13;

    typedef enum logic [3:0] {
        IDLE, SETUP1, SETUP2, ROW, READ, READ_WAIT, FIRST, SECOND, WRITE, NEXT_ROW, ABORT_WAIT
    } state_t;
    state_t state_r;

    logic [7:0]  packet_r [0:12];
    logic [3:0]  packet_index_r;
    logic        error_r;
    wire  [15:0] to_x_w = {packet_r[1], packet_r[0]},   to_y_w = {1'b0, packet_r[3][6:0], packet_r[2]};
    wire  [15:0] width_w = {packet_r[5], packet_r[4]},  height_w = {packet_r[7], packet_r[6]};
    wire  [15:0] from_x_w = {packet_r[9], packet_r[8]}, from_y_w = {1'b0, packet_r[11][6:0], packet_r[10]};
    wire         to_moved_w = packet_r[3][7], from_moved_w = packet_r[11][7];

    // The bounds, registered: the packet is complete many clocks before the
    // command arrives.
    wire [16:0] columns_w = wide_i ? 17'd1280 : 17'd640;
    wire [16:0] lines_w   = wide_i ? 17'd720 : 17'd360;
    wire [16:0] moved_lines_w = wide_i ? 17'd819 : 17'd1024;
    logic [16:0] to_right_r, to_bottom_r, from_right_r, from_bottom_r;
    logic to_fits_r, from_fits_r;
    always_ff @(posedge clk_i) begin
        to_right_r    <= {1'b0, to_x_w} + {1'b0, width_w};
        to_bottom_r   <= {1'b0, to_y_w} + {1'b0, height_w};
        from_right_r  <= {1'b0, from_x_w} + {1'b0, width_w};
        from_bottom_r <= {1'b0, from_y_w} + {1'b0, height_w};
        to_fits_r     <= width_w != 16'd0 && height_w != 16'd0 &&
                         to_right_r <= columns_w &&
                         to_bottom_r <= (to_moved_w ? moved_lines_w : lines_w);
        from_fits_r   <= from_right_r <= columns_w &&
                         from_bottom_r <= (from_moved_w ? moved_lines_w : lines_w);
    end

    wire [3:0] opcode_w = command_data_i[3:0];
    wire copy_w = opcode_w == COMMAND_COPY || opcode_w == COMMAND_TRANSPARENT || opcode_w == COMMAND_TABLE;
    wire command_valid_w = command_enable_i && state_r == IDLE &&
        packet_index_r == PACKET_BYTE_COUNT &&
        (opcode_w == COMMAND_FILL || copy_w) &&
        to_fits_r && (!copy_w || from_fits_r);

    logic        fill_r, transparent_r, table_r, wide_r, upward_r;
    logic [7:0]  color_r;
    logic [1:0]  pages_r, moved_r;              // destination, source
    logic [9:0]  rows_left_r;
    logic [10:0] width_less_one_r;
    logic [9:0]  from_row_r, to_row_r;
    logic [10:0] from_x_r, to_x_r;
    logic [19:0] from_r, to_r;                  // byte addresses of this row
    logic [19:0] from_last_r, to_last_r;
    logic [17:0] read_word_r, write_word_r;
    logic [2:0]  beat_r;

    function automatic logic [19:0] row_start(input logic [9:0] row, input logic wide);
        logic [20:0] x1280;                     // 1,023 rows of 640 are more than 19 bits
        x1280 = {1'b0, row, 10'b0} + {3'b0, row, 8'b0};
        return wide ? x1280[19:0] : x1280[20:1];
    endfunction
    wire [19:0] stride_w = wide_r ? 20'd1280 : 20'd640;

    function automatic logic [20:0] page_base(input logic wide, input logic page);
        return wide ? (page ? WIDE1_WORD_BASE : WIDE0_WORD_BASE)
                    : (page ? PAGE1_WORD_BASE : PAGE0_WORD_BASE);
    endfunction
    logic [20:0] from_base_r, to_base_r;

    // The row buffer, addressed by the low bits of the source word address.
    logic [31:0] row_buffer [0:511] /* synthesis syn_ramstyle="block_ram" */;
    logic [31:0] buffer_q_r, low_r;
    logic [8:0]  buffer_at_r;
    always_ff @(posedge clk_i) begin
        if (state_r == READ_WAIT && read_ready_i)
            row_buffer[{read_word_r[8:3], beat_r}] <= read_data_i;
        buffer_q_r <= row_buffer[buffer_at_r];
    end

    // Destination byte n comes from source byte n + (from - to).
    wire [19:0] apart_w = from_r - to_r;
    wire [63:0] pair_w = {buffer_q_r, low_r};
    wire [31:0] moved_w = 32'(pair_w >> {apart_w[1:0], 3'b000});

    // The table has one reader, so a word's four bytes go through it in turn.
    logic [7:0]  color_table [0:255] /* synthesis syn_ramstyle="block_ram" */;
    logic [7:0]  color_q_r;
    logic [2:0]  turn_r;                        // 0 to 4: byte 0's color comes in 1
    logic [31:0] colored_r;
    wire         colored_w = !table_r || turn_r == 3'd5;
    always_ff @(posedge clk_i) begin
        if (table_we_i) color_table[table_addr_i] <= table_data_i;
        color_q_r <= color_table[moved_w[8*turn_r[1:0] +: 8]];
        if (state_r != WRITE || (colored_w && room_w)) turn_r <= 3'd0;
        else if (!colored_w) turn_r <= turn_r + 3'd1;
        if (turn_r != 3'd0 && !colored_w) colored_r <= {color_q_r, colored_r[31:8]};
    end
    wire [31:0] data_w = fill_r ? {4{color_r}} : table_r ? colored_r : moved_w;
    logic [3:0] mask_w;
    always_comb
        for (int b = 0; b < 4; b++)
            mask_w[b] = !(write_word_r == to_r[19:2] && 2'(b) < to_r[1:0]) &&
                        !(write_word_r == to_last_r[19:2] && 2'(b) > to_last_r[1:0]) &&
                        !(transparent_r && data_w[8*b +: 8] == color_r);

    // A write waits in a register of its own, so the mask and the shifter do
    // not reach the queue in the same clock.
    logic pending_r;
    wire  room_w = !pending_r || write_accept_i;
    assign write_request_o = pending_r;

    assign read_request_o = state_r == READ;
    assign read_word_address_o = from_base_r + {3'b0, read_word_r[17:3], 3'b0};
    assign read_inflight_o = state_r == READ_WAIT || state_r == ABORT_WAIT;
    assign busy_o = state_r != IDLE || pending_r;
    assign error_o = error_r;
    assign packet_index_o = packet_index_r;

    always_ff @(posedge clk_i or negedge reset_n_i) begin
        if (!reset_n_i) begin
            state_r <= IDLE;
            packet_index_r <= 4'd0;
            error_r <= 1'b0;
            pending_r <= 1'b0;
            for (int i = 0; i < 13; i++) packet_r[i] <= 8'd0;
            {fill_r, transparent_r, table_r, wide_r, upward_r, color_r, pages_r, moved_r} <= '0;
            {rows_left_r, width_less_one_r, from_row_r, to_row_r, from_x_r, to_x_r} <= '0;
            {from_r, to_r, from_last_r, to_last_r, read_word_r, write_word_r, beat_r} <= '0;
            from_base_r <= PAGE0_WORD_BASE;
            to_base_r <= PAGE0_WORD_BASE;
            buffer_at_r <= 9'd0;
            low_r <= 32'd0;
            write_word_address_o <= 21'd0;
            write_data_o <= 32'd0;
            write_byte_enable_o <= 4'd0;
        end else if (!system_reset_n_i) begin
            // A read that is out must be let finish.
            packet_index_r <= 4'd0;
            error_r <= 1'b0;
            pending_r <= 1'b0;
            if (read_inflight_o) begin
                state_r <= ABORT_WAIT;
                if (read_ready_i) begin
                    beat_r <= beat_r + 3'd1;
                    if (&beat_r) state_r <= IDLE;
                end
            end else
                state_r <= IDLE;
        end else begin
            if (error_clear_i) error_r <= 1'b0;
            if (packet_reset_i) packet_index_r <= 4'd0;
            if (packet_write_i) begin
                if (packet_index_r < PACKET_BYTE_COUNT) begin
                    packet_r[packet_index_r] <= packet_data_i;
                    packet_index_r <= packet_index_r + 4'd1;
                end else
                    error_r <= 1'b1;
            end
            if (command_write_i && !command_valid_w) error_r <= 1'b1;
            if (write_accept_i) pending_r <= 1'b0;

            case (state_r)
                IDLE: if (command_write_i && command_valid_w) begin
                    fill_r        <= !copy_w;
                    transparent_r <= opcode_w == COMMAND_TRANSPARENT;
                    table_r       <= opcode_w == COMMAND_TABLE;
                    wide_r        <= wide_i;
                    color_r       <= packet_r[12];
                    pages_r       <= command_data_i[5:4];
                    moved_r       <= {to_moved_w, from_moved_w};
                    // Down the same page: from the bottom row up.
                    upward_r      <= copy_w && to_moved_w == from_moved_w &&
                                     (to_moved_w ? same_place_i : command_data_i[5] == command_data_i[4]) &&
                                     to_y_w[9:0] > from_y_w[9:0];
                    width_less_one_r <= width_w[10:0] - 11'd1;
                    rows_left_r   <= height_w[9:0] - 10'd1;
                    from_x_r      <= from_x_w[10:0];
                    to_x_r        <= to_x_w[10:0];
                    from_row_r    <= from_y_w[9:0];
                    to_row_r      <= to_y_w[9:0];
                    state_r       <= SETUP1;
                end
                SETUP1: begin
                    if (upward_r) begin
                        from_row_r <= from_row_r + rows_left_r;
                        to_row_r   <= to_row_r + rows_left_r;
                    end
                    from_base_r <= moved_r[0] ? from_place_i : page_base(wide_r, pages_r[0]);
                    to_base_r   <= moved_r[1] ? to_place_i : page_base(wide_r, pages_r[1]);
                    state_r <= SETUP2;
                end
                SETUP2: begin
                    from_r  <= row_start(from_row_r, wide_r) + {9'b0, from_x_r};
                    to_r    <= row_start(to_row_r, wide_r) + {9'b0, to_x_r};
                    state_r <= ROW;
                end
                ROW: begin
                    from_last_r  <= from_r + {9'b0, width_less_one_r};
                    to_last_r    <= to_r + {9'b0, width_less_one_r};
                    read_word_r  <= {from_r[19:5], 3'b0};
                    write_word_r <= to_r[19:2];
                    beat_r       <= 3'd0;
                    state_r      <= fill_r ? WRITE : READ;
                end
                READ: if (read_accept_i) state_r <= READ_WAIT;
                READ_WAIT: if (read_ready_i) begin
                    beat_r <= beat_r + 3'd1;
                    if (&beat_r) begin
                        read_word_r <= read_word_r + 18'd8;
                        if (read_word_r[17:3] == from_last_r[19:5]) begin
                            // The source word that holds the byte for the
                            // destination word's first lane.
                            buffer_at_r <= 9'(({to_r[19:2], 2'b00} + apart_w) >> 2);
                            state_r     <= FIRST;
                        end else
                            state_r <= READ;
                    end
                end
                // Two words are needed for each written; the second serves
                // again as the first of the next.
                FIRST: begin
                    buffer_at_r <= buffer_at_r + 9'd1;
                    state_r     <= SECOND;
                end
                SECOND: begin
                    low_r   <= buffer_q_r;
                    state_r <= WRITE;
                end
                WRITE: if (room_w && colored_w) begin
                    pending_r            <= mask_w != 4'd0;
                    write_word_address_o <= to_base_r + {3'b0, write_word_r};
                    write_data_o         <= data_w;
                    write_byte_enable_o  <= mask_w;
                    write_word_r         <= write_word_r + 18'd1;
                    buffer_at_r          <= buffer_at_r + 9'd1;
                    if (write_word_r == to_last_r[19:2]) state_r <= NEXT_ROW;
                    else if (!fill_r) state_r <= SECOND;
                end
                NEXT_ROW: begin
                    rows_left_r <= rows_left_r - 10'd1;
                    from_r      <= upward_r ? from_r - stride_w : from_r + stride_w;
                    to_r        <= upward_r ? to_r - stride_w : to_r + stride_w;
                    state_r     <= rows_left_r == 10'd0 ? IDLE : ROW;
                end
                ABORT_WAIT: if (read_ready_i) begin
                    beat_r <= beat_r + 3'd1;
                    if (&beat_r) state_r <= IDLE;
                end
                default: state_r <= IDLE;
            endcase
        end
    end

endmodule
