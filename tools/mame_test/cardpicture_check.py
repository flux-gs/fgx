#!/usr/bin/env python3
"""cardpicture_check -- card.png is the picture the card demos draw.

By the name of the run: cardtiles, cardcda, cardshow1, cardshow2,
cardshow7, or cardkill, where the console must be back.  Colors are xterm's 256 as the card has them, 4 bits a
channel.  Exit 0 = pass, 1 = fail, 2 = inconclusive.
"""
import pathlib
import struct
import sys

from PIL import Image

LEVEL = (0, 6, 8, 10, 13, 15)


def rgb(r, g, b):
    return tuple(LEVEL[v] * 17 for v in (r, g, b))


PICS = pathlib.Path(__file__).resolve().parents[2] / "src/userland/cardshow/pics"


def strip(z, w):
    """Four rows of a picture, unpacked."""
    rows = [bytearray(w) for _ in range(4)]
    i = x = 0

    def put(k, c):
        rows[k >> 2][x + (k & 3)] = c

    while x < w:
        c, n = z[i], 1
        if c >= 16:
            m = z[i + 2] | z[i + 3] << 8
            for k in range(16):
                put(k, z[i + (m >> k & 1)])
            i += 4
        elif c == 2:
            m = z[i + 9] | z[i + 10] << 8
            for q in range(4):
                for k in range(4):
                    put((q & 1) * 2 + (q >> 1) * 8 + (k & 1) + (k >> 1) * 4,
                        z[i + 1 + 2 * q + (m >> 4 * q + k & 1)])
            i += 11
        elif c == 3:
            for k in range(16):
                put(k, z[i + 1 + k])
            i += 17
        else:
            if c == 4:
                n = z[i + 2]
            for row in rows:
                row[x:x + 4 * n] = bytes([z[i + 1]]) * (4 * n)
            i += 3 if c == 4 else 2
        x += 4 * n
    assert i == len(z) and all(len(row) == w for row in rows)
    return b"".join(rows)


def load(name):
    """A .pic file (tools/mkcardpics.py): where it goes, and the picture."""
    d = (PICS / f"{name}.pic").read_bytes()
    w, h, x, y = struct.unpack("<4H", d[4:12])
    pal = [c * 17 for i in range(256)
           for c in (d[513 + 2 * i] & 15, d[512 + 2 * i] >> 4, d[512 + 2 * i] & 15)]
    rows, i = b"", 1024
    while len(rows) < w * h:
        n = d[i] | d[i + 1] << 8
        rows += strip(d[i + 2:i + 2 + n], w)
        i += 2 + n
    im = Image.frombytes("P", (w, h), rows)
    im.putpalette(pal)
    return x, y, im.convert("RGB")


def agree(a, b, box):
    """How many dots of the box are the same in both."""
    a, b = a.crop(box).tobytes(), b.crop(box).tobytes()
    return sum(a[i:i + 3] == b[i:i + 3] for i in range(0, len(a), 3))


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
        _, _, pic = load("sunset")
        same = agree(im, pic, (0, 0, 1280, 704))
        if same < 704 * 1280 - 32 * 32:
            bad.append(f"{704 * 1280 - same} dots are not the picture's")
        want("the caption", count((0, 704, 560, 720), (255, 255, 255)), 600)
        # The arrow's left edge: 17 black dots, white beside them.
        if not any(all(px[x, y + n] == black for n in range(17)) and
                   all(px[x + 1, y + n] == white for n in range(2, 14))
                   for y in range(0, 700) for x in range(0, 1272)):
            bad.append("no pointer")
    elif run == "cardshow2":
        _, _, desk = load("night")
        left, top, win = load("nightwin")
        w, h = win.size
        part = win.crop((100, 60, 180, 66)).tobytes()
        at = next(((x, y) for y in range(26, 720 - h) for x in range(290, 1280 - w)
                   if im.crop((x + 100, y + 60, x + 180, y + 66)).tobytes() == part), None)
        if at is None:
            bad.append("the moving window is not there")
        else:
            x, y = at
            if at == (left, top):
                bad.append("the window has not moved")
            got = agree(im.crop((x, y, x + w, y + h)), win, (0, 0, w, h))
            if got < w * h - 32 * 32:
                bad.append(f"{w * h - got} dots of the moving window are wrong")
            desk.paste(win, at)
            got = agree(im, desk, (0, 0, 1280, 720))
            if got < 1280 * 720 - 32 * 32:
                bad.append(f"{1280 * 720 - got} dots are not the desktop's")
    elif run == "cardshow7":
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
