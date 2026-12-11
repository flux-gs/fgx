// $C0B0 write validation.
//
// Control: [7] enable, [6] test pattern, [5] display page, [4] draw page,
// [3] pixel pointer auto-increment, [2:0] format.  Every enabling write
// needs auto-increment, which rejects likely stale writes from the adjacent
// DOC window (notably $E1 and $A0) instead of letting them seize HDMI output.
//
// Format 111 is the extended format: an enabling write of it is taken only
// while the register file's $010A names a valid extended mode (8, 160x45 in
// 8x16 cells) and the test pattern bit is clear, so a stray $FF or $EF stays
// refused even while a driver has armed it.

module a2fpga_control_valid (
    input  logic [7:0] data_i,
    input  logic [7:0] ext_format_i,
    output logic       valid_o
);

    localparam logic [2:0] FORMAT_EXTENDED = 3'b111;
    localparam logic [7:0] EXT_TEXT_160X45 = 8'h08;

    wire extended_armed_w = (ext_format_i == EXT_TEXT_160X45) && !data_i[6];

    assign valid_o = !data_i[7] ||
        (data_i[3] &&
         ((data_i[2:0] != FORMAT_EXTENDED) || extended_armed_w));

endmodule
