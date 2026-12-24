# Credits

The firmware in this directory has three layers.  This file says which
files came from which, so that credit lands where it is due.  A file's own
header, where it has one, names its authors and governs its license.

## a2fpga_core

[a2fpga_core](https://github.com/a2fpga/a2fpga_core), by Ed Anuff and the
A2FPGA contributors, at commit `5a35b0e`, with cores from other authors
that their headers name.  Ed Anuff created the `a2n20v2-GS` board itself,
with its IIgs bus capture and Ensoniq audio in SDRAM.  (Upstream has since moved the board to
`boards/deprecated/`.)

Every file in this directory that is not listed below is a2fpga_core's,
unchanged.

## Siris

Siris built the GS graphics and audio extensions on Ed Anuff's board: the
independent 128K card DOC and its GLU, 640x400 and 640x360 progressive SHR,
the 256-color SHR attribute plane, the 640x360 indexed mode and its
blitter, the enhanced-text modes, the text overlay and writable font, the
SHR pages in SDRAM, the locked extension window at `$C0B0-$C0BF`, the
audio filtering, and the test suite.  FGX's build leaves out the progressive
SHR modes, the attribute plane, the text overlay and every text mode but
160x45; they are in Siris's own.

In `boards/a2n20v2-GS/README.md`, most of the feature list from "An independent
card-DOC GLU" on, and the paragraph on what the lean build leaves out, are
Siris's, the lines on the HDMI mirror FGX's, and the rest Ed Anuff's.  In
`TODO.md`, the Known Issues after the first are Siris's; the Build Status and
the items on hi-res and the Ensoniq are FGX's.

New files:

- `boards/a2n20v2-GS/tests/audio_dc_only_tb.sv`
- `boards/a2n20v2-GS/tests/audio_filter_stereo_stress_tb.sv`
- `boards/a2n20v2-GS/tests/audio_filter_stress_tb.sv`
- `boards/a2n20v2-GS/tests/audio_filter_tb.sv`
- `boards/a2n20v2-GS/tests/audio_shift_lowpass_tb.sv`
- `boards/a2n20v2-GS/tests/doc_mixer_saturation_tb.sv`
- `boards/a2n20v2-GS/tests/shift_add_lowpass_tb.sv`
- `hdl/sound/shift_add_lowpass.sv`
- `hdl/video/indexed_visible_select.sv`

Changed from a2fpga_core:

- `boards/a2n20v2-GS/hdl/a2n20v2_gs.sdc`
- `boards/a2n20v2-GS/hdl/gowin/clk_hdmi/clk_hdmi.ipc`
- `boards/a2n20v2-GS/hdl/gowin/clk_hdmi/clk_hdmi.v`
- `boards/a2n20v2-GS/impl/a2n20v2_gs_process_config.json`
- `hdl/bus/a2bus_if.sv`
- `hdl/hdmi/audio_clock_regeneration_packet.sv`
- `hdl/hdmi/hdmi.sv`
- `hdl/hdmi/packet_picker.sv`
- `hdl/hdmi/tmds_channel.sv`
- `hdl/sound/audio_out.v`
- `hdl/sound/doc5503.sv`
- `hdl/support/iir_filter.v`
- `hdl/video/direct_display.sv`
- `hdl/video/vgc_gen.sv`

## FGX

FGX's console extensions, on top of Siris's: integer 3x vertical scaling,
card detection, the register file, cell attributes, hardware scroll and
cursor, 160x45 text in 8x16 cells and the font port, the cell fill and the
row map; the 720p indexed mode, the tile layers, sprites, text layer and pointer;
the mailbox and the microcontroller's program behind it; 8-word SDRAM reads; the HDMI mirror of the IIgs's text and SHR
screens; and the SDRAM model and benches that check them.

The mirror stands on Ed Anuff's work: `iigs_capture.sv` takes its soft
switches and memory mapping from `apple_memory_sdram.sv`, and
`mirror_720p.sv` its character addressing and SHR pixel order from
`apple_video_gen.sv` and `vgc_gen.sv`.

New files:

- `boards/a2n20v2-GS/tests/a2fpga_control_valid_tb.sv`
- `boards/a2n20v2-GS/tests/a2fpga_register_file_tb.sv`
- `boards/a2n20v2-GS/tests/card_layers_tb.sv`
- `boards/a2n20v2-GS/tests/card_mailbox_tb.sv`
- `boards/a2n20v2-GS/tests/enhanced_text_attributes_tb.sv`
- `boards/a2n20v2-GS/tests/enhanced_text_cell_fill_tb.sv`
- `boards/a2n20v2-GS/tests/golden/sdram_cmd_trace.txt`
- `boards/a2n20v2-GS/tests/enhanced_text_ring_row_tb.sv`
- `boards/a2n20v2-GS/tests/handover_tb.sv`
- `boards/a2n20v2-GS/tests/iigs_capture_tb.sv`
- `boards/a2n20v2-GS/tests/mailbox_core_tb.c`
- `boards/a2n20v2-GS/tests/mailbox_core_tb.sv`
- `boards/a2n20v2-GS/tests/mirror_720p_tb.sv`
- `boards/a2n20v2-GS/tests/mirror_scroll_tb.sv`
- `boards/a2n20v2-GS/tests/picture_tb.sv`
- `boards/a2n20v2-GS/tests/sd_card_model.sv`
- `boards/a2n20v2-GS/tests/sd_card_tb.sv`
- `boards/a2n20v2-GS/tests/sdram_burst_tb.sv`
- `boards/a2n20v2-GS/tests/sdram_model.sv`
- `hdl/mcu/card_mailbox.sv`
- `hdl/mcu/card_sound.sv`
- `hdl/mcu/card_uart.sv`
- `hdl/sd/sd_card.sv`
- `hdl/sd/sd_spi.sv`
- `hdl/video/a2fpga_control_valid.sv`
- `hdl/video/a2fpga_register_file.sv`
- `hdl/video/card_layers.sv`
- `hdl/video/card_pointer.sv`
- `hdl/video/enhanced_text_attributes.sv`
- `hdl/video/enhanced_text_cell_fill.sv`
- `hdl/video/enhanced_text_font16.hex`
- `hdl/video/enhanced_text_ring_row.sv`
- `hdl/video/iigs_capture.sv`
- `hdl/video/mirror_720p.sv`
- `tools/check_sdram_capture.py`
- `tools/gen_font16_init.py`
- everything in `mcu/` but
  - `mcu/monocypher/`, which is Monocypher 4.0.3 by Loup Vaillant and contributors,
    unchanged (BSD 2-clause or CC0)
  - `mcu/core/gowin.c`, how the FPGA and its flash are reached over JTAG, which is
    a2fpga_core's (`fpga_jtag.c` and `fpgaupdate.c`) put another way; it names
    openFPGALoader as its own source
- `tools/fs2bin.py`

Changed from a2fpga_core:

- `hdl/bus/apple_bus.sv`
- `hdl/memory/mem_if_cdc.sv`
- `hdl/memory/mem_if_mux.sv`
- `hdl/memory/mem_port_if.sv`
- `hdl/sdram/mem_port_cdc.sv`
- `hdl/sdram/sdram.sv`
- `hdl/sdram/sdram_ports.sv`

## Siris and FGX

New files Siris wrote and FGX then changed:

- `boards/a2n20v2-GS/docs/GS_EXTENSIONS.md`
- `boards/a2n20v2-GS/tests/c0b_extension_guard_tb.sv`
- `boards/a2n20v2-GS/tests/indexed_framebuffer_blitter_tb.sv`
- `emulation/mame/`, the card's model in MAME, all of it
- `hdl/bus/c0b_extension_guard.sv`
- `hdl/video/framebuffer_aspect_map.sv`
- `hdl/video/indexed_framebuffer_720p.sv`
- `hdl/video/indexed_framebuffer_blitter.sv`

Files of a2fpga_core both changed:

- `boards/a2n20v2-GS/README.md`
- `boards/a2n20v2-GS/TODO.md`
- `boards/a2n20v2-GS/a2n20v2_gs.gprj`
- `boards/a2n20v2-GS/hdl/datetime.svh`
- `boards/a2n20v2-GS/hdl/top.sv`
- `hdl/memory/apple_memory_sdram.sv`
- `hdl/sound/sound_glu.sv`
- `hdl/video/sdram_framebuffer.sv`

In `docs/GS_EXTENSIONS.md`, the sections "Read-only detection",
"Operating-system driver guide", "Register file", "1280x720 mode", "Text and the
pointer over a picture", "Tile layers and sprites" and "The microcontroller's
mailbox", and the paragraph on `$C0BF` being reserved, are FGX's; the rest is
Siris's.
