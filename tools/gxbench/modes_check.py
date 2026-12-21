"""modes_check.py CARD.png -- check `gxbench m' against the sprite modes.

Works out the picture `gxbench m' draws (the bitmap, then 96 sprites of 2x2
tiles back to front, each by the mode in its descriptor's byte 7) and
compares it with the card's picture, every one of its 640x360 pixels, as
colours: index i's colour is read from the bitmap's first four rows, which
hold each index once.

The modes, as OpenTyrian's blitters do them (sprite.c), on indices of 16
hues of 16 shades:
  0 cover     the sprite's pixel
  1 shadow    (under & 0xF0) | (under & 0x0F) / 2        blit_sprite2_darken
  2 average   (spr & 0xF0) | ((spr & 0x0F) + (under & 0x0F)) / 2   _blend
  3 recolour  (byte7 & 0xF0) | (spr & 0x0F)               blit_sprite2_filter
              and | 8 if byte7 & 8, | 1 if byte7 & 4 (gxbench m sets neither)
"""
import sys
from PIL import Image


def mode_px(x, y):
    if y < 4:
        return x if x < 256 else 0
    return (x * 7 + y * 3) & 0xFF


def tile_px(t, u, v):
    if (u * 3 + v * 5 + t) % 11 == 0:
        return 0
    c = (((t * 3 + u // 4) & 15) << 4) | ((u + v * 2 + t) & 15)
    return c or 1


def sprites():
    """(number, x, y, flip_across, byte7), as gxbench m makes them."""
    out = []
    for m in range(4):
        for k in range(12):
            s = m * 12 + k
            out.append((s, 24 + k * 48, 24 + m * 80, False, m | ((k + 3) << 4)))
            out.append((48 + s, 40 + k * 48, 40 + m * 80, bool(k & 1), ((m + 1) & 3) | (k << 4)))
    return sorted(out, reverse=True)        # the highest number is painted first


def expected():
    pic = [[mode_px(x, y) for x in range(640)] for y in range(360)]
    for _, sx, sy, flip, b7 in sprites():
        for v in range(32):
            for u in range(32):
                x, y = sx + u, sy + v
                if not (0 <= x < 640 and 0 <= y < 360):
                    continue
                uu = 31 - u if flip else u
                p = tile_px(1 + (v // 16) * 2 + uu // 16, uu % 16, v % 16)
                if p == 0:
                    continue
                under = pic[y][x]
                mode = b7 & 3
                if mode == 0:
                    c = p
                elif mode == 1:
                    c = (under & 0xF0) | ((under & 0x0F) >> 1)
                elif mode == 2:
                    c = (p & 0xF0) | (((p & 0x0F) + (under & 0x0F)) >> 1)
                else:
                    c = (b7 & 0xF0) | (p & 0x0F) | (b7 & 8) | (b7 >> 2 & 1)
                pic[y][x] = c
    return pic


def main():
    img = Image.open(sys.argv[1]).convert("RGB")
    sx, sy = img.width // 640, img.height // 360
    at = lambda x, y: img.getpixel((x * sx, y * sy))
    # Index i's colour, from the strip.  The palette may give two indices one
    # colour (FGX's console palette does), so pixels are compared as colours.
    colour = [at(i, 1) for i in range(256)]
    want = expected()
    wrong = 0
    for y in range(360):
        for x in range(640):
            got = at(x, y)
            if got != colour[want[y][x]]:
                if wrong < 8:
                    print("at %d,%d: %s, not index %02x %s" % (x, y, got, want[y][x], colour[want[y][x]]))
                wrong += 1
    # How strong the check is: pixels whose wanted index has a colour of its own.
    alone = sum(1 for y in range(360) for x in range(640) if colour.count(colour[want[y][x]]) == 1)
    print("%d distinct colours among 256 indices; %d of 230400 pixels have a colour no other index has"
          % (len(set(colour)), alone))
    modes = [0, 0, 0, 0]
    for _, _, _, _, b7 in sprites():
        modes[b7 & 3] += 1
    print("%d of 230400 pixels wrong; sprites by mode (cover, shadow, average, recolour): %s" % (wrong, modes))
    return 1 if wrong else 0


if __name__ == "__main__":
    sys.exit(main())
