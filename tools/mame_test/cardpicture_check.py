#!/usr/bin/env python3
"""cardpicture_check -- card.png is the picture the card demos draw.

By the name of the run: cardtiles, cardcda, cardshow1, cardshow2, or cardkill, where the
console must be back.  Colors are xterm's 256 as the card has them, 4 bits a
channel.  Exit 0 = pass, 1 = fail, 2 = inconclusive.
"""
import pathlib
import sys

from PIL import Image

LEVEL = (0, 6, 8, 10, 13, 15)


def rgb(r, g, b):
    return tuple(LEVEL[v] * 17 for v in (r, g, b))


def main(path):
    path = pathlib.Path(path)
    png = path.with_name("card.png")
    run = path.parent.name.replace("fgx_test_", "")
    if not png.exists():
        print("cardpicture: INCONCLUSIVE: no card.png beside the dump")
        return 2
    im = Image.open(png).convert("RGB")
    if im.size != (1280, 720):
        print(f"cardpicture: INCONCLUSIVE: card.png is {im.size}")
        return 2
    px = im.load()

    def count(box, *colors):
        x0, y0, x1, y1 = box
        return sum(px[x, y] in colors for y in range(y0, y1) for x in range(x0, x1))

    bad = []

    def want(what, n, least):
        if n < least:
            bad.append(f"{what}: {n} of at least {least} pixels")

    white, black = rgb(5, 5, 5), rgb(0, 0, 0)
    if run in ("cardtiles", "cardcda"):
        want("sky", count((0, 0, 1280, 60), rgb(0, 1, 3)), 60000)
        want("sun", count((890, 110, 1030, 250), rgb(5, 5, 3), rgb(5, 5, 1), rgb(5, 4, 0)), 6000)
        want("rock", count((0, 400, 1280, 600), (85, 85, 85), (68, 68, 68)), 20000)
        want("grass", count((0, 608, 1280, 624), rgb(1, 5, 1), rgb(0, 3, 0)), 8000)
        want("dirt", count((0, 640, 1280, 720), rgb(2, 1, 0)), 50000)
        for name, c in (("red", rgb(5, 0, 0)), ("blue", rgb(0, 0, 3)),
                        ("yellow", rgb(5, 4, 0)), ("purple", rgb(5, 0, 5))):
            want(f"{name} balls", count((0, 250, 1280, 608), c), 300)
        want("text", count((16, 16, 520, 32), white), 600)
    elif run == "cardshow1":
        want("sun", count((560, 300, 720, 430), rgb(5, 5, 3)), 15000)
        want("sky", count((0, 0, 1280, 60), rgb(0, 0, 1), rgb(0, 0, 2)), 70000)
        want("opaque text's ground", count((432, 544, 848, 608), rgb(0, 0, 2)), 20000)
        want("opaque text", count((432, 544, 848, 608), rgb(5, 5, 3)), 1500)
        want("clear text", count((32, 688, 400, 704), white), 400)
        # The arrow's left edge: 17 black dots, white beside them.
        if not any(all(px[x, y + n] == black for n in range(17)) and
                   all(px[x + 1, y + n] == white for n in range(2, 14))
                   for y in range(0, 700) for x in range(0, 1272)):
            bad.append("no pointer")
    elif run == "cardshow2":
        want("menu bar", count((0, 0, 1280, 17), (221, 221, 221)), 19000)
        want("orange title bar", count((66, 94, 582, 116), rgb(5, 2, 0)), 8000)
        want("green title bar", count((162, 478, 558, 500), rgb(0, 3, 1)), 6000)
        want("window text", count((80, 144, 420, 272), black), 1500)
        # The moving window, whole: 480 black dots across, then its 6x6x6 cube.
        at = next(((x, y) for y in range(30, 440) for x in range(590, 801)
                   if px[x, y] == black and px[x + 1, y + 271] == black and
                   all(px[x + n, y] == black for n in range(480))), None)
        if at is None:
            bad.append("the moving window is not whole")
        else:
            x, y = at
            got = sum(px[x + 20 + r % 3 * 148 + g * 24 + 2,
                         y + 40 + r // 3 * 112 + b * 17 + 12] == rgb(r, g, b)
                      for r in range(6) for g in range(6) for b in range(6))
            if got < 208:               # the pointer may hide a few
                bad.append(f"{got} of the moving window's 216 colors")
    elif run == "cardkill":
        seen = dict((c, n) for n, c in im.getcolors(1 << 24))
        if len(seen) != 2 or seen.get(black, 0) < 800000:
            bad.append(f"the card shows {len(seen)} colors, not the console")
    else:
        print(f"cardpicture: INCONCLUSIVE: no picture is known for {run}")
        return 2
    if bad:
        print("cardpicture: FAIL: " + "; ".join(bad))
        return 1
    print(f"cardpicture: PASS ({run})")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1]))
