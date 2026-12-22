#!/usr/bin/env python3
"""tabstops_check -- tab stops set, cleared and followed.

The test prints four tagged lines on the first console (80 columns):
  T1  default stops every eight columns: B at 8, C at 16;
  T2  HTS at column 20 adds a stop: X 8, Y 16, Z 20;
  T3  TBC 0 at column 16 removes that one: X 8, Y 20;
  T4  TBC 3 clears every stop, then HTS at column 5: Q at 5, and the next
      tab, with no stop left, reaches the last column: R at 79.
It also reads VT_BUF_ROWS after the stops are set: the tab-stop map sits
just below the console's scalars, and a map write past its end lands there.

Exit 0 = pass, 1 = fail, 2 = inconclusive.
"""
import json
import pathlib
import sys

COLS, BUF_ROWS = 80, 100
WANT = {
    "T1:": {"B": 8, "C": 16},
    "T2:": {"X": 8, "Y": 16, "Z": 20},
    "T3:": {"X": 8, "Y": 20},
    "T4:": {"Q": 5, "R": 79},
}


def main(path):
    mem = json.loads(pathlib.Path(path).read_text()).get("memory", {})
    cb = mem.get("vc0char", {}).get("hex")
    br = mem.get("bufrows", {}).get("hex")
    if not cb or not br:
        print("tabstops: INCONCLUSIVE: no vc0char or bufrows region")
        return 2
    cb = bytes.fromhex(cb)
    rows = ["".join(chr(b & 0x7F) if 32 <= (b & 0x7F) < 127 else " "
                    for b in cb[r * COLS:(r + 1) * COLS])
            for r in range(BUF_ROWS)]
    fails = []
    for tag, marks in WANT.items():
        line = next((r for r in rows if r.startswith(tag)), None)
        if line is None:
            fails.append(f"{tag} not found")
            continue
        for ch, col in marks.items():
            got = line.find(ch, len(tag))
            if got != col:
                fails.append(f"{tag} {ch} at column {got}, want {col}")
    bufrows = int.from_bytes(bytes.fromhex(br)[:2], "little")
    if bufrows != BUF_ROWS:
        fails.append(f"VT_BUF_ROWS is {bufrows}, want {BUF_ROWS}: a tab-stop "
                     f"write left the map")
    if fails:
        print("tabstops: FAIL " + "; ".join(fails))
        return 1
    print("tabstops: PASS (stops every 8, HTS, TBC 0, TBC 3 and the last "
          "column; VT_BUF_ROWS intact)")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1] if len(sys.argv) > 1 else "dump.json"))
