`timescale 1ns/1ps

// From the repository root:
// iverilog -g2012 -s enhanced_text_cell_fill_tb \
//     -o /tmp/enhanced_text_cell_fill_tb.out \
//     hdl/video/enhanced_text_cell_fill.sv \
//     boards/a2n20v2-GS/tests/enhanced_text_cell_fill_tb.sv
// vvp /tmp/enhanced_text_cell_fill_tb.out

module enhanced_text_cell_fill_tb;

    localparam logic [20:0] BASE = 21'h020000;

    logic clk = 1'b0;
    logic reset_n = 1'b0;
    logic abort = 1'b0;
    logic start = 1'b0;
    logic [15:0] count = 16'd0;
    logic [7:0] col = 8'd0;
    logic [7:0] row = 8'd0;
    logic [31:0] data = 32'd0;
    logic [7:0] columns = 8'd80;
    logic [7:0] rows = 8'd45;
    logic [7:0] origin = 8'd0;
    logic [20:0] row_address;
    logic [7:0] ring_row_r;
    logic [7:0] memory_row_r;
    logic grant = 1'b1;
    integer cycle = 0;
    integer failures = 0;

    wire [7:0] row_o;
    wire request;
    wire [20:0] address;
    wire [31:0] data_o;
    wire active;
    wire accept = request && grant && (cycle % 3 != 1);

    logic [20:0] seen_addr [0:8191];
    logic [31:0] seen_data [0:8191];
    integer seen = 0;

    always #5 clk = ~clk;

    enhanced_text_cell_fill dut (
        .clk_i(clk), .reset_n_i(reset_n), .abort_i(abort),
        .start_i(start), .count_i(count), .col_i(col), .row_i(row),
        .data_i(data), .columns_i(columns), .rows_i(rows),
        .row_address_i(row_address), .accept_i(accept),
        .row_o(row_o), .request_o(request), .address_o(address),
        .data_o(data_o), .active_o(active)
    );

    // The parent: the ring row, the row map (here reversing the rows, so a
    // fill that ignored it would land on the wrong rows), then the row's
    // address, one register each.
    always @(posedge clk) begin
        cycle <= cycle + 1;
        ring_row_r <= (row_o + origin) % rows;
        memory_row_r <= rows - 1 - ring_row_r;
        row_address <= BASE + memory_row_r * columns;
        if (accept) begin
            seen_addr[seen] = address;
            seen_data[seen] = data_o;
            seen = seen + 1;
        end
    end

    task automatic check(input logic condition, input string message);
        if (condition !== 1'b1) begin
            $error("%s", message);
            failures = failures + 1;
        end
    endtask

    task automatic start_fill(input logic [7:0] c, input logic [7:0] r, input logic [15:0] n, input logic [31:0] val);
        begin
            @(negedge clk);
            col = c; row = r; count = n; data = val; start = 1'b1;
            @(negedge clk);
            start = 1'b0;
        end
    endtask

    task automatic wait_done;
        integer n;
        begin
            n = 0;
            while (active && n < 100000) begin
                @(negedge clk);
                n = n + 1;
            end
            check(!active, "a fill never ended");
        end
    endtask

    task automatic expect_run(input integer from, input integer n, input integer c0, input integer r0, input logic [31:0] val);
        integer i, c, r;
        logic [20:0] want;
        begin
            c = c0;
            r = r0;
            for (i = 0; i < n; i = i + 1) begin
                want = BASE + (rows - 1 - ((r + origin) % rows)) * columns + c;
                check(seen_addr[from + i] === want,
                    $sformatf("cell %0d at %h, want %h (%0d,%0d)",
                              from + i, seen_addr[from + i], want, c, r));
                check(seen_data[from + i] === val,
                    $sformatf("cell %0d carried %h, want %h",
                              from + i, seen_data[from + i], val));
                c = c + 1;
                if (c == columns) begin
                    c = 0;
                    r = r + 1;
                end
            end
        end
    endtask

    integer base;

    initial begin
        repeat (3) @(posedge clk);
        @(negedge clk);
        reset_n = 1'b1;

        // Across a row end.
        base = seen;
        start_fill(78, 2, 4, 32'h05_00_07_41);
        check(active, "active_o low right after start_i");
        wait_done;
        check(seen - base == 4, $sformatf("row-end fill: %0d cells, want 4", seen - base));
        expect_run(base, 4, 78, 2, 32'h05_00_07_41);

        // A whole screen through the ring, origin 44.
        origin = 8'd44;
        base = seen;
        start_fill(0, 0, 80 * 45, 32'h05_04_01_20);
        wait_done;
        check(seen - base == 3600, $sformatf("screen fill: %0d cells, want 3600", seen - base));
        expect_run(base, 3600, 0, 0, 32'h05_04_01_20);

        // Clipped at the last row.
        base = seen;
        start_fill(70, 44, 100, 32'h05_00_01_2e);
        wait_done;
        check(seen - base == 10, $sformatf("clipped fill: %0d cells, want 10", seen - base));
        expect_run(base, 10, 70, 44, 32'h05_00_01_2e);

        // 160 columns, 8x16 cells: one row of a 160x45 page.
        columns = 8'd160;
        origin = 8'd3;
        base = seen;
        start_fill(1, 44, 159, 32'h05_00_01_20);
        wait_done;
        check(seen - base == 159, $sformatf("160-column fill: %0d cells, want 159", seen - base));
        expect_run(base, 159, 1, 44, 32'h05_00_01_20);

        // Nothing for a zero count or a start outside the grid.
        base = seen;
        start_fill(0, 7, 0, 32'h05_00_01_21);
        check(!active, "a zero fill started");
        start_fill(160, 7, 5, 32'h05_00_01_21);
        check(!active, "a fill outside the columns started");
        start_fill(0, 45, 5, 32'h05_00_01_21);
        check(!active, "a fill outside the rows started");
        repeat (10) @(negedge clk);
        check(seen == base, "a refused fill wrote cells");

        // No grant, no cells: the queue is the parent's to give.
        grant = 1'b0;
        base = seen;
        start_fill(0, 0, 3, 32'h05_00_01_22);
        repeat (50) @(negedge clk);
        check(seen == base && active, "a fill wrote without a grant, or gave up");
        grant = 1'b1;
        wait_done;
        check(seen - base == 3, "a delayed fill did not finish");

        // Abort ends a fill at once.
        base = seen;
        start_fill(0, 0, 160 * 45, 32'h05_00_01_23);
        repeat (40) @(negedge clk);
        abort = 1'b1;
        @(negedge clk);
        abort = 1'b0;
        check(!active, "abort_i did not end the fill");
        check(seen - base < 160 * 45, "the aborted fill ran to the end");

        if (failures == 0) begin
            $display("PASS: cell fill across rows, through the ring, clipped, gated and aborted");
            $finish;
        end
        $fatal(1, "%0d failure(s)", failures);
    end

endmodule
