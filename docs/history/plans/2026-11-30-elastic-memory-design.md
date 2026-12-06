# Elastic memory: caches that use what is free

Status: approved 2026-11-30, with the condition that every stage is tested
on both the ROM 01 and the ROM 03 machine in MAME.  Stage 0 is done, stage
1, the elastic file cache, is built, stage 2 is a line in `/etc/rc.local`,
and stage 3 was measured and not built; the results are below.

## Why

FGX sizes its memory at build time.  The loader claims a fixed 66 banks
(`cfg/system.cfg`: kernel 3, console and font 2, modules 3, kernel heap 2,
program pool 56) and shrinks the program pool on a small machine.  The file
cache is 60 one-kilobyte buffers in one bank whatever the machine has.  On an
8 MB machine a few megabytes sit unused unless enough programs run to need
them, while a first `vi` start spends two thirds of its 5.3 s reading from
disk and a command pushed out of the cache costs 0.4 s more to start.

The machine should use all of its RAM, and should do so without a number the
user has to set: more RAM, or a smaller RAM disk, should simply mean more is
cached.

## Goals

- All RAM the RAM disk does not hold is available to FGX, on any machine size.
- A program that asks for memory gets it while any cache could be given up.
  `compress` (its tables, through `_Kmalloc_Big`) and `ntpplay` (its resident
  pattern block) are the named cases.
- No tunable.  The only constant is a low-water mark of free memory.

## Not goals

- The process table, kernel slots and bank-0 arenas: those are bound by
  bank-0 space, not by RAM.
- The block driver's own 24-block read-ahead cache.
- Resizing the RAM disk, or paging.

## What must not happen

- A cache bank released while it holds data not yet written to disk.
- A request refused while cache is still held.
- Free memory left idle for long on a machine with nothing else to do.

## Approaches considered

1. **Size everything at boot from total RAM.**  This is 4.3BSD-Reno's rule
   (`vax/machdep.c`, `startup()`: "Use 10% of memory for the first 2 Meg, 5% of
   the remaining memory").  Simple and static after boot.  It needs a fixed
   reserve for the worst case of `compress` plus `ntpplay`, which is wasted
   whenever they are not running, and it gives the cache only a twentieth of
   a large machine.
2. **Elastic caches (chosen).**  RAM stays with the Memory Manager.  The file
   cache and the program cache take banks while memory is free and are the
   first to give them back.  Every large request already passes through the
   kernel, so the kernel is where a refusal turns into a reclaim and a retry.
3. **Purgeable handles.**  Mark cache banks purgeable and let the Memory
   Manager discard them.  No policy code, but a bank can vanish between two
   uses and is discarded in the Memory Manager's order, not least recently
   used; every access would need a check.

## Design

**One way to get a bank.**  `Bank_Alloc`'s dry-pool path already asks the
Memory Manager for a bank and, when refused, frees one cached program text and
tries again.  That chain gains one step: after cached texts, release one
file-cache bank.  Order of sacrifice: program code nobody is running, then
file cache, then fail.  `_Kmalloc_Big` uses the same chain.

**File cache in self-contained banks.**  A cache bank holds its own buffer
headers and their blocks, 60 buffers a bank as now.  `struct buf` pointers are
already full far pointers and `b_addr` already carries a bank, and nothing
outside `vfs_bio.c` indexes the header array, so headers may live in any bank.
The hash table grows from 16 chains to a size fixed at boot from total RAM.

- *Grow:* when `getnewbuf` finds no free or aged buffer and the Memory Manager
  has more than the low-water mark free, add a bank instead of recycling.
- *Shrink:* pick the bank whose buffers were used longest ago; write any
  delayed-write buffers in it; take its buffers off the hash and free lists;
  return the bank.  A bank with a busy buffer is skipped.
- The first bank is permanent, so the cache never falls below today's size.

**Program cache.**  Program code already stays loaded after exit and is
reclaimed least recently used when memory is short (`text.s`, 48 entries).
It needs no change to become elastic.  The boot-time preload fills it: a
small call that loads a program's code without running it, a tool, and a list
file; ranking the list by use comes after.

**Callers that bypass the kernel.**  Toolbox internals and desk accessories
call the Memory Manager directly.  For them the cache keeps a low-water mark
free, two banks, checked on update(8)'s one-second tick.  The out-of-memory
queue (`AddToOOMQueue`, Toolbox Reference vol. 3 p. 241) would be an exact
hook, but only ROM 03 has it (stage 0), so the tick is the mechanism on both
machines and the queue is at most a later refinement for ROM 03.

**RAM disk.**  No handling.  The ROM creates it before FGX loads, so its
memory is never in the free total; without one, that memory is free and the
cache takes it.

**Boot claim.**  The fixed program pool drops from 56 banks to a small
minimum and grows by Memory Manager grants, as it already can.  On a 4 MB
machine with no RAM disk the fixed claim leaves 159 KB free while about
fourteen pool banks stand idle, which is what this stage gives to the cache.
It does not help the 4 MB machine with a RAM disk (stage 0): that one is
short of memory for processes, not of a way to share it.

## Stages

0. **Measure and verify.**  Done; see below.
1. **Elastic file cache**, wired into the reclaim chain and the tick.  An
   8 MB machine has 2.8 to 3.9 MB free for it today.
2. **Preload** of a fixed list at boot, then ranking by use.
3. **Smaller boot claim**, with the program pool growing on demand, for the
   machines where the fixed claim takes everything.

Every stage is run on `apple2gs` (ROM 03) and `apple2gsr1` (ROM 01), at 8 MB
and at 4 MB (`FGX_MAME_MACHINE`, `FGX_MAME_RAM`).

## Stage 0 results (2026-11-30, MAME, idle console prompt, `vmstat -m`)

| Machine | RAM | RAM disk | Free | Largest block | |
|---|---|---|---|---|---|
| ROM 03 | 8 MB | 1 MB, made from the Control Panel setting | 2,847 KB | 2,687 KB | |
| ROM 01 | 8 MB | none | 3,871 KB | 3,712 KB | |
| ROM 03 | 4 MB | 1 MB | - | - | `fork refused`; getty cannot be spawned on the virtual consoles; a pipeline does not run |
| ROM 01 | 4 MB | none | 159 KB | 64 KB | boots and runs |

- FGX boots and passes `smoke` on both ROMs.  The boot claim is 63 banks at
  $3C on both; the kernel heap is three banks, all nearly full, one of them
  the file cache's 60 KB.
- The out-of-memory queue: read from each ROM's Memory Manager function table
  (system tool table at $E103C0, tool 2).  ROM 03 has routines of their own at
  functions $0C, $0D and $2F (AddToOOMQueue, DeleteFromOOMQueue, RealFreeMem);
  on ROM 01 all three are the shared not-implemented entry.  This is the
  table's evidence, not a call that was made.
- At idle the largest block is within 160 KB of the free total on both, so
  whole banks are obtainable from a fresh boot.  What long use does to that is
  not measured yet and belongs to stage 2's tests.
- Why the 4 MB ROM 03 machine cannot fork: the loader's claim shrinks to 41
  banks at $02, a pool of 34, and an idle system's process images already
  fill it -- the free map holds no whole bank -- while the Memory Manager has
  nothing left to grant.  The idle footprint, about 34 banks with every
  process holding a whole data bank, is what a small machine cannot afford.
  That is outside this design (flux-gs/fgx#54).
- The block table's row count is still to be read (16 by its comment in
  `include/memmap.s`); a row can describe a run of banks.

## How we will know it works

- With the cache full, `compress -b16` of a large file and `ntpplay` both run.
- `manyproc` still passes; a 4 MB configuration boots and runs.
- A crash test after heavy cache use finds no more damage than today's.
- `vi`'s first open after boot approaches its warm time once preloaded, and a
  command no longer slows down after an unrelated `ls`.

## Left to the builder

- The hash size rule, and whether cache banks are granted singly or in runs.
- How "used longest ago" is kept per bank.
- The preload call's interface.

## Stage 1 as built (2026-12-01)

The elastic file cache is `src/kernel/vfs/vfs_bio.c` (bufgrow, bufshrink,
bufreclaim, buftick, bufroomy), with KSVC_CACHEGRANT in the core and far slot
85 for the reclaim.  Where it differs from the design above:

- The hash table is a fixed 256 chains, with Reno's three-member heads, not
  sized at boot.
- The cache's ceiling is 48 banks, 3 MB, and it stops while the block table
  keeps a quarter of its rows.
- Cache banks are Memory Manager grants only, never banks of the program
  pool, so until stage 3 the pool's idle banks are not cache.
- The reclaim a refused claim makes writes nothing: it runs in the middle of
  process creation, so a bank holding a delayed write waits for the tick.
- The kernel heap's own growth is not hooked; the two-bank reserve covers it.
- `ufs_read` sent whole blocks of large reads straight to the caller, which
  kept file data out of the cache; it does so now only when the cache is at
  its floor and has been refused a bank.

Results, MAME at 7 MHz:

| | |
|---|---|
| ROM 03, 8 MB, idle prompt | 23 cache banks; 38 after reading 1.8 MB |
| ROM 01, 4 MB | no cache banks; the direct read as before |
| 128 KB and 256 KB allocations with 159 KB free | succeed, ROM 01 6 MB and ROM 03 8 MB |
| 22 background processes with the cache full | start, ROM 03 8 MB, ROM 01 8 MB and 6 MB |
| cat of 585 KB to /dev/null, repeated | 6.91 s each time -> 1.95 s once read |
| ls -l /bin over telnet | unchanged |
| first vi open after boot | 5.3 -> 5.2 s: unchanged, which is stage 2's |

A crash: after eight idle seconds the volume checks clean with the files
whole.  Cut off immediately after two copies, both new files are lost and
their 582 blocks leaked, where the 60-buffer pool lost one file and 182
blocks: a small pool forced delayed writes out early.  The window in time is
unchanged, one to two idle seconds and thirty busy ones.

smoke passes on ROM 01 at 4 and 8 MB and ROM 03 at 8 MB; ROM 03 at 4 MB fails
as it did before (flux-gs/fgx#54).

## Stage 2 as built (2026-12-03)

The preload is one line of `/etc/rc.local`, run in the background at boot:

    (tcsh -c true; ls -l /bin; cat /bin/vi) >/dev/null 2>&1 &

It leaves tcsh's text in the shared-text table, and ls, what `ls -l /bin`
reads and vi's blocks in the file cache.  Where it differs from the design
above: there is no call that loads a program's code without running it, no
tool and no list file, and nothing ranks the list by use.  The line is the
list, and a site edits it.

Results, MAME at 7 MHz, 8 MB, by telnet, without and with the line:

| | ROM 03 | ROM 01 |
|---|---|---|
| first login, password to prompt | 5.5 -> 1.7 s | 5.5 -> 1.8 s |
| first `ls -l /bin` | 3.7 -> 3.0 s | 3.6 -> 2.8 s |
| first vi open | 5.2 -> 3.4 s | not measured |
| a later login; a later vi open | 1.1 to 1.3 s; 2.5 s | 1.1 to 1.3 s |

- The telnet port answered five to six seconds later after boot with the
  line, by a probe every five seconds: the reads compete with the end of the
  boot.
- ROM 01 at 4 MB boots and runs with the line; the first login there is no
  faster (5.6 s).  That machine has no cache banks (stage 1).
- A first vi open with the line is still 0.9 s slower than a later one.

The warm-up's own sequence is what exposed flux-gs/fgx#55, a fault in the
bank-0 stack overlay and not in the cache; stage 1's growth was held at its
floor for two days on that account and is on again.

## Stage 3: measured, not built (2026-12-03)

The design took the program pool's unused banks to be idle and meant to hand
them to the file cache.  They are not idle.  With one telnet session open
after a round of ordinary commands the pool holds, in banks:

| | pool | process data, modules, consoles, swap | code in use | code nobody runs | free |
|---|---|---|---|---|---|
| ROM 03, 8 MB | 56 | 34.0 | 10.1 | 9.2 | 2.6 |
| ROM 01, 4 MB | 50 | 34.0 | 10.1 | 2.8 | 3.1 |

- A program's code, and a copy of its initial data, are placed by the page in
  the pool's map and nowhere else; a Memory Manager grant is a whole bank and
  is not in the map.  What the pool does not need for processes it fills with
  programs that have exited, which is the program cache of this design.  A
  smaller pool would trade that cache for file cache, bank for bank.
- On the 4 MB machine the loader already shrinks its claim to what the
  Memory Manager has (57 banks, a pool of 50, 159 KB left).  About eight banks
  are spare in the whole machine with one session, and a second session does
  not fit: either its login is refused for memory, or it logs in and every
  later command is.  What binds there is a whole data bank for each process
  (thirteen at an idle prompt), which is flux-gs/fgx#54 and not the split
  between the pool and the cache.
- With the 60-buffer floor that machine runs a round of nine commands as
  fast as the 8 MB one, 7.5 to 7.7 s against 7.4 to 7.7 s; its first login
  is 2.2 to 2.8 s, once 6.0 s.

One change to the order of sacrifice was tried and dropped.  `Bank_Alloc`,
finding no whole bank in the map, frees programs nobody runs before it asks
the Memory Manager; asking first, and the cache next, kept those programs
loaded through a busy moment (a second login, vi, a pipeline).  The round of
commands after it was 0.3 s slower than the round before under either order:
with the binaries in the file cache, loading a program again costs about
35 ms.

What the measuring found instead, both fixed:

- A refused exec left its process without a swap home, and the kernel halted
  when that process was next parked (flux-gs/fgx#57).  It needs the stack
  overlay's home pool to be out of room: a second login on the 4 MB machine,
  or a login after five nested shells on the 8 MB one.
- telnetd started to catch SIGCHLD after its fork.  The child of a fork runs
  first, so a child that could not exec login for memory was gone before the
  handler was set, and the session stayed open with nobody behind it.
