#!/usr/bin/env python3
"""wscover_check -- a window's text is back though its program was stopped.

before_card.png has the terminal before anything covers it, covered_card.png with
another over most of it, and raised_card.png after the click that brings it to the
front.  Inside the window the first and the last are the same, and the second is not.

Exit 0 = pass, 1 = fail, 2 = inconclusive.
"""
import pathlib
import sys

from PIL import Image, ImageChops

TEXT = (168, 66, 806, 412)              # inside it: right of its scroller, below the pointer


def main():
    d = pathlib.Path(sys.argv[1]).parent
    try:
        im = {k: Image.open(d / f"{k}_card.png").convert("RGB").crop(TEXT) for k in ("before", "covered", "raised")}
    except OSError as e:
        print("wscover: no picture:", e)
        return 2
    ink = sum(n for n, c in im["before"].getcolors(1 << 20) if sum(c) < 100)
    if ink < 5000 or ImageChops.difference(im["before"], im["covered"]).getbbox() is None:
        print("wscover: nothing was listed, or nothing covered it:", ink)
        return 2
    box = ImageChops.difference(im["before"], im["raised"]).getbbox()
    print("wscover:", f"FAIL, not the same in {box}" if box else "PASS")
    return 1 if box else 0


if __name__ == "__main__":
    sys.exit(main())
