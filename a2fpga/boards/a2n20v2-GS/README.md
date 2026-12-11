# A2N20v2 Card GS (Work In Progress)

This is the project version that builds the FPGA bitstream for the 
[Tang Nano 20K](https://wiki.sipeed.com/hardware/en/tang/tang-nano-20k/nano-20k.html)
version of the A2FPGA Apple II card. It is a lean IIgs-oriented build focused
on HDMI graphics and Ensoniq audio.

The A2N20v2 version supports Apple II, //e, and IIgs models. The v2 card uses a 100-pin 
"a2bridge" CPLD that captures all Apple II, //e, and IIgs signals including the
M2SEL and M2B0 signals necessary for interfacing to the IIgs bus.

It supports all graphics modes on all Apple II models, although software written
for //e double-hires will not usually run on a II, nor will IIgs software run on
a II or //e.  However, the soft switches and display modes are supported on all
models for software you write yourself.

NOTE: This version is considered experimental but will eventually become the
main A2N20v2 release.

New features that this project provides include:

- Ensoniq DOC 5503 sound support with the full 128K of dedicated sound memory
  and 32 oscillators

- An independent card-DOC GLU at `$C0B8-$C0BB`, leaving the IIgs motherboard
  DOC at `$C03C-$C03F` untouched

- 640x400 progressive SHR output using both banks `$E0` and `$E1`, with either
  alternating-bank scanlines (Video Overlay Card compatible) or stacked
  top/bottom banks

- Full-screen 640x360 progressive SHR output through the same fast `$E1`
  upload aperture, using independently selectable 180-of-200-row crops from
  both private pages; aperture-only capture protects page 0 from unrelated
  bank `$00` writes while the display is active

- An enhanced 320-mode SHR attribute plane that combines each normal 4-bit
  pixel with a packed 4-bit palette selector, allowing any of the existing
  256 RGB444 palette entries at any source pixel

- A 640x360 8-bit indexed mode that fills 1280x720 exactly at 2x scale, with
  two framebuffer pages and a writable 256-entry RGB444 palette (256 colors
  selected from 4096)

- Five enhanced-text formats from 40x24 through 240x135, with four-byte cells,
  independent 8-bit foreground/background palette indices, two display pages,
  the original `$C800` raw-cell aperture, and a planar E1 aperture. The planar
  path supports paired 8-bit colors in the lower modes, compact packed 4-bit
  colors at 240x135, or separate 8-bit foreground/background passes at any
  size.

- An independent two-page enhanced-text overlay for indexed graphics, with
  transparent cell backgrounds, raw MouseText selection, optional eighth
  glyph column, and a writable 256-glyph font shared by direct and overlay text.

- A Framebuffer system that renders in step with Apple II video timing, so that games
  which use beam-racing techniques (like Arkanoid and Bugz) display correctly

The lean default build does not include SuperSprite/F18A, Mockingboard, or the
Super Serial Card. The Apple speaker remains available through DIP switch 2.
See [GS graphics and DOC extensions](docs/GS_EXTENSIONS.md) for the register
map, memory layouts, and hardware test procedure.

The A2N20v2 has a 4-switch DIP switch that controls the following settings:

1. Enable Scanline effect when set to on
2. Enable Apple II speaker sounds via HDMI when set to on
3. Power-on-Reset Hold - Delay Apple II start-up until FPGA is initialized and running
4. Apple IIgs - Set to on when installed in an Apple IIgs

For ROM 00/01 IIgs models (such as the Woz edition), the A2N20v2 must be placed in Slot 3.  For ROM 03 models, it should work in any slot. This is because it requires the M2B0 signal which is only present in Slot 3 of the original IIgs models, but which is present in slots 1 to size of the ROM 03 model. 

To update the bitstream on the A2N20v2, the most convenient way is to use [OpenFPGALoader](https://github.com/trabucayre/openFPGALoader)
Mac users with [Homebrew](https://brew.sh/) can just type `brew install openfpgaloader` in the Terminal to install it
Use OpenFPGALoader to program the Tang Nano 20K board via USB with the [a2n20v2_gs.fs](impl/pnr/a2n20v2_gs.fs) bistream file and run `openfpgaloader -b tangnano20k -f a2n20v2_gs.fs`

The project can also be opened and built with the Gowin IDE, either educational
or commercial editions.  Use the `a2n20v2_gs.gprj` file in this folder.

Note: When using the Gowin IDE, do not add or remove files from the project or it will
turn the relative file paths into absolute file paths.

## Documentation

- [Project documentation wiki](../../docs/README.md) — Gowin CLI setup, architecture, conventions, gotchas
- [MAME and Ample integration](../../emulation/README.md) — emulate the GS graphics, text, and independent DOC features
- [Agent & contributor guide](../../AGENTS.md)
- [This board's tasks & status (TODO.md)](TODO.md)
- Board design docs:
  - [SDRAM framebuffer workplan](docs/WORKPLAN.md)
  - [GS graphics and DOC extensions](docs/GS_EXTENSIONS.md)
