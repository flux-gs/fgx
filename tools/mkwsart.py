#!/usr/bin/env python3
"""mkwsart.py -- the window system's letters and icons, src/userland/ws/art.

Run by hand when they change: it needs Pillow, which the build does not.  The
interface's letters are Aileron (CC0), which Pillow carries; a terminal's are
Spleen (vendor/spleen).  The file, shorts low byte first:

    "WS", strips, icons
    for each font of FONTS: 95 widths, of space to ~
    the strips: 1280x16 pixels each, the font cache as it goes on the card
    the icons: 48x48 pixels each

A pixel is an index of the console's palette (src/userland/card/card.c).
"""
import os
import sys
from PIL import Image, ImageDraw, ImageFont

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
BLACK, WHITE = 16, 231
# the palette's grays by their 4-bit level
LEVEL = {0: 16, 1: 233, 2: 234, 3: 236, 4: 238, 5: 239, 6: 241, 7: 243, 8: 244,
         9: 246, 10: 248, 11: 250, 12: 251, 13: 253, 14: 255, 15: 231}
H = 16
BOLDX = 608                     # where a strip's bold letters begin; ws.h has it too


def mix(cover, fg, bg):
    return LEVEL[round(bg + (fg - bg) * cover / 255)]


def glyphs(font, bold):
    """Each letter as (width, 16 rows of coverage)."""
    out = []
    for c in range(32, 127):
        w = max(3, round(font.getlength(chr(c)) + (0.3 if bold else 0)))
        im = Image.new("L", (w, H), 0)
        d = ImageDraw.Draw(im)
        d.text((0, 12), chr(c), font=font, fill=255, anchor="ls",
               stroke_width=0)
        if bold:
            d2 = Image.new("L", (w, H), 0)
            ImageDraw.Draw(d2).text((0.7, 12), chr(c), font=font, fill=255, anchor="ls")
            im = Image.frombytes("L", im.size, bytes(map(max, im.tobytes(), d2.tobytes())))
        out.append((w, im.tobytes()))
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


# fgxfetch(1)'s logo, a row of terminal cells each, in the Apple rainbow
LOGO = ["   #######  ######  ###  ###",
        "  ###      ###  ###  ## ###",
        "  ###     ###        #####",
        " ######   ### ####   ###",
        " ###     ###   ###  #####",
        "###      ###  ###  ### ###",
        "###       ######  ###   ###"]
RAINBOW = [(94, 189, 62), (255, 185, 0), (247, 130, 0), (226, 56, 56),
           (226, 56, 56), (151, 57, 153), (0, 156, 223)]


def i_fgx(d, im):
    d.rounded_rectangle([8, 40, 183, 151], 16, fill=(0, 0, 0))
    for y, (row, c) in enumerate(zip(LOGO, RAINBOW)):
        for x, ch in enumerate(row):
            if ch == "#":
                d.rectangle([12 + x * 6, 54 + y * 12, 17 + x * 6, 65 + y * 12], fill=c)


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


ICONS = [i_fgx, i_files, i_term, i_edit, i_net, i_tool, i_clock, i_out]


def main(out):
    ui = glyphs(ImageFont.load_default(12), False)
    bold = glyphs(ImageFont.load_default(12), True)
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
    f = b"WS" + bytes([len(strips), len(ICONS)])
    for font in (ui, bold):
        f += bytes(w for w, _ in font)
    f += b"".join(bytes(s) for s in strips) + b"".join(icon(i) for i in ICONS)
    open(out, "wb").write(f)
    print(len(f), "bytes; widths", sum(w for w, _ in ui), sum(w for w, _ in bold))
    if len(sys.argv) > 2:                       # a picture of it, to look at
        pal = [0] * 768
        cube, g = [0, 6, 8, 10, 13, 15], [0, 1, 2, 2, 3, 3, 4, 5, 5, 6, 6, 7, 8, 8, 9, 9, 10, 10, 11, 12, 12, 13, 13, 14]
        for n in range(16, 232):
            for k, v in enumerate(((n - 16) // 36, (n - 16) // 6 % 6, (n - 16) % 6)):
                pal[n * 3 + k] = cube[v] * 17
        for n in range(24):
            pal[(232 + n) * 3:(233 + n) * 3] = [g[n] * 17] * 3
        im = Image.new("P", (1280, 16 * len(strips) + 50))
        im.putpalette(pal)
        for n, s in enumerate(strips):
            im.paste(Image.frombytes("P", (1280, 16), bytes(s)), (0, n * 16))
        for n, i in enumerate(ICONS):
            im.paste(Image.frombytes("P", (48, 48), icon(i)), (n * 64, 16 * len(strips) + 1))
        im.convert("RGB").save(sys.argv[2])


if __name__ == "__main__":
    main(sys.argv[1] if len(sys.argv) > 1 else os.path.join(ROOT, "src/userland/ws/art"))
