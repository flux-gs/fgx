`timescale 1ns / 1ps

// From the repository root:
// iverilog -g2012 -s voc_control_tb \
//     -o /tmp/voc_control_tb.out \
//     boards/a2n20v2-GS/tests/voc_control_tb.sv \
//     hdl/video/voc_control.sv
// vvp /tmp/voc_control_tb.out

// Icarus 13 cannot elaborate the production a2bus_if modport, so the DUT
// exposes an equivalent set of plain simulation ports under this define.
`define VOC_CONTROL_IVERILOG

module voc_control_tb;

    localparam logic [15:0] PAGE_SELECT_ADDR = 16'hC0B1;
    localparam logic [15:0] INTERLACE_ADDR   = 16'hC0B5;
    localparam logic [15:0] EXTENSION_ADDR   = 16'hC0BF;

    logic clk = 1'b0;
    wire [2:0] display_mode;
    wire main_linearize;
    wire write_page0;
    wire aperture_only;
    wire attribute_display;
    wire attribute_write;
    wire [4:0] crop_start_page0;
    wire [4:0] crop_start_page1;
    wire [7:0] data_out;
    wire read_enable;
    integer failures = 0;

    logic system_reset_n;
    logic phi0;
    logic rw_n;
    logic [15:0] addr;
    logic m2sel_n;
    logic [7:0] data;
    logic data_in_strobe;
    logic access_enable;

    always #5 clk = ~clk;

    voc_control dut (
        .clk_logic_i(clk),
        .system_reset_n_i(system_reset_n),
        .phi0_i(phi0),
        .rw_n_i(rw_n),
        .addr_i(addr),
        .m2sel_n_i(m2sel_n),
        .data_i(data),
        .data_in_strobe_i(data_in_strobe),
        .access_enable_i(access_enable),
        .display_mode_o(display_mode),
        .main_linearize_o(main_linearize),
        .write_page0_o(write_page0),
        .aperture_only_o(aperture_only),
        .attribute_display_o(attribute_display),
        .attribute_write_o(attribute_write),
        .crop_start_page0_o(crop_start_page0),
        .crop_start_page1_o(crop_start_page1),
        .data_o(data_out),
        .rd_en_o(read_enable)
    );

    task automatic check(input logic condition, input string message);
        if (condition !== 1'b1) begin
            $error("%s", message);
            failures = failures + 1;
        end
    endtask

    task automatic write_register(
        input logic [15:0] address,
        input logic [7:0] value
    );
        begin
            @(negedge clk);
            phi0 = 1'b1;
            m2sel_n = 1'b0;
            rw_n = 1'b0;
            addr = address;
            data = value;
            data_in_strobe = 1'b1;
            @(posedge clk);
            #1;
            @(negedge clk);
            phi0 = 1'b0;
            m2sel_n = 1'b1;
            rw_n = 1'b1;
            data_in_strobe = 1'b0;
        end
    endtask

    task automatic check_readback(
        input logic [15:0] address,
        input logic [7:0] expected
    );
        begin
            @(negedge clk);
            phi0 = 1'b1;
            m2sel_n = 1'b0;
            rw_n = 1'b1;
            addr = address;
            #1;
            check(read_enable, "register read did not assert read enable");
            check(data_out == expected, "register readback mismatch");
            @(negedge clk);
            phi0 = 1'b0;
            m2sel_n = 1'b1;
        end
    endtask

    initial begin
        system_reset_n = 1'b0;
        phi0 = 1'b0;
        rw_n = 1'b1;
        addr = 16'd0;
        m2sel_n = 1'b1;
        data = 8'd0;
        data_in_strobe = 1'b0;
        access_enable = 1'b1;

        repeat (2) @(posedge clk);
        #1;
        check(display_mode == 3'b000, "reset did not select standard mode");
        check(!main_linearize, "reset did not clear main linearization");
        check(!write_page0, "reset incorrectly selected page-0 writes");
        check(!aperture_only, "reset did not preserve direct page-0 capture");
        check(!attribute_display, "reset did not disable attribute display");
        check(!attribute_write, "reset did not select pixel-plane writes");
        check(crop_start_page0 == 5'd0, "reset did not clear page-0 crop");
        check(crop_start_page1 == 5'd0, "reset did not clear page-1 crop");
        @(negedge clk);
        system_reset_n = 1'b1;

        // The external guard must suppress state changes and read driving,
        // while leaving the already-latched display state undisturbed.
        access_enable = 1'b0;
        write_register(PAGE_SELECT_ADDR, 8'hFD);
        check(!attribute_display,
            "locked extension write changed attribute display");
        check(!attribute_write,
            "locked extension write changed attribute upload");
        @(negedge clk);
        phi0 = 1'b1;
        m2sel_n = 1'b0;
        rw_n = 1'b1;
        addr = PAGE_SELECT_ADDR;
        #1;
        check(!read_enable, "locked extension read drove the Apple bus");
        @(negedge clk);
        phi0 = 1'b0;
        m2sel_n = 1'b1;
        access_enable = 1'b1;

        // Full-byte storage and readback retain the legacy/control bits.
        write_register(PAGE_SELECT_ADDR, 8'h18);
        write_register(INTERLACE_ADDR, 8'h8A);
        write_register(EXTENSION_ADDR, 8'h55);
        check_readback(PAGE_SELECT_ADDR, 8'h18);
        check_readback(INTERLACE_ADDR, 8'h8A);
        check_readback(EXTENSION_ADDR, 8'h55);
        check(main_linearize, "$C0B1 bit 3 was not preserved");
        check(write_page0, "$C0B1 page-0 write selection failed");
        check(!aperture_only, "$C0B1 unexpectedly selected aperture-only capture");
        check(crop_start_page0 == 5'd10, "page-0 crop 10 failed");
        check(crop_start_page1 == 5'd10, "page-1 crop 10 failed");

        // Bit 2 isolates private page 0 from ordinary E0/00 writes without
        // changing the selected E1 upload target.
        write_register(PAGE_SELECT_ADDR, 8'h1C);
        check_readback(PAGE_SELECT_ADDR, 8'h1C);
        check(main_linearize, "$C0B1 bit 3 changed in aperture-only mode");
        check(write_page0, "aperture-only mode changed the page-0 upload target");
        check(aperture_only, "$C0B1 bit 2 did not enable aperture-only capture");

        // Bits 7 and 6 independently select enhanced attribute display and the
        // E1 upload target. Neither may disturb the existing page, linearize,
        // or aperture-only controls.
        write_register(PAGE_SELECT_ADDR, 8'h54);
        check_readback(PAGE_SELECT_ADDR, 8'h54);
        check(!attribute_display, "$C0B1=$54 enabled attribute display during upload");
        check(attribute_write, "$C0B1=$54 did not select attribute-plane writes");
        check(write_page0, "$C0B1=$54 did not select attribute page 0");
        check(aperture_only, "$C0B1=$54 lost aperture-only protection");
        check(!main_linearize, "$C0B1=$54 unexpectedly enabled linearization");

        write_register(PAGE_SELECT_ADDR, 8'h44);
        check_readback(PAGE_SELECT_ADDR, 8'h44);
        check(!attribute_display, "$C0B1=$44 enabled attribute display during upload");
        check(attribute_write, "$C0B1=$44 did not select attribute-plane writes");
        check(!write_page0, "$C0B1=$44 did not select attribute page 1");
        check(aperture_only, "$C0B1=$44 lost aperture-only protection");
        check(!main_linearize, "$C0B1=$44 unexpectedly enabled linearization");

        write_register(PAGE_SELECT_ADDR, 8'hBD);
        check_readback(PAGE_SELECT_ADDR, 8'hBD);
        check(attribute_display, "$C0B1=$BD did not enable attribute display");
        check(!attribute_write, "$C0B1=$BD left the attribute upload target selected");
        check(!write_page0, "$C0B1=$BD unexpectedly selected page-0 writes");
        check(aperture_only, "$C0B1=$BD lost aperture-only protection");
        check(main_linearize, "$C0B1=$BD lost main-page linearization");

        write_register(PAGE_SELECT_ADDR, 8'h3D);
        check_readback(PAGE_SELECT_ADDR, 8'h3D);
        check(!attribute_display, "legacy $C0B1=$3D enabled attribute display");
        check(!attribute_write, "legacy $C0B1=$3D selected attribute-plane writes");
        check(aperture_only, "legacy $C0B1=$3D lost aperture-only protection");
        check(main_linearize, "legacy $C0B1=$3D lost main-page linearization");

        write_register(PAGE_SELECT_ADDR, 8'hFD);
        check_readback(PAGE_SELECT_ADDR, 8'hFD);
        check(attribute_display, "$C0B1 bit 7 did not remain independent");
        check(attribute_write, "$C0B1 bit 6 did not remain independent");
        check(aperture_only, "$C0B1=$FD lost aperture-only protection");
        check(main_linearize, "$C0B1=$FD lost main-page linearization");

        // A decoded bus cycle without the data strobe must not commit any of
        // the selector bits.
        @(negedge clk);
        phi0 = 1'b1;
        m2sel_n = 1'b0;
        rw_n = 1'b0;
        addr = PAGE_SELECT_ADDR;
        data = 8'h00;
        data_in_strobe = 1'b0;
        @(posedge clk);
        #1;
        check(attribute_display, "unstrobed write cleared attribute display");
        check(attribute_write, "unstrobed write cleared attribute-plane writes");
        check(aperture_only, "unstrobed write cleared aperture-only protection");
        check(main_linearize, "unstrobed write cleared main-page linearization");
        @(negedge clk);
        phi0 = 1'b0;
        m2sel_n = 1'b1;
        rw_n = 1'b1;
        check_readback(PAGE_SELECT_ADDR, 8'hFD);

        // Apple reset restores the compatible pixel-plane behavior even after
        // both enhanced selectors have been enabled.
        @(negedge clk);
        system_reset_n = 1'b0;
        @(posedge clk);
        #1;
        check(!attribute_display, "reset did not clear attribute display");
        check(!attribute_write, "reset did not restore pixel-plane writes");
        check(!write_page0, "reset did not restore page-1 writes");
        check(!aperture_only, "reset did not restore direct page-0 capture");
        check(!main_linearize, "reset did not clear main-page linearization");
        @(negedge clk);
        system_reset_n = 1'b1;
        check_readback(PAGE_SELECT_ADDR, 8'h00);

        // Direct 400- and 360-line modes, plus explicit standard mode.
        write_register(EXTENSION_ADDR, 8'h01);
        check(display_mode == 3'b001, "$C0BF=01 did not select alt400");
        write_register(EXTENSION_ADDR, 8'h02);
        check(display_mode == 3'b010, "$C0BF=02 did not select stack400");
        write_register(EXTENSION_ADDR, 8'h03);
        check(display_mode == 3'b000, "$C0BF=03 did not select standard");
        write_register(EXTENSION_ADDR, 8'h05);
        check(display_mode == 3'b101, "$C0BF=05 did not select alt360");
        write_register(EXTENSION_ADDR, 8'h06);
        check(display_mode == 3'b110, "$C0BF=06 did not select stack360");

        // Automatic VOC compatibility remains the 400-line alternating mode.
        write_register(EXTENSION_ADDR, 8'h00);
        write_register(PAGE_SELECT_ADDR, 8'h30);
        write_register(INTERLACE_ADDR, 8'h80);
        check(display_mode == 3'b001, "VOC auto combination did not select alt400");
        write_register(PAGE_SELECT_ADDR, 8'h00);
        check(display_mode == 3'b000, "inactive VOC auto mode was not standard");

        // Both independent source-row crops cover their legal range and clamp.
        write_register(EXTENSION_ADDR, 8'h00);
        write_register(INTERLACE_ADDR, 8'h00);
        check(crop_start_page0 == 5'd0, "page-0 crop 0 failed");
        check(crop_start_page1 == 5'd0, "page-1 crop 0 failed");
        write_register(EXTENSION_ADDR, 8'h50);
        write_register(INTERLACE_ADDR, 8'h0A);
        check(crop_start_page0 == 5'd10, "page-0 crop 10 failed");
        check(crop_start_page1 == 5'd10, "page-1 crop 10 failed");
        write_register(EXTENSION_ADDR, 8'hA0);
        write_register(INTERLACE_ADDR, 8'h14);
        check(crop_start_page0 == 5'd20, "page-0 crop 20 failed");
        check(crop_start_page1 == 5'd20, "page-1 crop 20 failed");
        write_register(EXTENSION_ADDR, 8'hF8);
        write_register(INTERLACE_ADDR, 8'h1F);
        check(crop_start_page0 == 5'd20, "page-0 crop 31 did not clamp");
        check(crop_start_page1 == 5'd20, "page-1 crop 31 did not clamp");
        check_readback(EXTENSION_ADDR, 8'hF8);
        check_readback(INTERLACE_ADDR, 8'h1F);

        if (failures == 0) begin
            $display("PASS: VOC control, attribute selectors, crops, and readback");
            $finish;
        end

        $fatal(1, "FAIL: %0d VOC control check(s) failed", failures);
    end

endmodule
