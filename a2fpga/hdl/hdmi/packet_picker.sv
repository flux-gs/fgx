// Implementation of HDMI packet choice logic.
// By Sameer Puri https://github.com/sameer

module packet_picker
#(
    parameter int VIDEO_ID_CODE = 4,
    parameter real VIDEO_RATE = 0,
    parameter bit IT_CONTENT = 1'b0,
    parameter int AUDIO_BIT_WIDTH = 0,
    parameter int AUDIO_RATE = 0,
    parameter bit [8*8-1:0] VENDOR_NAME = 0,
    parameter bit [8*16-1:0] PRODUCT_DESCRIPTION = 0,
    parameter bit [7:0] SOURCE_DEVICE_INFORMATION = 0
)
(
    input logic clk_pixel,
    input logic clk_audio,
    input logic reset,
    input logic video_field_end,
    input logic packet_enable,
    input logic [4:0] packet_pixel_counter,
    input logic [AUDIO_BIT_WIDTH-1:0] audio_sample_word [1:0],
    output logic [23:0] header,
    output logic [55:0] sub [3:0]
);

// Connect the current packet type's data to the output.
logic [7:0] packet_type = 8'd0;
logic [23:0] headers [255:0];
logic [55:0] subs [255:0] [3:0];

// Only six packet types are implemented. Select them explicitly so an
// unexpected state emits a deterministic NULL packet rather than indexing
// undriven entries in the sparse packet arrays.
always_comb
begin
    header = headers[0];
    sub = subs[0];
    case (packet_type)
        8'h01: begin header = headers[1];   sub = subs[1];   end
        8'h02: begin header = headers[2];   sub = subs[2];   end
        8'h82: begin header = headers[130]; sub = subs[130]; end
        8'h83: begin header = headers[131]; sub = subs[131]; end
        8'h84: begin header = headers[132]; sub = subs[132]; end
        default: begin end
    endcase
end

// NULL packet. The sink ignores HB1/HB2 and the body, but driving known data
// keeps the synthesized packet path deterministic.
assign headers[0] = 24'd0;
assign subs[0] = '{56'd0, 56'd0, 56'd0, 56'd0};

// Audio Clock Regeneration Packet
logic clk_audio_counter_wrap;
audio_clock_regeneration_packet #(
    .VIDEO_RATE(VIDEO_RATE),
    .AUDIO_RATE(AUDIO_RATE)
) audio_clock_regeneration_packet (
    .clk_pixel(clk_pixel),
    .clk_audio(clk_audio),
    .reset(reset),
    .clk_audio_counter_wrap(clk_audio_counter_wrap),
    .header(headers[1]),
    .sub(subs[1])
);

// Audio Sample packet
localparam bit [3:0] SAMPLING_FREQUENCY = AUDIO_RATE == 32000 ? 4'b0011
    : AUDIO_RATE == 44100 ? 4'b0000
    : AUDIO_RATE == 88200 ? 4'b1000
    : AUDIO_RATE == 176400 ? 4'b1100
    : AUDIO_RATE == 48000 ? 4'b0010
    : AUDIO_RATE == 96000 ? 4'b1010
    : AUDIO_RATE == 192000 ? 4'b1110
    : 4'b0000;
localparam int AUDIO_BIT_WIDTH_COMPARATOR = AUDIO_BIT_WIDTH < 20 ? 20 : AUDIO_BIT_WIDTH == 20 ? 25 : AUDIO_BIT_WIDTH < 24 ? 24 : AUDIO_BIT_WIDTH == 24 ? 29 : -1;
localparam bit [2:0] WORD_LENGTH = 3'(AUDIO_BIT_WIDTH_COMPARATOR - AUDIO_BIT_WIDTH);
localparam bit WORD_LENGTH_LIMIT = AUDIO_BIT_WIDTH <= 20 ? 1'b0 : 1'b1;

logic [AUDIO_BIT_WIDTH-1:0] audio_sample_word_transfer [1:0];
logic audio_sample_word_transfer_control = 1'd0;
always_ff @(posedge clk_pixel)
begin
    if (reset)
    begin
        audio_sample_word_transfer <= '{default: '0};
        audio_sample_word_transfer_control <= 1'b0;
    end
    else if (clk_audio)
    begin
        audio_sample_word_transfer <= audio_sample_word;
        audio_sample_word_transfer_control <= !audio_sample_word_transfer_control;
    end
end

logic [1:0] audio_sample_word_transfer_control_synchronizer_chain = 2'd0;
always_ff @(posedge clk_pixel)
begin
    if (reset)
        audio_sample_word_transfer_control_synchronizer_chain <= 2'd0;
    else
        audio_sample_word_transfer_control_synchronizer_chain <= {audio_sample_word_transfer_control, audio_sample_word_transfer_control_synchronizer_chain[1]};
end

logic sample_buffer_current = 1'b0;
logic [1:0] samples_remaining = 2'd0;
logic [23:0] audio_sample_word_buffer [1:0] [3:0] [1:0];
logic [AUDIO_BIT_WIDTH-1:0] audio_sample_word_transfer_mux [1:0];
always_comb
begin
    if (audio_sample_word_transfer_control_synchronizer_chain[0] ^ audio_sample_word_transfer_control_synchronizer_chain[1])
        audio_sample_word_transfer_mux = audio_sample_word_transfer;
    else
        audio_sample_word_transfer_mux = '{audio_sample_word_buffer[sample_buffer_current][samples_remaining][1][23:(24-AUDIO_BIT_WIDTH)], audio_sample_word_buffer[sample_buffer_current][samples_remaining][0][23:(24-AUDIO_BIT_WIDTH)]};
end

logic sample_buffer_ready = 1'b0;
logic sample_payload_pending = 1'b0;
logic audio_packet_busy = 1'b0;
logic stage_load;
assign stage_load = sample_buffer_ready
    && !sample_payload_pending
    && !audio_packet_busy;

always_ff @(posedge clk_pixel)
begin
    if (reset)
    begin
        sample_buffer_current <= 1'b0;
        samples_remaining <= 2'd0;
        sample_buffer_ready <= 1'b0;
    end
    else
    begin
        // Once copied into the independent payload stage, this ping-pong
        // buffer is free immediately. A simultaneous new four-sample
        // completion below wins and leaves ready asserted for that group.
        if (stage_load)
            sample_buffer_ready <= 1'b0;

        if (audio_sample_word_transfer_control_synchronizer_chain[0] ^ audio_sample_word_transfer_control_synchronizer_chain[1])
        begin
            audio_sample_word_buffer[sample_buffer_current][samples_remaining][0] <=  24'(audio_sample_word_transfer_mux[0])<<(24-AUDIO_BIT_WIDTH);
            audio_sample_word_buffer[sample_buffer_current][samples_remaining][1] <=  24'(audio_sample_word_transfer_mux[1])<<(24-AUDIO_BIT_WIDTH);
            if (samples_remaining == 2'd3)
            begin
                samples_remaining <= 2'd0;
                sample_buffer_ready <= 1'b1;
                sample_buffer_current <= !sample_buffer_current;
            end
            else
                samples_remaining <= samples_remaining + 1'd1;
        end
    end
end

logic [23:0] audio_sample_word_packet [3:0] [1:0];
logic [3:0] audio_sample_word_present_packet;

// Stage the wide payload as soon as a four-sample buffer is complete. Packet
// selection later consumes only this registered stage, so the raster-derived
// packet strobes do not fan out into all 192 payload-register enables.
always_ff @(posedge clk_pixel)
begin
    if (reset)
    begin
        audio_sample_word_packet <= '{default: '0};
        audio_sample_word_present_packet <= 4'd0;
    end
    else if (stage_load)
    begin
        audio_sample_word_packet <= audio_sample_word_buffer[!sample_buffer_current];
        audio_sample_word_present_packet <= 4'b1111;
    end
end

logic [7:0] frame_counter = 8'd0;
always_ff @(posedge clk_pixel)
begin
    if (reset)
        frame_counter <= 8'd0;
    else if (packet_pixel_counter == 5'd31 && packet_type == 8'h02) // Keep track of current IEC 60958 frame
    begin
        if (frame_counter >= 8'd188)
            frame_counter <= frame_counter - 8'd188;
        else
            frame_counter <= frame_counter + 8'd4;
    end
end
audio_sample_packet #(.SAMPLING_FREQUENCY(SAMPLING_FREQUENCY), .WORD_LENGTH({{WORD_LENGTH[0], WORD_LENGTH[1], WORD_LENGTH[2]}, WORD_LENGTH_LIMIT})) audio_sample_packet (.frame_counter(frame_counter), .valid_bit('{2'b00, 2'b00, 2'b00, 2'b00}), .user_data_bit('{2'b00, 2'b00, 2'b00, 2'b00}), .audio_sample_word(audio_sample_word_packet), .audio_sample_word_present(audio_sample_word_present_packet), .header(headers[2]), .sub(subs[2]));


auxiliary_video_information_info_frame #(
    .VIDEO_ID_CODE(7'(VIDEO_ID_CODE)),
    .IT_CONTENT(IT_CONTENT)
) auxiliary_video_information_info_frame(.header(headers[130]), .sub(subs[130]));


source_product_description_info_frame #(.VENDOR_NAME(VENDOR_NAME), .PRODUCT_DESCRIPTION(PRODUCT_DESCRIPTION), .SOURCE_DEVICE_INFORMATION(SOURCE_DEVICE_INFORMATION)) source_product_description_info_frame(.header(headers[131]), .sub(subs[131]));


audio_info_frame audio_info_frame(.header(headers[132]), .sub(subs[132]));


// "A Source shall always transmit... [an InfoFrame] at least once per two Video Fields"
logic audio_info_frame_sent = 1'b0;
logic auxiliary_video_information_info_frame_sent = 1'b0;
logic source_product_description_info_frame_sent = 1'b0;
logic last_clk_audio_counter_wrap = 1'b0;
logic video_field_end_q = 1'b0;

always_ff @(posedge clk_pixel)
begin
    if (reset)
        video_field_end_q <= 1'b0;
    else
        video_field_end_q <= video_field_end;
end

always_ff @(posedge clk_pixel)
begin
    if (reset)
    begin
        packet_type <= 8'd0;
        audio_info_frame_sent <= 1'b0;
        auxiliary_video_information_info_frame_sent <= 1'b0;
        source_product_description_info_frame_sent <= 1'b0;
        last_clk_audio_counter_wrap <= 1'b0;
        sample_payload_pending <= 1'b0;
        audio_packet_busy <= 1'b0;
    end
    else
    begin
        if (stage_load)
            sample_payload_pending <= 1'b1;

        if (audio_packet_busy
            && packet_type == 8'h02
            && packet_pixel_counter == 5'd31)
            audio_packet_busy <= 1'b0;

        if (video_field_end_q)
        begin
            audio_info_frame_sent <= 1'b0;
            auxiliary_video_information_info_frame_sent <= 1'b0;
            source_product_description_info_frame_sent <= 1'b0;
            packet_type <= 8'd0;
        end
        else if (packet_enable)
        begin
            if (last_clk_audio_counter_wrap ^ clk_audio_counter_wrap)
            begin
                packet_type <= 8'd1;
                last_clk_audio_counter_wrap <= clk_audio_counter_wrap;
            end
            else if (sample_payload_pending)
            begin
                packet_type <= 8'd2;
                sample_payload_pending <= 1'b0;
                audio_packet_busy <= 1'b1;
            end
            else if (!audio_info_frame_sent)
            begin
                packet_type <= 8'h84;
                audio_info_frame_sent <= 1'b1;
            end
            else if (!auxiliary_video_information_info_frame_sent)
            begin
                packet_type <= 8'h82;
                auxiliary_video_information_info_frame_sent <= 1'b1;
            end
            else if (!source_product_description_info_frame_sent)
            begin
                packet_type <= 8'h83;
                source_product_description_info_frame_sent <= 1'b1;
            end
            else
                packet_type <= 8'd0;
        end
    end
end

endmodule
