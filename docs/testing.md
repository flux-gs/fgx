# Testing FGX

## The gate is a smoke test plus a BUDGETED set

The gate runs `smoke` plus a set of further MAME boot tests, `GATE_TESTS` in
`tools/gate.sh` (44 besides smoke).  That set has a **declared-time ceiling**,
`BUDGET_S` in `tools/mame_test/gate_budget.py`, and the gate refuses to run over
it.  Adding a gate test means **taking one out**.

The ceiling is a **ratchet**: it only goes down. Deletions buy headroom and the
commit that deletes lowers the ceiling by what it freed, or the slack just
refills.

```bash
tools/gate.sh              # build + tests, then write .gate/<sha>.json
tools/gate.sh --no-tests   # build only (receipt marked build-only; not releasable)
python3 tools/mame_test/gate_budget.py   # what the corpus costs, and its ceiling
```

**Read the verdict line, not just `$?`.** The gate serialises itself with a
`.gate.lock` directory, and a gate that finds the lock held exits **75**
(`EX_TEMPFAIL`) after printing `SKIPPED` on stdout and stderr: it ran nothing, so
it reports neither green nor red. The contention is routine -- the pre-push hook
spawns a gate on every feature-branch push, and running one by hand right after
pushing is the obvious next move -- so treat 75 as "retry when it finishes". A
skip writes no receipt, which is what keeps `release.sh` honest: absent is red.

`tools/mame_test/tests/smoke.json` boots `disk/fgxroot.fs` in headless MAME, waits
for the shell prompt, runs `ls /`, and asserts the listing came back. That is the
whole behavioural contract:

- the kernel starts,
- `init` runs,
- a login shell reaches a prompt,
- it can execute a binary,
- the binary produces correct output,
- and control returns to the prompt.

If that passes, the tree is not broken in a way that blocks development. If it
fails, something fundamental is wrong and you want to know immediately.

```bash
python3 tools/mame_test/run.py --headless --no-state --fresh smoke
python3 tools/mame_test/run.py --window --no-state smoke   # watch it boot
python3 tools/mame_test/run.py --debug smoke               # window, no timeout
```

## What else runs, and why it isn't "tests"

These are **source assertions**, not behavioural tests. Some thirty of them
(`tools/check_*.py` and a few generators' `--check`) run in seconds as ninja
edges, and each catches a class of fault that is invisible to a boot because it
corrupts at runtime, silently, later.  Among them:

| check | catches |
|---|---|
| `check_mx.py` | 65816 M/X flag leaks -- an 8-bit access where 16 was meant |
| `check_baked_addrs.py` | kernel-data addresses hardcoded into userland |
| `check_provenance.py` | a 2.11BSD-derived file with no attribution |
| `gen_syscall_table.py --check` | syscall table drifted from `include/loader.s` |
| `gen_w5100_patchsites.py --check` | W5100 self-mod tables drifted from the listing |
| `check_nfs_readonly.py` | a call that changes a file named in the NFS read module (its stamp is an input of `nfs.mod`) |

Each **self-tests before it is trusted** (`--self-test`), because a checker that
passes by finding nothing is indistinguishable from one that stopped looking.

The `nfs*` manifests are not in the gate: each needs an Uthernet II and runs
`tools/mame_test/nfs3fake.py` on the host as its server, a read-only fake
that logs any writing call as `WRITE-CLASS` and that each test asserts never
happens.  Options make it misbehave on purpose (`--drop-after`, `--stall`,
`--stale`, `--oversize`, `--change-after`, `--big-ids`, `--fh64`).

Separately, `bash toolchain/tests/run.sh` diffs fcc's ~700 fixture goldens
(a few minutes, no emulator). `gate.sh` runs it only when `toolchain/` changed -- fcc
unchanged means its codegen cannot have regressed.

## Predicting hardware time from a MAME run

MAME runs the 65816 at the speed it is set to, but charges the IIgs's 1 MHz
side -- card registers, card ROM, banks $E0/$E1, and the super-hires writes the
shadow copies there -- far less than a real machine: about 180 ns an access at
16 MHz, against about 1.8 us for a register read on a TransWarp GS.  It also
charges a write no more than a read, where an accelerator that caches reads
puts every write through to the machine's own memory (about 210 ns a byte on
the TransWarp GS).  Three pieces estimate what a MAME figure would be on a
machine:

- `/testbin/busrate b` prints a machine's bus profile: the ticks of a loop with
  no stores, what a byte written costs beyond a byte read, and the extra
  nanoseconds of each kind of slow access.  Profiles live in
  `tools/busmodel.json`.
- A manifest with `"bus_count": true` has the fgxdebug plugin count the run's
  bytes written and its slow accesses of each kind while the command runs,
  from the frame its last byte is typed in to the frame the prompt comes back
  (`bus_counts`, `bus_count_from`, `bus_count_to` in `dump.json`, with the
  speed MAME ran at in `bus_a2cfg`).  Such a run is always typed by inject,
  and boots MAME's `cffa3000` unless the manifest or `FGX_MAME_HDSLOT` names
  a card.
- `tools/busmodel.py DUMP.json --hw NAME` scales the run's time by the
  machine's speed against MAME's and adds each kind's count times its extra
  cost on the machine.  It takes the MAME profile for the speed the run was
  made at, and refuses a `--mame` that does not match it.

Make the run with MAME near the machine's speed (`FGX_MAME_A2CFG=7` is
16 MHz).  It is an estimate, and reads fast: on the TransWarp GS it came within
15% for `busrate b` and 54% under for console output.  Not in it: an
accelerator's cache misses, and a device's latency beyond its bus accesses
(a CF card's write time, say).

The disk card's firmware runs for every block a run reads or writes, executing
a program included, and the card sets what that costs: from 0.5 I/O-space
accesses a byte read (`cffa3000`) to 9 (`retronet`, the harness default).
MAME's `cffa3000` runs the real card's firmware but not FGX's path on the real
card, which is extended SmartPort with multi-block reads, so give a run that
reads or writes much as a range: the same run on `cffa3000`, `microdrive` and
`scsi` (`FGX_MAME_HDSLOT=`, `microdrive` needing `MDTTOOL`).  On the TransWarp
GS, `cp /bin/tcsh /tmp/x` took 9.6 s against 5.1-26 s, and `cat /bin/tcsh`
1.3 s against 2.3-4.5 s.  Design: `history/plans/2026-12-08-bus-model-design.md`.

## What joins the gate

A test proposed for `GATE_TESTS` should answer:


1. **What product failure does this catch that the smoke test misses?** If it
   cannot name one, it is not earning its runtime.
2. **How does it fail when the HARNESS is broken rather than the OS?** The old
   suite could not distinguish those, which is exactly why its red was
   ignorable.
3. **What is its wall-clock cost, and does that cost scale with the corpus or
   with the change?** Per-change is fine; per-corpus is how you reach 30 minutes.
4. **Can it report a false green?** A cached pass, a skipped rig, a check whose
   tool never ran, a suite that aborted early with no summary -- all four
   happened here.
5. **What comes OUT to pay for it?** Only for a test that joins `GATE_TESTS`.
   The budget is fixed, so this one has an answer or the test does not go in the
   gate -- it can still live in the corpus and be run by name. This is the only
   question on the list that a single test cannot answer by itself, which is why
   it is the only one with a checker behind it.

Why the budget exists, and how the suite was deleted and then regrew, is
recorded in [history/audits/2026-09-07-test-suite-history.md](history/audits/2026-09-07-test-suite-history.md).

## When the gate goes red and then green

**A verdict is never erased.** `.gate/<sha>.json` is overwritten by the next run
of the same commit, so every verdict is also appended to `.gate/history.jsonl`,
and a green receipt records `reds_before`: how many times that SHA had already
failed. A gate that flakes red and passes on a re-run now leaves both facts
behind, instead of a clean history that did not happen (apple/fgx#262).

**"It is flaky" is a claim with a number attached.** `run.py` journals every
result under the fingerprint of the test's INPUTS -- disk image, manifest,
staged files, check_script, env -- so a key seen both green and red gave two
answers to identical inputs. That is a flake by definition rather than by
impression:

```bash
python3 tools/mame_test/flakes.py --days 30      # rate per test
python3 tools/mame_test/flakes.py --test morepty --test logintest
```

Raw fail counts cannot be used for this: a fixture is red until it works, and
that is development, not flakiness. Grouping by input key removes nearly all of
it, because a test under development changes its own inputs.

**A failed screen assertion prints the screen.** A bare `screen missing 'X'`
line is not diagnosable after the fact -- the scratch dir is reused by the next
run -- and that is why apple/fgx#262's two flakes were re-run to green rather
than explained. The tail of the capture now goes into the log beside the
failure.

## Writing a manifest

**Prefer extending an existing manifest**: a second assertion on a boot already
being paid for is free, and a source assertion (a ninja edge, seconds, no
emulator) is nearly free. A new manifest is the last resort. When it is the
right answer, the harness format is:

```json
{
  "name": "smoke",
  "description": "what product failure this catches",
  "command": "ls /",
  "timeout_s": 25,
  "expect": {
    "screen_contains": ["etc", "sbin", "usr", "fgx#"],
    "screen_lacks":    ["BRK", "PANIC", "not found"]
  }
}
```

In `screen_contains`, a list in place of a string is met by any one of its
strings: `["halted after 29", "halted after 3"]` for a time that may be 29 ticks
or 30.

Optional `"requires": {"env": [...], "tcp": "host:port", "reason": "..."}`
declares a rig the test needs; unmet, it is reported as **skipped** and named
individually, never counted as a pass.

`"mame_slots": ["-sl1", "uthernet2"]` puts a card in a slot; `"uthernet"` is
the original Uthernet, with its CS8900A.  A test with either runs at real-time
pace and after the parallel batch, because the card is on the host's network.  With more than one, every card is wired to
that network; left to itself MAME wires the first and leaves the rest
connected to nothing, which `"mame_wire": "first"` asks for -- the way to give
a test a second card on a network that is not the first card's.

Two tests need more than one machine.  `tools/mame_test/forward.sh` boots three
at once -- a router with two cards and a host on each of its networks -- and
passes when an echo crosses the router; its three manifests (`fwdrouter`,
`fwdnear`, `fwdfar`) skip when run any other way.  `tools/mame_test/cs.sh` is
the same three with an Uthernet in two of them: the router has one card of each
kind and the near host only an Uthernet, and it passes when echoes and a 24 KB
page cross (`csrouter`, `csnear`, `csfar`).  `cscard` is one machine with one
Uthernet on the host's real network, as `boot_netstart` is with an Uthernet II.
`tools/mame_test/nat.sh` is `forward.sh`'s three with `nat` on the router's
outside card and no route back on the outside host, which must then be
answering the router: echoes, two HTTP fetches and an NTP query cross it
(`natrouter`, `natnear`, `natfar`).

Two traps worth keeping in mind, both of which produced long-lived false results
here:

- The SHR console wraps, and the boot `dmesg` is verbose -- assert on **short
  anchors** (one word, the prompt), never long substrings that can straddle a
  wrap.
- Make the asserted output **not a substring of the typed command**, or the
  command echo alone satisfies the match whether the program ran or not.
