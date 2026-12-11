// Coordinates ownership changes for a pair of memory ports shared by two
// clients. The outgoing client keeps ownership until it reports that every
// accepted transaction on both ports has received its final response.

module mem_port_handoff (
    input  logic clk,
    input  logic rst_n,
    input  logic requested_owner_i,
    input  logic client_0_idle_i,
    input  logic client_1_idle_i,
    output logic owner_o
);

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            owner_o <= 1'b0;
        end else if (owner_o != requested_owner_i) begin
            if ((!owner_o && client_0_idle_i) ||
                (owner_o && client_1_idle_i))
                owner_o <= requested_owner_i;
        end
    end

endmodule
