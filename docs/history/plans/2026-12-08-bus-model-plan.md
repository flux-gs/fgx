# Bus model Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Predict a workload's time on a real IIgs from a MAME run, by measuring what each class of 1 MHz bus access costs on each machine and counting a workload's accesses of each class under MAME.

**Architecture:** `busrate b` (a /testbin program) probes five access classes and prints a profile line; the fgxdebug plugin counts the same classes during a test run; `tools/busmodel.py` combines a run's counts with two profiles.

**Tech Stack:** fcc C with inline 65816 asm (busrate), MAME Lua (fgxdebug), Python 3 (run.py, busmodel.py).

**Spec:** `docs/history/plans/2026-12-08-bus-model-design.md`

## Global Constraints

- Classes and ranges exactly as the design's table: `io_rd`/`io_wr` = offsets $C000-$C0FF in banks $00 $01 $E0 $E1; `slow_rd`/`slow_wr` = $C100-$CFFF in banks $00 $01 plus all other offsets of $E0 $E1; `shadow_wr` = writes to $01:2000-$01:9FFF.
  (Revised after Task 4's check on the hardware: the design's table now puts card ROM in `io_rd`/`io_wr` and adds `wr`, and the count window opens when the command is typed in.  See its Status and Results.)
- Every probe write puts back the byte it read.  Probe addresses: io_rd $E0C019, io_wr $E0C022, slow $E12000, shadow $012000.
- Formula: `T_hw = T_mame*r + sum n_c*(h_c - m_c*r)`, `r` = hardware fast-loop time / MAME fast-loop time.
- FGX rules: ASCII only, comments describe current state, commit bodies informational with no trailers, gate before push, headless MAME only.
- Hardware runs on Chris's IIgs need it on and his OK at the time.

## Review Focus

1. A probe loop whose fast-RAM baseline is not the same instruction mix as the slow loop (the difference would then not be the bus cost).
2. Counters counting boot accesses (must start at the paste).
3. MVN/MVP and 16-bit accesses counted per byte, as the bus does.
4. A profile measured while the console is scrolling (busrate prints after timing, never during).
5. `r` taken from a loop the TransWarp's cache flatters; documented, not corrected.

---

### Task 1: busrate's bus probe, and busrate in the tree

**Files:** Modify `src/userland/busrate/busrate.c`; add the two `busrate` rows to `tools/ninja/manifest.json`; create `tools/mame_test/tests/busprobe.json`, `tools/mame_test/busprobe_check.py`.

- [ ] **Step 1: the test.** `busprobe.json`: command `/testbin/busrate b; /testbin/busrate 64`, expects `BUS ram=` and `BR reps=64`, `check_script: busprobe_check.py`.  The check parses both lines from `dump.txt` and fails unless every BUS field is a number >= 0 and `io_rd` is within 15% of the BR line's `extra_ns` (the same measurement two ways: a positive control on the arithmetic).
- [ ] **Step 2:** run it; expected FAIL (no `b` mode).
- [ ] **Step 3:** add `busrate b`: for each class a loop of 65,536 accesses (8-bit, `LDX #0 ... DEX BNE`) timed `reps` times against the same loop on fast RAM ($000300, as `ramloop`); writes as read-then-write of the same address in both loops; print `BUS ram=<ticks> io_rd= io_wr= slow_rd= slow_wr= shadow_wr=` in ns, `(t - ram) * 254 / reps` as the BR line computes.
- [ ] **Step 4:** run; expected PASS.  Record the line at `FGX_MAME_A2CFG=1` (7 MHz) and `=7` (16 MHz).
- [ ] **Step 5: commit** `busrate: a probe of what each kind of 1 MHz bus access costs`.

### Task 2: the plugin counts each class

**Files:** Modify `tools/mame_test/plugins/fgxdebug/init.lua`, `tools/mame_test/run.py` (pass `"bus_count"` to the plugin config; add it to the known manifest keys); create `tools/mame_test/tests/buscount.json`, `tools/mame_test/buscount_check.py`.

- [ ] **Step 1: the test.** `buscount.json`: `"bus_count": true`, command `/testbin/busrate b`.  The check reads `dump.json` `bus_counts` and fails unless each class is at least the probe's own known count (65,536 x reps of each; io_wr, slow_wr and shadow_wr loops read too) and fails if `bus_counts` is absent.
- [ ] **Step 2:** run; expected FAIL (no `bus_counts`).
- [ ] **Step 3:** in fgxdebug, when configured: read and write taps on $00C000-$00CFFF, $01C000-$01CFFF, $E00000-$E1FFFF, and a write tap on $012000-$019FFF; classify per the Global Constraints; count only from `paste_frame` on; emit `"bus_counts": {...}` and `"bus_count_from": <frame>` in the dump.
- [ ] **Step 4:** run; expected PASS.  Also run `smoke` with `bus_count` off to see no change.
- [ ] **Step 5: commit** `mame_test: count each run's 1 MHz bus accesses`.

### Task 3: the predictor

**Files:** Create `tools/busmodel.py`, `tools/busmodel.json`.

- [ ] **Step 1:** `--self-test` with a synthetic dump and profiles whose answer is worked by hand (r = 2, one class: `T_hw = 10*2 + 1000*(1500 - 400*2) ns = 20.0007 s`); expected FAIL before the code exists.
- [ ] **Step 2:** implement `busmodel.py DUMP.json --mame NAME --hw NAME`: `T_mame` = (`frame` - `bus_count_from`) / 60; print T_mame, T_hw and each class's contribution.  `busmodel.json` holds the Task 1 MAME lines as `mame7` and `mame16`.
- [ ] **Step 3:** self-test PASS.
- [ ] **Step 4: commit** `busmodel: predict a run's time on a real IIgs from its bus accesses`.

### Task 4: the hardware profile, and the check

- [ ] **Step 1:** with Chris's OK, pull `busrate` to the IIgs (`pushd.py`) and run `busrate b` three times; add the median line to `busmodel.json` as `twgs15`.
- [ ] **Step 2:** under MAME (`FGX_MAME_A2CFG=7`, `FGX_MAME_PRIMARY=inject`, `bus_count`) run `cat F >/dev/null`, `cp F /tmp/x`, `head -1100 G >/dev/console` for a 396 KB F and a text G, and `busrate b`; predict each with `--hw twgs15`.
- [ ] **Step 3:** time the same on the IIgs with `/bin/time`; record predicted, measured and the error in the design doc's status and the ROADMAP's Performance campaign.
- [ ] **Step 4: commit** `busmodel: the TransWarp GS profile and how close it comes`.

### Task 5: documents

- [ ] `docs/testing.md`: a short "Predicting hardware time" section: the three pieces, the two environment settings, what is not modeled.  Commit `docs: predicting hardware time from a MAME run`.
