# `fgxmon` D1-D3: the first round

Status: approved design for this round.  Parent design:
`2026-09-15-fgxmon-monitor-cda.md` ("the parent"), whose sections 2 to 5 (one
rendering, the interface, how values are printed, what it must not do) are
binding here unchanged.  This document records what the round covers, the
three places it departs from the parent, and how each part is checked.

## 1. Why

A desk accessory opens from the firmware's interrupt path, and FGX never sets
the firmware busy flag, so Ctrl-OA-Esc reaches it from anywhere: mid-syscall,
with every task stopped, with the shell wedged.  Every runtime fact FGX has
measured so far came from a MAME Lua probe; a real IIgs has nothing like it.
The first job waiting for it is flux-gs/fgx#56, a whole-machine hang at an
idle telnet prompt seen once on hardware and never in MAME.  The tasks panel
alone would show who is asleep; the wait and deferred-work panel is what names
an interrupt flag nobody consumed.

## 2. Scope

**In:** the parent's D1, D2 and D3.

| Panel | Key | Increment | Reached through |
|-------|-----|-----------|-----------------|
| Memory viewer | `m` | D1 | long reads, with the refusals of parent section 5 |
| Vectors | `v` | D1 | fixed firmware addresses, read live (section 3.4); FGX's handlers from the map |
| Tasks | `t` | D2 | the scheduler and TCB tables through kernel DP pointers |
| Wait and deferred work | `w` | D2 (channels), D3 (flags) | the same tables, and kernel statics from the map |
| Log | `l` | D3 | the log ring through `_kLogBufPtr`, its cursor from the map |
| Console | `c` | D3 | far-bank console state and core statics from the map |
| Banks and modules | `b` | D3 | the kernel, far and tty banks from `$00:032C`; `_modBankTab` and `_coremap` from the map, module names from the build; its own bank from its program bank |

Plus the frame (title line, findings line, key line), `r` to re-sample, the
arrow keys and space to scroll, `Esc` to leave, and the build-id refusal.

**Out, for a later round:** the devices panel; `s` and the report buffer with
its userland reader (the parent's D4); a poke mode, watch list or
disassembler.  Also out: other desk accessories' blocks and the Memory
Manager's free space, which only the Memory Manager's own structures record
(ROM-internal, different per ROM).  The banks panel's "free" is FGX's: the
coremap's view of the banks FGX owns.

**No kernel change.**  Nothing in this round adds a byte to bank 0, the core
bank, the far bank or the tty bank, and nothing changes `cda.mod` or
`loadcda`.  fgxmon ships in `/usr/fgx/cda` beside DocVue and is installed the
way DocVue is: `cda` loaded from `/etc/rc.local`, then `loadcda
/usr/fgx/cda/fgxmon.cda` (docs/CONFIGURING.md, "Desk accessories").

## 3. Where this departs from the parent

**3.1 No packer: Merlin32 writes the OMF.**  The parent planned a throwaway
Python packer because "FGX's toolchain emits FGX2".  Merlin32, which already
assembles the kernel, links OMF version 2 itself from a link file with `TYP
$B9` (Merlin32 `a65816_Link.c`, `a65816_OMF.c`).  fgxmon is ONE load segment:
within a segment Merlin32 emits cRELOC and SUPER RELOC2/RELOC3, which
`loadcda` relocates; between segments it emits SUPER INTERSEG, which
`loadcda` refuses by name.  The link file names one segment, so the output has
one, and `loadcda` would refuse a second by name.

**3.2 The debug map is assembled into the accessory, not exported by the
kernel.**  The parent put a generated map at a fixed bank-0 address.  Bank 0
has no room for it, and it does not need to be in memory at all: fgxmon is
built in the same build as the kernel and ships in the same image, which is
exactly the position of a loadable module.  So it gets what every module gets,
a generated include from `tools/gen_kernel_exports.py` (a new `fgxmon`
manifest entry), carrying the kernel statics it reads, the kernel build id,
and the ordinal-to-name table for `_modBankTab` from `tools/gen_modplace.py`.
A renamed kernel symbol fails the build, as it does for modules.  Structure
layouts (`TCB_*`, `SE_*`, `CD_*`, `TASK_*`, `WCHAN_*`, `KMEM_LOGBUF_SIZE`)
come from PUTting the same EQU headers the kernel assembles from, so they
cannot drift either.

At run time fgxmon compares its baked build id with `MOD_JT_CORE_BUILD` in
the bank-0 jump table header, as `Mod_Load` does for a module, and checks the
anchor magic at `$00:032D`.  On a mismatch it says what it found and what it
expected, and offers only the memory and vector panels, which are true of the
machine rather than of the build (parent section 7).

Rejected: the bank-0 map (no room; a kernel change for a value the build
already knows); `loadcda` reading a symbol file at boot, BSD's `nlist(3)`
route (a loader change and a parser for no gain while fgxmon ships with its
kernel; worth revisiting when `/dev/kmem` and `nlist(3)` land, apple/fgx#538).

**3.3 It draws into its own screen buffer and copies that to the text page.**
The parent said "the ROM's Text Tools"; they work (C2's TEXTTEST printed
through WriteLine), but every character goes through the firmware's COUT.
fgxmon instead renders the whole screen into an 80x24 buffer in its block and
copies it to the 80-column text page in `$E0`/`$E1` (even columns aux, odd
main; FGX inhibits text shadowing, so bank 0's page would never show).  A
repaint is then one fast copy, and the buffer IS the one rendering of parent
section 2: the screen and a later report (D4) are the same bytes by
construction.  Keys come from the keyboard hardware (`$C000`/`$C010`), as the
parent says, with interrupts masked while fgxmon runs: FGX's heartbeat empties
the keyboard latch every frame (`src/kernel/toolbox.s`, `@hb_kbdScan`) and
would otherwise take the keys.  Everything interrupt-driven (sound, the
network) therefore pauses while it is open, as FGX's tasks already do.

**3.4 The panels read the machine as it is under the menu, and say which
values the menu owns.**  While the menu is open the Desk Manager has changed
shadowing, NEWVIDEO and the screen mode, and `cda.mod` has set os_kind
(`$E1/00BC`) to 1 and owns the GS/OS entry at `$E1/00A8` (from SaveAll to
RestAll).  The values from before the chord exist only in the Desk Manager's
save area, which is ROM-internal.  So the vector panel prints those live
values labeled `(menu)`, and compares against FGX's expectations only what
neither the menu nor fgxmon touches: the interrupt vectors, against FGX's
handler addresses from the map.  The console panel reports FGX's own state,
its console statics and the SCB and palette memory, not the live video
switches.

## 4. Constraints

- Assembly, Merlin32, one OMF segment, in `src/cda/fgxmon/` with its link
  file; built by ninja; staged as `disk_src/usr/fgx/cda/fgxmon.cda`.  No
  resource fork.  Assembly is right here: fgxmon is not a BSD tool, so there is
  no vendored C to start from, and a C version would need an OMF output in
  `fgx_ld` and a freestanding runtime, which the parent deferred until the tool
  earns it.  The 65816 bug class (M/X width, DBR) is checked by the existing
  `tools/check_mx.py` on its listing and by the MAME test.
- It runs in whatever state the Desk Manager hands it.  It saves and restores
  every register and mode it changes, uses only the stack it is given (its
  direct page is a frame carved there), and reads other banks with long
  addressing rather than by changing DBR into them.
- It never writes outside its own block, the text page, and the keyboard
  strobe.  It reads `$C000`-`$CFFF` in banks `$00`, `$01`, `$E0`, `$E1` only
  at the switches it names, one at a time (`$C000`, `$C010`, the status
  switches a panel lists); the memory viewer refuses that window in those
  banks by address and prints `I/O, not read`.
- Its block lives wherever `loadcda` reserves it; size is whatever the code
  and the 1,920-byte screen buffer need, inside one bank.
- Every layout in the parent's appendix is re-read from the current tree
  before use; it predates NPROC 32, the per-task kernel direct page and the
  coremap.
- ASCII only, American spelling, comments describe the current state.

## 5. What to measure before building on it

- **Whether FGX's heartbeat runs while the accessory runs.**  The C1-C3 work
  measured that a CDA which takes IRQ.VBL stops `_kSystemTicks`; fgxmon does
  not take it.  The parent's "sampled twice" rule for the title line's
  heartbeat depends on the answer, so the first MAME run of D1 measures it.
  If ticks do not advance under the menu, the title says so and the heartbeat
  check compares against the value at the previous visit instead.
- **The state the Desk Manager enters a CDA with** (e/m/x, D, DBR, the stack),
  read in the first run rather than assumed.

## 6. How it is checked

One MAME test, `fgxmon`, boots once, opens the menu, selects fgxmon and walks
the panels, reading the text page from `$E0`/`$E1` memory.  The fgxdebug
plugin learns to press Ctrl-OA-Esc and choose a menu entry (the C1-C3 work
did this with ad-hoc Lua; it becomes a harness feature).  Not a gate test:
the gate has a seconds ratchet with no headroom, so fgxmon's test is run when
its code changes.

| Increment | The test reads | Positive control |
|-----------|----------------|------------------|
| D1 | the title with the running build id; `$00:032D` in the memory panel as `4B`; `I/O, not read` for `$E0:C000`; Esc to the menu, Quit to a shell that answers | the harness makes the two build ids disagree before opening it, and the title must refuse |
| D2 | a `sleep` started in the background shows as `S sleeping` on `WCHAN_TIMER` with its command name, beside `ps` output taken before the chord | the same row must not appear when no such task was started |
| D3 | the log panel's last line equals `dmesg | tail -1` taken before the chord; the banks panel's fgxmon row shows the bank its code runs in (the harness reads the program bank when the menu enters it), and each loaded module group's row the bank `_modBankTab` holds (read directly by the harness) with that group's names | a kernel log line written just before the chord must be the one shown |

Then Chris opens it on the GS.

## 7. Calls made in writing this, for the maintainer to check

- Assembly in Merlin32, not C (section 4), and the source under
  `src/cda/fgxmon/`, a new directory, since a desk accessory is neither a
  module nor a userland program.
- The map assembled into the accessory rather than kept in bank 0 or read from
  a file at boot (section 3.2).
- The banks panel limited to what FGX records, without the Memory Manager's
  free space or other accessories' blocks (section 2).
- Live values labeled `(menu)` rather than the values from before the chord
  (section 3.4).
- Interrupts masked while fgxmon runs, which pauses sound and the network for
  that time (section 3.3).

## 8. Left to the builder

Panel layouts and field widths within parent section 4's rules; the first set
of findings, each tied to a check it can name (parent section 3) and none
that guesses; the scroll mechanics; how the harness picks the menu entry.
