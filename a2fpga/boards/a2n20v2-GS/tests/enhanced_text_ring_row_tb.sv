`timescale 1ns / 1ps

// From the repository root:
// iverilog -g2012 -s enhanced_text_ring_row_tb \
//     -o /tmp/enhanced_text_ring_row_tb.out \
//     hdl/video/enhanced_text_ring_row.sv \
//     boards/a2n20v2-GS/tests/enhanced_text_ring_row_tb.sv
// vvp /tmp/enhanced_text_ring_row_tb.out

module enhanced_text_ring_row_tb;
    logic [2:0] mode = 3'b111;
    logic [7:0] row = 8'd0, origin = 8'd0;
    wire [7:0] rows, columns, ring;
    integer failures = 0, want;

    enhanced_text_ring_row dut (.mode_i(mode), .row_i(row), .origin_i(origin),
        .rows_o(rows), .columns_o(columns), .ring_row_o(ring));

    initial begin
        // Every row at every origin; one past the last row acts as zero.
        for (integer o = 0; o < 256; o = o + 1)
            for (integer r = 0; r < 45; r = r + 1) begin
                origin = o[7:0]; row = r[7:0]; #1;
                want = (r + (o < 45 ? o : 0)) % 45;
                if (ring !== want[7:0]) failures = failures + 1;
            end
        if (columns !== 8'd160 || rows !== 8'd45) failures = failures + 1;
        for (integer m = 0; m < 7; m = m + 1) begin
            mode = m[2:0]; #1;
            if (columns !== 8'd0 || rows !== 8'd0) failures = failures + 1;
        end
        if (failures == 0) $display("PASS: the text grid and its ring");
        else $fatal(1, "FAIL: %0d ring row checks", failures);
        $finish;
    end
endmodule
