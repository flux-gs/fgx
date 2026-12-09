# Predicting hardware time from MAME: the 1 MHz bus

Status: approved by Chris 2026-12-08.  Plan: `2026-12-08-bus-model-plan.md`.

## Why

MAME models the 65816 closely at a given speed.  What it does not model is
the IIgs's slow side: every access that leaves the accelerator's fast RAM --
a card's registers, a card's ROM, the Mega II's banks $E0/$E1, a write the
shadow register copies to them -- takes a 1 MHz bus cycle on a real machine.
Measured 2026-11-18, a slot I/O read costs about 1.5 us beyond a fast-RAM read
on Chris's TransWarp GS against about 0.4 us in stock MAME at 7 MHz, and a
storage card spends most of a copy executing its own slot ROM.  So a MAME
figure for anything that touches a card or the screen is optimistic by an
amount nobody can see.

The goal is an estimate, not an exact figure: close enough to say whether a
change that helps under MAME helps on the machine, and by about how much.

## Approaches

1. **Probes and counts (chosen).**  busrate measures what each class of slow
   access costs on a machine; MAME counts each workload's accesses of each
   class; a host script adds the difference.  All in this repository, and a
   prediction can be checked on the hardware.
2. Probes that calibrate MAME itself, so every MAME figure reads as hardware
   time.  Most convenient, but MAME work outside this repository, to be kept
   up; the probes of approach 1 are its input, so it can follow.
3. Probes only, a table of per-class costs.  Predicts no workload.

## Design

**Classes.**  On the IIgs with FGX's settings (I/O and language card
shadowing on, SHR shadowing on, text and hires shadowing off --
`src/kernel/main.s`), the slow side is:

| Class | Accesses |
|---|---|
| `io_rd`, `io_wr` | offsets $C000-$C0FF in banks $00, $01, $E0, $E1: card registers and soft switches |
| `slow_rd`, `slow_wr` | offsets $C100-$CFFF in banks $00, $01 (card ROM, $C800 space; instruction fetches included), and the rest of banks $E0, $E1 |
| `shadow_wr` | writes to bank $01 $2000-$9FFF, which the SHR shadow copies to $E1: every console pixel |

**Probes.**  `busrate b` times a loop of each class against the same loop on
fast RAM and prints the extra nanoseconds per access, with the fast loop's
own time:

    BUS ram=373 io_rd=968 io_wr=... slow_rd=... slow_wr=... shadow_wr=...

`io_rd` reads $E0C019 (RDVBLBAR); `io_wr` writes $E0C022 (TBCOLOR, read/write
per the Firmware Reference, Appendix E) with the value read from it; `slow_rd`
and `slow_wr` read and rewrite a byte of $E12000; `shadow_wr` rewrites a byte
of $012000.  Every write puts back the byte that was there, so nothing on the
screen changes.  The loops run with interrupts as they are; busrate already
waits for a VBL edge and runs long enough that a tick is under 1%.

**Counts.**  The fgxdebug plugin, when a manifest says `"bus_count": true`,
taps those ranges and counts each class from the primary command's paste
until the dump.  `dump.json` gains `bus_counts`.  Taps on these ranges only
slow the emulator a little; the emulated time is unchanged.

**Prediction.**  `tools/busmodel.py` reads a run's `dump.json` and two
profiles, the MAME one the run was made under and the hardware one:

    T_hw = T_mame * r + sum over classes of n_c * (h_c - m_c * r)

where `T_mame` is the run's emulated time from paste to dump, `n_c` the
count, `m_c` and `h_c` the extra cost per access on each, and `r` the
hardware's fast-loop time over MAME's (the CPU speed ratio).  Profiles live in
`tools/busmodel.json`, one per machine, each a `busrate b` line.

**Use.**  Make the run with `FGX_MAME_PRIMARY=inject` (typing time then costs
one frame, not six a character) and with MAME at the target's speed
(`FGX_MAME_A2CFG=7`, 16 MHz, for a 15 MHz TransWarp; the ratio `r` takes up
the difference).

## Not modeled

The TransWarp GS's 32 KB read cache and its write penalty (about 0.22 us a
write, measured 2026-11-24).  They are accelerator-specific and make the
CPU side of kernel-heavy paths up to about 1.8x slower on that machine than a
tight loop predicts, so a prediction for a CPU-bound path will read fast.
Disk and network devices' own latency beyond their bus accesses is not
modeled either.

## Check

Predict `cat` and `cp` of a 396 KB file, `head -1100` to the console, and
`busrate b` itself, and time them on Chris's IIgs (driven over telnet).  The
aim is within about 20% for bus-bound work.
