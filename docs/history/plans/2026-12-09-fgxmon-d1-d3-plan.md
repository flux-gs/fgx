# fgxmon D1-D3 Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** A classic desk accessory, `fgxmon`, that opens from Ctrl-OA-Esc on a running or wedged FGX and shows memory, vectors, tasks, wait and deferred work, the kernel log, the console state and the banks, read-only.

**Architecture:** 65816 assembly in Merlin32, linked by Merlin32 as one OMF load segment (`TYP $B9`), loaded at boot by the existing `loadcda`. Kernel addresses come from a generated include (`tools/gen_kernel_exports.py`, as every module's do); structure layouts from PUTting the kernel's own EQU headers. It renders into an 80x24 buffer in its block and copies that to the 80-column text page in `$E0`/`$E1`. The MAME harness learns to press ADB keys, poke memory and decode the text page, and one manifest walks every panel.

**Tech Stack:** Merlin32 (OMF link), ninja via `tools/ninja/gen.py`, Python 3 generators, MAME Lua plugin `tools/mame_test/plugins/fgxdebug/init.lua`, `tools/mame_test/run.py`.

**Spec:** `docs/history/plans/2026-12-09-fgxmon-d1-d3-design.md`, which inherits sections 2-5 of `docs/history/plans/2026-09-15-fgxmon-monitor-cda.md` (the parent). Read both.

## Global Constraints

- No change to the kernel, `cda.mod` or `loadcda`; no byte in bank 0, the core, far or tty banks.
- fgxmon makes no system call and calls no FGX code; it writes only its own block, the text page `$E0:0400-07FF`/`$E1:0400-07FF`, and `$E0C010`.
- It reads `$C000-$CFFF` in banks `$00 $01 $E0 $E1` only at these switches: `$C000` (KBD), `$C010` (strobe), `$C019` (VBL), `$C01F` (80COL), `$C068` (STATEREG), `$C029` (NEWVIDEO), `$C035` (SHADOW).
- Every walk over kernel memory is bounded (NPROC, NMAP, `KMEM_LOGBUF_SIZE`, `MOD_BANK_MAX`, `CHARDEV_MAX`), and a zero pointer prints `not allocated`, never a read through it.
- Values print per parent section 4; a value it cannot decode prints raw plus `unknown`.
- One OMF segment; Merlin32's link file names one `SNA`.
- 65816 assembly stays with the main agent, never a subagent (standing preference).
- Every asm file declares `MX` at every width change; `tools/check_mx.py` runs on the fgxmon listing.
- ASCII only, American spelling, comments describe the current state, no attribution trailers on commits.
- MAME runs headless only: through `run.py`, or with `SDL_VIDEODRIVER=dummy`.
- The fgxmon MAME test is NOT added to the gate (the gate's seconds ratchet has no headroom); `tools/gate.sh` still runs green before any push.

## Review Focus

1. **The menu opened mid-update** (a task inside a syscall): a log head past the ring, a coremap without its terminator, a TCB with a garbage status. Expected: bounded walks, `unknown`, a finding; never a hang. Pinned by Task 7's out-of-range-head poke.
2. **A pointer not allocated yet** (`_kLogBufPtr` 0, `_procNameTblPtr` 0). Expected: `not allocated`. Pinned by Task 5's zero-name-pointer poke.
3. **A kernel that does not match** (fgxmon from another build). Expected: the refusal in words, `m` and `v` only, every other panel key answers `needs a matching kernel`. Pinned by Task 2's build-id poke.
4. **Leaving from anywhere**: Esc from the address prompt, from a scrolled panel, from the refusal. Expected: one Esc closes a prompt, the next leaves; the menu comes back; Quit returns to a shell. Pinned by Tasks 2 and 3.
5. **Opening it more than once in one boot**: scroll positions reset on each open. Pinned by Task 5 (a visit before and after the `sleep` starts).

**Poking kernel memory in a test** (Tasks 5 and 7) happens only while fgxmon is open, because interrupts are masked then and no kernel code runs; each such poke carries a `restore_frame` before the Esc that leaves, and those visits come last in the manifest.

---

### Task 1: Harness: ADB keys, pokes, and text-page snapshots

**Files:**
- Modify: `tools/mame_test/run.py` (manifest keys, config to the plugin, the `text_page` assertion, `--self-test` cases)
- Modify: `tools/mame_test/plugins/fgxdebug/init.lua` (press/release ADB fields at frames; poke bytes at frames)
- Create: `tools/mame_test/tests/fgxmon.json`

**Interfaces:**
- Produces, in manifests:
  - `"adb_keys": [[frame, "Field+Field+..."], ...]` -- frames relative to the paste (the `post_commands` axis); each listed field held 4 frames then released. A single character names the field whose keyboard codes carry that character; anything longer is a field name (`"Control"`, `"Command / Open Apple"`, `"Esc"`, `"Return"`, `"Down Arrow"`, `"Up Arrow"`).
  - `"pokes": [{"frame": N, "addr_hex": "000330", "hex": "3412"}, {"frame": N, "symbol": "_kernLogHead", "hex": "FFFF", "restore_frame": M}]` -- `symbol` resolves as `memory_regions` does (kernel bank by default, `farbank`/`ttybank` flags); with `restore_frame` the plugin saves the bytes it overwrote and writes them back at M.
  - `"text_snaps": {"name": frame, ...}` -- run.py adds regions `<name>_main` ($E00400, 1024) and `<name>_aux` ($E10400, 1024) at that frame.
  - `expect.text_page: {"name": {"contains": [...], "lacks": [...]}}`.
  - `expect.text_page_formats: [{"snap": "banks", "region": "kbank", "offset": 0, "width": 1, "format": "${:02X}  kernel"}]` -- the needle is `format` applied to the region's little-endian value, so a check can name a value the run decides (a bank the allocator handed out) without baking it.
- Produces in run.py: `decode_text_page(main: bytes, aux: bytes) -> list[str]` (24 rows of 80). Row r starts at `(r % 8) * 0x80 + (r // 8) * 0x28`; column c reads `aux[base + c//2]` when c is even, `main[base + c//2]` when odd; a byte decodes as `b & 0x7F`, plus `0x40` when that is under `0x20`.

- [ ] **Step 1: Write the failing self-tests** in run.py's `--self-test`: `decode_text_page` on a synthetic pair whose row 0 reads `AB` (aux[0]=0xC1, main[0]=0xC2) and row 9 col 3 reads `Z` (main[0x80+0x28+1]=0xDA); an unknown manifest key `adb_key` (typo) is refused; a `text_page` needle absent from the snap fails; `lacks` on an all-blank snap fails as "EMPTY"; a `text_page_formats` entry with region value `0x12` and format `"${:02X}  kernel"` passes on a snap containing `$12  kernel` and fails on one containing `$13  kernel`.
- [ ] **Step 2: Run** `python3 tools/mame_test/run.py --self-test`. Expected: FAIL naming `decode_text_page`.
- [ ] **Step 3: Implement** the manifest keys, `decode_text_page`, region expansion of `text_snaps`, `pokes` resolution, the `text_page` assertion (absence needs a non-blank snap, as `screen_lacks` does), and the plugin side: at each frame press/release fields found across `manager.machine.ioport.ports` whose tag contains `macadb`; write poke bytes through the program space with the kernel/far/tty bank resolved as regions resolve it. A field name or character that matches nothing is a fatal harness error printed with every field name it saw.
- [ ] **Step 4: Run** the self-test. Expected: PASS.
- [ ] **Step 5: Write the MAME test** `fgxmon.json`: command `echo MENUTEST`; `adb_keys` presses `Control+Command / Open Apple+Esc` at +60; `text_snaps` `{"menu": 150}`; then `Esc` at +170 (leaves the menu); `post_commands` `echo FGXMONDONE` after it; expect `text_page.menu.contains ["Control Panel", "Quit"]` and `screen_contains ["FGXMONDONE"]`. Before Step 3's plugin half exists this is RED (the menu never opens, the snap is the shell's blank text page). Run: `python3 tools/mame_test/run.py tools/mame_test/tests/fgxmon.json`. Expected after Step 3: PASS. Record in the ledger the macadb field names the plugin printed for letters, and whether `Esc` alone leaves the menu or `Quit` must be chosen (adjust the manifest to the measured behavior).
- [ ] **Step 6: Commit** `run.py: ADB keys, pokes and text-page assertions` (body: what a manifest can now say, and that the ROM's CDA menu is reachable headless).

### Task 2: fgxmon builds, loads, opens, refuses, and leaves

**Files:**
- Create: `src/cda/fgxmon/fgxmon.link.s` (`TYP $B9`, `DSK fgxmon`, `ASM fgxmon.s`, `SNA fgxmon`; no ORG, no XPL)
- Create: `src/cda/fgxmon/fgxmon.s` (header, entry/exit, PUTs the rest)
- Create: `src/cda/fgxmon/screen.s` (buffer, frame lines, body store and scrolling, blit), `src/cda/fgxmon/keys.s` (key wait and dispatch), `src/cda/fgxmon/fmt.s` (formatting)
- Modify: `tools/gen_kernel_exports.py` (`MANIFESTS['fgxmon'] = []` for now: the file still carries `KERN_BUILD_ID`)
- Modify: `tools/ninja/gen.py` (a `cda` rule and edges: `src/cda/fgxmon/kernel_exports.s` from the kexports rule; `build/fgxmon.cda` and `build/cda_fgxmon_Output.txt` from merlin32; `check_mx.py` over that listing)
- Modify: `tools/ninja/manifest.json` (stage `build/fgxmon.cda` to `disk_src/usr/fgx/cda/fgxmon.cda`)
- Modify: `.gitignore` (`src/cda/fgxmon/kernel_exports.s`, and the later generated includes)
- Modify: `tools/mame_test/tests/fgxmon.json`

**Interfaces:**
- Produces: CDA header `STR 'fgxmon'`, `ADRL Open`, `ADRL Close` (Close is `RTL`). `Open` enters by JSL and leaves by RTL with every register, D, DBR and P as it found them.
- Produces in fgxmon: `scr` (80x24 bytes, ASCII), `ScrBlit` (whole buffer to the text page, ORing `$80`), `ScrLine(row, ptr)` (write a NUL-terminated string to a row, padded with spaces), title row 0, body rows 1-21, findings row 22, key row 23; `KeyWait` (A = key, high bit clear); `EntryRec` (P, D, DBR, S and the e flag at entry), `KernOk` (nonzero when the anchor magic `$00:032D` = `$4B` and `$00:0330` = `KERN_BUILD_ID`), `KBank` (`$00:032C`).
- Produces the panel contract every later task uses: a panel is a fill routine that appends rows to the body store (up to 128 rows of 80) with `BodyAdd` and sets the findings row with `Finding(ptr)` (first finding wins; `no findings` when none). The frame shows rows `top..top+20`; Up/Down move one row, space one page, `r` re-runs the current fill, and opening a panel resets `top` to 0 (or to the end, for a panel that asks for it).
- Produces in `fmt.s` (each appends at the line cursor): `FmtHex2`, `FmtHex4`, `FmtAddr` (`$BB:OOOO`), `FmtDec` (unsigned 32-bit, commas over 999), `FmtBytes` (`45,801 bytes (44.7 KB)` over 1 KB), `FmtTicks` (`15062 (4m 11s)`), `FmtStr`, `FmtPad(col)`. The title uses `FmtHex4` and `FmtTicks`.

- [ ] **Step 1: Extend the test.** Choose fgxmon in the menu (the `Down Arrow` count measured in Task 1, then `Return`), snap `title` 60 frames later, `Esc`, then Quit as Task 1 measured; expect `text_page.title.contains ["fgxmon 1", "kernel $"]` and `screen_contains ["FGXMONDONE"]`. Second visit with `pokes` `{"addr_hex": "000330", "hex": "0000"}` before opening: snap `refuse`, expect `contains ["does not match"]`, and after `t` a snap `refuse_t` with `contains ["needs a matching kernel"]`. Run it. Expected: FAIL (no fgxmon in the menu).
- [ ] **Step 2: Implement** the link file, the ninja edges and staging, `Open` (save state, `PHK/PLB`, carve the direct page from the stack it was given, record `EntryRec`), the title line, the key line showing only the panels that exist, Esc to leave, and the refusal: on a mismatch the title says what it found and what it expected (`kernel $0000 does not match fgxmon's $8CA5`) and every key but `m`, `v` and Esc puts `needs a matching kernel` on the findings line.
- [ ] **Step 3: Measure, before masking interrupts:** whether the I flag is clear at entry; if so, `_kSystemTicks` (from the map, added to `MANIFESTS['fgxmon']`) sampled, 10 VBLs waited on `$C019`, sampled again; the title shows `heartbeat running`, `heartbeat stopped`, or `heartbeat not measured (interrupts off)`. Then `SEI` for the rest of the visit, restored on exit. Record in the ledger: the entry P/e/D/DBR/S, the 80COL state, and the heartbeat answer. If 80COL is off at entry, rule on writing `$C00D`/`$C001` and restoring them, and ledger it.
- [ ] **Step 4: Run** `ninja` then the test. Expected: PASS, both visits, and `FGXMONDONE`.
- [ ] **Step 5: Commit** `fgxmon: a desk accessory that opens, checks its kernel and leaves`.

### Task 3: The memory panel (`m`)

**Files:**
- Create: `src/cda/fgxmon/pmem.s`; Modify: `tools/mame_test/tests/fgxmon.json`

**Interfaces:**
- Produces: `pmem` draws 21 rows of 16 bytes, `$BB:OOOO  xx xx ... xx  |ascii|`, addressed by bytes rather than through the body store; `g` prompts on the findings row for up to 6 hex digits and Return (Esc cancels the prompt only); Up/Down move a row, space a page. The panel opens at `$00:0320`. A row inside `$C000-$CFFF` of banks `$00 $01 $E0 $E1` prints `$BB:OOOO  I/O, not read`; in bank `$00`/`$01` at `$D000+` the findings row names the language card state from `$C068`.

- [ ] **Step 1: Extend the test:** `m`, then `g` `00032D` Return, snap `mem`, expect `"$00:032D  4B "` (the anchor magic); then `g` `E0C000` Return, snap `memio`, expect `"$E0:C000  I/O, not read"`; then `g` `12` Esc Esc: snap `memesc` shows the menu (the first Esc closed the prompt, the second left). Run. Expected: FAIL.
- [ ] **Step 2: Implement** `pmem.s`.
- [ ] **Step 3: Run** the test. Expected: PASS.
- [ ] **Step 4: Commit** `fgxmon: the memory panel`.

### Task 4: The vectors panel (`v`)

**Files:**
- Create: `src/cda/fgxmon/pvec.s`; Modify: `tools/gen_kernel_exports.py` (the handler labels FGX installs, `lo16`), `tools/mame_test/tests/fgxmon.json`

**Interfaces:**
- Consumes: the firmware vector table at `$E1/0000-$E1/00FF` as the Apple IIgs Firmware Reference lays it out (read the table from `gs-mcp` `search_iigs_docs`, not from memory; quote the page in the commit).
- Produces: one row per vector: address, name, the JML target, and whose it is: the FGX handler's name when it matches the address FGX installs (the kernel or far bank plus the label's offset), `firmware` when it points into ROM banks `$FE`/`$FF`, `unknown` otherwise. FGX installs `$E1/0010` (`src/kernel/sim.s`), `$E1/0014` (`src/kernel/far/far.s`), `$E1/002C` (sound) and `$E1/0104` (`sim.s`); confirm each label by reading those sites. Then `os_kind $E1/00BC`, the GS/OS entry `$E1/00A8`, `$C068`, `$C035`, `$C029`, each labeled `(menu)`, and the entry record (`entered with P=.. D=.. DBR=.. S=..`). Finding: a vector FGX installs that does not point at its handler.

- [ ] **Step 1: Extend the test:** `v`, snap `vec`, expect the `$E1/0010` row to name FGX's IRQ handler and a vector FGX does not install to read `firmware` (the discriminating pair), and `(menu)` beside os_kind. Run. Expected: FAIL.
- [ ] **Step 2: Implement** `pvec.s` and the export entries.
- [ ] **Step 3: Run.** Expected: PASS.
- [ ] **Step 4: Commit** `fgxmon: the vectors panel`.

### Task 5: The tasks panel (`t`)

**Files:**
- Create: `src/cda/fgxmon/ptask.s`; Modify: `tools/gen_kernel_exports.py` (`_procNameTblPtr`, `_kCurPid`), `tools/mame_test/tests/fgxmon.json`

**Interfaces:**
- Consumes: `include/kernel.s` (PUT; `TCB_*`, `SE_*`, `TASK_*`, `WCHAN_*`, `FGX_TASK_TBL_OFF`, `TCB_SIZE`, `SE_SIZE`, `NPROC` via `include/config.s`); the scheduler table through `[$00:09A4]` (`_schedTblPtr` in the template kernel DP at `CFG_DP_KKERN` = `$0900`); names through `[_procNameTblPtr] + pid*16`.
- Produces: `WchanName(A=channel)` for Task 6's reuse: `WCHAN_KBD (console keyboard)` etc. for every `WCHAN_*` in `include/kernel.s`; a channel in the TCB table's range prints `TCB of pid N (name)`; anything else `$XXXX unknown`.
- Produces: rows `PID PPID PGRP STATE WCHAN BANK COMMAND`, one per non-`TASK_UNUSED` slot, state per parent section 4 (`R runnable`, `R running`, `S sleeping`, `Z zombie`, `T stopped`, `I creating`); the running pid (`_kCurPid`) marked. Finding: a task asleep on the TCB of a task that is unused or a zombie.

- [ ] **Step 1: Extend the test:** a `post_commands` entry after the first fgxmon visit runs `sleep 600 & ps`; the next visit, `t`, snap `tasks`, expects a row with `sleep`, `S sleeping` and `WCHAN_TIMER`. Positive control: the first visit, before the `sleep` starts, presses `t` too: snap `tasks0`, `lacks ["sleep"]`. Review Focus 2: in a late visit, with fgxmon already open, poke `_procNameTblPtr` to zero (with `restore_frame` before that visit's Esc), press `r`, snap `tasksnoname`, expect `not allocated` in the COMMAND column. Run. Expected: FAIL.
- [ ] **Step 2: Implement** `ptask.s` and `WchanName`.
- [ ] **Step 3: Run.** Expected: PASS.
- [ ] **Step 4: Commit** `fgxmon: the tasks panel`.

### Task 6: The wait and deferred-work panel (`w`)

**Files:**
- Create: `src/cda/fgxmon/pwait.s`; Modify: `tools/gen_kernel_exports.py`, `tools/mame_test/tests/fgxmon.json`

**Interfaces:**
- Consumes: `WchanName` (Task 5); the deferred-work statics, re-read from the tree before listing them (the parent appendix's list is the starting point: `_kKbdRingCount`, `_kVcSwitchReq`, `_kConRestoreReq`, `_kAlarmFiredAny`, `_kSockWakePending`, `_kYieldReq`, `_kLboltDue`, `_nTimerSleepers`; leave out any whose writer is gone, as `_kTtySigPend`'s is).
- Produces: a section per channel with sleepers (channel name, count, pids), then one row per flag (`name  set|clear  value`). Findings: `_nTimerSleepers` differs from the count of tasks asleep on `WCHAN_TIMER`; the keyboard ring holds keys while a task sleeps on `WCHAN_KBD`.

- [ ] **Step 1: Extend the test:** `w` on the visit with the `sleep`, snap `wait`, expect `WCHAN_TIMER (` with `1` sleeper and `_nTimerSleepers` with the same count; the visit before the `sleep` shows no `WCHAN_TIMER` row. Run. Expected: FAIL.
- [ ] **Step 2: Implement.**
- [ ] **Step 3: Run.** Expected: PASS.
- [ ] **Step 4: Commit** `fgxmon: the wait and deferred-work panel`.

### Task 7: The log panel (`l`)

**Files:**
- Create: `src/cda/fgxmon/plog.s`; Modify: `tools/gen_kernel_exports.py` (`_kernLogHead`, `_kernLogWrap`), `tools/mame_test/tests/fgxmon.json`

**Interfaces:**
- Consumes: the ring through `[$00:09B0]`, `KMEM_LOGBUF_SIZE`; oldest-to-newest order as `_Sys_Dmesg` (`src/kernel/syscall.s`) walks it -- read that routine, do not re-derive it.
- Produces: the ring split at line ends into rows of at most 80, opened scrolled to the newest. Findings: `log head $XXXX is past the ring` (head >= size), and the walk stops at the ring's size whatever the bytes are.

- [ ] **Step 1: Extend the test:** before the chord the command runs `dmesg | tail -1`; find the line it prints in this boot (a deterministic boot line; record which in the ledger) and expect it as the last non-blank body row of snap `log`. Review Focus 1: in the last visit, with fgxmon open, poke `_kernLogHead` to `FFFF` (with `restore_frame` before the Esc), press `l`, snap `logbad`, expect `is past the ring`; then `t` and snap `afterbad` shows the tasks panel (still responsive). Run. Expected: FAIL.
- [ ] **Step 2: Implement.**
- [ ] **Step 3: Run.** Expected: PASS.
- [ ] **Step 4: Commit** `fgxmon: the log panel`.

### Task 8: The console panel (`c`)

**Files:**
- Create: `src/cda/fgxmon/pcon.s`; Modify: `tools/gen_kernel_exports.py` (core statics `_kVcActive`, `_kVcFocus`, `_screenOwner`; a `fgxmon_far` manifest for the far-bank `CON_VT_STATE`), `tools/ninja/gen.py` (the far-listing kexports edge), `tools/mame_test/tests/fgxmon.json`

**Interfaces:**
- Consumes: `include/console.s` (`VT_RENDER_STATE` and its values); the far bank = `KBank`+1.
- Produces: active and focused console, render state by name, the screen owner as `pid N (name)` or `none`, SCB 0 and palette 0 from `$E1:9D00`/`$E1:9E00`, and the live NEWVIDEO and SHADOW values labeled `(menu)`.

- [ ] **Step 1: Extend the test:** switch to the second console before one visit (the key FGX uses, read from `ttyv.s`), snap `con`, expect `active 1`; the other visits read `active 0` (the discriminating pair). Run. Expected: FAIL.
- [ ] **Step 2: Implement.**
- [ ] **Step 3: Run.** Expected: PASS.
- [ ] **Step 4: Commit** `fgxmon: the console panel`.

### Task 9: The banks panel (`b`)

**Files:**
- Create: `src/cda/fgxmon/pbank.s`; Modify: `tools/gen_modplace.py` (`--names OUT` writes `src/cda/fgxmon/modnames.s`: per ordinal, its module names, including the network stack's ordinals 8-12 named as `tools/build_bsdnet.py` names them), `tools/gen_kernel_exports.py` (`_modBankTab`, `_coremap`), `tools/ninja/gen.py`, `.gitignore`, `tools/mame_test/tests/fgxmon.json`

**Interfaces:**
- Consumes: `MOD_BANK_MAX`; the coremap layout from `src/kernel/bank.s` (2.11BSD's `struct map` entries, size and address in 256-byte pages, ended by a zero size -- confirm against `vendor/2.11BSD/usr/sys/sys/subr_rmap.c` and name it in the commit).
- Produces: rows `$BB  kernel` / `far` / `tty`, one per loaded ordinal (`$BB  modules: net serial ...`), `$BB  fgxmon (desk accessory)` from its program bank, then the user pool's free runs and total in `FmtBytes` form.
- `gen_modplace.py --self-test` gains a case: ordinal 0's names include `cda`, ordinal 2's is `ufs`.

- [ ] **Step 1: Write the failing generator self-test**, run `python3 tools/gen_modplace.py --self-test`, expect FAIL; then extend the MAME test: `b`, snap `banks`, with `text_page_formats` against two regions the harness reads itself: `$00:032C` formatted `"${:02X}  kernel"`, and `_modBankTab` offset 2 formatted `"${:02X}  modules: ufs"`; and `contains ["fgxmon (desk accessory)"]`. Run. Expected: FAIL.
- [ ] **Step 2: Implement** `--names`, the edges, `pbank.s`.
- [ ] **Step 3: Run** both. Expected: PASS.
- [ ] **Step 4: Commit** `fgxmon: the banks panel`.

### Task 10: Documentation, the whole run, and the hand-over

**Files:**
- Create: `src/userland/man/pages/man8/fgxmon.8` (and its preformatted `cat8/fgxmon.0` through the existing `manfmt` edge), in loadcda(8)'s form: how to open it, every key, every panel, what `(menu)` and `unknown` mean, BUGS (interrupts masked while open; the Memory Manager's own free space not shown).
- Modify: `docs/ROADMAP.md` (the fgxmon item: D1-D3 in; D4 and the devices panel next)

- [ ] **Step 1:** Write the man page and the ROADMAP paragraph.
- [ ] **Step 2: Run** the whole fgxmon test once more, then `tools/gate.sh`. Expected: both green.
- [ ] **Step 3: Commit** `fgxmon: manual page and roadmap`.
- [ ] **Step 4:** Leave `~/apple/fgx` on `feat/fgxmon`, built, and ask Chris to open it on the GS. Push and open the PR only when he says so.
