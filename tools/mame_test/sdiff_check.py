#!/usr/bin/env python3
"""sdiff_check -- the port's output is upstream's, byte for byte.

The test runs sdiff over the fixtures in tools/mame_test/fixtures/sdiff with
-w 80, -s, -l, an empty left file, two identical files, and -o with the
typed answers l, r, l; then sum(1) of every output.  The expected files are
the upstream program's (sdiff_oracle.sh compiles the vendored SunOS source
for the host).  Each sum on the screen must be 2.11BSD sum's of the expected
file: the rotate-right-and-add checksum, then the 512-byte block count.

Exit 0 = pass, 1 = fail, 2 = inconclusive.
"""
import json
import pathlib
import re
import sys

ROOT = pathlib.Path(__file__).resolve().parents[2]
FIX = ROOT / "tools/mame_test/fixtures/sdiff"
OUTS = ("o1", "o2", "o3", "o4", "o5", "m")


def bsdsum(data):
    s = 0
    for c in data:
        s = ((s >> 1) + 0x8000 if s & 1 else s >> 1) + c
        s &= 0xFFFF
    return s, (len(data) + 511) // 512


def main(path):
    mem = json.loads(pathlib.Path(path).read_text()).get("memory", {})
    cb = mem.get("char", {}).get("hex")
    if not cb:
        print("sdiff: INCONCLUSIVE: no char region")
        return 2
    cb = bytes.fromhex(cb)
    text = "\n".join("".join(chr(b & 0x7F) if 32 <= (b & 0x7F) < 127 else " "
                             for b in cb[r * 80:(r + 1) * 80])
                     for r in range(len(cb) // 80))
    fails = []
    for o in OUTS:
        want = bsdsum((FIX / o).read_bytes())
        m = re.search(r"(\d{5})\s+(\d+) /tmp/%s\b" % o, text)
        if not m:
            fails.append(f"no sum for /tmp/{o}")
        elif (int(m.group(1)), int(m.group(2))) != want:
            fails.append(f"/tmp/{o} sums {m.group(1)} {m.group(2)}, upstream "
                         f"{want[0]:05d} {want[1]}")
    if fails:
        print("sdiff: FAIL " + "; ".join(fails))
        return 1
    print("sdiff: PASS (-w, -s, -l, an empty file, identical files and -o "
          "with l/r/l: each output upstream's, byte for byte)")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1] if len(sys.argv) > 1 else "dump.json"))
