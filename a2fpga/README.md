# FGX firmware for the A2FPGA A2N20v2 card

FGX's primary display is the A2FPGA card: a 160 x 45 console in 8 x 16 cells,
256 colors, over HDMI.  The console needs firmware with FGX's extensions
(the text mode, the cell fill and the row map the a2fcon driver uses), so
FGX publishes that firmware and its source here.

It runs on the **A2N20v2** card only: the Tang Nano 20K version of the
A2FPGA Apple II card.  It is the experimental `a2n20v2-GS` build of
[a2fpga_core](https://github.com/a2fpga/a2fpga_core), Ed Anuff's
IIgs-oriented board, with Siris's GS graphics and audio extensions (see
`boards/a2n20v2-GS/README.md`) and FGX's console extensions on top.
[CREDITS.md](CREDITS.md) says who wrote which part.

## READ THIS FIRST

**THIS FIRMWARE IS PROVIDED AS IS, WITHOUT WARRANTY OF ANY KIND.  YOU FLASH
IT ENTIRELY AT YOUR OWN RISK.  THE AUTHORS AND CONTRIBUTORS OF FGX ACCEPT NO
LIABILITY FOR ANY DAMAGE TO YOUR CARD, YOUR COMPUTER OR ANYTHING ELSE,
INCLUDING A CARD LEFT UNUSABLE ("BRICKED"), OR FOR ANY LOSS OF DATA, HOWEVER
CAUSED.**

- **Flashing can brick your card.**  The wrong file, a file for another
  board, a cable pulled or the power lost while it writes can leave the card
  with no working firmware: no picture, and nothing the IIgs can use in its
  slot.  Flashing again over USB with `openFPGALoader`, from your backup
  (step 2), usually brings it back, but nothing guarantees that, and nobody
  at FGX can do it for you.  Do not flash a card you cannot afford to lose.

- It is experimental, and it is not an official A2FPGA release.  The A2FPGA
  project does not support it; please do not take problems with it to them.
- It replaces the firmware on your card.  Features of other A2FPGA builds
  that the GS build does not have will be gone until you restore.
- **Save a copy of your card's existing firmware before you flash** (step 2),
  and keep it somewhere safe.  It is the only exact way back.

## What you need

- An A2N20v2 card, and a USB-C cable from your computer to the Tang Nano 20K
  on it.  The IIgs may be on or off while you flash.
- The card set up for a IIgs:
  - **DIP switch 4 on.**  With it off the card ignores the signal that marks
    video and slot cycles, and takes other memory traffic for screen data:
    HDMI shows a window of regular colored noise, and FGX's console does not
    come up.  Turn the IIgs off before you move a switch.
  - DIP switch 1 chooses how the IIgs's own Super Hi-Res screen looks: off, in
    its own shape and a little soft; on, sharper and narrower.  Switch 2 plays
    the IIgs's speaker over HDMI.
  - **On a ROM 00 or ROM 01 machine, the card in slot 3.**  Only that slot has
    the signal (M2B0) that tells the screen's bank from the other one.
- [openFPGALoader](https://github.com/trabucayre/openFPGALoader) (macOS:
  `brew install openfpgaloader`; most Linux distributions package it).
- The firmware file, `a2n20v2-fgx-*.fs`, from the
  [FGX releases](https://github.com/flux-gs/fgx/releases) page.
- An SD card, if you want one: the card's slot is a disk for FGX, about three times
  as fast as a CFFA3000, and FGX can start from it. See "The SD card" below.

## Flashing

1. **Find the card.**

       openFPGALoader -b tangnano20k --detect

   It should report `manufacturer Gowin`, `model GW2A(R)-18(C)`.  If it does
   not, stop.

2. **Back up the firmware your card has now.**

       openFPGALoader -b tangnano20k --dump-flash --file-size 8388608 a2n20v2-backup.bin

   This reads the card's whole 8 MiB flash into `a2n20v2-backup.bin`, in
   about a minute.  It only reads, but it loads a helper design into the
   card, so the card stops working until it loads its firmware again
   (step 5).  Keep the file.

3. **Check the download.**  The SHA-256 of the firmware file must match the
   one listed on the release page:

       shasum -a 256 a2n20v2-fgx-*.fs

4. **Flash it.**

       openFPGALoader -b tangnano20k -f a2n20v2-fgx-*.fs

   Do not unplug the cable or remove power until it reports `Done`.

5. **Make the card load it.**  Turn the IIgs off, run this, and turn the IIgs
   on again:

       openFPGALoader -b tangnano20k -r

   The USB cable can stay in.  It also keeps the card powered, so turning the
   IIgs off and on is not enough by itself.

6. **Check that it answers.**  From the BASIC prompt, right after power-on:

       CALL -151
       C0B0.C0B3

   The four bytes are `41 32 46 47`, "A2FG" in ASCII.  FGX looks for them
   when it boots and then says `a2fcon: 160x45 at $C0B0`.  If they are
   anything else, FGX stays on the IIgs's own screen: check the two settings
   above, and that the flash ended with `Done`.

## The microcontroller

The board has a second program, in its microcontroller. The console, the SD card and
most of the shows work without FGX's own there. With it FGX has

| | from program |
|---|---|
| `ssh`, `sshd` and `/dev/crypto` | 0.2 |
| `cardflash(8)`: newer programs for the card, with no USB cable | 0.4 |
| `tumble(1)`, whose things fall and collide on the card | 0.24 |
| MP3 music over HDMI: `mp3play(1)` | 0.9 |
| the board's USB port for a mouse on the console | 0.21 |
| and for PlayStation 5 controllers: `joytest(1)`, `joy(4)` | 0.23 |
| **https**: `wget https://host/path` | **0.27** |
| **Xbox and other USB game controllers**: [docs/game-controllers.md](docs/game-controllers.md) | **0.28** |

`cardflash` with no argument says which one a card has.

**[mcu/INSTALL.md](mcu/INSTALL.md)** has the steps for the first time. Read its first
part before you decide: that chip is also the USB programmer you have just used. A card that
has FGX's program already gets a newer one from FGX itself, and **0.27 goes in only after
0.26**: the same page, "Newer programs".

## Game controllers

PlayStation 5, Xbox and most other USB controllers work on the board's USB port, for one
player or two. Plug one in and type `joytest`.
**[docs/game-controllers.md](docs/game-controllers.md)** says which ones, how to use them,
and what to do when a button is in the wrong place.

## The SD card

Any SD, SDHC or SDXC card, in the slot of the Tang Nano 20K. From a FGX that is running
from the other disk, as root, **and everything on the SD card is lost**:

    fdisk -i 128 /dev/mmc0
    sync; dd if=/dev/rsd0 of=/dev/mmc0a bs=16k
    fsck /dev/mmc0a
    fdisk -a 1 /dev/mmc0

The last line makes the machine start from it. To start from the other disk again, hold
down C while the machine starts, or take the SD card out. See `mmc(4)` and `fdisk(8)`.

## Known problems

- The card's own Ensoniq sound is full of static.
- Before FGX's console starts, and while a program has the IIgs's screen, HDMI
  shows its text and Super Hi-Res.  Lo-res, hi-res and double hi-res show only
  the border color.
- Colored noise on HDMI is nearly always DIP switch 4.  If the switch is on,
  a2fpga_core lists bus timing that some IIgs's do not agree with as an open
  issue.

## Going back

To restore the backup from step 2:

    openFPGALoader -b tangnano20k -f a2n20v2-backup.bin

It writes the whole 8 MiB back, in about two minutes; then do step 5 again.

If you have no backup, the stock A2N20v2 firmware is published on the
[a2fpga_core releases](https://github.com/a2fpga/a2fpga_core/releases) page.

## Source and building

This directory is the complete source of the firmware: `hdl/` (shared
cores), `boards/a2n20v2-GS/` (the board's project), and `tools/`.  To build
it you need the Gowin EDA toolchain (`gw_sh`; see `tools/README.md`):

    tools/build.sh a2n20v2-GS

`boards/a2n20v2-GS/prebuild.tcl` stamps each build with the time it ran,
so a rebuild's bits differ from the release's.  The release file's
`BUILD_DATETIME` is in `boards/a2n20v2-GS/hdl/datetime.svh`; set `now` in
`prebuild.tcl` to it and the build reproduces the release bit for bit.  Only
the `//Created Time` comment at the top of the `.fs` file differs, so compare
the lines that do not start with `//`, not the checksum of the file.

The bitstream lands at `boards/a2n20v2-GS/impl/pnr/a2n20v2_gs.fs`, and
`tools/flash.sh a2n20v2-GS` flashes it.  The registers FGX drives are
documented in `boards/a2n20v2-GS/docs/GS_EXTENSIONS.md`.

Two more things belong to the card.  `mcu/` is the program for its microcontroller,
the Tang Nano 20K's BL616: `mcu/README.md`.  `emulation/mame/` is the card for MAME.

## License

This directory is not under FGX's BSD license.  Each file's header governs
that file; `LICENSE` explains how the pieces fit, and the GPL texts are in
`LICENSES/`.  Most of it is MIT; `hdl/support/via6522.vhd` (GPL-3.0) and
`hdl/support/iir_filter.v` (GPL-2.0-or-later) are in the build project.

The board's own `README.md` links to a2fpga_core documents that are not
copied here; they are in the
[a2fpga_core repository](https://github.com/a2fpga/a2fpga_core).
