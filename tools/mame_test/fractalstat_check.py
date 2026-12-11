#!/usr/bin/env python3
"""fractalstat_check -- the explorer's status line never scrolls the screen.

The test leaves `fractal -t' running on the SHR console, 80 columns, in the
alternate screen, where VT_TOP_ROW stays 0 unless something scrolled.  The
status line is the last row: it reads `mandel', it stops short of the last
column (a character there would leave the cursor waiting to wrap), and the
row above it is picture, not status text pushed up by a scroll.

Exit 0 = pass, 1 = fail, 2 = inconclusive.
"""
import json
import pathlib
import sys

COLS = 80


def main(path):
    mem = json.loads(pathlib.Path(path).read_text()).get("memory", {})
    if any(not mem.get(k, {}).get("hex") for k in ("char", "toprow", "visrows")):
        print("fractalstat: INCONCLUSIVE: a memory region is missing")
        return 2
    char = bytes.fromhex(mem["char"]["hex"])
    word = lambda k: int.from_bytes(bytes.fromhex(mem[k]["hex"])[:2], "little")
    top, vis = word("toprow"), word("visrows")
    rows = ["".join(chr(b & 0x7F) if 32 <= (b & 0x7F) < 127 else " "
                    for b in char[r * COLS:(r + 1) * COLS]) for r in range(vis + 2)]
    fails = []
    if top != 0:
        fails.append(f"VT_TOP_ROW is {top}: the screen scrolled")
    last = rows[vis - 1]
    if "mandel" not in last:
        fails.append(f"the last row is {last.rstrip()[:40]!r}, not the status")
    elif last[COLS - 1] != " ":
        fails.append("the status line reaches the last column")
    if "mandel" in rows[vis - 2] or "mandel" in rows[vis]:
        fails.append("status text on a row other than the last")
    if fails:
        print("fractalstat: FAIL " + "; ".join(fails))
        return 1
    print("fractalstat: PASS (the status line on the last row, inside 80 "
          "columns, nothing scrolled)")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1] if len(sys.argv) > 1 else "dump.json"))
