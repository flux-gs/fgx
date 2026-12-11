`timescale 1ns / 1ps

module vgc_attribute_index_tb;

    logic [31:0] pixel_word;
    logic [31:0] attribute_word;
    logic [3:0] pixel_sub_count;
    logic color_fill;
    logic [7:0] previous_index;
    wire [7:0] index;
    integer errors;

    vgc_attribute_index_decoder dut (
        .pixel_word_i(pixel_word),
        .attribute_word_i(attribute_word),
        .pixel_sub_count_i(pixel_sub_count),
        .color_fill_i(color_fill),
        .previous_index_i(previous_index),
        .index_o(index)
    );

    task automatic check_index(
        input logic [3:0] sub_count,
        input logic [7:0] expected
    );
        begin
            pixel_sub_count = sub_count;
            #1;
            if (index !== expected) begin
                $display(
                    "FAIL: sub=%0d expected=%02h actual=%02h",
                    sub_count, expected, index
                );
                errors = errors + 1;
            end
        end
    endtask

    initial begin
        errors = 0;
        pixel_word = 32'hA1B2C3D4;
        attribute_word = 32'h56789ABC;
        color_fill = 1'b0;
        previous_index = 8'hEE;

        check_index(4'd0, 8'hBD);
        check_index(4'd1, 8'hBD);
        check_index(4'd2, 8'hC4);
        check_index(4'd3, 8'hC4);
        check_index(4'd4, 8'h9C);
        check_index(4'd5, 8'h9C);
        check_index(4'd6, 8'hA3);
        check_index(4'd7, 8'hA3);
        check_index(4'd8, 8'h7B);
        check_index(4'd9, 8'h7B);
        check_index(4'd10, 8'h82);
        check_index(4'd11, 8'h82);
        check_index(4'd12, 8'h5A);
        check_index(4'd13, 8'h5A);
        check_index(4'd14, 8'h61);
        check_index(4'd15, 8'h61);

        // Enhanced color fill repeats the complete eight-bit index, including
        // its palette selector, when the conventional color nibble is zero.
        pixel_word = 32'h00000000;
        attribute_word = 32'h12345678;
        color_fill = 1'b1;
        previous_index = 8'hE7;
        check_index(4'd0, 8'hE7);
        check_index(4'd15, 8'hE7);

        if (errors == 0)
            $display("PASS: enhanced SHR attribute nibble ordering and fill");
        else
            $display("FAIL: enhanced SHR decoder (%0d errors)", errors);

        $finish;
    end

endmodule
