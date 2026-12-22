#!/usr/bin/env python3
"""trapreport_check -- the report of a kernel trap is in the picture.

The palettes must be all black before the trap (the region pal_before: the idle
screen was blank), and afterwards at least 2% of the picture must not be
background: the card's own picture where the run has one (card.png), or what
the SHR's memory decodes to.

Exit 0 = pass, 1 = fail, 2 = inconclusive.
"""
import json
import pathlib
import sys

from PIL import Image

from a2fconvideo_check import ink, shr_picture


def main(path):
    path = pathlib.Path(path)
    mem = json.loads(path.read_text())["memory"]
    if any(bytes.fromhex(mem["pal_before"]["hex"])):
        print("trapreport: INCONCLUSIVE: the screen was not blank before the trap")
        return 2
    png = path.with_name("card.png")
    if png.exists():
        raw = Image.open(png).convert("RGB").tobytes()
        pixels = [raw[i:i + 3] for i in range(0, len(raw), 3)]
    else:
        pixels = shr_picture(mem)
    n = ink(pixels)
    if n * 100 < 2 * len(pixels):
        print(f"trapreport: FAIL: the picture is blank ({n} of {len(pixels)} pixels)")
        return 1
    print(f"trapreport: PASS ({n} of {len(pixels)} pixels drawn)")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1]))
