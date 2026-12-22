`timescale 1ns/1ps

// From the repository root:
// iverilog -g2012 -s c0b_extension_guard_tb \
//     -o /tmp/c0b_extension_guard_tb.out \
//     hdl/bus/c0b_extension_guard.sv \
//     boards/a2n20v2-GS/tests/c0b_extension_guard_tb.sv
// vvp /tmp/c0b_extension_guard_tb.out

module c0b_extension_guard_tb;

    logic clk = 1'b0;
    logic reset_n = 1'b0;
    logic phi0 = 1'b0;
    logic m2sel_n = 1'b1;
    logic rw_n = 1'b1;
    logic [15:0] addr = 16'd0;
    logic [7:0] data = 8'd0;
    logic data_in_strobe = 1'b0;
    wire access_enabled;
    wire signature_rd;
    wire [7:0] signature_data;
    integer failures = 0;

    always #5 clk = ~clk;

    c0b_extension_guard #(
        .UNLOCK_TIMEOUT_CYCLES(8)
    ) dut (
        .clk_i(clk),
        .reset_n_i(reset_n),
        .phi0_i(phi0),
        .m2sel_n_i(m2sel_n),
        .rw_n_i(rw_n),
        .addr_i(addr),
        .data_i(data),
        .data_in_strobe_i(data_in_strobe),
        .access_enabled_o(access_enabled),
        .signature_rd_o(signature_rd),
        .signature_data_o(signature_data)
    );

    task automatic check(input logic condition, input string message);
        if (condition !== 1'b1) begin
            $error("%s", message);
            failures = failures + 1;
        end
    endtask

    task automatic write_bus(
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

    // Holds a read cycle on the bus long enough to sample the
    // combinational signature outputs, then releases it.
    task automatic check_read(
        input logic [15:0] address,
        input logic expect_driven,
        input logic [7:0] expect_data,
        input string message
    );
        begin
            @(negedge clk);
            phi0 = 1'b1;
            m2sel_n = 1'b0;
            rw_n = 1'b1;
            addr = address;
            #1;
            check(signature_rd === expect_driven, message);
            if (expect_driven)
                check(signature_data === expect_data, message);
            @(negedge clk);
            phi0 = 1'b0;
            m2sel_n = 1'b1;
        end
    endtask

    task automatic check_signature(input string when_text);
        begin
            check_read(16'hC0B0, 1'b1, 8'h41, {"locked $C0B0 is not 'A' ", when_text});
            check_read(16'hC0B1, 1'b1, 8'h32, {"locked $C0B1 is not '2' ", when_text});
            check_read(16'hC0B2, 1'b1, 8'h46, {"locked $C0B2 is not 'F' ", when_text});
            check_read(16'hC0B3, 1'b1, 8'h47, {"locked $C0B3 is not 'G' ", when_text});
            check_read(16'hC0B4, 1'b0, 8'h00, {"locked $C0B4 was driven ", when_text});
            check_read(16'hC0BE, 1'b0, 8'h00, {"locked $C0BE was driven ", when_text});
            check_read(16'hC030, 1'b0, 8'h00, {"$C030 was driven ", when_text});
        end
    endtask

    task automatic unlock_window;
        begin
            write_bus(16'hC0BE, 8'hA2);
            write_bus(16'hC0BE, 8'h5A);
            write_bus(16'hC0BE, 8'hC3);
        end
    endtask

    initial begin
        repeat (2) @(posedge clk);
        #1;
        check(!access_enabled, "guard was not locked during reset");

        @(negedge clk);
        reset_n = 1'b1;

        check_signature("after reset");

        // A write cycle to the signature range must not drive the bus.
        @(negedge clk);
        phi0 = 1'b1;
        m2sel_n = 1'b0;
        rw_n = 1'b0;
        addr = 16'hC0B0;
        #1;
        check(!signature_rd, "signature driven during a write cycle");
        @(negedge clk);
        phi0 = 1'b0;
        m2sel_n = 1'b1;
        rw_n = 1'b1;

        write_bus(16'hC0B0, 8'hC8);
        write_bus(16'hC0B1, 8'hBD);
        write_bus(16'hC0BE, 8'hA2);
        write_bus(16'hC0BE, 8'h00);
        write_bus(16'hC0BE, 8'h5A);
        write_bus(16'hC0BE, 8'hC3);
        check(!access_enabled,
            "mismatched sequence unlocked the extension window");

        write_bus(16'hC0BE, 8'hA2);
        repeat (9) @(posedge clk);
        write_bus(16'hC0BE, 8'h5A);
        write_bus(16'hC0BE, 8'hC3);
        check(!access_enabled,
            "timed-out sequence unlocked the extension window");

        unlock_window();
        check(access_enabled, "exact key did not unlock the extension window");
        // An open window (e.g. a re-probe after warm restart) must show the
        // real registers, so a read-only probe reports the card absent.
        check_read(16'hC0B0, 1'b0, 8'h00,
            "signature driven while the window is open");

        write_bus(16'hC0BE, 8'h7E);
        check(access_enabled,
            "ordinary status write unexpectedly relocked the window");

        write_bus(16'hC0BE, 8'h00);
        check(!access_enabled, "lock byte did not relock the window");

        unlock_window();
        check(access_enabled, "second exact key did not unlock");
        @(negedge clk);
        reset_n = 1'b0;
        @(posedge clk);
        #1;
        check(!access_enabled, "Apple reset did not relock the window");
        @(negedge clk);
        reset_n = 1'b1;
        check_signature("after Apple reset");

        if (failures == 0)
            $display("PASS: c0b extension guard");
        else
            $fatal(1, "FAIL: %0d c0b extension guard checks", failures);
        $finish;
    end

endmodule
