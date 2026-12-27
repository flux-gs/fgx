#!/usr/bin/env python3
"""wsswitch_check -- the workspace is on the screen when it is to be.

before_card.png and back_card.png show its background and a terminal's white, the
latter with twelve lines more; away_card.png, taken in between, is a console: no
background of the workspace's anywhere.

Exit 0 = pass, 1 = fail, 2 = inconclusive.
"""
import pathlib
import sys

from PIL import Image

BACK = (0x66, 0x66, 0x88)


def share(im, color):
    return sum(n for n, c in im.getcolors(1 << 20) if c == color) / (im.width * im.height)


def main():
    d = pathlib.Path(sys.argv[1]).parent
    try:
        im = {k: Image.open(d / f"{k}_card.png").convert("RGB") for k in ("before", "away", "back")}
    except OSError as e:
        print("wsswitch: no picture:", e)
        return 2
    bad = [k for k in ("before", "back") if share(im[k], BACK) < 0.4 or share(im[k], (255, 255, 255)) < 0.1]
    if share(im["away"], BACK) > 0:
        bad.append("away")
    print("wsswitch:", "FAIL, not what it should be: " + " ".join(bad) if bad else "PASS")
    return 1 if bad else 0


if __name__ == "__main__":
    sys.exit(main())
