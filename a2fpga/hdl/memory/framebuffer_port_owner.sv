// Coordinates the two-stage framebuffer SDRAM-port handoff used by the
// legacy, indexed, and enhanced-SHR attribute clients.
//
// Apple system reset cancels the requested extended owner, but deliberately
// does not reset either handoff register.  The currently selected client must
// retain the port until every accepted transaction has received its final
// response.  Device reset may reset the ownership registers immediately
// because it also resets the SDRAM port machinery.

module framebuffer_port_owner (
    input  logic clk_i,
    input  logic device_reset_n_i,
    input  logic system_reset_n_i,

    input  logic indexed_request_i,
    input  logic attribute_request_i,

    input  logic legacy_ports_idle_i,
    input  logic indexed_ports_idle_i,
    input  logic attribute_ports_idle_i,

    output logic extended_owner_o,
    output logic attribute_owner_o,
    output logic legacy_port_selected_o,
    output logic indexed_port_selected_o,
    output logic attribute_port_selected_o
);

    wire requested_attribute_w =
        system_reset_n_i && attribute_request_i;
    wire requested_extended_w =
        system_reset_n_i &&
        (indexed_request_i || attribute_request_i);
    wire extended_ports_idle_w = attribute_owner_o ?
        attribute_ports_idle_i : indexed_ports_idle_i;

    mem_port_handoff outer_handoff (
        .clk(clk_i),
        .rst_n(device_reset_n_i),
        .requested_owner_i(requested_extended_w),
        .client_0_idle_i(legacy_ports_idle_i),
        .client_1_idle_i(extended_ports_idle_w),
        .owner_o(extended_owner_o)
    );

    mem_port_handoff extended_handoff (
        .clk(clk_i),
        .rst_n(device_reset_n_i),
        .requested_owner_i(requested_attribute_w),
        .client_0_idle_i(indexed_ports_idle_i),
        .client_1_idle_i(attribute_ports_idle_i),
        .owner_o(attribute_owner_o)
    );

    assign legacy_port_selected_o = !extended_owner_o;
    assign indexed_port_selected_o =
        extended_owner_o && !attribute_owner_o;
    assign attribute_port_selected_o =
        extended_owner_o && attribute_owner_o;

endmodule
