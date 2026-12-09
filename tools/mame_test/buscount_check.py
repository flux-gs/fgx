#!/usr/bin/env python3
"""buscount_check -- dump.json's bus_counts hold `busrate b''s own accesses.

    buscount_check.py DUMP.json

busrate b makes BK * BN * 4 = 960,000 pointer accesses of each kind; a read
is two bytes (fcc loads a char 16-bit).  Its write loops and wr4 store at
least 3,840,000 + 8,388,608 bytes, all of which count in wr.  busrate c then
reads card ROM at $E0C100-$E0C103, 40,000 rounds of four, 320,000 bytes more
of io_rd: card ROM is I/O space.  Each class's count must reach its probe's,
and io_wr, which the rest of the run makes few of, must stay under 1.5 times
its probe's: a class that swallowed another's accesses would not.  The window
must start after the paste, once the command is typed in, and end by the
dump, and the dump must say the speed MAME ran at.
"""
import json
import sys

NEED = {"io_rd": 2240000, "io_wr": 960000, "slow_rd": 1920000,
        "slow_wr": 960000, "shadow_wr": 960000, "wr": 12228608}


def check(d):
    c = d.get("bus_counts")
    if not isinstance(c, dict):
        return "no bus_counts in the dump"
    short = [k for k, v in NEED.items() if c.get(k, 0) < v]
    if short:
        return "short: " + ", ".join("%s=%d" % (k, c.get(k, 0)) for k in short)
    if c["io_wr"] > 1.5 * NEED["io_wr"]:
        return "io_wr=%d, far past its probe's" % c["io_wr"]
    w = [d.get(k) for k in ("paste_frame", "bus_count_from", "bus_count_to",
                            "frame")]
    if None in w or not w[0] < w[1] < w[2] <= w[3]:
        return "window paste/from/to/frame = %s" % w
    if "bus_a2cfg" not in d:
        return "no bus_a2cfg"
    return None


def main(argv):
    if argv[1:] == ["--self-test"]:
        ok = {"bus_counts": dict((k, v + 10) for k, v in NEED.items()),
              "paste_frame": 3600, "bus_count_from": 3660,
              "bus_count_to": 5000, "frame": 5010, "bus_a2cfg": 1}
        assert check(ok) is None, check(ok)
        assert check({})
        bad = json.loads(json.dumps(ok)); bad["bus_counts"]["slow_wr"] = 5
        assert check(bad)
        bad = json.loads(json.dumps(ok)); bad["bus_counts"]["io_wr"] = 9000000
        assert check(bad)
        bad = json.loads(json.dumps(ok)); del bad["bus_counts"]["wr"]
        assert check(bad)
        bad = json.loads(json.dumps(ok)); bad["bus_count_from"] = 3600
        assert check(bad)
        bad = json.loads(json.dumps(ok)); del bad["bus_count_to"]
        assert check(bad)
        bad = json.loads(json.dumps(ok)); del bad["bus_a2cfg"]
        assert check(bad)
        print("buscount_check: self-test: ok")
        return 0
    d = json.load(open(argv[1]))
    why = check(d)
    print("buscount: %s -- %s" % ("FAIL" if why else "PASS",
                                  why or json.dumps(d.get("bus_counts"))))
    return 1 if why else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
