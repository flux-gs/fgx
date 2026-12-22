#!/usr/bin/env python3
"""fractalhelp_check -- fractal -t's help box, drawn in the line-drawing set.

The test runs `fractal -t' and types a bare `h' once the picture is up.  The
help box is centered over the picture: its title row reads `fractal -t: keys',
and the cell left of the title's first character's row above is the box's
corner, an `l' marked as a line-drawing glyph (AttrBuf bit 7) -- the VT100's
upper-left corner, not the letter.

Exit 0 = pass, 1 = fail, 2 = inconclusive.
"""
import json
import pathlib
import sys

COLS = 160


def main(path):
    mem = json.loads(pathlib.Path(path).read_text()).get("memory", {})
    if any(not mem.get(k, {}).get("hex") for k in ("char", "attr", "toprow",
                                                   "bufrows")):
        print("fractalhelp: INCONCLUSIVE: a memory region is missing")
        return 2
    char = bytes.fromhex(mem["char"]["hex"])
    attr = bytes.fromhex(mem["attr"]["hex"])
    word = lambda k: int.from_bytes(bytes.fromhex(mem[k]["hex"])[:2], "little")
    nbuf = word("bufrows")
    rows = ["".join(chr(b & 0x7F) if 32 <= (b & 0x7F) < 127 else " "
                    for b in char[r * COLS:(r + 1) * COLS]) for r in range(nbuf)]
    r = next((i for i, s in enumerate(rows) if "fractal -t: keys" in s), None)
    if r is None:
        print("fractalhelp: FAIL no help box title on screen")
        return 1
    x = rows[r].find("fractal -t: keys") - 3      # the box's left edge
    above = (r - 1) % nbuf
    o = above * COLS + x
    if chr(char[o] & 0x7F) != "l" or not attr[o] & 0x80:
        print(f"fractalhelp: FAIL the corner at row {above} column {x} is "
              f"{chr(char[o] & 0x7F)!r} with attribute {attr[o]:#04x}, want "
              f"a line-drawing `l'")
        return 1
    print(f"fractalhelp: PASS (help box at column {x}, its corner a "
          f"line-drawing glyph)")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1] if len(sys.argv) > 1 else "dump.json"))
