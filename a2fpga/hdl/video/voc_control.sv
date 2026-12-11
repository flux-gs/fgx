// A2FPGA Video Overlay Card compatibility and progressive-mode control
//
// Implements the VOC controls needed for progressive E0/E1 displays, the
// per-pixel palette-attribute selectors, and an A2FPGA extension register.
// The register addresses are in slot 3 device space, matching the original
// VOC convention used by existing software.

//   $C0B1 bit 7     enhanced per-pixel palette attribute display
//         bit 6     redirect E1 pixel-aperture writes to the attribute plane
//         bits 5:4  RAM page: 00=page 1, 01=page 0, 11=alternating
//         01 also redirects E1 SHR writes into the card's page 0 capture RAM
//         bit 3     page-0 linearization request (read back for software)
//         bit 2     aperture-only capture; suppress direct E0/00 page-0 writes
//   $C0B5 bit 7     400-line interlace enable
//         bits 4:0  640x360 page-1 source-row crop (clamped to 20)
//   $C0BF bits 7:3  640x360 page-0 source-row crop (clamped to 20)
//         bit 2     640x360 full-screen output
//         bits 1:0  A2FPGA progressive override
//                      00 = VOC-compatible automatic selection
//                      01 = force progressive alternating E0/E1 lines
//                      10 = force progressive stacked E0 then E1
//                      11 = standard 200-line SHR
//
// The FPGA always emits progressive HDMI. "Interlace" here describes the
// original VOC memory layout, not the HDMI scan format.

module voc_control (
`ifdef VOC_CONTROL_IVERILOG
    input logic        clk_logic_i,
    input logic        system_reset_n_i,
    input logic        phi0_i,
    input logic        rw_n_i,
    input logic [15:0] addr_i,
    input logic        m2sel_n_i,
    input logic [7:0]  data_i,
    input logic        data_in_strobe_i,
`else
    a2bus_if.slave a2bus_if,
`endif
    input logic        access_enable_i,

    output logic [2:0] display_mode_o,
    output logic       attribute_display_o,
    output logic       attribute_write_o,
    output logic       main_linearize_o,
    output logic       write_page0_o,
    output logic       aperture_only_o,
    output logic [4:0] crop_start_page0_o,
    output logic [4:0] crop_start_page1_o,

    output logic [7:0] data_o,
    output logic       rd_en_o
);

    localparam logic [15:0] PAGE_SELECT_ADDR = 16'hC0B1;
    localparam logic [15:0] INTERLACE_ADDR   = 16'hC0B5;
    localparam logic [15:0] EXTENSION_ADDR   = 16'hC0BF;

    localparam logic [1:0] CONTROL_AUTO        = 2'b00;
    localparam logic [1:0] CONTROL_ALTERNATING = 2'b01;
    localparam logic [1:0] CONTROL_STACKED     = 2'b10;
    localparam logic [1:0] CONTROL_STANDARD    = 2'b11;

    localparam logic [2:0] MODE_STANDARD        = 3'b000;
    localparam logic [2:0] MODE_ALTERNATING_400 = 3'b001;
    localparam logic [2:0] MODE_STACKED_400     = 3'b010;
    localparam logic [2:0] MODE_ALTERNATING_360 = 3'b101;
    localparam logic [2:0] MODE_STACKED_360     = 3'b110;

    logic [7:0] page_select_r;
    logic [7:0] interlace_r;
    logic [7:0] extension_r;

`ifdef VOC_CONTROL_IVERILOG
    wire        clk_logic_w = clk_logic_i;
    wire        system_reset_n_w = system_reset_n_i;
    wire        phi0_w = phi0_i;
    wire        rw_n_w = rw_n_i;
    wire [15:0] addr_w = addr_i;
    wire        m2sel_n_w = m2sel_n_i;
    wire [7:0]  data_w = data_i;
    wire        data_in_strobe_w = data_in_strobe_i;
`else
    wire        clk_logic_w = a2bus_if.clk_logic;
    wire        system_reset_n_w = a2bus_if.system_reset_n;
    wire        phi0_w = a2bus_if.phi0;
    wire        rw_n_w = a2bus_if.rw_n;
    wire [15:0] addr_w = a2bus_if.addr;
    wire        m2sel_n_w = a2bus_if.m2sel_n;
    wire [7:0]  data_w = a2bus_if.data;
    wire        data_in_strobe_w = a2bus_if.data_in_strobe;
`endif

    wire selected_w = access_enable_i && phi0_w && !m2sel_n_w &&
        ((addr_w == PAGE_SELECT_ADDR) ||
         (addr_w == INTERLACE_ADDR) ||
         (addr_w == EXTENSION_ADDR));

    wire write_w = selected_w && !rw_n_w && data_in_strobe_w;

    always_ff @(posedge clk_logic_w or negedge system_reset_n_w) begin
        if (!system_reset_n_w) begin
            page_select_r <= 8'h00;
            interlace_r <= 8'h00;
            extension_r <= 8'h00;
        end else if (write_w) begin
            case (addr_w)
                PAGE_SELECT_ADDR: page_select_r <= data_w;
                INTERLACE_ADDR: interlace_r <= data_w;
                EXTENSION_ADDR: extension_r <= data_w;
                default: begin end
            endcase
        end
    end

    always_comb begin
        // $C0BF=0 preserves compatibility with VOC software. The original
        // combination $C0B1[5:4]=11 and $C0B5[7]=1 requests alternating
        // E0/E1 fields, which A2FPGA presents progressively.
        case (extension_r[1:0])
            CONTROL_ALTERNATING:
                display_mode_o = extension_r[2] ?
                    MODE_ALTERNATING_360 : MODE_ALTERNATING_400;
            CONTROL_STACKED:
                display_mode_o = extension_r[2] ?
                    MODE_STACKED_360 : MODE_STACKED_400;
            CONTROL_STANDARD:
                display_mode_o = MODE_STANDARD;
            CONTROL_AUTO:
                display_mode_o =
                    ((page_select_r[5:4] == 2'b11) && interlace_r[7]) ?
                    MODE_ALTERNATING_400 : MODE_STANDARD;
            default:
                display_mode_o = MODE_STANDARD;
        endcase
    end

    assign attribute_display_o = page_select_r[7];
    assign attribute_write_o = page_select_r[6];
    assign main_linearize_o = page_select_r[3];
    assign write_page0_o = page_select_r[5:4] == 2'b01;
    assign aperture_only_o = page_select_r[2];
    assign crop_start_page0_o =
        extension_r[7:3] > 5'd20 ? 5'd20 : extension_r[7:3];
    assign crop_start_page1_o =
        interlace_r[4:0] > 5'd20 ? 5'd20 : interlace_r[4:0];
    assign rd_en_o = selected_w && rw_n_w;

    always_comb begin
        case (addr_w)
            PAGE_SELECT_ADDR: data_o = page_select_r;
            INTERLACE_ADDR: data_o = interlace_r;
            EXTENSION_ADDR: data_o = extension_r;
            default: data_o = 8'h00;
        endcase
    end

endmodule
