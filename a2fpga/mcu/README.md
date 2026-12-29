# The far end of the card's crypto link

FGX hands the A2FPGA card bytes to hash, encrypt or derive keys from. The card
passes them over a serial link to a "far end", which does the work and answers.
The far end is the same C code in three places: a program on a Mac or PC, the
card's BL616 microcontroller, and MAME.

| Directory | What is in it |
|---|---|
| `core/` | `cardmcu`: one request in, one answer out. `seal`: a cipher and a MAC in one. `cardlink`: the frames and events on the wire. `sha`, `aes`: what they need. `phys`: a world of things that fall, by Chipmunk. `mp3`: MP3 made into samples, or into sound for HDMI, by minimp3. `radio`: who is heard of Bluetooth LE. `tls`: one TLS session, by Mbed TLS, on a stack of its own (`co.h`). `update`, `gowin`: new programs for the card's chips. Portable C99 that is also C++17; no allocation, no system calls |
| `monocypher/` | X25519, Ed25519, ChaCha20 and Poly1305: Monocypher 4.0.3, unchanged |
| `chipmunk/` | Boxes, balls and joints: Chipmunk2D 7, commit f2f3d662, its files unchanged; `config.h` is ours, and `onefile.py` |
| `minimp3/` | The MP3 decoder: lieff/minimp3, commit 0dd168c4, CC0, unchanged |
| `mbedtls/` | What a TLS client needs of Mbed TLS 3.6.5, with a look at the clock added in five files; Apache-2.0 |
| `host/` | `cardmcud`, which serves a serial port from a Mac or a Linux PC |
| `bl616/` | Firmware around the same core for the Tang Nano 20K's BL616 |
| `test/` | The tests |

[PROTOCOL.md](PROTOCOL.md) says what can be asked. Requests from `$80` up are
protocol 2: complete in themselves but for a few that say so, with a second check, and
safe to send again.
The ones below are protocol 1, for programs that have not moved yet.

Everything here is MIT licensed, `chipmunk/` by its own `LICENSE.txt`, but
`monocypher/`, which is BSD 2-clause or CC0.
The AES S-box is Boyar and Peralta's published circuit.

## Warning: the BL616 is also the programmer

The chip that `bl616/` is written for is the only way the board's USB port can
program the FPGA. Sipeed's firmware in it does that.

**Do not put this firmware on a card unless you have decided to risk that.
[INSTALL.md](INSTALL.md) says how, and what can go wrong.**

- While this firmware runs, the USB port is not a programmer and not a serial
  port. `openFPGALoader` will not find the board.
- There are two kinds of chip on these boards. One is fused, locked to Sipeed's
  encrypted firmware at address 0. Sipeed's `2025030317` and later start a second
  program at `0x40000`, which is where ours goes, and stay in place; earlier ones,
  `2023030621` among them, do not. Ours at 0 would not start there, and the
  programmer would be gone until it is put back through the boot ROM.
- The other is unfused, and nothing at `0x40000` ever starts in it. Ours goes at 0,
  in place of the programmer.

The SDK's `make flash`, `ram`, `efuse` and `whole` know nothing of this, so
`bl616/Makefile` refuses them. The firmware has run on one card, with a fused chip, at
`0x40000` under Sipeed's `2025030317`; in an unfused chip it has not been tried.

**From version 0.4 it can write the flash itself**: the two programs of the card come
over the mailbox (PROTOCOL.md, "New programs for the card"). It writes its own new
version, of 512 KB at most (256 before 0.26: [INSTALL.md](INSTALL.md), "Newer programs"),
where it was started from, `0x40000` or, from version 0.5, 0; it never writes
Sipeed's firmware, nor its settings at `0x200000`. `make firmware` in `bl616/` builds it
and then refuses the result if

- anything in it could write the eFuses or erase the whole chip, or anything but
  `update_io.c` calls the SDK's erase and write;
- the routine that writes over our own program calls anything, however far down, that
  is in the flash;
- anything but the link and `update_io.c` sets up a pin;
- it has less than 8 KB of stack.

It has its own start (`board_overlay.c`): the SDK's takes GPIO21 and 22 for a console,
and on this board those go to the clock chip. Ours sets up GPIO11 and 13, the link, and
GPIO10, 12, 14 and 16, the FPGA's JTAG, for as long as it needs them.

**`make radio` in `bl616/` makes another program**, `cardmcu_bl616-radio.bin`: it listens
to Bluetooth LE with the chip's own radio, for cardradio(1), and has neither MP3 nor the
world of things, for all of it would not fit.  Crypto and updates are the same, and
cardflash(8) puts it in and takes it out as it does the other.  The radio is off until
somebody asks for it.  It takes the chip maker's libraries for the radio, which come with
the SDK as object code; the checks above hold for them too, and nothing in the program so
much as has the address of the eFuses' controller.

The program in `host/` has none of these risks: it only opens a serial port.

## Build and test on a Mac or Linux

    make                # build/cardmcud and build/test_core
    make -j8 test       # everything, in two minutes; needs python3 and openssl
    make test-slow      # two published vectors that take three minutes
    make speed

`make test` runs the published vectors (FIPS 180-4, FIPS 197, SP 800-38A, RFC
2202, 3962, 4231, 6070, 7914, 7748, 8032 and 8439), malformed requests and damaged frames three
ways: plain, under the address and undefined-behavior sanitizers, and compiled
as C++17. `test_update` writes new programs into a model of the FPGA and both flash
chips, and `test_cuts` cuts the power at every write and erase. Then it runs `cardmcud` on one side of a pty and a client on the
other, and compares random requests with Python's hashlib and the system's
`openssl`.

`test_tls.py` has whole TLS sessions with `openssl s_server`, every request sent twice.
`test/tls_on_qemu.py`, which `make test` leaves out, has them with real servers, in the
processor's own code: how long a handshake is, and what it uses.

It is developed on a Mac. The Linux side of `cardmcud` has not been compiled.

## Run the program

With the card on the Mac's USB cable and FPGA firmware that has the mailbox:

    ls /dev/cu.usbserial-*
    build/cardmcud -v /dev/cu.usbserial-XXXX1

The board shows two ports. The first is the programmer. **Use the second**, the
one whose name ends in `1`, which Sipeed's firmware passes to the FPGA's two
UART pins. Quit `cardmcud` before programming the FPGA.

`-v` prints each request. Ctrl-C quits; a second one ends a long PBKDF2 at once.
It also ends if the port goes away.

`-l n` spoils one answer in `n`, for testing whoever asks: in turn it is left out,
cut short, or has a byte changed, and with `-w ms` every fourth comes that much
late.

## Use the core

    struct cardmcu mcu;
    cardmcu_init(&mcu, "MAME cardmcu 0.2", random_bytes, ctx, 0);
    n = cardmcu_request(&mcu, req, reqlen, resp, sizeof resp);

`resp` should have 2,048 bytes. The last argument of `cardmcu_init` limits
the rounds of protocol 1's PBKDF2; 0 is no limit, and then a request can ask for
hours of work.
`cardlink.h` shows the loop that takes frames from bytes; its
`cardlink_rx_idle()` must be called when the line has gone quiet.

No branch and no table lookup depends on a key, a password or data. Lengths and
round counts do show in the time taken, and Monocypher's arithmetic is constant
time only where the processor's multiply is. Keys are not wiped from the stack.

## Build the BL616 firmware

It wants `bouffalo_sdk` v2.3.27:

    git clone --branch v2.3.27 --depth 1 https://github.com/bouffalolab/bouffalo_sdk

With T-Head's own GCC (`riscv64-unknown-elf-gcc` 10.4) on the path:

    cd bl616
    make BL_SDK_BASE=/path/to/bouffalo_sdk

T-Head has no macOS build of it. The way this has been built is with xPack's
`riscv-none-elf-gcc` 15.2.0, which has one, and a copy of the SDK changed to
suit it:

    ./sdk-upstream-gcc.sh /path/to/bouffalo_sdk         # once
    make BL_SDK_BASE=/path/to/bouffalo_sdk CROSS_COMPILE=riscv-none-elf-

The result is `build/build_out/cardmcu_bl616.bin`. UART1 is on GPIO11 (out) and
GPIO13 (in) at 2,000,000 baud. Random numbers come from the chip's generator;
everything else is the portable code, not the chip's engines.
