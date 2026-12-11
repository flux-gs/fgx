`timescale 1ns/1ps

// Exact Gowin SDPB check for the indexed text-overlay line-buffer contract.
//
// From the repository root:
// iverilog -g2012 -s indexed_overlay_sdpb_tb \
//     -o /tmp/indexed_overlay_sdpb_tb.out \
//     /Applications/GowinIDE.app/Contents/Resources/Gowin_EDA/IDE/simlib/gw2a/prim_sim.v \
//     boards/a2n20v2-GS/tests/indexed_overlay_sdpb_tb.sv
// vvp /tmp/indexed_overlay_sdpb_tb.out

module indexed_overlay_sdpb_tb;

    logic clk_logic = 1'b0;
    logic clk_pixel = 1'b0;
    logic write_enable = 1'b0;
    logic [8:0] write_address = 9'd0;
    logic [31:0] write_data = 32'd0;
    logic [8:0] read_address = 9'd0;
    logic [31:0] behavioral_memory [0:511];
    logic [31:0] behavioral_read_r = 32'd0;
    wire [31:0] physical_read_w;
    integer failures = 0;
    integer address_index;

    always #5 clk_logic = ~clk_logic;
    always #3 clk_pixel = ~clk_pixel;

    always_ff @(posedge clk_logic) begin
        if (write_enable)
            behavioral_memory[write_address] <= write_data;
    end

    // This is the exact inferred-array read contract used by
    // indexed_framebuffer_720p: one clk_pixel-registered read.
    always_ff @(posedge clk_pixel) begin
        behavioral_read_r <= behavioral_memory[read_address];
    end

    // A 512x32 inferred array consumes one GW2A SDPB. For width 32, A[13:5]
    // is the word address and A[3:0] is the byte-write mask.
    SDPB #(
        .READ_MODE(1'b0),
        .BIT_WIDTH_0(32),
        .BIT_WIDTH_1(32),
        .BLK_SEL_0(3'b000),
        .BLK_SEL_1(3'b000),
        .RESET_MODE("SYNC")
    ) physical_line_buffer (
        .DO(physical_read_w),
        .DI(write_data),
        .BLKSELA(3'b000),
        .BLKSELB(3'b000),
        .ADA({write_address, 1'b0, 4'b1111}),
        .ADB({read_address, 5'b00000}),
        .CLKA(clk_logic),
        .CLKB(clk_pixel),
        .CEA(write_enable),
        .CEB(1'b1),
        .OCE(1'b0),
        .RESETA(1'b0),
        .RESETB(1'b0)
    );

    task automatic check(input logic condition, input string message);
        if (condition !== 1'b1) begin
            $error("%s", message);
            failures = failures + 1;
        end
    endtask

    task automatic write_word(
        input logic [8:0] address,
        input logic [31:0] data
    );
        begin
            @(negedge clk_logic);
            write_address = address;
            write_data = data;
            write_enable = 1'b1;
            @(posedge clk_logic);
            #1;
            @(negedge clk_logic);
            write_enable = 1'b0;
        end
    endtask

    task automatic read_and_compare(
        input logic [8:0] address,
        input logic [31:0] expected,
        input string message
    );
        begin
            @(negedge clk_pixel);
            read_address = address;
            @(posedge clk_pixel);
            #1;
            check(behavioral_read_r == expected, message);
            check(physical_read_w == expected, message);
            check(physical_read_w == behavioral_read_r,
                "physical SDPB latency differs from inferred-array model");
        end
    endtask

    initial begin
        // Give every address a value that identifies its bank, column, and
        // byte lane. In particular, neither bank's column zero resembles the
        // $33333333 graphics-fill poison seen in the hardware symptom.
        for (address_index = 0; address_index < 512;
             address_index = address_index + 1)
            write_word(
                address_index[8:0],
                32'h8000_0000 |
                {15'd0, address_index[8], 7'd0,
                 address_index[7:0]}
            );

        // Emulate the horizontal-blank to x=0 transition. The inactive mapper
        // parks on even-bank cell zero; the first active pixel of an odd row
        // must select odd-bank cell zero after exactly one registered read.
        repeat (4)
            read_and_compare(9'h000, 32'h8000_0000,
                "even-bank column zero read incorrectly");
        read_and_compare(9'h100, 32'h8000_8000,
            "odd-bank x=0 retained the inactive even-bank word");
        repeat (15)
            read_and_compare(9'h100, 32'h8000_8000,
                "odd-bank column zero was not stable for a complete cell");

        read_and_compare(9'h101, 32'h8000_8001,
            "odd-bank column one read incorrectly");
        read_and_compare(9'h14F, 32'h8000_804f,
            "odd-bank final visible column read incorrectly");

        // Exercise the following line boundary and several nonsequential
        // addresses. This catches a missing/aliased bank bit as well as a
        // hidden pipeline stage.
        read_and_compare(9'h000, 32'h8000_0000,
            "even-bank x=0 retained the preceding odd-bank word");
        read_and_compare(9'h001, 32'h8000_0001,
            "even-bank column one read incorrectly");
        read_and_compare(9'h037, 32'h8000_0037,
            "even-bank interior cell read incorrectly");
        read_and_compare(9'h12A, 32'h8000_802a,
            "odd-bank interior cell read incorrectly");

        if (failures == 0) begin
            $display(
                "PASS: exact SDPB matches one-cycle overlay line-buffer reads"
            );
            $finish;
        end else begin
            $fatal(1, "FAIL: %0d overlay SDPB checks failed", failures);
        end
    end

endmodule
