// The IIgs's way to the card's microcontroller: a request of up to 2,048
// bytes goes out on a UART, one answer comes back, and events come whenever
// the far end has one.
//
//          read                                   write
//   $C0B1  next byte of the answer                next byte of the request
//   $C0B5  7 a byte of the answer to read         $01 send the request
//          6 far end present                      $02 drop both buffers and
//          5 busy   4 error                           any error
//          3 an event waits   0 always 1          $04 drop the event
//   $C0BF  next byte of the oldest event, 8 in all
//
// On the wire, both ways, 8N1 at 2,000,000 baud:
//
//   $A5  length low  length high  payload  CRC low  CRC high
//
// with CRC-16/CCITT-FALSE over the length and the payload; and from the far
// end alone, between frames, $5A, a type, 7 bytes, and a byte that brings the
// sum of the ten to 0.  Type 0 says the far end is there and is not queued.
// What a payload holds is not looked at.
//
// Between frames too there may be sound for card_sound: $C3 and 256 bytes.  The
// same byte, $C3, goes the other way between requests to ask for as much.
//
// A frame that has begun is always followed to its end, in both directions,
// so that what comes after it is not taken for part of it.  A request dropped
// while it goes out is finished with a wrong CRC, for the far end to throw
// away; an answer dropped while it comes in is read past.  Apple reset drops
// everything, in the same way.
//
// A read with nothing to give returns 0 and moves nothing.

module card_mailbox #(
    parameter int TICK_BITS    = 20,        // a tick is 2^20 clocks, 19 ms
    parameter int ANSWER_TICKS = 516,       // 10 s without an answer: an error
    parameter int HERE_TICKS   = 79,        // 1.5 s without an event: not there
    parameter int GAP_BITS     = 4          // 2^4 ticks, 0.3 s, without a
                                            // byte: the frame was cut off.
                                            // USB can stall one for a while
) (
    input  logic        clk,                // 54 MHz
    input  logic        rst_n,
    input  logic        system_reset_n_i,   // Apple reset
    input  logic        access_i,           // the register window is open

    a2bus_if.slave      a2bus_if,
    output logic [7:0]  data_o,
    output logic        rd_en_o,

    output logic [7:0]  sound_data_o,
    output logic        sound_valid_o,
    output logic        sound_start_o,
    output logic        sound_end_o,        // with the last byte
    input  logic        sound_want_i,
    output logic        sound_asked_o,

    output logic        uart_tx_o,
    input  logic        uart_rx_i
);

    localparam logic [15:0] DATA_ADDR  = 16'hC0B1;
    localparam logic [15:0] STAT_ADDR  = 16'hC0B5;
    localparam logic [15:0] EVENT_ADDR = 16'hC0BF;

    localparam logic [7:0]  FRAME_MARK = 8'hA5;
    localparam logic [7:0]  EVENT_MARK = 8'h5A;
    localparam logic [7:0]  SOUND_MARK = 8'hC3;
    localparam logic [11:0] BUFFER     = 12'd2048;

    // Both timers count up from here to the top bit.
    localparam int ANSWER_BITS = $clog2(ANSWER_TICKS);
    localparam int HERE_BITS   = $clog2(HERE_TICKS);
    localparam logic [ANSWER_BITS:0] ANSWER_START =
        (ANSWER_BITS+1)'((1 << ANSWER_BITS) - ANSWER_TICKS);
    localparam logic [HERE_BITS:0] HERE_START =
        (HERE_BITS+1)'((1 << HERE_BITS) - HERE_TICKS);
    localparam logic [HERE_BITS:0] NOT_HERE = (HERE_BITS+1)'(1 << HERE_BITS);

    // CRC-16, poly $1021, high bit first, a byte at a time.
    function automatic logic [15:0] crc_next(
        input logic [15:0] crc,
        input logic [7:0]  data
    );
        logic [7:0] x;
        x = crc[15:8] ^ data;
        x = x ^ {4'd0, x[7:4]};
        return {crc[7:0], 8'd0} ^ {x[3:0], 12'd0} ^ {3'd0, x, 5'd0} ^
            {8'd0, x};
    endfunction

    // Reset is taken at once and let go on the clock, for one clock more than
    // rst_n, so that everything below can use it as an ordinary input: a
    // register here has either an asynchronous reset or a synchronous clear,
    // and most of these need the clear.
    logic reset_r;
    always_ff @(posedge clk or negedge rst_n)
        if (!rst_n) reset_r <= 1'b1;
        else        reset_r <= 1'b0;

    // Equality, two bits to a lookup table.  Written ==, it is built of carry
    // cells, at twice the size.
    function automatic logic same(input logic [11:0] a, input logic [11:0] b);
        same = 1'b1;
        for (int k = 0; k < 12; k += 2)
            if (a[k +: 2] != b[k +: 2]) same = 1'b0;
    endfunction

    // ------------------------------------------------------------------
    // The bus.  apple_bus takes data_o early in phi0 and data_in_strobe
    // comes after that, so a read notes at the strobe what it read, and the
    // byte is moved past when phi0 ends.  The status and whether there is a
    // byte to read change only outside phi0: a read that returned nothing
    // cannot use up a byte that arrived during it.

    wire selected_w = access_i && a2bus_if.phi0 && !a2bus_if.m2sel_n &&
        ((a2bus_if.addr == DATA_ADDR) ||
         (a2bus_if.addr == STAT_ADDR) ||
         (a2bus_if.addr == EVENT_ADDR));
    wire write_w = selected_w && !a2bus_if.rw_n && a2bus_if.data_in_strobe;
    wire read_w  = selected_w && a2bus_if.rw_n && a2bus_if.data_in_strobe;
    wire command_w = write_w && (a2bus_if.addr == STAT_ADDR);

    assign rd_en_o = selected_w && a2bus_if.rw_n;

    logic       busy_r, error_r;
    logic [4:0] status_r;                   // bits 7-3
    logic [7:0] answer_q_r, event_q_r;
    wire        answer_more_w = status_r[4];
    wire        event_more_w  = status_r[0];

    // The bytes are 0 unless it is their address, two bits of which tell the
    // three apart.  The address is there well before phi0, let alone the
    // moment data_o is taken.
    wire answer_read_w = answer_more_w && !a2bus_if.addr[2];
    wire event_read_w  = event_more_w && a2bus_if.addr[3];
    wire status_read_w = a2bus_if.addr[3:2] == STAT_ADDR[3:2];
    assign data_o = answer_q_r | event_q_r |
        ({status_r, 3'b001} & {8{status_read_w}});

    // ------------------------------------------------------------------
    // The two buffers, a block RAM each, and the queue of 8 events.

    logic [7:0] request_mem [0:2047] /* synthesis syn_ramstyle="block_ram" */;
    logic [7:0] answer_mem  [0:2047] /* synthesis syn_ramstyle="block_ram" */;
    logic [7:0] event_mem   [0:63]   /* synthesis syn_ramstyle="distributed_ram" */;

    logic [11:0] request_count_r;           // bytes written for the next send
    logic [11:0] tx_addr_r;
    logic [7:0]  request_q_r;
    wire request_we_w = write_w && (a2bus_if.addr == DATA_ADDR) &&
        !busy_r && !request_count_r[11];

    always_ff @(posedge clk) begin
        if (request_we_w) request_mem[request_count_r[10:0]] <= a2bus_if.data;
        request_q_r <= request_mem[tx_addr_r[10:0]];
    end

    logic [7:0]  rx_data_w;
    logic [11:0] rx_count_r;                // bytes of the payload received
    logic [11:0] answer_end_r;              // length of a good answer, or 0
    logic [11:0] answer_addr_r;             // bytes of it read
    logic        answer_we_w;

    always_ff @(posedge clk) begin
        if (answer_we_w) answer_mem[rx_count_r[10:0]] <= rx_data_w;
        if (!answer_read_w) answer_q_r <= 8'd0;
        else                answer_q_r <= answer_mem[answer_addr_r[10:0]];
    end

    logic [3:0] event_in_r, event_out_r;    // events, and one bit more
    logic [2:0] event_pos_r;                // the byte to read
    logic [3:0] event_byte_r;               // the byte to receive; 8 is the sum
    logic       event_we_w;
    wire event_same_w  = same({9'd0, event_in_r[2:0]}, {9'd0, event_out_r[2:0]});
    wire event_waits_w = !event_same_w || (event_in_r[3] != event_out_r[3]);
    wire event_full_w  = event_same_w && (event_in_r[3] != event_out_r[3]);

    always_ff @(posedge clk) begin
        if (event_we_w) event_mem[{event_in_r[2:0], event_byte_r[2:0]}] <= rx_data_w;
        if (!event_read_w) event_q_r <= 8'd0;
        else               event_q_r <= event_mem[{event_out_r[2:0], event_pos_r}];
    end

    // ------------------------------------------------------------------

    logic       rx_valid_w, rx_error_w;
    logic [7:0] tx_data_w;
    logic       tx_valid_w, tx_ready_w;

    card_uart uart (
        .clk(clk),
        .reset_i(reset_r),
        .rx_i(uart_rx_i),
        .rx_data_o(rx_data_w),
        .rx_valid_o(rx_valid_w),
        .rx_error_o(rx_error_w),
        .tx_o(uart_tx_o),
        .tx_data_i(tx_data_w),
        .tx_valid_i(tx_valid_w),
        .tx_ready_o(tx_ready_w)
    );

    // ------------------------------------------------------------------
    // Sending.  tx_len_r belongs to the frame on the wire, so the next
    // request can be written while a dropped one is finished.

    typedef enum logic [2:0] {
        TX_IDLE, TX_MARK, TX_LEN_LO, TX_LEN_HI, TX_DATA, TX_CRC_LO, TX_CRC_HI,
        TX_WANT
    } tx_state_t;
    tx_state_t   tx_state_r;
    logic [11:0] tx_len_r;
    logic [15:0] tx_crc_r;
    logic        tx_wait_r;                 // a request not begun yet
    logic        tx_spoil_r;                // this one was dropped

    wire tx_end_w = (tx_state_r == TX_DATA) && same(tx_addr_r, tx_len_r);
    assign tx_valid_w = (tx_state_r != TX_IDLE) && !tx_end_w;

    always_comb begin
        case (tx_state_r)
            TX_LEN_LO: tx_data_w = tx_len_r[7:0];
            TX_LEN_HI: tx_data_w = {4'd0, tx_len_r[11:8]};
            TX_DATA:   tx_data_w = request_q_r;
            TX_CRC_LO: tx_data_w = {tx_crc_r[7:1], tx_crc_r[0] ^ tx_spoil_r};
            TX_CRC_HI: tx_data_w = {tx_crc_r[15:9], tx_crc_r[8] ^ tx_spoil_r};
            TX_WANT:   tx_data_w = SOUND_MARK;
            default:   tx_data_w = FRAME_MARK;
        endcase
    end
    assign sound_asked_o = (tx_state_r == TX_WANT) && tx_ready_w;

    // ------------------------------------------------------------------
    // Receiving.  RX_QUIET follows a length that cannot be, or a byte with no
    // stop bit: where the frame ends is not known, so everything is passed
    // over until no byte has come for 2 to 4 byte times.  That is less than
    // the shortest request takes to send, so the answer to the next request is
    // not missed.

    typedef enum logic [2:0] {
        RX_HUNT, RX_LEN_LO, RX_LEN_HI, RX_DATA, RX_CRC_LO, RX_CRC_HI,
        RX_EVENT, RX_QUIET
    } rx_state_t;
    rx_state_t   rx_state_r;
    logic [11:0] rx_len_r;
    logic [15:0] rx_crc_r;
    logic        rx_crc_bad_r;
    logic        rx_wanted_r;               // this frame is the answer
    logic [7:0]  rx_sum_r;
    logic        event_keep_r;              // there was room for this event
    logic [1:0]  rx_quiet_r;                // units of 2^9 clocks since a byte
    logic [GAP_BITS:0] rx_gap_r;            // ticks since a byte

    // Sound is taken in RX_HUNT: this many of its bytes less one are to come.
    logic       sound_r;
    logic [7:0] sound_left_r;
    assign sound_data_o  = rx_data_w;
    assign sound_valid_o = rx_valid_w && sound_r;
    assign sound_end_o   = sound_valid_o && (sound_left_r == 8'd0);
    assign sound_start_o = rx_valid_w && !sound_r && (rx_state_r == RX_HUNT) &&
        (rx_data_w == SOUND_MARK);

    wire [11:0] rx_length_w = {rx_data_w[3:0], rx_len_r[7:0]};
    wire rx_length_bad_w = (rx_data_w[7:4] != 4'd0) ||
        (rx_length_w > BUFFER) || (rx_length_w == 12'd0);

    assign answer_we_w = rx_valid_w && (rx_state_r == RX_DATA) && rx_wanted_r;
    assign event_we_w  = rx_valid_w && (rx_state_r == RX_EVENT) &&
        event_keep_r && !event_byte_r[3];

    // ------------------------------------------------------------------

    logic [TICK_BITS-1:0] tick_r;
    logic                 quiet_pulse_r, tick_pulse_r;
    logic [ANSWER_BITS:0] wait_r;           // ticks since the request went out
    logic [HERE_BITS:0]   here_r;           // ticks since an event
    logic                 answer_taken_r, event_taken_r;

    // An answer can begin only when all of the request has gone.  One that
    // comes sooner is for a request that was dropped.
    wire waiting_w = busy_r && !tx_wait_r &&
        ((tx_state_r == TX_IDLE) || (tx_state_r == TX_WANT));
    wire send_w = command_w && a2bus_if.data[0] && !a2bus_if.data[1] &&
        !busy_r && (request_count_r != 12'd0);
    wire drop_w = !system_reset_n_i || (command_w && a2bus_if.data[1]);

    always_ff @(posedge clk) begin
        if (reset_r) begin
            busy_r          <= 1'b0;
            error_r         <= 1'b0;
            status_r        <= 5'd0;
            request_count_r <= 12'd0;
            rx_count_r      <= 12'd0;
            answer_end_r    <= 12'd0;
            answer_addr_r   <= 12'd0;
            answer_taken_r  <= 1'b0;
            event_taken_r   <= 1'b0;
            event_in_r      <= 4'd0;
            event_out_r     <= 4'd0;
            event_pos_r     <= 3'd0;
            event_byte_r    <= 4'd0;
            event_keep_r    <= 1'b0;
            tx_state_r      <= TX_IDLE;
            tx_addr_r       <= 12'd0;
            tx_len_r        <= 12'd0;
            tx_crc_r        <= 16'd0;
            tx_wait_r       <= 1'b0;
            tx_spoil_r      <= 1'b0;
            rx_state_r      <= RX_HUNT;
            rx_len_r        <= 12'd0;
            rx_crc_r        <= 16'd0;
            rx_crc_bad_r    <= 1'b0;
            rx_wanted_r     <= 1'b0;
            rx_sum_r        <= 8'd0;
            rx_quiet_r      <= 2'd0;
            rx_gap_r        <= '0;
            sound_r         <= 1'b0;
            sound_left_r    <= 8'd0;
            tick_r          <= '0;
            quiet_pulse_r   <= 1'b0;
            tick_pulse_r    <= 1'b0;
            wait_r          <= ANSWER_START;
            here_r          <= NOT_HERE;
        end else begin
            tick_r        <= tick_r + 1'b1;
            quiet_pulse_r <= &tick_r[8:0];
            tick_pulse_r  <= &tick_r;

            // What the bus sees.
            if (!a2bus_if.phi0) begin
                status_r <= {!same(answer_addr_r, answer_end_r), !here_r[HERE_BITS],
                    busy_r, error_r, event_waits_w};
                if (answer_taken_r) answer_addr_r <= answer_addr_r + 12'd1;
                if (event_taken_r) event_pos_r <= event_pos_r + 3'd1;
                answer_taken_r <= 1'b0;
                event_taken_r  <= 1'b0;
            end
            if (read_w) begin
                answer_taken_r <= answer_more_w && (a2bus_if.addr == DATA_ADDR);
                event_taken_r  <= event_more_w && (a2bus_if.addr == EVENT_ADDR);
            end

            // Send.
            if (tx_state_r == TX_IDLE) begin
                tx_addr_r  <= 12'd0;
                tx_crc_r   <= 16'hFFFF;
                tx_spoil_r <= 1'b0;
                if (tx_wait_r) begin
                    tx_wait_r  <= 1'b0;
                    tx_len_r   <= request_count_r;
                    tx_state_r <= TX_MARK;
                end else if (sound_want_i) begin
                    tx_state_r <= TX_WANT;
                end
            end else if (tx_end_w) begin
                tx_state_r <= TX_CRC_LO;
            end else if (tx_ready_w) begin
                if (tx_state_r != TX_MARK) tx_crc_r <= crc_next(tx_crc_r, tx_data_w);
                case (tx_state_r)
                    TX_MARK:   tx_state_r <= TX_LEN_LO;
                    TX_LEN_LO: tx_state_r <= TX_LEN_HI;
                    TX_LEN_HI: tx_state_r <= TX_DATA;
                    TX_DATA:   tx_addr_r  <= tx_addr_r + 12'd1;
                    TX_CRC_LO: begin
                        tx_crc_r   <= tx_crc_r;
                        tx_state_r <= TX_CRC_HI;
                    end
                    default:   tx_state_r <= TX_IDLE;
                endcase
            end

            // Receive.
            if (quiet_pulse_r) rx_quiet_r <= rx_quiet_r + 2'd1;
            if (tick_pulse_r) rx_gap_r <= rx_gap_r + 1'b1;
            if (rx_valid_w || rx_error_w) begin
                rx_quiet_r <= 2'd0;
                rx_gap_r   <= '0;
            end

            if (tick_pulse_r && !here_r[HERE_BITS]) here_r <= here_r + 1'b1;

            if (rx_state_r == RX_HUNT) begin
                rx_crc_r     <= 16'hFFFF;
                rx_crc_bad_r <= 1'b0;
                rx_sum_r     <= EVENT_MARK;
                event_byte_r <= 4'd0;
            end

            if (rx_state_r == RX_HUNT)
                rx_count_r <= 12'd0;
            else if (rx_valid_w && rx_state_r == RX_DATA)
                rx_count_r <= rx_count_r + 12'd1;

            if (sound_start_o) begin
                sound_r      <= 1'b1;
                sound_left_r <= 8'd255;
            end else if (sound_valid_o) begin
                sound_left_r <= sound_left_r - 8'd1;
                if (sound_end_o) sound_r <= 1'b0;
            end else if (rx_error_w || rx_gap_r[GAP_BITS]) begin
                sound_r <= 1'b0;
            end

            if (rx_error_w) begin
                if (rx_state_r != RX_HUNT || sound_r) rx_state_r <= RX_QUIET;
                if (rx_wanted_r) begin
                    error_r <= 1'b1;
                    busy_r  <= 1'b0;
                end
                rx_wanted_r <= 1'b0;
            end else if (rx_valid_w && !sound_r) begin
                case (rx_state_r)
                    RX_HUNT: begin
                        if (rx_data_w == FRAME_MARK) begin
                            rx_state_r  <= RX_LEN_LO;
                            rx_wanted_r <= waiting_w;
                        end else if (rx_data_w == EVENT_MARK) begin
                            rx_state_r   <= RX_EVENT;
                            event_keep_r <= !event_full_w;
                        end
                    end
                    RX_LEN_LO: begin
                        rx_len_r[7:0] <= rx_data_w;
                        rx_crc_r      <= crc_next(rx_crc_r, rx_data_w);
                        rx_state_r    <= RX_LEN_HI;
                    end
                    RX_LEN_HI: begin
                        rx_len_r[11:8] <= rx_data_w[3:0];
                        rx_crc_r       <= crc_next(rx_crc_r, rx_data_w);
                        rx_state_r     <= RX_DATA;
                        if (rx_length_bad_w) begin
                            rx_state_r  <= RX_QUIET;
                            rx_wanted_r <= 1'b0;
                            if (rx_wanted_r) begin
                                error_r <= 1'b1;
                                busy_r  <= 1'b0;
                            end
                        end
                    end
                    RX_DATA: rx_crc_r <= crc_next(rx_crc_r, rx_data_w);
                    RX_CRC_LO: begin
                        rx_crc_bad_r <= !same({4'd0, rx_data_w}, {4'd0, rx_crc_r[7:0]});
                        rx_state_r   <= RX_CRC_HI;
                    end
                    RX_CRC_HI: begin
                        rx_state_r  <= RX_HUNT;
                        rx_wanted_r <= 1'b0;
                        if (rx_wanted_r) begin
                            busy_r <= 1'b0;
                            if (rx_crc_bad_r || !same({4'd0, rx_data_w}, {4'd0, rx_crc_r[15:8]}))
                                error_r <= 1'b1;
                            else
                                answer_end_r <= rx_len_r;
                        end
                    end
                    RX_EVENT: begin
                        rx_sum_r     <= rx_sum_r + rx_data_w;
                        event_byte_r <= event_byte_r + 4'd1;
                        // Type 0 says only that the far end is there.
                        if (event_byte_r == 4'd0 && rx_data_w == 8'd0)
                            event_keep_r <= 1'b0;
                        if (event_byte_r[3]) begin
                            rx_state_r <= RX_HUNT;
                            if (rx_sum_r + rx_data_w == 8'd0) begin
                                here_r <= HERE_START;
                                if (event_keep_r) event_in_r <= event_in_r + 4'd1;
                            end
                        end
                    end
                    default: ;
                endcase
            end else if (rx_state_r == RX_DATA && same(rx_count_r, rx_len_r)) begin
                rx_state_r <= RX_CRC_LO;
            end else if (rx_gap_r[GAP_BITS] || (rx_state_r == RX_QUIET && rx_quiet_r[1])) begin
                rx_state_r  <= RX_HUNT;
                rx_wanted_r <= 1'b0;
            end

            // An answer that has begun is given the time to finish.
            if (!waiting_w) begin
                wait_r <= ANSWER_START;
            end else if (!rx_wanted_r) begin
                if (tick_pulse_r) wait_r <= wait_r + 1'b1;
                if (wait_r[ANSWER_BITS]) begin
                    error_r     <= 1'b1;
                    busy_r      <= 1'b0;
                    rx_wanted_r <= 1'b0;
                end
            end

            // Commands, over anything above.
            if (drop_w || (tx_wait_r && tx_state_r == TX_IDLE))
                request_count_r <= 12'd0;
            else if (request_we_w)
                request_count_r <= request_count_r + 12'd1;
            if (send_w) begin
                busy_r         <= 1'b1;
                tx_wait_r      <= 1'b1;
                error_r        <= 1'b0;
                answer_end_r   <= 12'd0;
                answer_addr_r  <= 12'd0;
            end
            if (command_w && a2bus_if.data[2] && event_waits_w) begin
                event_out_r <= event_out_r + 4'd1;
                event_pos_r <= 3'd0;
            end
            if (drop_w) begin
                busy_r          <= 1'b0;
                error_r         <= 1'b0;
                tx_wait_r       <= 1'b0;
                answer_end_r    <= 12'd0;
                answer_addr_r   <= 12'd0;
                answer_taken_r  <= 1'b0;
                rx_wanted_r     <= 1'b0;
                tx_spoil_r      <= tx_wait_r || (tx_state_r != TX_IDLE);
            end
            if (!system_reset_n_i) begin
                event_in_r    <= 4'd0;
                event_out_r   <= 4'd0;
                event_pos_r   <= 3'd0;
                event_taken_r <= 1'b0;
                event_keep_r  <= 1'b0;
                here_r        <= NOT_HERE;
            end
        end
    end

endmodule
