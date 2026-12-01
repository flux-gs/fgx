# Elastic memory: caches that use what is free

Status: proposed 2026-11-30, awaiting approval.  Nothing here is built.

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
free, two banks, checked on update(8)'s one-second tick.  If ROM 03's Memory
Manager has the out-of-memory queue (`AddToOOMQueue`, Toolbox Reference vol. 3
p. 241) without GS/OS's patches, that hook replaces the tick; this is not yet
tested.

**RAM disk.**  No handling.  The ROM creates it before FGX loads, so its
memory is never in the free total; without one, that memory is free and the
cache takes it.

**Boot claim.**  The fixed program pool drops from 56 banks to a small
minimum and grows by Memory Manager grants, as it already can.  Otherwise a
4 MB machine has no free memory for cache at all.

## Stages

0. **Measure and verify.**  Free memory and largest block at an idle prompt on
   8 MB with and without a RAM disk; whether the out-of-memory queue exists on
   ROM 03; how many grant rows the block table has (16 by its comment); whether
   whole banks remain obtainable once memory is fragmented.
1. **Elastic file cache**, wired into the reclaim chain and the tick.
2. **Preload** of a fixed list at boot, then ranking by use.
3. **Smaller boot claim**, with the program pool growing on demand.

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
