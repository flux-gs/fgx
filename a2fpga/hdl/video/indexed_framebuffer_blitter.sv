// Card-side byte blitter for the private 640x360 indexed framebuffer.
//
// Software loads a 13-byte little-endian parameter packet:
//
//   0-1   destination x
//   2-3   destination y
//   4-5   width
//   6-7   height
//   8-9   source x
//   10-11 source y
//   12    fill color or transparent key
//
// A command byte then starts fill, copy, or transparent copy. The caller
// supplies the source and destination page bits with that command. Writes are
// byte-enabled, while copy operations read one source word per pixel. The
// surrounding framebuffer gives scanout reads priority and accepts generated
// writes only when its queue has room.

module indexed_framebuffer_blitter #(
    parameter logic [20:0] PAGE0_WORD_BASE = 21'h020000,
    parameter logic [20:0] PAGE1_WORD_BASE = 21'h030000
) (
    input  logic        clk_i,
    input  logic        reset_n_i,
    input  logic        system_reset_n_i,
    input  logic        command_enable_i,

    input  logic        packet_reset_i,
    input  logic        packet_write_i,
    input  logic [7:0]  packet_data_i,
    input  logic        command_write_i,
    input  logic [7:0]  command_data_i,
    input  logic        error_clear_i,

    output logic        write_request_o,
    output logic [20:0] write_word_address_o,
    output logic [31:0] write_data_o,
    output logic [3:0]  write_byte_enable_o,
    input  logic        write_accept_i,

    output logic        read_request_o,
    output logic [20:0] read_word_address_o,
    input  logic        read_accept_i,
    input  logic        read_ready_i,
    input  logic [31:0] read_data_i,

    output logic        busy_o,
    output logic        error_o,
    output logic        read_inflight_o,
    output logic [3:0]  packet_index_o
);

    localparam logic [3:0] COMMAND_FILL        = 4'h1;
    localparam logic [3:0] COMMAND_COPY        = 4'h2;
    localparam logic [3:0] COMMAND_TRANSPARENT = 4'h3;
    localparam logic [3:0] PACKET_BYTE_COUNT   = 4'd13;

    localparam logic [2:0] STATE_IDLE       = 3'd0;
    localparam logic [2:0] STATE_FILL_WRITE = 3'd1;
    localparam logic [2:0] STATE_COPY_READ  = 3'd2;
    localparam logic [2:0] STATE_COPY_WAIT  = 3'd3;
    localparam logic [2:0] STATE_COPY_WRITE = 3'd4;
    localparam logic [2:0] STATE_ABORT_WAIT = 3'd5;

    logic [2:0] state_r;
    logic error_r;
    logic [3:0] packet_index_r;

    logic [15:0] parameter_destination_x_r;
    logic [15:0] parameter_destination_y_r;
    logic [15:0] parameter_width_r;
    logic [15:0] parameter_height_r;
    logic [15:0] parameter_source_x_r;
    logic [15:0] parameter_source_y_r;
    logic [7:0] parameter_color_r;

    logic [9:0] active_width_r;
    logic [8:0] active_height_r;
    logic [9:0] column_r;
    logic [8:0] row_r;
    logic [17:0] source_byte_address_r;
    logic [17:0] destination_byte_address_r;
    logic [20:0] source_page_base_r;
    logic [20:0] destination_page_base_r;
    logic [7:0] color_key_r;
    logic reverse_r;
    logic transparent_r;
    logic [7:0] copied_byte_r;

    function automatic logic [17:0] pixel_address(
        input logic [15:0] x,
        input logic [15:0] y
    );
        logic [25:0] expanded_y;
        logic [25:0] result;
        begin
            expanded_y = {10'd0, y};
            result = (expanded_y << 9) + (expanded_y << 7) +
                {10'd0, x};
            return result[17:0];
        end
    endfunction

    function automatic logic [7:0] select_byte(
        input logic [31:0] word,
        input logic [1:0] select
    );
        case (select)
            2'd0: return word[7:0];
            2'd1: return word[15:8];
            2'd2: return word[23:16];
            default: return word[31:24];
        endcase
    endfunction

    wire [16:0] destination_x_limit_w =
        {1'b0, parameter_destination_x_r} +
        {1'b0, parameter_width_r};
    wire [16:0] destination_y_limit_w =
        {1'b0, parameter_destination_y_r} +
        {1'b0, parameter_height_r};
    wire [16:0] source_x_limit_w =
        {1'b0, parameter_source_x_r} +
        {1'b0, parameter_width_r};
    wire [16:0] source_y_limit_w =
        {1'b0, parameter_source_y_r} +
        {1'b0, parameter_height_r};
    wire [3:0] requested_command_w = command_data_i[3:0];
    wire command_is_copy_w =
        (requested_command_w == COMMAND_COPY) ||
        (requested_command_w == COMMAND_TRANSPARENT);
    wire command_opcode_valid_w =
        (requested_command_w == COMMAND_FILL) ||
        command_is_copy_w;
    wire destination_bounds_valid_w =
        (parameter_width_r != 16'd0) &&
        (parameter_height_r != 16'd0) &&
        (destination_x_limit_w <= 17'd640) &&
        (destination_y_limit_w <= 17'd360);
    wire source_bounds_valid_w = !command_is_copy_w ||
        ((source_x_limit_w <= 17'd640) &&
         (source_y_limit_w <= 17'd360));
    wire command_valid_w =
        command_enable_i &&
        (state_r == STATE_IDLE) &&
        (packet_index_r == PACKET_BYTE_COUNT) &&
        command_opcode_valid_w &&
        destination_bounds_valid_w &&
        source_bounds_valid_w;

    wire [17:0] destination_first_address_w = pixel_address(
        parameter_destination_x_r, parameter_destination_y_r
    );
    wire [17:0] source_first_address_w = pixel_address(
        parameter_source_x_r, parameter_source_y_r
    );
    wire [15:0] final_destination_x_w =
        parameter_destination_x_r + parameter_width_r - 16'd1;
    wire [15:0] final_destination_y_w =
        parameter_destination_y_r + parameter_height_r - 16'd1;
    wire [15:0] final_source_x_w =
        parameter_source_x_r + parameter_width_r - 16'd1;
    wire [15:0] final_source_y_w =
        parameter_source_y_r + parameter_height_r - 16'd1;
    wire [17:0] destination_last_address_w = pixel_address(
        final_destination_x_w, final_destination_y_w
    );
    wire [17:0] source_last_address_w = pixel_address(
        final_source_x_w, final_source_y_w
    );
    wire reverse_command_w =
        command_is_copy_w &&
        (command_data_i[5] == command_data_i[4]) &&
        (destination_first_address_w > source_first_address_w);

    wire [17:0] row_step_w =
        18'd641 - {8'd0, active_width_r};
    wire current_pixel_is_last_w = reverse_r ?
        ((column_r == 10'd0) && (row_r == 9'd0)) :
        ((column_r == active_width_r - 10'd1) &&
         (row_r == active_height_r - 9'd1));
    wire current_row_is_last_pixel_w = reverse_r ?
        (column_r == 10'd0) :
        (column_r == active_width_r - 10'd1);

    assign write_request_o =
        (state_r == STATE_FILL_WRITE) ||
        (state_r == STATE_COPY_WRITE);
    assign write_word_address_o = destination_page_base_r +
        {5'd0, destination_byte_address_r[17:2]};
    assign write_data_o = (state_r == STATE_FILL_WRITE) ?
        {color_key_r, color_key_r, color_key_r, color_key_r} :
        {copied_byte_r, copied_byte_r, copied_byte_r, copied_byte_r};
    assign write_byte_enable_o =
        4'b0001 << destination_byte_address_r[1:0];

    assign read_request_o = state_r == STATE_COPY_READ;
    assign read_word_address_o = source_page_base_r +
        {5'd0, source_byte_address_r[17:2]};
    assign read_inflight_o =
        (state_r == STATE_COPY_WAIT) ||
        (state_r == STATE_ABORT_WAIT);

    assign busy_o = state_r != STATE_IDLE;
    assign error_o = error_r;
    assign packet_index_o = packet_index_r;

    task automatic advance_pixel;
        begin
            if (current_pixel_is_last_w) begin
                state_r <= STATE_IDLE;
            end else if (current_row_is_last_pixel_w) begin
                if (reverse_r) begin
                    column_r <= active_width_r - 10'd1;
                    row_r <= row_r - 9'd1;
                    source_byte_address_r <=
                        source_byte_address_r - row_step_w;
                    destination_byte_address_r <=
                        destination_byte_address_r - row_step_w;
                end else begin
                    column_r <= 10'd0;
                    row_r <= row_r + 9'd1;
                    source_byte_address_r <=
                        source_byte_address_r + row_step_w;
                    destination_byte_address_r <=
                        destination_byte_address_r + row_step_w;
                end
            end else if (reverse_r) begin
                column_r <= column_r - 10'd1;
                source_byte_address_r <= source_byte_address_r - 18'd1;
                destination_byte_address_r <=
                    destination_byte_address_r - 18'd1;
            end else begin
                column_r <= column_r + 10'd1;
                source_byte_address_r <= source_byte_address_r + 18'd1;
                destination_byte_address_r <=
                    destination_byte_address_r + 18'd1;
            end
        end
    endtask

    always_ff @(posedge clk_i or negedge reset_n_i) begin
        if (!reset_n_i) begin
            state_r <= STATE_IDLE;
            error_r <= 1'b0;
            packet_index_r <= 4'd0;
            parameter_destination_x_r <= 16'd0;
            parameter_destination_y_r <= 16'd0;
            parameter_width_r <= 16'd0;
            parameter_height_r <= 16'd0;
            parameter_source_x_r <= 16'd0;
            parameter_source_y_r <= 16'd0;
            parameter_color_r <= 8'd0;
            active_width_r <= 10'd0;
            active_height_r <= 9'd0;
            column_r <= 10'd0;
            row_r <= 9'd0;
            source_byte_address_r <= 18'd0;
            destination_byte_address_r <= 18'd0;
            source_page_base_r <= PAGE0_WORD_BASE;
            destination_page_base_r <= PAGE0_WORD_BASE;
            color_key_r <= 8'd0;
            reverse_r <= 1'b0;
            transparent_r <= 1'b0;
            copied_byte_r <= 8'd0;
        end else if (!system_reset_n_i) begin
            packet_index_r <= 4'd0;
            error_r <= 1'b0;
            if (state_r == STATE_COPY_WAIT)
                state_r <= read_ready_i ? STATE_IDLE : STATE_ABORT_WAIT;
            else if (state_r == STATE_ABORT_WAIT) begin
                if (read_ready_i)
                    state_r <= STATE_IDLE;
            end else begin
                state_r <= STATE_IDLE;
            end
        end else begin
            if (error_clear_i)
                error_r <= 1'b0;

            if (packet_reset_i)
                packet_index_r <= 4'd0;

            if (packet_write_i) begin
                if (packet_index_r < PACKET_BYTE_COUNT) begin
                    case (packet_index_r)
                        4'd0:
                            parameter_destination_x_r[7:0] <=
                                packet_data_i;
                        4'd1:
                            parameter_destination_x_r[15:8] <=
                                packet_data_i;
                        4'd2:
                            parameter_destination_y_r[7:0] <=
                                packet_data_i;
                        4'd3:
                            parameter_destination_y_r[15:8] <=
                                packet_data_i;
                        4'd4:
                            parameter_width_r[7:0] <= packet_data_i;
                        4'd5:
                            parameter_width_r[15:8] <= packet_data_i;
                        4'd6:
                            parameter_height_r[7:0] <= packet_data_i;
                        4'd7:
                            parameter_height_r[15:8] <= packet_data_i;
                        4'd8:
                            parameter_source_x_r[7:0] <= packet_data_i;
                        4'd9:
                            parameter_source_x_r[15:8] <= packet_data_i;
                        4'd10:
                            parameter_source_y_r[7:0] <= packet_data_i;
                        4'd11:
                            parameter_source_y_r[15:8] <= packet_data_i;
                        4'd12:
                            parameter_color_r <= packet_data_i;
                        default: begin
                        end
                    endcase
                    packet_index_r <= packet_index_r + 4'd1;
                end else begin
                    error_r <= 1'b1;
                end
            end

            if (command_write_i) begin
                if (command_valid_w) begin
                    active_width_r <= parameter_width_r[9:0];
                    active_height_r <= parameter_height_r[8:0];
                    source_page_base_r <= command_data_i[4] ?
                        PAGE1_WORD_BASE : PAGE0_WORD_BASE;
                    destination_page_base_r <= command_data_i[5] ?
                        PAGE1_WORD_BASE : PAGE0_WORD_BASE;
                    color_key_r <= parameter_color_r;
                    reverse_r <= reverse_command_w;
                    transparent_r <=
                        requested_command_w == COMMAND_TRANSPARENT;
                    if (reverse_command_w) begin
                        column_r <= parameter_width_r[9:0] - 10'd1;
                        row_r <= parameter_height_r[8:0] - 9'd1;
                        source_byte_address_r <= source_last_address_w;
                        destination_byte_address_r <=
                            destination_last_address_w;
                    end else begin
                        column_r <= 10'd0;
                        row_r <= 9'd0;
                        source_byte_address_r <= source_first_address_w;
                        destination_byte_address_r <=
                            destination_first_address_w;
                    end
                    state_r <=
                        (requested_command_w == COMMAND_FILL) ?
                        STATE_FILL_WRITE : STATE_COPY_READ;
                end else begin
                    error_r <= 1'b1;
                end
            end

            case (state_r)
                STATE_FILL_WRITE: begin
                    if (write_accept_i)
                        advance_pixel();
                end

                STATE_COPY_READ: begin
                    if (read_accept_i)
                        state_r <= STATE_COPY_WAIT;
                end

                STATE_COPY_WAIT: begin
                    if (read_ready_i) begin
                        copied_byte_r <= select_byte(
                            read_data_i, source_byte_address_r[1:0]
                        );
                        if (transparent_r &&
                            (select_byte(
                                read_data_i,
                                source_byte_address_r[1:0]
                             ) == color_key_r)) begin
                            advance_pixel();
                            if (!current_pixel_is_last_w)
                                state_r <= STATE_COPY_READ;
                        end else begin
                            state_r <= STATE_COPY_WRITE;
                        end
                    end
                end

                STATE_COPY_WRITE: begin
                    if (write_accept_i) begin
                        advance_pixel();
                        if (!current_pixel_is_last_w)
                            state_r <= STATE_COPY_READ;
                    end
                end

                STATE_ABORT_WAIT: begin
                    if (read_ready_i)
                        state_r <= STATE_IDLE;
                end

                default: begin
                end
            endcase
        end
    end

endmodule
