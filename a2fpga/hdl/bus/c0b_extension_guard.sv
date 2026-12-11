// Locked-by-default access guard for the A2FPGA $C0B0-$C0BF extension window.
//
// $C0B0-$C0BF is also the standard slot-3 device-I/O range.  A disk or other
// slot driver may legitimately touch it while A2FPGA software is inside an
// operating-system call.  The extension blocks must therefore neither change
// state nor drive the Apple data bus until software explicitly unlocks them.
//
// Unlock with three consecutive writes to $C0BE:
//
//     $A2, $5A, $C3
//
// Writing $00 to $C0BE while unlocked relocks the window.  That write is still
// visible to the indexed block, where it also disarms enhanced-text E1 capture.
//
// The one exception to silence: while locked, reads of $C0B0-$C0B3 return
// the constant "A2FG" so an operating system can identify the card without
// writing to slot 3.  Once unlocked those addresses are ordinary registers.

module c0b_extension_guard #(
    parameter integer UNLOCK_TIMEOUT_CYCLES = 4096
) (
    input  logic        clk_i,
    input  logic        reset_n_i,
    input  logic        phi0_i,
    input  logic        m2sel_n_i,
    input  logic        rw_n_i,
    input  logic [15:0] addr_i,
    input  logic [7:0]  data_i,
    input  logic        data_in_strobe_i,

    output logic        access_enabled_o,
    output logic        signature_rd_o,
    output logic [7:0]  signature_data_o
);

    localparam logic [15:0] GUARD_ADDR = 16'hC0BE;
    localparam logic [7:0] UNLOCK_BYTE_0 = 8'hA2;
    localparam logic [7:0] UNLOCK_BYTE_1 = 8'h5A;
    localparam logic [7:0] UNLOCK_BYTE_2 = 8'hC3;
    localparam logic [7:0] LOCK_BYTE = 8'h00;

    localparam integer TIMEOUT_WIDTH =
        (UNLOCK_TIMEOUT_CYCLES <= 1) ?
            1 : $clog2(UNLOCK_TIMEOUT_CYCLES);

    assign signature_rd_o =
        phi0_i &&
        !m2sel_n_i &&
        rw_n_i &&
        !access_enabled_o &&
        (addr_i[15:2] == 14'h302C);   // $C0B0-$C0B3

    always_comb begin
        case (addr_i[1:0])
            2'd0: signature_data_o = 8'h41;   // 'A'
            2'd1: signature_data_o = 8'h32;   // '2'
            2'd2: signature_data_o = 8'h46;   // 'F'
            default: signature_data_o = 8'h47; // 'G'
        endcase
    end

    logic [1:0] unlock_state_r;
    logic [TIMEOUT_WIDTH-1:0] unlock_timeout_r;

    wire guard_write_w =
        phi0_i &&
        !m2sel_n_i &&
        !rw_n_i &&
        data_in_strobe_i &&
        (addr_i == GUARD_ADDR);

    wire timeout_expired_w =
        unlock_timeout_r ==
            TIMEOUT_WIDTH'(UNLOCK_TIMEOUT_CYCLES - 1);

    always_ff @(posedge clk_i or negedge reset_n_i) begin
        if (!reset_n_i) begin
            access_enabled_o <= 1'b0;
            unlock_state_r <= 2'd0;
            unlock_timeout_r <= '0;
        end else if (access_enabled_o) begin
            unlock_state_r <= 2'd0;
            unlock_timeout_r <= '0;
            if (guard_write_w && (data_i == LOCK_BYTE))
                access_enabled_o <= 1'b0;
        end else if (guard_write_w) begin
            unlock_timeout_r <= '0;
            case (unlock_state_r)
                2'd0: begin
                    unlock_state_r <=
                        (data_i == UNLOCK_BYTE_0) ? 2'd1 : 2'd0;
                end
                2'd1: begin
                    if (data_i == UNLOCK_BYTE_1)
                        unlock_state_r <= 2'd2;
                    else
                        unlock_state_r <=
                            (data_i == UNLOCK_BYTE_0) ? 2'd1 : 2'd0;
                end
                2'd2: begin
                    if (data_i == UNLOCK_BYTE_2) begin
                        access_enabled_o <= 1'b1;
                        unlock_state_r <= 2'd0;
                    end else begin
                        unlock_state_r <=
                            (data_i == UNLOCK_BYTE_0) ? 2'd1 : 2'd0;
                    end
                end
                default: unlock_state_r <= 2'd0;
            endcase
        end else if (unlock_state_r != 2'd0) begin
            if (timeout_expired_w) begin
                unlock_state_r <= 2'd0;
                unlock_timeout_r <= '0;
            end else begin
                unlock_timeout_r <= unlock_timeout_r + 1'b1;
            end
        end
    end

endmodule
