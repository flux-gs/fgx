#!/usr/bin/env python3
"""sdiffwide_check -- sdiff on a 160-column terminal: its width, its colors.

With no -w and a terminal on standard output, sdiff takes the terminal's
width: 160 on the A2FPGA card, so a half line is (160 - 6 + 1) / 2 = 77
columns, the gutter's mark at column 79 and the right side from column 82.
The marks are colored: `|' yellow (3), `<' red (1), `>' green (2), bold.

Exit 0 = pass, 1 = fail, 2 = inconclusive.
"""
import json
import pathlib
import sys

COLS, HLEN = 160, 77
WANT = {"two": ("|", 3, "2"), "nine": ("<", 1, ""), "": (">", 2, "inserted")}


def main(path):
    mem = json.loads(pathlib.Path(path).read_text()).get("memory", {})
    need = ("char", "fg", "attr")
    if any(not mem.get(k, {}).get("hex") for k in need):
        print("sdiffwide: INCONCLUSIVE: a memory region is missing")
        return 2
    char, fg, attr = (bytes.fromhex(mem[k]["hex"]) for k in need)
    rows = ["".join(chr(b & 0x7F) if 32 <= (b & 0x7F) < 127 else " "
                    for b in char[r * COLS:(r + 1) * COLS])
            for r in range(len(char) // COLS)]
    fails = []
    for left, (mark, color, right) in WANT.items():
        r = next((i for i, s in enumerate(rows)
                  if s[:HLEN].rstrip() == left and s[HLEN + 2] == mark), None)
        if r is None:
            fails.append(f"no row with {left!r} and {mark!r} at column "
                         f"{HLEN + 2}")
            continue
        o = r * COLS + HLEN + 2
        if fg[o] != color or not attr[o] & 0x10:
            fails.append(f"{mark!r} is color {fg[o]} attribute {attr[o]:#04x}"
                         f", want {color} bold")
        if rows[r][HLEN + 5:].rstrip() != right:
            fails.append(f"the right of {mark!r} is "
                         f"{rows[r][HLEN + 5:].rstrip()!r}, want {right!r}")
    if fails:
        print("sdiffwide: FAIL " + "; ".join(fails))
        return 1
    print("sdiffwide: PASS (160 columns: marks at 79 in yellow, red and "
          "green, the right side from 82)")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1] if len(sys.argv) > 1 else "dump.json"))
