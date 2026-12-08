# Exec yields during the load (flux-gs/fgx#49) -- design

Status: implemented on branch feat/exec-yield.  "As built", at the end, lists
where the code differs from the sections below.

## Intent

An `execve` or `posix_spawn` of a large program reads the whole image inside
one system call, and the kernel is never preempted, so nothing else runs and
the network is not serviced until it returns. Measured at v2.4.1 (MAME 7 MHz,
SCSI, Uthernet II, preload of tcsh/ls/vi), longest gap between ping replies:

| command (first run)      | file   | silence |
|--------------------------|--------|---------|
| idle                     |        | 0.12 s  |
| `/bin/sed`               | 72 KB  | 0.86 s  |
| `/bin/ftp`               | 123 KB | 1.43 s  |
| `/bin/ksh -c exit`       | 399 KB | 4.60 s  |
| `/bin/zsh -c exit`       | 498 KB | 5.55 s  |
| `/bin/zsh -c exit` again | cached | 0.64 s  |

About 11 ms per KB of file. The goal is that a cold load of any size leaves
other processes running and the network answering.

## Goals, non-goals

- Goal: during a cold load, the longest ping silence is near the idle figure
  (target under 0.3 s), and other READY processes get their quantum.
- Goal: loads of different files may be in progress at once with no shared
  state between them; a second load of the same file waits for the first
  and then runs from the cache.
- Goal: close the existing hole. The load can already sleep (`ufs_lock`,
  `getblk`, `getnewbuf`, `ufs_bmapx`), and its state is unprotected today.
- Non-goal: making disk I/O asynchronous. The disk still spins the CPU for
  each transfer; the yield bounds the hold to one transfer.
- Non-goal: an interruptible load. BSD's is not interruptible either.
- Anti-goal: a system-wide exec lock. It would make inetd's start of `httpd`
  wait behind an unrelated 5 s load, which BSD never does.

## What 2.11BSD does

`vendor/2.11BSD/usr/sys/sys/kern_exec.c`, `execve`: every piece of exec state
is in the `u.` area or a local on the process's own kernel stack, so there is
nothing to lock between two execs. The inode is held from `namei` to `iput`,
and the reads sleep uninterruptibly.

What keeps a second exec off a half-loaded text is the inode lock, not the
text entry's lock. `vendor/2.11BSD/usr/sys/sys/vm_text.c`, `xalloc`: a new
entry gets `xp->x_flag = XLOAD|XLOCK`, but `xexpand` runs `XUNLOCK(xp)`
before `xalloc` reads the text with `rdwri`, so `XLOCK` is not held during
the read. A second exec of the same file never gets that far: it sleeps in
`namei` on the inode the first exec holds. Reno is the same shape:
`ndp->ni_nameiop = LOOKUP | FOLLOW | LOCKLEAF` (kern/kern_exec.c:106) and
`vput(vp)` at :424.

A consequence BSD accepts: `namei` takes the child before it lets go of the
parent, `dp = iget(dp->i_dev, fs, ndp->ni_dent.d_ino); IUNLOCK(pdp);`
(ufs_namei.c:716-718). A lookup of a file that is being exec'd therefore
sleeps holding its directory, and later lookups through that directory
wait behind it until the exec is done.

## Approaches

1. One system-wide exec lock. Small, but it is the anti-goal above, and it
   is a shape BSD does not have. Rejected.
2. Save and restore the loader's cells around each yield point. Leaves the
   sleeps inside a read unprotected. Rejected.
3. **Per-process exec state, and the file held locked for the load, as BSD
   has it. Chosen.**
4. Per-process exec state with a LOADING lock on the text entry in place of
   the held file lock. This was the first draft. It is not BSD's shape
   (above), it needs a sleep inside the text table's Find, and it leaves a
   writer free to change the file mid-load. Rejected.

## Design

### 1. Exec state is per process

BSD's `u.` sits at one fixed address and the machine maps a different
process's copy there on a switch. FGX does the same thing by copying, and
already does it for the kernel-C register band (`_KcDp_Save`/`_KcDp_Rest`,
104 bytes, in `swtch`).

- The exec cells stay at their fixed addresses, so the loader's code does
  not change: `_ld*` and `_la_*` (far/loader.s), `_ev_*` and the `_ps_*`
  cells spawn and exec share (process.s). About 520 bytes, 256 of them the
  relocation batch buffer.
- They are in two banks: `_ld*`/`_la_*` in the far bank, `_ps_*`/`_ev_*`
  and the cells of part 4 in the core. Each bank's cells are laid out as
  one run, so the "exec area" is two runs. One far-bank routine copies
  both (a block move crosses banks), so the core pays for a flag test and
  a call, not for two loops. The per-task kernel direct page cannot take
  the core cells: its largest free run is 6 bytes (include/dpmap.s).
- A task sets a flag in its scheduler entry when it enters spawn or exec and
  clears it at commit or failure.
- `swtch` copies the exec area out when it switches away from a flagged
  task, and back in when it switches to one. An unflagged task costs one
  flag test.
- The relocation buffer is dead between batches, and the yield points sit
  between batches, so it need not be in the copied block if every sleep
  inside a batch is shown not to exist. Default: copy it, and drop it only
  with that proof.
- Where a suspended task's copy lives: a block allocated at exec entry and
  freed at commit or failure. (My call. The 1024-byte kernel stack is the
  alternative and is too small to give up 520 bytes.)

### 2. The file stays locked for the load

FGX holds nothing across a load today. `ld_read` reads through a descriptor
and takes the vnode lock for each read alone. That has been safe only
because a load ran without a gap. With a yield between reads, a second exec
of the same file finds the half-made text entry (key set, zero banks:
`text.s` Claim), skips its code segments and applies relocations into bank
0; and a writer can change the file mid-load, after which the mixed image
is cached as shared text.

So the load does what both BSDs do: it locks the vnode once, right after
the open, and unlocks it right before the close. Claim, every read and Fill
all happen under it. Reads go in with the lock held,
`vn_rdwr(..., IO_NODELOCKED, ...)`, which FGX already has
(vfs_vnops.c:398-432).

- A second exec of the same file sleeps in its lookup (`iget` returns the
  vnode locked, ufs_lookup.c:757) and finds a complete entry when it wakes.
  The text table needs no lock of its own and `text.s` does not change.
- A writer sleeps in `write` on the same lock.
- The loader's own `fstat` calls for the text key and the set-id bits must
  not take the lock a second time; they move under the held lock.
- Every failure path unlocks before it closes.

Two consequences, both stated rather than hidden:

- **The directory wait is BSD's and comes with this.** A second exec of a
  file during its cold load, or an `ls -l` of its directory, sleeps holding
  the directory, and lookups through that directory then wait for the rest
  of that load. It needs contention on the very file being loaded, lasts at
  most one cold load, and is still better than today, when the whole
  machine waits for every cold load.
  Accepted (2026-12-07): FGX is largely a single-user system, so the
  contention it needs is rare. The alternative, releasing the lock early
  and refusing writers with `ETXTBSY` alone, was not taken.
- **A load from a file that is not a vnode does not yield.** Legacy
  descriptors have no vnode to lock and are never cached
  (far/loader.s:484). Their loads stay as they are today: correct, and
  holding the machine.

`ETXTBSY` stays out, which is a divergence that predates this work
(2.11BSD's `getxfile` refuses a file that is open for writing,
kern_exec.c:468-484) and is now stated in execve(2)'s BUGS.  text.s gives
the reason: a cached text is an
in-memory copy keyed on device, inode and change time, so writing the file
after the load cannot change a running program and a rewritten file never
matches its old entry. The lock is held for the load only; the cache still
pins no vnode.

### 3. The yield

- Points: between reads in the segment copy loop (`_LoadOneSegment`) and
  between relocation batches (`_LoadFGX2`). No kernel C is live there.
- Read size: `LD_VNREAD_MAX` drops from $7F00 to 8 KB, which is still at
  `UFS_DIRECTMIN`, so reads keep the direct path.
- At each point: run the output/network drain, then yield if `_kYieldReq` is
  set. The drain is unconditional because a yield that selects the same task
  again never reaches the idle arm's drain.
- New far-bank entry to the yield (there is no `_FarSh_Yield` today).

### 4. Cells shared with other system calls

- `_Sys_PathBuf`: exec reads it after the load to name the task, and 24
  other system calls write it. Exec copies the name it needs into the exec
  area before the load.
- `_frnDstOff`, `_frnDstBank`, `_ldRd*`: also written by the font loader
  (`_Con_LoadGlyphsFromPath`), which calls `_Ld_VnodeRead`. The font loader
  sets the same flag for its duration, so its copy is private too.
- `_fdOwnerPid` (`_Sys_ApplyFdActions`): moves into the exec area.

## Constraints

- The core bank is full (57,168 of 57,168 bytes). The `swtch` hook, the
  flag handling and the far yield entry need core bytes; room has to be
  made first, as its own change.
- Any other single-copy cell reachable from spawn/exec that is not in the
  inventory breaks the design silently. The inventory is re-derived from
  the code as the plan's first step, not taken from this document.

## Checked against the code

- **The flag stays set to the end of exec, not to the commit.** After the
  load returns, exec still calls `Task_AllocStack`, StageArgs,
  `_Fd_CloseOnExec` and `KTTY_LD_EXEC`, and the code's own comment says
  "The loader may have blocked". Past those it reads `_ps_childTCB`,
  `_ev_oldData`, `_ev_isChild` and `_Sys_PathBuf` (process.s:3061, after the
  closes). So the flag clears at the hand-off and on each failure return.
  This is a second place the unprotected state can go wrong today.
- **The locked read exists.** `vn_rdwr` honors `IO_NODELOCKED`
  (vfs_vnops.c:398-432). The loader is keyed on a descriptor, so part 2 is
  a change to `ld_read` and its open and close in the far bank's C. The far
  bank has 2,435 bytes free.
- **A snapshot-fork child yields without releasing its parent.** That is
  the state `_sleepUn` already puts it in for the loader's lock waits, for
  the reason its comment gives (a release costs two image copies). The
  parent does not run during its child's load; every other process does.
- **The exec area's block** comes from the kernel allocator
  (`_FarSh_Kmalloc`, type `M_KERN`, as the u-area does). Its pointer is
  kept in a far-bank table by pid, not in the u-area, because fork copies
  the u-area whole and a spawning parent's pointer would be inherited.
- **The far statics the core reads after the load** (`KFAR_LD_OUTPUTS`)
  are exec state too, at a fixed offset, so the exec area is three runs.
- **Room** (tools/check_kernel_ceiling.py): core 0 free, far 2,435, tty
  9,424. Everything but the `swtch` hook and the flag set/clear can live
  outside the core bank.

## To settle in the plan (not yet verified)

- Stack depth of the drain at the loader's yield point, measured with the
  stack-budget checker rather than estimated.
- Which core-bank bytes are given up for the `swtch` hook.
- The text-window defect (second exec of a file mid-load applies
  relocations into bank 0) is read from the code, not reproduced. Test 3 on
  the yield-only build is where it is first seen.

## Testing

### The yield is the fault injector, so it is built first

Neither protection (parts 1 and 2) can be shown to work on
today's kernel, because today two loads almost never interleave: the disk
never sleeps, so a load is suspended only on a lock wait that another
sleeping task holds. The holes are real in the code and close to
unreachable in practice.

So the order is: build the yield alone, on a throwaway build, and watch
each test below FAIL. Then add each protection and watch its own test turn
green. A test that was never red on the yield-only build is not evidence.

A second assembly-time switch makes the loader yield at EVERY yield point
instead of only when `_kYieldReq` is set. It is in test builds only and
costs the release no bytes. Without it, which loads interleave depends on
where the 4-tick quantum falls; with it, every pair of loads interleaves at
every read. Each test runs on both builds, since the stress build is not
the one that ships.

### Proof that the interleave happened

A concurrency test that passes because the two loads never overlapped looks
the same as one that passes because the protection worked. The race test
starts a large program and, three ticks later and from a process of its
own, a small one. The second process reports how late it was when it got to
make its exec call. On a kernel that does not yield it is late by the whole
of the first load (measured: 87 ticks behind a 121 KB program), so the test
requires it to be on time, within 20 ticks. Which program exits first
proves nothing: an exec ends by entering the scheduler, so the other
process runs next either way.

### The tests

| # | what it shows | how | red on |
|---|---------------|-----|--------|
| 1 | #49 is fixed | the ping harness: cold `zsh`, longest silence and worst RTT; plus a CPU-bound process printing a counter, longest stall | today: 5.55 s |
| 2 | part 1, exec state | two cold loads of different files at once, each a program that checks itself (below) | yield-only build |
| 3 | part 2, second exec | the same cold file exec'd twice at once; the second must sleep, then run from the cache | yield-only build |
| 4 | part 2, writer | a writer overwrites the tail of a file while it loads; the writer must finish after the load, the program must run, and the next exec must miss the cache | yield-only build |
| 4a | the directory wait is bounded | `ls -l` of the directory during the load, then an unrelated exec from it; both finish when the load does, not later | n/a, measured and reported |
| 5 | failure paths | a load that fails midway (truncated file, no banks left) while a second load runs and a third waits on the same file | each cleanup left out in turn |
| 6 | no leak | 200 failing and 200 succeeding execs; allocator and bank counts return to the starting figures; `cat` of the file still works (vnode unlocked) | cleanup left out |
| 7 | shared cells | a font load, and 24-caller path syscalls in a loop, during a load; task name correct afterwards | part 4 left out |
| 8 | fork child | `zsh -c 'echo a' \| cat` from tcsh during a second load | n/a, regression |
| 9 | cost | cold and warm `zsh` wall time on an idle machine; a pipe ping-pong for the switch cost of unflagged tasks | budget: within 3% |
| 10 | stack | kernel stack high-water mark after tests 1-8 with pings arriving | budget: the checker's |

**The self-checking program** (tests 2, 3, 5). Real shells crashing is a
noisy signal, and a bank-0 store can erase its own evidence. The test image
is a multi-segment FGX2 program: functions spread over several code
segments, each computing a fixed arithmetic chain, called through a table
of relocated pointers and compared with the same chain computed by a
generic loop; plus an initialized data array and a BSS array. It verifies
all of it at start and prints one line. Two variants of different sizes come from one source.
A wrong byte or a relocation applied to the wrong bank is reported by the
program itself, by address.

**Controls.** Test 1 keeps the idle and `cat /bin/zsh` phases as controls
(0.12 s each today). Before/after timings come from two separately built
images with both checksums recorded, under one `FGX_MAME_PRIMARY`.

### What stays in the tree

The gate has a seconds ratchet, so one smoke test goes in and one comes
out: tests 2 and 3 combined on the release build (two cold loads, then the
same file twice). The self-checking programs, the other exec tests and
the stress switch stay in the tree for reuse, outside the gate. The ping
harness lives with the perf tools (`fgx-perf-main/tools/perf`), which is
where the network harness it needs is. The figures go in the PR.

Static checks: `tools/check_dp_sleep_safety.py` and
`tools/check_fs_sleep_invariant.py` must pass, and the second has to learn
that the loader now holds a vnode lock across a sleep on purpose.

### What MAME cannot show

Timing on the real machine. The last check is test 1 on the IIgs, a cold
load with pings, which needs the build installed there.

## Divergence from BSD

One, and the hardware forces it:

- **Exec state is copied on a switch, not mapped.** BSD's `u.` is one
  virtual address that the PDP-11's memory management points at a different
  process's page on each switch. The 65816 has no memory management: an
  address names the same byte for every task. The two ways to get a private
  copy are to copy on the switch or to reach every cell through a per-task
  base register. FGX's `swtch` already copies (the kernel-C band), and
  indexing would cost bytes and cycles at every reference in the loader, so
  the design copies. Copying only while a task is in spawn or exec is an
  optimization of that; the observable behavior is BSD's.

Nothing else diverges. The file is held locked for the load as BSD holds
the inode, with the directory wait that brings (part 2).

## As built

Where the implementation differs from the sections above, and why.

- **The save is deferred.**  Several routines outside spawn and exec write
  the area's cells (fork writes `_ps_savedErr`, exit's `Img_HandOff` writes
  `_ev_old*`, the module loader writes the read cursor, every path system
  call writes `_Sys_PathBuf`).  So a suspended load has to be protected from
  every task, not only from another load.  The cells are copied out to their
  owner's block when a DIFFERENT task is switched in, and back when the
  owner resumes; there is no copy on the way out.  A load that yields and is
  picked again, nobody else having run, copies nothing.
- **The area is five runs, 759 bytes:** the loader's cells (467), its
  outputs (80), the handlers' core cells (80), the read cursor (4) and
  `_Sys_PathBuf` (128).  The path buffer is in the area rather than copied
  to a private cell.
- **`_fdOwnerPid` is not in the area.**  Its readers are every task's
  descriptor operations, so saving it per exec would not make them right.
  It is set only inside `_Sys_ApplyFdActions`, which has no yield point.
- **A spawn's child is not runnable until it is built.**  `Task_Alloc`
  marked a new task READY, and the scheduler picked the half-built child
  when its parent yielded mid-load.  The child is `TASK_IDL` (2.11BSD's
  `SIDL`) until the spawn finishes.
- **The boot's own load of init does not yield:** it runs before any task,
  on the boot stack.
- **The 8 KB cap is in the copy loops** (`LD_CHUNK`), not in
  `_Ld_VnodeRead`, whose other callers read whole objects in one call.
- **`ld_read` is `vn_rdwr`'s body,** not a call to it: `vn_rdwr` is linked
  into vfs.mod.
- **Overlap is proved by lateness, not by exit order.**  An exec ends by
  entering the scheduler, so the other process runs next either way; the
  race test requires the second process to reach its exec call on time.
- **The network drain adds nothing to the task's kernel stack:** netintr
  runs on its own stack.  The kernel-stack high-water check on the race
  test covers the rest.
- **A fork child pins its image group for the exec.**  Exec binds the new
  image's bank into the TCB before the load, and the image group finds its
  members by that field.  A released snapshot child parked during its load
  left the group with no holder, which halts; the yield made that common
  (eight nested shells).  The child now takes its release back when it
  enters exec.  Known limit: a member of its group that is asleep holding a
  lock the exec needs cannot be brought in to release it.
- **Spawn stages the child's arguments before its file actions.**  An OPEN
  action can sleep, on a file or directory that a load has locked.  The
  child is not runnable yet, so another task's exec could park its stack
  meanwhile, and the argument frame was then written to the old addresses:
  the other task's stack.
- **The two owner cells go with a sleeping spawner.**  `_fdOwnerPid` and
  `_kCttyTarget` are saved and zeroed when a spawner's state is copied out
  and restored with it, so no other task's descriptor calls or tty opens
  act on the half-built child.  A trace shows the cells set, zeroed and
  restored as intended; no test fails with the zeroing removed.
- **A signal sent to a child being created is posted, not dropped:**
  `_Kill_PostOne` marks it pending for any live slot.
- **Not tested, or weaker than the Testing section says:**
  - a load that runs out of banks while a second load is in progress (it
    could not be staged from one process);
  - the 200+200 exec run with allocator and bank counts (test 6) was not
    built: `execleak` catches a kept exec area (halt) and a file left
    locked (hang), not a leaked bank or text entry;
  - only `execrace` is in the gate (the budget had 25 s), so the gate does
    not go red if the file lock is removed; `execsame`, `execwrite` and the
    rest are run by hand;
  - `execkill` cannot fail for a leaked exec area (the killed pid is not
    reused in the test), and `execfont` never suspends the font load;
  - a program on a filesystem that is not a vnode: every open now yields a
    vnode descriptor, so that arm of the loader was not reached by any test;
  - the cost of a switch between two tasks that are both in spawn or exec
    was not measured: the copy is 763 bytes each way, a byte at a time,
    with interrupts masked.

Measured on the 7 MHz MAME configuration (SCSI disk, Uthernet II, preload of
tcsh, ls and vi), longest time with no ping answered, before and after:

| command (first run)   | before | after  | wall before | wall after |
|-----------------------|--------|--------|-------------|------------|
| `zsh -c exit` 498 KB  | 5.55 s | 0.26 s | 7.4 s       | 7.45 s     |
| `ksh -c exit` 399 KB  | 4.60 s | 0.25 s | 5.9 s       | 6.00 s     |
| `ftp` 123 KB          | 1.43 s | 0.20 s | 2.2 s       | 2.28 s     |
| `sed` 72 KB           | 0.86 s | 0.25 s | 1.6 s       | 1.65 s     |
| `zsh -c exit` again   | 0.64 s | 0.14 s | 1.9 s       | 1.89 s     |
| `tcsh -c exit` cached | 0.36 s | 0.14 s | 1.2 s       | 1.21 s     |
| idle                  | 0.12 s | 0.15 s |             |            |

All pings answered in both runs (413 and 410).
