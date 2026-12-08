# Exec Yields During the Load (flux-gs/fgx#49) Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:executing-plans
> to implement this plan task-by-task. All 65816 assembly is written by the
> main agent, not a subagent. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** A cold `execve`/`posix_spawn` of a large program no longer holds
the machine: other processes run and the network is serviced during the load.

**Architecture:** The loader yields between reads. Two protections make a
suspended load safe, both in 2.11BSD's shape: exec state is per process
(copied out and in by the context switch for a task that is inside spawn or
exec), and the file is held locked from open to close. The switch's
register-band copy routines move to the far bank first, which frees the
core-bank bytes the rest needs.

**Tech Stack:** 65816 assembly (Merlin32), K&R C compiled by `fcc`, the MAME
harness `tools/mame_test/run.py`, ninja via `tools/ninja/gen.py`.

**Spec:** `docs/history/plans/2026-12-07-exec-yield-design.md`. Read it
first; this plan argues from it.

## Global Constraints

- The core bank is full: 57,168 of 57,168 bytes. No task may leave
  `python3 tools/check_kernel_ceiling.py` red. Far bank: 2,435 free.
- Headless MAME only: every run.py call carries `--headless`, and no raw
  `mame64` launch.
- The working tree may hold uncommitted changes that are not this work's
  (in `tools/ninja/manifest.json`, and untracked directories). Never stage
  them. Stage manifest.json by building the index copy from HEAD plus this
  plan's entries (`git show HEAD:...`, edit the copy, `git hash-object -w`,
  `git update-index --cacheinfo`), never `git add` on the working file.
- Commits: no Co-Authored-By or session trailers; informational bodies;
  ASCII only; American spelling. A commit that changes kernel behavior with
  a BSD counterpart names the BSD file and function and quotes the deciding
  line (design, "What 2.11BSD does").
- Source comments describe the current state only.
- Never `git checkout` a generated tracked file (`kernel_exports.s`); never
  `ninja -t clean`.
- The working tree is the one the maintainer boots: announce every branch
  switch and rebuild.
- Budgets (design): longest ping silence under 0.3 s during a cold `zsh`
  load; idle-machine load time within 3% of before.
- Push only when asked; the maintainer merges. Run `tools/gate.sh` before a
  push.

## Review Focus

Conditions the design implies and the main tests do not reach. Each has its
test in the task named.

1. A process killed (`SIGKILL`) while its load is suspended: it must die,
   its exec area must be freed and the file unlocked, and the same file
   must exec afterwards. Task 6, `execkill`.
2. `posix_spawn` (not vfork+exec) of a cold program while another load is
   in progress: the parent is the flagged task. Task 4, `execrace` spawn
   variant.
3. A load that fails midway, twice in the same process: a missed cleanup
   must be loud. Task 4 and 5, `execleak`.
4. A console font load during a program load (it shares the loader's read
   cells). Task 6, `execfont`.
5. A program on a filesystem that is not a vnode (legacy descriptor): it
   must load as before, without yielding. Task 6, the existing ProDOS-mount
   exec tests.

## File Structure

| File | Change |
|---|---|
| `src/kernel/far/kcdp.s` (new) | The register-band copy routines, moved from `sched.s`; later also calls the exec-area copy. |
| `src/kernel/far/exarea.s` (new) | The exec area: run table, per-pid pointer table, begin/end, switch out/in. |
| `src/kernel/sched.s` | Loses `_KcDp_Slot/_Save/_Rest`; its two call sites become far calls. |
| `src/kernel/process.s`, `include/memmap.s`, `src/kernel/syscall.s` | Exec cells gathered into one core run; begin/end calls in spawn and exec. |
| `src/kernel/far/loader.s` | Cells gathered into one far run; lock after open; one close wrapper; two yield points; read cap. |
| `src/kernel/far/console/console_font_loader.s` | Takes the lock and the exec area for its duration. |
| `src/kernel/vfs/vfs_syscalls.c` | `ld_lock`, `ld_unlock`; `ld_read` reads with the lock held. |
| `src/kernel/far_shims.s`, `include/kfar.s`, `src/kernel/far/far.s` | New slots and the yield shim. |
| `cfg/system.cfg` | `kernel.ldyieldall`. |
| `src/userland/{execat,ldbig,ldsmall,ldrace,ldpoke,execleak}/` (new) | Test programs, staged in `/testbin`. |
| `tools/mame_test/tests/exec*.json` (new) | The tests. |
| `tools/net_stack_depth.py` | `--entry N`. |

---

### Task 0: Branch and baseline

- [ ] **Step 1:** In the working tree, create branch `feat/exec-yield` from
  `main` (announce it). Uncommitted changes that are not this work's ride
  along untouched.
- [ ] **Step 2:** Copy the ping harness (`gap49.py`, `rc.gap49`) into the
  perf checkout's `tools/perf/`
  (untracked there, like its neighbors).
- [ ] **Step 3:** Build (`ninja all`), then record in a scratch note:
  `python3 tools/check_kernel_ceiling.py` output and `shasum bin/fgx.bin`.
  This is the "before" image; keep a copy of `disk/fgxroot.fs` and the
  kernel binaries for Task 7's before/after runs.

### Task 1: Core-bank room

**Files:** create `src/kernel/far/kcdp.s`; modify `src/kernel/sched.s`
(the `JSR _KcDp_Save` at :248, `JSR _KcDp_Rest` at :377, the routines at
:1420-1535), `src/kernel/main.s` (`_KcProbe`'s calls), `include/kfar.s`,
`src/kernel/far/far.s`.

**Interfaces:**
- Produces: far slots `KFAR_KCDP_SAVE` and `KFAR_KCDP_REST`. Same contract
  as today's routines: in nothing, MX %00, slot from `_kCurPid`; out A/X/Y
  clobbered. Core callers use a `_kfpNNN JSL` marker so
  `tools/gen_far_bankpatch.py` patches the bank byte.

- [ ] **Step 1:** Move `_KcDp_Slot`, `_KcDp_Save`, `_KcDp_Rest` to
  `kcdp.s` unchanged in logic. Core statics they read (`_kcDpSaveBase`,
  `_kCurPid`) become `_cfpNNN LDAL` reads, the convention at
  `far/loader.s:667`. Their header comment moves with them.
- [ ] **Step 2:** Add the two slots; replace the two `JSR`s in `swtch` and
  the calls in `_KcProbe` with far calls.
- [ ] **Step 3:** Build. `python3 tools/check_kernel_ceiling.py` must show
  at least 70 bytes free in `kernel`. If it shows fewer, stop and report:
  the rest of the plan needs about 50.
- [ ] **Step 4:** Run
  `python3 tools/mame_test/run.py --headless --no-state --fresh smoke ufsboot kslots fkiso softfork softexec`.
  Expected: all pass (the boot self-test drives the moved routines; the
  others carry kernel C state across sleeps).
- [ ] **Step 5:** Commit: "kernel: the register-band copy moves to the far
  bank".

### Task 2: Test programs and the three race tests

**Files:** create the six `src/userland/` directories below; add six tool
entries and six `disk_src/testbin/` staging entries to
`tools/ninja/manifest.json` (see Global Constraints for staging it), rerun
`tools/ninja/gen.py`; create `tools/mame_test/tests/execrace.json`,
`execsame.json`, `execwrite.json`.

**Interfaces (produced, used by every later task):**
- `execat [-s] [-t] EPOCH TICKS PATH [ARG...]`: busy-waits until the clock
  reads EPOCH plus TICKS/60 s, then `execv(PATH)`. With `-t` it first
  prints `RACE ONTIME` if it got there within 20 ticks, else
  `RACE LATE <ticks>`. With `-s` it
  `posix_spawn`s PATH, waits, and exits with its status.
- `ldbig`, `ldsmall`: self-checking programs. One `write` of `LDOK big\n`
  or `LDOK small\n`, then a 5 s sleep if `/tmp/ldhold` exists, and exit 0;
  otherwise `LDBAD <name> fn <n>`,
  `LDBAD <name> data <off>` or `LDBAD <name> bss` and exit 1.
- `ldrace [-s] [-k] A B [BARG...]`: picks `t = time() + 3`, starts
  `execat t 0 A` and `execat -t t 3 B BARG...` (vfork+exec each), waits for
  both, prints `RACE FIRST <A|B>` (which exited first), then
  `RACE DONE <statusA> <statusB>`. `-s` passes `-s` to both. `-k` replaces
  B: the parent sends `SIGKILL` to A's process 3 ticks after t.
- `ldpoke FILE`: writes 64 zero bytes at offset size*3/4, prints `POKED`.
- `execleak`: Task 4 defines its cases.

- [ ] **Step 1: `ldbig`/`ldsmall`.** `ldbig` is four TUs: the entry TU and
  three more, each in its own code segment (manifest `seg3_tus`/`seg4_tus`,
  as `fsck` uses). Each extra TU defines about 50 functions; each function
  is a fixed chain of 16-bit add/xor/rotate steps over its argument, one
  step per constant in a per-function range, long enough that the file is
  150 to 250 KB (adjust the chain length until it is). The entry TU holds a
  table of pointers to all of them and a generic loop that computes the
  same chain from the range; it calls every function through the table and
  compares. It also checks a 16 KB initialized data array against its
  formula and a 16 KB BSS array for zero. `ldsmall` is the same entry
  source with one extra TU.
- [ ] **Step 2:** `execat`, `ldrace`, `ldpoke` per the interfaces.
- [ ] **Step 3: The tests.** Model: `tests/cloexec.json`. Each has
  `screen_lacks: ["LDBAD","PANIC","BRK"]`. `timeout_s` is 25 for
  `execrace` (it goes in the gate, Task 7) and 120 for every other test in
  this plan.
  - `execrace`: `/testbin/ldrace /testbin/ldbig /testbin/ldsmall`; contains
    `LDOK big`, `LDOK small`, `RACE ONTIME`, `RACE DONE 0 0`; lacks
    `RACE LATE`.
  - `execsame`: `/testbin/ldrace /testbin/ldbig /testbin/ldbig`; contains
    `RACE DONE 0 0`.
  - `execwrite`: `cp /testbin/ldbig /tmp/ldw; /testbin/ldrace /tmp/ldw
    /testbin/ldpoke /tmp/ldw; /tmp/ldw; echo W2=$?`; contains `LDOK big`,
    `POKED`, `RACE DONE 0 0`; and `W2=0` must NOT appear.
- [ ] **Step 4:** Run the three. Expected on this kernel: `execsame` and
  `execwrite` pass; `execrace` FAILS with `RACE LATE` (no yield, so the
  second process cannot start its exec until the first load is done). That failure is the baseline for #49.
- [ ] **Step 5:** Commit: "tests: self-checking programs and exec race
  tests" (body states that `execrace` fails until the yield lands).

### Task 3: The yield alone, on a scratch branch (the red evidence)

Work on local branch `scratch/exec-yield-red`, cut from Task 2's commit and
never pushed. Tasks 4 to 6 are developed on top of it; Task 6 Step 1
rebuilds the real branch in a safe order.

**Files:** `src/kernel/far_shims.s`, `src/kernel/far/loader.s`,
`cfg/system.cfg`, `docs/CONFIGURING.md`.

**Interfaces (produced):**
- `_FarSh_LdYield` (core, `far_shims.s`): entered by JSL, MX %00. Sets
  DBR to the core bank, calls `_Tty_DrainOutPend`, then calls `_Sys_Yield`
  if `_kYieldReq` is nonzero (or always, under
  `DO CFG_KERNEL_LDYIELDALL`). Restores DBR; A/X/Y clobbered; RTL.
- `_Ld_YieldPt` (far, `loader.s`): returns at once when `_ldIsVnode` is 0,
  else calls the shim. Clobbers A/X/Y.
- `kernel.ldyieldall = 0` in `cfg/system.cfg` (1 = yield at every point;
  test builds only).

- [ ] **Step 1:** Add the shim, the wrapper and the config key.
  `LD_VNREAD_MAX` becomes `$2000`.
- [ ] **Step 2:** Call `_Ld_YieldPt` at two points: in `_LoadOneSegment`
  after `@los_copyAdv` finds bytes remaining, before it loops to
  `@los_copyL`; and in `_LoadFGX2` after each relocation batch is applied,
  before `@lf2_relocBatch` runs again. Before relying on them, confirm from
  the code that at both points interrupts are enabled (`_Sys_Yield` ends
  with `CLI`) and D is the task's kernel direct page (`_Tty_DrainOutPend`
  requires it); if either is not so, the wrapper saves and restores it.
- [ ] **Step 3:** Build with `kernel.ldyieldall = 1`. Run `execrace`,
  `execsame`, `execwrite`. Expected: ALL THREE FAIL (wrong bytes, a crash,
  or a hang). Save each run's console output for the PR body. A test that
  passes here does not discriminate: make it do so (larger file, different
  delay) before going on.
- [ ] **Step 4:** Commit on the scratch branch: "loader: yield between
  reads".

### Task 4: Per-process exec state

**Files:** create `src/kernel/far/exarea.s`; modify `src/kernel/far/kcdp.s`,
`src/kernel/far/loader.s`, `src/kernel/process.s`, `include/memmap.s`,
`src/kernel/syscall.s`, `src/kernel/far/console/console_font_loader.s`,
`include/kfar.s`, `src/kernel/far/far.s`; create
`src/userland/execleak/execleak.c`, `tests/execleak.json`.

**Interfaces:**
- Consumes: Task 1's far `_KcDp_Save`/`_KcDp_Rest`; `_FarSh_Kmalloc` and
  its free counterpart (`far_shims.s:233`), type `M_KERN`.
- Produces:
  - `_exRuns`: a table of (bank selector, offset, length) runs, ended by a
    zero length, and `EX_AREA_BYTES`, their sum.
  - `_exAreaPtr DS 4*CFG_KERNEL_NPROC` (far): by pid-1, the long pointer to
    a task's block; 0 = not in spawn or exec.
  - `KFAR_EX_BEGIN`: allocates the block for `_kCurPid`. C=1 ok; C=0,
    A=`ENOMEM`. A nonzero pointer already there is a kernel panic,
    `exarea`: it means an earlier exec never ended.
  - `KFAR_EX_END`: frees the block and zeroes the pointer; harmless when
    the pointer is 0.
  - `_Ex_SwOut` / `_Ex_SwIn` (far, called from `_KcDp_Save`/`_KcDp_Rest`):
    if the running pid's pointer is nonzero, copy every run to / from its
    block.

- [ ] **Step 1: Inventory, from the code.** List every `DS` cell that is
  written between the entry of `_ps_common` or `_Sys_ExecveVfork` and
  their returns, callees included, in `process.s`, `far/loader.s`,
  `far/far.s`, plus the fixed far statics the core reads after the load
  (`KFAR_LD_OUTPUTS` in `include/kfar.s`). The design's list is the
  starting point, not the answer: `_ld*`, `_la_*`, `_ps_*`, `_ev_*`,
  `_afa_*`, `_Sys_PathBuf`, `_frnDstBank`, `_frnDstOff`, `_fdOwnerPid`.
  Print the count of cells and of writers found; put the list in the
  commit body. A cell with a writer outside spawn/exec and the font loader
  (as `_Sys_PathBuf` has) still belongs, since exec reads it after a sleep.
- [ ] **Step 2:** Move the cells so each bank's set is one contiguous run
  (`_exCoreBeg`..`_exCoreEnd` in `process.s`, `_exFarBeg`..`_exFarEnd` in
  `loader.s`); `KFAR_LD_OUTPUTS` stays at its fixed offset as a third run.
  Build `_exRuns` from the labels.
- [ ] **Step 3:** Write `exarea.s`; call `_Ex_SwOut` at the end of
  `_KcDp_Save` and `_Ex_SwIn` at the end of `_KcDp_Rest`.
- [ ] **Step 4:** Begin/end calls. `KFAR_EX_BEGIN` at the top of
  `_ps_common` and of `_Sys_ExecveVfork`, before the first write to an
  exec cell that follows a possible sleep; failure returns `ENOMEM` to the
  caller. `KFAR_EX_END` on every way out: each return of `_ps_common`,
  exec's failure return, immediately before `JMP swtch_nosave`
  (process.s:3303) and on the `_Exec_LoadDone` path, in each case after
  the last read of an exec cell (`Task_SetName`, `Img_HandOff`). The font
  loader brackets `_Con_LoadGlyphsFromPath` the same way with direct calls.
- [ ] **Step 5: `execleak`.** In one process, each of these twice, each
  expecting `execv` to return -1: a missing path; a file with no execute
  bit; a text file with no magic; `/tmp/ldtrunc` (the first half of
  `/testbin/ldbig`, mode 755, made by the program); `/testbin/ldbig` after
  `malloc`ing 60,000-byte blocks until `malloc` fails (then free them).
  Then `ldrace /tmp/ldtrunc /tmp/ldtrunc` via `system`. Last, `execv` of
  `/testbin/ldsmall`. Test expects `LDOK small`, lacks `PANIC`, `LDBAD`.
- [ ] **Step 6:** Build with `ldyieldall = 1`, run `execrace`, `execleak`,
  `fkbadex`, `softexec`, `cloexec`, `kslots`. Expected: all pass
  (`execrace` now prints `RACE ONTIME`). `execsame` and `execwrite` still
  fail; that is Task 5's.
- [ ] **Step 7: Mutation.** Remove the `_Ex_SwOut` call, rebuild, run
  `execrace`: it must FAIL. Restore. Then repeat Step 6's `execrace` with
  `ldyieldall = 0`: it must pass.
- [ ] **Step 8:** Also run `execrace` with `-s` added to the command (spawn
  path; Review Focus 2) as `tests/execspawn.json`: same expectations.
- [ ] **Step 9:** Commit: "kernel: exec state is per process" (names
  `kern_exec.c` `execve` and the `u.` area; states the divergence as the
  design words it).

### Task 5: The file stays locked for the load

**Files:** `src/kernel/vfs/vfs_syscalls.c`, `src/kernel/far/loader.s`
(open at :426; closes at :708, :717, :732, :1322, :1343, :1354, :1369),
`src/kernel/far/console/console_font_loader.s`, `src/kernel/tty/text.s`
(header comment only), `src/kernel/vfs/vnode.h` (comment at :267),
`docs/PROVENANCE.md` if `tools/check_provenance.py` asks.

**Interfaces:**
- `int ld_lock(fd)`: `VOP_LOCK` on the descriptor's vnode; 0 for a
  descriptor that is not a vnode's; returns 0 or an errno.
- `int ld_unlock(fd)`: `VOP_UNLOCK`; 0 for a non-vnode descriptor.
- `ld_read(fd, buf, len)`: unchanged signature and return; reads with
  `vn_rdwr(UIO_READ, vp, ..., fp->f_offset, ..., IO_UNIT|IO_NODELOCKED,
  ...)` and advances `fp->f_offset` by the bytes read. Every caller of
  `_Ld_VnodeRead` therefore holds the lock.
- `_Ld_Lock` (far asm): calls `ld_lock(_ldFd)`; sets `_ldLocked` (a new
  cell inside the far run).
- `_Ld_CloseFd` (far asm): if `_ldLocked`, `ld_unlock` and clear it; then
  `_FarSh_Fs_Close` with that routine's exact in/out contract (the errno
  hazard described at `loader.s:1331` still applies to callers).

- [ ] **Step 1:** The C functions. `ufs_lock` panics `lockself` when its
  holder locks again (`ufs_vnops.c:2125`); that is the tripwire for any
  read that still takes the lock.
- [ ] **Step 2:** `_Ld_Lock` immediately after the open succeeds (before
  the set-id and text-key steps, which do not lock: `vn_execsugid`,
  `root_fstat`). Replace all seven closes with `_Ld_CloseFd`. Same pair in
  the font loader around its reads.
- [ ] **Step 3:** Update the comments that the change makes false:
  `text.s` header ("a load runs to its end before another starts": the
  file is locked for the load, so a second exec of it sleeps in lookup),
  `vnode.h:267` (`IO_NODELOCKED` now has a reader), `ld_read`'s header.
- [ ] **Step 4:** Build with `ldyieldall = 1`. Run `execsame`,
  `execwrite`, `execrace`, `execleak`, `execspawn`. Expected: all pass.
  Then `python3 tools/check_fs_sleep_invariant.py` and
  `python3 tools/check_dp_sleep_safety.py`: pass, or add the exception each
  asks for with its reason (a vnode lock held across the loader's yield, on
  purpose, as BSD holds the inode).
- [ ] **Step 5: Mutation.** Make `_Ld_Lock` return without locking (and
  `ld_read` take the lock itself again); `execsame` and `execwrite` must
  FAIL. Restore.
- [ ] **Step 6:** Repeat Step 4's tests with `ldyieldall = 0`.
- [ ] **Step 7:** Commit: "loader: the file is locked from open to close"
  (quotes `kern_exec.c` namei/iput and Reno `:106`/`:424`/`:156`; states
  the directory wait and `ufs_namei.c:716-718`).

### Task 6: The yield lands; the remaining tests

- [ ] **Step 1: Rebuild the branch in a safe order.** On `feat/exec-yield`
  (at Task 2's commit) cherry-pick Task 4's commit, Task 5's commit, then
  Task 3's yield commit. `git diff scratch/exec-yield-red feat/exec-yield`
  must print nothing. No commit on the branch now has the yield without
  its protections.
- [ ] **Step 2:** In the yield commit's files, fix the comments it makes
  false: `sched.s` `_sleepUn` and `_Sys_Yield` headers (round-robin, exec
  yields here), `process.s` exec header ("only consumed on this task's own
  failure paths").
- [ ] **Step 3: `execkill`** (Review Focus 1): `/testbin/ldrace -k
  /testbin/ldbig x; /testbin/ldbig`; contains `RACE DONE`, `LDOK big`;
  lacks `PANIC`.
- [ ] **Step 4: `execfont`** (Review Focus 4): `ldrace /testbin/ldbig`
  with B = the command that loads a console font from a file (find it from
  the callers of the font syscall's libc wrapper); contains `LDOK big`,
  `RACE DONE 0 0`.
- [ ] **Step 5: `execpipe`** (fork child): `ldrace /testbin/ldbig /bin/sh
  -c "/testbin/ldsmall | cat"`; contains both `LDOK` lines.
- [ ] **Step 6: `execdir`** (design test 4a): `ldrace /testbin/ldbig
  /bin/ls -l /testbin`, then `/bin/true; echo D=$?`; contains `D=0`,
  `RACE DONE 0 0`. Report the wall time next to `execrace`'s.
- [ ] **Step 6a: `execname`** (design test 7, shared cells): `touch
  /tmp/ldhold; /testbin/ldrace /testbin/ldbig /bin/ls -l /testbin & sleep
  6; ps; wait`; the `ps` output contains `ldbig` (the task name is read
  from the path buffer after the load, while `ls` was rewriting it).
- [ ] **Step 7:** Review Focus 5: `python3 tools/mame_test/run.py --list |
  grep -i prodos`, run those tests; all pass.
- [ ] **Step 8: Stack.** Add `"check_script"` = `kstkhwm_check.py` (as
  `kslots.json` has it) to `execrace`; it enforces 256 bytes spare. Then
  measure S at `_Ld_YieldPt` once (a `capture_writes` tap on `_kYieldReq`,
  whose capture records S), add `--entry N` to
  `tools/net_stack_depth.py` (default 60, its present constant) with a
  self-test case, and run `--check` with the measured depth: it must pass.
- [ ] **Step 9:** Run every `exec*` test with `ldyieldall` 1, then 0. All
  pass. Leave the config at 0.
- [ ] **Step 10:** Commit(s): the yield (cherry-picked, amended for Step 2)
  and "tests: exec under kill, font load, pipe, directory wait".

### Task 7: Acceptance, gate, PR

- [ ] **Step 1: #49 itself.** From `fgx-perf-main/tools/perf`:
  `NETRC=rc.gap49 TELSCRIPT=gap49.py python3 netrun.py <this tree>
  after --hold 300 --`, and the same against Task 0's saved "before" image.
  Record both `shasum`s. Pass: cold `zsh` longest silence under 0.3 s, all
  pings answered, idle and `cat /bin/zsh` controls unchanged.
- [ ] **Step 2: Cost.** From the same two runs, the wall time of each
  phase (`/bin/true`, cached `tcsh`, cold and warm `zsh`, `ksh`, `ftp`,
  `sed`): each within 3% of before, or the excess explained by yields to
  the harness's own traffic. Switch cost: `bench.py`'s context-switch
  figure if it reports one, otherwise 2,000 round trips of a two-process
  pipe ping-pong under `time`, before and after.
- [ ] **Step 3: Gate.** Add `execrace` to `GATE_TESTS` (gate.sh:635). Its
  `timeout_s` of 25 fits the 25 s of headroom exactly (6080 of 6105), so
  `BUDGET_S` does not move. If `execrace` cannot pass in 25 s, stop and
  ask the maintainer which test leaves; do not raise the budget.
- [ ] **Step 4: Docs.** `docs/CHANGELOG.md` entry; `execve(2)` man page
  BUGS: a program on a filesystem without vnodes loads without yielding,
  and a lookup of a file being loaded waits holding its directory;
  the design and this plan are committed with the branch.
- [ ] **Step 5:** `tools/gate.sh` green. Audit what the push publishes
  (`git diff main --stat`; grep for private host names, secrets, trailers,
  binaries and anything that is not this work's). Push `feat/exec-yield`; `gh pr create` with the red
  evidence from Task 3, the mutation results, and the before/after tables;
  "Fixes #49". No attribution line.
- [ ] **Step 6:** Tell the maintainer the tree is on `feat/exec-yield` and built,
  and that the real-machine check (a cold load with pings on the IIgs) is
  his. Record the outcome in Graphiti (group `fgx`) and update MEMORY.md's
  current-work line.
