#!/usr/bin/env python3
"""busprobe_check -- the BUS line of `busrate b' is whole and agrees with BR.

    busprobe_check.py DUMP.json

Reads dump.txt beside the dump.  Fails unless the BUS line has every field as
a number at or above zero (wr, a difference near zero on MAME, may dip to
-10), and its io_rd is within 15% of the BR line's
extra_ns.  The two measure the same thing, a read of $E0C019 beyond a read of
fast RAM, with different loops (a C loop through a pointer, a hand-written
LDAL loop), so agreement says both loops and both sums are right.
"""
import re
import sys
from pathlib import Path

FIELDS = ("ram", "wr", "io_rd", "io_wr", "slow_rd", "slow_wr", "shadow_wr")


def check(text):
    bus = re.search(r"BUS " + " ".join(r"%s=(-?\d+)" % f for f in FIELDS), text)
    br = re.search(r"BR reps=\d+ ram=\d+ io=\d+ extra_ns=(-?\d+)", text)
    if not bus:
        return "no whole BUS line"
    if not br:
        return "no BR line"
    v = dict(zip(FIELDS, (int(x) for x in bus.groups())))
    neg = [f for f in FIELDS if v[f] < (-10 if f == "wr" else 0)]
    if neg:
        return "negative: " + ", ".join(neg)
    ref = int(br.group(1))
    if ref <= 0 or abs(v["io_rd"] - ref) > 0.15 * ref:
        return "io_rd %d against BR extra_ns %d" % (v["io_rd"], ref)
    return None


def main(argv):
    if argv[1:] == ["--self-test"]:
        good = ("BUS ram=120 wr=-3 io_rd=420 io_wr=380 slow_rd=410 slow_wr=390 "
                "shadow_wr=400\nBR reps=64 ram=373 io=617 extra_ns=412\n")
        assert check(good) is None, check(good)
        assert check(good.replace("io_rd=420", "io_rd=600"))
        assert check(good.replace("slow_wr=390", "slow_wr=-5"))
        assert check(good.replace("BR reps", "XX reps"))
        assert check(good.replace(" wr=-3", ""))
        assert check(good.replace("wr=-3", "wr=-40"))
        assert check("nothing")
        print("busprobe_check: self-test: ok")
        return 0
    text = (Path(argv[1]).parent / "dump.txt").read_text(errors="replace")
    why = check(text)
    m = re.search(r"BUS ram=.*", text)
    print("busprobe: %s -- %s" % ("FAIL" if why else "PASS",
                                  why or (m.group(0) if m else "")))
    return 1 if why else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
