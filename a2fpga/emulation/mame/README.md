# The card in MAME

A model of the A2N20v2 card with FGX's firmware, as files to add to MAME and a
small patch.  FGX's console, its window system and crypto(4) all run on it.  It is in
no MAME or Ample release: a release that lists an `a2fpga` device has an older one,
which FGX does not take for its console.

## Build

With the prerequisites of MAME itself, from Ample's fork of it (its Speed and
Special menus; official MAME 0.288 or 0.289 does as well):

    git clone --depth 1 --branch ample-289-u2 https://github.com/ksherlock/mame.git
    a2fpga/emulation/mame/apply_mame.sh /path/to/mame
    a2fpga/emulation/mame/build_mame.sh /path/to/mame

The result is `/path/to/mame/a2fpga`.  Then, in FGX's tree:

    MAME=/path/to/mame/a2fpga ./mame-hd.sh -a2fpga

`tools/mame_test/run.py` takes the same variable, for the tests that use the card.
The Apple IIgs's ROM is not here.

## What it does and does not

It is functional, not exact to the cycle.  Fills, copies and writes to the card's
memory are done at once, so nothing is ever busy or dropped.  The vertical blank is
real.  The microcontroller's end of the mailbox is the code that runs on it
(`a2fpga/mcu/core`, made into one file by `apply_mame.sh`), and it answers after the
time its bytes take on the wire; with `A2FPGA_MCU_LOSS=n` in the environment every nth
answer goes wrong.  `boards/a2n20v2-GS/docs/GS_EXTENSIONS.md` describes the card.
