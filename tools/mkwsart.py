#!/usr/bin/env python3
"""mkwsart.py -- the window system's letters, icons and logo, src/userland/ws/art,
and the boot screen's logo, src/userland/ws/boot.

Run by hand when they change: it needs Pillow and Inkscape, which the build does
not.  The interface's letters are Adobe's Helvetica for X11, dot by dot
(vendor/adobe-helvetica); a terminal's are Spleen (vendor/spleen).  The logo is
src/userland/ws/logo/*.svg, drawn for each size by itself.  art, shorts low byte
first:

    "WS", strips, icons
    for each font, regular and bold: 95 widths, of space to ~
    the strips: 1280x16 pixels each, the font cache as it goes on the card
    the icons: 48x48 pixels each
    the logo: 112x48 pixels, and 184x76 for fdm(8)'s panel
    INKS pairs: an index of the palette, and the color it is to have

A pixel is an index of the console's palette (src/userland/card/card.c), which has
ten grays twice.  The second of each is one of the logo's inks.  boot:

    "BL", width, height, how many pairs
    the pairs, as above
    the pixels
"""
import os
import subprocess
import sys
import tempfile
from PIL import Image, ImageDraw

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
BLACK, WHITE = 16, 231
# the palette's grays by their 4-bit level
LEVEL = {0: 16, 1: 233, 2: 234, 3: 236, 4: 238, 5: 239, 6: 241, 7: 243, 8: 244,
         9: 246, 10: 248, 11: 250, 12: 251, 13: 253, 14: 255, 15: 231}
H = 16
BASE = 12                       # the letters stand on this row
BOLDX = 623                     # where a strip's bold letters begin; ws.h has it too


def mix(cover, fg, bg):
    return LEVEL[round(bg + (fg - bg) * cover / 255)]


def glyphs(name):
    """Each letter as (width, 16 rows of coverage).  The server puts letters side by
    side, so one that reaches out of its place, as an f does, has a wider one: no
    dot is lost.  Between them the two fonts are a column too wide for a strip, and
    the regular ~ gives up an empty one."""
    font, code, rows = {}, None, None
    for l in open(os.path.join(ROOT, "vendor/adobe-helvetica", name + ".bdf")):
        w = l.split()
        if w[:1] == ["ENCODING"]:
            code = int(w[1])
        elif w[:1] == ["DWIDTH"]:
            wide = int(w[1])
        elif w[:1] == ["BBX"]:
            bw, bh, bx, by = map(int, w[1:])
        elif w[:1] == ["BITMAP"]:
            rows = []
        elif w[:1] == ["ENDCHAR"]:
            font[code], rows = (wide, bw, bh, bx, by, rows), None
        elif rows is not None:
            rows.append((int(w[0], 16), len(w[0]) * 4))
    out = []
    for c in range(32, 127):
        wide, bw, bh, bx, by, rows = font[c]
        left = max(0, -bx)
        w = max(left + wide, left + bx + bw)
        cell = bytearray(w * H)
        for y, (bits, n) in enumerate(rows):
            for x in range(bw):
                if bits >> (n - 1 - x) & 1:
                    cell[(BASE - by - bh + y) * w + left + bx + x] = 255
        if c == ord("~") and name == "helvR12":
            assert not any(cell[w - 1::w])
            cell = bytes(v for k, v in enumerate(cell) if k % w != w - 1)
            w -= 1
        assert sum(map(bool, cell)) == sum(bin(b).count("1") for b, _ in rows), chr(c)
        out.append((w, bytes(cell)))
    return out


def bake(strip, x, font, fg, bg):
    for w, bits in font:
        for y in range(H):
            for i in range(w):
                strip[y * 1280 + x + i] = mix(bits[y * w + i], fg, bg)
        x += w
    assert x <= 1280, x
    return x


def spleen():
    """The 8x16 letters: by code, with VT100's line drawing at 0 to 31, and from
    128 on those that term.c's `latin' names, in its order."""
    rows, code, cell = {}, None, None
    for l in open(os.path.join(ROOT, "vendor/spleen/spleen-8x16.bdf")):
        w = l.split()
        if w[:1] == ["ENCODING"]:
            code = int(w[1])
        elif w[:1] == ["BITMAP"]:
            cell = []
        elif w[:1] == ["ENDCHAR"]:
            rows[code], cell = cell, None
        elif cell is not None:
            cell.append(int(w[0], 16))
    special = [0x25C6, 0x2592, 0x2409, 0x240C, 0x240D, 0x240A, 0xB0, 0xB1, 0x2424,
               0x240B, 0x2518, 0x2510, 0x250C, 0x2514, 0x253C, 0x23BA, 0x23BB,
               0x2500, 0x23BC, 0x23BD, 0x251C, 0x2524, 0x2534, 0x252C, 0x2502,
               0x2264, 0x2265, 0x3C0, 0x2260, 0xA3, 0xB7, 0x20]
    cells = [rows.get(u, rows[0x20]) for u in special]          # ` to DEL
    cells += [rows[c] for c in range(32, 127)] + [rows[0x20]]
    cells += [rows[ord(c)] for c in "\u00e1\u00e0\u00e2\u00e4\u00e3\u00e5\u00e7\u00e9\u00e8\u00ea\u00eb"
              "\u00ed\u00ef\u00ee\u00f1\u00f3\u00f4\u00f6\u00f2\u00f5\u00f8\u00fa\u00f9\u00fb\u00fc\u00df"
              "\u00c9\u00d6\u00dc\u00c4\u2588\u2022"]
    return cells


def termstrip(cells, ink, paper):
    s = bytearray([paper]) * (1280 * H)
    for n, cell in enumerate(cells):
        for y, r in enumerate(cell):
            for i in range(8):
                if r & 0x80 >> i:
                    s[y * 1280 + n * 8 + i] = ink
    return s


def nearest(r, g, b):
    if max(r, g, b) - min(r, g, b) < 14:
        return LEVEL[round((r + g + b) / 3 / 17)]
    lv = [0, 102, 136, 170, 221, 255]
    q = [min(range(6), key=lambda i: abs(lv[i] - v)) for v in (r, g, b)]
    return 16 + 36 * q[0] + 6 * q[1] + q[2]


def icon(draw):
    """48x48 on the dock's light gray, drawn at four times the size."""
    im = Image.new("RGB", (192, 192), (170, 170, 170))
    draw(ImageDraw.Draw(im), im)
    im = im.resize((48, 48), Image.LANCZOS)
    return bytes(nearest(*p) for p in im.getdata())


# ---- the logo ----

CUBE = [0, 6, 8, 10, 13, 15]
GRAY = [0, 1, 2, 2, 3, 3, 4, 5, 5, 6, 6, 7, 8, 8, 9, 9, 10, 10, 11, 12, 12, 13, 13, 14]
# the console's colors from 16 on, 4 bits a channel
CONSOLE = {n: tuple(CUBE[k] for k in ((n - 16) // 36, (n - 16) // 6 % 6, (n - 16) % 6))
           for n in range(16, 232)}
CONSOLE.update((232 + n, (g, g, g)) for n, g in enumerate(GRAY))
TWINS = [232, 235, 237, 240, 242, 245, 247, 249, 252, 254]      # grays that are there before
STRIPES = [(6, 11, 4), (15, 11, 2), (15, 8, 2), (14, 3, 4), (9, 3, 9), (0, 9, 13)]
LIGHT = (170, 170, 170)
DESK = (102, 102, 136)


def far(a, b):
    return 2 * (a[0] - b[0]) ** 2 + 4 * (a[1] - b[1]) ** 2 + 3 * (a[2] - b[2]) ** 2


def drawn(name, w, h, ground):
    """logo/NAME.svg as large as it can be in w x h, on ground: rows of 4-bit colors."""
    with tempfile.TemporaryDirectory() as d:
        png = os.path.join(d, "x.png")
        subprocess.run(["inkscape", os.path.join(ROOT, "src/userland/ws/logo", name + ".svg"),
                        "--export-type=png", "--export-width=2400", "-o", png],
                       check=True, capture_output=True)
        im = Image.open(png).convert("RGBA")
    im = im.crop(im.getbbox())
    k = min((w - 4) / im.size[0], (h - 4) / im.size[1])     # room to move
    im = im.resize((round(im.size[0] * k), round(im.size[1] * k)), Image.HAMMING)
    # its middle is the letters': the shadow is to one side
    l, t, r, b = im.getchannel("A").point(lambda v: 255 * (v > 250)).getbbox()
    out = Image.new("RGB", (w, h), ground)
    out.paste(im, (round((w - l - r) / 2), round((h - t - b) / 2)), im)
    b = out.tobytes()
    return [tuple(round(v / 17) for v in b[k:k + 3]) for k in range(0, len(b), 3)]


def blends(pictures, inks, n):
    """The n colors that help the edges and shadows of the pictures most, inks being there."""
    have = [c for k, c in CONSOLE.items() if k not in TWINS] + inks
    count = {}
    for p in pictures:
        for c in p:
            count[c] = count.get(c, 0) + 1
    new = []
    for _ in range(n):
        off = {c: min(far(c, q) for q in have + new) for c in count}
        new.append(max(count, key=lambda c: sum(
            m * max(0, off[q] - far(c, q)) for q, m in count.items())))
    return new


def pixels(picture, colors):
    memo = {}
    for c in picture:
        if c not in memo:
            memo[c] = min(colors, key=lambda k: far(colors[k], c))
    return bytes(memo[c] for c in picture)


def pairs(inks):
    return b"".join(bytes([k, 0, g << 4 | b, r]) for k, (r, g, b) in inks.items())


def bootlogo(w, first=110, most=96):
    """The boot screen's, which has the palette nearly to itself: 60, 103 and 231 are
    the desk, the dots and the letters."""
    h = w * 2 // 5
    p = drawn("fgx-lines", w, h, DESK)
    count = {}
    for c in p:
        count[c] = count.get(c, 0) + 1
    desk = tuple(v // 17 for v in DESK)
    keep = STRIPES[:]
    for c in sorted(count, key=count.get, reverse=True):
        if c != desk and c not in keep and len(keep) < most:
            keep.append(c)
    inks = {first + k: c for k, c in enumerate(keep)}
    f = b"BL" + b"".join(v.to_bytes(2, "little") for v in (w, h, len(inks)))
    return f + pairs(inks) + pixels(p, {60: desk, **inks})


def i_term(d, im):
    d.rectangle([16, 24, 175, 151], fill=(60, 60, 60))
    d.rectangle([24, 32, 167, 143], fill=(0, 0, 0))
    d.line([40, 56, 64, 76, 40, 96], fill=(255, 255, 255), width=10)
    d.rectangle([76, 92, 116, 101], fill=(255, 255, 255))
    d.rectangle([72, 152, 119, 163], fill=(60, 60, 60))
    d.rectangle([48, 164, 143, 175], fill=(60, 60, 60))


def i_files(d, im):
    d.rectangle([24, 32, 167, 167], fill=(85, 85, 85))
    for n in range(3):
        y = 36 + n * 44
        d.rectangle([28, y, 163, y + 39], fill=(221, 221, 221))
        d.rectangle([28, y + 34, 163, y + 39], fill=(120, 120, 120))
        d.rectangle([72, y + 12, 119, y + 23], fill=(60, 60, 60))


def i_edit(d, im):
    d.polygon([(36, 20), (132, 20), (156, 44), (156, 172), (36, 172)], fill=(255, 255, 255), outline=(0, 0, 0))
    for n in range(7):
        d.line([52, 56 + n * 16, 140 - (n % 3) * 18, 56 + n * 16], fill=(120, 120, 120), width=5)
    d.polygon([(172, 60), (184, 72), (108, 148), (92, 152), (96, 136)], fill=(255, 185, 0), outline=(0, 0, 0))


def i_clock(d, im):
    d.ellipse([20, 20, 171, 171], fill=(255, 255, 255), outline=(0, 0, 0), width=8)


def i_net(d, im):
    d.ellipse([24, 24, 167, 167], fill=(40, 90, 200), outline=(0, 0, 60), width=6)
    for x in (30, 62):
        d.ellipse([24 + x, 24, 167 - x, 167], outline=(200, 220, 255), width=5)
    for y in (60, 95, 130):
        d.line([32, y, 160, y], fill=(200, 220, 255), width=5)


def i_tool(d, im):
    d.rectangle([24, 112, 167, 167], fill=(0, 0, 0))
    for n, h in enumerate([30, 64, 46, 90, 120, 78, 100, 52]):
        d.rectangle([28 + n * 17, 164 - h, 40 + n * 17, 164], fill=(0, 190, 80) if h < 100 else (230, 60, 40))


def i_out(d, im):
    d.rectangle([48, 24, 143, 171], fill=(85, 85, 85))
    d.rectangle([56, 32, 135, 171], fill=(230, 230, 230))
    d.ellipse([116, 96, 128, 108], fill=(0, 0, 0))


ICONS = [i_files, i_term, i_edit, i_net, i_tool, i_clock, i_out]


def main(out):
    ui, bold = glyphs("helvR12"), glyphs("helvB12")
    cells = spleen()
    strips = [termstrip(cells, BLACK, WHITE), termstrip(cells, WHITE, BLACK),
              termstrip(cells, 1, WHITE)]          # 1: server.c's key, a hole
    for a, b in (((ui, 0, 15), (bold, 0, 10)), ((ui, 0, 10), (bold, 15, 0)),
                 ((ui, 5, 10), (bold, 0, 15))):
        s = bytearray([WHITE]) * (1280 * H)
        if bake(s, 0, *a) > BOLDX:
            sys.exit("too wide")
        bake(s, BOLDX, *b)
        strips.append(s)
    dock, logo = drawn("fgx-tall", 48, 48, LIGHT), drawn("fgx", 112, 48, LIGHT)
    large = drawn("fgx", 184, 76, LIGHT)
    inks = dict(zip(TWINS, STRIPES + blends([dock, logo, large], STRIPES, len(TWINS) - len(STRIPES))))
    colors = {**CONSOLE, **inks}
    icons = [pixels(dock, colors)] + [icon(i) for i in ICONS]
    f = b"WS" + bytes([len(strips), len(icons)])
    for font in (ui, bold):
        f += bytes(w for w, _ in font)
    f += b"".join(bytes(s) for s in strips) + b"".join(icons) + pixels(logo, colors)
    f += pixels(large, colors) + pairs(inks)
    open(out, "wb").write(f)
    boot = bootlogo(360)
    open(os.path.join(os.path.dirname(out), "boot"), "wb").write(boot)
    print(len(f), "bytes; widths", sum(w for w, _ in ui), sum(w for w, _ in bold), "; boot", len(boot))


if __name__ == "__main__":
    main(sys.argv[1] if len(sys.argv) > 1 else os.path.join(ROOT, "src/userland/ws/art"))
