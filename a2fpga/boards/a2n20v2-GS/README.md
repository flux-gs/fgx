# A2N20v2 Card GS (Work In Progress)

This is the project version that builds the FPGA bitstream for the 
[Tang Nano 20K](https://wiki.sipeed.com/hardware/en/tang/tang-nano-20k/nano-20k.html)
version of the A2FPGA Apple II card. It is a lean IIgs-oriented build focused
on HDMI graphics and Ensoniq audio.

This build is for the IIgs alone.  The v2 card uses a 100-pin 
"a2bridge" CPLD that captures all Apple II, //e, and IIgs signals including the
M2SEL and M2B0 signals necessary for interfacing to the IIgs bus.

HDMI shows the IIgs's own 40 and 80-column text and Super Hi-Res from
power-on, in their own shape on a 1280x720 picture: text 840x576 and 800x576,
SHR 800x600 with neighboring dots blended, or 640x600 without (DIP switch 1).  It does not show
lo-res, hi-res or double hi-res, or effects that change the screen while it is
drawn; the IIgs's own video output does.

NOTE: This version is considered experimental but will eventually become the
main A2N20v2 release.

New features that this project provides include:

- Ensoniq DOC 5503 sound support with the full 128K of dedicated sound memory
  and 32 oscillators

- An independent card-DOC GLU at `$C0B8-$C0BB`, leaving the IIgs motherboard
  DOC at `$C03C-$C03F` untouched

- A 640x360 8-bit indexed mode that fills 1280x720 exactly at 2x scale, with
  two framebuffer pages and a writable 256-entry RGB444 palette (256 colors
  selected from 4096)

- A 1280x720 8-bit indexed mode, also with two pages

- Over the 640x360 picture, two scrolling layers of 16x16 tiles and 256 sprites;
  over any picture, text and a pointer

- A blitter that fills and copies rectangles of either picture size

- 160x45 text in 8x16 cells, with independent 8-bit foreground and background
  palette indices, attributes, a hardware cursor and scroll, and a writable
  256-glyph font

- A mailbox to the card's microcontroller, or to a computer on its USB cable,
  for hashes, AES, PBKDF2, X25519 and random numbers ([mcu](../../mcu/README.md))

The lean default build does not include SuperSprite/F18A, Mockingboard, or the
Super Serial Card. The Apple speaker remains available through DIP switch 2.
See [GS graphics and DOC extensions](docs/GS_EXTENSIONS.md) for the register
map, memory layouts, and hardware test procedure.

The A2N20v2 has a 4-switch DIP switch that controls the following settings:

1. Super Hi-Res on HDMI without blending, narrower, when set to on
2. Enable Apple II speaker sounds via HDMI when set to on
3. Power-on-Reset Hold - Delay Apple II start-up until FPGA is initialized and running
4. Not used: this build always runs as in a IIgs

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
  - [GS graphics and DOC extensions](docs/GS_EXTENSIONS.md)
