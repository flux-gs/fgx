# Predicting hardware time from MAME: the 1 MHz bus

Status: approved by Chris 2026-12-08 and built.  Plan:
`2026-12-08-bus-model-plan.md`.  Revised the same day after the check on the
hardware (Results, below): card ROM moved into the I/O class, and every write
became a class of its own.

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
| `wr` | every byte written, anywhere |
| `io_rd`, `io_wr` | the I/O space, offsets $C000-$CFFF in banks $00, $01, $E0, $E1: card registers, soft switches, card ROM and the $C800 space (instruction fetches included) |
| `slow_rd`, `slow_wr` | the rest of banks $E0, $E1, the Mega II's own memory |
| `shadow_wr` | writes to bank $01 $2000-$9FFF, which the SHR shadow copies to $E1: every console pixel |

The I/O space is "always active" in banks $E0 and $E1 (Firmware Reference,
Figure H-1), so card ROM is I/O in all four banks.  `wr` is there because an
accelerator that caches reads still puts every write through to the machine's
own memory; a slow write costs `wr`'s extra and its own class's.

**Probes.**  `busrate b` prints the ticks of a loop of stack reads with no
store in it (`ram`, the machine's speed), the same loop of stores against it
(`wr`, ns a byte written costs beyond a byte read), and for each slow class
the extra nanoseconds per access of a loop against the same loop on fast RAM:

    BUS ram=113 wr=212 io_rd=1818 io_wr=1779 slow_rd=-17 slow_wr=1058 shadow_wr=1050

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
hardware's store-free loop time over MAME's (the CPU speed ratio).  Profiles live in
`tools/busmodel.json`, one per machine, each a `busrate b` line.

**Use.**  Make the run with `FGX_MAME_PRIMARY=inject` (typing time then costs
one frame, not six a character) and with MAME at the target's speed
(`FGX_MAME_A2CFG=7`, 16 MHz, for a 15 MHz TransWarp; the ratio `r` takes up
the difference).

## Not modeled

The TransWarp GS's 32 KB read cache: the store-free loop always hits it,
kernel code does not (misses cost 24-35% of a kernel path's time in the
2026-11-24 cache simulation), so a prediction for a CPU-bound path reads fast.
Disk and network devices' own latency beyond their bus accesses is not
modeled either, and MAME's disk card is not the machine's: its firmware's
accesses are what a storage run counts.

## Check

Predict `cat` and `cp` of a 396 KB file, `head -1100` to the console, and
`busrate b` itself, and time them on Chris's IIgs (driven over telnet).  The
aim is within about 20% for bus-bound work.

## Results

Chris's IIgs (ROM 03, TransWarp GS at 15.4 MHz, CFFA3000), 2026-12-08,
against runs at 16 MHz in MAME with `FGX_MAME_PRIMARY=inject`.  The profile
is the median of six `busrate b` runs; one run to the next, `io_rd` ranged
1,545-2,057 ns and `wr` 204-264 ns.

| Workload | MAME | Predicted | Measured | Error |
|---|---|---|---|---|
| `busrate b` | 20.2 s | 36.2 s | 41.5 s | -13% |
| `head -1100 tcsh.1 >/dev/console` | 9.6 s | 17.2 s | 30.1 s | -43% |
| `cp /bin/tcsh /tmp/x` | 5.2 s | 19.7 s | 9.6 s | +105% |
| `cat /bin/tcsh >/dev/null` | 2.6 s | 9.6 s | 1.3 s | +640% |

The first version, with card ROM in the slow class and no write class, gave
-25% and -57% on the first two.  What the check found:

- The TransWarp GS caches reads of bank $E1: `slow_rd` is about 0 there.
  Card ROM, in the I/O space, is not cached, which is why it left that class.
- `wr` is about 210 ns, as the 2026-11-24 measurement had it; on `busrate b`
  it is 7 of the 13 seconds the bus and writes add.
- The console is still 43% under.  Its 2.7 million shadowed stores and 14.6
  million bytes written are counted and charged; the rest is CPU time the
  model scales by a loop that never misses the cache.
- Storage cannot be predicted from MAME.  Its disk card's firmware makes 3.7
  million I/O-space accesses to `cat` a 396 KB file, which on the machine
  would cost 6 s; the CFFA3000 did it in 1.3 s.
