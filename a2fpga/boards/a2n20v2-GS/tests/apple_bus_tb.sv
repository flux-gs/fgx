// When an answer of the card is on the Apple's data bus.
//
// The bridge drives the bus from soon after phi0 begins, and with the byte it was given
// last.  So the byte that is read has to be there early: a machine that takes the data
// before phi0 ends gets the read before's otherwise.  A byte that is ready only later in
// phi0, as one of the sound memory, has to come still.
//
// The bridge here is what apple_bus.sv says of it: at select 1, wr_n low takes a byte.
//
// From a2fpga/:
// $ verilator --binary --timing -Wno-fatal -Wno-lint -Wno-style --top-module apple_bus_tb -Mdir /tmp/apple_bus_tb \
//     hdl/bus/a2bus_if.sv hdl/bus/a2bus_control_if.sv hdl/support/cdc.sv \
//     hdl/support/cdc_denoise.sv hdl/bus/a2bus_timing.sv hdl/bus/apple_bus.sv \
//     boards/a2n20v2-GS/tests/apple_bus_tb.sv && /tmp/apple_bus_tb/Vapple_bus_tb
// With -GEARLY=63 there is no early answer, and it must fail.
`timescale 1ns/1ps
module apple_bus_tb;
    parameter int EARLY = 1;
    localparam real HALF = 489.0;           // of a cycle of 1.0227 MHz
    localparam real SOON = 260.0;           // the answer has to be there by then

    logic clk = 0, phi1 = 1, clk7 = 0, rst = 0;
    always #9.26 clk = ~clk;
    always #69.84 clk7 = ~clk7;

    a2bus_if bus();
    a2bus_control_if control();
    assign control.ready = 1'b1;
    assign control.reset_hold = 1'b0;

    logic [15:0] addr = 16'h0300;
    logic rw_n = 1;
    logic [7:0] apple = 8'h00;              // what the Apple writes
    wire [2:0] sel;
    wire d_oe_n, wr_n, fpga_oe;
    wire [7:0] from_fpga;
    logic [7:0] to_fpga, latch = 8'h00;
    always_comb
        case (sel)
            3'd1:    to_fpga = apple;
            3'd2:    to_fpga = addr[7:0];
            3'd3:    to_fpga = addr[15:8];
            3'd4:    to_fpga = 8'h00;       // m2sel_n and m2b0
            default: to_fpga = {7'h7F, rw_n};
        endcase
    always @(posedge clk) #1 if (!wr_n && sel == 3'd1) latch = from_fpga;

    // The card: $C0B0-$C0B3 say A2FG at once; $C0B9 has its byte 8 clocks into phi0.
    logic [3:0] since = 0;
    always @(posedge clk) since <= !bus.phi0 ? 4'd0 : since == 4'd15 ? since : since + 4'd1;
    logic [7:0] sound = 8'h00;
    logic [7:0] answer;
    always_comb
        case (bus.addr[3:0])
            4'h0:    answer = 8'h41;
            4'h1:    answer = 8'h32;
            4'h2:    answer = 8'h46;
            4'h3:    answer = 8'h47;
            default: answer = since >= 4'd8 ? sound : 8'hFF;
        endcase
    wire answers = bus.phi0 && bus.rw_n && !bus.m2sel_n && bus.addr[15:4] == 12'hC0B;

    apple_bus #(.GS_ONLY(1'b1), .INH_OUT_ENABLE(1'b0), .EARLY_COUNT(EARLY)) apple_bus (
        .clk_logic_i(clk), .clk_pixel_i(clk),
        .system_reset_n_i(rst), .device_reset_n_i(rst),
        .a2_phi1_i(phi1), .a2_q3_i(1'b0), .a2_7M_i(clk7),
        .a2bus_if(bus), .a2bus_control_if(control),
        .a2_bridge_sel_o(sel), .a2_bridge_bus_a_oe_n_o(), .a2_bridge_bus_d_oe_n_o(d_oe_n),
        .a2_bridge_rd_n_o(), .a2_bridge_wr_n_o(wr_n),
        .a2_bridge_d_i(to_fpga), .a2_bridge_d_o(from_fpga), .a2_bridge_d_oe_o(fpga_oe),
        .data_out_en_i(answers), .data_out_i(answer),
        .irq_n_i(1'b1), .inh_n_i(1'b1), .dip_switches_n_o(), .sleep_o());

    int bad = 0, strobes = 0, writes_seen = 0;
    logic [7:0] taken = 0;
    always @(posedge clk) if (bus.data_in_strobe) begin
        strobes++;
        taken = bus.data;
        if (!bus.rw_n) writes_seen++;
    end

    // One cycle.  soon and late are what is on the bus then; driven, that the card drives it.
    logic [7:0] soon, late;
    logic driven;
    task automatic cycle(input [15:0] a, input r, input [7:0] d = 8'h00);
        phi1 = 1;
        #60 addr = a; rw_n = r; apple = d;
        #(HALF - 60) phi1 = 0;
        #SOON soon = latch; driven = !d_oe_n;
        #(HALF - SOON - 30) late = latch;
        #30;
    endtask
    task automatic check(input ok, input string what);
        if (!ok) begin bad++; $display("WRONG: %s ($%h: soon %h, late %h)", what, addr, soon, late); end
    endtask

    initial begin
        #200 rst = 1;
        repeat (4) cycle(16'h0300, 1);
        for (int k = 0; k < 400; k++) begin
            #($urandom_range(0, 18));       // the clocks drift past each other
            cycle(16'hC0B0 + 16'(k % 4), 1);
            check(driven, "the card does not answer");
            case (k % 4)
                0: check(soon == 8'h41 && late == 8'h41, "A");
                1: check(soon == 8'h32 && late == 8'h32, "2");
                2: check(soon == 8'h46 && late == 8'h46, "F");
                3: check(soon == 8'h47 && late == 8'h47, "G");
            endcase
            if (k % 5 == 0) begin
                sound = 8'($urandom);
                cycle(16'hC0B9, 1);
                check(late == sound, "a byte that is ready late");
            end
            if (k % 7 == 0) begin
                strobes = 0;
                writes_seen = 0;
                cycle(16'hC0B1, 0, 8'(k));
                cycle(16'h0300, 1);
                check(!driven && writes_seen == 1 && strobes == 2, "a write");
            end
        end
        if (bad == 0) $display("apple_bus_tb: PASS");
        else          $display("apple_bus_tb: FAIL, %0d wrong", bad);
        $finish;
    end
endmodule
