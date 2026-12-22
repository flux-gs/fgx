`timescale 1ns / 1ps

// From the repository root:
// iverilog -g2012 -s a2fpga_control_valid_tb \
//     -o /tmp/a2fpga_control_valid_tb.out \
//     hdl/video/a2fpga_control_valid.sv \
//     boards/a2n20v2-GS/tests/a2fpga_control_valid_tb.sv
// vvp /tmp/a2fpga_control_valid_tb.out

module a2fpga_control_valid_tb;

    logic [7:0] data = 8'h00;
    logic [7:0] ext_format = 8'h00;
    wire valid;

    integer failures = 0;

    a2fpga_control_valid dut (
        .data_i(data),
        .ext_format_i(ext_format),
        .valid_o(valid)
    );

    task automatic expect_valid(
        input logic [7:0] value,
        input logic [7:0] ext,
        input logic expected,
        input string message
    );
        begin
            data = value;
            ext_format = ext;
            #1;
            if (valid !== expected) begin
                $error("%s: $%02h with $010A=$%02h gave %0b", message, value,
                    ext, valid);
                failures = failures + 1;
            end
        end
    endtask

    initial begin
        // A disabling write is always taken.
        expect_valid(8'h48, 8'h00, 1'b1, "disable");
        expect_valid(8'h00, 8'h00, 1'b1, "all clear");
        // Enabling writes need auto-increment (bit 3).
        expect_valid(8'h88, 8'h00, 1'b1, "640x360");
        expect_valid(8'h8C, 8'h00, 1'b1, "640x360, the alias");
        expect_valid(8'hC8, 8'h00, 1'b1, "640x360, the test pattern");
        expect_valid(8'h80, 8'h00, 1'b0, "640x360 without bit 3");
        // Formats this card does not have.
        expect_valid(8'h89, 8'h08, 1'b0, "format 1");
        expect_valid(8'h8A, 8'h08, 1'b0, "format 2");
        expect_valid(8'h8B, 8'h08, 1'b0, "format 3");
        expect_valid(8'h8D, 8'h08, 1'b0, "format 5");
        expect_valid(8'h8E, 8'h08, 1'b0, "format 6");
        expect_valid(8'hE1, 8'h00, 1'b0, "stray $E1");
        expect_valid(8'hA0, 8'h00, 1'b0, "stray $A0");
        // Format 111 is the extended format: refused unless $010A holds a
        // valid extended mode, and never with the test pattern (bit 6) set.
        expect_valid(8'h8F, 8'h00, 1'b0, "111 unarmed");
        expect_valid(8'h8F, 8'h08, 1'b1, "111 armed for 160x45");
        expect_valid(8'hAF, 8'h08, 1'b1, "111 armed, display page 1");
        expect_valid(8'hCF, 8'h08, 1'b0, "111 armed with the test pattern");
        expect_valid(8'hFF, 8'h08, 1'b0, "stray $FF while armed");
        expect_valid(8'hEF, 8'h08, 1'b0, "stray $EF while armed");
        expect_valid(8'h8F, 8'h07, 1'b0, "111 with an unknown extended mode");
        expect_valid(8'h8F, 8'h09, 1'b1, "111 armed for 1280x720");
        expect_valid(8'hEF, 8'h09, 1'b0, "stray $EF while armed for 1280x720");
        expect_valid(8'h8F, 8'h0A, 1'b0, "111 with mode 10");
        expect_valid(8'h87, 8'h08, 1'b0, "111 armed without bit 3");

        if (failures == 0)
            $display("PASS: a2fpga control write validation");
        else
            $fatal(1, "FAIL: %0d control validation checks", failures);
        $finish;
    end

endmodule
