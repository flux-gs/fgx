// $C0B0 write validation.
//
// Control: [7] enable, [6] test pattern, [5] display page, [4] draw page,
// [3] pixel pointer auto-increment, [2:0] format.  Every enabling write
// needs auto-increment, which rejects likely stale writes from the adjacent
// DOC window (notably $E1 and $A0) instead of letting them seize HDMI output.
//
// The formats are 000 and its alias 100, 640x360 pixels, and 111, the
// extended format: taken only while the register file's $010A names a valid
// extended mode (8, 160x45 in 8x16 cells; 9, 1280x720 pixels) and the test pattern bit is clear,
// so a stray $FF or $EF stays refused even while a driver has armed it.

module a2fpga_control_valid (
    input  logic [7:0] data_i,
    input  logic [7:0] ext_format_i,
    output logic       valid_o
);

    localparam logic [7:0] EXT_TEXT_160X45 = 8'h08;
    localparam logic [7:0] EXT_PIXELS_720P = 8'h09;

    wire pixels_w = data_i[1:0] == 2'b00;
    wire extended_w = (data_i[2:0] == 3'b111) && !data_i[6] &&
                  (ext_format_i == EXT_TEXT_160X45 ||
                   ext_format_i == EXT_PIXELS_720P);

    assign valid_o = !data_i[7] || (data_i[3] && (pixels_w || extended_w));

endmodule
