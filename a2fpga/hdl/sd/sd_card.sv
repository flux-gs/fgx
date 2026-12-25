// The Tang Nano 20K's SD card slot, as a disk for the IIgs.
//
// Registers, through the register file's index ($C0B7, $C0BC) and data ($C0BD):
//
//   $0500  write: 0 chip select, 1-2 clock (0: 422 kHz, 1: 13.5 MHz, 2: 27 MHz),
//                 3 the card is addressed by bytes, 4 the card is set up.
//          read:  the same
//   $0501  write: a byte to the card, with nothing else going on.  read: the byte
//          that came back for it
//   $0502  the sector, 4 bytes, low first
//   $0506  write: 1 read, 2 write, 4 finish everything and leave the card idle, 8 read
//          $0509's number of sectors to the card's own memory
//   $0507  read:  7 wait  6 error  5-4 zero  3 a raw byte is on its way
//                 2 sectors or the card's own work not finished
//                 1-0 zero.  The index stays here.
//   $0508  read:  what the error was: 1 no answer, 2 refused, 3 no data in time,
//                 4 an error instead of data, 5 checksum, 6 a write refused,
//                 7 busy too long.  The next command clears it.
//   $0509  how many sectors 8 is for, 0 for 256; read: how many are left
//
// After a read or a write command $0507 says wait until there is a sector to take
// or room for one.  Then 512 bytes go through $C0B2 and $C0B3, either of them, so that
// 16-bit accesses take two in a row.  Those two addresses are this module's from the
// command until the last byte.
//
// Setting the card up is the program's work, with raw bytes.  After that:
//
// A READ OPENS A STREAM (CMD18) that goes on into 4 buffers after the sector asked for.
// Who reads on finds the next one there.  Another sector ends the stream.
//
// TO THE CARD'S MEMORY the sectors go without the IIgs, four bytes at a time, as if they
// had been written to $C0B2: to where the picture's pointer is, which has to be a multiple
// of four and moves on with them.  $0507 says wait until the last has gone there, or an
// error.  After an error the pointer has moved by the sectors that were good.
//
// A WRITE GOES INTO A QUEUE OF 2, and to the card in one stream (CMD25) while the
// sectors follow one another.  The stream ends when something else is asked for, or after
// 20 ms, and then the card has it all.  An error in it shows at the next command's wait.
//
// Every sector has its CRC-16 both ways, and every command its CRC-7, so a program can
// have the card check them (CMD59).

module sd_card #(
    parameter int MS = 54_000               // clocks in a millisecond
) (
    input  logic        clk,
    input  logic        reset_n_i,          // the FPGA's
    input  logic        system_reset_n_i,   // Apple reset
    input  logic        access_i,           // the register window is open

    a2bus_if.slave      a2bus_if,
    output logic [7:0]  data_o,
    output logic        rd_en_o,
    output logic        ports_o,            // $C0B2 and $C0B3 are ours now

    output logic        direct_valid_o,     // four bytes for the card's memory,
    output logic [31:0] direct_data_o,      //   the first in the low ones
    input  logic        direct_take_i,

    output logic        sd_clk_o,
    output logic        sd_cmd_o,           // MOSI
    input  logic        sd_dat0_i,          // MISO
    output logic        sd_dat3_o           // chip select, low
);
    logic reset_r;
    always_ff @(posedge clk or negedge reset_n_i)
        if (!reset_n_i) reset_r <= 1'b1;
        else            reset_r <= 1'b0;

    // ------------------------------------------------------------------
    // The bus.  A read is noted at the strobe and moves things on when phi0 ends.

    wire bus_w    = access_i && a2bus_if.phi0 && !a2bus_if.m2sel_n;
    wire strobe_w = bus_w && a2bus_if.data_in_strobe;
    wire at_index_lo_w = a2bus_if.addr == 16'hC0B7;
    wire at_index_hi_w = a2bus_if.addr == 16'hC0BC;
    wire at_data_w     = a2bus_if.addr == 16'hC0BD;
    wire at_port_w     = a2bus_if.addr[15:1] == 15'h6059;       // $C0B2, $C0B3

    logic [15:0] index_r;
    logic        wide_r;                    // $C0BC is the register file's data: not here
    wire  ours_w    = index_r[15:4] == 12'h050 && !wide_r;
    wire  reg_we_w  = strobe_w && !a2bus_if.rw_n && at_data_w && ours_w;
    wire  reg_rd_w  = bus_w && a2bus_if.rw_n && at_data_w && ours_w;
    wire  port_we_w = strobe_w && !a2bus_if.rw_n && at_port_w && ports_o;
    wire  port_rd_w = bus_w && a2bus_if.rw_n && at_port_w && ports_o;
    wire [3:0] reg_w = index_r[3:0];
    assign rd_en_o = reg_rd_w || port_rd_w;

    logic port_read_r;                      // moves on at the end of the cycle
    wire  port_next_w = port_read_r && !a2bus_if.phi0;
    always_ff @(posedge clk)
        if (reset_r || port_next_w)                              port_read_r <= 1'b0;
        else if (strobe_w && a2bus_if.rw_n && at_port_w && ports_o) port_read_r <= 1'b1;

    // The index as the register file has it, but that it stays on the status.
    always_ff @(posedge clk)
        if (reset_r || !system_reset_n_i) begin
            index_r <= 16'd0;
            wide_r <= 1'b0;
        end else if (strobe_w) begin
            if (!a2bus_if.rw_n && at_index_lo_w) begin
                index_r[7:0] <= a2bus_if.data;
                wide_r <= 1'b0;
            end
            if (!a2bus_if.rw_n && at_index_hi_w && !wide_r) begin
                index_r[15:8] <= {a2bus_if.data[7], 1'b0, a2bus_if.data[5:0]};
                wide_r <= a2bus_if.data[6];
            end
            if (at_data_w && index_r != 16'h0507) index_r <= index_r + 16'd1;
        end

    logic [4:0]  ctl_r;
    logic [31:0] lba_r;
    logic [3:0]  error_r;
    wire  byte_addressed_w = ctl_r[3];

    // The card's end: what it is doing.
    typedef enum logic [4:0] {
        IDLE, CMD, RESP, SKIP,
        R_TOKEN, R_DATA, R_CRC, R_FULL,
        W_NEXT, W_TOKEN, W_DATA, W_CRC, W_RESP, W_BUSY, W_STOP, W_GAP,
        BUSY, FAILED
    } state_t;
    state_t      state_r;
    typedef enum logic [1:0] { STOP, READ, WRITE } op_t;
    op_t         op_r;                      // whose CMD and RESP it is
    logic        w_open_r;                  // a write stream is open
    logic [31:0] w_next_r;                  //   and wants this sector
    logic        raw_r;
    logic [31:0] arg_r;
    logic [15:0] crc_r;
    logic [6:0]  crc7_r;
    logic [15:0] ms_r;
    logic [9:0]  wait_r;                    // milliseconds in this state
    logic [7:0]  raw_byte_r;
    logic        pending_r;                 // a byte is on its way
    logic [1:0]  settle_r;                  // what follows from the last one is not out yet
    logic        crc_good_r;
    logic        start_w, done_w;
    logic [7:0]  out_w, in_w;
    logic [9:0]  n_r;                       // the byte of it


    // ------------------------------------------------------------------
    // Commands, and the two ends of the buffers that are the IIgs's.

    logic        reading_r, writing_r;      // the ports take or give a sector
    logic [8:0]  at_r;                      // the byte of it
    logic        finish_r;
    logic        want_r;                    // a read that the stream does not have
    logic        direct_r;                  // a read for the card's memory
    logic [7:0]  count_r;                   //   its sectors that are left
    logic        capture_r;                 //   the buffer's byte is out
    logic [1:0]  byte_r;                    //   of the four
    assign ports_o = (reading_r && !direct_r) || writing_r;

    // Read side: ring of 4.  head_lba_r is what the oldest buffer holds, or will.
    logic [1:0]  r_head_r, r_tail_r;
    logic [2:0]  r_full_r;
    logic [31:0] head_lba_r;
    logic        r_stream_r;                // head_lba_r means something,
    logic        r_live_r;                  //   and the card goes on from there
    // Write side: 2.
    logic        w_head_r, w_tail_r;
    logic [1:0]  w_full_r;
    logic [31:0] w_lba_r [0:1];
    wire idle_w = state_r == IDLE && w_full_r == 2'd0 && !pending_r;

    wire direct_cmd_w = reg_we_w && reg_w == 4'd6 && a2bus_if.data[3];
    wire read_cmd_w   = reg_we_w && reg_w == 4'd6 && (a2bus_if.data[0] || a2bus_if.data[3]);
    wire write_cmd_w  = reg_we_w && reg_w == 4'd6 && a2bus_if.data[1];
    wire finish_cmd_w = reg_we_w && reg_w == 4'd6 && a2bus_if.data[2];
    logic hit_r;                            // lba_r is what comes next
    always_ff @(posedge clk)
        hit_r <= r_stream_r && (r_live_r || r_full_r != 3'd0) && lba_r == head_lba_r;

    // A byte in two clocks: the buffer has it one after its address.
    wire direct_next_w = direct_r && capture_r && !direct_valid_o;
    wire r_take_w = reading_r && (port_next_w || direct_next_w) && at_r == 9'd511;
    wire w_give_w = writing_r && port_we_w && at_r == 9'd511;

    logic r_put_w, w_taken_w, error_set_w, error_tell_w, opened_w, r_drop_w;
    logic [3:0] error_w;

    wire wait_w = (reading_r && (want_r || r_full_r == 3'd0 || direct_r) && error_r == 4'd0) ||
        direct_valid_o ||
        (writing_r && w_full_r == 2'd2 && error_r == 4'd0) || finish_r;

    always_ff @(posedge clk) begin
        if (reset_r) begin
            ctl_r <= 5'd0;
            lba_r <= 32'd0;
            error_r <= 4'd0;
            {reading_r, writing_r, finish_r, want_r} <= 4'd0;
            at_r <= 9'd0;
            r_head_r <= 2'd0;
            w_tail_r <= 1'b0;
            {direct_r, capture_r, direct_valid_o} <= 3'd0;
            byte_r <= 2'd0;
            count_r <= 8'd0;
        end else begin
            capture_r <= direct_r && !want_r && r_full_r != 3'd0 && !capture_r && !direct_valid_o;
            if (direct_take_i) direct_valid_o <= 1'b0;
            if (direct_next_w) begin
                direct_data_o <= {r_q_r, direct_data_o[31:8]};
                byte_r <= byte_r + 2'd1;
                direct_valid_o <= byte_r == 2'd3;
            end
            if (reg_we_w) case (reg_w)
                4'd0: ctl_r <= a2bus_if.data[4:0];
                4'd2: lba_r[7:0]   <= a2bus_if.data;
                4'd3: lba_r[15:8]  <= a2bus_if.data;
                4'd4: lba_r[23:16] <= a2bus_if.data;
                4'd5: lba_r[31:24] <= a2bus_if.data;
                4'd9: count_r <= a2bus_if.data;
                default: ;
            endcase
            if (port_next_w || port_we_w || direct_next_w) at_r <= at_r + 9'd1;
            if (r_take_w) begin
                if (!direct_r || count_r == 8'd1) {reading_r, direct_r} <= 2'b00;
                if (direct_r) begin
                    count_r <= count_r - 8'd1;
                    lba_r <= head_lba_r + 32'd1;
                end
                r_head_r <= r_head_r + 2'd1;
            end
            if (w_give_w) begin
                writing_r <= 1'b0;
                w_tail_r <= !w_tail_r;
            end
            if (r_drop_w) r_head_r <= r_tail_r;
            // The stream ended at an error ahead: another one, from the sector that is next.
            if (direct_r && r_full_r == 3'd0 && !r_live_r && !r_take_w) want_r <= 1'b1;
            if (opened_w) want_r <= 1'b0;
            if (error_tell_w) begin
                error_r <= error_w;
                want_r <= 1'b0;
                finish_r <= 1'b0;
                if (direct_r) {reading_r, direct_r} <= 2'b00;
            end
            if (finish_r && idle_w) finish_r <= 1'b0;
            if (read_cmd_w || write_cmd_w || finish_cmd_w) begin
                at_r <= 9'd0;
                reading_r <= read_cmd_w;
                direct_r <= direct_cmd_w;
                {capture_r, direct_valid_o} <= 2'b00;
                byte_r <= 2'd0;
                writing_r <= write_cmd_w;
                finish_r <= finish_cmd_w;
                want_r <= read_cmd_w && !hit_r;
                // An error of the queue's own is for whoever comes next to see.
                if (!error_w_r) error_r <= 4'd0;
            end
            if (!system_reset_n_i) begin
                {reading_r, writing_r, finish_r} <= 3'd0;
                {direct_r, capture_r, direct_valid_o} <= 3'd0;
                at_r <= 9'd0;
            end
        end
    end

    // A write's error stays until a status has been read with it.
    logic error_w_r;
    always_ff @(posedge clk)
        if (reset_r) error_w_r <= 1'b0;
        else if (error_tell_w && w_open_r) error_w_r <= 1'b1;
        else if (strobe_w && a2bus_if.rw_n && at_data_w && index_r == 16'h0507) error_w_r <= 1'b0;

    // ------------------------------------------------------------------
    // The buffers, a block RAM each way.

    logic [7:0]  r_mem [0:2047] /* synthesis syn_ramstyle="block_ram" */;
    logic [7:0]  w_mem [0:1023] /* synthesis syn_ramstyle="block_ram" */;
    logic [7:0]  r_q_r, w_q_r;
    logic        r_we_w;

    always_ff @(posedge clk) begin
        if (r_we_w) r_mem[{r_tail_r, n_r[8:0]}] <= in_w;
        r_q_r <= r_mem[{r_head_r, at_r}];
        if (port_we_w && writing_r) w_mem[{w_tail_r, at_r}] <= a2bus_if.data;
        w_q_r <= w_mem[{w_head_r, n_r[8:0]}];
        if (w_give_w) w_lba_r[w_tail_r] <= lba_r;
    end

    wire [7:0] status_w = {wait_w, error_r != 4'd0, 2'b00, pending_r || raw_r, !idle_w, 2'b00};
    always_comb
        if (port_rd_w) data_o = r_q_r;
        else case (reg_w)
            4'd0:    data_o = {3'd0, ctl_r};
            4'd1:    data_o = in_w;
            4'd7:    data_o = status_w;
            4'd8:    data_o = {4'd0, error_r};
            4'd9:    data_o = count_r;
            default: data_o = 8'd0;
        endcase

    // ------------------------------------------------------------------
    // The card's end.

    sd_spi spi (
        .clk_i(clk), .reset_i(reset_r),
        .half_i(ctl_r[2:1] == 2'd0 ? 7'd63 : ctl_r[2:1] == 2'd1 ? 7'd1 : 7'd0),
        .start_i(start_w), .data_i(out_w), .data_o(in_w), .done_o(done_w), .busy_o(),
        .sclk_o(sd_clk_o), .mosi_o(sd_cmd_o), .miso_i(sd_dat0_i)
    );
    // Selected while a program says so, and while there is anything going on.
    always_ff @(posedge clk)
        sd_dat3_o <= !(ctl_r[0] || state_r != IDLE);

    function automatic logic [15:0] crc16(input logic [15:0] crc, input logic [7:0] data);
        logic [7:0] x;
        x = crc[15:8] ^ data;
        x = x ^ {4'd0, x[7:4]};
        return {crc[7:0], 8'd0} ^ {x[3:0], 12'd0} ^ {3'd0, x, 5'd0} ^ {8'd0, x};
    endfunction
    function automatic logic [6:0] crc7(input logic [6:0] crc, input logic [7:0] data);
        logic [6:0] c;
        c = crc;
        for (int k = 7; k >= 0; k--)
            c = {c[5:0], 1'b0} ^ ((c[6] ^ data[k]) ? 7'h09 : 7'h00);
        return c;
    endfunction

    // A stream that reads is ended by a read elsewhere, by a write and by a finish; it
    // may be in the middle of a sector.
    wire leave_w = want_r || w_full_r != 2'd0 || finish_r;
    wire in_read_w = state_r == R_TOKEN || state_r == R_DATA || state_r == R_CRC || state_r == R_FULL;
    wire ready_w = !pending_r && !done_w && settle_r == 2'd0;
    wire go_stop_w = in_read_w && leave_w && ready_w;
    wire begin_w = state_r == IDLE && ready_w && !raw_r && (w_full_r != 2'd0 || want_r);
    assign r_drop_w = go_stop_w || begin_w;     // what is left of an older one, too

    wire expired_w = wait_r[9];             // half a second, an SDXC card's longest

    always_comb begin
        start_w = 1'b0;
        out_w = 8'hFF;
        if (ready_w) case (state_r)
            IDLE:  start_w = raw_r;
            CMD:   begin
                start_w = 1'b1;
                case (n_r[2:0])
                    3'd0: out_w = 8'hFF;
                    3'd1: out_w = {2'b01, op_r == STOP ? 6'd12 : op_r == READ ? 6'd18 : 6'd25};
                    3'd2: out_w = arg_r[31:24];
                    3'd3: out_w = arg_r[23:16];
                    3'd4: out_w = arg_r[15:8];
                    3'd5: out_w = arg_r[7:0];
                    default: out_w = {crc7_r, 1'b1};
                endcase
            end
            RESP, SKIP, R_TOKEN, R_DATA, R_CRC, W_RESP, W_BUSY, BUSY, W_GAP:
                start_w = !go_stop_w;
            W_TOKEN: begin start_w = 1'b1; out_w = n_r[0] ? 8'hFC : 8'hFF; end
            W_DATA:  begin start_w = 1'b1; out_w = w_q_r; end
            W_CRC:   begin start_w = 1'b1; out_w = n_r[0] ? crc_r[7:0] : crc_r[15:8]; end
            W_STOP:  begin start_w = 1'b1; out_w = 8'hFD; end
            default: ;
        endcase
        if (state_r == IDLE && raw_r) out_w = raw_byte_r;
    end

    always_ff @(posedge clk)
        if (reset_r) raw_r <= 1'b0;
        else if (reg_we_w && reg_w == 4'd1) begin
            raw_r <= 1'b1;
            raw_byte_r <= a2bus_if.data;
        end else if (start_w && state_r == IDLE) raw_r <= 1'b0;

    assign r_we_w = state_r == R_DATA && done_w;
    assign r_put_w = state_r == R_CRC && done_w && n_r[0] && crc_r[7:0] == in_w && crc_good_r;
    assign w_taken_w = state_r == W_RESP && done_w && in_w[4:0] == 5'b00101;
    assign opened_w = state_r == RESP && done_w && op_r == READ && in_w == 8'h00;

    // Nobody has asked yet for what is read ahead.  If that fails the stream ends, what is
    // in the buffers stays good, and who comes to ask for the next sector opens another.
    assign error_tell_w = error_set_w && op_r != STOP &&
        (op_r == WRITE || (reading_r && (want_r || r_full_r == 3'd0)));

    always_comb begin
        error_set_w = 1'b0;
        error_w = 4'd0;
        if (expired_w && state_r != IDLE && state_r != R_FULL && state_r != W_NEXT && state_r != FAILED) begin
            error_set_w = 1'b1;
            error_w = state_r == RESP ? 4'd1 : state_r == R_TOKEN ? 4'd3 : 4'd7;
        end else if (done_w) case (state_r)
            RESP: if (n_r[3:0] == 4'd15 && in_w[7]) begin error_set_w = 1'b1; error_w = 4'd1; end
                  else if (!in_w[7] && in_w != 8'h00 && op_r != STOP) begin error_set_w = 1'b1; error_w = 4'd2; end
            R_TOKEN: if (in_w != 8'hFF && in_w != 8'hFE) begin error_set_w = 1'b1; error_w = 4'd4; end
            R_CRC: if (n_r[0] && !(crc_r[7:0] == in_w && crc_good_r)) begin error_set_w = 1'b1; error_w = 4'd5; end
            W_RESP: if (in_w[4:0] != 5'b00101 && (in_w != 8'hFF || n_r[3:0] == 4'd15)) begin error_set_w = 1'b1; error_w = 4'd6; end
            default: ;
        endcase
    end

    always_ff @(posedge clk) begin
        if (reset_r) begin
            pending_r <= 1'b0;
            settle_r <= 2'd0;
            state_r <= IDLE;
            op_r <= STOP;
            n_r <= 10'd0;
            {w_open_r, r_stream_r, r_live_r} <= 3'd0;
            r_tail_r <= 2'd0;
            r_full_r <= 3'd0;
            w_head_r <= 1'b0;
            w_full_r <= 2'd0;
            ms_r <= 16'd0;
            wait_r <= 10'd0;
            head_lba_r <= 32'd0;
            w_next_r <= 32'd0;
        end else begin
            pending_r <= start_w || (pending_r && !done_w);
            settle_r <= done_w ? 2'd2 : settle_r == 2'd0 ? 2'd0 : settle_r - 2'd1;
            // The time in a state.
            if (ms_r == 16'(MS - 1)) begin
                ms_r <= 16'd0;
                if (!expired_w) wait_r <= wait_r + 10'd1;
            end else ms_r <= ms_r + 16'd1;

            r_full_r <= r_drop_w ? 3'd0 : r_full_r + {2'd0, r_put_w} - {2'd0, r_take_w};
            if (r_take_w) head_lba_r <= head_lba_r + 32'd1;
            if (r_put_w) r_tail_r <= r_tail_r + 2'd1;
            w_full_r <= w_full_r + {1'b0, w_give_w} - {1'b0, w_taken_w};

            if (done_w) n_r <= n_r + 10'd1;
            case (state_r)
                IDLE: begin
                    n_r <= 10'd0;
                    wait_r <= 10'd0;
                    if (begin_w) begin
                        r_stream_r <= 1'b0;
                        if (w_full_r != 2'd0) begin
                            op_r <= WRITE;
                            arg_r <= byte_addressed_w ? {w_lba_r[w_head_r][22:0], 9'd0} : w_lba_r[w_head_r];
                            w_next_r <= w_lba_r[w_head_r];
                            state_r <= CMD;
                        end else begin
                            op_r <= READ;
                            arg_r <= byte_addressed_w ? {lba_r[22:0], 9'd0} : lba_r;
                            head_lba_r <= lba_r;
                            state_r <= CMD;
                        end
                    end
                end
                CMD: if (done_w && n_r[2:0] == 3'd6) begin
                    n_r <= 10'd0;
                    wait_r <= 10'd0;
                    state_r <= op_r == STOP ? SKIP : RESP;
                end
                SKIP: if (done_w) begin         // a byte of nothing after CMD12
                    n_r <= 10'd0;
                    state_r <= RESP;
                end
                RESP: if (done_w && !in_w[7]) begin
                    n_r <= 10'd0;
                    wait_r <= 10'd0;
                    case (op_r)
                        READ:    begin state_r <= R_TOKEN; r_stream_r <= 1'b1; r_live_r <= 1'b1; end
                        WRITE:   begin state_r <= W_NEXT; w_open_r <= 1'b1; end
                        default: state_r <= BUSY;
                    endcase
                end
                R_TOKEN: if (done_w && in_w == 8'hFE) begin
                    n_r <= 10'd0;
                    state_r <= R_DATA;
                end
                R_DATA: if (done_w && n_r[8:0] == 9'd511) begin
                    n_r <= 10'd0;
                    state_r <= R_CRC;
                end
                R_CRC: if (done_w && n_r[0]) begin
                    n_r <= 10'd0;
                    wait_r <= 10'd0;
                    state_r <= R_FULL;
                end
                R_FULL: begin
                    wait_r <= 10'd0;
                    if (r_full_r < 3'd4) state_r <= R_TOKEN;
                end
                W_NEXT: begin
                    n_r <= 10'd0;
                    if (w_full_r != 2'd0) begin
                        wait_r <= 10'd0;
                        state_r <= w_lba_r[w_head_r] == w_next_r ? W_TOKEN : W_STOP;
                    end else if (want_r || finish_r || wait_r[4:2] == 3'd5) begin
                        wait_r <= 10'd0;
                        state_r <= W_STOP;
                    end
                end
                W_TOKEN: if (done_w && n_r[0]) begin
                    n_r <= 10'd0;
                    state_r <= W_DATA;
                end
                W_DATA: if (done_w && n_r[8:0] == 9'd511) begin
                    n_r <= 10'd0;
                    state_r <= W_CRC;
                end
                W_CRC: if (done_w && n_r[0]) begin
                    n_r <= 10'd0;
                    state_r <= W_RESP;
                end
                W_RESP: if (w_taken_w) begin
                    w_head_r <= !w_head_r;
                    w_next_r <= w_next_r + 32'd1;
                    wait_r <= 10'd0;
                    state_r <= W_BUSY;
                end
                W_BUSY: if (done_w && in_w == 8'hFF) begin
                    wait_r <= 10'd0;
                    state_r <= W_NEXT;
                end
                W_STOP: if (done_w) state_r <= W_GAP;
                W_GAP: if (done_w) begin        // a byte before it is busy
                    state_r <= BUSY;
                end
                BUSY: if (done_w && in_w == 8'hFF) begin
                    w_open_r <= 1'b0;
                    state_r <= IDLE;
                end
                FAILED: begin                   // end the stream, and begin anew
                    if (op_r == WRITE) begin    // what is queued is lost, and was told
                        w_open_r <= 1'b0;
                        w_full_r <= 2'd0;
                        w_head_r <= w_tail_r;
                    end
                    n_r <= 10'd0;
                    if (ready_w) begin
                        op_r <= STOP;
                        arg_r <= 32'd0;
                        state_r <= CMD;
                    end
                end
                default: state_r <= IDLE;
            endcase

            if (go_stop_w) begin
                r_stream_r <= 1'b0;
                r_live_r <= 1'b0;
                op_r <= STOP;
                arg_r <= 32'd0;
                n_r <= 10'd0;
                wait_r <= 10'd0;
                state_r <= CMD;
            end
            if (error_set_w) begin
                wait_r <= 10'd0;
                n_r <= 10'd0;
                // The stream is ended, once; if that fails too, or the card is busy for
                // ever, that is it.
                state_r <= op_r == STOP ? IDLE : FAILED;
                if (op_r == WRITE && error_w == 4'd7) begin
                    state_r <= IDLE;
                    w_open_r <= 1'b0;
                    w_full_r <= 2'd0;
                    w_head_r <= w_tail_r;
                end
                r_live_r <= 1'b0;
            end
        end
    end

    // The sums.  A data byte's goes in as the byte goes out, or is there.
    always_ff @(posedge clk) begin
        if (state_r == CMD) begin
            if (start_w) crc7_r <= n_r[2:0] == 3'd0 ? 7'd0 : crc7(crc7_r, out_w);
        end
        if (state_r == R_TOKEN || state_r == W_TOKEN) crc_r <= 16'd0;
        else if (state_r == R_DATA && done_w) crc_r <= crc16(crc_r, in_w);
        else if (state_r == W_DATA && start_w) crc_r <= crc16(crc_r, out_w);
        if (state_r == R_CRC && done_w && !n_r[0]) crc_good_r <= crc_r[15:8] == in_w;
    end
endmodule
