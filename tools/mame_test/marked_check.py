#!/usr/bin/env python3
"""marked_check -- what the A2FPGA card shows is what the console has.

The mouse marks the whole screen and lets it go, which draws every cell anew from the
console's own copy.  So the picture before (before_card.png, beside the dump) and
the one after (after_card.png) are the same, unless the card showed something else;
and marked_card.png, from in between, is another in three rows of four, or
too little was marked and this says nothing.

Exit 0 = pass, 1 = fail, 2 = inconclusive.
"""
import pathlib
import sys

from PIL import Image, ImageChops


def differ(a, b):
    """The text rows, 16 pixels each, in which two pictures differ."""
    box = [(0, y, a.width, y + 16) for y in range(0, a.height, 16)]
    return [k for k, c in enumerate(box)
            if ImageChops.difference(a.crop(c), b.crop(c)).getbbox()]


at = pathlib.Path(sys.argv[1]).parent
try:
    before, marked, after = (Image.open(at / f"{n}_card.png").convert("RGB")
                             for n in ("before", "marked", "after"))
except OSError as e:
    print(f"marked: INCONCLUSIVE, {e}")
    sys.exit(2)
if len(differ(before, marked)) < before.height // 16 * 3 // 4:
    print("marked: INCONCLUSIVE, the screen was not marked")
    sys.exit(2)
wrong = differ(before, after)
print(f"marked: FAIL, rows {wrong} were not the console's" if wrong else "marked: PASS")
sys.exit(bool(wrong))
