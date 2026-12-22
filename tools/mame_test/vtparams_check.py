#!/usr/bin/env python3
"""vtparams_check -- a CSI parameter above 255 is the number it says.

The test prints tagged lines on the first console (80 columns), each with a
parameter past 255 that an 8-bit mask would turn into another one:
  P0  a reference line in the default attributes;
  P1  CSI 300 G: the cursor goes to the last column, Z at 79 (masked: 44);
  P2  CSI 259 g: not TBC 3, so the default stops stay, X at 8 (masked: 3,
      every stop cleared, X at 79);
  P3  CSI 300 m: no SGR has that number, P3: in P0's attributes (masked: 44,
      a blue background);
  P4  CSI 38;5;300 m: no palette entry has that index, P4: in P0's
      attributes (masked: 44);
  P5  CSI 38;2;255;0;0 m A, then CSI 38;2;300;0;0 m B: a component past 255
      is 255, B in A's color (masked: 44, a dark red);
  P6  a scroll region of rows 2-3 written with SUA/SUB and then CSI 256 S, and
      written with SDA/SDB from column 10 and then CSI 256 T: each clears the
      region, so none of the four is left (masked: 0, no scroll).  The
      commands spell them with octal escapes, so their echoes do not.
It reads the console's CharBuf, AttrBuf, FgBuf and BgBuf.

Exit 0 = pass, 1 = fail, 2 = inconclusive.
"""
import json
import pathlib
import sys

COLS = 80


def main(path):
    mem = json.loads(pathlib.Path(path).read_text()).get("memory", {})
    arr = {}
    for k in ("char", "attr", "fg", "bg"):
        h = mem.get(k, {}).get("hex")
        if not h:
            print(f"vtparams: INCONCLUSIVE: no {k} region")
            return 2
        arr[k] = bytes.fromhex(h)
    nrows = len(arr["char"]) // COLS
    rows = ["".join(chr(b & 0x7F) if 32 <= (b & 0x7F) < 127 else " "
                    for b in arr["char"][r * COLS:(r + 1) * COLS])
            for r in range(nrows)]

    def row(tag):
        return next((i for i, s in enumerate(rows) if s.startswith(tag)), None)

    def look(r, c):
        o = r * COLS + c
        return tuple(arr[k][o] for k in ("attr", "fg", "bg"))

    fails = []
    tags = {t: row(t) for t in ("P0:", "P1:", "P2:", "P3:", "P4:", "P5:")}
    for t, r in tags.items():
        if r is None:
            fails.append(f"{t} not found")
    if tags["P1:"] is not None and rows[tags["P1:"]].find("Z", 3) != 79:
        fails.append(f"P1: Z at {rows[tags['P1:']].find('Z', 3)}, want 79")
    if tags["P2:"] is not None and rows[tags["P2:"]].find("X", 3) != 8:
        fails.append(f"P2: X at {rows[tags['P2:']].find('X', 3)}, want 8")
    if tags["P0:"] is not None:
        ref = look(tags["P0:"], 0)
        for t in ("P3:", "P4:"):
            if tags[t] is not None and look(tags[t], 0) != ref:
                fails.append(f"{t} attr/fg/bg {look(tags[t], 0)}, want P0's "
                             f"{ref}")
    if tags["P5:"] is not None:
        a, b = look(tags["P5:"], 3), look(tags["P5:"], 4)
        if a != b:
            fails.append(f"P5: B is {b}, want A's {a}")
    left = [w for w in ("SUA", "SUB", "SDA", "SDB")
            if any(w in s for s in rows)]
    if left:
        fails.append(f"P6: {left} left in the scroll region")
    if fails:
        print("vtparams: FAIL " + "; ".join(fails))
        return 1
    print("vtparams: PASS (CHA 300, TBC 259, SGR 300, 38;5;300, 38;2;300, "
          "SU 256 and SD 256 each read as the number written)")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1] if len(sys.argv) > 1 else "dump.json"))
