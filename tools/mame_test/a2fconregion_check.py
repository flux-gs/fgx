#!/usr/bin/env python3
"""a2fconregion_check -- a scroll region on the A2FPGA card shows its cells.

The test sets a scroll region of rows 2-44 at 160x45, prints 120 lines of a
man page into it, moves the region down twice with reverse index, resets the
region and echoes REGDONE.  Where the card has the row map (feature bit 14)
a region scroll turns map entries instead of drawing rows again, so a wrong
turn shows rows out of place or stale.

Every plain cell of screen rows 0-43 (AttrBuf 0; the man page's bold and
underlined letters are drawn otherwise), read through VT_TOP_ROW from the
console's CharBuf, must be the card's default font's glyph for that character
(a space blank) in the card's picture, within a2fcon_check's per-glyph
tolerance.
Row 44 holds the prompt and the cursor and is not compared.

Exit 0 = pass, 1 = fail, 2 = inconclusive.
"""
import json
import pathlib
import sys

from PIL import Image

import a2fcon_check

COLS, ROWS = 160, 45


def main(path):
    d = json.loads(pathlib.Path(path).read_text())
    mem = d.get("memory", {})
    if any(not mem.get(k, {}).get("hex") for k in ("char", "attr", "toprow", "bufrows")):
        print("a2fconregion: INCONCLUSIVE: a memory region is missing")
        return 2
    png = pathlib.Path(path).parent / "card.png"
    if not png.exists():
        print("a2fconregion: INCONCLUSIVE: no card.png")
        return 2
    char = bytes.fromhex(mem["char"]["hex"])
    attr = bytes.fromhex(mem["attr"]["hex"])
    word = lambda k: int.from_bytes(bytes.fromhex(mem[k]["hex"])[:2], "little")
    top, nbuf = word("toprow"), word("bufrows")
    rowmap = bytes.fromhex(mem.get("rowmap", {}).get("hex", ""))
    a2fcon_check.COLS, a2fcon_check.ROWS = COLS, ROWS
    fnt = a2fcon_check.load_font("spleen.fnt")
    im = Image.open(png).convert("RGB")
    bad, lit_rows, checked = [], 0, 0
    for r in range(ROWS - 1):
        ring = (top + r) % nbuf
        o = (rowmap[ring] if rowmap else ring) * COLS
        text = "".join(chr(b & 0x7F) if 32 <= (b & 0x7F) < 127 else " "
                       for b in char[o:o + COLS])
        lit_rows += bool(text.strip())
        for c, ch in enumerate(text):
            if attr[o + c]:
                continue
            checked += 1
            rows = a2fcon_check.glyph(fnt, ch)
            if a2fcon_check.glyph_errors(im, c, r, rows) > a2fcon_check.limit(rows):
                bad.append((r, c, ch))
    if lit_rows < 30:
        print(f"a2fconregion: FAIL only {lit_rows} rows hold text: the region was not filled")
        return 1
    if bad:
        rows_bad = sorted({r for r, _, _ in bad})
        print(f"a2fconregion: FAIL {len(bad)} cells differ from the CharBuf, rows {rows_bad[:12]}; first {bad[:5]}")
        return 1
    print(f"a2fconregion: PASS ({lit_rows} rows of text, {checked} plain cells of rows 0-43 as the CharBuf has them)")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1] if len(sys.argv) > 1 else "dump.json"))
