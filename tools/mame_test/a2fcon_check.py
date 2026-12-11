#!/usr/bin/env python3
"""a2fcon_check -- the A2FPGA card shows the console.

Reads the card's picture, card.png, which the plugin saves beside dump.json
when the manifest asks for card_screen_min.  -snapview native makes it the
card's own screen; MAME scales it to its snapshot size, so everything here is
in proportions of the picture, not 1280x720 pixels.

  (a) The prompt's first cell -- the bottom row's first 1/80 of the width by
      1/45 of the height -- holds a glyph on a background: at least two
      colours, the lesser over 10% of the cell.  With the card showing the
      IIgs's own video, that corner is border, one colour.
  (f) Under 5% of the pixels are palette entry 1's red, (204,0,0): a red
      clear written to a console that is not on screen stayed off the card.

Exit 0 = pass, 1 = fail, 2 = inconclusive.
"""
import collections
import pathlib
import sys

from PIL import Image

COLS, ROWS = 80, 45
RED1 = (204, 0, 0)


def cell(im, col, row):
    w, h = im.size
    x0, x1 = w * col // COLS, w * (col + 1) // COLS
    y0, y1 = h * row // ROWS, h * (row + 1) // ROWS
    px = im.load()
    return [px[x, y] for y in range(y0, y1) for x in range(x0, x1)]


def main(path):
    png = pathlib.Path(path).with_name("card.png")
    if not png.exists():
        print("a2fcon: INCONCLUSIVE: no card.png beside the dump")
        return 2
    im = Image.open(png).convert("RGB")
    pix = cell(im, 0, ROWS - 1)
    counts = collections.Counter(pix).most_common()
    lesser = len(pix) - counts[0][1]
    w, h = im.size
    flat = getattr(im, "get_flattened_data", im.getdata)()
    red = sum(1 for p in flat if p == RED1) / (w * h)
    fails = []
    if len(counts) < 2 or lesser * 10 < len(pix):
        fails.append(f"(a) the prompt's cell is {len(counts)} colour(s), "
                     f"{lesser} of {len(pix)} pixels off the main one: no glyph")
    if red >= 0.05:
        fails.append(f"(f) {red:.0%} of the picture is the background "
                     f"console's red")
    if fails:
        print("a2fcon: FAIL " + "; ".join(fails))
        return 1
    print(f"a2fcon: PASS ({lesser} of {len(pix)} pixels of the prompt's cell "
          f"are glyph, {red:.1%} red; picture {w}x{h})")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1]))
