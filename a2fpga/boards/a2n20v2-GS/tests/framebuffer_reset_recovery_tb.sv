`timescale 1ns / 1ps

// From the repository root:
// iverilog -g2012 -s framebuffer_reset_recovery_tb \
//     -o /tmp/framebuffer_reset_recovery_tb.out \
//     hdl/memory/mem_port_handoff.sv \
//     hdl/memory/framebuffer_port_owner.sv \
//     hdl/video/indexed_visible_select.sv \
//     boards/a2n20v2-GS/tests/framebuffer_reset_recovery_tb.sv
// vvp /tmp/framebuffer_reset_recovery_tb.out

module framebuffer_reset_recovery_tb;

    logic clk_logic = 1'b0;
    logic clk_pixel = 1'b0;
    logic device_reset_n = 1'b0;
    logic system_reset_n = 1'b0;
    logic indexed_request = 1'b0;
    logic attribute_request = 1'b0;
    logic legacy_ports_idle = 1'b1;
    logic indexed_ports_idle = 1'b1;
    logic attribute_ports_idle = 1'b1;

    wire extended_owner;
    wire attribute_owner;
    wire legacy_port_selected;
    wire indexed_port_selected;
    wire attribute_port_selected;
    wire indexed_visible;

    integer failures = 0;

    always #5 clk_logic = ~clk_logic;
    always #3 clk_pixel = ~clk_pixel;

    framebuffer_port_owner owner_control (
        .clk_i(clk_logic),
        .device_reset_n_i(device_reset_n),
        .system_reset_n_i(system_reset_n),
        .indexed_request_i(indexed_request),
        .attribute_request_i(attribute_request),
        .legacy_ports_idle_i(legacy_ports_idle),
        .indexed_ports_idle_i(indexed_ports_idle),
        .attribute_ports_idle_i(attribute_ports_idle),
        .extended_owner_o(extended_owner),
        .attribute_owner_o(attribute_owner),
        .legacy_port_selected_o(legacy_port_selected),
        .indexed_port_selected_o(indexed_port_selected),
        .attribute_port_selected_o(attribute_port_selected)
    );

    indexed_visible_select visible_control (
        .clk_pixel_i(clk_pixel),
        .system_reset_n_i(system_reset_n),
        .indexed_port_selected_i(indexed_port_selected),
        .indexed_mode_i(indexed_request),
        .indexed_visible_o(indexed_visible)
    );

    task automatic check(input logic condition, input string message);
        if (condition !== 1'b1) begin
            $error("%s", message);
            failures = failures + 1;
        end
    endtask

    task automatic check_one_port(input string message);
        logic [2:0] selected;
        begin
            selected = {
                legacy_port_selected,
                indexed_port_selected,
                attribute_port_selected
            };
            check(
                (selected == 3'b100) ||
                (selected == 3'b010) ||
                (selected == 3'b001),
                message
            );
        end
    endtask

    initial begin
        repeat (2) @(posedge clk_logic);
        #1;
        check(legacy_port_selected,
            "device reset did not select the legacy framebuffer");
        check(!indexed_visible,
            "device reset did not hide indexed video");

        @(negedge clk_logic);
        device_reset_n = 1'b1;
        system_reset_n = 1'b1;

        // Enter enhanced-SHR attribute ownership.
        attribute_request = 1'b1;
        @(posedge clk_logic);
        #1;
        check(attribute_port_selected,
            "attribute request did not select the attribute port");
        check_one_port("attribute entry did not preserve one-hot selection");

        // Model an accepted attribute transaction, then assert Apple reset
        // while the frame-latched request is deliberately left stale-high.
        @(negedge clk_logic);
        attribute_ports_idle = 1'b0;
        #2;
        system_reset_n = 1'b0;
        #1;
        check(attribute_port_selected,
            "Apple reset abandoned the busy attribute client");
        check(!legacy_port_selected,
            "legacy port was selected before attribute drain");

        repeat (3) begin
            @(posedge clk_logic);
            #1;
            check(attribute_port_selected,
                "attribute owner changed while its response was pending");
            check_one_port(
                "attribute drain did not preserve one-hot selection");
        end

        // Once the delayed response is consumed, both handoffs may return to
        // legacy on the same clock.  The stale request must remain masked.
        @(negedge clk_logic);
        attribute_ports_idle = 1'b1;
        @(posedge clk_logic);
        #1;
        check(legacy_port_selected,
            "legacy port was not restored after attribute drain");
        check(!extended_owner && !attribute_owner,
            "attribute owners remained set after safe drain");
        check_one_port(
            "attribute reset recovery did not preserve one-hot selection");

        repeat (3) begin
            @(posedge clk_logic);
            #1;
            check(legacy_port_selected,
                "stale attribute request reacquired the port during reset");
        end

        @(negedge clk_logic);
        attribute_request = 1'b0;
        system_reset_n = 1'b1;

        // Enter indexed mode and wait for its visible request to cross into
        // the independent pixel clock domain.
        indexed_request = 1'b1;
        @(posedge clk_logic);
        #1;
        check(indexed_port_selected,
            "indexed request did not select the indexed port");
        repeat (3) @(posedge clk_pixel);
        #1;
        check(indexed_visible,
            "indexed mode did not become visible after synchronization");

        // Keep the indexed port busy.  Apple reset must clear visible RGB
        // selection asynchronously, without stealing the response route.
        @(negedge clk_logic);
        indexed_ports_idle = 1'b0;
        #2;
        system_reset_n = 1'b0;
        #1;
        check(!indexed_visible,
            "Apple reset did not hide indexed video immediately");
        check(indexed_port_selected,
            "Apple reset abandoned the busy indexed client");
        check(!legacy_port_selected,
            "legacy port was selected before indexed drain");

        repeat (3) begin
            @(posedge clk_logic);
            #1;
            check(indexed_port_selected,
                "indexed owner changed while its response was pending");
            check(!indexed_visible,
                "indexed video reappeared while reset was held");
            check_one_port(
                "indexed drain did not preserve one-hot selection");
        end

        @(negedge clk_logic);
        indexed_ports_idle = 1'b1;
        @(posedge clk_logic);
        #1;
        check(legacy_port_selected,
            "legacy port was not restored after indexed drain");
        check(!extended_owner && !attribute_owner,
            "extended owner remained set after indexed drain");

        repeat (3) begin
            @(posedge clk_logic);
            #1;
            check(legacy_port_selected,
                "stale indexed request reacquired the port during reset");
            check(!indexed_visible,
                "stale indexed request became visible during reset");
        end

        // Real control registers are reset-low before system reset releases.
        @(negedge clk_logic);
        indexed_request = 1'b0;
        system_reset_n = 1'b1;
        repeat (3) @(posedge clk_pixel);
        #1;
        check(legacy_port_selected,
            "reset release changed legacy port ownership");
        check(!indexed_visible,
            "reset release re-enabled indexed video");
        check_one_port(
            "reset release did not preserve one-hot selection");

        if (failures == 0) begin
            $display(
                "PASS: framebuffer Apple-reset visibility and safe drain"
            );
            $finish;
        end

        $fatal(1, "FAIL: %0d reset-recovery check(s) failed", failures);
    end

endmodule
