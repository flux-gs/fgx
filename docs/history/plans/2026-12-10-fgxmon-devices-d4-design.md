# FGXmon: the devices panel and D4, the saved report

Status: design for this round, for the maintainer's approval.  Parent design:
`2026-09-15-fgxmon-monitor-cda.md` ("the parent"); its sections 2 to 5 (one
rendering, the interface, how values are printed, what it must not do) bind
here unchanged.  The previous round: `2026-12-09-fgxmon-d1-d3-design.md`.

## 1. Why

The panels show the machine's state only while someone is looking at the
screen.  The parent's D4 keeps it: `s` saves every panel as one text report,
and a command prints it once there is a shell again.  The harness can then
check a whole report instead of scraping the text page panel by panel.  The
devices panel is the parent's panel 7, the one panel the first round left out.

## 2. Scope

**In:**

- **`d`, devices.**  One row per registered character device, read through
  `_cdTablePtr` (kernel DP $30): the number and `/dev` name
  (`20 /dev/cda`, parent section 4), the bank that owns its operations, named
  the way the banks panel names banks (`$7C kernel (core)`,
  `$3F modules: ufs`), the minor, the live open count, whether it is a tty, and
  `record` when `CDF_RECORD` is set.  Finding: a device whose operations are in
  a bank that is neither a kernel bank nor a loaded module's ("device 20
  /dev/cda: its operations are in bank $55, where no module is loaded").
- **`s`, save.**  Renders every panel in turn into a report buffer in
  FGXmon's own block, then puts the panel it was on back.  The findings row
  says what was saved ("report saved: 312 lines, 14,210 bytes; `fgxmon`
  prints it after Quit").  A refused kernel saves the title, vectors and
  memory only.
- **The report**, parent section 2's format, and the screen's bytes:

      # FGXmon report 1  kernel $9F03  ticks 15062 (4m 11s)
      # section tasks
       PID PPID  PGRP  STATE ...      <- the panel's rows, as on screen
      # finding pid 7 sleeps on the TCB of pid 4, which is gone: ...
      # section wait
      ...
      # end

  Each panel's rows go in exactly as the body shows them, with the inverse bit
  cleared and trailing spaces trimmed.  A panel's finding, when it has one,
  becomes its `# finding` line.  A report that would not fit ends in
  `# truncated` before `# end`.
- **`CDAIOCSTAT`, in `cda.mod`**: BSD's `LMSTAT` (NetBSD 0.9
  `sys/kern/kern_lkm.c`, `struct lmc_stat` in `sys/sys/lkm.h`) for desk
  accessories.  The caller gives a slot number, or -1 and a name; it gets back
  the CDA's name, its user ID, and its block's address and size.  ENOENT for
  an empty slot or an unknown name, EINVAL past the last slot, as LMSTAT
  returns.  `cda.mod` already keeps a registry entry per installed CDA (its
  user ID and resource-fork block); the entry gains the code block's address
  and size, recorded at `CDAIOCINSTALL`.
- **`loadcda` builds a segment a window at a time.**  Found while building:
  it held a segment's record body and its relocated image whole, twice the
  segment in one data bank, so the 49 KB FGXmon failed with `out of memory`
  (and anything much over 30 KB would have).  It now reads the records again
  for each 8 KB window of the image, with four bytes of margin either side
  for a relocation that straddles an edge, and hands each window to
  `cda.mod`.
- **`fgxmon(8)` the command**, `/usr/fgx/bin/fgxmon`, in C: opens
  `/dev/cda`, asks `CDAIOCSTAT` for `FGXmon`, and reads the report through
  `/dev/mem` (whose file offset is the 24-bit address).  FGXmon's block starts
  with its CDA header; right after it, a descriptor gives a magic, the
  report's address, its length (0 until the first save) and how many saves
  there have been.  It prints the report, or says that none has been saved
  since FGXmon was loaded.

**Out:** surviving a restart.  The report lives in FGXmon's block, which
`/etc/rc.local` reloads at boot, so a wedge that needs Ctrl-OA-Reset still
loses it; what D4 gives is a report from a machine that is stuck but still
reaches a shell (a hung console with telnet working, a wedged foreground job),
and the harness's read.  Keeping a report across a restart, or sending it out
the serial port, is a later round if it is wanted.  Also out, as before: a
poke mode, a watch list, a disassembler.

## 3. Budget

The report buffer is **24 KB**, inside FGXmon's block.  A full report today is
about 15-20 KB: the log at most 4 KB of text, the other panels a few hundred
short rows.  The block then comes to about 47 KB, still one bank.  Merlin32
writes reserved space into the file (RESSPC is 0), so `fgxmon.cda` grows by the
same 24 KB, which `loadcda` reads at boot.

## 4. Constraints

The first round's, unchanged: Merlin32, one OMF segment, no call into FGX from
the accessory, reads of `$C000`-`$CFFF` only at named switches, writes only to
its own block, the text page and the keyboard strobe.  The report buffer is in
the block, so saving writes nothing new.  `cda.mod` is a kernel module, so the
`CDAIOCSTAT` change is built and staged with the kernel, and its `ioctl`
numbers are shared with the command the way `loadcda`'s are (a comment on
each side naming the other).

## 5. How it is checked

The `fgxmon` MAME test grows:

| Part | The test reads | Positive control |
|------|----------------|------------------|
| devices | the `d` panel lists `20 /dev/cda` owned by its module's bank, and `/dev/null` by the kernel | a poke moves a device's operations to an empty bank; the finding must name it |
| save | after `s`, Quit and `fgxmon`, the report's `# section devices` rows equal the panel's rows on the text page, and every section is present | `fgxmon` before any save says none has been saved |
| `CDAIOCSTAT` | the command finds FGXmon by name; an unknown name is ENOENT | the same command with a name nothing loaded must fail |

Screenshots of the new panel and of a printed report go to the maintainer as
each lands.

## 6. Then the review's minors

From the first round's final review, in the same branch, each with a test
where one can fail: the scroll reset on reopening a panel pinned by the test;
the log's wrapped-ring order exercised; findings for a coremap with no
terminator, a TCB status the tool does not know, and an FGX vector whose first
byte is not JML; `$C01F` read, with a finding when the menu is not in 80
columns; the banks panel's own-bank row discriminated; Return on an empty
go-to prompt cancels; `CLD` on entry; the generated header's `fgxmon.mod`
wording, and the title's `not sampled` replaced with what it means
(`not measured (interrupts were off)`).

## 7. Calls made in writing this, for the maintainer to check

- The report buffer's size, 24 KB (section 3); the parent left it to the
  maintainer.
- `cda.mod` gains `CDAIOCSTAT`, BSD's LMSTAT shape, rather than the command
  scanning memory for FGXmon's block, or `loadcda` writing the address to a
  file.
- The reader is a command named `fgxmon`, documented in the same `fgxmon(8)`,
  rather than a flag on `loadcda` or a second name.
- The report does not survive a restart (section 2, Out).
