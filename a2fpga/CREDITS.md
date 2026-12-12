# Credits

The firmware in this directory has three layers.  This file says which
files came from which, so that credit lands where it is due.  A file's own
header, where it has one, names its authors and governs its license.

## a2fpga_core

[a2fpga_core](https://github.com/a2fpga/a2fpga_core), by Ed Anuff and the
A2FPGA contributors, at commit `5a35b0e`, with cores from other authors
that their headers name.  Ed Anuff created the `a2n20v2-GS` board itself:
the SDRAM framebuffer that renders in step with the GS's video timing, and
Ensoniq audio in SDRAM.  (Upstream has since moved the board to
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
SHR modes and the attribute plane; they are in Siris's own.

In `boards/a2n20v2-GS/README.md`, the feature list from "An independent
card-DOC GLU" through the text overlay, and the paragraph on what the lean
build leaves out, are Siris's; the rest of that file is Ed Anuff's.  In
`TODO.md`, the Known Issues after the first are Siris's, but for the two on
the SHR mirror; those, the Build Status, and the item on the Ensoniq
are FGX's.  `docs/WORKPLAN.md` is Ed Anuff's.

New files:

- `boards/a2n20v2-GS/tests/apple_memory_vgc_sdram_tb.sv`
- `boards/a2n20v2-GS/tests/audio_dc_only_tb.sv`
- `boards/a2n20v2-GS/tests/audio_filter_stereo_stress_tb.sv`
- `boards/a2n20v2-GS/tests/audio_filter_stress_tb.sv`
- `boards/a2n20v2-GS/tests/audio_filter_tb.sv`
- `boards/a2n20v2-GS/tests/audio_shift_lowpass_tb.sv`
- `boards/a2n20v2-GS/tests/doc_mixer_saturation_tb.sv`
- `boards/a2n20v2-GS/tests/enhanced_text_e1_capture_tb.sv`
- `boards/a2n20v2-GS/tests/framebuffer_reset_recovery_tb.sv`
- `boards/a2n20v2-GS/tests/indexed_framebuffer_blitter_tb.sv`
- `boards/a2n20v2-GS/tests/indexed_framebuffer_reset_tb.sv`
- `boards/a2n20v2-GS/tests/indexed_overlay_sdpb_tb.sv`
- `boards/a2n20v2-GS/tests/mem_port_handoff_tb.sv`
- `boards/a2n20v2-GS/tests/shift_add_lowpass_tb.sv`
- `boards/a2n20v2-GS/tests/vgc_attribute_index_tb.sv`
- `boards/a2n20v2-GS/tests/vgc_gen_crop_tb.sv`
- `boards/a2n20v2-GS/tests/voc_control_tb.sv`
- `hdl/memory/framebuffer_port_owner.sv`
- `hdl/memory/mem_port_handoff.sv`
- `hdl/sound/shift_add_lowpass.sv`
- `hdl/video/enhanced_text_e1_capture.sv`
- `hdl/video/enhanced_text_font.hex`
- `hdl/video/indexed_framebuffer_blitter.sv`
- `hdl/video/indexed_visible_select.sv`
- `hdl/video/voc_control.sv`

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
row map; 8-word SDRAM reads and the memory timing of the HDMI mirror; and
the SDRAM model and benches that check them.

New files:

- `boards/a2n20v2-GS/tests/a2fpga_control_valid_tb.sv`
- `boards/a2n20v2-GS/tests/a2fpga_register_file_tb.sv`
- `boards/a2n20v2-GS/tests/enhanced_text_attributes_tb.sv`
- `boards/a2n20v2-GS/tests/enhanced_text_cell_fill_tb.sv`
- `boards/a2n20v2-GS/tests/golden/sdram_cmd_trace.txt`
- `boards/a2n20v2-GS/tests/indexed_line_fetch_tb.sv`
- `boards/a2n20v2-GS/tests/mirror_fetch_tb.sv`
- `boards/a2n20v2-GS/tests/sdram_burst_tb.sv`
- `boards/a2n20v2-GS/tests/sdram_model.sv`
- `boards/a2n20v2-GS/tests/shr_display_select_tb.sv`
- `boards/a2n20v2-GS/tests/shr_scroll_tb.sv`
- `hdl/video/a2fpga_control_valid.sv`
- `hdl/video/a2fpga_register_file.sv`
- `hdl/video/enhanced_text_attributes.sv`
- `hdl/video/enhanced_text_cell_fill.sv`
- `hdl/video/enhanced_text_font16.hex`
- `hdl/video/shr_display_select.sv`
- `tools/check_sdram_capture.py`
- `tools/gen_font16_init.py`

Changed from a2fpga_core:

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
- `boards/a2n20v2-GS/tests/enhanced_text_map_tb.sv`
- `boards/a2n20v2-GS/tests/framebuffer_aspect_map_tb.sv`
- `boards/a2n20v2-GS/tests/sdram_framebuffer_reentry_tb.sv`
- `hdl/bus/c0b_extension_guard.sv`
- `hdl/video/enhanced_text_map.sv`
- `hdl/video/framebuffer_aspect_map.sv`
- `hdl/video/indexed_framebuffer_720p.sv`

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
"Operating-system driver guide" and "Register file", and the paragraph on
`$C0BF` being reserved, are FGX's; the rest is Siris's.
