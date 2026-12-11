#!/usr/bin/env python3
"""a2fcon_check -- the A2FPGA card shows the console.

Reads the card's picture, card.png, which the plugin saves beside dump.json
when the manifest asks for card_screen_min.  -snapview native makes it the
card's own screen and -snapsize 1280x720 its size; everything here is in
proportions of the picture.  The grid is the test's console_cols (80 when the
manifest names none) by 45.

  (a) The prompt's row -- the lowest whose first cell (1/cols of the width by
      1/45 of the height) holds a glyph on a background, at least two colors
      with the lesser over 10% of the cell -- exists.  With the card showing
      the IIgs's own video, column 0 is border, one color, on every row.
  (f) Under 5% of the pixels are palette entry 1's red, (204,0,0): a red
      clear written to a console that is not on screen stayed off the card.
  (c) 256 colors: the test prints `38;5;196' text and a `48;5;21'
      background; the picture holds at least 40 pixels of (255,0,0) and 150
      of (0,0,255).  Folded to sixteen colors, 21 would be background 4,
      (0,0,238).
  (d) The card's cursor: the cell after the prompt `fgx# ', column 5 of the
      prompt's row, is at least 70% lit -- a steady block swaps a blank cell's
      colors.  Without it the cell is background.
  (e) The prompt's four cells, `fgx#', are the font the test leaves active
      (FACES; otherwise the card's default, default.fnt in 8x8 cells and
      spleen.fnt in 8x16): each glyph pixel, sampled at its center and lit
      when brighter than half the foreground, matches the font's bitmap (bit
      7 leftmost, tools/gen_fnt.py) in all but 6 of every 64.  An 8-row font
      in 16-row cells shows each row twice, so its samples fall on the same
      proportions.  The card's own IIgs character set fails it.
  (g) The row above the prompt reads the test's last echo (FACES; otherwise
      A2FDONE), glyph by glyph as in (e): the rows a write scrolled are drawn,
      and on the rows the card's scroll origin shows.
  (h) A test in DEC_ROW prints `lqkxj' in the line-drawing set (ESC ( 0) as
      its last output before the echo, so three rows above the prompt: in a
      16-row font those are the font's own glyphs, after its 95 ASCII ones.

Exit 0 = pass, 1 = fail, 2 = inconclusive.
"""
import collections
import json
import pathlib
import sys

from PIL import Image

COLS, ROWS = 80, 45
RED1 = (204, 0, 0)
RED196 = (255, 0, 0)
BLUE21 = (0, 0, 255)
ROOT = pathlib.Path(__file__).resolve().parents[2]
FNT_GLYPHS = 48                           # the .FNT header's length
MISMATCH_LIMIT = 6                        # of every 64 samples
DEC_ROW = ("a2fconfont", "a2fconfontdef")
# A test that loads a font: the face it leaves active and its last echo.
FACES = {
    "a2fconhand": ("bold.fnt", "HANDDONE"),
    "a2fconfont": ("spleen.fnt", "FONTDONE"),
    "a2fconfontdef": ("spleen.fnt", "FONTDONE"),
}


def test_name(path):
    """The scratch directory is fgx_test_<name>."""
    return pathlib.Path(path).parent.name.removeprefix("fgx_test_")


def face_of(path, cols):
    """The font file the card shows and the test's last echo."""
    default = "spleen.fnt" if cols == 160 else "default.fnt"
    return FACES.get(test_name(path), (default, "A2FDONE"))


def load_font(face):
    return (ROOT / "disk_src/lib/fonts" / face).read_bytes()


def console_cols(path):
    """The test's console_cols."""
    m = ROOT / "tools/mame_test/tests" / f"{test_name(path)}.json"
    try:
        return int(json.loads(m.read_text()).get("console_cols", 80))
    except (OSError, ValueError):
        return 80


def glyph(fnt, ch):
    """A glyph's rows: the header's cell height (byte 6) of them."""
    n = fnt[6]
    off = FNT_GLYPHS + (ord(ch) - 0x20) * n
    return fnt[off:off + n]


def limit(rows):
    return MISMATCH_LIMIT * len(rows) // 8


def glyph_errors(im, col, row, rows):
    w, h = im.size
    x0, y0 = w * col / COLS, h * row / ROWS
    cw, ch = w / COLS, h / ROWS
    n = len(rows)
    px = im.load()
    bad = 0
    for r in range(n):
        for c in range(8):
            x = int(x0 + (c + 0.5) * cw / 8)
            y = int(y0 + (r + 0.5) * ch / n)
            lit = sum(px[x, y]) / 3 > 110
            want = bool(rows[r] & (0x80 >> c))
            bad += lit != want
    return bad


def cell(im, col, row):
    w, h = im.size
    x0, x1 = w * col // COLS, w * (col + 1) // COLS
    y0, y1 = h * row // ROWS, h * (row + 1) // ROWS
    px = im.load()
    return [px[x, y] for y in range(y0, y1) for x in range(x0, x1)]


def main(path):
    global COLS
    COLS = console_cols(path)
    png = pathlib.Path(path).with_name("card.png")
    if not png.exists():
        print("a2fcon: INCONCLUSIVE: no card.png beside the dump")
        return 2
    im = Image.open(png).convert("RGB")
    def glyph_at(row):
        pix = cell(im, 0, row)
        counts = collections.Counter(pix).most_common()
        lesser = len(pix) - counts[0][1]
        return len(counts) >= 2 and lesser * 10 >= len(pix), lesser, len(pix)

    prompt = next((r for r in range(ROWS - 1, -1, -1) if glyph_at(r)[0]), None)
    _, lesser, npix = glyph_at(prompt if prompt is not None else ROWS - 1)
    w, h = im.size
    flat = getattr(im, "get_flattened_data", im.getdata)()
    hist = collections.Counter(flat)
    red = hist[RED1] / (w * h)
    fails = []
    if prompt is None:
        fails.append("(a) no row has a glyph in column 0: the card is not "
                     "showing the console")
        prompt = ROWS - 1
    if red >= 0.05:
        fails.append(f"(f) {red:.0%} of the picture is the background "
                     f"console's red")
    if hist[RED196] < 40 or hist[BLUE21] < 150:
        fails.append(f"(c) {hist[RED196]} pixels of color 196 and "
                     f"{hist[BLUE21]} of color 21: not 256 colors")
    curs = cell(im, 5, prompt)
    lit = sum(1 for p in curs if sum(p) / 3 > 110)
    if lit * 10 < len(curs) * 7:
        fails.append(f"(d) {lit} of {len(curs)} pixels of the cell after the "
                     f"prompt are lit: no block cursor")
    face, done = face_of(path, COLS)
    fnt = load_font(face)
    n = fnt[6] * 8
    errs = [glyph_errors(im, i, prompt, glyph(fnt, ch))
            for i, ch in enumerate("fgx#")]
    if max(errs) > limit(glyph(fnt, "f")):
        fails.append(f"(e) the prompt's glyphs differ from {face} in "
                     f"{errs} of {n} pixels each")
    derrs = [glyph_errors(im, i, prompt - 1, glyph(fnt, ch))
             for i, ch in enumerate(done)]
    if max(derrs) > limit(glyph(fnt, "f")):
        fails.append(f"(g) the row above the prompt is not {done}: its "
                     f"glyphs differ in {derrs} of {n} pixels each")
    if test_name(path) in DEC_ROW:
        n16 = fnt[6]
        dec = [fnt[FNT_GLYPHS + (95 + ord(ch) - 0x60) * n16:][:n16]
               for ch in "lqkxj"]
        herrs = [glyph_errors(im, i, prompt - 3, g) for i, g in enumerate(dec)]
        if max(herrs) > limit(dec[0]):
            fails.append(f"(h) the line-drawing row differs from {face}'s in "
                         f"{herrs} of {n} pixels each")
    if fails:
        print("a2fcon: FAIL " + "; ".join(fails))
        return 1
    print(f"a2fcon: PASS ({COLS} columns, the prompt on row {prompt}, "
          f"{lesser} of {npix} pixels of its first cell glyph, {red:.1%} red, "
          f"{face} off by {errs}; picture {w}x{h})")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1]))
