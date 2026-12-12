// Extended indexed graphics and enhanced text framebuffer for 1280x720 HDMI.
//
// Indexed pixels are stored four per 32-bit SDRAM word. Enhanced text uses one
// 32-bit word per cell: Apple screen code, foreground palette index, background
// palette index, and glyph flags. A second pair of text-cell pages can be
// composited over indexed graphics. The paths share a writable 256-glyph font,
// a 256-entry RGB444 palette, and a card-side blitter.

module indexed_framebuffer_720p #(
    parameter bit ENABLE = 1'b1,
    // Relative to the framebuffer port's base address (FB_WORD_BASE).
    parameter logic [20:0] PAGE0_WORD_BASE = 21'h020000,
    parameter logic [20:0] PAGE1_WORD_BASE = 21'h030000,
    parameter logic [20:0] OVERLAY_PAGE0_WORD_BASE = 21'h050000,
    parameter logic [20:0] OVERLAY_PAGE1_WORD_BASE = 21'h058000,
    // Identity reported through the register file.
    parameter logic [55:0] BUILD_BCD = 56'h0
) (
    input  logic clk,
    input  logic clk_pixel,
    input  logic rst_n,
    input  logic port_enable_i,
    input  logic access_enable_i,

    a2bus_if.slave a2bus_if,
    mem_port_if.client fb_write_port,
    mem_port_if.client fb_read_port,

    input  logic [10:0] hdmi_cx,
    input  logic [9:0] hdmi_cy,

    output logic [7:0] r_o,
    output logic [7:0] g_o,
    output logic [7:0] b_o,
    output logic mode_enable_o,
    output logic [7:0] data_o,
    output logic rd_en_o,
    output logic [7:0] write_drops_o,
    output logic e1_text_capture_armed_o,
    output logic ports_idle_o
);

    localparam logic [15:0] CONTROL_ADDR     = 16'hC0B0;
    localparam logic [15:0] PIXEL_DATA_ADDR  = 16'hC0B2;
    localparam logic [15:0] POINTER_LO_ADDR  = 16'hC0B3;
    localparam logic [15:0] POINTER_MID_ADDR = 16'hC0B4;
    localparam logic [15:0] POINTER_HI_ADDR  = 16'hC0B6;
    // Register-file ports; see a2fpga_register_file.sv.
    localparam logic [15:0] REG_INDEX_LO_ADDR = 16'hC0B7;
    localparam logic [15:0] REG_INDEX_HI_ADDR = 16'hC0BC;
    localparam logic [15:0] REG_DATA_ADDR     = 16'hC0BD;
    localparam logic [15:0] STATUS_ADDR      = 16'hC0BE;

    localparam logic [2:0] MODE_INDEXED          = 3'b000;
    localparam logic [2:0] MODE_TEXT_40X24       = 3'b001;
    localparam logic [2:0] MODE_TEXT_80X24       = 3'b010;
    localparam logic [2:0] MODE_TEXT_80X45       = 3'b011;
    localparam logic [2:0] MODE_INDEXED_AUTO     = 3'b100;
    localparam logic [2:0] MODE_TEXT_120X67      = 3'b101;
    localparam logic [2:0] MODE_TEXT_240X135     = 3'b110;
    // 111 is the main display's extended format, 160x45 in 8x16 cells
    // while $010A is armed (a2fpga_control_valid.sv); for the overlay it
    // stays the "none" value.
    localparam logic [2:0] MODE_RESERVED         = 3'b111;
    localparam logic [2:0] MODE_TEXT_160X45      = 3'b111;

    localparam logic [17:0] INDEXED_LAST_BYTE = 18'd230399;

    function automatic logic format_is_text(input logic [2:0] format);
        case (format)
            MODE_TEXT_40X24,
            MODE_TEXT_80X24,
            MODE_TEXT_80X45,
            MODE_TEXT_120X67,
            MODE_TEXT_240X135: return 1'b1;
            default: return 1'b0;
        endcase
    endfunction

    // The main display reads 111 as text; the overlay does not.
    function automatic logic main_format_is_text(input logic [2:0] format);
        return format_is_text(format) || (format == MODE_TEXT_160X45);
    endfunction

    function automatic logic [17:0] mode_last_byte(
        input logic [2:0] format
    );
        case (format)
            MODE_TEXT_40X24:   return 18'd3839;
            MODE_TEXT_80X24:   return 18'd7679;
            MODE_TEXT_80X45:   return 18'd14399;
            MODE_TEXT_120X67:  return 18'd32159;
            MODE_TEXT_240X135: return 18'd129599;
            MODE_TEXT_160X45:  return 18'd28799;
            default:           return INDEXED_LAST_BYTE;
        endcase
    endfunction

    function automatic logic [8:0] mode_row_count(
        input logic [2:0] format
    );
        case (format)
            MODE_TEXT_40X24,
            MODE_TEXT_80X24:   return 9'd24;
            MODE_TEXT_80X45:   return 9'd45;
            MODE_TEXT_120X67:  return 9'd67;
            MODE_TEXT_240X135: return 9'd135;
            MODE_TEXT_160X45:  return 9'd45;
            default:           return 9'd360;
        endcase
    endfunction

    function automatic logic [7:0] mode_words_per_row(
        input logic [2:0] format
    );
        case (format)
            MODE_TEXT_40X24:   return 8'd40;
            MODE_TEXT_80X24,
            MODE_TEXT_80X45:   return 8'd80;
            MODE_TEXT_120X67:  return 8'd120;
            MODE_TEXT_240X135: return 8'd240;
            default:           return 8'd160;
        endcase
    endfunction

    function automatic logic [20:0] row_word_offset(
        input logic [2:0] format,
        input logic [8:0] row
    );
        logic [20:0] expanded_row;
        begin
            expanded_row = {12'd0, row};
            case (format)
                MODE_TEXT_40X24:
                    return (expanded_row << 5) + (expanded_row << 3);
                MODE_TEXT_80X24,
                MODE_TEXT_80X45:
                    return (expanded_row << 6) + (expanded_row << 4);
                MODE_TEXT_120X67:
                    return (expanded_row << 7) - (expanded_row << 3);
                MODE_TEXT_240X135:
                    return (expanded_row << 8) - (expanded_row << 4);
                default:
                    return (expanded_row << 7) + (expanded_row << 5);
            endcase
        end
    endfunction

    // The row map (register file $0400-$043F): a ring row below 64 shows
    // the memory row its entry names; the rest show themselves.
    function automatic logic [7:0] map_row(
        input logic [383:0] map,
        input logic [7:0] ring
    );
        return (ring < 8'd64) ? {2'b00, map[ring[5:0]*6 +: 6]} : ring;
    endfunction

    // Control: [7] enable, [6] test pattern, [5] display page,
    // [4] draw page, [3] pixel pointer auto-increment,
    // [2:0] format. Indexed format 100 is the palette-auto-increment alias.
    logic [7:0] control_r;
    logic [17:0] pixel_pointer_r;
    logic [7:0] pixel_data_r;
    logic [5:0] aperture_bank_r;
    logic aperture_enable_r;
    logic blitter_command_mode_r;
    // {display page, draw page, format}. $C0B6 command values with the
    // pattern 10PP1FFF update this independently from the graphics pages.
    logic [4:0] overlay_control_r;

    wire register_selected_w = ENABLE && access_enable_i && a2bus_if.phi0 &&
        !a2bus_if.m2sel_n &&
        ((a2bus_if.addr == CONTROL_ADDR) ||
         (a2bus_if.addr == PIXEL_DATA_ADDR) ||
         (a2bus_if.addr == POINTER_LO_ADDR) ||
         (a2bus_if.addr == POINTER_MID_ADDR) ||
         (a2bus_if.addr == POINTER_HI_ADDR) ||
         (a2bus_if.addr == REG_INDEX_LO_ADDR) ||
         (a2bus_if.addr == REG_INDEX_HI_ADDR) ||
         (a2bus_if.addr == REG_DATA_ADDR) ||
         (a2bus_if.addr == STATUS_ADDR));
    wire register_write_w = register_selected_w &&
        !a2bus_if.rw_n && a2bus_if.data_in_strobe;
    wire pixel_write_w = register_write_w &&
        (a2bus_if.addr == PIXEL_DATA_ADDR);
    wire register_read_w = register_selected_w &&
        a2bus_if.rw_n && a2bus_if.data_in_strobe;

    wire text_format_control_w = main_format_is_text(control_r[2:0]);
    wire indexed_format_control_w = !text_format_control_w &&
        (control_r[2:0] != MODE_RESERVED);
    wire overlay_format_control_w =
        format_is_text(overlay_control_r[2:0]);
    wire overlay_control_write_w = register_write_w &&
        (a2bus_if.addr == POINTER_HI_ADDR) &&
        indexed_format_control_w &&
        (a2bus_if.data[7:6] == 2'b10) &&
        a2bus_if.data[3];

    // $C0B0 write validation (a2fpga_control_valid.sv): every enabling write
    // needs auto-increment, and format 111 needs $010A armed.
    wire [7:0] regfile_ext_format_w;
    wire control_write_valid_w;
    a2fpga_control_valid control_valid (
        .data_i(a2bus_if.data),
        .ext_format_i(regfile_ext_format_w),
        .valid_o(control_write_valid_w)
    );

    assign mode_enable_o = ENABLE && control_r[7];
    assign rd_en_o = register_selected_w && a2bus_if.rw_n;

    // ---------------------------------------------------------------------
    // CPU register interface and framebuffer write queue (54 MHz)
    // ---------------------------------------------------------------------

    localparam integer WQ_DEPTH = 16;
    localparam integer WQ_PTR_BITS = $clog2(WQ_DEPTH);
    logic [20:0] wq_addr_r [0:WQ_DEPTH-1];
    logic [31:0] wq_data_r [0:WQ_DEPTH-1];
    logic [3:0] wq_byte_en_r [0:WQ_DEPTH-1];
    logic [WQ_PTR_BITS-1:0] wq_write_pointer_r;
    logic [WQ_PTR_BITS-1:0] wq_read_pointer_r;
    logic [WQ_PTR_BITS:0] wq_count_r;
    logic write_active_r;
    logic [7:0] write_drops_r;

    wire wq_room_w = wq_count_r < (WQ_PTR_BITS+1)'(WQ_DEPTH);
    wire wq_pop_w = write_active_r && fb_write_port.ready;
    wire blitter_packet_reset_w = register_write_w &&
        (a2bus_if.addr == POINTER_HI_ADDR) &&
        indexed_format_control_w &&
        (a2bus_if.data == 8'h80);
    wire blitter_packet_write_w = pixel_write_w &&
        indexed_format_control_w && blitter_command_mode_r;
    wire blitter_command_write_w = register_write_w &&
        (a2bus_if.addr == POINTER_HI_ADDR) &&
        indexed_format_control_w && blitter_command_mode_r &&
        a2bus_if.data[7] && a2bus_if.data[6];
    wire blitter_error_clear_w = register_write_w &&
        (a2bus_if.addr == STATUS_ADDR) && a2bus_if.data[0];
    wire blitter_write_request_w;
    wire [20:0] blitter_write_word_address_w;
    wire [31:0] blitter_write_data_w;
    wire [3:0] blitter_write_byte_enable_w;
    wire blitter_write_accept_w;
    wire blitter_read_request_w;
    wire [20:0] blitter_read_word_address_w;
    wire blitter_read_accept_w;
    wire blitter_busy_w;
    wire blitter_error_w;
    wire blitter_read_inflight_w;
    wire [3:0] blitter_packet_index_w;
    wire [20:0] selected_draw_base_w = control_r[4] ?
        PAGE1_WORD_BASE : PAGE0_WORD_BASE;

    // ---------------------------------------------------------------------
    // Register file: identity, console controls, single-cell writes, palette
    // ---------------------------------------------------------------------

    wire [7:0] regfile_data_w;
    wire regfile_palette_we_w;
    wire [7:0] regfile_palette_index_w;
    wire [11:0] regfile_palette_rgb_w;
    wire [7:0] cursor_col_w;
    wire [7:0] cursor_row_w;
    wire [2:0] cursor_ctl_w;
    wire [7:0] scroll_origin_w;
    wire [7:0] regfile_cell_col_w;
    wire [7:0] regfile_cell_row_w;
    wire regfile_cell_we_w;
    wire [31:0] regfile_cell_data_w;
    wire regfile_cell_drop_w;
    wire regfile_font_we_w;
    wire [10:0] regfile_font_addr_w;
    wire [7:0] regfile_font_data_w;
    wire regfile_font16_we_w;
    wire [11:0] regfile_font16_addr_w;
    wire [7:0] regfile_font16_data_w;
    wire [7:0] draw_columns_w;
    wire [7:0] draw_rows_w;
    wire [7:0] cell_ring_row_w;
    wire regfile_fill_start_w;
    wire [383:0] row_map_w;
    wire [15:0] regfile_fill_count_w;

    a2fpga_register_file #(
        .BUILD_BCD(BUILD_BCD)
    ) register_file (
        .clk_i(clk),
        .reset_n_i(rst_n),
        .clear_i(!a2bus_if.system_reset_n),
        .access_i(ENABLE && access_enable_i),
        .write_i(register_write_w),
        .read_i(register_read_w),
        .addr_i(a2bus_if.addr),
        .data_i(a2bus_if.data),
        .columns_i(draw_columns_w),
        .rows_i(draw_rows_w),
        .data_o(regfile_data_w),
        .palette_we_o(regfile_palette_we_w),
        .palette_index_o(regfile_palette_index_w),
        .palette_rgb_o(regfile_palette_rgb_w),
        .cursor_col_o(cursor_col_w),
        .cursor_row_o(cursor_row_w),
        .cursor_ctl_o(cursor_ctl_w),
        .scroll_origin_o(scroll_origin_w),
        .cell_col_o(regfile_cell_col_w),
        .cell_row_o(regfile_cell_row_w),
        .cell_we_o(regfile_cell_we_w),
        .cell_data_o(regfile_cell_data_w),
        .cell_drop_o(regfile_cell_drop_w),
        .font_we_o(regfile_font_we_w),
        .font_addr_o(regfile_font_addr_w),
        .font_data_o(regfile_font_data_w),
        .font16_we_o(regfile_font16_we_w),
        .font16_addr_o(regfile_font16_addr_w),
        .font16_data_o(regfile_font16_data_w),
        .ext_format_o(regfile_ext_format_w),
        .fill_start_o(regfile_fill_start_w),
        .fill_count_o(regfile_fill_count_w),
        .row_map_o(row_map_w)
    );

    // Cell writes use the latest written scroll origin, so a row cleared
    // right after an origin change lands where the next frame shows it.
    enhanced_text_ring_row cell_ring (
        .mode_i(control_r[2:0]),
        .row_i(regfile_cell_row_w),
        .origin_i(scroll_origin_w),
        .rows_o(draw_rows_w),
        .columns_o(draw_columns_w),
        .ring_row_o(cell_ring_row_w)
    );

    // Registered every clock: CELL_COL/ROW settle many clocks before the
    // fourth data write commits a cell, which keeps this adder chain off
    // the bus-to-queue path.  The ring row is registered first, so the
    // mode's row arithmetic starts from a register rather than from the
    // ring's compare and subtract.
    logic [7:0] cell_ring_row_r;
    logic [7:0] cell_memory_row_r;
    logic [20:0] cell_word_address_r;
    always_ff @(posedge clk) begin
        cell_ring_row_r <= cell_ring_row_w;
        cell_memory_row_r <= map_row(row_map_w, cell_ring_row_r);
        cell_word_address_r <= selected_draw_base_w +
            row_word_offset(control_r[2:0], {1'b0, cell_memory_row_r}) +
            {13'd0, regfile_cell_col_w};
    end

    // ---------------------------------------------------------------------
    // Cell fill (enhanced_text_cell_fill.sv): CELL_FILL copies of the last
    // stored cell.  Its row is mapped through the scroll ring and the row map
    // and turned into a word address here, in three registered steps as a
    // single cell's is.
    // ---------------------------------------------------------------------
    wire [7:0] fill_row_w;
    wire fill_write_request_w;
    wire [20:0] fill_address_w;
    wire [31:0] fill_data_w;
    wire fill_active_w;
    wire fill_accept_w;
    wire [7:0] fill_ring_row_w;
    wire [7:0] fill_rows_w;
    wire [7:0] fill_columns_w;
    logic [7:0] fill_ring_row_r;
    logic [7:0] fill_memory_row_r;
    logic [20:0] fill_row_address_r;

    enhanced_text_ring_row fill_ring (
        .mode_i(control_r[2:0]),
        .row_i(fill_row_w),
        .origin_i(scroll_origin_w),
        .rows_o(fill_rows_w),
        .columns_o(fill_columns_w),
        .ring_row_o(fill_ring_row_w)
    );

    always_ff @(posedge clk) begin
        fill_ring_row_r <= fill_ring_row_w;
        fill_memory_row_r <= map_row(row_map_w, fill_ring_row_r);
        fill_row_address_r <= selected_draw_base_w +
            row_word_offset(control_r[2:0], {1'b0, fill_memory_row_r});
    end

    enhanced_text_cell_fill cell_fill (
        .clk_i(clk),
        .reset_n_i(rst_n),
        .abort_i(!a2bus_if.system_reset_n || !mode_enable_o ||
                 !text_format_control_w),
        .start_i(regfile_fill_start_w),
        .count_i(regfile_fill_count_w),
        .col_i(regfile_cell_col_w),
        .row_i(regfile_cell_row_w),
        .data_i(regfile_cell_data_w),
        .columns_i(fill_columns_w),
        .rows_i(fill_rows_w),
        .row_address_i(fill_row_address_r),
        .accept_i(fill_accept_w),
        .row_o(fill_row_w),
        .request_o(fill_write_request_w),
        .address_o(fill_address_w),
        .data_o(fill_data_w),
        .active_o(fill_active_w)
    );
    wire e1_cell_overlay_w = mode_enable_o &&
        indexed_format_control_w && overlay_format_control_w;
    wire e1_cell_text_w = mode_enable_o && text_format_control_w;
    wire e1_cell_capture_enable_w = e1_cell_text_w ||
        e1_cell_overlay_w;
    wire [2:0] e1_cell_format_w = e1_cell_text_w ?
        control_r[2:0] : overlay_control_r[2:0];
    wire e1_cell_draw_page_w = e1_cell_text_w ?
        control_r[4] : overlay_control_r[3];
    wire e1_cell_capture_armed_w;
    wire e1_text_write_request_w;
    wire [20:0] e1_text_write_word_address_w;
    wire [31:0] e1_text_write_data_w;
    wire [3:0] e1_text_write_byte_enable_w;
    logic e1_text_write_pending_r;
    logic [20:0] e1_text_write_word_address_r;
    logic [31:0] e1_text_write_data_r;
    logic [3:0] e1_text_write_byte_enable_r;
    enhanced_text_e1_capture #(
        .PAGE0_WORD_BASE(PAGE0_WORD_BASE),
        .PAGE1_WORD_BASE(PAGE1_WORD_BASE),
        .OVERLAY_PAGE0_WORD_BASE(OVERLAY_PAGE0_WORD_BASE),
        .OVERLAY_PAGE1_WORD_BASE(OVERLAY_PAGE1_WORD_BASE)
    ) enhanced_text_e1_capture (
        .clk_i(clk),
        .reset_n_i(rst_n),
        .system_reset_n_i(a2bus_if.system_reset_n),
        .text_enable_i(e1_cell_capture_enable_w),
        .overlay_store_i(e1_cell_overlay_w),
        .format_i(e1_cell_format_w),
        .draw_page_i(e1_cell_draw_page_w),
        .status_write_i(register_write_w &&
            (a2bus_if.addr == STATUS_ADDR)),
        .status_write_data_i(a2bus_if.data),
        .bus_m2b0_i(a2bus_if.m2b0),
        .bus_rw_n_i(a2bus_if.rw_n),
        .bus_addr_i(a2bus_if.addr),
        .bus_data_i(a2bus_if.data),
        .bus_data_in_strobe_i(a2bus_if.data_in_strobe),
        .capture_armed_o(e1_cell_capture_armed_w),
        .write_request_o(e1_text_write_request_w),
        .write_word_address_o(e1_text_write_word_address_w),
        .write_data_o(e1_text_write_data_w),
        .write_byte_enable_o(e1_text_write_byte_enable_w)
    );

    // Isolate the SDRAM queue from the Apple bridge's registered strobe.
    // Keep every decoded E1 cell transaction stable for a complete clk
    // cycle, including the final byte immediately before software disarms
    // the aperture. Consecutive bus writes pipeline without a bubble.
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            e1_text_write_pending_r <= 1'b0;
            e1_text_write_word_address_r <= 21'd0;
            e1_text_write_data_r <= 32'd0;
            e1_text_write_byte_enable_r <= 4'd0;
        end else if (!a2bus_if.system_reset_n) begin
            e1_text_write_pending_r <= 1'b0;
        end else begin
            e1_text_write_pending_r <= e1_text_write_request_w;
            if (e1_text_write_request_w) begin
                e1_text_write_word_address_r <=
                    e1_text_write_word_address_w;
                e1_text_write_data_r <= e1_text_write_data_w;
                e1_text_write_byte_enable_r <=
                    e1_text_write_byte_enable_w;
            end
        end
    end

    // $C0BE=$E0 maps the first 2 KiB of E1:$2000 to the writable 256-glyph
    // font. Hardware uses a native Gowin semi-dual-port block RAM so Apple
    // writes on clk cannot collide with registered scanout reads on clk_pixel.
    // Simulation retains the equivalent behavioral array below.
    logic font_capture_armed_r;
    logic [10:0] font_address_s3_r;
`ifndef GW_IDE
    logic [7:0] text_font [0:2047]
        /* synthesis syn_ramstyle="block_ram" */;
    initial $readmemh("enhanced_text_font.hex", text_font);
`endif

    wire font_capture_status_write_w = register_write_w &&
        (a2bus_if.addr == STATUS_ADDR);
    wire font_bus_write_w = font_capture_armed_r &&
        a2bus_if.m2b0 && !a2bus_if.rw_n &&
        a2bus_if.data_in_strobe &&
        (a2bus_if.addr >= 16'h2000) &&
        (a2bus_if.addr <= 16'h27FF);
    logic font_write_pending_r;
    logic [10:0] font_write_address_r;
    logic [7:0] font_write_data_r;

    // The Apple bridge presents its captured data and strobe from registers
    // clocked by clk. Latch a complete transaction, then hold address, data,
    // and enable stable for a full cycle before the native BSRAM write edge.
    // The register file's font port ($1000-$17FF) arrives the same way, one
    // registered byte already in the RAM's form; the two come from separate
    // bus writes, so they never land in the same clock.
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            font_write_pending_r <= 1'b0;
            font_write_address_r <= 11'd0;
            font_write_data_r <= 8'd0;
        end else begin
            font_write_pending_r <= font_bus_write_w || regfile_font_we_w;
            if (font_bus_write_w) begin
                font_write_address_r <= a2bus_if.addr[10:0];
                font_write_data_r <= a2bus_if.data;
            end else if (regfile_font_we_w) begin
                font_write_address_r <= regfile_font_addr_w;
                font_write_data_r <= regfile_font_data_w;
            end
        end
    end

`ifdef GW_IDE
    wire [31:0] text_font_data_w;
    // Gowin hardware maps address zero to the least-significant byte of each
    // INIT_RAM constant. Reverse each 32-byte source block so the physical
    // address sequence still matches enhanced_text_font.hex.
    SDPB #(
        .READ_MODE(1'b0),
        .BIT_WIDTH_0(8),
        .BIT_WIDTH_1(8),
        .BLK_SEL_0(3'b000),
        .BLK_SEL_1(3'b000),
        .RESET_MODE("SYNC"),
        .INIT_RAM_00(256'h001C22020202221C001E22221E22221E0022223E22221408003C021A3A2A221C),
        .INIT_RAM_01(256'h003C22320202023C000202021E02023E003E02021E02023E001E22222222221E),
        .INIT_RAM_02(256'h0022120A060A1222001C222020202020001C08080808081C002222223E222222),
        .INIT_RAM_03(256'h001C22222222221C002222322A262222002222222A2A3622003E020202020202),
        .INIT_RAM_04(256'h001C22201C02221C0022120A1E22221E002C122A2222221C000202021E22221E),
        .INIT_RAM_05(256'h0022362A2A2222220008142222222222001C222222222222000808080808083E),
        .INIT_RAM_06(256'h003E06060606063E003E02040810203E00080808081422220022221408142222),
        .INIT_RAM_07(256'h7F000000000000000000002214080000003E30303030303E0000201008040200),
        .INIT_RAM_08(256'h0014143E143E1414000000000014141400080008080808080000000000000000),
        .INIT_RAM_09(256'h0000000000080808002C122A040A0A04003032040810260600081E281C0A3C08),
        .INIT_RAM_0A(256'h000008083E08080000082A1C081C2A0800081020202010080008040202020408),
        .INIT_RAM_0B(256'h00000204081020000008000000000000000000003E0000000004080800000000),
        .INIT_RAM_0C(256'h001C22201810203E003E02041820221C001C080808080C08001C22262A32221C),
        .INIT_RAM_0D(256'h000404040810203E001C22221E020438001C2220201E023E0010103E12141810),
        .INIT_RAM_0E(256'h00040808000800000000000800080000000E10203C22221C001C22221C22221C),
        .INIT_RAM_0F(256'h000800080810221C00040810201008040000003E003E00000010080402040810),
        .INIT_RAM_10(256'h80D5EBF7F7EBDD80BDC9E1F1F9FDFFFFC9B5DEDEBEC9F7EFC981C0C080C9F7EF),
        .INIT_RAM_11(256'h8FF7F3F8FFF8E7FFFDC0CF86CE819F8F8084848A93A0C080FFFBFBF5EEDFBFFF),
        .INIT_RAM_12(256'hF7F7F7F7B6D5E3F7F7E3D5B6F7F7F7F7D5FFFFFFFFFFFFFFFFF7FBFD80FDFBF7),
        .INIT_RAM_13(256'h90EFE7E381E3E7ECC0C0C0C0C0C0C0C0FBF980B9BBBFBFBFFFFFFFFFFFFFFF80),
        .INIT_RAM_14(256'hFFFFFFFF80FFFFFFBFB7F780C1E3B7BFBFB7E3C180F7B7BF84FBF3E3C0E3F39B),
        .INIT_RAM_15(256'hD5AAD5AAD5AAD5AAAAD5AAD5AAD5AAD5FFF7EFDF80DFEFF780FEFEFEFEFEFEFE),
        .INIT_RAM_16(256'hFFF7E3C180C1E3F7BFBFBFBFBFBFBFBFFF80BFBFBFC0FFFFFF80FEFEFEBEC1FF),
        .INIT_RAM_17(256'hFEFEFEFEFEFEFEFE80BFBFB3B3BFBF80FFEBEB88FF88EBEB80FFFFFFFFFFFF80),
        .INIT_RAM_18(256'h003C0202023C0000001E2222221E0202003C223C201C00000000000000100804),
        .INIT_RAM_19(256'h1C203C22221C0000000404041E042418003C023E221C0000003C2222223C2020),
        .INIT_RAM_1A(256'h0022120E122202020C12101010180010001C0808080C000800222222221E0202),
        .INIT_RAM_1B(256'h001C2222221C000000222222221E000000222A2A2A360000001C08080808080C),
        .INIT_RAM_1C(256'h001E201C023C000000020202063A000020203C22223C000002021E22221E0000),
        .INIT_RAM_1D(256'h00362A2A222200000008142222220000002C32222222000000182404041E0404),
        .INIT_RAM_1E(256'h00380C0C060C0C38003E0408103E00001C203C22222200000022140814220000),
        .INIT_RAM_1F(256'h00002A142A142A000000000000001A2C000E18183018180E0808080808080808),
        .INIT_RAM_20(256'hFFE3DDFDFDFDDDE3FFE1DDDDE1DDDDE1FFDDDDC1DDDDEBF7FFC3FDE5C5D5DDE3),
        .INIT_RAM_21(256'hFFC3DDCDFDFDFDC3FFFDFDFDE1FDFDC1FFC1FDFDE1FDFDC1FFE1DDDDDDDDDDE1),
        .INIT_RAM_22(256'hFFDDEDF5F9F5EDDDFFE3DDDFDFDFDFDFFFE3F7F7F7F7F7E3FFDDDDDDC1DDDDDD),
        .INIT_RAM_23(256'hFFE3DDDDDDDDDDE3FFDDDDCDD5D9DDDDFFDDDDDDD5D5C9DDFFC1FDFDFDFDFDFD),
        .INIT_RAM_24(256'hFFE3DDDFE3FDDDE3FFDDEDF5E1DDDDE1FFD3EDD5DDDDDDE3FFFDFDFDE1DDDDE1),
        .INIT_RAM_25(256'hFFDDC9D5D5DDDDDDFFF7EBDDDDDDDDDDFFE3DDDDDDDDDDDDFFF7F7F7F7F7F7C1),
        .INIT_RAM_26(256'hFFC1F9F9F9F9F9C1FFC1FDFBF7EFDFC1FFF7F7F7F7EBDDDDFFDDDDEBF7EBDDDD),
        .INIT_RAM_27(256'h80FFFFFFFFFFFFFFFFFFFFDDEBF7FFFFFFC1CFCFCFCFCFC1FFFFDFEFF7FBFDFF),
        .INIT_RAM_28(256'hFFEBEBC1EBC1EBEBFFFFFFFFFFEBEBEBFFF7FFF7F7F7F7F7FFFFFFFFFFFFFFFF),
        .INIT_RAM_29(256'hFFFFFFFFFFF7F7F7FFD3EDD5FBF5F5FBFFCFCDFBF7EFD9F9FFF7E1D7E3F5C3F7),
        .INIT_RAM_2A(256'hFFFFF7F7C1F7F7FFFFF7D5E3F7E3D5F7FFF7EFDFDFDFEFF7FFF7FBFDFDFDFBF7),
        .INIT_RAM_2B(256'hFFFFFDFBF7EFDFFFFFF7FFFFFFFFFFFFFFFFFFFFC1FFFFFFFFFBF7F7FFFFFFFF),
        .INIT_RAM_2C(256'hFFE3DDDFE7EFDFC1FFC1FDFBE7DFDDE3FFE3F7F7F7F7F3F7FFE3DDD9D5CDDDE3),
        .INIT_RAM_2D(256'hFFFBFBFBF7EFDFC1FFE3DDDDE1FDFBC7FFE3DDDFDFE1FDC1FFEFEFC1EDEBE7EF),
        .INIT_RAM_2E(256'hFFFBF7F7FFF7FFFFFFFFFFF7FFF7FFFFFFF1EFDFC3DDDDE3FFE3DDDDE3DDDDE3),
        .INIT_RAM_2F(256'hFFF7FFF7F7EFDDE3FFFBF7EFDFEFF7FBFFFFFFC1FFC1FFFFFFEFF7FBFDFBF7EF),
        .INIT_RAM_30(256'hFFE3DDFDFDFDDDE3FFE1DDDDE1DDDDE1FFDDDDC1DDDDEBF7FFC3FDE5C5D5DDE3),
        .INIT_RAM_31(256'hFFC3DDCDFDFDFDC3FFFDFDFDE1FDFDC1FFC1FDFDE1FDFDC1FFE1DDDDDDDDDDE1),
        .INIT_RAM_32(256'hFFDDEDF5F9F5EDDDFFE3DDDFDFDFDFDFFFE3F7F7F7F7F7E3FFDDDDDDC1DDDDDD),
        .INIT_RAM_33(256'hFFE3DDDDDDDDDDE3FFDDDDCDD5D9DDDDFFDDDDDDD5D5C9DDFFC1FDFDFDFDFDFD),
        .INIT_RAM_34(256'hFFE3DDDFE3FDDDE3FFDDEDF5E1DDDDE1FFD3EDD5DDDDDDE3FFFDFDFDE1DDDDE1),
        .INIT_RAM_35(256'hFFDDC9D5D5DDDDDDFFF7EBDDDDDDDDDDFFE3DDDDDDDDDDDDFFF7F7F7F7F7F7C1),
        .INIT_RAM_36(256'hFFC1F9F9F9F9F9C1FFC1FDFBF7EFDFC1FFF7F7F7F7EBDDDDFFDDDDEBF7EBDDDD),
        .INIT_RAM_37(256'h80FFFFFFFFFFFFFFFFFFFFDDEBF7FFFFFFC1CFCFCFCFCFC1FFFFDFEFF7FBFDFF),
        .INIT_RAM_38(256'hFFC3FDFDFDC3FFFFFFE1DDDDDDE1FDFDFFC3DDC3DFE3FFFFFFFFFFFFFFEFF7FB),
        .INIT_RAM_39(256'hE3DFC3DDDDE3FFFFFFFBFBFBE1FBDBE7FFC3FDC1DDE3FFFFFFC3DDDDDDC3DFDF),
        .INIT_RAM_3A(256'hFFDDEDF1EDDDFDFDF3EDEFEFEFE7FFEFFFE3F7F7F7F3FFF7FFDDDDDDDDE1FDFD),
        .INIT_RAM_3B(256'hFFE3DDDDDDE3FFFFFFDDDDDDDDE1FFFFFFDDD5D5D5C9FFFFFFE3F7F7F7F7F7F3),
        .INIT_RAM_3C(256'hFFE1DFE3FDC3FFFFFFFDFDFDF9C5FFFFDFDFC3DDDDC3FFFFFDFDE1DDDDE1FFFF),
        .INIT_RAM_3D(256'hFFC9D5D5DDDDFFFFFFF7EBDDDDDDFFFFFFD3CDDDDDDDFFFFFFE7DBFBFBE1FBFB),
        .INIT_RAM_3E(256'hFFC7F3F3F9F3F3C7FFC1FBF7EFC1FFFFE3DFC3DDDDDDFFFFFFDDEBF7EBDDFFFF),
        .INIT_RAM_3F(256'hFFFFD5EBD5EBD5FFFFFFFFFFFFFFE5D3FFF1E7E7CFE7E7F1F7F7F7F7F7F7F7F7)
    ) text_font_bram (
        .DO(text_font_data_w),
        .DI({24'd0, font_write_data_r}),
        .BLKSELA(3'b000),
        .BLKSELB(3'b000),
        .ADA({font_write_address_r, 3'b000}),
        .ADB({font_address_s3_r, 3'b000}),
        .CLKA(clk),
        .CLKB(clk_pixel),
        .CEA(font_write_pending_r),
        .CEB(1'b1),
        .OCE(1'b0),
        .RESETA(1'b0),
        .RESETB(1'b0)
    );
`endif

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            font_capture_armed_r <= 1'b0;
        end else begin
            if (!a2bus_if.system_reset_n || !mode_enable_o) begin
                font_capture_armed_r <= 1'b0;
            end else if (font_capture_status_write_w) begin
                font_capture_armed_r <= a2bus_if.data == 8'hE0;
            end
        end
    end

`ifndef GW_IDE
    always_ff @(posedge clk) begin
        if (font_write_pending_r)
            text_font[font_write_address_r] <= font_write_data_r;
    end
`endif

    // The 16-row font: 256 glyphs x 16 rows for 160x45's 8x16 cells, written
    // only through the register file ($2000-$2FFF), stored like the 8-row
    // font.  At power-on it is the 8-row font with every row doubled
    // (tools/gen_font16_init.py).  Two 2 KiB blocks, glyphs $00-$7F and
    // $80-$FF, selected by address bit 11.
    logic [11:0] font16_address_s3_r;
`ifndef GW_IDE
    logic [7:0] text_font16 [0:4095]
        /* synthesis syn_ramstyle="block_ram" */;
    initial $readmemh("enhanced_text_font16.hex", text_font16);
`endif
    logic font16_write_pending_r;
    logic [11:0] font16_write_address_r;
    logic [7:0] font16_write_data_r;
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            font16_write_pending_r <= 1'b0;
            font16_write_address_r <= 12'd0;
            font16_write_data_r <= 8'd0;
        end else begin
            font16_write_pending_r <= regfile_font16_we_w;
            if (regfile_font16_we_w) begin
                font16_write_address_r <= regfile_font16_addr_w;
                font16_write_data_r <= regfile_font16_data_w;
            end
        end
    end
`ifdef GW_IDE
    wire [31:0] text_font16_lo_data_w;
    wire [31:0] text_font16_hi_data_w;
    SDPB #(
        .READ_MODE(1'b0),
        .BIT_WIDTH_0(8),
        .BIT_WIDTH_1(8),
        .BLK_SEL_0(3'b000),
        .BLK_SEL_1(3'b000),
        .RESET_MODE("SYNC"),
        .INIT_RAM_00(256'h0000222222223E3E222222221414080800003C3C02021A1A3A3A2A2A22221C1C),
        .INIT_RAM_01(256'h00001C1C222202020202020222221C1C00001E1E222222221E1E222222221E1E),
        .INIT_RAM_02(256'h00003E3E020202021E1E020202023E3E00001E1E222222222222222222221E1E),
        .INIT_RAM_03(256'h00003C3C222232320202020202023C3C00000202020202021E1E020202023E3E),
        .INIT_RAM_04(256'h00001C1C080808080808080808081C1C00002222222222223E3E222222222222),
        .INIT_RAM_05(256'h0000222212120A0A06060A0A1212222200001C1C222220202020202020202020),
        .INIT_RAM_06(256'h00002222222222222A2A2A2A3636222200003E3E020202020202020202020202),
        .INIT_RAM_07(256'h00001C1C222222222222222222221C1C00002222222232322A2A262622222222),
        .INIT_RAM_08(256'h00002C2C12122A2A2222222222221C1C00000202020202021E1E222222221E1E),
        .INIT_RAM_09(256'h00001C1C222220201C1C020222221C1C0000222212120A0A1E1E222222221E1E),
        .INIT_RAM_0A(256'h00001C1C22222222222222222222222200000808080808080808080808083E3E),
        .INIT_RAM_0B(256'h0000222236362A2A2A2A22222222222200000808141422222222222222222222),
        .INIT_RAM_0C(256'h0000080808080808080814142222222200002222222214140808141422222222),
        .INIT_RAM_0D(256'h00003E3E060606060606060606063E3E00003E3E020204040808101020203E3E),
        .INIT_RAM_0E(256'h00003E3E303030303030303030303E3E00000000202010100808040402020000),
        .INIT_RAM_0F(256'h7F7F000000000000000000000000000000000000000022221414080800000000),
        .INIT_RAM_10(256'h0000080800000808080808080808080800000000000000000000000000000000),
        .INIT_RAM_11(256'h0000141414143E3E14143E3E1414141400000000000000000000141414141414),
        .INIT_RAM_12(256'h00003030323204040808101026260606000008081E1E28281C1C0A0A3C3C0808),
        .INIT_RAM_13(256'h0000000000000000000008080808080800002C2C12122A2A04040A0A0A0A0404),
        .INIT_RAM_14(256'h0000080810102020202020201010080800000808040402020202020204040808),
        .INIT_RAM_15(256'h00000000080808083E3E080808080000000008082A2A1C1C08081C1C2A2A0808),
        .INIT_RAM_16(256'h00000000000000003E3E00000000000000000404080808080000000000000000),
        .INIT_RAM_17(256'h0000000002020404080810102020000000000808000000000000000000000000),
        .INIT_RAM_18(256'h00001C1C08080808080808080C0C080800001C1C222226262A2A323222221C1C),
        .INIT_RAM_19(256'h00001C1C222220201818101020203E3E00003E3E020204041818202022221C1C),
        .INIT_RAM_1A(256'h00001C1C2222202020201E1E02023E3E0000101010103E3E1212141418181010),
        .INIT_RAM_1B(256'h00000404040404040808101020203E3E00001C1C222222221E1E020204043838),
        .INIT_RAM_1C(256'h00000E0E101020203C3C222222221C1C00001C1C222222221C1C222222221C1C),
        .INIT_RAM_1D(256'h0000040408080808000008080000000000000000000008080000080800000000),
        .INIT_RAM_1E(256'h0000000000003E3E00003E3E0000000000001010080804040202040408081010),
        .INIT_RAM_1F(256'h00000808000008080808101022221C1C00000404080810102020101008080404),
        .INIT_RAM_20(256'hC9C9B5B5DEDEDEDEBEBEC9C9F7F7EFEFC9C98181C0C0C0C08080C9C9F7F7EFEF),
        .INIT_RAM_21(256'h8080D5D5EBEBF7F7F7F7EBEBDDDD8080BDBDC9C9E1E1F1F1F9F9FDFDFFFFFFFF),
        .INIT_RAM_22(256'h8080848484848A8A9393A0A0C0C08080FFFFFBFBFBFBF5F5EEEEDFDFBFBFFFFF),
        .INIT_RAM_23(256'h8F8FF7F7F3F3F8F8FFFFF8F8E7E7FFFFFDFDC0C0CFCF8686CECE81819F9F8F8F),
        .INIT_RAM_24(256'hD5D5FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF7F7FBFBFDFD8080FDFDFBFBF7F7),
        .INIT_RAM_25(256'hF7F7F7F7F7F7F7F7B6B6D5D5E3E3F7F7F7F7E3E3D5D5B6B6F7F7F7F7F7F7F7F7),
        .INIT_RAM_26(256'hFBFBF9F98080B9B9BBBBBFBFBFBFBFBFFFFFFFFFFFFFFFFFFFFFFFFFFFFF8080),
        .INIT_RAM_27(256'h9090EFEFE7E7E3E38181E3E3E7E7ECECC0C0C0C0C0C0C0C0C0C0C0C0C0C0C0C0),
        .INIT_RAM_28(256'hBFBFB7B7E3E3C1C18080F7F7B7B7BFBF8484FBFBF3F3E3E3C0C0E3E3F3F39B9B),
        .INIT_RAM_29(256'hFFFFFFFFFFFFFFFF8080FFFFFFFFFFFFBFBFB7B7F7F78080C1C1E3E3B7B7BFBF),
        .INIT_RAM_2A(256'hFFFFF7F7EFEFDFDF8080DFDFEFEFF7F78080FEFEFEFEFEFEFEFEFEFEFEFEFEFE),
        .INIT_RAM_2B(256'hD5D5AAAAD5D5AAAAD5D5AAAAD5D5AAAAAAAAD5D5AAAAD5D5AAAAD5D5AAAAD5D5),
        .INIT_RAM_2C(256'hFFFF8080BFBFBFBFBFBFC0C0FFFFFFFFFFFF8080FEFEFEFEFEFEBEBEC1C1FFFF),
        .INIT_RAM_2D(256'hFFFFF7F7E3E3C1C18080C1C1E3E3F7F7BFBFBFBFBFBFBFBFBFBFBFBFBFBFBFBF),
        .INIT_RAM_2E(256'hFFFFEBEBEBEB8888FFFF8888EBEBEBEB8080FFFFFFFFFFFFFFFFFFFFFFFF8080),
        .INIT_RAM_2F(256'hFEFEFEFEFEFEFEFEFEFEFEFEFEFEFEFE8080BFBFBFBFB3B3B3B3BFBFBFBF8080),
        .INIT_RAM_30(256'h00003C3C22223C3C20201C1C0000000000000000000000000000101008080404),
        .INIT_RAM_31(256'h00003C3C0202020202023C3C0000000000001E1E2222222222221E1E02020202),
        .INIT_RAM_32(256'h00003C3C02023E3E22221C1C0000000000003C3C2222222222223C3C20202020),
        .INIT_RAM_33(256'h1C1C20203C3C222222221C1C0000000000000404040404041E1E040424241818),
        .INIT_RAM_34(256'h00001C1C0808080808080C0C00000808000022222222222222221E1E02020202),
        .INIT_RAM_35(256'h0000222212120E0E12122222020202020C0C1212101010101010181800001010),
        .INIT_RAM_36(256'h000022222A2A2A2A2A2A36360000000000001C1C080808080808080808080C0C),
        .INIT_RAM_37(256'h00001C1C2222222222221C1C00000000000022222222222222221E1E00000000),
        .INIT_RAM_38(256'h202020203C3C222222223C3C00000000020202021E1E222222221E1E00000000),
        .INIT_RAM_39(256'h00001E1E20201C1C02023C3C00000000000002020202020206063A3A00000000),
        .INIT_RAM_3A(256'h00002C2C323222222222222200000000000018182424040404041E1E04040404),
        .INIT_RAM_3B(256'h000036362A2A2A2A222222220000000000000808141422222222222200000000),
        .INIT_RAM_3C(256'h1C1C20203C3C2222222222220000000000002222141408081414222200000000),
        .INIT_RAM_3D(256'h000038380C0C0C0C06060C0C0C0C383800003E3E0404080810103E3E00000000),
        .INIT_RAM_3E(256'h00000E0E181818183030181818180E0E08080808080808080808080808080808),
        .INIT_RAM_3F(256'h000000002A2A14142A2A14142A2A00000000000000000000000000001A1A2C2C)
    ) text_font16_lo_bram (
        .DO(text_font16_lo_data_w),
        .DI({24'd0, font16_write_data_r}),
        .BLKSELA(3'b000),
        .BLKSELB(3'b000),
        .ADA({font16_write_address_r[10:0], 3'b000}),
        .ADB({font16_address_s3_r[10:0], 3'b000}),
        .CLKA(clk),
        .CLKB(clk_pixel),
        .CEA(font16_write_pending_r && !font16_write_address_r[11]),
        .CEB(1'b1),
        .OCE(1'b0),
        .RESETA(1'b0),
        .RESETB(1'b0)
    );
    SDPB #(
        .READ_MODE(1'b0),
        .BIT_WIDTH_0(8),
        .BIT_WIDTH_1(8),
        .BLK_SEL_0(3'b000),
        .BLK_SEL_1(3'b000),
        .RESET_MODE("SYNC"),
        .INIT_RAM_00(256'hFFFFDDDDDDDDC1C1DDDDDDDDEBEBF7F7FFFFC3C3FDFDE5E5C5C5D5D5DDDDE3E3),
        .INIT_RAM_01(256'hFFFFE3E3DDDDFDFDFDFDFDFDDDDDE3E3FFFFE1E1DDDDDDDDE1E1DDDDDDDDE1E1),
        .INIT_RAM_02(256'hFFFFC1C1FDFDFDFDE1E1FDFDFDFDC1C1FFFFE1E1DDDDDDDDDDDDDDDDDDDDE1E1),
        .INIT_RAM_03(256'hFFFFC3C3DDDDCDCDFDFDFDFDFDFDC3C3FFFFFDFDFDFDFDFDE1E1FDFDFDFDC1C1),
        .INIT_RAM_04(256'hFFFFE3E3F7F7F7F7F7F7F7F7F7F7E3E3FFFFDDDDDDDDDDDDC1C1DDDDDDDDDDDD),
        .INIT_RAM_05(256'hFFFFDDDDEDEDF5F5F9F9F5F5EDEDDDDDFFFFE3E3DDDDDFDFDFDFDFDFDFDFDFDF),
        .INIT_RAM_06(256'hFFFFDDDDDDDDDDDDD5D5D5D5C9C9DDDDFFFFC1C1FDFDFDFDFDFDFDFDFDFDFDFD),
        .INIT_RAM_07(256'hFFFFE3E3DDDDDDDDDDDDDDDDDDDDE3E3FFFFDDDDDDDDCDCDD5D5D9D9DDDDDDDD),
        .INIT_RAM_08(256'hFFFFD3D3EDEDD5D5DDDDDDDDDDDDE3E3FFFFFDFDFDFDFDFDE1E1DDDDDDDDE1E1),
        .INIT_RAM_09(256'hFFFFE3E3DDDDDFDFE3E3FDFDDDDDE3E3FFFFDDDDEDEDF5F5E1E1DDDDDDDDE1E1),
        .INIT_RAM_0A(256'hFFFFE3E3DDDDDDDDDDDDDDDDDDDDDDDDFFFFF7F7F7F7F7F7F7F7F7F7F7F7C1C1),
        .INIT_RAM_0B(256'hFFFFDDDDC9C9D5D5D5D5DDDDDDDDDDDDFFFFF7F7EBEBDDDDDDDDDDDDDDDDDDDD),
        .INIT_RAM_0C(256'hFFFFF7F7F7F7F7F7F7F7EBEBDDDDDDDDFFFFDDDDDDDDEBEBF7F7EBEBDDDDDDDD),
        .INIT_RAM_0D(256'hFFFFC1C1F9F9F9F9F9F9F9F9F9F9C1C1FFFFC1C1FDFDFBFBF7F7EFEFDFDFC1C1),
        .INIT_RAM_0E(256'hFFFFC1C1CFCFCFCFCFCFCFCFCFCFC1C1FFFFFFFFDFDFEFEFF7F7FBFBFDFDFFFF),
        .INIT_RAM_0F(256'h8080FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFDDDDEBEBF7F7FFFFFFFF),
        .INIT_RAM_10(256'hFFFFF7F7FFFFF7F7F7F7F7F7F7F7F7F7FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF),
        .INIT_RAM_11(256'hFFFFEBEBEBEBC1C1EBEBC1C1EBEBEBEBFFFFFFFFFFFFFFFFFFFFEBEBEBEBEBEB),
        .INIT_RAM_12(256'hFFFFCFCFCDCDFBFBF7F7EFEFD9D9F9F9FFFFF7F7E1E1D7D7E3E3F5F5C3C3F7F7),
        .INIT_RAM_13(256'hFFFFFFFFFFFFFFFFFFFFF7F7F7F7F7F7FFFFD3D3EDEDD5D5FBFBF5F5F5F5FBFB),
        .INIT_RAM_14(256'hFFFFF7F7EFEFDFDFDFDFDFDFEFEFF7F7FFFFF7F7FBFBFDFDFDFDFDFDFBFBF7F7),
        .INIT_RAM_15(256'hFFFFFFFFF7F7F7F7C1C1F7F7F7F7FFFFFFFFF7F7D5D5E3E3F7F7E3E3D5D5F7F7),
        .INIT_RAM_16(256'hFFFFFFFFFFFFFFFFC1C1FFFFFFFFFFFFFFFFFBFBF7F7F7F7FFFFFFFFFFFFFFFF),
        .INIT_RAM_17(256'hFFFFFFFFFDFDFBFBF7F7EFEFDFDFFFFFFFFFF7F7FFFFFFFFFFFFFFFFFFFFFFFF),
        .INIT_RAM_18(256'hFFFFE3E3F7F7F7F7F7F7F7F7F3F3F7F7FFFFE3E3DDDDD9D9D5D5CDCDDDDDE3E3),
        .INIT_RAM_19(256'hFFFFE3E3DDDDDFDFE7E7EFEFDFDFC1C1FFFFC1C1FDFDFBFBE7E7DFDFDDDDE3E3),
        .INIT_RAM_1A(256'hFFFFE3E3DDDDDFDFDFDFE1E1FDFDC1C1FFFFEFEFEFEFC1C1EDEDEBEBE7E7EFEF),
        .INIT_RAM_1B(256'hFFFFFBFBFBFBFBFBF7F7EFEFDFDFC1C1FFFFE3E3DDDDDDDDE1E1FDFDFBFBC7C7),
        .INIT_RAM_1C(256'hFFFFF1F1EFEFDFDFC3C3DDDDDDDDE3E3FFFFE3E3DDDDDDDDE3E3DDDDDDDDE3E3),
        .INIT_RAM_1D(256'hFFFFFBFBF7F7F7F7FFFFF7F7FFFFFFFFFFFFFFFFFFFFF7F7FFFFF7F7FFFFFFFF),
        .INIT_RAM_1E(256'hFFFFFFFFFFFFC1C1FFFFC1C1FFFFFFFFFFFFEFEFF7F7FBFBFDFDFBFBF7F7EFEF),
        .INIT_RAM_1F(256'hFFFFF7F7FFFFF7F7F7F7EFEFDDDDE3E3FFFFFBFBF7F7EFEFDFDFEFEFF7F7FBFB),
        .INIT_RAM_20(256'hFFFFDDDDDDDDC1C1DDDDDDDDEBEBF7F7FFFFC3C3FDFDE5E5C5C5D5D5DDDDE3E3),
        .INIT_RAM_21(256'hFFFFE3E3DDDDFDFDFDFDFDFDDDDDE3E3FFFFE1E1DDDDDDDDE1E1DDDDDDDDE1E1),
        .INIT_RAM_22(256'hFFFFC1C1FDFDFDFDE1E1FDFDFDFDC1C1FFFFE1E1DDDDDDDDDDDDDDDDDDDDE1E1),
        .INIT_RAM_23(256'hFFFFC3C3DDDDCDCDFDFDFDFDFDFDC3C3FFFFFDFDFDFDFDFDE1E1FDFDFDFDC1C1),
        .INIT_RAM_24(256'hFFFFE3E3F7F7F7F7F7F7F7F7F7F7E3E3FFFFDDDDDDDDDDDDC1C1DDDDDDDDDDDD),
        .INIT_RAM_25(256'hFFFFDDDDEDEDF5F5F9F9F5F5EDEDDDDDFFFFE3E3DDDDDFDFDFDFDFDFDFDFDFDF),
        .INIT_RAM_26(256'hFFFFDDDDDDDDDDDDD5D5D5D5C9C9DDDDFFFFC1C1FDFDFDFDFDFDFDFDFDFDFDFD),
        .INIT_RAM_27(256'hFFFFE3E3DDDDDDDDDDDDDDDDDDDDE3E3FFFFDDDDDDDDCDCDD5D5D9D9DDDDDDDD),
        .INIT_RAM_28(256'hFFFFD3D3EDEDD5D5DDDDDDDDDDDDE3E3FFFFFDFDFDFDFDFDE1E1DDDDDDDDE1E1),
        .INIT_RAM_29(256'hFFFFE3E3DDDDDFDFE3E3FDFDDDDDE3E3FFFFDDDDEDEDF5F5E1E1DDDDDDDDE1E1),
        .INIT_RAM_2A(256'hFFFFE3E3DDDDDDDDDDDDDDDDDDDDDDDDFFFFF7F7F7F7F7F7F7F7F7F7F7F7C1C1),
        .INIT_RAM_2B(256'hFFFFDDDDC9C9D5D5D5D5DDDDDDDDDDDDFFFFF7F7EBEBDDDDDDDDDDDDDDDDDDDD),
        .INIT_RAM_2C(256'hFFFFF7F7F7F7F7F7F7F7EBEBDDDDDDDDFFFFDDDDDDDDEBEBF7F7EBEBDDDDDDDD),
        .INIT_RAM_2D(256'hFFFFC1C1F9F9F9F9F9F9F9F9F9F9C1C1FFFFC1C1FDFDFBFBF7F7EFEFDFDFC1C1),
        .INIT_RAM_2E(256'hFFFFC1C1CFCFCFCFCFCFCFCFCFCFC1C1FFFFFFFFDFDFEFEFF7F7FBFBFDFDFFFF),
        .INIT_RAM_2F(256'h8080FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFDDDDEBEBF7F7FFFFFFFF),
        .INIT_RAM_30(256'hFFFFC3C3DDDDC3C3DFDFE3E3FFFFFFFFFFFFFFFFFFFFFFFFFFFFEFEFF7F7FBFB),
        .INIT_RAM_31(256'hFFFFC3C3FDFDFDFDFDFDC3C3FFFFFFFFFFFFE1E1DDDDDDDDDDDDE1E1FDFDFDFD),
        .INIT_RAM_32(256'hFFFFC3C3FDFDC1C1DDDDE3E3FFFFFFFFFFFFC3C3DDDDDDDDDDDDC3C3DFDFDFDF),
        .INIT_RAM_33(256'hE3E3DFDFC3C3DDDDDDDDE3E3FFFFFFFFFFFFFBFBFBFBFBFBE1E1FBFBDBDBE7E7),
        .INIT_RAM_34(256'hFFFFE3E3F7F7F7F7F7F7F3F3FFFFF7F7FFFFDDDDDDDDDDDDDDDDE1E1FDFDFDFD),
        .INIT_RAM_35(256'hFFFFDDDDEDEDF1F1EDEDDDDDFDFDFDFDF3F3EDEDEFEFEFEFEFEFE7E7FFFFEFEF),
        .INIT_RAM_36(256'hFFFFDDDDD5D5D5D5D5D5C9C9FFFFFFFFFFFFE3E3F7F7F7F7F7F7F7F7F7F7F3F3),
        .INIT_RAM_37(256'hFFFFE3E3DDDDDDDDDDDDE3E3FFFFFFFFFFFFDDDDDDDDDDDDDDDDE1E1FFFFFFFF),
        .INIT_RAM_38(256'hDFDFDFDFC3C3DDDDDDDDC3C3FFFFFFFFFDFDFDFDE1E1DDDDDDDDE1E1FFFFFFFF),
        .INIT_RAM_39(256'hFFFFE1E1DFDFE3E3FDFDC3C3FFFFFFFFFFFFFDFDFDFDFDFDF9F9C5C5FFFFFFFF),
        .INIT_RAM_3A(256'hFFFFD3D3CDCDDDDDDDDDDDDDFFFFFFFFFFFFE7E7DBDBFBFBFBFBE1E1FBFBFBFB),
        .INIT_RAM_3B(256'hFFFFC9C9D5D5D5D5DDDDDDDDFFFFFFFFFFFFF7F7EBEBDDDDDDDDDDDDFFFFFFFF),
        .INIT_RAM_3C(256'hE3E3DFDFC3C3DDDDDDDDDDDDFFFFFFFFFFFFDDDDEBEBF7F7EBEBDDDDFFFFFFFF),
        .INIT_RAM_3D(256'hFFFFC7C7F3F3F3F3F9F9F3F3F3F3C7C7FFFFC1C1FBFBF7F7EFEFC1C1FFFFFFFF),
        .INIT_RAM_3E(256'hFFFFF1F1E7E7E7E7CFCFE7E7E7E7F1F1F7F7F7F7F7F7F7F7F7F7F7F7F7F7F7F7),
        .INIT_RAM_3F(256'hFFFFFFFFD5D5EBEBD5D5EBEBD5D5FFFFFFFFFFFFFFFFFFFFFFFFFFFFE5E5D3D3)
    ) text_font16_hi_bram (
        .DO(text_font16_hi_data_w),
        .DI({24'd0, font16_write_data_r}),
        .BLKSELA(3'b000),
        .BLKSELB(3'b000),
        .ADA({font16_write_address_r[10:0], 3'b000}),
        .ADB({font16_address_s3_r[10:0], 3'b000}),
        .CLKA(clk),
        .CLKB(clk_pixel),
        .CEA(font16_write_pending_r && font16_write_address_r[11]),
        .CEB(1'b1),
        .OCE(1'b0),
        .RESETA(1'b0),
        .RESETB(1'b0)
    );
`else
    always_ff @(posedge clk) begin
        if (font16_write_pending_r)
            text_font16[font16_write_address_r] <= font16_write_data_r;
    end
`endif

    assign e1_text_capture_armed_o =
        e1_cell_capture_armed_w || font_capture_armed_r;
    wire aperture_write_w = ENABLE && access_enable_i && a2bus_if.phi0 &&
        control_r[7] && text_format_control_w && aperture_enable_r &&
        !a2bus_if.rw_n && a2bus_if.data_in_strobe &&
        (a2bus_if.addr[15:11] == 5'b11001);
    wire [16:0] aperture_byte_addr_w = {
        aperture_bank_r, a2bus_if.addr[10:0]
    };
    wire stream_write_request_w = pixel_write_w &&
        !blitter_command_mode_r && control_r[7] &&
        (pixel_pointer_r <= mode_last_byte(control_r[2:0]));
    wire aperture_write_request_w = aperture_write_w &&
        ({1'b0, aperture_byte_addr_w} <=
         mode_last_byte(control_r[2:0]));
    wire framebuffer_write_request_w =
        stream_write_request_w || aperture_write_request_w ||
        e1_text_write_pending_r || regfile_cell_we_w;
    wire cpu_wq_push_w = framebuffer_write_request_w && wq_room_w;
    assign blitter_write_accept_w = blitter_write_request_w &&
        wq_room_w && !framebuffer_write_request_w;
    assign fill_accept_w = fill_write_request_w && wq_room_w &&
        !framebuffer_write_request_w && !blitter_write_request_w;
    wire wq_push_w = cpu_wq_push_w || blitter_write_accept_w ||
        fill_accept_w;
    wire [17:0] selected_byte_addr_w = aperture_write_request_w ?
        {1'b0, aperture_byte_addr_w} : pixel_pointer_r;
    // E1 capture and register-file cell writes are one-clock requests
    // produced by different Apple bus cycles, so they never coincide.
    wire [20:0] selected_word_addr_w = e1_text_write_pending_r ?
        e1_text_write_word_address_r :
        regfile_cell_we_w ? cell_word_address_r :
        selected_draw_base_w + {5'd0, selected_byte_addr_w[17:2]};
    wire [31:0] selected_write_data_w = e1_text_write_pending_r ?
        e1_text_write_data_r :
        regfile_cell_we_w ? regfile_cell_data_w :
        {a2bus_if.data, a2bus_if.data,
         a2bus_if.data, a2bus_if.data};
    wire [3:0] selected_write_byte_enable_w =
        e1_text_write_pending_r ? e1_text_write_byte_enable_r :
        regfile_cell_we_w ? 4'b1111 :
        4'b0001 << selected_byte_addr_w[1:0];
    wire [20:0] queued_write_word_address_w =
        blitter_write_accept_w ? blitter_write_word_address_w :
        fill_accept_w ? fill_address_w : selected_word_addr_w;
    wire [31:0] queued_write_data_w =
        blitter_write_accept_w ? blitter_write_data_w :
        fill_accept_w ? fill_data_w : selected_write_data_w;
    wire [3:0] queued_write_byte_enable_w =
        blitter_write_accept_w ? blitter_write_byte_enable_w :
        fill_accept_w ? 4'b1111 : selected_write_byte_enable_w;

    indexed_framebuffer_blitter #(
        .PAGE0_WORD_BASE(PAGE0_WORD_BASE),
        .PAGE1_WORD_BASE(PAGE1_WORD_BASE)
    ) indexed_framebuffer_blitter (
        .clk_i(clk),
        .reset_n_i(rst_n),
        .system_reset_n_i(a2bus_if.system_reset_n),
        .command_enable_i(
            mode_enable_o && indexed_format_control_w &&
            blitter_command_mode_r
        ),
        .packet_reset_i(blitter_packet_reset_w),
        .packet_write_i(blitter_packet_write_w),
        .packet_data_i(a2bus_if.data),
        .command_write_i(blitter_command_write_w),
        .command_data_i(a2bus_if.data),
        .error_clear_i(blitter_error_clear_w),
        .write_request_o(blitter_write_request_w),
        .write_word_address_o(blitter_write_word_address_w),
        .write_data_o(blitter_write_data_w),
        .write_byte_enable_o(blitter_write_byte_enable_w),
        .write_accept_i(blitter_write_accept_w),
        .read_request_o(blitter_read_request_w),
        .read_word_address_o(blitter_read_word_address_w),
        .read_accept_i(blitter_read_accept_w),
        .read_ready_i(fb_read_port.ready),
        .read_data_i(fb_read_port.q),
        .busy_o(blitter_busy_w),
        .error_o(blitter_error_w),
        .read_inflight_o(blitter_read_inflight_w),
        .packet_index_o(blitter_packet_index_w)
    );

    assign fb_write_port.addr = wq_addr_r[wq_read_pointer_r];
    assign fb_write_port.data = wq_data_r[wq_read_pointer_r];
    assign fb_write_port.byte_en = wq_byte_en_r[wq_read_pointer_r];
    assign fb_write_port.wr = write_active_r;
    assign fb_write_port.rd = 1'b0;
    assign fb_write_port.burst = 1'b0;
    assign fb_write_port.burst8 = 1'b0;
    assign write_drops_o = write_drops_r;

    // Palette writes cross to the pixel clock as a toggle. Apple bus writes
    // are far slower than the 74.25 MHz destination clock, so the payload is
    // stable throughout synchronization.
    logic [7:0] palette_write_index_r;
    logic [11:0] palette_write_data_r;
    logic palette_write_toggle_r;

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            control_r <= 8'h48;
            pixel_pointer_r <= 18'd0;
            pixel_data_r <= 8'd0;
            aperture_bank_r <= 6'd0;
            aperture_enable_r <= 1'b0;
            blitter_command_mode_r <= 1'b0;
            overlay_control_r <= {2'b00, MODE_RESERVED};
            palette_write_index_r <= 8'd0;
            palette_write_data_r <= 12'd0;
            palette_write_toggle_r <= 1'b0;
            wq_write_pointer_r <= '0;
            wq_read_pointer_r <= '0;
            wq_count_r <= '0;
            write_active_r <= 1'b0;
            write_drops_r <= 8'd0;
        end else if (!a2bus_if.system_reset_n) begin
            // Apple Reset must always release the HDMI display back to the
            // normal Apple video path, even when USB keeps the FPGA powered.
            // Discard queued upload data, but do not abandon an accepted
            // write: ownership cannot move until its ready response arrives.
            control_r <= 8'h48;
            pixel_pointer_r <= 18'd0;
            pixel_data_r <= 8'd0;
            aperture_bank_r <= 6'd0;
            aperture_enable_r <= 1'b0;
            blitter_command_mode_r <= 1'b0;
            overlay_control_r <= {2'b00, MODE_RESERVED};
            if (write_active_r && !fb_write_port.ready) begin
                wq_write_pointer_r <= wq_read_pointer_r + 1'b1;
                wq_count_r <= (WQ_PTR_BITS+1)'(1);
                write_active_r <= 1'b1;
            end else begin
                wq_write_pointer_r <= '0;
                wq_read_pointer_r <= '0;
                wq_count_r <= '0;
                write_active_r <= 1'b0;
            end
            write_drops_r <= 8'd0;
        end else begin
            if (register_write_w) begin
                case (a2bus_if.addr)
                    CONTROL_ADDR: begin
                        control_r <= control_write_valid_w ?
                            a2bus_if.data : 8'h48;
                        if (main_format_is_text(a2bus_if.data[2:0]))
                            blitter_command_mode_r <= 1'b0;
                    end
                    PIXEL_DATA_ADDR: begin
                        pixel_data_r <= a2bus_if.data;
                        if (!blitter_command_mode_r && control_r[3] &&
                            (pixel_pointer_r <
                             mode_last_byte(control_r[2:0])))
                            pixel_pointer_r <= pixel_pointer_r + 18'd1;
                    end
                    POINTER_LO_ADDR:
                        pixel_pointer_r[7:0] <= a2bus_if.data;
                    POINTER_MID_ADDR:
                        pixel_pointer_r[15:8] <= a2bus_if.data;
                    POINTER_HI_ADDR: begin
                        if (text_format_control_w) begin
                            aperture_bank_r <= a2bus_if.data[7:2];
                            aperture_enable_r <= a2bus_if.data[1];
                            pixel_pointer_r[17] <= 1'b0;
                            pixel_pointer_r[16] <= a2bus_if.data[0];
                        end else begin
                            aperture_bank_r <= 6'd0;
                            aperture_enable_r <= 1'b0;
                            if (overlay_control_write_w) begin
                                overlay_control_r <= {
                                    a2bus_if.data[5:4],
                                    a2bus_if.data[2:0]
                                };
                                blitter_command_mode_r <= 1'b0;
                            end else if (a2bus_if.data[7]) begin
                                blitter_command_mode_r <= 1'b1;
                            end else begin
                                blitter_command_mode_r <= 1'b0;
                                pixel_pointer_r[17:16] <=
                                    a2bus_if.data[1:0];
                            end
                        end
                    end
                    STATUS_ADDR: begin
                        if (a2bus_if.data[0])
                            write_drops_r <= 8'd0;
                    end
                    default: begin
                    end
                endcase
            end

            if (regfile_palette_we_w) begin
                palette_write_index_r <= regfile_palette_index_w;
                palette_write_data_r <= regfile_palette_rgb_w;
                palette_write_toggle_r <= ~palette_write_toggle_r;
            end

            if (wq_push_w) begin
                wq_addr_r[wq_write_pointer_r] <=
                    queued_write_word_address_w;
                wq_data_r[wq_write_pointer_r] <= queued_write_data_w;
                wq_byte_en_r[wq_write_pointer_r] <=
                    queued_write_byte_enable_w;
                wq_write_pointer_r <= wq_write_pointer_r + 1'b1;
            end else if (framebuffer_write_request_w && !wq_room_w) begin
                // Keep the sticky error observable even if a runaway upload
                // loses an exact multiple of 256 bytes before software polls.
                if (write_drops_r != 8'hFF)
                    write_drops_r <= write_drops_r + 8'd1;
            end

            // An out-of-grid single-cell write is never queued, so it must be
            // counted even when the blitter pushes in the same clock.
            if (regfile_cell_drop_w && (write_drops_r != 8'hFF))
                write_drops_r <= write_drops_r + 8'd1;

            if (wq_pop_w) begin
                write_active_r <= 1'b0;
                wq_read_pointer_r <= wq_read_pointer_r + 1'b1;
            end else if (port_enable_i && !write_active_r &&
                         (wq_count_r != 0)) begin
                write_active_r <= 1'b1;
            end

            wq_count_r <= wq_count_r + (WQ_PTR_BITS+1)'(wq_push_w) -
                (WQ_PTR_BITS+1)'(wq_pop_w);
        end
    end

    wire [7:0] status_w;

    always_comb begin
        case (a2bus_if.addr)
            CONTROL_ADDR: data_o = control_r;
            PIXEL_DATA_ADDR: data_o = pixel_data_r;
            POINTER_LO_ADDR: data_o = pixel_pointer_r[7:0];
            POINTER_MID_ADDR: data_o = pixel_pointer_r[15:8];
            POINTER_HI_ADDR: data_o = text_format_control_w ?
                {aperture_bank_r, aperture_enable_r,
                 pixel_pointer_r[16]} :
                (blitter_command_mode_r ?
                 {1'b1, blitter_busy_w, blitter_error_w, 1'b0,
                  blitter_packet_index_w} :
                 {6'd0, pixel_pointer_r[17:16]});
            REG_INDEX_LO_ADDR,
            REG_INDEX_HI_ADDR,
            REG_DATA_ADDR: data_o = regfile_data_w;
            STATUS_ADDR: data_o = status_w;
            default: data_o = 8'd0;
        endcase
    end

    // ---------------------------------------------------------------------
    // HDMI raster CDC and line fetcher (54 MHz)
    // ---------------------------------------------------------------------

    function automatic [9:0] bin_to_gray(input [9:0] value);
        return (value >> 1) ^ value;
    endfunction

    function automatic [9:0] gray_to_bin(input [9:0] value);
        logic [9:0] result;
        result[9] = value[9];
        for (integer i = 8; i >= 0; i = i - 1)
            result[i] = result[i+1] ^ value[i];
        return result;
    endfunction

    logic [9:0] cy_gray_pixel_r;
    logic [9:0] cy_gray_sync1_r;
    logic [9:0] cy_gray_sync2_r;
    logic [9:0] cy_candidate_r;
    logic [9:0] cy_logic_r;
    wire [9:0] cy_decoded_w = gray_to_bin(cy_gray_sync2_r);

    always_ff @(posedge clk_pixel)
        cy_gray_pixel_r <= bin_to_gray(hdmi_cy);

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            cy_gray_sync1_r <= 10'd0;
            cy_gray_sync2_r <= 10'd0;
            cy_candidate_r <= 10'd0;
            cy_logic_r <= 10'd0;
        end else begin
            cy_gray_sync1_r <= cy_gray_pixel_r;
            cy_gray_sync2_r <= cy_gray_sync1_r;
            // Ordinary Gray transitions change one bit. The 749->0 frame
            // wrap does not, so require two identical decoded samples before
            // publishing y into the fetch domain.
            if (cy_decoded_w == cy_candidate_r)
                cy_logic_r <= cy_decoded_w;
            else
                cy_candidate_r <= cy_decoded_w;
        end
    end

    // Two line banks, rounded up to 256 words each. Indexed rows use 160 words
    // and enhanced-text rows use 40, 80, 120, or 240 words.
    logic [31:0] line_buffer [0:511]
        /* synthesis syn_ramstyle="block_ram" */;
    logic [31:0] overlay_line_buffer [0:511]
        /* synthesis syn_ramstyle="block_ram" */;

    localparam logic [2:0] FETCH_IDLE  = 3'd0;
    localparam logic [2:0] FETCH_PREP  = 3'd1;
    localparam logic [2:0] FETCH_ISSUE = 3'd2;
    localparam logic [2:0] FETCH_WAIT  = 3'd3;
    localparam logic [2:0] FETCH_GAP   = 3'd4;
    localparam logic [2:0] FETCH_MAP   = 3'd5;
    localparam logic [2:0] FETCH_ROW   = 3'd6;

    logic [2:0] fetch_state_r;
    logic [8:0] fetch_line_r;
    // Hardware scroll: the origin commits at VBL with page flips, and each
    // fetched text row is mapped onto the memory ring in FETCH_MAP and
    // through the row map in FETCH_ROW.
    logic [7:0] scroll_origin_active_r;
    logic [8:0] fetch_memory_row_r;
    logic fetch_bank_r;
    logic [7:0] fetch_word_r;
    logic [20:0] fetch_addr_r;
    logic [8:0] completed_even_r;
    logic [8:0] completed_odd_r;
    logic completed_even_generation_r;
    logic completed_odd_generation_r;
    logic [8:0] last_started_line_r;
    logic [4:0] display_config_active_r;
    logic display_config_toggle_r;
    logic [3:0] overlay_display_config_active_r;
    logic overlay_config_toggle_r;

    logic [2:0] overlay_fetch_state_r;
    logic [8:0] overlay_fetch_line_r;
    logic overlay_fetch_bank_r;
    logic [7:0] overlay_fetch_word_r;
    logic [20:0] overlay_fetch_addr_r;
    logic [8:0] overlay_completed_even_r;
    logic [8:0] overlay_completed_odd_r;
    logic overlay_completed_even_generation_r;
    logic overlay_completed_odd_generation_r;
    logic overlay_completed_even_valid_r;
    logic overlay_completed_odd_valid_r;
    logic [8:0] overlay_last_started_line_r;

    wire [4:0] requested_display_config_w = {
        control_r[6], control_r[5], control_r[2:0]
    };
    wire display_config_pending_w =
        requested_display_config_w != display_config_active_r;
    // A new scroll origin waits for VBL without stalling the line fetcher:
    // the rest of the frame keeps drawing with the old origin. Only during
    // VBL are new fetches held so the commit can find the fetcher idle.
    wire origin_pending_w = scroll_origin_w != scroll_origin_active_r;
    wire display_test_active_w = display_config_active_r[4];
    wire display_page_active_w = display_config_active_r[3];
    wire [2:0] display_format_active_w =
        display_config_active_r[2:0];
    wire display_text_active_w =
        main_format_is_text(display_format_active_w);
    wire [7:0] fetch_ring_row_w;
    enhanced_text_ring_row fetch_ring (
        .mode_i(display_format_active_w),
        .row_i(fetch_line_r[7:0]),
        .origin_i(scroll_origin_active_r),
        .rows_o(),
        .columns_o(),
        .ring_row_o(fetch_ring_row_w)
    );
    wire [3:0] requested_overlay_display_config_w = {
        overlay_control_r[4], overlay_control_r[2:0]
    };
    wire overlay_config_pending_w =
        requested_overlay_display_config_w !=
        overlay_display_config_active_r;
    wire overlay_display_page_active_w =
        overlay_display_config_active_r[3];
    wire [2:0] overlay_display_format_active_w =
        overlay_display_config_active_r[2:0];
    wire overlay_display_enable_w =
        format_is_text(overlay_display_format_active_w) &&
        !display_text_active_w && !display_test_active_w &&
        (display_format_active_w != MODE_RESERVED);

    wire text_scan_active_w;
    wire [7:0] text_scan_row_w;
    enhanced_text_map text_scan_map (
        .mode_i(display_format_active_w),
        .x_i(11'd640),
        .y_i(cy_logic_r),
        .active_o(text_scan_active_w),
        .cell_column_o(),
        .cell_row_o(text_scan_row_w),
        .glyph_x_o(),
        .glyph_y_o()
    );

    wire overlay_scan_active_w;
    wire [7:0] overlay_scan_row_w;
    enhanced_text_map #(.TALL_CELLS(1'b0)) overlay_scan_map (
        .mode_i(overlay_display_format_active_w),
        .x_i(11'd640),
        .y_i(cy_logic_r),
        .active_o(overlay_scan_active_w),
        .cell_column_o(),
        .cell_row_o(overlay_scan_row_w),
        .glyph_x_o(),
        .glyph_y_o()
    );

    wire hdmi_vblank_logic_w = cy_logic_r >= 10'd720;

    // The cursor crosses to the pixel clock once per frame: the shadow is
    // loaded at the start of vertical blank and then held for a whole frame,
    // so the pixel side can capture it any time after the toggle arrives.
    logic hdmi_vblank_logic_d_r;
    logic [18:0] cursor_shadow_r;   // {ctl, row, column}
    logic cursor_toggle_r;
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            hdmi_vblank_logic_d_r <= 1'b0;
            cursor_shadow_r <= 19'd0;
            cursor_toggle_r <= 1'b0;
        end else begin
            hdmi_vblank_logic_d_r <= hdmi_vblank_logic_w;
            if (hdmi_vblank_logic_w && !hdmi_vblank_logic_d_r) begin
                cursor_shadow_r <= {cursor_ctl_w, cursor_row_w, cursor_col_w};
                cursor_toggle_r <= ~cursor_toggle_r;
            end
        end
    end
    assign status_w = {
        (wq_count_r == WQ_DEPTH),
        write_active_r,
        blitter_busy_w,
        blitter_error_w,
        blitter_command_mode_r,
        hdmi_vblank_logic_w,
        (write_drops_r != 0),
        (wq_count_r != 0) || fill_active_w
    };
    // The line being shown, registered: mapping y to a line and deciding what
    // to fetch for it do not fit in one clock together.  It changes once per
    // HDMI row.  The config toggles are kept beside it, and no fetch starts in
    // the clock where the line still belongs to the previous format.
    logic scan_active_logic_r;
    logic [8:0] scan_line_logic_r;
    logic scan_config_r;
    logic overlay_scan_active_r;
    logic [7:0] overlay_scan_row_r;
    logic overlay_scan_config_r;
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            scan_active_logic_r <= 1'b0;
            scan_line_logic_r <= 9'd0;
            scan_config_r <= 1'b0;
            overlay_scan_active_r <= 1'b0;
            overlay_scan_row_r <= 8'd0;
            overlay_scan_config_r <= 1'b0;
        end else begin
            scan_active_logic_r <= display_text_active_w ?
                text_scan_active_w : (cy_logic_r < 10'd720);
            scan_line_logic_r <= display_text_active_w ?
                {1'b0, text_scan_row_w} : cy_logic_r[9:1];
            scan_config_r <= display_config_toggle_r;
            overlay_scan_active_r <= overlay_scan_active_w;
            overlay_scan_row_r <= overlay_scan_row_w;
            overlay_scan_config_r <= overlay_config_toggle_r;
        end
    end
    wire scan_stale_w = scan_config_r != display_config_toggle_r;
    wire overlay_scan_stale_w =
        overlay_scan_config_r != overlay_config_toggle_r;
    wire [8:0] completed_current_w = scan_line_logic_r[0] ?
        completed_odd_r : completed_even_r;
    wire completed_generation_current_w = scan_line_logic_r[0] ?
        completed_odd_generation_r : completed_even_generation_r;
    wire current_line_missing_w = scan_active_logic_r &&
        ((completed_current_w != scan_line_logic_r) ||
         (completed_generation_current_w != display_config_toggle_r));
    wire [8:0] next_scan_line_w = scan_line_logic_r + 9'd1;
    wire next_line_needed_w = scan_active_logic_r &&
        !current_line_missing_w &&
        (next_scan_line_w < mode_row_count(display_format_active_w)) &&
        (last_started_line_r != next_scan_line_w);
    wire blank_line0_needed_w = !scan_active_logic_r &&
        ((completed_even_r != 9'd0) ||
         (completed_even_generation_r != display_config_toggle_r)) &&
        (last_started_line_r != 9'd0);
    wire [8:0] requested_line_w = blank_line0_needed_w ? 9'd0 :
        current_line_missing_w ? scan_line_logic_r : next_scan_line_w;
    wire [20:0] selected_display_base_w = display_page_active_w ?
        PAGE1_WORD_BASE : PAGE0_WORD_BASE;
    wire [7:0] active_words_per_row_w =
        mode_words_per_row(display_format_active_w);

    wire [8:0] overlay_scan_line_logic_w = {
        1'b0, overlay_scan_row_r
    };
    wire [8:0] overlay_completed_current_w =
        overlay_scan_line_logic_w[0] ?
        overlay_completed_odd_r : overlay_completed_even_r;
    wire overlay_completed_generation_current_w =
        overlay_scan_line_logic_w[0] ?
        overlay_completed_odd_generation_r :
        overlay_completed_even_generation_r;
    wire overlay_completed_valid_current_w =
        overlay_scan_line_logic_w[0] ?
        overlay_completed_odd_valid_r :
        overlay_completed_even_valid_r;
    wire overlay_current_line_missing_w =
        overlay_display_enable_w && overlay_scan_active_r &&
        (!overlay_completed_valid_current_w ||
         (overlay_completed_current_w != overlay_scan_line_logic_w) ||
         (overlay_completed_generation_current_w !=
          overlay_config_toggle_r));
    wire [8:0] overlay_next_scan_line_w =
        overlay_scan_line_logic_w + 9'd1;
    wire [8:0] overlay_completed_next_w =
        overlay_next_scan_line_w[0] ?
        overlay_completed_odd_r : overlay_completed_even_r;
    wire overlay_completed_generation_next_w =
        overlay_next_scan_line_w[0] ?
        overlay_completed_odd_generation_r :
        overlay_completed_even_generation_r;
    wire overlay_completed_valid_next_w =
        overlay_next_scan_line_w[0] ?
        overlay_completed_odd_valid_r :
        overlay_completed_even_valid_r;
    wire overlay_next_line_needed_w =
        overlay_display_enable_w && overlay_scan_active_r &&
        (overlay_next_scan_line_w <
         mode_row_count(overlay_display_format_active_w)) &&
        (!overlay_completed_valid_next_w ||
         (overlay_completed_next_w != overlay_next_scan_line_w) ||
         (overlay_completed_generation_next_w !=
          overlay_config_toggle_r));
    wire overlay_blank_line0_needed_w =
        overlay_display_enable_w && !overlay_scan_active_r &&
        (!overlay_completed_even_valid_r ||
         (overlay_completed_even_r != 9'd0) ||
         (overlay_completed_even_generation_r !=
          overlay_config_toggle_r));
    // Row zero is safe during VBL; during active video only touch the
    // opposite-parity next row. A missed current row remains transparent.
    wire [8:0] overlay_requested_line_w =
        overlay_blank_line0_needed_w ? 9'd0 :
        overlay_next_scan_line_w;
    wire [20:0] selected_overlay_display_base_w =
        overlay_display_page_active_w ?
        OVERLAY_PAGE1_WORD_BASE : OVERLAY_PAGE0_WORD_BASE;
    wire [7:0] overlay_active_words_per_row_w =
        mode_words_per_row(overlay_display_format_active_w);
    wire overlay_read_inflight_w =
        overlay_fetch_state_r == FETCH_WAIT;
    // Finish all cells of a prefetched overlay row before yielding back to
    // indexed scanout. Yielding after each word can miss the row deadline and
    // must never trigger a catch-up write into the bank currently displayed.
    wire overlay_fetch_busy_w =
        overlay_fetch_state_r != FETCH_IDLE;
    wire overlay_fetch_allowed_w =
        a2bus_if.system_reset_n && port_enable_i && mode_enable_o &&
        overlay_display_enable_w;

    wire fetch_start_w = port_enable_i && mode_enable_o &&
        !display_test_active_w &&
        (fetch_state_r == FETCH_IDLE) &&
        !blitter_read_inflight_w &&
        !overlay_fetch_busy_w &&
        !display_config_pending_w && !scan_stale_w &&
        !(origin_pending_w && hdmi_vblank_logic_w) &&
        (blank_line0_needed_w || current_line_missing_w ||
         next_line_needed_w);
    wire fetch_issue_w = port_enable_i &&
        (fetch_state_r == FETCH_ISSUE) && fb_read_port.available;
    wire overlay_fetch_start_w = overlay_fetch_allowed_w &&
        (overlay_fetch_state_r == FETCH_IDLE) &&
        (fetch_state_r == FETCH_IDLE) && !fetch_start_w &&
        !blitter_read_inflight_w &&
        !overlay_config_pending_w && !overlay_scan_stale_w &&
        (overlay_blank_line0_needed_w ||
         overlay_next_line_needed_w);
    wire overlay_read_accept_w = overlay_fetch_allowed_w &&
        (overlay_fetch_state_r == FETCH_ISSUE) &&
        (fetch_state_r == FETCH_IDLE) && !fetch_start_w &&
        !blitter_read_inflight_w && fb_read_port.available;
    assign blitter_read_accept_w = a2bus_if.system_reset_n &&
        port_enable_i && blitter_read_request_w &&
        (fetch_state_r == FETCH_IDLE) && !fetch_start_w &&
        (overlay_fetch_state_r == FETCH_IDLE) &&
        !overlay_fetch_start_w &&
        fb_read_port.available;

    assign fb_read_port.addr =
        (blitter_read_accept_w || blitter_read_inflight_w) ?
        blitter_read_word_address_w :
        (overlay_read_accept_w || overlay_read_inflight_w) ?
        overlay_fetch_addr_r : fetch_addr_r;
    assign fb_read_port.data = 32'd0;
    assign fb_read_port.byte_en = 4'b1111;
    assign fb_read_port.wr = 1'b0;
    assign fb_read_port.rd = fetch_issue_w || overlay_read_accept_w ||
        blitter_read_accept_w;
    assign fb_read_port.burst = 1'b0;
    // The line fetch reads 8 words at a time; overlay and blitter reads
    // stay single words.
    assign fb_read_port.burst8 = fetch_issue_w;
    assign ports_idle_o = (fetch_state_r != FETCH_WAIT) &&
        !fetch_issue_w && (overlay_fetch_state_r == FETCH_IDLE) &&
        !overlay_read_inflight_w &&
        !overlay_read_accept_w && !write_active_r && (wq_count_r == 0) &&
        !blitter_busy_w && !blitter_read_accept_w;

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            fetch_state_r <= FETCH_IDLE;
            fetch_line_r <= 9'd0;
            fetch_bank_r <= 1'b0;
            fetch_word_r <= 8'd0;
            fetch_addr_r <= 21'd0;
            completed_even_r <= 9'h1FF;
            completed_odd_r <= 9'h1FF;
            completed_even_generation_r <= 1'b0;
            completed_odd_generation_r <= 1'b0;
            last_started_line_r <= 9'h1FF;
            // Start on the built-in pattern so first enable never exposes an
            // uninitialized SDRAM row before the first VBL configuration.
            display_config_active_r <= {
                1'b1, 1'b0, MODE_INDEXED
            };
            scroll_origin_active_r <= 8'd0;
            fetch_memory_row_r <= 9'd0;
            display_config_toggle_r <= 1'b0;
            overlay_fetch_state_r <= FETCH_IDLE;
            overlay_fetch_line_r <= 9'd0;
            overlay_fetch_bank_r <= 1'b0;
            overlay_fetch_word_r <= 8'd0;
            overlay_fetch_addr_r <= 21'd0;
            overlay_completed_even_r <= 9'h1FF;
            overlay_completed_odd_r <= 9'h1FF;
            overlay_completed_even_generation_r <= 1'b0;
            overlay_completed_odd_generation_r <= 1'b0;
            overlay_completed_even_valid_r <= 1'b0;
            overlay_completed_odd_valid_r <= 1'b0;
            overlay_last_started_line_r <= 9'h1FF;
            overlay_display_config_active_r <= {
                1'b0, MODE_RESERVED
            };
            overlay_config_toggle_r <= 1'b0;
        end else begin
            if (hdmi_vblank_logic_w &&
                (display_config_pending_w || origin_pending_w) &&
                (fetch_state_r == FETCH_IDLE)) begin
                display_config_active_r <= requested_display_config_w;
                scroll_origin_active_r <= scroll_origin_w;
                display_config_toggle_r <= ~display_config_toggle_r;
                completed_even_r <= 9'h1FF;
                completed_odd_r <= 9'h1FF;
                last_started_line_r <= 9'h1FF;
            end

            if (hdmi_vblank_logic_w && overlay_config_pending_w &&
                (overlay_fetch_state_r == FETCH_IDLE)) begin
                overlay_display_config_active_r <=
                    requested_overlay_display_config_w;
                overlay_config_toggle_r <= ~overlay_config_toggle_r;
                overlay_completed_even_r <= 9'h1FF;
                overlay_completed_odd_r <= 9'h1FF;
                overlay_completed_even_valid_r <= 1'b0;
                overlay_completed_odd_valid_r <= 1'b0;
                overlay_last_started_line_r <= 9'h1FF;
            end

            if (!mode_enable_o && (fetch_state_r == FETCH_IDLE)) begin
                completed_even_r <= 9'h1FF;
                completed_odd_r <= 9'h1FF;
                last_started_line_r <= 9'h1FF;
            end

            if ((!mode_enable_o || !overlay_display_enable_w) &&
                (overlay_fetch_state_r == FETCH_IDLE)) begin
                overlay_completed_even_r <= 9'h1FF;
                overlay_completed_odd_r <= 9'h1FF;
                overlay_completed_even_valid_r <= 1'b0;
                overlay_completed_odd_valid_r <= 1'b0;
                overlay_last_started_line_r <= 9'h1FF;
            end

            case (fetch_state_r)
                FETCH_IDLE: begin
                    if (fetch_start_w) begin
                        fetch_line_r <= requested_line_w;
                        fetch_bank_r <= requested_line_w[0];
                        fetch_word_r <= 8'd0;
                        last_started_line_r <= requested_line_w;
                        fetch_state_r <= FETCH_MAP;
                    end
                end
                FETCH_MAP: begin
                    fetch_memory_row_r <= display_text_active_w ?
                        {1'b0, fetch_ring_row_w} : fetch_line_r;
                    fetch_state_r <= FETCH_ROW;
                end
                FETCH_ROW: begin
                    // A text row through the row map (register file $0400).
                    if (display_text_active_w)
                        fetch_memory_row_r <= {1'b0,
                            map_row(row_map_w, fetch_memory_row_r[7:0])};
                    fetch_state_r <= FETCH_PREP;
                end
                FETCH_PREP: begin
                    if (port_enable_i) begin
                        fetch_addr_r <= selected_display_base_w +
                            row_word_offset(
                                display_format_active_w, fetch_memory_row_r
                            );
`ifndef SYNTHESIS
                        if (((selected_display_base_w +
                              row_word_offset(display_format_active_w,
                                              fetch_memory_row_r)) & 21'd7) != 0)
                            $error("line fetch at word %h, not a multiple of 8",
                                   selected_display_base_w +
                                   row_word_offset(display_format_active_w,
                                                   fetch_memory_row_r));
`endif
                        fetch_state_r <= FETCH_ISSUE;
                    end else begin
                        fetch_state_r <= FETCH_IDLE;
                    end
                end
                FETCH_ISSUE: begin
                    if (!port_enable_i)
                        fetch_state_r <= FETCH_IDLE;
                    else if (fb_read_port.available)
                        fetch_state_r <= FETCH_WAIT;
                end
                FETCH_WAIT: begin
                    // An 8-word read: its beats arrive on consecutive
                    // cycles and all eight are taken, even when the port is
                    // switched off part way, so none is left for a later
                    // read.  Rows are whole multiples of 8 words.
                    if (fb_read_port.ready) begin
                        line_buffer[{fetch_bank_r, fetch_word_r}] <=
                            fb_read_port.q;
                        if (fetch_word_r[2:0] != 3'd7) begin
                            fetch_word_r <= fetch_word_r + 8'd1;
                            fetch_addr_r <= fetch_addr_r + 21'd1;
                        end else if (!port_enable_i) begin
                            completed_even_r <= 9'h1FF;
                            completed_odd_r <= 9'h1FF;
                            last_started_line_r <= 9'h1FF;
                            fetch_state_r <= FETCH_IDLE;
                        end else if (fetch_word_r ==
                                     active_words_per_row_w - 8'd1) begin
                            if (fetch_line_r[0]) begin
                                completed_odd_r <= fetch_line_r;
                                completed_odd_generation_r <=
                                    display_config_toggle_r;
                            end else begin
                                completed_even_r <= fetch_line_r;
                                completed_even_generation_r <=
                                    display_config_toggle_r;
                            end
                            fetch_state_r <= FETCH_IDLE;
                        end else begin
                            fetch_word_r <= fetch_word_r + 8'd1;
                            fetch_addr_r <= fetch_addr_r + 21'd1;
                            fetch_state_r <= FETCH_GAP;
                        end
                    end
                end
                FETCH_GAP: begin
                    if (port_enable_i)
                        fetch_state_r <= FETCH_ISSUE;
                    else
                        fetch_state_r <= FETCH_IDLE;
                end
                default:
                    fetch_state_r <= FETCH_IDLE;
            endcase

            case (overlay_fetch_state_r)
                FETCH_IDLE: begin
                    if (overlay_fetch_start_w) begin
                        overlay_fetch_line_r <= overlay_requested_line_w;
                        overlay_fetch_bank_r <=
                            overlay_requested_line_w[0];
                        overlay_fetch_word_r <= 8'd0;
                        overlay_last_started_line_r <=
                            overlay_requested_line_w;
                        if (overlay_requested_line_w[0])
                            overlay_completed_odd_valid_r <= 1'b0;
                        else
                            overlay_completed_even_valid_r <= 1'b0;
                        overlay_fetch_state_r <= FETCH_PREP;
                    end
                end
                FETCH_PREP: begin
                    if (overlay_fetch_allowed_w) begin
                        overlay_fetch_addr_r <=
                            selected_overlay_display_base_w +
                            row_word_offset(
                                overlay_display_format_active_w,
                                overlay_fetch_line_r
                            );
                        overlay_fetch_state_r <= FETCH_ISSUE;
                    end else begin
                        overlay_fetch_state_r <= FETCH_IDLE;
                    end
                end
                FETCH_ISSUE: begin
                    if (!overlay_fetch_allowed_w)
                        overlay_fetch_state_r <= FETCH_IDLE;
                    else if (overlay_read_accept_w)
                        overlay_fetch_state_r <= FETCH_WAIT;
                end
                FETCH_WAIT: begin
                    if (fb_read_port.ready) begin
                        overlay_line_buffer[{
                            overlay_fetch_bank_r,
                            overlay_fetch_word_r
                        }] <= fb_read_port.q;
                        if (!overlay_fetch_allowed_w) begin
                            overlay_completed_even_r <= 9'h1FF;
                            overlay_completed_odd_r <= 9'h1FF;
                            overlay_completed_even_valid_r <= 1'b0;
                            overlay_completed_odd_valid_r <= 1'b0;
                            overlay_last_started_line_r <= 9'h1FF;
                            overlay_fetch_state_r <= FETCH_IDLE;
                        end else if (
                            overlay_fetch_word_r ==
                            overlay_active_words_per_row_w - 8'd1
                        ) begin
                            if (overlay_fetch_line_r[0]) begin
                                overlay_completed_odd_r <=
                                    overlay_fetch_line_r;
                                overlay_completed_odd_generation_r <=
                                    overlay_config_toggle_r;
                                overlay_completed_odd_valid_r <= 1'b1;
                            end else begin
                                overlay_completed_even_r <=
                                    overlay_fetch_line_r;
                                overlay_completed_even_generation_r <=
                                    overlay_config_toggle_r;
                                overlay_completed_even_valid_r <= 1'b1;
                            end
                            overlay_fetch_state_r <= FETCH_IDLE;
                        end else begin
                            overlay_fetch_word_r <=
                                overlay_fetch_word_r + 8'd1;
                            overlay_fetch_addr_r <=
                                overlay_fetch_addr_r + 21'd1;
                            overlay_fetch_state_r <= FETCH_GAP;
                        end
                    end
                end
                FETCH_GAP: begin
                    if (overlay_fetch_allowed_w)
                        overlay_fetch_state_r <= FETCH_ISSUE;
                    else
                        overlay_fetch_state_r <= FETCH_IDLE;
                end
                default:
                    overlay_fetch_state_r <= FETCH_IDLE;
            endcase
        end
    end

    // ---------------------------------------------------------------------
    // 74.25 MHz pixel pipeline and RGB444 palette
    // ---------------------------------------------------------------------

    function automatic [11:0] initial_palette(input [7:0] index);
        // 3:3:2 RGB cube expanded to four bits per component.
        return {
            index[7:5], index[7],
            index[4:2], index[4],
            index[1:0], index[1:0]
        };
    endfunction

    logic [11:0] palette [0:255]
        /* synthesis syn_ramstyle="block_ram" */;

    logic [7:0] palette_init_index_r;
    logic palette_init_active_r;
    logic palette_toggle_sync1_r;
    logic palette_toggle_sync2_r;
    logic palette_toggle_seen_r;

    logic mode_pixel_sync1_r;
    logic mode_pixel_sync2_r;
    logic config_toggle_sync1_r;
    logic config_toggle_sync2_r;
    logic config_toggle_seen_r;
    logic cursor_toggle_sync1_r;
    logic cursor_toggle_sync2_r;
    logic cursor_toggle_seen_r;
    logic [18:0] cursor_pixel_r;
    logic [5:0] frame_count_pixel_r;
    wire [7:0] cursor_col_pixel_w = cursor_pixel_r[7:0];
    wire [7:0] cursor_row_pixel_w = cursor_pixel_r[15:8];
    wire cursor_enable_pixel_w = cursor_pixel_r[16];
    wire cursor_blink_pixel_w = cursor_pixel_r[17];
    wire cursor_underline_pixel_w = cursor_pixel_r[18];
    logic [4:0] display_config_pixel_r;
    logic display_generation_pixel_r;
    logic overlay_config_sync1_r;
    logic overlay_config_sync2_r;
    logic overlay_config_seen_r;
    logic [3:0] overlay_display_config_pixel_r;
    logic overlay_generation_pixel_r;
    logic [8:0] completed_even_sync1_r;
    logic [8:0] completed_even_sync2_r;
    logic [8:0] completed_odd_sync1_r;
    logic [8:0] completed_odd_sync2_r;
    logic completed_even_generation_sync1_r;
    logic completed_even_generation_sync2_r;
    logic completed_odd_generation_sync1_r;
    logic completed_odd_generation_sync2_r;
    logic [8:0] overlay_completed_even_sync1_r;
    logic [8:0] overlay_completed_even_sync2_r;
    logic [8:0] overlay_completed_odd_sync1_r;
    logic [8:0] overlay_completed_odd_sync2_r;
    logic overlay_completed_even_generation_sync1_r;
    logic overlay_completed_even_generation_sync2_r;
    logic overlay_completed_odd_generation_sync1_r;
    logic overlay_completed_odd_generation_sync2_r;
    logic overlay_completed_even_valid_sync1_r;
    logic overlay_completed_even_valid_sync2_r;
    logic overlay_completed_odd_valid_sync1_r;
    logic overlay_completed_odd_valid_sync2_r;

    logic [8:0] line_address_s1_r;
    logic [8:0] overlay_line_address_s1_r;
    logic [1:0] byte_select_s1_r;
    logic [2:0] glyph_x_s1_r;
    logic [3:0] glyph_y_s1_r;
    logic tall_s1_r;
    logic cursor_here_s1_r;
    logic cursor_here_s2_r;
    logic [2:0] overlay_glyph_x_s1_r;
    logic [3:0] overlay_glyph_y_s1_r;
    logic [7:0] test_index_s1_r;
    logic text_s1_r;
    logic overlay_s1_r;
    logic test_s1_r;
    logic active_s1_r;
    logic ready_s1_r;

    logic [31:0] line_word_s2_r;
    logic [31:0] overlay_line_word_s2_r;
    logic [1:0] byte_select_s2_r;
    logic [2:0] glyph_x_s2_r;
    logic [3:0] glyph_y_s2_r;
    logic tall_s2_r;
    logic [2:0] overlay_glyph_x_s2_r;
    logic [3:0] overlay_glyph_y_s2_r;
    logic [7:0] test_index_s2_r;
    logic text_s2_r;
    logic overlay_s2_r;
    logic test_s2_r;
    logic active_s2_r;
    logic ready_s2_r;

    logic [7:0] foreground_s3_r;
    logic [7:0] background_s3_r;
    logic [7:0] glyph_flags_s3_r;
    logic [2:0] glyph_x_s3_r;
    logic [3:0] glyph_y_s3_r;
    logic tall_s3_r;
    logic cursor_here_s3_r;
    logic [7:0] passthrough_index_s3_r;
    logic text_s3_r;
    logic overlay_s3_r;
    logic active_s3_r;
    logic ready_s3_r;

    logic tall_s4_r;
    logic font16_hi_s4_r;
`ifdef GW_IDE
    wire [7:0] font_row_s4_w = !tall_s4_r ? ~text_font_data_w[7:0] :
        font16_hi_s4_r ? ~text_font16_hi_data_w[7:0] :
        ~text_font16_lo_data_w[7:0];
`else
    logic [7:0] font_row_s4_r;
    wire [7:0] font_row_s4_w = font_row_s4_r;
`endif
    logic [7:0] foreground_s4_r;
    logic [7:0] background_s4_r;
    logic [7:0] glyph_flags_s4_r;
    logic [2:0] glyph_x_s4_r;
    logic attr_bold_s4_r;
    logic attr_eighth_s4_r;
    logic attr_hide_s4_r;
    logic attr_cell_force_s4_r;
    logic attr_cursor_force_s4_r;
    logic [7:0] passthrough_index_s4_r;
    logic text_s4_r;
    logic overlay_s4_r;
    logic active_s4_r;
    logic ready_s4_r;

    logic [7:0] pixel_index_s5_r;
    logic active_s5_r;
    logic ready_s5_r;

    logic [11:0] palette_rgb_s6_r;
    logic active_s6_r;
    logic ready_s6_r;

    logic [10:0] pixel_x_p0_r;
    logic [9:0] pixel_y_p0_r;
    logic [10:0] lookahead_cx_r;
    logic [9:0] lookahead_cy_r;
    logic [2:0] lookahead_format_r;
    logic lookahead_test_r;
    logic source_active_p0_r;
    logic seven_pixel_cells_p0_r;
    logic tall_p0_r;
    logic [10:0] source_x_p0_r;
    logic [10:0] source_y_p0_r;
    logic overlay_source_active_p0_r;
    logic overlay_seven_pixel_cells_p0_r;
    logic [10:0] overlay_source_x_p0_r;
    logic [10:0] overlay_source_y_p0_r;
    logic text_p0_r;
    logic overlay_p0_r;
    logic test_p0_r;

    wire display_test_pixel_w = display_config_pixel_r[4];
    wire [2:0] display_format_pixel_w =
        display_config_pixel_r[2:0];
    wire display_text_pixel_w =
        main_format_is_text(display_format_pixel_w);
    wire [2:0] overlay_display_format_pixel_w =
        overlay_display_config_pixel_r[2:0];
    wire overlay_display_enable_pixel_w =
        format_is_text(overlay_display_format_pixel_w) &&
        !display_text_pixel_w && !display_test_pixel_w &&
        (display_format_pixel_w != MODE_RESERVED);

    // Nine downstream pixel registers follow the coordinate input in this
    // module (lookahead, p0 through r_o), then DebugOverlay and the top-level
    // HDMI input register add two more. A wrapped +11 total-raster lookahead
    // aligns x=0 as well as the rest of each line. Registering the wrap before
    // coordinate normalization keeps the 74.25 MHz path comfortably bounded.
    localparam logic [10:0] HDMI_H_TOTAL = 11'd1650;
    localparam logic [9:0] HDMI_V_TOTAL = 10'd750;
    localparam logic [10:0] HDMI_H_WRAP_AT = HDMI_H_TOTAL - 11'd11;
    wire lookahead_x_wrap_w = hdmi_cx >= HDMI_H_WRAP_AT;
    wire [10:0] lookahead_cx_w = lookahead_x_wrap_w ?
        hdmi_cx - HDMI_H_WRAP_AT : hdmi_cx + 11'd11;
    wire [9:0] lookahead_cy_w = lookahead_x_wrap_w ?
        ((hdmi_cy == HDMI_V_TOTAL - 10'd1) ?
         10'd0 : hdmi_cy + 10'd1) : hdmi_cy;

    wire text_source_active_w;
    wire text_seven_pixel_cells_w;
    wire text_tall_cells_w;
    wire [10:0] text_source_x_w;
    wire [10:0] text_source_y_w;
    enhanced_text_source_map text_pixel_source_map (
        .mode_i(lookahead_format_r),
        .x_i(lookahead_cx_r),
        .y_i(lookahead_cy_r),
        .active_o(text_source_active_w),
        .seven_pixel_cells_o(text_seven_pixel_cells_w),
        .tall_cells_o(text_tall_cells_w),
        .source_x_o(text_source_x_w),
        .source_y_o(text_source_y_w)
    );

    wire overlay_source_active_w;
    wire overlay_seven_pixel_cells_w;
    wire [10:0] overlay_source_x_w;
    wire [10:0] overlay_source_y_w;
    enhanced_text_source_map overlay_pixel_source_map (
        .mode_i(overlay_display_format_pixel_w),
        .x_i(lookahead_cx_r),
        .y_i(lookahead_cy_r),
        .active_o(overlay_source_active_w),
        .seven_pixel_cells_o(overlay_seven_pixel_cells_w),
        .tall_cells_o(),
        .source_x_o(overlay_source_x_w),
        .source_y_o(overlay_source_y_w)
    );

    wire text_pixel_active_w;
    wire [7:0] text_cell_column_w;
    wire [7:0] text_cell_row_w;
    wire [2:0] text_glyph_x_w;
    wire [3:0] text_glyph_y_w;
    enhanced_text_cell_map text_pixel_cell_map (
        .active_i(source_active_p0_r),
        .seven_pixel_cells_i(seven_pixel_cells_p0_r),
        .tall_cells_i(tall_p0_r),
        .source_x_i(source_x_p0_r),
        .source_y_i(source_y_p0_r),
        .active_o(text_pixel_active_w),
        .cell_column_o(text_cell_column_w),
        .cell_row_o(text_cell_row_w),
        .glyph_x_o(text_glyph_x_w),
        .glyph_y_o(text_glyph_y_w)
    );

    wire overlay_pixel_active_w;
    wire [7:0] overlay_cell_column_w;
    wire [7:0] overlay_cell_row_w;
    wire [2:0] overlay_glyph_x_w;
    wire [3:0] overlay_glyph_y_w;
    enhanced_text_cell_map overlay_pixel_cell_map (
        .active_i(overlay_source_active_p0_r),
        .seven_pixel_cells_i(overlay_seven_pixel_cells_p0_r),
        .tall_cells_i(1'b0),
        .source_x_i(overlay_source_x_p0_r),
        .source_y_i(overlay_source_y_p0_r),
        .active_o(overlay_pixel_active_w),
        .cell_column_o(overlay_cell_column_w),
        .cell_row_o(overlay_cell_row_w),
        .glyph_x_o(overlay_glyph_x_w),
        .glyph_y_o(overlay_glyph_y_w)
    );

    wire [8:0] source_y_pixel_w = pixel_y_p0_r[9:1];
    wire [8:0] scan_line_pixel_w = text_p0_r ?
        {1'b0, text_cell_row_w} : source_y_pixel_w;
    wire [8:0] completed_pixel_w = scan_line_pixel_w[0] ?
        completed_odd_sync2_r : completed_even_sync2_r;
    wire completed_generation_pixel_w = scan_line_pixel_w[0] ?
        completed_odd_generation_sync2_r :
        completed_even_generation_sync2_r;
    wire requested_pixel_ready_w =
        (completed_pixel_w == scan_line_pixel_w) &&
        (completed_generation_pixel_w == display_generation_pixel_r);
    wire [8:0] overlay_scan_line_pixel_w = {
        1'b0, overlay_cell_row_w
    };
    wire [8:0] overlay_completed_pixel_w =
        overlay_scan_line_pixel_w[0] ?
        overlay_completed_odd_sync2_r :
        overlay_completed_even_sync2_r;
    wire overlay_completed_generation_pixel_w =
        overlay_scan_line_pixel_w[0] ?
        overlay_completed_odd_generation_sync2_r :
        overlay_completed_even_generation_sync2_r;
    wire overlay_completed_valid_pixel_w =
        overlay_scan_line_pixel_w[0] ?
        overlay_completed_odd_valid_sync2_r :
        overlay_completed_even_valid_sync2_r;
    wire overlay_requested_pixel_ready_w =
        overlay_completed_valid_pixel_w &&
        (overlay_completed_pixel_w == overlay_scan_line_pixel_w) &&
        (overlay_completed_generation_pixel_w ==
         overlay_generation_pixel_r);

    function automatic [7:0] select_byte(
        input [31:0] word,
        input [1:0] select
    );
        case (select)
            2'd0: return word[7:0];
            2'd1: return word[15:8];
            2'd2: return word[23:16];
            default: return word[31:24];
        endcase
    endfunction

    function automatic [10:0] text_font_address(
        input [7:0] screen_code,
        input logic raw_glyph,
        input [2:0] line
    );
        if (raw_glyph)
            // Raw addressing exposes all 256 stored glyphs. In particular,
            // screen codes $40-$5F select the MouseText bank.
            return {screen_code, line};
        else
            // Stable (non-flashing) Apple screen-code mapping. Independent
            // cell colors make hardware flashing/inverse attributes optional.
            return {
                screen_code[7],
                screen_code[6] & screen_code[7],
                screen_code[5:0],
                line
            };
    endfunction

    function automatic [11:0] text_font16_address(
        input [7:0] screen_code,
        input logic raw_glyph,
        input [3:0] line
    );
        if (raw_glyph)
            return {screen_code, line};
        else
            return {
                screen_code[7],
                screen_code[6] & screen_code[7],
                screen_code[5:0],
                line
            };
    endfunction


    wire [31:0] selected_text_cell_s2_w = overlay_s2_r ?
        overlay_line_word_s2_r : line_word_s2_r;
    wire [2:0] selected_glyph_x_s2_w = overlay_s2_r ?
        overlay_glyph_x_s2_r : glyph_x_s2_r;
    wire [3:0] selected_glyph_y_s2_w = overlay_s2_r ?
        overlay_glyph_y_s2_r : glyph_y_s2_r;
    // Attributes: the prep half runs between s3 and s4 (no font data
    // needed); the pixel half combines the font row at s4.
    wire [7:0] attr_fg_s3_w;
    wire [7:0] attr_bg_s3_w;
    wire attr_bold_s3_w;
    wire attr_eighth_s3_w;
    wire attr_hide_s3_w;
    wire attr_cell_force_s3_w;
    wire attr_cursor_force_s3_w;
    enhanced_text_attribute_prep attribute_prep (
        .flags_i(glyph_flags_s3_r),
        .glyph_y_i(glyph_y_s3_r),
        .tall_i(tall_s3_r),
        .fg_i(foreground_s3_r),
        .bg_i(background_s3_r),
        .blink_off_i(!frame_count_pixel_r[5]),
        .cursor_here_i(cursor_here_s3_r),
        .cursor_hidden_i(cursor_blink_pixel_w && !frame_count_pixel_r[4]),
        .cursor_underline_i(cursor_underline_pixel_w),
        .fg_o(attr_fg_s3_w),
        .bg_o(attr_bg_s3_w),
        .bold_o(attr_bold_s3_w),
        .eighth_column_o(attr_eighth_s3_w),
        .hide_o(attr_hide_s3_w),
        .cell_force_o(attr_cell_force_s3_w),
        .cursor_force_o(attr_cursor_force_s3_w)
    );

    wire glyph_pixel_s4_w;
    enhanced_text_attribute_pixel attribute_pixel (
        .font_row_i(font_row_s4_w),
        .glyph_x_i(glyph_x_s4_r),
        .bold_i(attr_bold_s4_r),
        .eighth_column_i(attr_eighth_s4_r),
        .hide_i(attr_hide_s4_r),
        .cell_force_i(attr_cell_force_s4_r),
        .cursor_force_i(attr_cursor_force_s4_r),
        .glyph_on_o(glyph_pixel_s4_w)
    );
    wire [7:0] composed_index_s4_w = text_s4_r ?
        (glyph_pixel_s4_w ? foreground_s4_r : background_s4_r) :
        overlay_s4_r ?
        (glyph_pixel_s4_w ? foreground_s4_r :
         (glyph_flags_s4_r[1] ?
          passthrough_index_s4_r : background_s4_r)) :
        passthrough_index_s4_r;

`ifndef GW_IDE
    always_ff @(posedge clk_pixel) begin
        font_row_s4_r <= tall_s3_r ? ~text_font16[font16_address_s3_r] :
            ~text_font[font_address_s3_r];
    end
`endif

    always_ff @(posedge clk_pixel or negedge rst_n) begin
        if (!rst_n) begin
            palette_init_index_r <= 8'd0;
            palette_init_active_r <= 1'b1;
            palette_toggle_sync1_r <= 1'b0;
            palette_toggle_sync2_r <= 1'b0;
            palette_toggle_seen_r <= 1'b0;
            mode_pixel_sync1_r <= 1'b0;
            mode_pixel_sync2_r <= 1'b0;
            config_toggle_sync1_r <= 1'b0;
            config_toggle_sync2_r <= 1'b0;
            config_toggle_seen_r <= 1'b0;
            cursor_toggle_sync1_r <= 1'b0;
            cursor_toggle_sync2_r <= 1'b0;
            cursor_toggle_seen_r <= 1'b0;
            cursor_pixel_r <= 19'd0;
            frame_count_pixel_r <= 6'd0;
            cursor_here_s1_r <= 1'b0;
            cursor_here_s2_r <= 1'b0;
            display_config_pixel_r <= {
                1'b1, 1'b0, MODE_INDEXED
            };
            display_generation_pixel_r <= 1'b0;
            overlay_config_sync1_r <= 1'b0;
            overlay_config_sync2_r <= 1'b0;
            overlay_config_seen_r <= 1'b0;
            overlay_display_config_pixel_r <= {
                1'b0, MODE_RESERVED
            };
            overlay_generation_pixel_r <= 1'b0;
            completed_even_sync1_r <= 9'h1FF;
            completed_even_sync2_r <= 9'h1FF;
            completed_odd_sync1_r <= 9'h1FF;
            completed_odd_sync2_r <= 9'h1FF;
            completed_even_generation_sync1_r <= 1'b0;
            completed_even_generation_sync2_r <= 1'b0;
            completed_odd_generation_sync1_r <= 1'b0;
            completed_odd_generation_sync2_r <= 1'b0;
            overlay_completed_even_sync1_r <= 9'h1FF;
            overlay_completed_even_sync2_r <= 9'h1FF;
            overlay_completed_odd_sync1_r <= 9'h1FF;
            overlay_completed_odd_sync2_r <= 9'h1FF;
            overlay_completed_even_generation_sync1_r <= 1'b0;
            overlay_completed_even_generation_sync2_r <= 1'b0;
            overlay_completed_odd_generation_sync1_r <= 1'b0;
            overlay_completed_odd_generation_sync2_r <= 1'b0;
            overlay_completed_even_valid_sync1_r <= 1'b0;
            overlay_completed_even_valid_sync2_r <= 1'b0;
            overlay_completed_odd_valid_sync1_r <= 1'b0;
            overlay_completed_odd_valid_sync2_r <= 1'b0;
            line_address_s1_r <= 9'd0;
            overlay_line_address_s1_r <= 9'd0;
            byte_select_s1_r <= 2'd0;
            glyph_x_s1_r <= 3'd0;
            glyph_y_s1_r <= 4'd0;
            tall_s1_r <= 1'b0;
            overlay_glyph_x_s1_r <= 3'd0;
            overlay_glyph_y_s1_r <= 4'd0;
            test_index_s1_r <= 8'd0;
            text_s1_r <= 1'b0;
            overlay_s1_r <= 1'b0;
            test_s1_r <= 1'b1;
            active_s1_r <= 1'b0;
            ready_s1_r <= 1'b0;
            line_word_s2_r <= 32'd0;
            overlay_line_word_s2_r <= 32'd0;
            byte_select_s2_r <= 2'd0;
            glyph_x_s2_r <= 3'd0;
            glyph_y_s2_r <= 4'd0;
            tall_s2_r <= 1'b0;
            overlay_glyph_x_s2_r <= 3'd0;
            overlay_glyph_y_s2_r <= 4'd0;
            test_index_s2_r <= 8'd0;
            text_s2_r <= 1'b0;
            overlay_s2_r <= 1'b0;
            test_s2_r <= 1'b1;
            active_s2_r <= 1'b0;
            ready_s2_r <= 1'b0;
            font_address_s3_r <= 11'd0;
            font16_address_s3_r <= 12'd0;
            foreground_s3_r <= 8'd0;
            background_s3_r <= 8'd0;
            glyph_flags_s3_r <= 8'd0;
            glyph_x_s3_r <= 3'd0;
            glyph_y_s3_r <= 4'd0;
            tall_s3_r <= 1'b0;
            cursor_here_s3_r <= 1'b0;
            passthrough_index_s3_r <= 8'd0;
            text_s3_r <= 1'b0;
            overlay_s3_r <= 1'b0;
            active_s3_r <= 1'b0;
            ready_s3_r <= 1'b0;
            foreground_s4_r <= 8'd0;
            background_s4_r <= 8'd0;
            glyph_flags_s4_r <= 8'd0;
            glyph_x_s4_r <= 3'd0;
            tall_s4_r <= 1'b0;
            font16_hi_s4_r <= 1'b0;
            attr_bold_s4_r <= 1'b0;
            attr_eighth_s4_r <= 1'b0;
            attr_hide_s4_r <= 1'b0;
            attr_cell_force_s4_r <= 1'b0;
            attr_cursor_force_s4_r <= 1'b0;
            passthrough_index_s4_r <= 8'd0;
            text_s4_r <= 1'b0;
            overlay_s4_r <= 1'b0;
            active_s4_r <= 1'b0;
            ready_s4_r <= 1'b0;
            pixel_index_s5_r <= 8'd0;
            active_s5_r <= 1'b0;
            ready_s5_r <= 1'b0;
            palette_rgb_s6_r <= 12'd0;
            active_s6_r <= 1'b0;
            ready_s6_r <= 1'b0;
            lookahead_cx_r <= 11'd0;
            lookahead_cy_r <= 10'd0;
            lookahead_format_r <= MODE_INDEXED;
            lookahead_test_r <= 1'b1;
            pixel_x_p0_r <= 11'd0;
            pixel_y_p0_r <= 10'd0;
            source_active_p0_r <= 1'b0;
            seven_pixel_cells_p0_r <= 1'b0;
            tall_p0_r <= 1'b0;
            source_x_p0_r <= 11'd0;
            source_y_p0_r <= 11'd0;
            overlay_source_active_p0_r <= 1'b0;
            overlay_seven_pixel_cells_p0_r <= 1'b0;
            overlay_source_x_p0_r <= 11'd0;
            overlay_source_y_p0_r <= 11'd0;
            text_p0_r <= 1'b0;
            overlay_p0_r <= 1'b0;
            test_p0_r <= 1'b1;
            r_o <= 8'd0;
            g_o <= 8'd0;
            b_o <= 8'd0;
        end else begin
            mode_pixel_sync1_r <= mode_enable_o;
            mode_pixel_sync2_r <= mode_pixel_sync1_r;
            config_toggle_sync1_r <= display_config_toggle_r;
            cursor_toggle_sync1_r <= cursor_toggle_r;
            cursor_toggle_sync2_r <= cursor_toggle_sync1_r;
            if (cursor_toggle_sync2_r != cursor_toggle_seen_r) begin
                // One event per frame: also the blink time base.
                cursor_pixel_r <= cursor_shadow_r;
                cursor_toggle_seen_r <= cursor_toggle_sync2_r;
                frame_count_pixel_r <= frame_count_pixel_r + 6'd1;
            end

            config_toggle_sync2_r <= config_toggle_sync1_r;
            if (config_toggle_sync2_r != config_toggle_seen_r) begin
                display_config_pixel_r <= display_config_active_r;
                display_generation_pixel_r <= config_toggle_sync2_r;
                config_toggle_seen_r <= config_toggle_sync2_r;
            end
            overlay_config_sync1_r <= overlay_config_toggle_r;
            overlay_config_sync2_r <= overlay_config_sync1_r;
            if (overlay_config_sync2_r != overlay_config_seen_r) begin
                overlay_display_config_pixel_r <=
                    overlay_display_config_active_r;
                overlay_generation_pixel_r <= overlay_config_sync2_r;
                overlay_config_seen_r <= overlay_config_sync2_r;
            end

            completed_even_sync1_r <= completed_even_r;
            completed_even_sync2_r <= completed_even_sync1_r;
            completed_odd_sync1_r <= completed_odd_r;
            completed_odd_sync2_r <= completed_odd_sync1_r;
            completed_even_generation_sync1_r <=
                completed_even_generation_r;
            completed_even_generation_sync2_r <=
                completed_even_generation_sync1_r;
            completed_odd_generation_sync1_r <=
                completed_odd_generation_r;
            completed_odd_generation_sync2_r <=
                completed_odd_generation_sync1_r;
            overlay_completed_even_sync1_r <= overlay_completed_even_r;
            overlay_completed_even_sync2_r <=
                overlay_completed_even_sync1_r;
            overlay_completed_odd_sync1_r <= overlay_completed_odd_r;
            overlay_completed_odd_sync2_r <=
                overlay_completed_odd_sync1_r;
            overlay_completed_even_generation_sync1_r <=
                overlay_completed_even_generation_r;
            overlay_completed_even_generation_sync2_r <=
                overlay_completed_even_generation_sync1_r;
            overlay_completed_odd_generation_sync1_r <=
                overlay_completed_odd_generation_r;
            overlay_completed_odd_generation_sync2_r <=
                overlay_completed_odd_generation_sync1_r;
            overlay_completed_even_valid_sync1_r <=
                overlay_completed_even_valid_r;
            overlay_completed_even_valid_sync2_r <=
                overlay_completed_even_valid_sync1_r;
            overlay_completed_odd_valid_sync1_r <=
                overlay_completed_odd_valid_r;
            overlay_completed_odd_valid_sync2_r <=
                overlay_completed_odd_valid_sync1_r;

            palette_toggle_sync1_r <= palette_write_toggle_r;
            palette_toggle_sync2_r <= palette_toggle_sync1_r;
            if (palette_init_active_r) begin
                palette[palette_init_index_r] <=
                    initial_palette(palette_init_index_r);
                if (palette_init_index_r == 8'hFF)
                    palette_init_active_r <= 1'b0;
                else
                    palette_init_index_r <= palette_init_index_r + 8'd1;
            end else if (palette_toggle_sync2_r != palette_toggle_seen_r) begin
                palette[palette_write_index_r] <= palette_write_data_r;
                palette_toggle_seen_r <= palette_toggle_sync2_r;
            end

            lookahead_cx_r <= lookahead_cx_w;
            lookahead_cy_r <= lookahead_cy_w;
            lookahead_format_r <= display_format_pixel_w;
            lookahead_test_r <= display_test_pixel_w;
            pixel_x_p0_r <= lookahead_cx_r;
            pixel_y_p0_r <= lookahead_cy_r;
            source_active_p0_r <= text_source_active_w;
            seven_pixel_cells_p0_r <= text_seven_pixel_cells_w;
            tall_p0_r <= text_tall_cells_w;
            source_x_p0_r <= text_source_x_w;
            source_y_p0_r <= text_source_y_w;
            overlay_source_active_p0_r <= overlay_source_active_w;
            overlay_seven_pixel_cells_p0_r <=
                overlay_seven_pixel_cells_w;
            overlay_source_x_p0_r <= overlay_source_x_w;
            overlay_source_y_p0_r <= overlay_source_y_w;
            text_p0_r <= main_format_is_text(lookahead_format_r) &&
                !lookahead_test_r;
            overlay_p0_r <= overlay_display_enable_pixel_w &&
                !main_format_is_text(lookahead_format_r) &&
                !lookahead_test_r;
            test_p0_r <= lookahead_test_r;

            if (test_p0_r) begin
                line_address_s1_r <= 9'd0;
                overlay_line_address_s1_r <= 9'd0;
                byte_select_s1_r <= 2'd0;
                glyph_x_s1_r <= 3'd0;
                glyph_y_s1_r <= 4'd0;
                tall_s1_r <= 1'b0;
                overlay_glyph_x_s1_r <= 3'd0;
                overlay_glyph_y_s1_r <= 4'd0;
                text_s1_r <= 1'b0;
                overlay_s1_r <= 1'b0;
                cursor_here_s1_r <= 1'b0;
                test_s1_r <= 1'b1;
                active_s1_r <= (pixel_x_p0_r < 11'd1280) &&
                    (pixel_y_p0_r < 10'd720);
                ready_s1_r <= 1'b1;
            end else if (text_p0_r) begin
                line_address_s1_r <= {
                    text_cell_row_w[0], text_cell_column_w
                };
                cursor_here_s1_r <= cursor_enable_pixel_w &&
                    (text_cell_column_w == cursor_col_pixel_w) &&
                    (text_cell_row_w == cursor_row_pixel_w);
                overlay_line_address_s1_r <= 9'd0;
                byte_select_s1_r <= 2'd0;
                glyph_x_s1_r <= text_glyph_x_w;
                glyph_y_s1_r <= text_glyph_y_w;
                tall_s1_r <= tall_p0_r;
                overlay_glyph_x_s1_r <= 3'd0;
                overlay_glyph_y_s1_r <= 4'd0;
                text_s1_r <= 1'b1;
                overlay_s1_r <= 1'b0;
                test_s1_r <= 1'b0;
                active_s1_r <= text_pixel_active_w;
                ready_s1_r <= requested_pixel_ready_w;
            end else begin
                line_address_s1_r <= {
                    source_y_pixel_w[0], pixel_x_p0_r[10:3]
                };
                overlay_line_address_s1_r <= {
                    overlay_cell_row_w[0], overlay_cell_column_w
                };
                byte_select_s1_r <= pixel_x_p0_r[2:1];
                glyph_x_s1_r <= 3'd0;
                glyph_y_s1_r <= 4'd0;
                tall_s1_r <= 1'b0;
                overlay_glyph_x_s1_r <= overlay_glyph_x_w;
                overlay_glyph_y_s1_r <= overlay_glyph_y_w;
                text_s1_r <= 1'b0;
                cursor_here_s1_r <= 1'b0;
                // A missed overlay row is transparent. Never blank otherwise
                // valid indexed graphics while the next text row catches up.
                overlay_s1_r <= overlay_p0_r &&
                    overlay_pixel_active_w &&
                    overlay_requested_pixel_ready_w;
                test_s1_r <= 1'b0;
                active_s1_r <= (pixel_x_p0_r < 11'd1280) &&
                    (pixel_y_p0_r < 10'd720);
                ready_s1_r <= requested_pixel_ready_w;
            end
            test_index_s1_r <= {
                source_y_pixel_w[4:2], pixel_x_p0_r[8:4]
            };

            line_word_s2_r <= line_buffer[line_address_s1_r];
            overlay_line_word_s2_r <=
                overlay_line_buffer[overlay_line_address_s1_r];
            byte_select_s2_r <= byte_select_s1_r;
            glyph_x_s2_r <= glyph_x_s1_r;
            glyph_y_s2_r <= glyph_y_s1_r;
            tall_s2_r <= tall_s1_r;
            cursor_here_s2_r <= cursor_here_s1_r;
            overlay_glyph_x_s2_r <= overlay_glyph_x_s1_r;
            overlay_glyph_y_s2_r <= overlay_glyph_y_s1_r;
            test_index_s2_r <= test_index_s1_r;
            text_s2_r <= text_s1_r;
            overlay_s2_r <= overlay_s1_r;
            test_s2_r <= test_s1_r;
            active_s2_r <= active_s1_r;
            ready_s2_r <= ready_s1_r;

            font_address_s3_r <= text_font_address(
                selected_text_cell_s2_w[7:0],
                selected_text_cell_s2_w[24],
                selected_glyph_y_s2_w[2:0]
            );
            font16_address_s3_r <= text_font16_address(
                selected_text_cell_s2_w[7:0],
                selected_text_cell_s2_w[24],
                selected_glyph_y_s2_w
            );
            tall_s3_r <= tall_s2_r && !overlay_s2_r;
            foreground_s3_r <= selected_text_cell_s2_w[15:8];
            background_s3_r <= selected_text_cell_s2_w[23:16];
            glyph_flags_s3_r <= selected_text_cell_s2_w[31:24];
            glyph_x_s3_r <= selected_glyph_x_s2_w;
            glyph_y_s3_r <= selected_glyph_y_s2_w;
            cursor_here_s3_r <= cursor_here_s2_r && !overlay_s2_r;
            passthrough_index_s3_r <= test_s2_r ?
                test_index_s2_r :
                select_byte(line_word_s2_r, byte_select_s2_r);
            text_s3_r <= text_s2_r;
            overlay_s3_r <= overlay_s2_r;
            active_s3_r <= active_s2_r;
            ready_s3_r <= ready_s2_r;

            foreground_s4_r <= attr_fg_s3_w;
            background_s4_r <= attr_bg_s3_w;
            glyph_flags_s4_r <= glyph_flags_s3_r;
            glyph_x_s4_r <= glyph_x_s3_r;
            tall_s4_r <= tall_s3_r;
            font16_hi_s4_r <= font16_address_s3_r[11];
            attr_bold_s4_r <= attr_bold_s3_w;
            attr_eighth_s4_r <= attr_eighth_s3_w;
            attr_hide_s4_r <= attr_hide_s3_w;
            attr_cell_force_s4_r <= attr_cell_force_s3_w;
            attr_cursor_force_s4_r <= attr_cursor_force_s3_w;
            passthrough_index_s4_r <= passthrough_index_s3_r;
            text_s4_r <= text_s3_r;
            overlay_s4_r <= overlay_s3_r;
            active_s4_r <= active_s3_r;
            ready_s4_r <= ready_s3_r;

            pixel_index_s5_r <= composed_index_s4_w;
            active_s5_r <= active_s4_r;
            ready_s5_r <= ready_s4_r;

            palette_rgb_s6_r <= palette[pixel_index_s5_r];
            active_s6_r <= active_s5_r;
            ready_s6_r <= ready_s5_r;

            if (mode_pixel_sync2_r && active_s6_r && ready_s6_r) begin
                r_o <= {palette_rgb_s6_r[11:8], palette_rgb_s6_r[11:8]};
                g_o <= {palette_rgb_s6_r[7:4], palette_rgb_s6_r[7:4]};
                b_o <= {palette_rgb_s6_r[3:0], palette_rgb_s6_r[3:0]};
            end else begin
                r_o <= 8'd0;
                g_o <= 8'd0;
                b_o <= 8'd0;
            end
        end
    end

endmodule
