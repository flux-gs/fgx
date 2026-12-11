// Enhanced SHR per-pixel palette attributes.
//
// Each 320-mode source pixel keeps its conventional four-bit color value.
// A second packed four-bit plane supplies the palette number, producing an
// eight-bit lookup index into the IIgs' existing 256-entry RGB444 palette:
//
//     color byte     [ color0 | color1 ]
//     attribute byte [  pal0  |  pal1  ]
//
// Two 32,000-byte attribute pages live in SDRAM.  A tagged, double-buffered
// row cache lets the renderer consume one row while the following row is
// prefetched.  The linear layout is also intended to be the first target for
// future card-side fill, copy, and masked-blit primitives.

module shr_attribute_plane #(
    // Relative to the framebuffer ports' FB_WORD_BASE.
    parameter logic [20:0] PAGE0_WORD_BASE = 21'h040000,
    parameter logic [20:0] PAGE1_WORD_BASE = 21'h042000
) (
    input  logic        clk_i,
    input  logic        reset_n_i,
    input  logic        port_enable_i,

`ifdef SHR_ATTRIBUTE_PLANE_IVERILOG
    // Icarus 13 cannot elaborate interface ports. These plain ports expose
    // the same bus transactions for focused simulation only.
    input  logic        system_reset_n_i,
    input  logic        bus_m2b0_i,
    input  logic        bus_rw_n_i,
    input  logic [15:0] bus_addr_i,
    input  logic [7:0]  bus_data_i,
    input  logic        bus_data_in_strobe_i,
    output logic [20:0] write_addr_o,
    output logic [31:0] write_data_o,
    output logic [3:0]  write_byte_en_o,
    output logic        write_wr_o,
    output logic        write_rd_o,
    output logic        write_burst_o,
    input  logic        write_available_i,
    input  logic        write_ready_i,
    output logic [20:0] read_addr_o,
    output logic [31:0] read_data_o,
    output logic [3:0]  read_byte_en_o,
    output logic        read_wr_o,
    output logic        read_rd_o,
    output logic        read_burst_o,
    input  logic [31:0] read_q_i,
    input  logic        read_available_i,
    input  logic        read_ready_i,
`else
    a2bus_if.slave      a2bus_if,
    mem_port_if.client  write_port,
    mem_port_if.client  read_port,
`endif

    input  logic        attribute_write_i,
    input  logic        capture_disable_i,
    input  logic        write_page0_i,

    input  logic        line_request_i,
    input  logic        line_bank_i,
    input  logic [7:0]  line_number_i,
    input  logic        prefetch_request_i,
    input  logic        prefetch_bank_i,
    input  logic [7:0]  prefetch_line_i,
    input  logic [5:0]  line_word_address_i,
    output logic [31:0] line_word_o,
    output logic        line_ready_o,

    input  logic [8:0]  palette_index_i,
    output logic [11:0] palette_rgb_o,

    output logic [7:0]  write_drops_o,
    output logic        ports_idle_o
);

    localparam logic [15:0] ATTRIBUTE_FIRST_ADDR = 16'h2000;
    localparam logic [15:0] ATTRIBUTE_LAST_ADDR  = 16'h9CFF;
    localparam logic [15:0] PALETTE_FIRST_ADDR   = 16'h9E00;
    localparam logic [15:0] PALETTE_LAST_ADDR    = 16'h9FFF;
    localparam integer WORDS_PER_LINE = 40;

`ifdef SHR_ATTRIBUTE_PLANE_IVERILOG
    wire system_reset_n_w = system_reset_n_i;
    wire bus_m2b0_w = bus_m2b0_i;
    wire bus_rw_n_w = bus_rw_n_i;
    wire [15:0] bus_addr_w = bus_addr_i;
    wire [7:0] bus_data_w = bus_data_i;
    wire bus_data_in_strobe_w = bus_data_in_strobe_i;
    wire write_ready_w = write_ready_i;
    wire read_available_w = read_available_i;
    wire read_ready_w = read_ready_i;
    wire [31:0] read_q_w = read_q_i;
`else
    wire system_reset_n_w = a2bus_if.system_reset_n;
    wire bus_m2b0_w = a2bus_if.m2b0;
    wire bus_rw_n_w = a2bus_if.rw_n;
    wire [15:0] bus_addr_w = a2bus_if.addr;
    wire [7:0] bus_data_w = a2bus_if.data;
    wire bus_data_in_strobe_w = a2bus_if.data_in_strobe;
    wire write_ready_w = write_port.ready;
    wire read_available_w = read_port.available;
    wire read_ready_w = read_port.ready;
    wire [31:0] read_q_w = read_port.q;
`endif

    // ---------------------------------------------------------------------
    // Original IIgs palette capture and synchronous enhanced lookup
    // ---------------------------------------------------------------------

    // The upper byte carries only the four high RGB bits.  Keeping each
    // entry 16 bits wide permits the two byte writes used by normal IIgs
    // software while still inferring one byte-enabled BSRAM.
    logic [15:0] palette_r [0:511]
        /* synthesis syn_ramstyle="block_ram" */;
    logic [15:0] palette_read_r;

    wire palette_write_w =
        system_reset_n_w &&
        !capture_disable_i &&
        bus_m2b0_w &&
        !bus_rw_n_w &&
        bus_data_in_strobe_w &&
        (bus_addr_w >= PALETTE_FIRST_ADDR) &&
        (bus_addr_w <= PALETTE_LAST_ADDR);
    wire [8:0] palette_write_index_w = {
        ~write_page0_i,
        bus_addr_w[8:1]
    };

    always_ff @(posedge clk_i or negedge reset_n_i) begin
        if (!reset_n_i) begin
            palette_read_r <= 16'd0;
        end else begin
            palette_read_r <= palette_r[palette_index_i];

            if (palette_write_w) begin
                if (!bus_addr_w[0])
                    palette_r[palette_write_index_w][7:0] <=
                        bus_data_w;
                else
                    palette_r[palette_write_index_w][15:8] <= {
                        4'd0, bus_data_w[3:0]
                    };
            end
        end
    end

    assign palette_rgb_o = {
        palette_read_r[11:8],
        palette_read_r[7:0]
    };

    // ---------------------------------------------------------------------
    // E1 attribute upload queue
    // ---------------------------------------------------------------------

    localparam integer WQ_DEPTH = 16;
    localparam integer WQ_PTR_BITS = $clog2(WQ_DEPTH);

    logic [20:0] wq_addr_r [0:WQ_DEPTH-1];
    logic [31:0] wq_data_r [0:WQ_DEPTH-1];
    logic [3:0] wq_byte_en_r [0:WQ_DEPTH-1];
    logic [WQ_PTR_BITS-1:0] wq_write_pointer_r;
    logic [WQ_PTR_BITS-1:0] wq_read_pointer_r;
    logic [WQ_PTR_BITS:0] wq_count_r;
    logic write_active_r;
    logic [7:0] write_drops_r;

    wire attribute_bus_write_w =
        system_reset_n_w &&
        !capture_disable_i &&
        attribute_write_i &&
        bus_m2b0_w &&
        !bus_rw_n_w &&
        bus_data_in_strobe_w &&
        (bus_addr_w >= ATTRIBUTE_FIRST_ADDR) &&
        (bus_addr_w <= ATTRIBUTE_LAST_ADDR);
    wire [15:0] attribute_byte_offset_full_w =
        bus_addr_w - ATTRIBUTE_FIRST_ADDR;
    wire [14:0] attribute_byte_offset_w =
        attribute_byte_offset_full_w[14:0];
    wire [20:0] selected_write_base_w = write_page0_i ?
        PAGE0_WORD_BASE : PAGE1_WORD_BASE;
    wire [20:0] attribute_word_address_w =
        selected_write_base_w +
        {8'd0, attribute_byte_offset_w[14:2]};
    wire [3:0] attribute_byte_enable_w =
        4'b0001 << attribute_byte_offset_w[1:0];

    wire wq_room_w = wq_count_r < (WQ_PTR_BITS+1)'(WQ_DEPTH);
    wire wq_push_w = attribute_bus_write_w && wq_room_w;
    wire wq_pop_w = write_active_r && write_ready_w;

`ifdef SHR_ATTRIBUTE_PLANE_IVERILOG
    assign write_addr_o =
        wq_addr_r[wq_read_pointer_r];
    assign write_data_o =
        wq_data_r[wq_read_pointer_r];
    assign write_byte_en_o =
        wq_byte_en_r[wq_read_pointer_r];
    assign write_wr_o = write_active_r;
    assign write_rd_o = 1'b0;
    assign write_burst_o = 1'b0;
`else
    assign write_port.addr =
        wq_addr_r[wq_read_pointer_r];
    assign write_port.data =
        wq_data_r[wq_read_pointer_r];
    assign write_port.byte_en =
        wq_byte_en_r[wq_read_pointer_r];
    assign write_port.wr = write_active_r;
    assign write_port.rd = 1'b0;
    assign write_port.burst = 1'b0;
`endif
    assign write_drops_o = write_drops_r;

    always_ff @(posedge clk_i or negedge reset_n_i) begin
        if (!reset_n_i) begin
            wq_write_pointer_r <= '0;
            wq_read_pointer_r <= '0;
            wq_count_r <= '0;
            write_active_r <= 1'b0;
            write_drops_r <= 8'd0;
        end else if (!system_reset_n_w) begin
            // Drop writes which have not reached the SDRAM port, but retain
            // the one request already presented until its ready pulse.  The
            // memory-port handoff may then return to legacy video without
            // routing a delayed completion to the wrong client.
            if (write_active_r && !write_ready_w) begin
                wq_write_pointer_r <= wq_read_pointer_r + 1'b1;
                wq_count_r <= (WQ_PTR_BITS+1)'(1);
                write_active_r <= 1'b1;
            end else begin
                wq_write_pointer_r <= '0;
                wq_read_pointer_r <= '0;
                wq_count_r <= '0;
                write_active_r <= 1'b0;
            end
            write_drops_r <= 8'd0;
        end else begin
            if (wq_push_w) begin
                wq_addr_r[wq_write_pointer_r] <=
                    attribute_word_address_w;
                wq_data_r[wq_write_pointer_r] <= {
                    bus_data_w,
                    bus_data_w,
                    bus_data_w,
                    bus_data_w
                };
                wq_byte_en_r[wq_write_pointer_r] <=
                    attribute_byte_enable_w;
                wq_write_pointer_r <= wq_write_pointer_r + 1'b1;
            end else if (attribute_bus_write_w && !wq_room_w) begin
                if (write_drops_r != 8'hFF)
                    write_drops_r <= write_drops_r + 8'd1;
            end

            if (wq_pop_w) begin
                write_active_r <= 1'b0;
                wq_read_pointer_r <= wq_read_pointer_r + 1'b1;
            end else if (port_enable_i && !write_active_r &&
                         (wq_count_r != 0)) begin
                write_active_r <= 1'b1;
            end

            wq_count_r <= wq_count_r +
                (WQ_PTR_BITS+1)'(wq_push_w) -
                (WQ_PTR_BITS+1)'(wq_pop_w);
        end
    end

    // ---------------------------------------------------------------------
    // Tagged, double-buffered attribute-row fetch
    // ---------------------------------------------------------------------

    logic [31:0] line_buffer_r [0:127]
        /* synthesis syn_ramstyle="block_ram" */;
    logic selected_buffer_r;
    logic [1:0] cache_valid_r;
    logic [1:0] cache_bank_r;
    logic [7:0] cache_line_r [0:1];

    logic current_bank_r;
    logic [7:0] current_line_r;
    logic pending_current_valid_r;
    logic pending_current_bank_r;
    logic [7:0] pending_current_line_r;
    logic pending_prefetch_valid_r;
    logic pending_prefetch_bank_r;
    logic [7:0] pending_prefetch_line_r;

    localparam logic [2:0] FETCH_IDLE  = 3'd0;
    localparam logic [2:0] FETCH_ISSUE = 3'd1;
    localparam logic [2:0] FETCH_WAIT  = 3'd2;
    localparam logic [2:0] FETCH_GAP   = 3'd3;

    logic [2:0] fetch_state_r;
    logic fetch_buffer_r;
    logic fetch_bank_r;
    logic [7:0] fetch_line_r;
    logic [5:0] fetch_word_r;
    logic [20:0] fetch_address_r;
    logic fetch_cancel_r;

    wire line_hit_0_w =
        cache_valid_r[0] &&
        (cache_bank_r[0] == line_bank_i) &&
        (cache_line_r[0] == line_number_i);
    wire line_hit_1_w =
        cache_valid_r[1] &&
        (cache_bank_r[1] == line_bank_i) &&
        (cache_line_r[1] == line_number_i);
    wire line_fetch_hit_w =
        (fetch_state_r != FETCH_IDLE) &&
        (fetch_bank_r == line_bank_i) &&
        (fetch_line_r == line_number_i);
    wire line_pending_prefetch_hit_w =
        pending_prefetch_valid_r &&
        (pending_prefetch_bank_r == line_bank_i) &&
        (pending_prefetch_line_r == line_number_i);

    wire prefetch_hit_0_w =
        cache_valid_r[0] &&
        (cache_bank_r[0] == prefetch_bank_i) &&
        (cache_line_r[0] == prefetch_line_i);
    wire prefetch_hit_1_w =
        cache_valid_r[1] &&
        (cache_bank_r[1] == prefetch_bank_i) &&
        (cache_line_r[1] == prefetch_line_i);
    wire prefetch_fetch_hit_w =
        (fetch_state_r != FETCH_IDLE) &&
        (fetch_bank_r == prefetch_bank_i) &&
        (fetch_line_r == prefetch_line_i);

    wire fetch_issue_w =
        system_reset_n_w &&
        port_enable_i &&
        (fetch_state_r == FETCH_ISSUE) &&
        read_available_w;

`ifdef SHR_ATTRIBUTE_PLANE_IVERILOG
    assign read_addr_o = fetch_address_r;
    assign read_data_o = 32'd0;
    assign read_byte_en_o = 4'b1111;
    assign read_wr_o = 1'b0;
    assign read_rd_o = fetch_issue_w;
    assign read_burst_o = 1'b0;
`else
    assign read_port.addr = fetch_address_r;
    assign read_port.data = 32'd0;
    assign read_port.byte_en = 4'b1111;
    assign read_port.wr = 1'b0;
    assign read_port.rd = fetch_issue_w;
    assign read_port.burst = 1'b0;
`endif

    assign ports_idle_o =
        (fetch_state_r == FETCH_IDLE) &&
        !pending_current_valid_r &&
        !pending_prefetch_valid_r &&
        !write_active_r &&
        (wq_count_r == 0);

    // Synchronous BSRAM read.  vgc_gen advances the address on the last
    // duplicated pixel of a word, one clock before the next word is decoded.
    always_ff @(posedge clk_i or negedge reset_n_i) begin
        if (!reset_n_i) begin
            line_word_o <= 32'd0;
        end else begin
            line_word_o <= line_buffer_r[
                selected_buffer_r ?
                    (7'd64 + {1'b0, line_word_address_i}) :
                    {1'b0, line_word_address_i}
            ];
        end
    end

    always_ff @(posedge clk_i or negedge reset_n_i) begin
        if (!reset_n_i) begin
            selected_buffer_r <= 1'b0;
            cache_valid_r <= 2'b00;
            cache_bank_r <= 2'b00;
            cache_line_r[0] <= 8'd0;
            cache_line_r[1] <= 8'd0;
            current_bank_r <= 1'b0;
            current_line_r <= 8'd0;
            pending_current_valid_r <= 1'b0;
            pending_current_bank_r <= 1'b0;
            pending_current_line_r <= 8'd0;
            pending_prefetch_valid_r <= 1'b0;
            pending_prefetch_bank_r <= 1'b0;
            pending_prefetch_line_r <= 8'd0;
            fetch_state_r <= FETCH_IDLE;
            fetch_buffer_r <= 1'b0;
            fetch_bank_r <= 1'b0;
            fetch_line_r <= 8'd0;
            fetch_word_r <= 6'd0;
            fetch_address_r <= 21'd0;
            fetch_cancel_r <= 1'b0;
            line_ready_o <= 1'b0;
        end else if (!system_reset_n_w) begin
            // Cached rows belong to the display mode being abandoned.  Drop
            // pending and unissued work immediately.  If a read was already
            // accepted, remain non-idle until its delayed ready pulse arrives
            // but do not continue with the other 39 words after Reset.
            cache_valid_r <= 2'b00;
            pending_current_valid_r <= 1'b0;
            pending_prefetch_valid_r <= 1'b0;
            line_ready_o <= 1'b0;

            if (fetch_state_r == FETCH_WAIT) begin
                if (read_ready_w) begin
                    fetch_state_r <= FETCH_IDLE;
                    fetch_cancel_r <= 1'b0;
                end else begin
                    fetch_cancel_r <= 1'b1;
                end
            end else begin
                fetch_state_r <= FETCH_IDLE;
                fetch_cancel_r <= 1'b0;
            end
        end else begin
            // A current-row request also selects the cache read bank.
            if (line_request_i) begin
                current_bank_r <= line_bank_i;
                current_line_r <= line_number_i;
                pending_current_valid_r <= 1'b0;

                if (line_hit_0_w) begin
                    selected_buffer_r <= 1'b0;
                    line_ready_o <= 1'b1;
                end else if (line_hit_1_w) begin
                    selected_buffer_r <= 1'b1;
                    line_ready_o <= 1'b1;
                end else if (line_fetch_hit_w) begin
                    selected_buffer_r <= fetch_buffer_r;
                    line_ready_o <= 1'b0;
                end else if (line_pending_prefetch_hit_w) begin
                    // The idle fetcher may consume this prefetch on the same
                    // edge. Coalesce the current request with it instead of
                    // leaving a duplicate current-row fetch queued behind it.
                    line_ready_o <= 1'b0;
                end else begin
                    pending_current_valid_r <= 1'b1;
                    pending_current_bank_r <= line_bank_i;
                    pending_current_line_r <= line_number_i;
                    line_ready_o <= 1'b0;
                end
            end

            // Speculation is deliberately only one row deep.  A current-row
            // miss always wins when the fetcher becomes idle.
            if (prefetch_request_i &&
                !prefetch_hit_0_w &&
                !prefetch_hit_1_w &&
                !prefetch_fetch_hit_w) begin
                pending_prefetch_valid_r <= 1'b1;
                pending_prefetch_bank_r <= prefetch_bank_i;
                pending_prefetch_line_r <= prefetch_line_i;
            end

            case (fetch_state_r)
                FETCH_IDLE: begin
                    if (pending_current_valid_r) begin
                        fetch_buffer_r <= ~selected_buffer_r;
                        selected_buffer_r <= ~selected_buffer_r;
                        cache_valid_r[~selected_buffer_r] <= 1'b0;
                        fetch_bank_r <= pending_current_bank_r;
                        fetch_line_r <= pending_current_line_r;
                        fetch_word_r <= 6'd0;
                        fetch_address_r <=
                            (pending_current_bank_r ?
                                PAGE1_WORD_BASE : PAGE0_WORD_BASE) +
                            {8'd0, pending_current_line_r, 5'd0} +
                            {10'd0, pending_current_line_r, 3'd0};
                        pending_current_valid_r <= 1'b0;
                        fetch_state_r <= FETCH_ISSUE;
                    end else if (pending_prefetch_valid_r) begin
                        fetch_buffer_r <= ~selected_buffer_r;
                        cache_valid_r[~selected_buffer_r] <= 1'b0;
                        fetch_bank_r <= pending_prefetch_bank_r;
                        fetch_line_r <= pending_prefetch_line_r;
                        fetch_word_r <= 6'd0;
                        fetch_address_r <=
                            (pending_prefetch_bank_r ?
                                PAGE1_WORD_BASE : PAGE0_WORD_BASE) +
                            {8'd0, pending_prefetch_line_r, 5'd0} +
                            {10'd0, pending_prefetch_line_r, 3'd0};
                        pending_prefetch_valid_r <= 1'b0;
                        fetch_state_r <= FETCH_ISSUE;
                    end
                end

                FETCH_ISSUE: begin
                    if (fetch_issue_w)
                        fetch_state_r <= FETCH_WAIT;
                end

                FETCH_WAIT: begin
                    if (read_ready_w) begin
                        if (fetch_cancel_r) begin
                            fetch_state_r <= FETCH_IDLE;
                            fetch_cancel_r <= 1'b0;
                        end else begin
                            line_buffer_r[
                                fetch_buffer_r ?
                                    (7'd64 + {1'b0, fetch_word_r}) :
                                    {1'b0, fetch_word_r}
                            ] <= read_q_w;

                            if (fetch_word_r == WORDS_PER_LINE - 1) begin
                                cache_valid_r[fetch_buffer_r] <= 1'b1;
                                cache_bank_r[fetch_buffer_r] <=
                                    fetch_bank_r;
                                cache_line_r[fetch_buffer_r] <=
                                    fetch_line_r;

                                if ((line_request_i &&
                                     line_fetch_hit_w) ||
                                    (!line_request_i &&
                                     (current_bank_r == fetch_bank_r) &&
                                     (current_line_r == fetch_line_r))) begin
                                    selected_buffer_r <= fetch_buffer_r;
                                    line_ready_o <= 1'b1;
                                end

                                fetch_state_r <= FETCH_IDLE;
                            end else begin
                                fetch_word_r <= fetch_word_r + 6'd1;
                                fetch_address_r <=
                                    fetch_address_r + 21'd1;
                                fetch_state_r <= FETCH_GAP;
                            end
                        end
                    end
                end

                FETCH_GAP: begin
                    fetch_state_r <= FETCH_ISSUE;
                end

                default: begin
                    fetch_state_r <= FETCH_IDLE;
                end
            endcase
        end
    end

endmodule
