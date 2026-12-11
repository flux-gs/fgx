#!/usr/bin/env python3
"""a2fconwide_check -- the console at 160 columns on the A2FPGA card.

The test loads a2fcon, which takes the card's 160x45 mode in 8x16 cells, and
prints tagged lines on the first console:
  W1  TBC 3, HTS at column 130, then a tab from column 3: TAB130 at 130;
  W2  CSI 300 G: the cursor goes to the last column, Z at 159;
  W3  ABCDEF from column 154; auto-wrap at 160 puts GHIJ at column 0 of the
      next row;
  W4  E from column 99 through 138, then an erase-in-line from column 120:
      E at 99-119 and nothing from 120;
and writes V2END at column 149 of the third console, /dev/ttyv2, after the
load.  The second console, /dev/ttyv1, enters the alternate screen before
the load and leaves it after: its saved screen is in rows of 80, so it comes
back blank, with no `login' left in its ring.  It reads both consoles' CharBufs at 160 bytes a row, and VT_BUF_ROWS
(50: the 8,000-byte arrays in rows of 160) and VT_TOP_ROW from the far bank.
On the card's picture, W1's TAB130 is the card's default font's glyphs
(Spleen, 8x16) at column 130 of its screen row, as a2fcon_check reads the
prompt's.

Exit 0 = pass, 1 = fail, 2 = inconclusive.
"""
import json
import pathlib
import sys

from PIL import Image

import a2fcon_check

COLS, BUF_ROWS = 160, 50
WANT = {
    "W1:": {"TAB130": 130},
    "W2:": {"Z": 159},
    "W3:": {"ABCDEF": 154},
}


def rows_of(hexstr):
    cb = bytes.fromhex(hexstr)
    return ["".join(chr(b & 0x7F) if 32 <= (b & 0x7F) < 127 else " "
                    for b in cb[r * COLS:(r + 1) * COLS])
            for r in range(len(cb) // COLS)]


def word(mem, name):
    h = mem.get(name, {}).get("hex")
    return int.from_bytes(bytes.fromhex(h)[:2], "little") if h else None


def main(path):
    mem = json.loads(pathlib.Path(path).read_text()).get("memory", {})
    c0 = mem.get("vc0char", {}).get("hex")
    c2 = mem.get("vc2char", {}).get("hex")
    c1 = mem.get("vc1char", {}).get("hex")
    bufrows, top = word(mem, "bufrows"), word(mem, "toprow")
    if not c0 or not c1 or not c2 or bufrows is None or top is None:
        print("a2fconwide: INCONCLUSIVE: a memory region is missing")
        return 2
    rows = rows_of(c0)
    fails = []
    if bufrows != BUF_ROWS:
        fails.append(f"VT_BUF_ROWS is {bufrows}, want {BUF_ROWS}")
    at = {}
    for tag, marks in WANT.items():
        r = next((i for i, s in enumerate(rows) if s.startswith(tag)), None)
        if r is None:
            fails.append(f"{tag} not found")
            continue
        at[tag] = r
        for text, col in marks.items():
            got = rows[r].find(text, len(tag))
            if got != col:
                fails.append(f"{tag} {text} at column {got}, want {col}")
    if "W3:" in at:
        nxt = rows[(at["W3:"] + 1) % len(rows)]
        if not nxt.startswith("GHIJ"):
            fails.append(f"the row after W3 is {nxt[:8]!r}, want GHIJ: no "
                         f"wrap at column 160")
    r4 = next((s for s in rows if s.startswith("W4:")), None)
    if r4 is None:
        fails.append("W4: not found")
    elif r4[99:120] != "E" * 21 or r4[120:].strip():
        fails.append(f"W4: E at {r4.find('E')}-{r4.rfind('E')}, want 99-119 "
                     f"and blank from 120")
    if any("login" in s for s in rows_of(c1)):
        fails.append("ttyv1 shows `login' after leaving the alternate screen: "
                     "its 80-column save was restored into rows of 160")
    v2 = next((s for s in rows_of(c2) if "V2END" in s), None)
    if v2 is None or v2.find("V2END") != 149:
        fails.append(f"ttyv2: V2END at {v2.find('V2END') if v2 else None}, "
                     f"want 149")
    png = pathlib.Path(path).with_name("card.png")
    if not png.exists():
        fails.append("no card.png beside the dump")
    elif "W1:" in at:
        im = Image.open(png).convert("RGB")
        a2fcon_check.COLS = COLS
        fnt = a2fcon_check.load_font(a2fcon_check.face_of(path, COLS)[0])
        srow = (at["W1:"] - top) % bufrows
        errs = [a2fcon_check.glyph_errors(im, 130 + i, srow,
                                          a2fcon_check.glyph(fnt, ch))
                for i, ch in enumerate("TAB130")]
        if max(errs) > a2fcon_check.limit(a2fcon_check.glyph(fnt, "T")):
            fails.append(f"the card's row {srow} at column 130 is not "
                         f"TAB130: its glyphs differ in {errs} of "
                         f"{fnt[6] * 8} pixels "
                         f"(picture {im.size[0]}x{im.size[1]})")
    if fails:
        print("a2fconwide: FAIL " + "; ".join(fails))
        return 1
    print("a2fconwide: PASS (160 columns: HTS 130, CSI 300 G, wrap at 160, "
          "EL from 120, ttyv2 at 149, ttyv1's alternate screen blank; "
          "VT_BUF_ROWS 50; TAB130 on the card)")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1] if len(sys.argv) > 1 else "dump.json"))
