#!/usr/bin/env python3
"""conildl: the console's insert line and delete line (VT102 IL, DL).

The test clears the screen, prints L0..L9 on rows 0-9, then at row 3 inserts
two lines (CSI 2 L) and writes X, and at row 8 deletes one (CSI 1 M) and
writes Y, with the cursor saved on row 9 before and
restored after, where it writes Z.  VT102 moves the rows from the cursor to the scroll region's bottom:
the expected rows are below.  Then the pixels must show what the CharBuf
holds (conpaint_check), so a region scroll that moved cells but not pixels,
or the reverse, fails too.

Regions: vc0char (030000, 8000, conbank), toprow, rowmap (031F40, 100,
conbank), shr (012000, 32000), all at the same frame.
"""
import json
import sys

import conpaint_check

COLS = 80
WANT = ["L0", "L1", "L2", "X", "", "L3", "L4", "L5", "Y7", "Z8", "L9"]


def main(path):
    with open(path) as f:
        mem = json.load(f).get("memory") or {}
    raw = lambda n: bytes.fromhex(mem[n]["hex"]) if mem.get(n, {}).get("hex") else None
    char, top, rowmap = raw("vc0char"), raw("toprow"), raw("rowmap")
    if not char or not top or not rowmap:
        print("conildl: INCONCLUSIVE: a memory region is missing")
        return 2
    top = top[0] | (top[1] << 8)
    bad = []
    for r, want in enumerate(WANT):
        o = rowmap[(top + r) % 100] * COLS
        got = bytes(b & 0x7F for b in char[o:o + COLS]).decode("ascii", "replace").rstrip()
        if got != want:
            bad.append((r, got, want))
    if bad:
        for r, got, want in bad:
            print("conildl: FAIL row %d is %r, want %r" % (r, got, want))
        return 1
    print("conildl: rows 0-10 are as VT102 IL and DL leave them")
    return conpaint_check.main(path)


if __name__ == "__main__":
    sys.exit(main(sys.argv[1]))
