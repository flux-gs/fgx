#!/usr/bin/env python3
"""a2fconvideo_check -- the A2FPGA card shows the IIgs's own screen.

Before a2fcon loads, while a program holds the SHR, after a reboot, and while
the Desk Manager's menu is open, the card draws the IIgs's screen: 240 source
lines, each 3 rows of the 1280x720 picture, of 640 pixels, each 2 wide.  So
every 2x3 block of card.png (the card's own screen, -snapview native) is one
color.  The console's 8x16 cells are drawn at 1x and break that.

A run that ends on the Desk Manager's menu (its name ends in "cda") must show
it: at least 2% of the picture is not background.  In every other the screen
is the SHR: rows 60-659 must be the picture its memory in the dump
decodes to, and the rest one color.  The console's text must be in it, so a
blank screen fails.  Up to 1% of the blocks may differ: the cursor blinks
between the two captures.

Exit 0 = pass, 1 = fail, 2 = inconclusive.
"""
import json
import pathlib
import sys

from PIL import Image

W, H = 640, 240                         # the source picture
TOP = 20                                # source lines above the SHR


def shr_picture(mem):
    """The SHR's 640x200 pixels as (r, g, b), from $E1:2000-$9FFF."""
    pix = bytes.fromhex(mem["shr_full"]["hex"])
    scb = bytes.fromhex(mem["shr_scb"]["hex"])
    pal = bytes.fromhex(mem["shr_palette"]["hex"])
    out = []
    for y in range(200):
        at = (scb[y] & 15) * 32
        colors = [((pal[at + 2 * n + 1] & 15) * 17, (pal[at + 2 * n] >> 4) * 17,
                   (pal[at + 2 * n] & 15) * 17) for n in range(16)]
        for b in pix[y * 160:y * 160 + 160]:
            if scb[y] & 0x80:
                idx = (8 + (b >> 6), 12 + (b >> 4 & 3), b >> 2 & 3, 4 + (b & 3))
            else:                       # fill mode is not drawn by FGX
                idx = (b >> 4, b >> 4, b & 15, b & 15)
            out += [colors[i] for i in idx]
    return out


def main(path):
    path = pathlib.Path(path)
    png = path.with_name("card.png")
    if not png.exists():
        print("a2fconvideo: INCONCLUSIVE: no card.png beside the dump")
        return 2
    im = Image.open(png).convert("RGB")
    if im.size != (2 * W, 3 * H):
        print(f"a2fconvideo: INCONCLUSIVE: card.png is {im.size}, not 1280x720")
        return 2
    small = im.resize((W, H), Image.NEAREST)
    if small.resize(im.size, Image.NEAREST).tobytes() != im.tobytes():
        print("a2fconvideo: FAIL: the picture is not 2x3 blocks: the card "
              "still shows the console")
        return 1
    raw = small.tobytes()
    got = [tuple(raw[i:i + 3]) for i in range(0, len(raw), 3)]
    if path.parent.name.endswith("cda"):
        # The menu: a panel and its text on a plain background.
        ink = len(got) - max(got.count(c) for c in set(got))
        if ink * 50 < len(got):
            print(f"a2fconvideo: FAIL: only {ink} of {len(got)} pixels are "
                  f"not background: the menu is not on the card")
            return 1
        print("a2fconvideo: PASS (the IIgs's text screen)")
        return 0
    want = shr_picture(json.loads(path.read_text())["memory"])
    body = got[TOP * W:(H - TOP) * W]
    off = sum(a != b for a, b in zip(body, want))
    if off * 100 >= len(want):
        print(f"a2fconvideo: FAIL: {off} of {len(want)} pixels are not what "
              f"the SHR's memory holds")
        return 1
    if len(set(got[:TOP * W] + got[(H - TOP) * W:])) != 1:
        print("a2fconvideo: FAIL: the border is not one color")
        return 1
    ink = len(want) - max(want.count(c) for c in set(want))
    if ink * 100 < len(want):
        print("a2fconvideo: FAIL: the SHR holds no text to compare")
        return 1
    print(f"a2fconvideo: PASS (the SHR, {off} of {len(want)} pixels off)")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1]))
