#!/usr/bin/env python3
"""a2fconvideo_check -- the A2FPGA card shows the IIgs's own video.

While a program holds the SHR, or the Desk Manager's menu is open, the card
passes the IIgs's picture through: a 4:3 window in its 16:9 output, with a
border either side.  card.png is the card's own screen (-snapview native),
scaled to the snapshot size, so the left 15% of the picture is border, one
color; with the console on the card, its text reaches into that strip.
Under 1% of the strip may differ from its main color (scaling at the edge).

Exit 0 = pass, 1 = fail, 2 = inconclusive.
"""
import collections
import pathlib
import sys

from PIL import Image


def main(path):
    png = pathlib.Path(path).with_name("card.png")
    if not png.exists():
        print("a2fconvideo: INCONCLUSIVE: no card.png beside the dump")
        return 2
    im = Image.open(png).convert("RGB")
    w, h = im.size
    px = im.load()
    strip = [px[x, y] for y in range(h) for x in range(w * 15 // 100)]
    main_n = collections.Counter(strip).most_common(1)[0][1]
    off = len(strip) - main_n
    if off * 100 >= len(strip):
        print(f"a2fconvideo: FAIL: {off} of {len(strip)} pixels of the left "
              f"strip are not border: the card still shows the console")
        return 1
    # A run that closes the Desk Manager's menu under a claim (a2fconcdaclaim)
    # must not end on the menu: its panel, the ROM's text page on a green
    # background, fills the middle of the frame while it is open.
    if pathlib.Path(path).parent.name.endswith("cdaclaim"):
        mid = [px[x, y] for y in range(h * 3 // 10, h * 7 // 10)
               for x in range(w * 3 // 10, w * 7 // 10)]
        (r, g, b), n = collections.Counter(mid).most_common(1)[0]
        if g > r + 40 and g > b + 40 and n * 2 > len(mid):
            print(f"a2fconvideo: FAIL: the middle of the picture is the "
                  f"menu's green ({r},{g},{b}): the menu is still open")
            return 1
    print(f"a2fconvideo: PASS (the left strip is border; picture {w}x{h})")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1]))
