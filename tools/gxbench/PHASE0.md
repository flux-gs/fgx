# Genesis recomp on FGX: Phase 0 report

Date 2026-12-20. Plan: `~/Downloads/fgx-genesis-recomp-plan.md`.

**Status: PROVISIONAL.** The work used MAME and the RTL only. No real IIgs
or card was used. Hardware figures below are model estimates (marked
*est.*), not measurements. The hardware package
(`~/Downloads/fgx-gxbench-phase0-20261220/`) repeats every measurement on a
real machine.

## Decision

**Recommendation: suspend the full Genesis Recomp runtime investment.** The
CPU side fails twice, and both failures are structural. The display side is
workable but needs dedicated transfer code and a few gateware changes.

| Gate (plan 0E) | Finding |
|---|---|
| CPU work | Emitted-style recompiled 68000 code runs at **~9,000–10,400 68K insns/s** on a 15 MHz TransWarp GS (*est.*; 15,000–17,500 measured in MAME at 16 MHz). A real 68000 runs about 625,000 of these instructions a second, so this is **1.4–1.7% of real time, roughly 60× short**. One "unit" of 442 68K instructions takes 49 ms (*est.*), and a frame allows 16.7 ms. |
| Code size | fcc emits **~250–420 bytes of 65816 per 68K instruction** for this style of code (measured from the generated assembly). A typical game is 40–50K instructions, which would need about **10–20 MB of code**. An FGX program can hold about 448 KB of code (7 banks), and the user bank pool is 3.5 MB. |
| Display, nominal Genesis-like frame, no game CPU | 80 sprites with half changing each frame, one 23-cell map column, 768 B of pattern churn, 368 B of audio and 16 palette entries. MAME: p50 24.5 ms, p99 27.1 ms, steady 30 fps. TransWarp GS (*est.*): p99 **47.5 ms (~21 fps)**. Almost all of this is C overhead. The card I/O itself is about 1,690 register writes, a **~3.2 ms floor** (*est.*). |
| Display, light frame | 80 sprites, 25% changing, scroll and text counter only: p99 **10.5 ms (*est.*)**, 37% margin. This holds 60 Hz. |

Under the plan's gate, the combined nominal workload falls in **"below 30
frames/s: suspend the full runtime investment"**, even with no game code
running. The display shortfall could be fixed with hand-written transfer
paths. The CPU shortfall cannot be fixed by optimisation: hand-written
big-endian loads gained only 14%.

The 65816 at accelerated speed can still drive this card as a 2×-scaled
Genesis-style VDP. A **native 65816 game** using the card is viable. So is a
**68000 soft core in the FPGA** with the IIgs as host, but that is a
gateware project, not a recompiler port. Either one would be a different
project.

**Limiting resource:** CPU throughput for translated code, followed by
memory for translated code. **Fastest useful next experiment:** run
`phase0.sh` on the real machine, about an hour. It confirms or corrects the
1.8 µs/access I/O cost, the write-through penalty and the VBL-miss rate, and
it measures blitter completion, which MAME cannot.

## What was run

- fgx `cec3a5b69ed0` on branch `feat/a2fpga` (the documented revision). The
  only local change was an unrelated `vendor/zsh-2.3.1/help/TRAP`. The
  gateware is the `a2fpga/` subtree of the same commit.
- No bitstream ID could be read, because there was no hardware. MAME
  reports a zero build timestamp. The last hardware test package is
  `a2n20v2-fgx-20261212c.fs` (sha256 `9873fa57…1372d`). The board TODO
  records the last verified build as 2026-12-12, running on a ROM 03 IIgs.
- MAME: Ample's 0.288 fork from `~/Desktop/work/ccc-ample/build/mame`, cloned
  copy-on-write into the scratch dir and rebuilt with **this tree's** card
  model (`a2fpga/emulation/mame`). The ccc-ample binary dates from August
  and predates the tile and sprite engines. The 65816 ran at
  `FGX_MAME_A2CFG=7` (16 MHz ZipGS, the profile `busmodel.json` maps to the
  TransWarp GS) and at `=1` (7 MHz).
- Genesis Recomp: `mstan/segagenesisrecomp` `d05bf12a6d4d` (2026-12-17),
  emitter submodule `m68k-recomp-core` `9f393c7bf01f`. A synthetic 64-byte
  68000 program, with no game data, went through the generator.
- `NOTES.md` and `card-graphics-summary.md` were not supplied (not found on
  this machine). Register semantics were checked against
  `GS_EXTENSIONS.md`, the RTL and the MAME model.
- Hardware estimates come from `tools/gxmodel.py`. It applies
  `tools/busmodel.py`'s formula row by row, using exact per-row counts of
  card and DOC accesses. The counting was validated: the plugin measured
  819,796 card writes where gxbench predicted 819,800 (`gxval25`/`gxval225`).

Machine deviations, outside this work: `cadius` is x86-only and this Mac has
no Rosetta. The ProDOS scratch fixture could not be built (`FGX_ALLOW_STALE=1`),
and the harness ran with a no-op `cadius` on PATH (it is unused on UFS
images). The default `python3` lacks PIL; `python3.11` has it.

## Discrepancies between the plan, the docs, the RTL and MAME

1. **The sprite limit is 64 strips (16-pixel tile rows) per line, not
   "1,024 pixels".** Strips are counted per tile column that is on screen,
   transparent ones included. Behind-layer and front sprites share the
   budget. A sprite that crosses the limit is **truncated strip by strip**,
   not dropped whole (`card_layers.sv` `S_STRIPS`). Captures: 15 and 16
   64×64 sprites are all shown, and the 17th is dropped
   (`results/gxover1{5,6,7}.png`). The RTL testbench covers 64 strips plus
   both layers plus the bitmap with no late lines.
2. **Latch timing.** The RTL takes scrolls, layers and the sprite table at
   HDMI line 738, 18 lines into the 30-line blank. The sprite copy takes 512
   clocks, about 9.5 µs. MAME takes everything at the start of the blank,
   instantly.
3. **Card VBL (`$C0BE[2]`) is a level, not a latch.** Polling it with
   interrupts on missed **1–2% of card frames** (3 of 300 in one run, 11–17
   of 600 in the frame loops). With interrupts off it missed none. Some
   kernel interrupt work outlasts the 667 µs blank.
4. **Clocks.** On hardware, HDMI runs at exactly 60.000 Hz and the IIgs at
   about 59.92 Hz, two independent clocks. In MAME they measure identical
   (262.00 IIgs lines per card frame), so MAME cannot show beat effects.
5. **Late-line and dropped-write counters exist in the RTL** (`late_lines_o`,
   `indexed_write_drops_w`), but only on the debug overlay. Software cannot
   read them.
6. **MAME's card does fills, copies and memory writes instantly.** The write
   queue never fills, so blitter completion and queue-full behaviour are
   hardware-only measurements.
7. **There is an onboard programmable CPU** (BL616, behind a 2 KB mailbox
   at UART speed). It is no use for graphics, but the plan's "do not assume"
   is satisfied in the cautious direction.
8. **The palette is live and there is no readable HDMI line counter**, so
   mid-frame palette or scroll changes cannot be timed.

## Measurements

All times are µs. "MAME" means measured in MAME at 16 MHz; "*est.*" means
TransWarp GS 15 MHz, estimated. Raw CSVs are in `results/`.

### 0A Timers

- Timer: the IIgs vertical counter gives 63.7 µs lines, independent of CPU
  speed. `ticks()` counts IIgs frames. Measured 262.00 lines per frame.
  Reading the counter needs a high-low-high read with retry, because the
  first version stepped back one line when it crossed a line boundary
  between the two reads.
- `ticks()` syscall: 75–83 µs (MAME).
- Card VBL poll: 892–907 polls per frame (MAME); 1.8 µs per poll (*est.*).
  Misses are as in discrepancy 3.
- Console recovery: every run's `card_close` returned the console. The
  unchanged `cardtiles` demo rendered correctly
  (`results/cardtiles_unchanged.png`) and reports 28 fps with 128 sprites at
  7 MHz.

### 0B Transfers (`results/xfer_*.csv`)

| Operation | MAME | *est.* | *est.* µs/byte |
|---|---:|---:|---:|
| Stream 1 KiB, C library loop | 1,308 | 3,085 | 3.01 |
| Stream 1 KiB, 8× unrolled asm | 975 | 2,708 | 2.64 (≈370 KiB/s) |
| Register file, 512 B | 808 | 1,764 | 3.45 |
| Register reads, 512 | 642 | 1,559 | 3.0 per read |
| Sprite descriptors, contiguous: 1 / 16 / 80 / 160 / 256 | 142 / 392 / 1,642 / 2,753 / 4,975 | 180 / 660 / 2,924 / 5,243 / 9,030 | ~4.4 |
| Sprite descriptors, scattered: 16 / 80 / 256 | 1,475 / 7,475 / 22,197 | 1,922 / 9,703 / 29,092 | ~15 (C call overhead) |
| Pattern 256 B / 1 KiB / 2 KiB | 392 / 1,086 / 1,642 | 857 / 2,843 / 5,073 | 2.5–3.3 |
| Blitter submit + drain (13-byte packet) | 142 | 187 | completion is hardware-only |
| Scroll registers (9 B) | 100 | 130 | |
| Palette 16 entries / 256 entries (C setup) | 433 / 6,308 | 543 / 7,979 | |
| DOC audio 368 B, transfer only / with C generation | 475 / 4,142 | 1,119 / 5,262 | 3.0 |

At the plan's 3 ms transfer budget, the best path carries **~1,100 bytes a
frame** (*est.*). Coalescing sprite updates into runs matters far more than
raw bandwidth. A scattered update costs ~120 µs a sprite in the current C
path; an asm path would be ~20 µs (10 accesses × 2 µs).

### 0C CPU (`results/cpu_*`)

The workload is `src/userland/gxbench/gxcpu.c`, written in the emitter's style:
global register struct, eager status-register rebuild, out-of-line
big-endian bus calls, per-instruction cycle bookkeeping, JSR/RTS through a
guest stack, and indirect calls resolved by binary search. Checksums match
the desktop build (`cc -DHOST`) at 20 and 320 units (`0e26a70c`,
`10e8514b`) for all three variants.

| Variant | MAME ms/unit | *est.* ms/unit | Bytes written/unit | 68K insns/s *est.* |
|---|---:|---:|---:|---:|
| 0: C | 29.5 | 49.1 | 73,447 | 8,995 |
| 1: asm big-endian loads | 25.3 | 42.5 | 64,656 | 10,407 |
| 2: guest RAM in its own bank | 29.2 | — | — | as 0 (fcc pointers are always far) |

Code size (`results/gxcpu_codesize.txt`): `g_copy` takes 2,930 B for 7 68K
instructions; `g_objects` takes 3,971 B for 19 (memory access out of line);
the whole workload is 12.5 KB. The write-through penalty (213 ns a byte on
the TransWarp GS) adds ~45% to C code on hardware. fcc's output is
store-heavy, at 166 bytes written per 68K instruction.

### 0D Combined (`results/frame_*`, columns in `gxbench.c`)

| Frame (S sprites, D % changed, W CPU units, M map cells, P pattern bytes, A audio, Q palette) | MAME p50 / p99 | *est.* p99 | Verdict *est.* |
|---|---:|---:|---|
| Baseline: scroll, text counter, key, timing | 1,019 / 1,082 | 1,872 | 60 Hz |
| S80 D25 | 5,923 / 6,114 | 10,498 | 60 Hz, 37% margin |
| S80 D50 | 8,152 / 8,407 | 14,540 | 60 Hz, 13% margin |
| S80 D100 | 12,101 / 12,165 | 21,277 | 45–59 fps |
| S160 D100 / S256 D100 | 23,312 / 36,624 (p50) | 45,543 / 68,844 | below 30 |
| S80 D50 + M23 | 11,401 / 11,719 | 20,213 | 45–59 fps |
| + P768 every frame | 20,063 / 22,675 | 39,540 | below 30 |
| + A368 + Q16 (**nominal**) | 24,522 / 27,133 | 47,536 | below 30 |
| Nominal + 1 CPU unit (442 68K insns) | 54,203 / 56,751 | 96,722 | below 30 |
| Nominal, P2048 every 8 frames | 16,178 / 37,643 | 64,233 | below 30 |
| Nominal at 7 MHz (MAME) | 57,579 / 63,248 | — | ~15 fps |
| Soak: nominal ×18,000 frames | 24,649 / 27,324, max 107,451 | 47,853 | steady 30 fps in MAME |
| Soak: S80 D25 ×3,600 | 5,923 / 6,178 | 10,604 | 60 Hz, 68 missed VBLs (1.9%) |

- Frames that hold 60 Hz still miss 1–2% of VBLs (discrepancy 3).
- Occasional **~100 ms stalls** (max column) appear with ordinary FGX
  background activity (update/cron).
- Pattern and audio rows include generating their data in C. A real
  runtime would convert Genesis 4bpp tiles in C, which costs about the
  same.

### Geometry (`results/gxgeom{1x,2x}.png`)

- **2×** (each Genesis pixel is 2×2 card pixels, 4×4 HDMI): 640 wide fills
  the width exactly, and only 180 of 224 lines fit. 44 lines (19.6%) are
  lost; the edge-marker rows at top and bottom are gone. At 2×, a 16×16 card
  tile *is* an 8×8 Genesis cell, the 64×64 map *is* the largest Genesis
  plane, and 1–4-tile sprites *are* Genesis sprite sizes. Proportions are
  correct.
- **1×**: the full field is kept, boxed at 640×448 HDMI pixels (50% × 62% of
  the screen). Genesis 8×8 cells must be composited into 16×16 card tiles,
  2×2 at a time, which multiplies patterns. The map wraps at 1024, not 512,
  so each cell write needs 4 map copies.
- Recommendation: use 2× with a vertical camera window, and redraw the HUD
  in the text layer. It is the only mode in which the hardware model
  matches.

## The six questions

1. **Smallest accelerator for the measured workload:** none. Even display
   alone at nominal load needs a hand-written transfer path. The light
   display frame holds 60 Hz on a 15 MHz TransWarp GS (*est.*). At 7 MHz,
   the nominal frame runs at about 15 fps even in MAME.
2. **CPU time left after display, audio and OS:** with today's C paths,
   none. With an asm transfer path (about 3.2 ms I/O, plus 1.9 ms baseline
   and 1.1 ms audio), about 10 ms are left. That is about 90 translated 68K
   instructions a frame, roughly 1% of a 68000 (*est.*).
3. **Visible area:** see Geometry. 2× loses 44 of 224 lines; 1× keeps
   everything at half size. No 720p mode avoids the choice.
4. **Gateware.**
   - **Already works:** two wrapping layers; 256 sprites with flips and a
     behind bit; the 64-strip line limit, as documented; VBL latching; page
     flips; the blitter; text overlay.
   - **Missing, in order of value:**
     - A 4bpp-source, 2×-scaled pattern upload mode. A Genesis tile is 32 B
       instead of 256 B, so pattern bytes drop by 8×.
     - A latched VBL flag or readable frame counter.
     - A sprite-table shadow, or bulk upload that skips unchanged entries.
     - Per-tile palette select (4×16).
     - Per-tile priority.
     - Per-line horizontal scroll and per-column vertical scroll (Genesis
       parallax).
     - Readable late-line and drop counters.
     - Shadow/highlight and a window plane.
5. **Generated C at scale:** it does not fit. It is 25–45× over the code
   ceiling and ~60× short on speed. The emitter also needs uint64 carry
   arithmetic, C99, and over 512 locals in long routines. Its runtime needs
   SDL2, threads, C++ (ymfm) and minicoro context switching, and its 4 MB
   and 64 KB static arrays each overflow the data segment. The Genesis
   generator files are PolyForm Noncommercial.
6. **What would change the recommendation:**
   - Real hardware showing I/O or write-through costs several times lower
     than the TransWarp GS profile. This would help the display side only.
   - A translator emitting less than ~10 B per 68K instruction while running
     faster than 24 65816 cycles per instruction. That is hand-port
     territory, not recompilation.
   - A 68000 core in the card's FPGA, with the IIgs as host. That would be a
     gateware project; the Tang Nano 20K is at 45% logic use.

## Memory map (gxbench, as built)

- Code segment: 35,760 B. Data: 29,544 B. Of the code, 12.5 KB is the 68K
  workload.
- `malloc` of $F000 B or more gets its own bank (variant 2 got bank $23).
- The card's SDRAM map is in `GS_EXTENSIONS.md`: tiles at word $0C0000,
  maps at $0E0000/$0E0800, pages at $1A0000/$1B0000.
- A Genesis title would need:
  - ROM (0.5–4 MB) in far banks.
  - 64 KB of work RAM, more than one whole data segment.
  - Native VRAM held in card SDRAM, which cannot be read back, so a shadow
    copy in host RAM.

## Reproduce

```sh
make -C toolchain && python3 tools/ninja/gen.py && ninja release
cc -DHOST -O2 -o gxcpu src/userland/gxbench/gxcpu.c && ./gxcpu 320   # 10e8514b
# MAME (the card model needs a MAME built with a2fpga/emulation/mame):
export MAME=/path/to/mame FGX_MAME_A2CFG=7   # plus this machine's FGX_MAME_* vars
python3 tools/mame_test/run.py --headless --no-state --fresh gxxfer
python3 tools/mame_test/run.py --headless --no-state --fresh -j3 gxframe gxsoak \
    gxcpu0_20 gxcpu0_320 gxcpu1_20 gxcpu1_320 gxval25 gxval225 \
    gxover15 gxover16 gxover17 gxgeom1x gxgeom2x gxsmoke
python3 tools/fgxfs.py cat /tmp/fgx_test_gxxfer/fgxroot.fs /root/gxbench.csv > x.csv
python3 tools/gxmodel.py xfer x.csv             # or: frame F.csv / cpu SMALL LARGE 300
```

Harness notes:

- Output goes to the card's console, which the harness's screen dump does
  not see. Results are read back from `/root/gxbench.csv`.
- Prompt detection is unreliable while a program holds the card. Card runs
  end on `timeout_s`.
- A non-card run must `sync` before the prompt, or the CSV is lost in the
  buffer cache.
