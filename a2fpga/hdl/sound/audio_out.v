
module audio_out
#(
	parameter CLK_RATE = 24576000,
	parameter AUDIO_RATE = 48000,
	parameter ENABLE = 1,
	parameter LOWPASS_ENABLE = 1,
	parameter SHIFT_LOWPASS_ENABLE = 0
)
(
	input        reset,
	input        clk,

	input  [31:0] flt_rate,
	input  [39:0] cx,
	input   [7:0] cx0,
	input   [7:0] cx1,
	input   [7:0] cx2,
	input  [23:0] cy0,
	input  [23:0] cy1,
	input  [23:0] cy2,

	input        is_signed,
	input [15:0] core_l,
	input [15:0] core_r,

	input audio_clk,
	output [15:0] audio_l,
	output [15:0] audio_r
);

	reg flt_ce;
	reg [31:0] cnt = 0;
	wire [32:0] flt_sum_w = {1'b0, cnt} + {flt_rate, 1'b0};
	wire [32:0] flt_residue_w = flt_sum_w - CLK_RATE;
	always @(posedge clk, posedge reset) begin
		if(reset) begin
			cnt <= 0;
			flt_ce <= 0;
		end
		else begin
			// IIR_filter time-multiplexes two channels, so its CE rate is
			// twice flt_rate. Keep the accumulator step on terminal-count
			// cycles; dropping it lowers the actual filter cutoff.
			if(flt_sum_w >= CLK_RATE) begin
				cnt <= flt_residue_w[31:0];
				flt_ce <= 1;
			end
			else begin
				cnt <= flt_sum_w[31:0];
				flt_ce <= 0;
			end
		end
	end

	// Both low-pass implementations time-multiplex the stereo channels, so
	// each consumes the existing twice-flt_rate enable stream directly.
	wire shift_lowpass_ce = flt_ce;

	reg [15:0] cl,cr;
	reg [15:0] cl1,cl2;
	reg [15:0] cr1,cr2;
	always @(posedge clk, posedge reset) begin
		if(reset) begin
			cl <= 0;
			cl1 <= 0;
			cl2 <= 0;
			cr <= 0;
			cr1 <= 0;
			cr2 <= 0;
		end
		else begin
			cl1 <= core_l; cl2 <= cl1;
			if(cl2 == cl1) cl <= cl2;

			cr1 <= core_r; cr2 <= cr1;
			if(cr2 == cr1) cr <= cr2;
		end
	end

	reg a_en1 = 0, a_en2 = 0;
	reg  [1:0] dly1 = 0;
	reg [14:0] dly2 = 0;
	always @(posedge clk, posedge reset) begin

		if(reset) begin
			dly1 <= 0;
			dly2 <= 0;
			a_en1 <= 0;
			a_en2 <= 0;
		end
		else begin
			if(flt_ce) begin
				if(~&dly1) dly1 <= dly1 + 1'd1;
				else a_en1 <= 1;
			end

			if(audio_clk) begin
				if(!dly2[13]) dly2 <= dly2 + 1'd1;
				else a_en2 <= 1;
			end
		end
	end

	wire [15:0] filter_input_l = {~is_signed ^ cl[15], cl[14:0]};
	wire [15:0] filter_input_r = {~is_signed ^ cr[15], cr[14:0]};
	wire [15:0] acl, acr;
	generate
		// The explicit shift/add opt-in takes precedence so a board can retain
		// the legacy LOWPASS_ENABLE default while selecting the light filter.
		if(SHIFT_LOWPASS_ENABLE) begin : gen_shift_lowpass
			shift_add_lowpass shift_add_lowpass
			(
				.clk_i(clk),
				.reset_i(reset),
				.ce_i(shift_lowpass_ce & a_en1),
				.left_i(filter_input_l),
				.right_i(filter_input_r),
				.left_o(acl),
				.right_o(acr)
			);
		end
		else if(LOWPASS_ENABLE) begin : gen_lowpass
			IIR_filter #(.use_params(0)) IIR_filter
			(
				.clk(clk),
				.reset(reset),

				.ce(flt_ce & a_en1),
				.sample_ce(audio_clk),

				.cx(cx),
				.cx0(cx0),
				.cx1(cx1),
				.cx2(cx2),
				.cy0(cy0),
				.cy1(cy1),
				.cy2(cy2),

				.input_l(filter_input_l),
				.input_r(filter_input_r),
				.output_l(acl),
				.output_r(acr)
			);
		end
		else begin : gen_direct_to_dc_blocker
			assign acl = filter_input_l;
			assign acr = filter_input_r;
		end
	endgenerate

	wire [15:0] adl;
	DC_blocker dcb_l
	(
		.clk(clk),
		.reset(reset),
		.ce(audio_clk),
		.mute(~a_en2),
		.din(acl),
		.dout(adl)
	);

	wire [15:0] adr;
	DC_blocker dcb_r
	(
		.clk(clk),
		.reset(reset),
		.ce(audio_clk),
		.mute(~a_en2),
		.din(acr),
		.dout(adr)
	);

	assign audio_l = ENABLE ? adl : core_l;
	assign audio_r = ENABLE ? adr : core_r;


endmodule
