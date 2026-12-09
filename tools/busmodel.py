#!/usr/bin/env python3
"""busmodel -- a MAME run's time on a real IIgs, from its 1 MHz bus accesses.

    busmodel.py DUMP.json --hw twgs15 [--mame mame16] [--profiles FILE]
    busmodel.py --self-test

MAME runs the 65816 at the speed it is told but charges the slow side -- card
registers, card ROM, banks $E0/$E1, writes the SHR shadow copies there -- far
less than a real machine does, and charges a write no more than a read, where
an accelerator that caches reads puts every write through to the machine's
own memory.  A run made with "bus_count": true carries how many of each kind
of access it made (dump.json bus_counts), and `busrate b' gives each
machine's profile: what each kind costs beyond a fast access, and the ticks
of a loop with no stores.  Then

    T_hw = T_mame * r + sum over classes of n * (h - m * r)

with T_mame the run's emulated time from the command being typed in to its
prompt coming back, r the machine's store-free loop over MAME's (its speed
against MAME's), and m and h each kind's cost on MAME and on the machine.
The dump says the speed MAME ran at (bus_a2cfg, run.py's FGX_MAME_A2CFG),
which picks the MAME profile; --mame must agree with it.  wr counts every byte written, so a slow write's
cost is wr's plus its own class's.  It is an estimate: an accelerator's cache
misses, and a device's latency beyond its bus accesses, are not in it, and a
storage run counts the firmware of MAME's disk card, not the machine's.
Profiles are tools/busmodel.json, each a `busrate b' line.
"""
import argparse
import json
import os
import re
import sys

CLASSES = ("wr", "io_rd", "io_wr", "slow_rd", "slow_wr", "shadow_wr")
PROFILES = os.path.join(os.path.dirname(os.path.abspath(__file__)),
                        "busmodel.json")


def parse(line):
    """A `busrate b' line -> {"ram": ticks, class: ns, ...}."""
    v = dict((k, int(x)) for k, x in re.findall(r"(\w+)=(-?\d+)", line))
    missing = [k for k in ("ram",) + CLASSES if k not in v]
    if missing:
        raise ValueError("profile lacks " + ", ".join(missing) + ": " + line)
    return v


def pick_mame(prof, dump, name):
    """The name of the MAME profile for the speed the run was made at."""
    a2 = dump.get("bus_a2cfg")
    if a2 is None:
        raise ValueError("the dump does not say MAME's speed (no bus_a2cfg)")
    names = sorted(k for k, v in prof.items() if v.get("a2cfg") == a2)
    if name is None and names:
        return names[0]
    if name not in names:
        raise ValueError("the run was made at FGX_MAME_A2CFG=%d, whose profile "
                         "is %s, not %s" % (a2, " or ".join(names) or "missing",
                                            name))
    return name


def predict(dump, m, h):
    """-> (T_mame, T_hw, r, [(class, count, seconds added)])."""
    n = dump["bus_counts"]
    missing = [c for c in CLASSES if c not in n]
    if missing or "bus_count_to" not in dump:
        raise ValueError("the dump lacks %s; make the run again"
                         % ", ".join(missing or ["bus_count_to"]))
    t_mame = (dump["bus_count_to"] - dump["bus_count_from"]) / 60.0
    r = h["ram"] / float(m["ram"])
    parts = [(c, n[c], n[c] * (h[c] - m[c] * r) * 1e-9) for c in CLASSES]
    return t_mame, t_mame * r + sum(p[2] for p in parts), r, parts


def self_test():
    dump = {"frame": 760, "bus_count_from": 100, "bus_count_to": 700,
            "bus_a2cfg": 7,
            "bus_counts": {"wr": 10000, "io_rd": 1000, "io_wr": 0,
                           "slow_rd": 0, "slow_wr": 0, "shadow_wr": 0}}
    m = parse("BUS ram=100 wr=0 io_rd=400 io_wr=0 slow_rd=0 slow_wr=0 "
              "shadow_wr=0")
    h = parse("BUS ram=200 wr=200 io_rd=1500 io_wr=0 slow_rd=0 slow_wr=0 "
              "shadow_wr=0")
    t_mame, t_hw, r, _ = predict(dump, m, h)
    assert (t_mame, r) == (10.0, 2.0), (t_mame, r)
    # 20 s of CPU, 1000 * (1500 - 800) ns and 10000 * 200 ns.
    assert abs(t_hw - 20.0027) < 1e-9, t_hw
    try:
        parse("BUS ram=1 io_rd=2 io_wr=3 slow_rd=4 slow_wr=5 shadow_wr=6")
    except ValueError:
        pass
    else:
        raise AssertionError("a short profile was taken")
    prof = {"m7": {"a2cfg": 1}, "m16": {"a2cfg": 7}, "hw": {}}
    assert pick_mame(prof, dump, None) == "m16"
    assert pick_mame(prof, dump, "m16") == "m16"
    old = dict(dump); del old["bus_a2cfg"]
    short = dict(dump, bus_counts={"io_rd": 1})
    early = dict(dump); del early["bus_count_to"]
    for f in (lambda: pick_mame(prof, dump, "m7"),
              lambda: pick_mame(prof, dump, "hw"),
              lambda: pick_mame(prof, old, None),
              lambda: predict(short, m, h),
              lambda: predict(early, m, h)):
        try:
            f()
        except ValueError:
            continue
        raise AssertionError("a mismatched profile or a short dump was taken")
    print("busmodel: self-test: ok")


def main(argv):
    ap = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    ap.add_argument("dump", nargs="?")
    ap.add_argument("--mame", help="profile the run was made under")
    ap.add_argument("--hw", help="profile of the machine to predict")
    ap.add_argument("--profiles", default=PROFILES)
    ap.add_argument("--self-test", action="store_true")
    a = ap.parse_args(argv)
    if a.self_test:
        self_test()
        return 0
    if not (a.dump and a.hw):
        ap.error("DUMP and --hw are needed")
    prof = json.load(open(a.profiles))
    dump = json.load(open(a.dump))
    if "bus_counts" not in dump:
        sys.exit("busmodel: %s has no bus_counts (run with \"bus_count\": true)"
                 % a.dump)
    if a.hw not in prof:
        sys.exit("busmodel: no profile %s in %s" % (a.hw, a.profiles))
    try:
        a.mame = pick_mame(prof, dump, a.mame)
        t_mame, t_hw, r, parts = predict(dump, parse(prof[a.mame]["line"]),
                                         parse(prof[a.hw]["line"]))
    except ValueError as e:
        sys.exit("busmodel: %s: %s" % (a.dump, e))
    print("MAME (%s)  %8.2f s" % (a.mame, t_mame))
    print("  CPU at %s's speed (x%.2f)  %8.2f s" % (a.hw, r, t_mame * r))
    for c, n, s in parts:
        print("  %-9s %10d  %+8.2f s" % (c, n, s))
    print("%s predicted  %8.2f s  (x%.2f)" % (a.hw, t_hw,
                                               t_hw / t_mame if t_mame else 0))
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
