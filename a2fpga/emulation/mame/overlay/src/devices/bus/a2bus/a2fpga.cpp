// license:BSD-3-Clause
// copyright-holders:A2FPGA contributors
/*********************************************************************

    a2fpga.cpp

    Functional emulation of the A2FPGA Apple IIgs video and sound card.

    The card keeps its own copy of the IIgs's text and Super Hi-Res memory
    by watching the bus.  That copy always equals the Mega II's RAM, so this
    model reads the RAM itself when it draws the IIgs's screen.  Transparent
    address-space taps watch the soft switches that choose the mode.

    The microcontroller's end of the card's mailbox is the same C that runs on
    the microcontroller (a2fpga_mcu.ipp, made from mcu/core by `make mame`
    there), answering after the time the bytes take on the wire.  With
    A2FPGA_MCU_LOSS=n in the environment every nth answer goes wrong: in turn
    it never comes, or it has one byte changed.

    The living layer and the wires from the sound are a2fpga_effects.ipp, which
    the gateware's testbenches hold the hardware to.

    It takes new programs for the card's chips, as that code does, into two
    arrays.  While the FPGA would be down the card is dark for 30 seconds: what
    is read from it is noise.  A program with the bytes NOLOAD at 64 does not
    load, and one with SILENT there does, and stays dark.

    The SD card in its slot is the file that A2FPGA_SD names in the environment.
    It takes 0.3 ms to find a sector and as long again to give it, and 1 ms to
    write one; sd_card.sv reads ahead and queues in the same way.  Straight to the
    card's memory a sector takes 0.2 ms.

    TODO:
      * Cycle-level upload queue timing and dropped-write behavior

*********************************************************************/

#include "emu.h"
#include "a2fpga.h"

#include "sound/es5503.h"
#include "screen.h"
#include "speaker.h"

#include "a2fpga.lh"

#include <sys/socket.h>
#include <sys/un.h>
#include <unistd.h>
#include <cstdlib>
#include <deque>
#include <fstream>

// Outside the namespace: it includes the standard headers.
#include "a2fpga_mcu.ipp"
#include "a2fpga_phys.ipp"
#include "a2fpga_mp3.ipp"
#include "a2fpga_radio.ipp"
#include "a2fpga_usb.ipp"
#include "a2fpga_effects.ipp"


namespace {

// What the BL616's radio would hear: three that are made up, and a question for the list
// is a second.  The third's name has what no terminal ought to be sent.
u32 air_ms;
int air_mode;

int air_set(int mode)
{
	air_mode = mode;
	return 0;
}

int air_state(u8 *step, u8 *error)
{
	static constexpr u8 THERMOMETER[] = "\x02\x01\x00\x00\x01\x02\x03\x04\x05\x06"
			"\x10\x02\x01\x06\x0c\x09" "Thermometer\xc4";
	static constexpr u8 TELEPHONE[] = "\x02\x01\x00\x01\x11\x12\x13\x14\x15\x56"
			"\x05\x04\xff\x4c\x00\x10\xb0";
	static constexpr u8 STRANGE[] = "\x02\x01\x03\x01\x21\x22\x23\x24\x25\xe6"
			"\x0b\x05\x09" "a\x1b[7\x04\xff\xfe\xca\x01\xa6";
	*step = *error = 0;
	air_ms += 1000;
	if (air_mode)
	{
		a2fpga_radio::radio_report(THERMOMETER, sizeof(THERMOMETER) - 1);
		a2fpga_radio::radio_report(TELEPHONE, sizeof(TELEPHONE) - 1);
		a2fpga_radio::radio_report(STRANGE, sizeof(STRANGE) - 1);
	}
	return air_mode ? RADIO_IS_ON : RADIO_IS_OFF;
}

u32 air_now()
{
	return air_ms;
}

u32 air_where(int k)
{
	return 0;
}

const a2fpga_radio::radio_io AIR = { air_set, air_state, air_now, air_now, air_where };

// What would be plugged into the BL616's USB port: a keyboard with its A held down, a
// DualSense, and a mouse.  An escape in what a device says must not come through either.
//
// 6 seconds after the port was last asked for, but not for the first time, which is /etc/rc's,
// the mouse goes 160 to the right and 80 down, its left button is pressed and let go, and it
// goes 40 left and 20 up.
struct mouse_does { u32 when; u8 report[3]; };
const mouse_does MOUSE_DOES[] = {
	{ 6000, { 0, 80, 40 } }, { 6050, { 0, 80, 40 } }, { 7000, { 1, 0, 0 } },
	{ 7100, { 0, 0, 0 } }, { 9000, { 0, 0xd8, 0xec } } };
unsigned mouse_next = std::size(MOUSE_DOES);
bool mouse_begins = false;
u32 mouse_from = 0;

// The DualSense begins with the mouse.  A byte of its report becomes something, or it is
// pulled out (0) or plugged in (1).  What it is told is added to what the port says.
struct pad_does { u32 when; u8 at, is; };
constexpr u8 PLUG = 0xff;
const pad_does PAD_DOES[] = {
	{ 6000, 8, 0x28 }, { 6200, 8, 0x08 },                       // cross, for 0.2 s
	{ 6500, 8, 0x48 }, { 6500, 8, 0x08 },                       // circle, for no time at all
	{ 6800, 1, 0 }, { 6800, 4, 255 }, { 6800, 5, 200 },         // left, the other down; L2
	{ 6800, 8, 0x02 }, { 6800, 33, 1 }, { 6800, 34, 0x20 },     // the cross's right; a finger
	{ 6800, 35, 0xc3 }, { 6800, 36, 0x21 },                     //   at 800, 540
	{ 7100, 9, 0x01 }, { 7300, 9, 0x02 }, { 7500, 9, 0 },       // L1, R1
	{ 7800, PLUG, 0 }, { 8800, PLUG, 1 } };
unsigned pad_next = std::size(PAD_DOES);
u8 pad_is[64];

void pad_plugged()
{
	static const u8 PAD[] = { 1, 0x80, 0x7f, 0x81, 0x80, 0, 0, 0x20, 8, 0, 0 };
	std::fill(std::begin(pad_is), std::end(pad_is), 0);
	std::copy(std::begin(PAD), std::end(PAD), pad_is);
	pad_is[33] = 0x80;
	pad_is[53] = 0x17;
	a2fpga_usb::usb_inputs[1] = { 0x054c, 0x0ce6, 4, 3, 0, 0, {} };
	a2fpga_usb::pad_plug(1, 0x0ce6, 0x0446);
	a2fpga_usb::usb_report(1, pad_is, sizeof pad_is);
}

void pad_moves(u32 now)
{
	while (pad_next < std::size(PAD_DOES) && now - mouse_from >= PAD_DOES[pad_next].when)
	{
		const pad_does &does = PAD_DOES[pad_next++];
		if (does.at != PLUG)
		{
			pad_is[does.at] = does.is;
			a2fpga_usb::usb_report(1, pad_is, sizeof pad_is);
		}
		else if (does.is)
			pad_plugged();
		else
			a2fpga_usb::usb_gone(1);
	}
	if (u8 out[63]; a2fpga_usb::pad_output(1, out, now))
		a2fpga_usb::usb_say(util::string_format(
				"pad: flags %02x %02x rumble %u %u light %02x%02x%02x player %02x left %02x%02x%02x%02x right %02x%02x%02x%02x\r\n",
				out[1], out[2], out[4], out[3], out[45], out[46], out[47], out[44],
				out[22], out[23], out[24], out[25], out[11], out[12], out[13], out[14]).c_str());
}

// A gamepad that is known by its report descriptor and a map, as an 8BitDo Lite 2 has it.  It is
// plugged in after 12 seconds, does what is here, and is gone after 40.
constexpr int LITE = 3;
const u8 LITE_DESCRIPTOR[] = {
	0x05, 0x01, 0x09, 0x05, 0xa1, 0x01, 0x85, 0x03,
	0x15, 0x00, 0x25, 0x07, 0x09, 0x39, 0x75, 0x04, 0x95, 0x01, 0x81, 0x42, 0x81, 0x01,
	0x09, 0x30, 0x09, 0x31, 0x09, 0x32, 0x09, 0x35, 0x26, 0xff, 0x00, 0x75, 0x08, 0x95, 0x04, 0x81, 0x02,
	0x05, 0x02, 0x09, 0xc4, 0x09, 0xc5, 0x95, 0x02, 0x81, 0x02,
	0x05, 0x09, 0x19, 0x01, 0x29, 0x0f, 0x25, 0x01, 0x75, 0x01, 0x95, 0x0f, 0x81, 0x02, 0x95, 0x01, 0x81, 0x01, 0xc0 };
const pad_does LITE_DOES[] = {
	{ 12000, PLUG, 1 },
	{ 14000, 8, 0x02 }, { 14400, 8, 0 },                        // A
	{ 15000, 1, 6 }, { 15000, 2, 0 }, { 15000, 6, 0xff },       // the cross and the stick left, RT
	{ 15400, 1, 15 }, { 15400, 2, 0x80 }, { 15400, 6, 0 },
	{ 16000, 8, 0x01 }, { 16400, 8, 0 },                        // B
	{ 40000, PLUG, 0 } };
unsigned lite_next = std::size(LITE_DOES);
u8 lite_is[10];

void lite_moves(u32 now)
{
	while (lite_next < std::size(LITE_DOES) && now - mouse_from >= LITE_DOES[lite_next].when)
	{
		const pad_does &does = LITE_DOES[lite_next++];
		if (does.at == PLUG && !does.is)
		{
			a2fpga_usb::usb_gone(LITE);
			continue;
		}
		if (does.at == PLUG)
		{
			static const u8 REST[] = { 3, 15, 0x80, 0x80, 0x80, 0x80, 0, 0, 0, 0 };
			std::copy(std::begin(REST), std::end(REST), lite_is);
			a2fpga_usb::usb_inputs[LITE] = { 0x2dc8, 0x5112, 4, 2, 0, 0, {} };
			a2fpga_usb::pad_plug_as(LITE, 3 /* PADIS_HID */, 0x2dc8, 0x5112, LITE_DESCRIPTOR, sizeof LITE_DESCRIPTOR);
		}
		else
			lite_is[does.at] = does.is;
		a2fpga_usb::usb_report(LITE, lite_is, sizeof lite_is);
	}
}

bool port_event(u8 (&event)[8], u32 now)
{
	if (mouse_begins)
	{
		mouse_begins = false;
		mouse_from = now;
		mouse_next = 0;
		pad_next = 0;
		a2fpga_usb::usb_gone(LITE);
		lite_next = 0;
	}
	while (mouse_next < std::size(MOUSE_DOES) && now - mouse_from >= MOUSE_DOES[mouse_next].when)
		a2fpga_usb::usb_report(2, MOUSE_DOES[mouse_next++].report, 3);
	pad_moves(now);
	lite_moves(now);
	return (event[0] = a2fpga_usb::usb_event(event + 1, now)) != 0;
}

int port_start()
{
	mouse_begins = a2fpga_usb::usb_inputs[0].kind != 0;
	static const u8 KEYS[] = { 0, 0, 4, 0, 0, 0, 0, 0 };

	if (a2fpga_usb::usb_inputs[0].kind == 0)
	{
		a2fpga_usb::usb_say("[I/usbh_hub] New full-speed device on Bus 0, Hub 1, Port 1 connected\r\n");
		a2fpga_usb::usb_say("Product: a\033[7mkeyboard\r\n");
		a2fpga_usb::usb_inputs[0] = { 0x046d, 0xc31c, 1, 1, 0, 0, {} };
		a2fpga_usb::usb_inputs[2] = { 0x046d, 0xc077, 2, 1, 0, 0, {} };
		a2fpga_usb::usb_report(0, KEYS, sizeof KEYS);
		pad_plugged();
	}
	return 0;
}

constexpr u32 HDMI_PIXEL_CLOCK = 74'250'000;
constexpr u32 DOC_CLOCK = 7'159'090;
constexpr u32 EXTENSION_LOGIC_CLOCK = 54'000'000;
constexpr u32 EXTENSION_UNLOCK_TIMEOUT_CYCLES = 4096;
// The card's SDRAM, by byte (top.sv and card_layers.sv give words).
constexpr u32 SDRAM_BYTES = 0x200000 * 4;
constexpr u32 MCU_FLASH_BYTES = 0x400000;
constexpr u32 TEXT_PAGE[2] = { 0x1d0000 * 4, 0x1d4000 * 4 };
constexpr u32 PIXEL_PAGE[2] = { 0x1a0000 * 4, 0x1b0000 * 4 };
constexpr u32 WIDE_PAGE[2] = { 0x040000 * 4, 0x080000 * 4 };
constexpr u32 TILES = 0x0c0000 * 4;
constexpr u32 TILES2 = 0x140000 * 4;           // tiles 2,048 to 4,095, for sprites
constexpr u32 MAP_A = 0x0e0000 * 4;
constexpr u32 MAP_B = 0x0e0800 * 4;
// 24x28 cells: 1,024 of 32 rows of 32 bytes, and layers B's, A's and C's maps,
// each 1,024 rows of 16.
constexpr u32 CELLS = 0x100000 * 4;
constexpr u32 CELL_MAPS = 0x0e2000 * 4;
constexpr u32 CELL_MAP_BYTES = 0x8000;
constexpr u32 LIVE_CELLS = 0x160000 * 4;       // the living layer, 320x180
// The movable page begins at any multiple of 32 KB.  Room past the memory's end is its
// beginning, as the address's bits have it.
constexpr u32 MOVABLE_STEP = 0x8000;
constexpr u32 MOVABLE_BYTES = 0x100000;
constexpr unsigned SPRITE_STRIPS = 64;      // tile rows of sprites on a line
constexpr unsigned SPRITE_STRIPS_WIDE = 40; // and at 1280x720
constexpr u32 SHR_SCB_OFFSET = 0x7d00;
constexpr u32 SHR_PALETTE_OFFSET = 0x7e00;
constexpr u8 BLITTER_PACKET_BYTES = 13;
// The IIgs's screen (mirror_720p.sv), centered, 3 rows to a source line: text
// 840 or 800 by 576, SHR 800x600.
constexpr int SHR_TOP = 60;
constexpr int TEXT_TOP = 72;

constexpr unsigned FLASH_FRAMES = 16;

enum : u8
{
	// The extended format: what REG_EXT_FORMAT names (a2fpga_control_valid.sv).
	MODE_EXTENDED = 7
};
constexpr u8 EXT_TEXT_160X45 = 0x08;
constexpr u8 EXT_PIXELS_720P = 0x09;
constexpr u16 TEXT_COLUMNS = 160;
constexpr u8 TEXT_ROWS = 45;

enum : u8
{
	BLITTER_FILL = 1,
	BLITTER_COPY = 2,
	BLITTER_TRANSPARENT_COPY = 3,
	BLITTER_TABLE_COPY = 4
};

constexpr bool control_valid(u8 data, u8 ext_format)
{
	return !BIT(data, 7) || (BIT(data, 3) &&
			(((data & 0x03) == 0) ||
			 (((data & 0x07) == MODE_EXTENDED) && !BIT(data, 6) &&
			  ((ext_format == EXT_TEXT_160X45) || (ext_format == EXT_PIXELS_720P)))));
}

// Where the byte that shows at `offset` of the linear SHR page is.
constexpr u16 shr_address(u16 offset, bool linearized)
{
	// With C029 bits 6 and 7 clear, $2000-$5fff holds the even bytes and
	// $6000-$9fff the odd.
	return linearized ? offset : (offset >> 1) | (BIT(offset, 0) << 14);
}

// While the window is locked the card answers only $C0B0-$C0B3, with
// "A2FG", so an operating system can identify it without writing to slot 3.
constexpr int locked_signature(u8 offset)
{
	return (offset < 4) ? "A2FG"[offset] : -1;
}

// Register file behind $C0B7 (index low), $C0BC (index high) and $C0BD
// (data, auto-increment). See a2fpga_register_file.sv.
constexpr u16 REG_CURSOR_COL = 0x0100;
constexpr u16 REG_CURSOR_ROW = 0x0101;
constexpr u16 REG_CURSOR_CTL = 0x0102;
constexpr u16 REG_SCROLL_ORIGIN = 0x0103;
constexpr u16 REG_CELL_COL = 0x0104;
constexpr u16 REG_CELL_ROW = 0x0105;
constexpr u16 REG_CELL_B0 = 0x0106;
constexpr u16 REG_CELL_B3 = 0x0109;
constexpr u16 REG_EXT_FORMAT = 0x010a;
constexpr u16 REG_FILL_LO = 0x010b;
constexpr u16 REG_FILL_HI = 0x010c;
constexpr u16 REG_TEXT_OVER = 0x010d;
constexpr u16 REG_POINTER_X = 0x0120;
constexpr u16 REG_POINTER_CTL = 0x0124;
constexpr u16 REG_STREAM_TARGET = 0x0130;
constexpr u16 REG_PLACE_FROM = 0x0131;   // where the movable page begins, in 32 KB: to read
constexpr u16 REG_PLACE_TO = 0x0132;     // and to write
constexpr u16 REG_PROBE = 0x0134;        // $0134-$0137: across, down
constexpr u16 REG_HITS = 0x0138;         // pairs of sprites that met, and $0139-$013A who is at the probe
constexpr u16 REG_PAIRS = 0x3800;        // $3800-$39FF
constexpr u16 REG_SCROLLS = 0x0140;
constexpr u16 REG_LAYERS = 0x0148;
constexpr u16 REG_SPRITES = 0x0149;
constexpr u16 REG_CELL_PLACES = 0x0150;  // $0150-$0163
constexpr u16 REG_CELLS = 0x0164;
constexpr u16 REG_LINE_AT = 0x0168;      // $0168-$016B: pan, phase, step
constexpr u16 REG_LINES = 0x016c;
constexpr u16 REG_LIVE = 0x0170;
constexpr u16 REG_LIVE_EDGE = 0x0171;
constexpr u16 REG_WIRES = 0x0172;
constexpr u16 REG_WAVE = 0x0173;         // $0173-$0177: size and rate, oscillators
constexpr u16 REG_PAGE_AT = 0x0178;      // $0178-$017D: across, down, the first row below
constexpr u16 REG_PAGE_CTL = 0x017e;
constexpr u16 REG_COLOR_TABLE = 0x0600;  // 256
constexpr u16 REG_MATERIALS = 0x0180;    // 16 of 8 bytes
constexpr u16 REG_REACTIONS = 0x9000;    // 256
constexpr u16 REG_SOURCES = 0x9100;      // 16 of 8
constexpr u16 REG_WIRE_TABLE = 0x9200;   // 32 of 8
constexpr u16 REG_ROWS = 0x8000;         // 8 bytes a row
constexpr u16 REG_ROW_COLORS = 0x8c00;   // 2
constexpr u16 REG_ROW_MAP = 0x0400;   // $0400-$043F, entry n = ring row n's memory row
constexpr u16 REG_FEATURES = 0xfcdf;
constexpr u8 REG_FEATURES2 = 0xff;

// MAME has no gateware build, so its timestamp bytes ($06-$0C) are zero.
constexpr u8 REG_IDENTITY[] = {
	0x41, 0x32, 0x46, 0x47, 0x01, 0x18,
	0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00,
	u8(REG_FEATURES), u8(REG_FEATURES >> 8), 1, 6,
	REG_FEATURES2, 0xff, 0x01, 0, 0, 0, 0,
	// Mode 8 and up are extended: write the number to $010A, then enable
	// format 111.
	0x08, 160, 45, 8, 16, 0x07,
};

constexpr u8 identity_byte(u16 index)
{
	return (index < sizeof(REG_IDENTITY)) ? REG_IDENTITY[index] : 0x00;
}

constexpr u16 next_reg_index(u16 index)
{
	return (index == REG_CELL_B3) ? REG_CELL_B0 :
			(index == 0x0507) ? index : u16(index + 1);     // the SD card's status
}

// Screen row -> memory row of the hardware-scroll ring. An origin left over
// from a taller format acts as zero.
constexpr u8 text_ring_row(u8 rows, u8 row, u8 origin)
{
	const unsigned start = (origin < rows) ? origin : 0;
	const unsigned sum = unsigned(row) + start;
	return u8((sum >= rows) ? sum - rows : sum);
}

static_assert(identity_byte(0x0f) == 1);
static_assert(identity_byte(0x0e) == 0xfc);
static_assert(identity_byte(0x18) == 0x08);
static_assert(identity_byte(0x19) == 160);
static_assert(identity_byte(0x1c) == 16);
static_assert(identity_byte(0x1e) == 0x00);
static_assert(next_reg_index(REG_CELL_B3) == REG_CELL_B0);
static_assert(text_ring_row(45, 1, 44) == 0);
static_assert(text_ring_row(45, 44, 10) == 9);
static_assert(text_ring_row(45, 5, 100) == 5);
static_assert(locked_signature(0) == 0x41);
static_assert(locked_signature(3) == 0x47);
static_assert(locked_signature(4) == -1);
static_assert(shr_address(0x0002, false) == 0x0001);
static_assert(shr_address(0x0001, false) == 0x4000);
static_assert(shr_address(0x0001, true) == 0x0001);
static_assert(control_valid(0x88, 0) && control_valid(0x8f, 8));
static_assert(!control_valid(0x8b, 8) && !control_valid(0x8f, 0));
static_assert(!control_valid(0xff, 8) && !control_valid(0x80, 0));

constexpr std::array<std::array<u8, 3>, 16> GS_COLORS =
{{
	{{ 0x0, 0x0, 0x0 }},
	{{ 0xd, 0x0, 0x3 }},
	{{ 0x0, 0x0, 0x9 }},
	{{ 0xd, 0x2, 0xd }},
	{{ 0x0, 0x7, 0x2 }},
	{{ 0x5, 0x5, 0x5 }},
	{{ 0x2, 0x2, 0xf }},
	{{ 0x6, 0xa, 0xf }},
	{{ 0x8, 0x5, 0x0 }},
	{{ 0xf, 0x6, 0x0 }},
	{{ 0xa, 0xa, 0xa }},
	{{ 0xf, 0x9, 0x8 }},
	{{ 0x1, 0xd, 0x0 }},
	{{ 0xf, 0xf, 0x0 }},
	{{ 0x4, 0xf, 0x9 }},
	{{ 0xf, 0xf, 0xf }}
}};


class a2bus_a2fpga_device :
	public device_t,
	public device_video_interface,
	public device_a2bus_card_interface,
	public device_sound_interface
{
public:
	a2bus_a2fpga_device(
			const machine_config &mconfig,
			const char *tag,
			device_t *owner,
			u32 clock);

protected:
	virtual void device_add_mconfig(machine_config &config) override ATTR_COLD;
	virtual void device_start() override ATTR_COLD;
	virtual void device_reset() override ATTR_COLD;

	virtual u8 read_c0nx(u8 offset) override;
	virtual void write_c0nx(u8 offset, u8 data) override;
	virtual void reset_from_bus() override;

private:
	void reset_registers();
	void install_bus_observers();
	void write_guard(u8 data);
	void observe_switch(offs_t address, u8 data, bool write);
	void write_stream_byte(u8 data);
	void execute_blitter(u8 command);
	void doc_map(address_map &map);
	u8 read_doc_data();
	u8 read_register_file();
	void write_register_file(u8 data);
	void write_cell(u32 cell);
	void fill_cells();
	// The row map: a ring row below 64 shows the memory row its entry
	// names; the rest show themselves (indexed_framebuffer_720p.sv map_row).
	u8 map_row(u8 ring) const { return (ring < 64) ? m_row_map[ring] : ring; }
	void write_doc_data(u8 data);

	TIMER_CALLBACK_MEMBER(guard_timeout);
	void vblank_w(int state);
	TIMER_CALLBACK_MEMBER(listen);
	int angle_sine(int line) const;
	int aim(unsigned n) const { return m_wires.aim[n]; }
	rgb_t shown_rgb(u8 index) const;
	void draw_living_line(int line, u8 *output);
	u32 screen_update(
			screen_device &screen,
			bitmap_rgb32 &bitmap,
			const rectangle &cliprect);
	void render_card(bitmap_rgb32 &bitmap, const rectangle &cliprect);
	void draw_picture_line(int line, u8 *output);
	void draw_layer_line(int line, u32 map, u16 scroll_x, u16 scroll_y, u8 *output);
	void draw_sprite_line(int line, unsigned depth, u8 *output);
	void draw_page_line(int line, u8 *output);
	void draw_layers_line(int line, u8 *output);
	void clear_margins(int line, u8 *output);
	void draw_cell_line(int line, unsigned layer, u8 *output);
	void draw_tile_row(unsigned tile, unsigned row, bool flip, int x, u8 *output, u8 mode = 0, u16 who = 0);
	void draw_pixels(const u8 *pixels, int count, bool flip, int x, u8 *output, u8 mode, u16 who = 0);
	void find_pairs();
	void draw_console_line(int y, u8 *output);
	void draw_pointer_line(int y, u8 *output);
	void render_mirror(bitmap_rgb32 &bitmap, const rectangle &cliprect);
	void draw_text_line(int line, rgb_t *output);
	void draw_shr_line(int line, rgb_t *output);

	// $C0B0 shows or draws text; text can be drawn on in its own format or over
	// a picture.
	bool text_format() const { return ((m_control & 7) == MODE_EXTENDED) && !m_wide; }
	bool text_open() const { return text_format() || BIT(m_over.text, 0); }
	u32 text_draw_page() const { return TEXT_PAGE[text_format() ? BIT(m_control, 4) : BIT(m_over.text, 2)]; }
	u32 pixel_page(bool page) const { return m_wide ? WIDE_PAGE[page] : PIXEL_PAGE[page]; }
	std::pair<u32, u32> stream_target() const;      // base, last byte

	void power_on();
	static a2bus_a2fpga_device &self(void *device) { return *static_cast<a2bus_a2fpga_device *>(device); }
	bool fpga_marked(const char *mark) const { return !memcmp(&m_fpga_flash[64], mark, 6); }
	TIMER_CALLBACK_MEMBER(update_tick);
	TIMER_CALLBACK_MEMBER(light);
	static const update_io UPDATE_IO;
	update_io m_update_io = UPDATE_IO;      // with this card for its ctx
	virtual void sound_stream_update(sound_stream &stream) override;
	size_t mcu_tls();
	void mcu_send();
	TIMER_CALLBACK_MEMBER(mcu_answered);
	static int mcu_random(void *device, u8 *data, size_t length);
	static rgb_t rgb444(u16 packed);
	static rgb_t border_rgb(u8 index);

	required_device<screen_device> m_screen;
	required_device<es5503_device> m_doc;
	es5503_device *m_native_doc = nullptr;  // the IIgs's own
	memory_share_creator<u8> m_docram;
	std::unique_ptr<u8[]> m_sdram;
	std::array<u8, 0x800> m_character_set{};
	std::array<u8, 0x1000> m_text_font16{};

	std::array<memory_passthrough_handler, 4> m_switch_write_taps;
	std::array<memory_passthrough_handler, 4> m_switch_read_taps;

	emu_timer *m_guard_timer = nullptr;
	bool m_extension_access = false;
	u8 m_unlock_state = 0;

	u8 m_control = 0x48;
	u8 m_ext_format = 0;
	u8 m_pixel_data = 0;
	u32 m_pixel_pointer = 0;
	u16 m_reg_index = 0;
	bool m_reg_wide = false;    // $C0BC is a data port
	u8 m_reg_palette_low = 0;
	u8 m_cursor_col = 0;
	u8 m_cursor_row = 0;
	u8 m_cursor_ctl = 0;
	u8 m_scroll_origin = 0;
	u8 m_display_scroll_origin = 0;
	u8 m_display_cursor_col = 0;
	u8 m_display_cursor_row = 0;
	u8 m_display_cursor_ctl = 0;
	u8 m_cell_col = 0;
	u8 m_cell_row = 0;
	std::array<u8, 3> m_cell_bytes{};
	u32 m_last_cell = 0;     // the last cell stored, which a fill repeats
	std::array<u8, 64> m_row_map{};   // ring row -> memory row ($0400)
	u16 m_fill_count = 0;
	std::array<u16, 256> m_palette{};
	bool m_write_dropped = false;
	bool m_blitter_packet_mode = false;
	bool m_blitter_error = false;
	u8 m_blitter_packet_index = 0;
	std::array<u8, BLITTER_PACKET_BYTES> m_blitter_packet{};

	// What goes with the format, and back to this when it changes.
	struct over
	{
		u8 text = 0;                    // $010D
		u8 stream = 0;                  // $0130
		u8 place_from = 0;              // $0131
		u8 place_to = 0;                // $0132
		u16 probe_x = 0, probe_y = 0;   // $0134-$0137
		u8 pointer = 0;                 // $0124
		u8 layers = 1;                  // $0148
		std::array<u16, 4> scroll{};    // B x, B y, A x, A y
		u8 cells = 0;                   // $0164
		std::array<u8, 20> places{};    // $0150-$0163 as they were then
		u8 lines = 0;                   // $016C
		std::array<u8, 4> line_at{};    // $0168-$016B
		u8 live = 0;                    // $0170
		u8 edge_cell = 0;               // $0171
		u8 wires = 0;                   // $0172
		std::array<u8, 5> wave{};       // $0173-$0177
		std::array<u8, 6> page_at{};    // $0178-$017D
		u8 page_ctl = 0;                // $017E
		unsigned page_word(unsigned n) const { return page_at[2 * n] | (page_at[2 * n + 1] << 8); }
		int edge(unsigned n) const      // left, right, top, bottom
		{
			return (places[2 * n] | (places[2 * n + 1] << 8)) & 0x3ff;
		}
	};
	over m_over;
	living m_living{};
	wires m_wires{};
	emu_timer *m_listen_timer = nullptr;
	std::array<std::array<s8, 256>, 2> m_waves{};
	bool m_wave_shown = false, m_wave_done = false, m_wave_filling = false, m_wave_low = false;
	u8 m_wave_at = 0, m_wave_turn = 0;
	bool m_wide = false;            // format 111 is 1280x720
	std::array<u8, 4> m_pointer_bytes{};
	s16 m_pointer_x = 0;
	s16 m_pointer_y = 0;
	std::array<u8, 8> m_scroll_bytes{};
	std::array<u8, 20> m_cell_places{};
	std::array<u8, 4> m_line_at{};
	std::array<u8, 6> m_page_at{};
	std::array<u8, 256> m_color_table{};
	std::array<u8, 5> m_row_low{};
	std::array<u8, 512 * 6> m_rows{};           // $8000: 6 bytes a row are kept
	std::array<u16, 512> m_row_colors{};        // $8C00
	std::array<u8, 0x800> m_pointer_shapes{};
	std::array<u8, 0x800> m_sprites{};
	bool m_sprites_commit = false;

	// Which sprites meet (sprite_hits.sv): whose each dot of the line is, while they are
	// looked for; the pairs of the last frame; and who was at the probe.
	bool m_finding = false;
	int m_find_left = 0, m_find_right = 0;
	std::array<u16, 1280> m_whose{};
	std::array<u32, 256 * 8> m_met{};
	std::array<u8, 512> m_pairs{};
	u8 m_pair_count = 0;
	u16 m_probed = 0;
	std::array<u8, 3> m_probe_bytes{};
	// The frame's copies.
	over m_display_over;
	bool m_display_wide = false;
	s16 m_display_pointer_x = 0;
	s16 m_display_pointer_y = 0;
	std::array<u8, 0x800> m_display_sprites{};

	// The mailbox (card_mailbox.sv).
	cardmcu m_mcu;
	emu_timer *m_mcu_timer = nullptr;
	sound_stream *m_mcu_stream = nullptr;    // card_sound.sv: an MP3, for HDMI
	std::array<u8, MP3_BLOCK> m_mcu_block{};
	u32 m_mcu_block_at = MP3_BLOCK;
	bool m_mcu_plays = false;
	attotime m_mcu_free;                    // when it has done what it does after an answer
	std::array<u8, CARDMCU_MAXPAYLOAD> m_mcu_request{};
	std::array<u8, CARDMCU_MAXPAYLOAD> m_mcu_answer{};
	u16 m_mcu_request_length = 0;
	u16 m_mcu_answer_length = 0;
	u16 m_mcu_answer_read = 0;
	bool m_mcu_busy = false;
	bool m_mcu_error = false;
	std::deque<std::array<u8, 8>> m_mcu_events;     // card_mailbox.sv keeps 8
	u8 m_mcu_event_read = 0;
	u32 m_mcu_loss = 0;                     // A2FPGA_MCU_LOSS
	int m_tls = -1;                         // A2FPGA_TLS: cardmcud's socket
	u32 m_mcu_count = 0;

	// New programs for the card: the microcontroller's flash and the FPGA's.
	update m_update;
	std::unique_ptr<u8[]> m_mcu_flash;
	std::unique_ptr<u8[]> m_fpga_flash;
	emu_timer *m_update_timer = nullptr;
	emu_timer *m_light_timer = nullptr;
	bool m_dark = false;

	// The SD card (sd_card.sv).
	u8 sd_read_register(u8 reg);
	void sd_write_register(u8 reg, u8 data);
	u8 sd_raw(u8 data);
	u8 sd_port_read();
	void sd_port_write(u8 data);
	bool sd_waits() const { return machine().time() < m_sd_ready; }
	std::fstream m_sd_file;
	u32 m_sd_sectors = 0;
	u8 m_sd_ctl = 0;
	u32 m_sd_lba = 0;
	u8 m_sd_count = 0;                      // sectors for the card's memory
	u8 m_sd_error = 0;
	u8 m_sd_mode = 0;                       // the ports: 1 read, 2 write; 8 neither
	u32 m_sd_next = ~0;                     // what a stream would give now
	u16 m_sd_at = 0;
	std::array<char, 512> m_sd_buffer{};
	attotime m_sd_ready;                    // a sector is there, or room for one
	attotime m_sd_ahead;                    // the stream has the one after it
	std::array<u8, 6> m_sd_command{};
	u8 m_sd_have = 0;
	bool m_sd_idle = true, m_sd_app = false;
	std::deque<u8> m_sd_answer;
	u8 m_sd_last = 0xff;

	u8 m_doc_control = 0x0f;
	u8 m_doc_data = 0;
	u16 m_doc_address = 0;

	// The soft switches that choose the IIgs's screen.  The display takes a
	// copy at each vertical blank.
	struct switches
	{
		u8 newvideo = 0;        // $C029
		u8 border = 0;          // $C034
		u8 text_color = 0xf0;   // $C022
		bool text = true;
		bool mixed = false;
		bool page2 = false;
		bool store80 = false;
		bool col80 = false;
		bool altchar = false;
	};
	switches m_switches;
	switches m_display_switches;
	u8 m_display_control = 0x48;
};


a2bus_a2fpga_device::a2bus_a2fpga_device(
		const machine_config &mconfig,
		const char *tag,
		device_t *owner,
		u32 clock) :
	device_t(mconfig, A2BUS_A2FPGA, tag, owner, clock),
	device_video_interface(mconfig, *this),
	device_a2bus_card_interface(mconfig, *this),
	device_sound_interface(mconfig, *this),
	m_screen(*this, "screen"),
	m_doc(*this, "doc"),
	m_docram(*this, "docram", 0x20000, ENDIANNESS_LITTLE)
{
	set_screen(*this, "screen");
}


void a2bus_a2fpga_device::device_add_mconfig(machine_config &config)
{
	config.set_default_layout(layout_a2fpga);

	SCREEN(config, m_screen, SCREEN_TYPE_RASTER);
	m_screen->set_physical_aspect(16, 9);
	m_screen->set_raw(
			HDMI_PIXEL_CLOCK,
			1650, 0, 1280,
			750, 0, 720);
	m_screen->set_screen_update(
			FUNC(a2bus_a2fpga_device::screen_update));
	m_screen->screen_vblank().set(
			FUNC(a2bus_a2fpga_device::vblank_w));

	SPEAKER(config, "doc_speaker", 2).front();
	ES5503(config, m_doc, DOC_CLOCK);
	m_doc->set_channels(2);
	m_doc->set_addrmap(0, &a2bus_a2fpga_device::doc_map);
	// The FPGA stereo mixer sends even DOC channels right and odd channels
	// left.  MAME output 0 is the even channel and output 1 is the odd one.
	m_doc->add_route(0, "doc_speaker", 1.0, 1);
	m_doc->add_route(1, "doc_speaker", 1.0, 0);
	add_route(0, "doc_speaker", 1.0, 0);    // card_sound.sv: left and right
	add_route(1, "doc_speaker", 1.0, 1);
}


void a2bus_a2fpga_device::device_start()
{
	m_sdram = make_unique_clear<u8[]>(SDRAM_BYTES);
	cardmcu_init(&m_mcu, "MAME cardmcu 0.4",
			&a2bus_a2fpga_device::mcu_random, this, 1'000'000);
	m_native_doc = machine().root_device().subdevice<es5503_device>("doc");
	m_living.cells = &m_sdram[LIVE_CELLS];
	m_living.rnd = 0x9e3779b97f4a7c15U;
	m_mcu_flash = std::make_unique<u8[]>(MCU_FLASH_BYTES);
	std::fill_n(m_mcu_flash.get(), MCU_FLASH_BYTES, 0xff);
	if (const char *const name = std::getenv("A2FPGA_SD"))
	{
		m_sd_file.open(name, std::ios::in | std::ios::out | std::ios::binary);
		m_sd_file.seekg(0, std::ios::end);
		if (m_sd_file)
			m_sd_sectors = u32(std::streamoff(m_sd_file.tellg()) / 512);
		m_sd_file.clear();
	}
	m_fpga_flash = std::make_unique<u8[]>(UPDATE_AREA);
	std::fill_n(m_fpga_flash.get(), UPDATE_AREA, 0xff);
	memcpy(&m_fpga_flash[22], "\xa5\xc3\x06\0\0\0\0\0\x08\x1b", 10);
	for (u32 n = 70; n < UPDATE_AREA; n++)
		m_fpga_flash[n] = u8(n * 7 + (n >> 8));
	m_update_io.ctx = this;
	update_init(&m_update, &m_update_io);
	m_mcu.up = &m_update;
	m_mcu.phys = a2fpga_phys::phys_request;
	m_mcu.mp3 = a2fpga_mp3::mp3_request;
	a2fpga_radio::radio_init(&AIR);
	m_mcu.radio = a2fpga_radio::radio_request;
	a2fpga_usb::usb_init(port_start);
	m_mcu.usb = a2fpga_usb::usb_request;
	m_mcu_stream = stream_alloc(0, 2, 44100);
	if (const char *const name = std::getenv("A2FPGA_TLS"))
	{
		// TLS is cardmcud's, mcu/host, at a socket of this name: cardmcud -u name.
		sockaddr_un at{};
		at.sun_family = AF_UNIX;
		strncpy(at.sun_path, name, sizeof(at.sun_path) - 1);
		m_tls = ::socket(AF_UNIX, SOCK_STREAM, 0);
		if ((m_tls < 0) || ::connect(m_tls, reinterpret_cast<sockaddr *>(&at), sizeof(at)))
			fatalerror("%s: nobody is at A2FPGA_TLS, %s\n", tag(), name);
		m_mcu.tls = [] (int, const u8 *, size_t, u8 *, size_t, size_t *) { return CARDMCU_EOP; };
	}
	if (const char *const loss = std::getenv("A2FPGA_MCU_LOSS"))
		m_mcu_loss = std::strtoul(loss, nullptr, 10);
	memory_region *const chars =
			machine().root_device().memregion("gfx1");
	if (!chars || (chars->bytes() < 0x800))
		fatalerror("%s: Apple IIgs character ROM is unavailable\n", tag());

	// The card keeps Apple's character set in the Mega II character ROM's
	// active-low form.  MAME IIgs ROM sets exist with the same dump
	// in either polarity, however.  Screen code $A0 is a blank space, so
	// its eight all-zero or all-one rows identify the source polarity.
	const u8 *const font_source = chars->base();
	const u8 *const space_begin = font_source + (0xa0 * 8);
	const bool source_active_high = std::all_of(
			space_begin, space_begin + 8,
			[](u8 value) { return value == 0x00; });
	const bool source_active_low = std::all_of(
			space_begin, space_begin + 8,
			[](u8 value) { return value == 0xff; });
	if (!source_active_high && !source_active_low)
		fatalerror("%s: unrecognized Apple IIgs character ROM polarity\n",
				tag());

	std::transform(
			font_source,
			font_source + m_character_set.size(),
			m_character_set.begin(),
			[source_active_high](u8 value)
			{
				return source_active_high ? u8(~value) : value;
			});
	power_on();

	m_guard_timer = timer_alloc(
			FUNC(a2bus_a2fpga_device::guard_timeout), this);

	m_mcu_timer = timer_alloc(
			FUNC(a2bus_a2fpga_device::mcu_answered), this);
	m_update_timer = timer_alloc(
			FUNC(a2bus_a2fpga_device::update_tick), this);
	m_update_timer->adjust(attotime::from_msec(200), 0, attotime::from_msec(200));
	m_listen_timer = timer_alloc(
			FUNC(a2bus_a2fpga_device::listen), this);
	m_listen_timer->adjust(attotime::from_msec(1));
	m_light_timer = timer_alloc(
			FUNC(a2bus_a2fpga_device::light), this);

	install_bus_observers();

	save_pointer(NAME(m_sdram), SDRAM_BYTES);
	for (over *const o : { &m_over, &m_display_over })
	{
		const int index = (o == &m_over) ? 0 : 1;
		save_item(NAME(o->text), index);
		save_item(NAME(o->stream), index);
		save_item(NAME(o->pointer), index);
		save_item(NAME(o->layers), index);
		save_item(NAME(o->scroll), index);
		save_item(NAME(o->cells), index);
		save_item(NAME(o->places), index);
		save_item(NAME(o->lines), index);
		save_item(NAME(o->line_at), index);
		save_item(NAME(o->live), index);
		save_item(NAME(o->edge_cell), index);
		save_item(NAME(o->wires), index);
		save_item(NAME(o->wave), index);
		save_item(NAME(o->page_at), index);
		save_item(NAME(o->page_ctl), index);
	}
	save_item(NAME(m_living.mat));
	save_item(NAME(m_living.react));
	save_item(NAME(m_living.emit));
	save_item(NAME(m_living.rnd));
	save_item(NAME(m_wires.table));
	save_item(NAME(m_wires.level));
	save_item(NAME(m_wires.held));
	save_item(NAME(m_wires.aim));
	save_item(NAME(m_waves));
	save_item(NAME(m_wave_shown));
	save_item(NAME(m_wave_done));
	save_item(NAME(m_wave_filling));
	save_item(NAME(m_wave_low));
	save_item(NAME(m_wave_at));
	save_item(NAME(m_wave_turn));
	save_item(NAME(m_wide));
	save_item(NAME(m_pointer_bytes));
	save_item(NAME(m_pointer_x));
	save_item(NAME(m_pointer_y));
	save_item(NAME(m_scroll_bytes));
	save_item(NAME(m_cell_places));
	save_item(NAME(m_line_at));
	save_item(NAME(m_page_at));
	save_item(NAME(m_color_table));
	save_item(NAME(m_row_low));
	save_item(NAME(m_rows));
	save_item(NAME(m_row_colors));
	save_item(NAME(m_pointer_shapes));
	save_item(NAME(m_sprites));
	save_item(NAME(m_sprites_commit));
	save_item(NAME(m_pairs));
	save_item(NAME(m_pair_count));
	save_item(NAME(m_probed));
	save_item(NAME(m_probe_bytes));
	save_item(NAME(m_display_wide));
	save_item(NAME(m_display_pointer_x));
	save_item(NAME(m_display_pointer_y));
	save_item(NAME(m_display_sprites));
	save_item(NAME(m_mcu_request));
	save_item(NAME(m_mcu_answer));
	save_item(NAME(m_mcu_request_length));
	save_item(NAME(m_mcu_answer_length));
	save_item(NAME(m_mcu_answer_read));
	save_item(NAME(m_mcu_busy));
	save_item(NAME(m_mcu_error));
	save_item(NAME(m_mcu_count));
	save_item(NAME(m_mcu_free));
	save_item(NAME(m_text_font16));
	save_item(NAME(m_ext_format));
	save_item(NAME(m_control));
	save_item(NAME(m_pixel_data));
	save_item(NAME(m_pixel_pointer));
	save_item(NAME(m_reg_index));
	save_item(NAME(m_reg_wide));
	save_item(NAME(m_reg_palette_low));
	save_item(NAME(m_cursor_col));
	save_item(NAME(m_cursor_row));
	save_item(NAME(m_cursor_ctl));
	save_item(NAME(m_scroll_origin));
	save_item(NAME(m_display_scroll_origin));
	save_item(NAME(m_display_cursor_col));
	save_item(NAME(m_display_cursor_row));
	save_item(NAME(m_display_cursor_ctl));
	save_item(NAME(m_cell_col));
	save_item(NAME(m_cell_row));
	save_item(NAME(m_cell_bytes));
	save_item(NAME(m_last_cell));
	save_item(NAME(m_row_map));
	save_item(NAME(m_fill_count));
	save_item(NAME(m_palette));
	save_item(NAME(m_write_dropped));
	save_item(NAME(m_blitter_packet_mode));
	save_item(NAME(m_blitter_error));
	save_item(NAME(m_blitter_packet_index));
	save_item(NAME(m_blitter_packet));
	save_item(NAME(m_doc_control));
	save_item(NAME(m_doc_data));
	save_item(NAME(m_doc_address));
	save_item(NAME(m_extension_access));
	save_item(NAME(m_unlock_state));
	save_item(NAME(m_display_control));
	save_item(NAME(m_switches.newvideo));
	save_item(NAME(m_switches.border));
	save_item(NAME(m_switches.text_color));
	save_item(NAME(m_switches.text));
	save_item(NAME(m_switches.mixed));
	save_item(NAME(m_switches.page2));
	save_item(NAME(m_switches.store80));
	save_item(NAME(m_switches.col80));
	save_item(NAME(m_switches.altchar));
	save_item(NAME(m_display_switches.newvideo));
	save_item(NAME(m_display_switches.border));
	save_item(NAME(m_display_switches.text_color));
	save_item(NAME(m_display_switches.text));
	save_item(NAME(m_display_switches.mixed));
	save_item(NAME(m_display_switches.page2));
	save_item(NAME(m_display_switches.store80));
	save_item(NAME(m_display_switches.col80));
	save_item(NAME(m_display_switches.altchar));
}


// What the FPGA's program begins with.
void a2bus_a2fpga_device::power_on()
{
	// The font starts as the character set with every row doubled.
	for (unsigned i = 0; i < m_text_font16.size(); i++)
		m_text_font16[i] = m_character_set[((i >> 4) << 3) | ((i & 0x0f) >> 1)];

	for (u16 index = 0; index < 256; index++)
	{
		const u8 value = index;
		const u8 red = ((value >> 4) & 0x0e) | BIT(value, 7);
		const u8 green = ((value >> 1) & 0x0e) | BIT(value, 4);
		const u8 blue = ((value & 0x03) << 2) | (value & 0x03);
		m_palette[index] = (red << 8) | (green << 4) | blue;
	}
}


void a2bus_a2fpga_device::device_reset()
{
	reset_registers();
}


void a2bus_a2fpga_device::reset_from_bus()
{
	reset_registers();
}


void a2bus_a2fpga_device::reset_registers()
{
	m_control = 0x48;
	m_ext_format = 0;
	m_pixel_data = 0;
	m_pixel_pointer = 0;
	m_reg_index = 0;
	m_reg_wide = false;
	m_reg_palette_low = 0;
	m_cursor_col = 0;
	m_cursor_row = 0;
	m_cursor_ctl = 0;
	m_scroll_origin = 0;
	m_cell_col = 0;
	m_cell_row = 0;
	m_cell_bytes.fill(0);
	m_last_cell = 0;
	m_fill_count = 0;
	for (int n = 0; n < 64; n++)
		m_row_map[n] = u8(n);
	m_over = over();
	m_wide = false;
	m_pointer_bytes.fill(0);
	m_pointer_x = m_pointer_y = 0;
	m_scroll_bytes.fill(0);
	m_mcu_request_length = 0;
	m_mcu_answer_length = 0;
	m_mcu_answer_read = 0;
	m_mcu_busy = false;
	m_mcu_error = false;
	if (m_mcu_timer)
		m_mcu_timer->adjust(attotime::never);
	m_sd_mode = 0;
	m_write_dropped = false;
	m_blitter_packet_mode = false;
	m_blitter_error = false;
	m_blitter_packet_index = 0;
	m_blitter_packet.fill(0);
	m_doc_control = 0x0f;
	m_doc_data = 0;
	m_doc_address = 0;
	m_doc->set_output_gain(ALL_OUTPUTS, 1.0);
	m_extension_access = false;
	m_unlock_state = 0;
	if (m_guard_timer)
		m_guard_timer->adjust(attotime::never);
	// Apple Reset leaves the colors as they are.
	const u8 border = m_switches.border;
	const u8 text_color = m_switches.text_color;
	m_switches = switches();
	m_switches.border = border;
	m_switches.text_color = text_color;

	m_display_control = m_control;
	m_display_over = m_over;
	m_display_wide = m_wide;
	m_display_scroll_origin = m_scroll_origin;
	m_display_cursor_col = m_cursor_col;
	m_display_cursor_row = m_cursor_row;
	m_display_cursor_ctl = m_cursor_ctl;
	m_display_switches = m_switches;
}


void a2bus_a2fpga_device::doc_map(address_map &map)
{
	map(0x00000, 0x1ffff).ram().share(m_docram);
}


u8 a2bus_a2fpga_device::read_doc_data()
{
	if (machine().side_effects_disabled())
		return m_doc_data;

	if (BIT(m_doc_control, 6))
	{
		const u32 address =
				(u32(BIT(m_doc_control, 4)) << 16) | m_doc_address;
		m_doc_data = m_docram[address];
	}
	else
	{
		m_doc_data = m_doc->read(m_doc_address & 0xff);
	}

	if (BIT(m_doc_control, 5))
		m_doc_address++;

	return m_doc_data;
}


void a2bus_a2fpga_device::write_doc_data(u8 data)
{
	m_doc_data = data;

	if (BIT(m_doc_control, 6))
	{
		const u32 address =
				(u32(BIT(m_doc_control, 4)) << 16) | m_doc_address;
		m_docram[address] = data;
	}
	else
	{
		m_doc->write(m_doc_address & 0xff, data);
	}

	if (BIT(m_doc_control, 5))
		m_doc_address++;
}


void a2bus_a2fpga_device::install_bus_observers()
{
	if (slotno() != 3)
	{
		logerror(
				"%s: the IIgs's screen is available only in slot 3\n",
				tag());
		return;
	}

	// Only a IIgs has the banks below; a II, II+ or IIe has a 16-bit bus, where
	// a tap outside the space is a fatal error.
	address_space &space = a2bus().program_space();
	if (space.addrmask() < 0xe19fff)
	{
		logerror("%s: not a IIgs: its screen is not available\n", tag());
		return;
	}

	// The soft switches, in every bank that has them.
	constexpr offs_t BANKS[4] = { 0x000000, 0x010000, 0xe00000, 0xe10000 };
	for (int n = 0; n < 4; n++)
	{
		m_switch_write_taps[n] = space.install_write_tap(
				BANKS[n] + 0xc000, BANKS[n] + 0xc068,
				"a2fpga_switch_w",
				[this](offs_t address, u8 &data, u8 mem_mask)
				{
					if (mem_mask)
						observe_switch(address, data, true);
				},
				&m_switch_write_taps[n]);
		m_switch_read_taps[n] = space.install_read_tap(
				BANKS[n] + 0xc050, BANKS[n] + 0xc057,
				"a2fpga_switch_r",
				[this](offs_t address, u8 &, u8 mem_mask)
				{
					if (mem_mask && !machine().side_effects_disabled())
						observe_switch(address, 0, false);
				},
				&m_switch_read_taps[n]);
	}
}


u8 a2bus_a2fpga_device::read_register_file()
{
	switch (m_reg_index)
	{
	case REG_CURSOR_COL: return m_cursor_col;
	case REG_CURSOR_ROW: return m_cursor_row;
	case REG_CURSOR_CTL: return m_cursor_ctl;
	case REG_SCROLL_ORIGIN: return m_scroll_origin;
	case REG_CELL_COL: return m_cell_col;
	case REG_CELL_ROW: return m_cell_row;
	case REG_EXT_FORMAT: return m_ext_format;
	case REG_FILL_LO: return u8(m_fill_count);
	case REG_FILL_HI: return u8(m_fill_count >> 8);
	case REG_TEXT_OVER: return m_over.text;
	case REG_POINTER_CTL: return m_over.pointer;
	case REG_STREAM_TARGET: return m_over.stream;
	case REG_PLACE_FROM: return m_over.place_from;
	case REG_PLACE_TO: return m_over.place_to;
	case REG_HITS: return m_pair_count;
	case REG_HITS + 1: return u8(m_probed);
	case REG_HITS + 2: return (m_probed >> 8) & 3;
	case REG_LAYERS: return m_over.layers;
	case REG_PAGE_CTL: return m_over.page_ctl;
	case REG_CELLS: return m_over.cells;
	case REG_LINES: return m_over.lines;
	case REG_LIVE: return m_over.live;
	case REG_WIRES: return m_over.wires;
	case REG_CELL_B0:
	case REG_CELL_B0 + 1:
	case REG_CELL_B0 + 2:
		return m_cell_bytes[m_reg_index - REG_CELL_B0];
	default:
		if ((m_reg_index & 0xfff0) == 0x0500)
			return sd_read_register(m_reg_index & 0x0f);
		if ((m_reg_index & 0xffc0) == REG_ROW_MAP)
			return m_row_map[m_reg_index & 0x3f];
		if ((m_reg_index & 0xfe00) == REG_PAIRS)
			return m_pairs[m_reg_index & 0x01ff];
		return (m_reg_index < 0x100) ? identity_byte(m_reg_index) : 0x00;
	}
}


void a2bus_a2fpga_device::write_register_file(u8 data)
{
	if ((m_reg_index & 0xfff0) == 0x0500)
	{
		sd_write_register(m_reg_index & 0x0f, data);
		return;
	}
	switch (m_reg_index)
	{
	case REG_CURSOR_COL: m_cursor_col = data; break;
	case REG_CURSOR_ROW: m_cursor_row = data; break;
	case REG_CURSOR_CTL: m_cursor_ctl = data & 0x07; break;
	case REG_SCROLL_ORIGIN: m_scroll_origin = data; break;
	case REG_CELL_COL: m_cell_col = data; break;
	case REG_CELL_ROW: m_cell_row = data; break;
	case REG_EXT_FORMAT: m_ext_format = data; break;
	case REG_FILL_LO: m_fill_count = (m_fill_count & 0xff00) | data; break;
	case REG_FILL_HI:
		m_fill_count = (m_fill_count & 0x00ff) | (u16(data) << 8);
		fill_cells();
		break;
	case REG_TEXT_OVER: m_over.text = data & 0x07; break;
	case REG_STREAM_TARGET: m_over.stream = data & 0x0f; break;
	case REG_PLACE_FROM: m_over.place_from = data; break;
	case REG_PLACE_TO: m_over.place_to = data; break;
	case REG_PROBE + 3:
		m_over.probe_x = m_probe_bytes[0] | ((m_probe_bytes[1] & 7) << 8);
		m_over.probe_y = m_probe_bytes[2] | ((data & 3) << 8);
		break;
	case REG_POINTER_CTL:
		// 12 bits, signed.
		m_pointer_x = s16((m_pointer_bytes[0] | (m_pointer_bytes[1] << 8)) << 4) >> 4;
		m_pointer_y = s16((m_pointer_bytes[2] | (m_pointer_bytes[3] << 8)) << 4) >> 4;
		m_over.pointer = data & 0x03;
		break;
	case REG_LAYERS:
		for (int n = 0; n < 4; n++)
			m_over.scroll[n] = (m_scroll_bytes[2 * n] | (m_scroll_bytes[2 * n + 1] << 8)) & 0x3ff;
		m_over.layers = data & 0x3f;
		break;
	case REG_SPRITES: m_sprites_commit = true; break;
	case REG_CELLS:
		m_over.places = m_cell_places;
		m_over.cells = data & 0x07;
		break;
	case REG_LINES:
		m_over.line_at = m_line_at;
		m_over.lines = data & 0x0f;
		break;
	case REG_LIVE: m_over.live = data & 0x01; break;
	case REG_LIVE_EDGE: m_over.edge_cell = data; break;
	case REG_WIRES: m_over.wires = data & 0x01; break;
	case REG_PAGE_CTL:
		m_over.page_at = m_page_at;
		m_over.page_ctl = data;
		break;
	case REG_WAVE: case REG_WAVE + 1: case REG_WAVE + 2: case REG_WAVE + 3: case REG_WAVE + 4:
		m_over.wave[m_reg_index - REG_WAVE] = data;
		break;
	case REG_CELL_B0:
	case REG_CELL_B0 + 1:
	case REG_CELL_B0 + 2:
		m_cell_bytes[m_reg_index - REG_CELL_B0] = data;
		break;
	case REG_CELL_B3:
		m_last_cell = m_cell_bytes[0] |
				(u32(m_cell_bytes[1]) << 8) |
				(u32(m_cell_bytes[2]) << 16) |
				(u32(data) << 24);
		write_cell(m_last_cell);
		if (m_cell_col != 0xff)   // saturate: never wrap back into the grid
			m_cell_col++;
		break;
	default:
		if ((m_reg_index & 0xffc0) == REG_ROW_MAP)
			m_row_map[m_reg_index & 0x3f] = data & 0x3f;
		else if ((m_reg_index & 0xfe00) == 0x0200)
		{
			if (!BIT(m_reg_index, 0))
				m_reg_palette_low = data;
			else
				m_palette[(m_reg_index >> 1) & 0xff] =
						(u16(data & 0x0f) << 8) | m_reg_palette_low;
		}
		else if ((m_reg_index & 0xfffc) == REG_POINTER_X)
			m_pointer_bytes[m_reg_index & 3] = data;
		else if ((m_reg_index & 0xfff8) == REG_SCROLLS)
			m_scroll_bytes[m_reg_index & 7] = data;
		else if ((m_reg_index >= REG_CELL_PLACES) && (m_reg_index < REG_CELLS))
			m_cell_places[m_reg_index - REG_CELL_PLACES] = data;
		else if ((m_reg_index >= REG_PAGE_AT) && (m_reg_index < REG_PAGE_CTL))
			m_page_at[m_reg_index - REG_PAGE_AT] = data;
		else if ((m_reg_index & 0xff00) == REG_COLOR_TABLE)
			m_color_table[m_reg_index & 0xff] = data;
		else if ((m_reg_index & 0xff80) == REG_MATERIALS)
			m_living.mat[m_reg_index & 0x7f] = data;
		else if ((m_reg_index & 0xff00) == REG_REACTIONS)
			m_living.react[m_reg_index & 0xff] = data;
		else if ((m_reg_index & 0xff80) == REG_SOURCES)
			m_living.emit[m_reg_index & 0x7f] = data;
		else if ((m_reg_index & 0xff00) == REG_WIRE_TABLE)
			m_wires.table[m_reg_index & 0xff] = data;
		else if ((m_reg_index & 0xfffc) == REG_LINE_AT)
			m_line_at[m_reg_index & 3] = data;
		else if ((m_reg_index & 0xfc00) == REG_ROW_COLORS)
		{
			if (BIT(m_reg_index, 0))
				m_row_colors[(m_reg_index >> 1) & 0x1ff] = m_row_low[0] | ((data & 0x0f) << 8);
			else
				m_row_low[0] = data;
		}
		else if ((m_reg_index & 0xf000) == REG_ROWS)
		{
			const unsigned n = m_reg_index & 7;
			if (n < 5)
				m_row_low[n] = data;
			else if (n == 5)
			{
				u8 *const row = &m_rows[((m_reg_index >> 3) & 0x1ff) * 6];
				std::copy(m_row_low.begin(), m_row_low.end(), row);
				row[5] = data;
			}
		}
		else if ((m_reg_index & 0xf800) == 0x0800)
			m_pointer_shapes[m_reg_index & 0x07ff] = data;
		else if ((m_reg_index & 0xf800) == 0x3000)
			m_sprites[m_reg_index & 0x07ff] = data;
		else if ((m_reg_index & 0xfffc) == REG_PROBE)
			m_probe_bytes[m_reg_index & 3] = data;
		else if ((m_reg_index & 0xf000) == 0x2000)
		{
			// $2000-$2FFF: the font, glyph*16 + row.  A visible bitmap row,
			// leftmost pixel in bit 7, stored active-low with the leftmost
			// pixel in bit 0.
			m_text_font16[m_reg_index & 0x0fff] = u8(~bitswap<8>(data,
					0, 1, 2, 3, 4, 5, 6, 7));
		}
		break;
	}
}


// Single-cell write: (CELL_COL, CELL_ROW) on screen, mapped through the
// scroll ring using the latest written origin, into the draw page.
void a2bus_a2fpga_device::write_cell(u32 cell)
{
	const u16 columns = text_open() ? TEXT_COLUMNS : 0;
	const u8 rows = TEXT_ROWS;
	if ((m_cell_col >= columns) || (m_cell_row >= rows))
	{
		m_write_dropped = true;
		return;
	}
	const u8 row = map_row(text_ring_row(rows, m_cell_row, m_scroll_origin));
	const u32 offset =
			text_draw_page() +
			4 * (u32(row) * columns + m_cell_col);
	for (int i = 0; i < 4; i++)
		m_sdram[offset + i] = u8(cell >> (8 * i));
}


// Cell fill (enhanced_text_cell_fill.sv): m_fill_count copies of the last
// stored cell from (CELL_COL, CELL_ROW) on, across row ends, clipped at the
// last row.  The gateware's runs while status bit 0 is held; this one is done
// before the write returns, so the bit never shows it.  CELL_COL is left as
// it was, as the gateware leaves it.
void a2bus_a2fpga_device::fill_cells()
{
	const u16 columns = text_open() ? TEXT_COLUMNS : 0;
	const u8 rows = TEXT_ROWS;
	unsigned col = m_cell_col, row = m_cell_row;
	if (!BIT(m_control, 7) || (col >= columns) || (row >= rows))
		return;
	for (unsigned left = m_fill_count; left > 0; left--)
	{
		const u8 ring = map_row(text_ring_row(rows, u8(row), m_scroll_origin));
		const u32 offset =
				text_draw_page() +
				4 * (u32(ring) * columns + col);
		for (int i = 0; i < 4; i++)
			m_sdram[offset + i] = u8(m_last_cell >> (8 * i));
		if (++col == columns)
		{
			col = 0;
			if (++row == rows)
				break;
		}
	}
}


u8 a2bus_a2fpga_device::read_c0nx(u8 offset)
{
	if (m_dark)
		return machine().side_effects_disabled() ? 0xff : u8(machine().rand());
	if (m_extension_access && ((m_sd_mode & 3) != 0) && ((offset & 0x0e) == 0x02))
		return machine().side_effects_disabled() ? 0xff : sd_port_read();
	if (!m_extension_access)
	{
		const int signature = locked_signature(offset & 0x0f);
		return (signature < 0) ? 0xff : u8(signature);
	}

	switch (offset & 0x0f)
	{
	case 0x0:
		return m_control;

	case 0x1:
	{
		if (m_mcu_answer_read >= m_mcu_answer_length)
			return 0;
		const u8 data = m_mcu_answer[m_mcu_answer_read];
		if (!machine().side_effects_disabled())
			m_mcu_answer_read++;
		return data;
	}

	case 0x2:
		return m_pixel_data;

	case 0x3:
		return m_pixel_pointer;

	case 0x4:
		return m_pixel_pointer >> 8;

	case 0x5:
		// The far end is always there.
		if (u8 event[8]; !machine().side_effects_disabled() && m_mcu_events.size() < 8 &&
				port_event(event, machine().time().as_ticks(1000)))
			m_mcu_events.push_back(std::to_array(event));
		return 0x41 |
				(m_mcu_events.empty() ? 0x00 : 0x08) |
				((m_mcu_answer_read < m_mcu_answer_length) ? 0x80 : 0x00) |
				(m_mcu_busy ? 0x20 : 0x00) |
				(m_mcu_error ? 0x10 : 0x00);

	case 0xf:
	{
		if (m_mcu_events.empty())
			return 0;
		const u8 data = m_mcu_events.front()[m_mcu_event_read];
		if (!machine().side_effects_disabled())
			m_mcu_event_read = (m_mcu_event_read + 1) & 7;
		return data;
	}

	case 0x6:
		if (text_format())
			return BIT(m_pixel_pointer, 16);
		if (m_blitter_packet_mode)
			return 0x80 |
					(m_blitter_error ? 0x20 : 0x00) |
					m_blitter_packet_index;
		return (m_pixel_pointer >> 16) & 0x0f;

	case 0x7:
		return m_reg_index;

	case 0x8:
		// MAME completes sound-RAM reads synchronously, so the hardware's
		// asynchronous busy flag is always clear.
		return m_doc_control & 0x7f;

	case 0x9:
		return read_doc_data();

	case 0xa:
		return m_doc_address;

	case 0xb:
		return m_doc_address >> 8;

	case 0xc:
		return (m_reg_index >> 8) | (m_reg_wide ? 0x40 : 0x00);

	case 0xd:
	{
		const u8 data = read_register_file();
		if (!machine().side_effects_disabled())
			m_reg_index = next_reg_index(m_reg_index);
		return data;
	}

	case 0xe:
		return (m_blitter_error ? 0x10 : 0x00) |
				(m_blitter_packet_mode ? 0x08 : 0x00) |
				(m_screen->vblank() ? 0x04 : 0x00) |
				(m_write_dropped ? 0x02 : 0x00);

	default:
		return 0xff;
	}
}


void a2bus_a2fpga_device::write_c0nx(u8 offset, u8 data)
{
	if (m_dark)
		return;
	if (m_extension_access && ((m_sd_mode & 3) != 0) && ((offset & 0x0e) == 0x02))
	{
		sd_port_write(data);
		return;
	}
	const u8 register_index = offset & 0x0f;
	if (!m_extension_access)
	{
		if (register_index == 0x0e)
			write_guard(data);
		return;
	}

	switch (register_index)
	{
	case 0x0:
	{
		const u8 previous = m_control;
		const bool previous_wide = m_wide;
		m_control = control_valid(data, m_ext_format) ? data : 0x48;
		m_wide = ((m_control & 7) == MODE_EXTENDED) && (m_ext_format == EXT_PIXELS_720P);
		if (((previous ^ m_control) & 0x87) || (previous_wide != m_wide))
		{
			m_over = over();
			m_scroll_bytes.fill(0);
			m_cell_places.fill(0);
			m_line_at.fill(0);
			m_blitter_packet_mode = false;
		}
		break;
	}

	case 0x1:
		if (!m_mcu_busy && (m_mcu_request_length < m_mcu_request.size()))
			m_mcu_request[m_mcu_request_length++] = data;
		break;

	case 0x5:
		if (BIT(data, 1))
		{
			m_mcu_request_length = m_mcu_answer_length = m_mcu_answer_read = 0;
			m_mcu_busy = false;
			m_mcu_error = false;
			m_mcu_timer->adjust(attotime::never);
		}
		else if (BIT(data, 0))
			mcu_send();
		if (BIT(data, 2) && !m_mcu_events.empty())
		{
			m_mcu_events.pop_front();
			m_mcu_event_read = 0;
		}
		break;

	case 0x2:
		write_stream_byte(data);
		break;

	case 0x3:
		m_pixel_pointer =
				(m_pixel_pointer & 0xfff00) | data;
		break;

	case 0x4:
		m_pixel_pointer =
				(m_pixel_pointer & 0xf00ff) | (u32(data) << 8);
		break;

	case 0x6:
		if (text_format())
		{
			m_pixel_pointer =
					(m_pixel_pointer & 0x0ffff) |
					(u32(BIT(data, 0)) << 16);
		}
		else if (BIT(data, 7))
		{
			const bool start_command =
					m_blitter_packet_mode && BIT(data, 6);
			m_blitter_packet_mode = true;
			if (data == 0x80)
				m_blitter_packet_index = 0;
			if (start_command)
				execute_blitter(data);
		}
		else
		{
			m_blitter_packet_mode = false;
			m_pixel_pointer =
					(m_pixel_pointer & 0x0ffff) |
					(u32(data & 0x0f) << 16);
		}
		break;

	case 0x7:
		m_reg_index = (m_reg_index & 0xff00) | data;
		m_reg_wide = false;
		break;

	case 0x8:
		m_doc_control = data & 0x7f;
		m_doc->set_output_gain(
				ALL_OUTPUTS,
				float(m_doc_control & 0x0f) / 15.0f);
		break;

	case 0x9:
		write_doc_data(data);
		break;

	case 0xa:
		m_doc_address = (m_doc_address & 0xff00) | data;
		break;

	case 0xb:
		m_doc_address = (m_doc_address & 0x00ff) | (u16(data) << 8);
		break;

	case 0xc:
		// Index bit 14 is the wide port: data here too, until $C0B7 is written.
		if (!m_reg_wide)
		{
			m_reg_index = (m_reg_index & 0x00ff) | (u16(data & 0xbf) << 8);
			m_reg_wide = BIT(data, 6);
			break;
		}
		[[fallthrough]];

	case 0xd:
		write_register_file(data);
		m_reg_index = next_reg_index(m_reg_index);
		break;

	case 0xe:
		if (BIT(data, 0))
		{
			m_write_dropped = false;
			m_blitter_error = false;
		}
		break;

	default:
		break;
	}

	// An unlocked zero closes the extension window.
	if ((register_index == 0x0e) && !data)
	{
		m_extension_access = false;
		m_unlock_state = 0;
		m_guard_timer->adjust(attotime::never);
	}
}


void a2bus_a2fpga_device::write_guard(u8 data)
{
	switch (m_unlock_state)
	{
	case 0:
		m_unlock_state = (data == 0xa2) ? 1 : 0;
		break;

	case 1:
		if (data == 0x5a)
			m_unlock_state = 2;
		else
			m_unlock_state = (data == 0xa2) ? 1 : 0;
		break;

	case 2:
		if (data == 0xc3)
		{
			m_extension_access = true;
			m_unlock_state = 0;
		}
		else
		{
			m_unlock_state = (data == 0xa2) ? 1 : 0;
		}
		break;

	default:
		m_unlock_state = 0;
		break;
	}

	if (m_extension_access || !m_unlock_state)
	{
		m_guard_timer->adjust(attotime::never);
	}
	else
	{
		m_guard_timer->adjust(attotime::from_ticks(
				EXTENSION_UNLOCK_TIMEOUT_CYCLES,
				EXTENSION_LOGIC_CLOCK));
	}
}


TIMER_CALLBACK_MEMBER(a2bus_a2fpga_device::guard_timeout)
{
	if (!m_extension_access)
		m_unlock_state = 0;
}


void a2bus_a2fpga_device::write_stream_byte(u8 data)
{
	m_pixel_data = data;

	if (!text_format() && m_blitter_packet_mode)
	{
		if (m_blitter_packet_index < BLITTER_PACKET_BYTES)
		{
			m_blitter_packet[m_blitter_packet_index] = data;
			m_blitter_packet_index++;
		}
		else
		{
			m_blitter_error = true;
		}
		return;
	}

	const auto [base, last_byte] = stream_target();
	if (BIT(m_control, 7) && (m_pixel_pointer <= last_byte))
		m_sdram[(base + m_pixel_pointer) % SDRAM_BYTES] = data;

	if (BIT(m_control, 3) && (m_pixel_pointer < last_byte))
		m_pixel_pointer++;
}


std::pair<u32, u32> a2bus_a2fpga_device::stream_target() const
{
	if (text_format())
		return { text_draw_page(), TEXT_COLUMNS * TEXT_ROWS * 4 - 1 };
	switch (m_over.stream)
	{
	case 0: return { pixel_page(BIT(m_control, 4)), (m_wide ? 1280 * 720 : 640 * 360) - 1 };
	case 1: return { TILES, 2048 * 256 - 1 };
	case 2: return { MAP_A, 64 * 64 * 2 - 1 };
	case 4: return { CELL_MAPS, 3 * CELL_MAP_BYTES - 1 };
	case 6: return { TILES2, 2048 * 256 - 1 };
	case 5: return { CELLS, 1024 * 1024 - 1 };
	case 7: return { LIVE_CELLS, LIVE_W * LIVE_H - 1 };
	case 8: return { m_over.place_to * MOVABLE_STEP, MOVABLE_BYTES - 1 };
	default: return { (m_over.stream & 1) ? MAP_B : MAP_A, 64 * 64 * 2 - 1 };
	}
}


// The request goes out, the far end works, and the answer is read back: at
// 2,000,000 baud a byte is 5 us, and a frame has 5 more than its payload.  If no
// answer comes the card waits 10 s for it and says so.
// Sound from the microcontroller, as card_sound.sv has it: it begins when there is
// enough and goes on until there is none.
void a2bus_a2fpga_device::sound_stream_update(sound_stream &stream)
{
	for (int i = 0; i < stream.samples(); i++)
	{
		if (m_mcu_block_at >= MP3_BLOCK)
		{
			if (!m_mcu_plays && a2fpga_mp3::mp3_begins())
			{
				m_mcu_plays = true;
				a2fpga_mp3::mp3_heard(1);
			}
			if (m_mcu_plays && a2fpga_mp3::mp3_block(m_mcu_block.data()))
				m_mcu_block_at = 0;
			else
			{
				m_mcu_plays = false;
				return;     // the rest is silence
			}
			while (a2fpga_mp3::mp3_work())
				;
		}
		const u8 *const p = &m_mcu_block[m_mcu_block_at];
		stream.put_int(0, i, s16(p[0] | (p[1] << 8)), 32768);
		stream.put_int(1, i, s16(p[2] | (p[3] << 8)), 32768);
		m_mcu_block_at += 4;
	}
}


// The request in m_mcu_request goes to cardmcud, and its answer is this card's.
size_t a2bus_a2fpga_device::mcu_tls()
{
	const auto all = [this] (auto &&f, u8 *p, size_t n)
	{
		while (n)
		{
			const ssize_t k = f(m_tls, p, n);
			if (k <= 0)
				return false;
			p += k;
			n -= size_t(k);
		}
		return true;
	};
	u8 size[2] = { u8(m_mcu_request_length), u8(m_mcu_request_length >> 8) };
	if (all(::write, size, 2) && all(::write, m_mcu_request.data(), m_mcu_request_length) && all(::read, size, 2))
	{
		const size_t length = size[0] | (size[1] << 8);
		if ((length <= m_mcu_answer.size()) && all(::read, m_mcu_answer.data(), length))
			return length;
	}
	return 0;
}


void a2bus_a2fpga_device::mcu_send()
{
	if (m_mcu_busy || !m_mcu_request_length)
		return;
	m_mcu_answer_length = m_mcu_answer_read = 0;
	m_mcu_busy = true;
	m_mcu_error = false;
	// A step of the world: 1,100,000 instructions was the most of 90 things.
	const bool step = (m_mcu_request_length > 3) && (m_mcu_request[1] == CARDMCU_PHSTEP);
	const bool sound = (m_mcu_request_length > 3) && (m_mcu_request[1] == CARDMCU_MPMORE);
	u32 work = step ? 5000 * (((m_mcu_request[3] >> 4) & 7) + 1) : 0;
	const bool after = sound || (step && BIT(m_mcu_request[3], 7));
	// What it did after its last answer may not be over.
	attotime wait = std::max(m_mcu_free - machine().time(), attotime::zero);
	m_mcu_stream->update();
	// Sound is before it on the wire, a block or two.
	if (m_mcu_plays)
		wait += attotime::from_usec(2600);
	size_t length = ((m_tls >= 0) && (m_mcu_request_length > 1) && ((m_mcu_request[1] & 0xfc) == 0xb4))
			? mcu_tls()
			: cardmcu_request(&m_mcu, m_mcu_request.data(),
				m_mcu_request_length, m_mcu_answer.data(), m_mcu_answer.size());
	// It goes on with the MP3 after the answer: 320,000 instructions a frame.
	while (sound && a2fpga_mp3::mp3_work())
		work += 4000;
	if (length && m_mcu_loss && !(++m_mcu_count % m_mcu_loss))
	{
		if (BIT(m_mcu_count / m_mcu_loss, 0))
			length = 0;
		else
			m_mcu_answer[length / 2] ^= 0x10;
	}
	m_mcu_timer->adjust(
			length
				? wait + attotime::from_usec((after ? 0 : work) + 5 * (m_mcu_request_length + length + 10))
				: attotime::from_seconds(10),
			s32(length));
	if (after)
		m_mcu_free = machine().time() + wait + attotime::from_usec(work + 5 * (m_mcu_request_length + length + 10));
	m_mcu_request_length = 0;
}


TIMER_CALLBACK_MEMBER(a2bus_a2fpga_device::mcu_answered)
{
	m_mcu_answer_length = u16(param);
	m_mcu_busy = false;
	m_mcu_error = !param;
}


// ---- the SD card ----

u8 a2bus_a2fpga_device::sd_read_register(u8 reg)
{
	switch (reg)
	{
	case 0: return m_sd_ctl;
	case 1: return m_sd_last;
	case 7:
		return ((m_sd_mode != 0) && !m_sd_error && sd_waits() ? 0x80 : 0x00) | (m_sd_error ? 0x40 : 0x00);
	case 8: return m_sd_error;
	case 9: return m_sd_count;
	default: return 0;
	}
}


void a2bus_a2fpga_device::sd_write_register(u8 reg, u8 data)
{
	const attotime now = machine().time();
	switch (reg)
	{
	case 0: m_sd_ctl = data & 0x1f; break;
	case 1: m_sd_last = sd_raw(data); break;
	case 2: case 3: case 4: case 5:
		m_sd_lba = (m_sd_lba & ~(0xff << (8 * (reg - 2)))) | (u32(data) << (8 * (reg - 2)));
		break;
	case 9: m_sd_count = data; break;
	case 6:
		m_sd_at = 0;
		m_sd_error = 0;
		m_sd_mode = data & 11;
		if (BIT(data, 3))
		{
			const attotime start = (m_sd_lba == m_sd_next) ? now : std::max(now, m_sd_ready) + attotime::from_usec(600);
			int done = 0;
			m_sd_next = ~0;
			do
			{
				if (m_sd_idle || (m_sd_lba >= m_sd_sectors))
				{
					m_sd_error = m_sd_sectors ? 2 : 1;
					break;
				}
				m_sd_file.seekg(std::streamoff(m_sd_lba) * 512);
				m_sd_file.read(m_sd_buffer.data(), 512);
				m_sd_file.clear();
				const auto [base, last_byte] = stream_target();
				for (int at = 0; at < 512; at += 4)
				{
					if (text_format() || !m_blitter_packet_mode)
					{
						if (BIT(m_control, 7) && (m_pixel_pointer <= last_byte))
							std::copy_n(&m_sd_buffer[at], 4, &m_sdram[(base + (m_pixel_pointer & ~3)) % SDRAM_BYTES]);
						if (BIT(m_control, 3) && ((m_pixel_pointer >> 2) != (last_byte >> 2)))
							m_pixel_pointer += 4;
					}
				}
				done++;
				m_sd_next = ++m_sd_lba;
			}
			while (--m_sd_count != 0);
			m_sd_ready = m_sd_ahead = start + attotime::from_usec(204 * done);
			break;
		}
		if (BIT(data, 0))
		{
			if (m_sd_idle || (m_sd_lba >= m_sd_sectors))
			{
				m_sd_error = m_sd_sectors ? 2 : 1;
				break;
			}
			if (m_sd_lba != m_sd_next)
				m_sd_ready = m_sd_ahead = std::max(now, m_sd_ready) + attotime::from_usec(600);
			else
				m_sd_ready = m_sd_ahead;
			m_sd_ahead = std::max(m_sd_ahead, now - attotime::from_usec(900)) + attotime::from_usec(300);
			m_sd_file.seekg(std::streamoff(m_sd_lba) * 512);
			m_sd_file.read(m_sd_buffer.data(), 512);
			m_sd_file.clear();
		}
		else if (BIT(data, 1))
		{
			if (m_sd_idle || (m_sd_lba >= m_sd_sectors))
				m_sd_error = m_sd_sectors ? 6 : 1;
			m_sd_next = ~0;
		}
		break;
	}
}


u8 a2bus_a2fpga_device::sd_port_read()
{
	const u8 data = (m_sd_mode == 1) ? u8(m_sd_buffer[m_sd_at]) : 0;
	if ((m_sd_mode == 1) && (++m_sd_at == 512))
	{
		m_sd_mode = 0;
		m_sd_next = m_sd_lba + 1;
	}
	return data;
}


void a2bus_a2fpga_device::sd_port_write(u8 data)
{
	if (m_sd_mode != 2)
		return;
	m_sd_buffer[m_sd_at] = char(data);
	if (++m_sd_at == 512)
	{
		m_sd_mode = 0;
		m_sd_ready = std::max(machine().time(), m_sd_ready) + attotime::from_usec(1000);
		m_sd_file.seekp(std::streamoff(m_sd_lba) * 512);
		m_sd_file.write(m_sd_buffer.data(), 512);
		m_sd_file.flush();
		m_sd_file.clear();
	}
}


// A byte to the card and the one that comes back for it: what a driver needs to start
// it up.  It takes every command for good.
u8 a2bus_a2fpga_device::sd_raw(u8 data)
{
	if (!m_sd_sectors || !BIT(m_sd_ctl, 0))
		return 0xff;
	u8 back = 0xff;
	if (!m_sd_answer.empty())
	{
		back = m_sd_answer.front();
		m_sd_answer.pop_front();
	}
	if ((m_sd_have == 0) && ((data & 0xc0) != 0x40))
		return back;
	m_sd_command[m_sd_have++] = data;
	if (m_sd_have < 6)
		return back;
	m_sd_have = 0;
	const u8 command = m_sd_command[0] & 0x3f;
	const bool app = std::exchange(m_sd_app, command == 55);
	m_sd_answer = { 0xff };
	const auto block = [this](std::initializer_list<u8> bytes)
	{
		m_sd_answer.push_back(0xff);
		m_sd_answer.push_back(0xfe);
		m_sd_answer.insert(m_sd_answer.end(), bytes);
		m_sd_answer.insert(m_sd_answer.end(), { 0, 0 });
	};
	switch (command)
	{
	case 0: m_sd_idle = true; m_sd_answer.push_back(1); break;
	case 8: m_sd_answer.insert(m_sd_answer.end(), { 1, 0, 0, 1, m_sd_command[4] }); break;
	case 41: if (app) m_sd_idle = false; m_sd_answer.push_back(app ? 0 : 4); break;
	case 58: m_sd_answer.insert(m_sd_answer.end(), { 0, 0xc0, 0xff, 0x80, 0 }); break;
	case 9:
	{
		const u32 size = m_sd_sectors / 1024 - 1;
		m_sd_answer.push_back(0);
		block({ 0x40, 0x0e, 0x00, 0x32, 0x5b, 0x59, 0x00, u8(size >> 16), u8(size >> 8), u8(size), 0x7f, 0x80, 0x0a, 0x40, 0x00, 0x01 });
		break;
	}
	case 10:
		m_sd_answer.push_back(0);
		block({ 0x00, 'M', 'E', 'M', 'A', 'M', 'E', 'S', 0x10, 0, 0, 0, 1, 0x01, 0xac, 0x01 });
		break;
	case 55: case 59: case 13: case 12: case 16: m_sd_answer.push_back(m_sd_idle ? 1 : 0); break;
	default: m_sd_answer.push_back(4); break;
	}
	return back;
}


// ---- new programs for the card ----

// The microcontroller has nothing to answer.
TIMER_CALLBACK_MEMBER(a2bus_a2fpga_device::update_tick)
{
	if (!m_mcu_busy)
		update_run(&m_update);
}


TIMER_CALLBACK_MEMBER(a2bus_a2fpga_device::light)
{
	m_dark = false;
	std::fill_n(m_sdram.get(), SDRAM_BYTES, 0);
	power_on();
	reset_registers();
}


// update.c's work is done in no time, and the card is dark afterwards for as long as
// it would have taken.
const update_io a2bus_a2fpga_device::UPDATE_IO = {
	nullptr,
	[](void *d) -> uint32_t { return self(d).machine().time().as_ticks(1000); },
	[](void *, uint32_t) { },
	[](void *d, uint32_t at, uint8_t *p, size_t n) -> int
	{
		std::copy_n(&self(d).m_mcu_flash[at], n, p);
		return 0;
	},
	[](void *d, uint32_t at, size_t n) -> int
	{
		if (!update_may(at, n))
			return -1;
		std::fill_n(&self(d).m_mcu_flash[at], n, 0xff);
		return 0;
	},
	[](void *d, uint32_t at, const uint8_t *p, size_t n) -> int
	{
		if (!update_may(at, n))
			return -1;
		for (size_t k = 0; k < n; k++)
			self(d).m_mcu_flash[at + k] &= p[k];
		return 0;
	},
	[](void *) -> uint32_t { return UPDATE_OWN; },
	[](void *d, uint32_t size) -> int
	{
		std::copy_n(&self(d).m_mcu_flash[UPDATE_STAGE], size, &self(d).m_mcu_flash[UPDATE_OWN]);
		return 0;
	},
	[](void *, int) { },
	[](void *) -> uint32_t { return GOWIN_ID; },
	[](void *d) -> int { return !self(d).fpga_marked("NOLOAD"); },
	[](void *d) -> int
	{
		self(d).m_dark = true;
		self(d).m_light_timer->adjust(attotime::never);
		return 0;
	},
	[](void *d) -> int
	{
		if (self(d).fpga_marked("NOLOAD"))
			return -1;
		if (!self(d).fpga_marked("SILENT"))
			self(d).m_light_timer->adjust(attotime::from_seconds(30));
		return 0;
	},
	[](void *d) -> int { return self(d).fpga_marked("NOLOAD") ? -1 : 0; },
	[](void *d, uint32_t at, uint8_t *p, size_t n) -> int
	{
		std::copy_n(&self(d).m_fpga_flash[at], n, p);
		return 0;
	},
	[](void *d, uint32_t at) -> int
	{
		std::fill_n(&self(d).m_fpga_flash[at & ~0xffff], 0x10000, 0xff);
		return 0;
	},
	[](void *d, uint32_t at, const uint8_t *p, size_t n) -> int
	{
		for (size_t k = 0; k < n; k++)
			self(d).m_fpga_flash[at + k] &= p[k];
		return 0;
	},
};


// For trying programs out: these numbers can be guessed, unlike the card's.
int a2bus_a2fpga_device::mcu_random(void *device, u8 *data, size_t length)
{
	while (length--)
		*data++ = u8(static_cast<a2bus_a2fpga_device *>(device)->machine().rand());
	return 0;
}


void a2bus_a2fpga_device::execute_blitter(u8 command)
{
	const auto packet_word =
			[this](u8 offset)
			{
				return u16(m_blitter_packet[offset]) |
						(u16(m_blitter_packet[offset + 1]) << 8);
			};

	const u16 destination_x = packet_word(0);
	const bool to_movable = BIT(packet_word(2), 15);
	const u16 destination_y = packet_word(2) & 0x7fff;
	const u16 width = packet_word(4);
	const u16 height = packet_word(6);
	const u16 source_x = packet_word(8);
	const bool from_movable = BIT(packet_word(10), 15);
	const u16 source_y = packet_word(10) & 0x7fff;
	const u8 color_key = m_blitter_packet[12];
	const u8 operation = command & 0x0f;
	const bool copy =
			(operation == BLITTER_COPY) ||
			(operation == BLITTER_TRANSPARENT_COPY) ||
			(operation == BLITTER_TABLE_COPY);
	const bool valid_operation =
			(operation == BLITTER_FILL) || copy;
	const u32 stride = m_wide ? 1280 : 640;
	const u32 lines = m_wide ? 720 : 360;
	const u32 movable_lines = m_wide ? 819 : 1024;
	const u32 from_page = from_movable ? m_over.place_from * MOVABLE_STEP : pixel_page(BIT(command, 4));
	const u32 to_page = to_movable ? m_over.place_to * MOVABLE_STEP : pixel_page(BIT(command, 5));
	const bool valid_destination =
			width &&
			height &&
			(u32(destination_x) + width <= stride) &&
			(u32(destination_y) + height <= (to_movable ? movable_lines : lines));
	const bool valid_source =
			!copy ||
			((u32(source_x) + width <= stride) &&
			 (u32(source_y) + height <= (from_movable ? movable_lines : lines)));

	if ((m_blitter_packet_index != BLITTER_PACKET_BYTES) ||
			!valid_operation ||
			!valid_destination ||
			!valid_source ||
			!BIT(m_control, 7) || text_format())
	{
		m_blitter_error = true;
		return;
	}

	// A row at a time through a buffer, from the bottom when a rectangle moves
	// down its own page.
	const bool upward = copy && (from_movable == to_movable) &&
			(from_page == to_page) && (destination_y > source_y);
	std::array<u8, 1280> line;
	line.fill(color_key);
	for (unsigned n = 0; n < height; n++)
	{
		const u32 row = upward ? (height - 1 - n) : n;
		if (copy)
			for (unsigned x = 0; x < width; x++)
				line[x] = m_sdram[(from_page + (source_y + row) * stride + source_x + x) % SDRAM_BYTES];
		if (operation == BLITTER_TABLE_COPY)
			for (unsigned x = 0; x < width; x++)
				line[x] = m_color_table[line[x]];
		const u32 destination = to_page + (destination_y + row) * stride + destination_x;
		for (unsigned x = 0; x < width; x++)
			if ((operation != BLITTER_TRANSPARENT_COPY) || (line[x] != color_key))
				m_sdram[(destination + x) % SDRAM_BYTES] = line[x];
	}
}


void a2bus_a2fpga_device::observe_switch(
		offs_t address,
		u8 data,
		bool write)
{
	const u16 offset = u16(address);
	switch (offset)
	{
	case 0xc050: case 0xc051: m_switches.text = BIT(offset, 0); return;
	case 0xc052: case 0xc053: m_switches.mixed = BIT(offset, 0); return;
	case 0xc054: case 0xc055: m_switches.page2 = BIT(offset, 0); return;
	default: break;
	}
	if (!write)
		return;
	switch (offset)
	{
	case 0xc000: case 0xc001: m_switches.store80 = BIT(offset, 0); break;
	case 0xc00c: case 0xc00d: m_switches.col80 = BIT(offset, 0); break;
	case 0xc00e: case 0xc00f: m_switches.altchar = BIT(offset, 0); break;
	case 0xc022: m_switches.text_color = data; break;
	case 0xc029: m_switches.newvideo = data; break;
	case 0xc034: m_switches.border = data & 0x0f; break;
	case 0xc068: m_switches.page2 = BIT(data, 6); break;
	default: break;
	}
}


void a2bus_a2fpga_device::vblank_w(int state)
{
	if (state)
	{
		find_pairs();                   // of what has just been shown
		m_display_control = m_control;
		m_display_over = m_over;
		m_display_wide = m_wide;
		m_display_pointer_x = m_pointer_x;
		m_display_pointer_y = m_pointer_y;
		if (m_sprites_commit)
			m_display_sprites = m_sprites;
		m_sprites_commit = false;
		m_display_scroll_origin = m_scroll_origin;
		m_display_cursor_col = m_cursor_col;
		m_display_cursor_row = m_cursor_row;
		m_display_cursor_ctl = m_cursor_ctl;
		m_display_switches = m_switches;

		// What the sound comes to, and then the living layer's four steps.
		const bool on = BIT(m_control, 7);
		wires_frame(&m_wires, on && BIT(m_over.wires, 0));
		if (m_wave_done)
		{
			m_wave_shown = !m_wave_shown;
			m_wave_done = m_wave_low = false;
			m_wave_at = 0;
		}
		if (on && BIT(m_over.live, 0))
		{
			for (int n = 0; n < 16; n++)
				m_living.aim[n] = aim(0x30 + n);
			m_living.edge = m_over.edge_cell;
			living_frame(&m_living);
		}
	}
}


// A scan of the Ensoniq's oscillators, as doc5503.sv gives them to
// sound_wires.sv.  Nothing is listened to while nothing is made of it.  The
// card's Ensoniq is a copy of the IIgs's; here that one itself is heard.
TIMER_CALLBACK_MEMBER(a2bus_a2fpga_device::listen)
{
	const bool wanted = BIT(m_control, 7) && (BIT(m_over.wires, 0) || BIT(m_over.lines, 2));
	if (!wanted)
	{
		m_listen_timer->adjust(attotime::from_msec(1));
		return;
	}
	es5503_device &doc = m_native_doc ? *m_native_doc : *m_doc;
	const int count = doc.read(0xe1) / 2 + 1;
	const u32 mask = m_over.wave[1] | (m_over.wave[2] << 8) | (m_over.wave[3] << 16) | (u32(m_over.wave[4]) << 24);
	int mix = 0;
	for (int n = 0; n < count; n++)
	{
		const u8 control = doc.read(0xa0 + n);
		const bool quiet = BIT(control, 0) || (((control & 6) == 4) && BIT(n, 0));
		const int sound = quiet ? 0 : (int(doc.read(0x60 + n)) - 128) * doc.read(0x40 + n);
		wires_sound(&m_wires, n, sound);
		if (BIT(mask, n))
			mix += sound;
	}
	if (m_wave_turn++ >= (m_over.wave[0] >> 4))
	{
		m_wave_turn = 0;
		const s8 sample = std::clamp(mix >> (10 - (m_over.wave[0] & 7)), -127, 127);
		if (!m_wave_done)
		{
			if (m_wave_filling)
			{
				m_waves[!m_wave_shown][m_wave_at++] = sample;
				if (!m_wave_at)
				{
					m_wave_done = true;
					m_wave_filling = false;
				}
			}
			else if ((m_wave_low && (sample >= 0)) || (m_wave_at++ == 255))
			{
				m_wave_filling = true;
				m_wave_at = 0;
			}
			m_wave_low = sample < 0;
		}
	}
	m_listen_timer->adjust(attotime::from_ticks(8 * (count + 2), DOC_CLOCK));
}


// A palette entry as its hue is now, 6 bits a color.
rgb_t a2bus_a2fpga_device::shown_rgb(u8 index) const
{
	const int gain = 64 + std::clamp(aim(0x10 + (index >> 4)), -64, 191);
	const auto color =
			[gain] (unsigned c) -> u8
			{
				const int v = std::min((int((c << 2) | (c >> 2)) * gain) >> 6, 63);
				return (v << 2) | ((v >> 2) & 3);
			};
	const u16 packed = m_palette[index];
	return rgb_t(color((packed >> 8) & 15), color((packed >> 4) & 15), color(packed & 15));
}


rgb_t a2bus_a2fpga_device::rgb444(u16 packed)
{
	return rgb_t(
			((packed >> 8) & 0x0f) * 0x11,
			((packed >> 4) & 0x0f) * 0x11,
			(packed & 0x0f) * 0x11);
}


rgb_t a2bus_a2fpga_device::border_rgb(u8 index)
{
	const auto &color = GS_COLORS[index & 0x0f];
	return rgb_t(color[0] * 0x11, color[1] * 0x11, color[2] * 0x11);
}


u32 a2bus_a2fpga_device::screen_update(
		screen_device &screen,
		bitmap_rgb32 &bitmap,
		const rectangle &cliprect)
{
	bitmap.fill(rgb_t::black(), cliprect);

	if (m_dark)
		return 0;

	if (BIT(m_display_control, 7))
	{
		render_card(bitmap, cliprect);
	}
	else
	{
		render_mirror(bitmap, cliprect);
	}

	return 0;
}


// The IIgs's own screen, as mirror_720p.sv draws it with DIP switch 1 off.
void a2bus_a2fpga_device::render_mirror(
		bitmap_rgb32 &bitmap,
		const rectangle &cliprect)
{
	const switches &sw = m_display_switches;
	const bool shr = BIT(sw.newvideo, 7);
	const bool visible = (slotno() == 3) &&
			(a2bus().program_space().addrmask() >= 0xe19fff);
	const int top = shr ? SHR_TOP : TEXT_TOP;
	const int height = 720 - 2 * top;

	std::array<rgb_t, 1280> pixels;
	int drawn = -1;
	for (int y = cliprect.top(); y <= cliprect.bottom(); y++)
	{
		if ((y / 3) != drawn)
		{
			drawn = y / 3;
			pixels.fill(border_rgb(sw.border));
			const int line = (y - top) / 3;
			if (visible && (y >= top) && (y < top + height))
			{
				if (shr)
					draw_shr_line(line, pixels.data());
				else if (sw.text || (sw.mixed && (line >= 160)))
					draw_text_line(line, pixels.data());
			}
		}
		std::copy(pixels.begin() + cliprect.left(),
				pixels.begin() + cliprect.right() + 1,
				&bitmap.pix(y, cliprect.left()));
	}
}


// 40 columns: 3 pixels to a dot.  80: a cell is 10 pixels, and dot d of its
// character's ink is 2 of them from 3d/2 on.
void a2bus_a2fpga_device::draw_text_line(int line, rgb_t *output)
{
	const switches &sw = m_display_switches;
	const auto quiet = machine().disable_side_effects();
	address_space &space = a2bus().program_space();
	const int row = line / 8;
	const offs_t base = ((sw.page2 && !sw.store80) ? 0x0800 : 0x0400) +
			(row % 8) * 0x80 + (row / 8) * 0x28;
	const bool flash = BIT(m_screen->frame_number() / FLASH_FRAMES, 0);
	const rgb_t foreground = border_rgb(sw.text_color >> 4);
	const rgb_t background = border_rgb(sw.text_color & 0x0f);

	const int columns = sw.col80 ? 80 : 40;
	const int width = sw.col80 ? 10 : 21;
	output += (1280 - columns * width) / 2;
	for (int column = 0; column < columns; column++)
	{
		const offs_t address = sw.col80 ?
				((BIT(column, 0) ? 0xe00000 : 0xe10000) + base + column / 2) :
				(0xe00000 + base + column);
		const u8 code = space.read_byte(address);
		const bool flashing = !sw.altchar && ((code & 0xc0) == 0x40);
		const bool mouse = sw.altchar && ((code & 0xe0) == 0x40);
		const bool inverse = !BIT(code, 7) && !mouse && !(flashing && flash);
		const u8 glyph = !flashing ? code :
				((code & 0x3f) | (flash ? 0x80 : 0x00));
		const u8 ink = u8(~m_character_set[glyph * 8 + line % 8]) ^
				(inverse ? 0x7f : 0x00);
		for (int x = 0; x < width; x++)
		{
			bool lit;
			if (sw.col80)
			{
				// Pixels 0-9 belong to dots 0, 0+1, 1, 2, 2+3, 3, 4, 4+5, 5, 6.
				const int dot = x * 2 / 3;
				lit = BIT(ink, dot) || ((x % 3 == 1) && BIT(ink, dot + 1));
			}
			else
			{
				lit = BIT(ink, x / 3);
			}
			*output++ = (lit != inverse) ? foreground : background;
		}
	}
}


// The card's own picture, a line of palette indices at a time: the picture or
// nothing, the text over it, the pointer over both.
void a2bus_a2fpga_device::render_card(
		bitmap_rgb32 &bitmap,
		const rectangle &cliprect)
{
	const bool text = ((m_display_control & 7) == MODE_EXTENDED) && !m_display_wide;
	std::array<u8, 640> picture;
	std::array<rgb_t, 256> shown;
	for (int n = 0; n < 256; n++)
		shown[n] = shown_rgb(n);
	std::array<u8, 1280> output;
	int drawn = -1;
	for (int y = cliprect.top(); y <= cliprect.bottom(); y++)
	{
		if (BIT(m_display_control, 6))
		{
			for (int x = 0; x < 1280; x++)
				output[x] = (((y >> 3) & 0x07) << 5) | ((x >> 4) & 0x1f);
		}
		else if (text)
		{
			output.fill(0);
		}
		else if (m_display_wide)
		{
			draw_page_line(y, output.data());
			if (BIT(m_display_over.layers, 3))
				draw_sprite_line(y, 0, output.data());
			clear_margins(y, output.data());
		}
		else
		{
			// $017E bit 3: rows 60 on, three times as large, the middle of each.
			const bool near = BIT(m_display_over.page_ctl, 3);
			const int row = near ? 60 + y / 3 : y >> 1;
			if (drawn != row)
				draw_picture_line(drawn = row, picture.data());
			for (int x = 0; x < 1280; x++)
				output[x] = picture[near ? (x + 320) / 3 : x >> 1];
		}
		if (!BIT(m_display_control, 6) && (text || BIT(m_display_over.text, 0)))
			draw_console_line(y, output.data());
		if (BIT(m_display_over.pointer, 0))
			draw_pointer_line(y, output.data());
		u32 *const pixels = &bitmap.pix(y);
		for (int x = cliprect.left(); x <= cliprect.right(); x++)
			pixels[x] = (!output[x] && BIT(m_display_over.lines, 1)) ?
					rgb444(m_row_colors[y >> 1]) : shown[output[x]];
	}
}


// A row of the picture page: with $017E bit 0, from the place that $0178 gives,
// round the page's edges; and below, the page that bit 1 names as it lies.
void a2bus_a2fpga_device::draw_page_line(int line, u8 *output)
{
	const over &o = m_display_over;
	const u32 *const pages = m_display_wide ? WIDE_PAGE : PIXEL_PAGE;
	const unsigned width = m_display_wide ? 1280 : 640, lines = m_display_wide ? 720 : 360;
	unsigned page = BIT(m_display_control, 5), x = 0, y = line;
	if (BIT(o.page_ctl, 0))
	{
		if (line < int(o.page_word(2) & 0x3ff))
		{
			x = (o.page_word(0) & 0x7ff) % width;
			y = (line + (o.page_word(1) & 0x3ff)) % lines;
		}
		else
			page = BIT(o.page_ctl, 1);
	}
	const u8 *const row = &m_sdram[pages[page] + y * width];
	std::copy_n(row + x, width - x, output);
	std::copy_n(row, x, output + width - x);
}


// The margins, $017E bits 7:4, 8 pixels each: over all but text and the pointer.
void a2bus_a2fpga_device::clear_margins(int line, u8 *output)
{
	const over &o = m_display_over;
	const unsigned width = m_display_wide ? 1280 : 640, margin = (o.page_ctl >> 4) * 8;
	if (!BIT(o.page_ctl, 0) || (line >= int(o.page_word(2) & 0x3ff)))
		return;
	std::fill_n(output, margin, 0);
	std::fill_n(output + width - margin, margin, 0);
}


// 640x360, back to front (card_layers.sv).
void a2bus_a2fpga_device::draw_picture_line(int line, u8 *output)
{
	draw_layers_line(line, output);
	clear_margins(line, output);
}


void a2bus_a2fpga_device::draw_layers_line(int line, u8 *output)
{
	const over &o = m_display_over;
	if (BIT(o.layers, 0))
		draw_page_line(line, output);
	else
		std::fill_n(output, 640, 0);
	if (BIT(o.cells, 0))
	{
		// Sprites and cells touch only the window: painted on a copy of the
		// line, of which the rest is not taken.
		if ((line < o.edge(2)) || (line >= o.edge(3)))
			return;
		std::array<u8, 640> inside;
		std::copy_n(output, 640, inside.data());
		if (BIT(o.layers, 3))
			draw_sprite_line(line, 3, inside.data());
		if (BIT(o.layers, 1))
			draw_cell_line(line, 0, inside.data());
		if (BIT(o.layers, 3))
			draw_sprite_line(line, 1, inside.data());
		if (BIT(o.layers, 5))
			draw_living_line(line, inside.data());
		else if (BIT(o.layers, 2))
			draw_cell_line(line, 1, inside.data());
		if (BIT(o.layers, 3))
			draw_sprite_line(line, 2, inside.data());
		if (BIT(o.layers, 4))
			draw_cell_line(line, 2, inside.data());
		if (BIT(o.layers, 3))
			draw_sprite_line(line, 0, inside.data());
		for (int x = o.edge(0); x < std::min(o.edge(1), 640); x++)
			output[x] = inside[x];
		return;
	}
	if (BIT(o.layers, 1))
		draw_layer_line(line, MAP_B, o.scroll[0], o.scroll[1], output);
	if (BIT(o.layers, 3))
		draw_sprite_line(line, 1, output);
	if (BIT(o.layers, 5))
		draw_living_line(line, output);
	else if (BIT(o.layers, 2))
		draw_layer_line(line, MAP_A, o.scroll[2], o.scroll[3], output);
	if (BIT(o.layers, 3))
		draw_sprite_line(line, 0, output);
}


// A sprite's mode (descriptor byte 7) says what each of its pixels does to
// the one under it: bits 1:0 are 0 cover, 1 shadow (halve the shade), 2
// average the shades in the sprite's hue, 3 the sprite's shade in the hue of
// bits 7:4, with 8 (bit 3) and 1 (bit 2) ORed into the shade.  An index is 16 hues of 16 shades, hue in the high nibble.
void a2bus_a2fpga_device::draw_tile_row(
		unsigned tile, unsigned row, bool flip, int x, u8 *output, u8 mode, u16 who)
{
	draw_pixels(&m_sdram[(BIT(tile, 11) ? TILES2 : TILES) + (tile & 0x7ff) * 256 + row * 16], 16, flip, x, output, mode, who);
}


void a2bus_a2fpga_device::draw_pixels(
		const u8 *pixels, int count, bool flip, int x, u8 *output, u8 mode, u16 who)
{
	for (int n = 0; n < count; n++, x++)
	{
		const u8 pixel = pixels[flip ? (count - 1 - n) : n];
		if (!pixel || (x < 0) || (x >= (m_display_wide ? 1280 : 640)))
			continue;
		// `who' is a sprite's group and number with bit 10 set, or 0 for a layer.
		if (m_finding && (x >= m_find_left) && (x < m_find_right) && ((who & 0x300) || !who))
		{
			const u16 below = m_whose[x];
			m_whose[x] = who & 0x3ff;
			if ((who & 0x300) && (below & 0x300) && ((who ^ below) & 0x300))
			{
				u32 &met = m_met[(who & 0xff) * 8 + ((below & 0xff) >> 5)];
				if (!BIT(met, below & 31) && (m_pair_count < 255))
				{
					m_pairs[m_pair_count * 2] = u8(who);
					m_pairs[m_pair_count * 2 + 1] = u8(below);
					m_pair_count++;
				}
				met |= 1U << (below & 31);
			}
		}
		const u8 under = output[x];
		switch (mode & 3)
		{
		case 1: output[x] = (under & 0xf0) | ((under & 0x0f) >> 1); break;
		case 2: output[x] = (pixel & 0xf0) | (((pixel & 0x0f) + (under & 0x0f)) >> 1); break;
		case 3: output[x] = (mode & 0xf0) | (pixel & 0x0f) | (mode & 8) | BIT(mode, 2); break;
		default: output[x] = pixel; break;
		}
	}
}


void a2bus_a2fpga_device::draw_layer_line(
		int line, u32 map, u16 scroll_x, u16 scroll_y, u8 *output)
{
	const unsigned y = (line + scroll_y) & 0x3ff;
	for (unsigned n = 0; n <= 40; n++)
	{
		const u32 entry_at = map + ((y >> 4) * 64 + (((scroll_x >> 4) + n) & 63)) * 2;
		const u16 entry = m_sdram[entry_at] | (m_sdram[entry_at + 1] << 8);
		if (entry & 0x7ff)
			draw_tile_row(entry & 0x7ff, BIT(entry, 15) ? (15 - (y & 15)) : (y & 15),
					BIT(entry, 14), int(n * 16) - (scroll_x & 15), output);
	}
}


// A layer of cells (0 B, 1 A, 2 C) from where it starts in the window.
// Layer A as cells that live: each is 2 by 2.
void a2bus_a2fpga_device::draw_living_line(int line, u8 *output)
{
	std::array<u8, 640> row;
	const u8 *const from = &m_sdram[LIVE_CELLS + (line >> 1) * LIVE_W];
	for (int x = 0; x < 640; x++)
		row[x] = from[x >> 1];
	draw_pixels(row.data(), 640, false, 0, output, ((m_display_over.cells & 3) == 3) ? 2 : 0);
}


// What moves a row: the sine, or the sound's picture.
int a2bus_a2fpga_device::angle_sine(int line) const
{
	const over &o = m_display_over;
	const int turned = o.line_at[3] * line, phase = o.line_at[2] + aim(0x21);
	if (BIT(o.lines, 2))
		return m_waves[m_wave_shown][(phase + (turned >> 6)) & 0xff];
	return int(std::lround(127.0 * std::sin(((phase + turned) & 0xff) * M_PI / 128)));
}


void a2bus_a2fpga_device::draw_cell_line(int line, unsigned layer, u8 *output)
{
	const over &o = m_display_over;
	const u8 *const at = &o.places[8 + 4 * layer];
	const int columns = BIT(o.cells, 2) ? 32 : 16;
	const int rows = 16384 / columns;
	int across = (at[0] & 0x1f) + (at[1] & 0x1f) * 24;
	int down = line - o.edge(2) + (at[3] >> 3) + (at[2] | ((at[3] & 3) << 8)) * 28;
	if (BIT(o.lines, 0))
	{
		const u8 *const row = &m_rows[line * 6];
		const int pan = ((o.line_at[0] | (o.line_at[1] << 8)) + aim(0x20)) & 0xffff;
		const int sine = (angle_sine(line) * ((BIT(o.lines, 3) ? 0 : 64) + aim(0x22))) >> 6;
		const int wave = BIT(row[4], 4 + layer) ? ((row[5] * sine) >> 10) : 0;
		across += ((s8(row[layer]) * pan) >> 6) + wave;
		if (BIT(row[4], 1 + layer))
			down += row[3] - (BIT(row[4], 0) ? 256 : 0);
		if (BIT(row[4], 7))
			down += wave >> 1;
	}
	across += aim(0x24 + 2 * layer);
	down += aim(0x25 + 2 * layer);
	across = (across + 256 * 768) % (columns * 24);
	down = (down + 2 * 28672) % (rows * 28);
	const unsigned y = down;
	const unsigned row = down / 28;
	int x = o.edge(0) - across % 24;
	for (unsigned n = 0; (n < 32) && ((n == 0) || (x < o.edge(1))); n++, x += 24)
	{
		const u32 entry_at = CELL_MAPS + layer * CELL_MAP_BYTES +
				(row * columns + ((across / 24 + n) & (columns - 1))) * 2;
		const unsigned entry = (m_sdram[entry_at] | (m_sdram[entry_at + 1] << 8)) & 0x3ff;
		if (entry)
			draw_pixels(&m_sdram[CELLS + entry * 1024 + (y % 28) * 32], 24, false, x, output,
					((layer == 1) && BIT(o.cells, 1)) ? 2 : 0);
	}
}


// The first 64 tile rows of sprites on the line, or 40 at 1280x720 where all are
// in front, the lowest numbers before the others.
// Those at one depth: 0 in front, 1 behind layer A, 2 behind layer C,
// 3 behind layer B.
void a2bus_a2fpga_device::draw_sprite_line(int line, unsigned depth, u8 *output)
{
	const over &o = m_display_over;
	if (((o.page_ctl & 5) == 5) && (line >= int(o.page_word(2) & 0x3ff)))
		return;                         // none below the page
	const bool wide = m_display_wide;
	const bool cells = BIT(m_display_over.cells, 0) && !wide;
	const int left = cells ? m_display_over.edge(0) : 0;
	const int right = cells ? m_display_over.edge(1) : wide ? 1280 : 640;
	const unsigned most = wide ? SPRITE_STRIPS_WIDE : SPRITE_STRIPS;
	struct strip { unsigned tile, row; bool flip; unsigned depth; int x; u8 mode; u16 who; };
	std::array<strip, SPRITE_STRIPS> strips;
	unsigned count = 0;
	for (unsigned n = 0; n < 256; n++)
	{
		const u8 *const sprite = &m_display_sprites[n * 8];
		const int x = s16((sprite[0] | (sprite[1] << 8)) + aim(0x40 + (n >> 4)));
		const int y = line - s16((sprite[2] | (sprite[3] << 8)) + aim(0x50 + (n >> 4)));
		const u8 flags = sprite[5];
		const int width = (sprite[6] & 3) + 1;
		const int height = ((sprite[6] >> 2) & 3) + 1;
		if (!BIT(flags, 7) || (y < 0) || (y >= height * 16))
			continue;
		const int row = BIT(flags, 5) ? (height * 16 - 1 - y) : y;
		for (int column = 0; column < width; column++)
		{
			const int at = x + column * 16;
			if ((at > left - 16) && (at < right) && (count < most))
				strips[count++] = {
						((sprite[4] + (flags & 7) * 256U + aim(0x60 + (n >> 4)) * width * height) & 0x7ff) + BIT(sprite[6], 4) * 2048U +
							(row >> 4) * width + (BIT(flags, 6) ? (width - 1 - column) : column),
						unsigned(row & 15), bool(BIT(flags, 6)), ((BIT(flags, 4) && !wide) ? 1U : 0U) | ((cells && BIT(flags, 3)) ? 2U : 0U),
						at, sprite[7], u16(0x400 | (BIT(sprite[6], 5, 2) << 8) | n) };
		}
	}
	while (count--)
		if (strips[count].depth == depth)
			draw_tile_row(strips[count].tile, strips[count].row,
					strips[count].flip, strips[count].x, output, strips[count].mode, strips[count].who);
}


// The frame that was shown is painted once more, for whose each dot is.  Without a sprite of
// some group there is nothing to find.
void a2bus_a2fpga_device::find_pairs()
{
	const over &o = m_display_over;
	m_pair_count = 0;
	m_probed = 0;
	bool any = false;
	for (unsigned n = 0; n < 256; n++)
		any |= BIT(m_display_sprites[n * 8 + 5], 7) && (m_display_sprites[n * 8 + 6] & 0x60);
	const bool text = ((m_display_control & 7) == MODE_EXTENDED) && !m_display_wide;
	if (!any || !BIT(m_display_control, 7) || BIT(m_display_control, 6) || text || !BIT(o.layers, 3))
		return;
	const bool cells = BIT(o.cells, 0) && !m_display_wide;
	const int width = m_display_wide ? 1280 : 640, lines = m_display_wide ? 720 : 360;
	const int px = m_display_wide ? o.probe_x : (o.probe_x >> 1), py = m_display_wide ? o.probe_y : (o.probe_y >> 1);
	std::array<u8, 1280> output;
	output.fill(0);
	m_met.fill(0);
	m_finding = true;
	for (int y = 0; y < lines; y++)
	{
		const int margin = (BIT(o.page_ctl, 0) && (y < int(o.page_word(2) & 0x3ff))) ? (o.page_ctl >> 4) * 8 : 0;
		m_find_left = std::max(margin, cells ? o.edge(0) : 0);
		m_find_right = std::min(width - margin, cells ? o.edge(1) : width);
		m_whose.fill(0);
		if (m_display_wide)
			draw_sprite_line(y, 0, output.data());
		else
			draw_layers_line(y, output.data());
		if ((y == py) && (px < width))
			m_probed = m_whose[px];
	}
	m_finding = false;
}


void a2bus_a2fpga_device::draw_pointer_line(int y, u8 *output)
{
	const int row = y - m_display_pointer_y;
	if ((row < 0) || (row >= 32))
		return;
	const u8 *const shape =
			&m_pointer_shapes[BIT(m_display_over.pointer, 1) * 1024 + row * 32];
	for (int n = 0; n < 32; n++)
	{
		const int x = m_display_pointer_x + n;
		if (shape[n] && (x >= 0) && (x < 1280))
			output[x] = shape[n];
	}
}


void a2bus_a2fpga_device::draw_console_line(int y, u8 *output)
{
	const bool alone = ((m_display_control & 7) == MODE_EXTENDED) && !m_display_wide;
	const u8 *const cells = &m_sdram[TEXT_PAGE[
			alone ? BIT(m_display_control, 5) : BIT(m_display_over.text, 1)]];
	// Blink phases follow the card's frame counter: cells on bit 5, the
	// cursor on bit 4.
	const u64 frame = m_screen->frame_number();
	const u8 screen_row = y >> 4;
	const u8 glyph_y = y & 0x0f;
	const bool underline_row = glyph_y >= 14;
	const u32 row_base = TEXT_COLUMNS * map_row(text_ring_row(
			TEXT_ROWS, screen_row, m_display_scroll_origin));
	for (int x = 0; x < 1280; x++)
	{
		const u16 column = x >> 3;
		const u8 glyph_x = x & 0x07;
		const u8 *const cell = &cells[(row_base + column) * 4];
		const u8 code = cell[0];
		const u8 flags = cell[3];
		const u8 glyph_index = BIT(flags, 0) ? code :
				(code & 0xbf) | ((BIT(code, 6) && BIT(code, 7)) ? 0x40 : 0);
		const u8 font_row =
				u8(~m_text_font16[(u16(glyph_index) << 4) | glyph_y]);

		// Attributes and cursor; see enhanced_text_attributes.sv.
		const bool cursor =
				BIT(m_display_cursor_ctl, 0) &&
				(column == m_display_cursor_col) &&
				(screen_row == m_display_cursor_row) &&
				!(BIT(m_display_cursor_ctl, 1) && !BIT(frame, 4));
		const bool cursor_underline = BIT(m_display_cursor_ctl, 2);
		const u8 glyph_row =
				(font_row & 0x7f) | (BIT(flags, 2) ? (font_row & 0x80) : 0);
		const bool pixel = BIT(glyph_row, glyph_x);
		const bool left_pixel = glyph_x && BIT(glyph_row, glyph_x - 1);
		const bool hidden = BIT(flags, 6) && !BIT(frame, 5);
		const bool glyph =
				(cursor && cursor_underline && underline_row) ||
				(!hidden && (pixel ||
						(BIT(flags, 3) && left_pixel) ||
						(BIT(flags, 4) && underline_row)));
		const bool swap = BIT(flags, 5) ^ (cursor && !cursor_underline);
		if (glyph || alone || !BIT(flags, 1))
			output[x] = cell[(glyph != swap) ? 1 : 2];
	}
}


// 5 pixels to 4 dots, each the average of what it covers.
void a2bus_a2fpga_device::draw_shr_line(int line, rgb_t *output)
{
	std::array<u16, 640> dots;
	const auto quiet = machine().disable_side_effects();
	address_space &space = a2bus().program_space();
	const bool linear = bool(m_display_switches.newvideo & 0xc0);
	const auto byte =
			[&space, linear](u16 offset)
			{
				return space.read_byte(0xe12000 + shr_address(offset, linear));
			};

	const u8 scb = byte(SHR_SCB_OFFSET + line);
	std::array<u16, 16> colors;
	for (int n = 0; n < 16; n++)
	{
		const u16 entry = SHR_PALETTE_OFFSET + (scb & 0x0f) * 32 + n * 2;
		colors[n] = (u16(byte(entry + 1) & 0x0f) << 8) | byte(entry);
	}

	u8 color = 0;
	for (int n = 0; n < 160; n++)
	{
		const u8 packed = byte(line * 160 + n);
		if (BIT(scb, 7))
		{
			static constexpr std::array<u8, 4> GROUP_BASE = {{ 8, 12, 0, 4 }};
			for (int sub = 0; sub < 4; sub++)
				dots[n * 4 + sub] = colors[GROUP_BASE[sub] +
						((packed >> (6 - sub * 2)) & 0x03)];
			continue;
		}
		for (int sub = 0; sub < 2; sub++)
		{
			const u8 value = sub ? (packed & 0x0f) : (packed >> 4);
			// Fill mode: color 0 repeats the pixel before it.
			if (value || !BIT(scb, 5) || (!n && !sub))
				color = value;
			dots[n * 4 + sub * 2] = colors[color];
			dots[n * 4 + sub * 2 + 1] = colors[color];
		}
	}

	output += 240;
	for (int x = 0; x < 800; x++)
	{
		const int dot = x * 4 / 5;
		const int share = std::min((dot + 1) * 5 - x * 4, 4);
		const u16 first = dots[dot];
		const u16 second = (share < 4) ? dots[dot + 1] : 0;
		const auto level =
				[first, second, share](int shift)
				{
					return u8((((first >> shift) & 0x0f) * share +
							((second >> shift) & 0x0f) * (4 - share)) * 17 / 4);
				};
		*output++ = rgb_t(level(8), level(4), level(0));
	}
}


} // anonymous namespace


DEFINE_DEVICE_TYPE_PRIVATE(
		A2BUS_A2FPGA,
		device_a2bus_card_interface,
			a2bus_a2fpga_device,
			"a2fpga",
			"A2FPGA IIgs Video and Sound Card")
