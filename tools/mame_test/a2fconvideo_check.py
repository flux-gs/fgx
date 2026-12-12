#!/usr/bin/env python3
"""a2fconvideo_check -- the A2FPGA card shows the IIgs's own screen.

Before a2fcon loads, while a program holds the SHR, after a reboot, and while
the Desk Manager's menu is open, the card draws the IIgs's screen in the
middle of its 1280x720 picture, 3 rows to a line: the SHR 800x600, 5 pixels
to 4 dots, each the average of what it covers; text 800 or 840 by 576.

A run that ends on the Desk Manager's menu (its name ends in "cda") must show
it: one color around a picture no larger than that, rows in threes, and at
least 2% of it not background.  In every other the SHR must be there: the
picture its memory in the dump decodes to, with one color around it and, so
that a blank screen fails, at least 1% of it not background.  Up to 1% of the
pixels may differ: the cursor blinks between the two captures.

Exit 0 = pass, 1 = fail, 2 = inconclusive.
"""
import collections
import json
import pathlib
import sys

from PIL import Image


def shr_picture(mem):
    """The SHR as the card draws it, 800x200 pixels, from $E1:2000-$9FFF."""
    pix = bytes.fromhex(mem["shr_full"]["hex"])
    scb = bytes.fromhex(mem["shr_scb"]["hex"])
    pal = bytes.fromhex(mem["shr_palette"]["hex"])
    out = []
    for y in range(200):
        at = (scb[y] & 15) * 32
        colors = [(pal[at + 2 * n + 1] & 15, pal[at + 2 * n] >> 4,
                   pal[at + 2 * n] & 15) for n in range(16)]
        dots = []
        for b in pix[y * 160:y * 160 + 160]:
            if scb[y] & 0x80:
                idx = (8 + (b >> 6), 12 + (b >> 4 & 3), b >> 2 & 3, 4 + (b & 3))
            else:                       # fill mode is not drawn by FGX
                idx = (b >> 4, b >> 4, b & 15, b & 15)
            dots += [colors[i] for i in idx]
        for n in range(0, 640, 4):
            a, b, c, d = dots[n:n + 4]
            for p, q, share in ((a, a, 4), (a, b, 1), (b, c, 2), (c, d, 3), (d, d, 4)):
                out.append(tuple((i * share + j * (4 - share)) * 17 // 4
                                 for i, j in zip(p, q)))
    return out


def ink(pixels):
    return len(pixels) - collections.Counter(pixels).most_common(1)[0][1]


def main(path):
    path = pathlib.Path(path)
    png = path.with_name("card.png")
    if not png.exists():
        print("a2fconvideo: INCONCLUSIVE: no card.png beside the dump")
        return 2
    im = Image.open(png).convert("RGB")
    if im.size != (1280, 720):
        print(f"a2fconvideo: INCONCLUSIVE: card.png is {im.size}, not 1280x720")
        return 2
    raw = im.tobytes()
    rows = [[tuple(raw[i:i + 3]) for i in range(y * 3840, y * 3840 + 3840, 3)]
            for y in range(0, 720, 3)]          # one of each three
    if any(raw[y * 3840:y * 3840 + 3840] != raw[(y // 3 * 3) * 3840:(y // 3 * 3 + 1) * 3840]
           for y in range(720)):
        print("a2fconvideo: FAIL: the rows are not in threes: the card still "
              "shows the console")
        return 1
    menu = path.parent.name.endswith("cda")
    left, top = (220, 24) if menu else (240, 20)
    body = [p for r in rows[top:240 - top] for p in r[left:1280 - left]]
    around = {p for n, r in enumerate(rows)
              for p in (r[:left] + r[1280 - left:] if top <= n < 240 - top else r)}
    if len(around) != 1:
        print("a2fconvideo: FAIL: the border is not one color")
        return 1
    if ink(body) * 100 < len(body) * (2 if menu else 1):
        print("a2fconvideo: FAIL: the picture is blank")
        return 1
    if menu:
        print("a2fconvideo: PASS (the IIgs's text screen)")
        return 0
    want = shr_picture(json.loads(path.read_text())["memory"])
    off = sum(a != b for a, b in zip(body, want))
    if off * 100 >= len(want):
        print(f"a2fconvideo: FAIL: {off} of {len(want)} pixels are not what "
              f"the SHR's memory holds")
        return 1
    print(f"a2fconvideo: PASS (the SHR, {off} of {len(want)} pixels off)")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1]))
