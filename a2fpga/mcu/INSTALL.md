# Putting FGX's program on the card's microcontroller

The Tang Nano 20K on an A2N20v2 card has a small microcontroller beside the
FPGA, a BL616. FGX's program for it does the encryption: with it FGX has
`ssh`, `sshd` and `/dev/crypto`, and can put newer programs into the card by
itself, with `cardflash(8)`. This page is for the first time, which needs
another computer and a USB cable. After that use `cardflash`.

**You do not have to do this.** The console, the SD card and everything else
work without it. And to have only the encryption, run `cardmcud` on a computer
at the card's USB port ([README.md](README.md), "Run the program"), which writes
nothing to the card.

## Read this first

**THIS PROGRAM IS PROVIDED AS IS, WITHOUT WARRANTY OF ANY KIND. YOU INSTALL IT
ENTIRELY AT YOUR OWN RISK, as `../README.md` says of the FPGA's. THE AUTHORS AND
CONTRIBUTORS OF FGX ACCEPT NO LIABILITY FOR ANY DAMAGE TO YOUR CARD, YOUR COMPUTER
OR ANYTHING ELSE, INCLUDING A BOARD LEFT UNUSABLE ("BRICKED"), OR FOR ANY LOSS OF
DATA, HOWEVER CAUSED.**

**This can brick the board.** A write that goes wrong, or the wrong file at the
wrong address, can leave it with no programmer and no program that runs: the USB
port finds nothing, and the FPGA cannot be given new firmware until the chip is
written again through its boot ROM, below. Do not do this to a board you cannot
afford to lose.

The microcontroller is also the board's USB programmer, the thing that
`openFPGALoader` talks to. What happens to that depends on which of two kinds of
Tang Nano 20K you have. They look the same; step 3 asks the chip.

| | The chip is **fused** | The chip is **unfused** |
|---|---|---|
| What it starts | Sipeed's encrypted programs, at address 0 | any program, at address 0 |
| Where FGX's goes | `0x40000`. Sipeed's programmer stays at 0 and starts it when no computer is at the USB port | 0, **in place of the programmer** |
| `openFPGALoader` afterwards | works as before | **does not find the board** until you put the programmer back |
| Tried by FGX | on one card, where it works | **never on a board**, only in simulation |

A third party's program at `0x40000` in an unfused chip is written without an
error and never runs, so there is no safer place for it there.

What cannot be lost is the chip's boot ROM: holding a button while the cable goes in
always starts it, and it can write the rest again. So a write that went wrong can be
done over. There are two things that can not be undone or that take everything, and
this page uses neither: **never use `bflb-iot-tool` with `--efuse` or `--erase`.**

## What you need

- The card **out of the IIgs**. The slot and the USB port both feed the board; do
  not have both at once.
- **FGX's FPGA program already on the card, and working** (`../README.md`). On an
  unfused board this is the last time `openFPGALoader` can do it.
- A USB-C cable straight to a Mac or a Linux PC, not through a hub.
- **Python 3.12.** `bflb-iot-tool` does not run on 3.13 or later, which lack a module
  it needs. `python3.12 --version` says whether you have it; on a Mac,
  `brew install python@3.12` gets it.
- `cardmcu_bl616.bin`, from the [FGX releases](https://github.com/flux-gs/fgx/releases)
  page or built here ([README.md](README.md), "Build the BL616 firmware"). Check
  its SHA-256 against the release page: `shasum -a 256 cardmcu_bl616.bin`.

The tool is a2fpga_core's `a2n20-mcu-program`, by Ed Anuff and J.A. Norrid, which
knows the two kinds apart and has been used on both. It calls Bouffalo's
`bflb-iot-tool`.

## Steps

`PORT` below is the serial port of step 2, such as `/dev/cu.usbmodem1101`.

1. **Get the tools**, in a new folder, with `cardmcu_bl616.bin` in it:

       python3.12 -m venv venv
       venv/bin/pip install bflb-iot-tool==1.10.0
       U=https://raw.githubusercontent.com/a2fpga/a2fpga_core/198d03064121bc13ca1b4ec4740f904941a89a77/boards/a2n20v2-Enhanced/src/a2n20_bl616
       mkdir tools recovery
       curl -fL -o tools/a2n20-mcu-program $U/tools/a2n20-mcu-program
       curl -fL -o recovery/bl616_fpga_partner_20kNano.bin $U/recovery/bl616_fpga_partner_20kNano.bin
       curl -fL -o recovery/friend_20k_bl616.bin $U/recovery/friend_20k_bl616.bin
       shasum -a 256 tools/* recovery/*

   The sums must begin with `15456122e678d199`, `bc5b1f733a13562c` and
   `8ed648878b4824d4`, in that order.

2. **Start the boot ROM.** Take the cable out. Hold the board's UPDATE button,
   the small one by itself beside the HDMI socket; put the cable in; count to
   three; let go. A new port appears: `ls /dev/cu.usbmodem*` on a Mac,
   `ls /dev/ttyACM*` on Linux. If none does, do it again. See that it is still
   there after ten seconds.

   Do this again before each of the next steps if the tool says that the board does
   not answer.

3. **Ask which kind it is.** This only reads:

       venv/bin/python3 -c "import runpy, sys; m = runpy.run_path('tools/a2n20-mcu-program'); print(m['describe_efuse_state'](m['read_boot_info'](sys.argv[1])))" PORT

   It says `eFuse state: FUSED` or `UNFUSED`. **If it says anything else, stop.** If it
   says UNFUSED, read the table above again: you will be without the USB
   programmer, and the first we know of to try this. Stopping here costs you nothing.

4. **Save what is in the chip now**, all 4 MB. This only reads:

       venv/bin/bflb-iot-tool --chipname bl616 --interface uart --port PORT --baudrate 500000 --read --start 0 --end 3fffff --outdir .
       mv venv/lib/python3*/site-packages/bflb_iot_tool/flash.bin bl616-backup.bin
       ls -l bl616-backup.bin

   The tool leaves the file in a folder of its own, hence the second line. It must be
   4,194,304 bytes. Keep it. Do not publish it.

5. **Install.** Leave the cable and the computer alone until it has finished.

       venv/bin/python3 tools/a2n20-mcu-program --install --verify-flash -y --port PORT --firmware cardmcu_bl616.bin

   **Never leave out `--install`.** Without it the tool goes by the name that the
   board's USB port shows, and some fused boards show the name it takes for an unfused
   one; then it writes over the programmer.

   It asks the chip again, writes what that kind needs, and reads it back. On a fused
   board it writes twice: Sipeed's programmer, of a version that can start ours, and
   then ours. It ends with `Programming complete!`. If it ends with an error, start
   with step 2 and do this step again; do not stop half way.

6. **See that it works.** Take the cable out, put the card in the IIgs, with **no
   computer at its USB port**, and start FGX. The boot log has

       cardmcu: /dev/crypto ready

   and not `the microcontroller does not answer`. Then, as root:

       cardflash
       cardcrypt

   The first names the program, `BL616 cardmcu 0.5` or later; the second runs its
   self-tests, which must all say `ok`.

From here on `cardflash file.bin` installs newer programs, for this chip and for the
FPGA.

## Afterwards, on a fused board

The programmer starts first and looks for a computer. With one at the USB port it
stays, and `openFPGALoader` works; without one it starts FGX's program. So for `ssh`
the cable must be out when the machine is switched on.

## Afterwards, on an unfused board

`openFPGALoader` does not find the board. New programs for the FPGA go in with
`cardflash`, which keeps the old one and puts it back if the new one does not start. If
ever the FPGA has none that works, put the programmer back, below, and use
`openFPGALoader`.

While `cardflash` writes a new program for this chip, some seconds, a power failure
leaves it with none. Then do steps 2 and 5 again.

## Going back

Steps 1 and 2 first. To have **the USB programmer again**, on either kind; the tool picks
the right one:

    venv/bin/python3 tools/a2n20-mcu-program --stage1 --verify-flash -y --port PORT

On an unfused board that replaces FGX's program. On a fused one FGX's stays at `0x40000`.

To have **everything as it was**, from step 4's file:

    venv/bin/bflb-iot-tool --chipname bl616 --interface uart --port PORT --baudrate 500000 --firmware bl616-backup.bin --addr 0x0 --single

It ends with `All Successful`. FGX has done this only in simulation.

## What this was tried with

Every command on this page has been run, on a Mac, against a simulated boot ROM, with a fused
and an unfused chip behind it, and the 4 MB looked at afterwards. FGX's program is at
`0x40000` of one real, fused card, under the same version of Sipeed's programmer that
step 5 writes; it was put there by a tool of our own. a2fpga_core has installed its own
firmware on real boards of both kinds with the tool used here, and the boot header of FGX's
differs from that one only in its length and checksum.

If you do this on an unfused board, please tell us how it went:
<https://github.com/flux-gs/fgx/issues>.
