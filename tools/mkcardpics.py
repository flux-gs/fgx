#!/usr/bin/env python3
"""mkcardpics -- the pictures cardshow(1) shows, src/userland/cardshow/pics/*.pic.

    tools/mkcardpics.py PHOTOS [PREVIEWS]

Run by hand when a picture changes: it needs Pillow and NumPy, which the build
does not.  PHOTOS is a directory with the three photographs named in
src/userland/cardshow/pics/README.  With PREVIEWS, each picture is also written
there as a PNG, as the card shows it.

A .pic file is a 1024-byte header and then the picture in strips four dots
high, each its length, 16 bits, and that many bytes:
    0    "FGXP"
    4    width, height, left, top: 16 bits each, low byte first
    16   a caption, NUL-padded, 160 bytes
    512  the card's palette: 256 entries of GB, R (4 bits a channel)
Entries 0-15 are the console's own, for text; 16 is black, for the pointer.

A strip is 4x4 blocks from left to right, in the manner of Microsoft's Video 1:
a disk as slow as the GS's wants few bytes, and its processor simple ones.  No
dot is a color below 16, so such a byte says what comes:
    a b m m          (a from 16) two colors; a set bit of m, 16 bits, is b
    1 c              one color
    2 8 colors m m   two for each 2x2 quarter, four bits of m to a quarter
    3 16 dots        as they are
    4 c n            n blocks of one color
Dots go in rows, and the first is bit 0.
"""
import pathlib
import struct
import sys

import numpy as np
from PIL import Image, ImageChops, ImageDraw, ImageFilter, ImageFont, ImageOps

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent / "mame_test"))
from cardpicture_check import load  # noqa: E402

W, H = 1280, 720
WORTH = 400                                 # an encoder's choice: see encode()
HERE = pathlib.Path(__file__).resolve().parent.parent / "src/userland/cardshow/pics"
SYSTEM = (0x000, 0xC00, 0x0C0, 0xCC0, 0x00E, 0xC0C, 0x0CC, 0xDDD,
          0x777, 0xF00, 0x0F0, 0xFF0, 0x55F, 0xF0F, 0x0FF, 0xFFF)
rng = np.random.default_rng(6502)


def rgb12(v):
    return (v >> 8 & 15) * 17, (v >> 4 & 15) * 17, (v & 15) * 17


# ---- colors -----------------------------------------------------------------

def choose(im, keep):
    """239 of the card's 4096 colors for im, `keep' (12-bit) among them."""
    a = np.asarray(im).reshape(-1, 3).astype(float)
    # Between two of the card's levels either may be wanted: dither, then count.
    q = np.clip(np.floor(a / 17 + rng.random(a.shape)), 0, 15).astype(int)
    n = np.bincount(q[:, 0] * 256 + q[:, 1] * 16 + q[:, 2], minlength=4096)
    v = np.arange(4096)
    sp = np.stack([(v >> 8) * .55, (v >> 4 & 15) * .77, (v & 15) * .40], 1)
    used = np.flatnonzero(n)
    weight = n[used] ** .6                   # small bright things count too
    chosen = [k for k in dict.fromkeys(keep)]
    dist = np.full(len(used), 1e9)
    for k in chosen + [0]:
        dist = np.minimum(dist, ((sp[used] - sp[k]) ** 2).sum(1))
    while len(chosen) < 239:
        i = int(np.argmax(dist * weight))
        if dist[i] <= 0:
            break
        chosen.append(int(used[i]))
        dist = np.minimum(dist, ((sp[used] - sp[used[i]]) ** 2).sum(1))
    return chosen


def write(name, rows, dots, colors, caption, at=(0, 0), previews=None):
    h, w = dots.shape
    pal = [*SYSTEM, 0, *colors]
    pal += [0] * (256 - len(pal))
    most = max(len(np.unique(r)) for r in dots)
    if caption:
        caption = f" {caption}.  {len(np.unique(dots))} colors, {most} on one line. "
    assert len(caption) < 100
    head = (b"FGXP" + struct.pack("<4H", w, h, *at)).ljust(16, b"\0")
    head = (head + caption.encode("ascii")).ljust(512, b"\0")
    head += b"".join(bytes((v & 255, v >> 8)) for v in pal)
    body = b"".join(struct.pack("<H", len(z)) + z for z in rows)
    (HERE / f"{name}.pic").write_bytes(head + body)
    shown = np.array([rgb12(v) for v in pal], np.uint8)[dots]
    assert load(name)[2].tobytes() == shown.tobytes()
    print(f"{name}: {w}x{h}, {len(np.unique(dots))} colors, {most} on one line, {1024 + len(body)} bytes")
    if previews:
        Image.fromarray(shown).save(previews / f"{name}.png")


# ---- the coding -------------------------------------------------------------

BAYER = (np.array([[0, 8, 2, 10], [12, 4, 14, 6], [3, 11, 1, 9], [15, 7, 13, 5]]) + .5) / 16
EYE = np.array((.55, .77, .40))              # how much each channel counts


def pairs(px, pal, near, bayer):
    """The best two colors for each group of dots (n, dots, 3), and which each
    dot has: a dot between the two is one or the other by an ordered dither."""
    n = len(px)
    axis = px - px.mean(1, keepdims=True)
    big = np.abs(axis @ np.array((.3, .59, .11)))
    far = px[np.arange(n), big.argmax(1)]
    side = ((px - far[:, None]) ** 2).sum(2) < ((px - 2 * px.mean(1)[:, None] + far[:, None]) ** 2).sum(2)
    cnt = np.maximum(side.sum(1), 1)[:, None]
    m0 = (px * side[..., None]).sum(1) / cnt
    m1 = (px * ~side[..., None]).sum(1) / np.maximum((~side).sum(1), 1)[:, None]
    c0 = ((m0[:, None] - pal) ** 2).sum(2).argpartition(near, 1)[:, :near]
    c1 = ((m1[:, None] - pal) ** 2).sum(2).argpartition(near, 1)[:, :near]
    best = np.full(n, 1e18)
    a, b = np.zeros(n, int), np.zeros(n, int)
    bits = np.zeros(px.shape[:2], bool)
    mean = px.mean(1)
    for i in range(near):
        for j in range(near):
            pa, pb = pal[c0[:, i]], pal[c1[:, j]]
            d = pb - pa
            t = ((px - pa[:, None]) * d[:, None]).sum(2) / np.maximum((d * d).sum(1), 1e-9)[:, None]
            on = t > bayer
            got = np.where(on[..., None], pb[:, None], pa[:, None])
            e = ((got - px) ** 2).sum((1, 2)) + 3 * px.shape[1] * ((got.mean(1) - mean) ** 2).sum(1)
            w = e < best
            best[w], a[w], b[w], bits[w] = e[w], c0[w, i], c1[w, j], on[w]
    return best, a, b, bits


def encode(im, colors, worth=WORTH):
    """The picture in 4x4 blocks, as Microsoft's Video 1 has them, and the dots
    they come to.  A block is the cheapest that does: a byte costs `worth'."""
    pal12 = [0, *colors]
    pal = np.array([rgb12(v) for v in pal12], float) * EYE
    a = np.asarray(im).astype(float)
    h, w, _ = a.shape
    assert h % 4 == 0 and w % 4 == 0
    px = (a * EYE).reshape(h // 4, 4, w // 4, 4, 3).swapaxes(1, 2).reshape(-1, 16, 3)
    n = len(px)
    cost = np.full((4, n), 1e18)
    # One color.
    d1 = np.zeros((n, len(pal)))
    for k in range(0, n, 4096):
        d1[k:k + 4096] = ((px[k:k + 4096].mean(1)[:, None] - pal) ** 2).sum(2)
    one = d1.argmin(1)
    cost[0] = ((px - pal[one][:, None]) ** 2).sum((1, 2)) + 3 * 16 * d1.min(1) + 2 * worth
    two = [x for x in zip(*(pairs(px[k:k + 4096], pal, 8, BAYER.ravel()) for k in range(0, n, 4096)))]
    e2, a2, b2, m2 = (np.concatenate(x) for x in two)
    cost[1] = e2 + 4 * worth
    quad = [[0, 1, 4, 5], [2, 3, 6, 7], [8, 9, 12, 13], [10, 11, 14, 15]]
    q = []
    for s in quad:
        x = list(zip(*(pairs(px[k:k + 4096][:, s], pal, 4, BAYER.ravel()[s]) for k in range(0, n, 4096))))
        q.append([np.concatenate(y) for y in x])
    cost[2] = sum(x[0] for x in q) + 11 * worth
    near = np.zeros((n, 16), int)
    e = np.zeros(n)
    for k in range(0, n, 2048):
        d = ((px[k:k + 2048, :, None] - pal) ** 2).sum(3)
        near[k:k + 2048] = d.argmin(2)
        e[k:k + 2048] = d.min(2).sum(1)
    cost[3] = e + 3 * 16 * ((pal[near].mean(1) - px.mean(1)) ** 2).sum(1) + 17 * worth
    how = cost.argmin(0)
    dots = np.zeros((n, 16), np.uint8)
    rows, across = [], w // 4
    bit = 1 << np.arange(16)
    for y in range(h // 4):
        z, x = bytearray(), 0
        while x < across:
            i = y * across + x
            x += 1
            if how[i] == 0 or how[i] == 1 and (a2[i] == b2[i] or not m2[i].any() or m2[i].all()):
                c = one[i] if how[i] == 0 else b2[i] if m2[i].all() else a2[i]
                dots[i] = c + 16
                run = 1
                while x < across and how[i + run] == 0 and one[i + run] == c and run < 255:
                    dots[i + run] = c + 16
                    run += 1
                    x += 1
                z += bytes((1, c + 16)) if run == 1 else bytes((4, c + 16, run))
            elif how[i] == 1:
                m = int((m2[i] * bit).sum())
                z += bytes((a2[i] + 16, b2[i] + 16, m & 255, m >> 8))
                dots[i] = np.where(m2[i], b2[i], a2[i]) + 16
            elif how[i] == 2:
                z.append(2)
                m = 0
                for k, (_, qa, qb, qm) in enumerate(q):
                    z += bytes((qa[i] + 16, qb[i] + 16))
                    m |= int((qm[i] * bit[:4]).sum()) << 4 * k
                    dots[i, quad[k]] = np.where(qm[i], qb[i], qa[i]) + 16
                z += struct.pack("<H", m)
            else:
                z.append(3)
                z += (near[i] + 16).astype(np.uint8).tobytes()
                dots[i] = near[i] + 16
        rows.append(bytes(z))
    dots = dots.reshape(h // 4, across, 4, 4).swapaxes(1, 2).reshape(h, w)
    return rows, dots


# ---- rendering --------------------------------------------------------------

def noise(w, h, cells, octaves=5, stretch=1.0):
    out = np.zeros((h, w))
    amp = total = 1.0
    for o in range(octaves):
        cx = max(2, int(cells * 2 ** o))
        cy = max(2, int(cells * 2 ** o * h / w * stretch))
        g = Image.fromarray((rng.random((cy + 1, cx + 1)) * 255).astype(np.uint8))
        out += amp * np.asarray(g.resize((w, h), Image.Resampling.BICUBIC)) / 255
        total += amp
        amp *= .5
    return (out - out.min()) / (out.max() - out.min())


def ramp(t, stops):
    xs = [s[0] for s in stops]
    return np.stack([np.interp(t, xs, [s[1][i] for s in stops]) for i in range(3)], -1)


def mix(a, b, k):
    return a + (np.asarray(b, float) - a) * k[..., None]


def picture(a):
    return Image.fromarray(np.clip(a, 0, 255).astype(np.uint8))


def ridge(w, base, height, cells, octaves=6):
    n = noise(w, 8, cells, octaves)[4]
    return base - height * (n - n.min()) / (n.max() - n.min())


def sunset():
    hz, sx, sy = 430, 800, 372
    y, x = np.mgrid[0:hz, 0:W].astype(float)
    r = np.hypot(x - sx, (y - sy) * 1.25)
    sky = ramp(y / hz, [(0, (18, 22, 74)), (.25, (62, 40, 122)), (.45, (138, 56, 132)),
                        (.65, (222, 88, 92)), (.82, (250, 146, 62)), (1, (255, 206, 104))])
    cool = ramp(y / hz, [(0, (8, 18, 60)), (.4, (36, 52, 120)), (.75, (120, 96, 150)),
                         (1, (214, 150, 140))])
    sky = mix(sky, cool, np.clip((np.abs(x - sx) - 160) / 900, 0, .9))
    sky = mix(sky, (255, 190, 84), np.exp(-r / 210) * .85)
    sky = mix(sky, (255, 240, 180), np.exp(-r / 70) * .9)
    stars = (rng.random((hz, W)) > .9992) * np.clip(1 - y / 190, 0, 1)
    sky = mix(sky, (255, 250, 235), np.clip(stars, 0, 1))
    # Clouds in long streaks, lit from under by the sun.
    n = noise(W, hz, 5, 7, 4.5)
    up = np.roll(n, 7, 0)
    c = np.clip((n - .50) * 4.2, 0, 1) * np.clip(y / 90, .15, 1) * np.clip((hz - y) / 60, 0, 1)
    lit = np.clip((n - up) * 7 + .45, 0, 1)
    near = np.exp(-r / 420)
    shade = mix(np.broadcast_to(np.array((70., 44., 104.)), sky.shape), (176, 70, 110), near)
    glow = mix(np.broadcast_to(np.array((236., 112., 120.)), sky.shape), (255, 206, 110), near)
    sky = mix(sky, shade + (glow - shade) * lit[..., None], c * .82)
    sky = mix(sky, (255, 252, 226), np.clip(47 - np.hypot(x - sx, y - sy), 0, 1))
    # Ridges, the far ones paler.
    for base, tall, cells, color in ((hz + 4, 92, 4, (176, 92, 118)), (hz + 4, 66, 6, (112, 58, 104)),
                                     (hz + 6, 44, 9, (58, 34, 78))):
        top = ridge(W, base, tall, cells)
        haze = np.clip(1 - np.abs(x - sx) / 520, 0, 1) * np.clip((y - top) / 60, 0, 1) * .55
        body = mix(np.broadcast_to(np.array(color, float), sky.shape), (255, 160, 92), haze)
        k = np.clip(y - top[None, :], 0, 1)
        sky = sky + (body - sky) * k[..., None]
    # The sea: the sky upside down, drawn out and broken by the waves.
    h2 = H - hz
    v, u = np.mgrid[0:h2, 0:W].astype(float)
    depth = v / h2
    wave = noise(W, h2, 10, 6, 9) - .5
    fine = noise(W, h2, 40, 4, 8) - .5
    amp = 4 + 60 * depth
    su = np.clip(u + (wave * 1.4 + fine) * amp, 0, W - 1).astype(int)
    sv = np.clip(hz - 1 - v * 1.25 - (wave + fine) * amp * 1.5, 0, hz - 1).astype(int)
    sea = sky[sv, su]
    track = np.exp(-((u - sx) / (34 + 190 * depth)) ** 2)
    bright = np.clip((sea.min(-1) - 120) / 60, 0, 1)
    sea = mix(sea * np.array((.78, .74, .86)), (14, 16, 54), .15 + .62 * depth)
    sea = mix(sea, (255, 206, 112), bright * (1 - depth) * .9)
    glint = np.clip((wave * 1.2 + fine * 1.5) * 5 - .1 + .5 * (1 - depth), 0, 1) * track
    sea = mix(sea, (255, 214, 128), glint * .95)
    im = picture(np.concatenate([sky, sea]))
    # A headland with pines in front, drawn at four times its size.
    z = 4
    m = Image.new("L", (W * z, H * z), 0)
    d = ImageDraw.Draw(m)
    land = ridge(W, 700, 46, 5) + np.clip(np.arange(W) - 240, 0, 900) * .11
    d.polygon([(0, H * z), *[(i * z, int(land[i] * z)) for i in range(W)], (W * z, H * z)], fill=255)
    for _ in range(46):
        px = int(abs(rng.normal(0, 210)))
        tall = rng.uniform(70, 235) * np.exp(-px / 420)
        foot = land[min(px, W - 1)] + 6
        d.polygon([((px - tall / 50) * z, foot * z), (px * z, (foot - tall * 1.06) * z),
                   ((px + tall / 50) * z, foot * z)], fill=255)
        t = .10
        while t < .97:
            half = tall * .20 * (1 - t) + .6
            yy = foot - tall * t
            for side in (-1, 1):
                reach = half * rng.uniform(.75, 1.2)
                d.polygon([(px * z, (yy - tall * .07) * z), (px * z, (yy + tall * .02) * z),
                           ((px + side * reach) * z, (yy + tall * .035) * z)], fill=255)
            t += .035
    m = m.resize((W, H), Image.Resampling.LANCZOS)
    im.paste((13, 9, 28), (0, 0, W, H), m)
    # A sail against the light.
    d = ImageDraw.Draw(im)
    d.polygon([(968, 400), (968, 452), (944, 452)], fill=(40, 22, 52))
    d.polygon([(971, 408), (971, 452), (990, 452)], fill=(60, 30, 62))
    d.polygon([(940, 455), (996, 455), (986, 463), (948, 463)], fill=(24, 14, 36))
    return im


def photo(path, box):
    im = Image.open(path).convert("RGB").crop(box)
    return im.resize((W, H), Image.Resampling.LANCZOS)


def font(n):
    return ImageFont.load_default(n)         # Pillow's own: Aileron, CC0


def shadow(im, box, radius, blur, dark, drop=8):
    x0, y0, x1, y1 = box
    m = Image.new("L", im.size, 0)
    ImageDraw.Draw(m).rounded_rectangle((x0, y0 + drop, x1, y1 + drop), radius, fill=dark)
    im.paste((0, 0, 0), (0, 0), m.filter(ImageFilter.GaussianBlur(blur)))


def rounded(size, radius, corners=(True,) * 4):
    z = 4
    m = Image.new("L", (size[0] * z, size[1] * z), 0)
    ImageDraw.Draw(m).rounded_rectangle((0, 0, size[0] * z - 1, size[1] * z - 1), radius * z, 255, corners=corners)
    return m.resize(size, Image.Resampling.LANCZOS)


def gradient(size, top, bottom):
    t = np.linspace(0, 1, size[1])[:, None].repeat(size[0], 1)
    return picture(ramp(t, [(0, top), (1, bottom)]))


BAR = 26


def frame(inner, title, theme, front=True, radius=9):
    """inner with a title bar and a border, and its shape."""
    w, h = inner.width + 2, inner.height + BAR + 1
    dark = theme == "dark"
    im = Image.new("RGB", (w, h), (17, 17, 34) if dark else (136, 136, 153))
    top, low = (((68, 68, 102), (34, 34, 68)) if front else ((51, 51, 68), (34, 34, 51))) if dark else \
        (((255, 255, 255), (204, 204, 221)) if front else ((238, 238, 238), (221, 221, 221)))
    im.paste(gradient((w - 2, BAR - 1), top, low), (1, 1))
    im.paste(inner, (1, BAR))
    d = ImageDraw.Draw(im)
    z = 4
    dots = Image.new("L", (64 * z, BAR * z), 0)
    for i, c in enumerate(((255, 85, 85), (255, 187, 51), (51, 204, 85))):
        m = dots.copy()
        ImageDraw.Draw(m).ellipse(((10 + i * 18) * z, 7 * z, (22 + i * 18) * z, 19 * z), fill=255)
        m = m.resize((64, BAR), Image.Resampling.LANCZOS)
        im.paste(c if front else (136, 136, 153), (0, 0, 64, BAR), m)
    ink = (238, 238, 255) if dark else (34, 34, 51)
    if not front:
        ink = (136, 136, 170)
    d.text((w // 2, BAR // 2), title, ink, font(14), "mm")
    return im, rounded((w, h), radius)


def place(im, win, x, y):
    body, shape = win
    shadow(im, (x, y, x + body.width, y + body.height), 9, 14, 150)
    im.paste(body, (x, y), shape)


def icon(kind, n=48):
    z = 4
    im = Image.new("RGBA", (n * z, n * z), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)

    def p(*v):
        return tuple(int(c * n * z / 48) for c in v)

    base = {"folder": None, "term": ((34, 34, 51), (17, 17, 17)), "paint": ((255, 238, 221), (255, 187, 136)),
            "pic": ((136, 204, 255), (51, 102, 204)), "clock": ((255, 255, 255), (204, 204, 221)),
            "calc": ((102, 102, 119), (51, 51, 68)), "note": ((255, 238, 136), (255, 204, 68)),
            "chip": ((68, 204, 153), (17, 119, 102)), "disk": ((221, 221, 238), (153, 153, 170))}[kind]
    if base:
        g = gradient((n * z, n * z), *base).convert("RGBA")
        m = Image.new("L", im.size, 0)
        ImageDraw.Draw(m).rounded_rectangle(p(2, 2, 46, 46), p(10)[0], 255)
        im.paste(g, (0, 0), m)
    if kind == "folder":
        d.rounded_rectangle(p(3, 8, 24, 24), p(4)[0], (51, 119, 204))
        d.rounded_rectangle(p(3, 13, 45, 41), p(4)[0], (85, 170, 238))
        d.rectangle(p(3, 18, 45, 20), (119, 204, 255))
    elif kind == "term":
        d.line([p(11, 15), p(20, 23), p(11, 31)], (85, 255, 119), p(3.4)[0], "curve")
        d.line([p(23, 33), p(36, 33)], (85, 255, 119), p(3.4)[0])
    elif kind == "paint":
        d.ellipse(p(9, 11, 39, 37), (153, 102, 51))
        for a, b, c in ((15, 19, (255, 51, 51)), (23, 15, (255, 221, 51)), (31, 19, (51, 204, 85)), (32, 27, (51, 119, 255))):
            d.ellipse(p(a - 3, b - 3, a + 3, b + 3), c)
        d.ellipse(p(17, 26, 25, 33), (255, 221, 187))
    elif kind == "pic":
        d.ellipse(p(30, 9, 39, 18), (255, 238, 136))
        d.polygon([p(5, 40), p(18, 19), p(28, 33), p(33, 27), p(43, 40)], (34, 119, 85))
    elif kind == "clock":
        d.ellipse(p(8, 8, 40, 40), (255, 255, 255), (51, 51, 68), p(2)[0])
        d.line([p(24, 24), p(24, 13)], (51, 51, 68), p(2.6)[0])
        d.line([p(24, 24), p(32, 28)], (221, 51, 51), p(2)[0])
    elif kind == "calc":
        d.rectangle(p(10, 9, 38, 17), (187, 238, 204))
        for i in range(12):
            a, b = 10 + i % 4 * 7.4, 21 + i // 4 * 6.6
            d.rectangle(p(a, b, a + 5.4, b + 4.6), (255, 153, 51) if i % 4 == 3 else (238, 238, 238))
    elif kind == "note":
        for i in range(5):
            d.line([p(10, 13 + i * 6), p(38 if i < 4 else 26, 13 + i * 6)], (153, 119, 34), p(1.6)[0])
    elif kind == "chip":
        d.rectangle(p(14, 14, 34, 34), (17, 34, 34))
        for i in range(4):
            c = 16.5 + i * 5
            for q in ((c, 9, c + 2, 13), (c, 35, c + 2, 39), (9, c, 13, c + 2), (35, c, 39, c + 2)):
                d.rectangle(p(*q), (238, 238, 187))
    elif kind == "disk":
        d.rectangle(p(13, 5, 35, 19), (102, 102, 119))
        d.rectangle(p(27, 7, 32, 17), (221, 221, 238))
        d.rectangle(p(11, 25, 37, 43), (255, 255, 255))
        d.line([p(14, 31), p(34, 31)], (221, 85, 85), p(1.6)[0])
        d.line([p(14, 36), p(34, 36)], (170, 170, 187), p(1.6)[0])
    return im.resize((n, n), Image.Resampling.LANCZOS)


def put(im, ic, x, y):
    im.paste(ic, (x, y), ic)


def menubar(im, words, right, theme):
    dark = theme == "dark"
    im.paste(gradient((W, 24), *(((51, 51, 85), (34, 34, 51)) if dark else ((255, 255, 255), (221, 221, 238)))), (0, 0))
    d = ImageDraw.Draw(im)
    d.line([(0, 24), (W, 24)], (17, 17, 34) if dark else (136, 136, 153))
    ink = (238, 238, 255) if dark else (34, 34, 51)
    x = 16
    for i, s in enumerate(words):
        d.text((x, 12), s, (255, 187, 51) if i == 0 and dark else ink, font(15), "lm")
        x += int(d.textlength(s, font(15))) + 24
    d.text((W - 14, 12), right, ink, font(15), "rm")


def dock(im, kinds, theme):
    n, gap = 48, 12
    w = len(kinds) * (n + gap) + gap
    x, y = (W - w) // 2, H - n - 22
    box = im.crop((x, y, x + w, y + n + 14)).filter(ImageFilter.GaussianBlur(8))
    tint = Image.new("RGB", box.size, (34, 34, 68) if theme == "dark" else (255, 255, 255))
    shadow(im, (x, y, x + w, y + n + 14), 14, 8, 110, 4)
    im.paste(Image.blend(box, tint, .5), (x, y), rounded(box.size, 14))
    for i, k in enumerate(kinds):
        put(im, icon(k, n), x + gap + i * (n + gap), y + 7)


def files(rows, w, h, theme):
    dark = theme == "dark"
    im = Image.new("RGB", (w, h), (34, 34, 51) if dark else (255, 255, 255))
    d = ImageDraw.Draw(im)
    for i, (kind, name) in enumerate(rows):
        x, y = 20 + i % 4 * ((w - 20) // 4), 16 + i // 4 * 82
        put(im, icon(kind, 44), x + 12, y)
        d.text((x + 34, y + 56), name, (221, 221, 238) if dark else (34, 34, 51), font(13), "mm")
    d.rectangle((0, h - 22, w, h), (51, 51, 68) if dark else (238, 238, 238))
    d.text((10, h - 11), f"{len(rows)} items, 10 MB free", (170, 170, 204) if dark else (102, 102, 119), font(12), "lm")
    return im


def desk_night(cliffs):
    """A dark desktop: fgxdash in a terminal, files, and a picture to drag."""
    y, x = np.mgrid[0:H, 0:W].astype(float)
    a = ramp(y / H, [(0, (6, 10, 40)), (.5, (20, 40, 92)), (1, (46, 30, 92))])
    n = noise(W, H, 3, 5, 1)
    for mid, wide, color, k in ((190, 90, (34, 221, 153), .75), (270, 120, (51, 136, 238), .6), (350, 90, (187, 68, 221), .55)):
        band = mid + 90 * np.sin(x / 210 + mid) + 130 * (n - .5)
        g = np.where(y < band, np.exp((y - band) / wide), np.exp(-(y - band) / (wide / 5)))
        rays = .65 + .35 * noise(W, 8, 60, 3)[4][None, :]
        a = mix(a, color, np.clip(g * rays * k, 0, 1))
    stars = (rng.random((H, W)) > .9988) * np.clip(1 - y / 420, 0, 1)
    a = mix(a, (255, 255, 255), stars)
    for base, tall, cells, c in ((700, 210, 4, (24, 26, 66)), (760, 190, 6, (12, 12, 36))):
        top = ridge(W, base, tall, cells)
        k = np.clip(y - top[None, :], 0, 1)
        a = a + (np.array(c, float) - a) * k[..., None]
    im = picture(a)
    menubar(im, ["FGX", "File", "Edit", "View", "Window", "Help"], "Sat Dec 12   8:06 AM", "dark")
    put(im, icon("disk"), 1204, 44)
    ImageDraw.Draw(im).text((1228, 102), "fgxroot", (255, 255, 255), font(13), "mm")
    place(im, frame(files([("folder", "bin"), ("folder", "etc"), ("folder", "usr"), ("folder", "home"),
                           ("pic", "sunset"), ("pic", "cliffs"), ("note", "notes"), ("chip", "a2fpga")],
                          430, 206, "dark"), "/ - Files", "dark", False), 730, 66)
    term = Image.open(HERE / "dash.png").convert("RGB")
    place(im, frame(term, "root@fgx: fgxdash", "dark"), 40, 56)
    dock(im, ["folder", "term", "paint", "pic", "calc", "clock", "note", "chip"], "dark")
    inner = cliffs.resize((482, 273), Image.Resampling.LANCZOS)
    return im, frame(inner, "cliffs - Pictures", "dark")[0]


def desk_day(sunset_im):
    """A light desktop: a paint program, a shell, a calculator, a clock."""
    y, x = np.mgrid[0:H, 0:W].astype(float)
    a = ramp((x * .35 + y) / (W * .35 + H), [(0, (170, 221, 255)), (.45, (136, 170, 238)), (1, (221, 170, 221))])
    for i in range(7):
        line = 250 + i * 78 + 70 * np.sin(x / (230 + i * 22) + i * .9) + 34 * np.sin(x / 97 + i * 2)
        k = np.clip((y - line) / 3, 0, 1) * np.exp(-np.clip(y - line, 0, None) / 150)
        a = mix(a, ((255, 255, 255), (102, 204, 221), (119, 136, 238), (255, 187, 204))[i % 4], k * .45)
    im = picture(a)
    menubar(im, ["FGX", "File", "Edit", "Image", "Layer", "Window"], "Sat Dec 12   8:06 AM", "light")
    put(im, icon("disk"), 1204, 44)
    ImageDraw.Draw(im).text((1228, 102), "fgxroot", (34, 34, 51), font(13), "mm")
    # The paint program: tools, the canvas, the colors.
    w, h = 700, 452
    p = Image.new("RGB", (w, h), (221, 221, 238))
    d = ImageDraw.Draw(p)
    canvas = sunset_im.resize((616, 346), Image.Resampling.LANCZOS)
    p.paste(canvas, (72, 12))
    d.rectangle((71, 11, 688, 358), outline=(136, 136, 153))
    for i in range(14):
        bx, by = 10 + i % 2 * 28, 12 + i // 2 * 28
        d.rounded_rectangle((bx, by, bx + 24, by + 24), 4, (102, 153, 238) if i == 4 else (255, 255, 255), (170, 170, 187))
        ink, q = (34, 34, 51), (bx + 5, by + 5, bx + 19, by + 19)
        if i == 0: d.rectangle(q, outline=ink)
        elif i == 1: d.ellipse(q, outline=ink)
        elif i == 2: d.line(q, ink, 2)
        elif i == 3: d.arc(q, 180, 60, ink, 2)
        elif i == 4: d.line((bx + 18, by + 5, bx + 9, by + 15), (255, 255, 255), 3); d.ellipse((bx + 5, by + 14, bx + 11, by + 20), (255, 255, 255))
        elif i == 5: d.rounded_rectangle((bx + 5, by + 9, bx + 19, by + 16), 2, (255, 170, 187), ink)
        elif i == 6: d.text((bx + 12, by + 12), "A", ink, font(17), "mm")
        elif i == 7: d.ellipse((bx + 5, by + 5, bx + 15, by + 15), outline=ink, width=2); d.line((bx + 14, by + 14, bx + 19, by + 19), ink, 3)
        elif i == 8: d.polygon([(bx + 12, by + 4), (bx + 20, by + 12), (bx + 12, by + 20), (bx + 4, by + 12)], outline=ink)
        elif i == 9: d.rectangle(q, (102, 102, 119))
        elif i == 10: d.ellipse(q, (102, 102, 119))
        elif i == 11: d.polygon([(bx + 12, by + 5), (bx + 19, by + 19), (bx + 5, by + 19)], outline=ink)
        elif i == 12: [d.point((bx + 5 + int(a1), by + 5 + int(b1)), ink) for a1, b1 in rng.random((46, 2)) * 15]
        else: d.line([(bx + 5, by + 15), (bx + 10, by + 7), (bx + 14, by + 16), (bx + 19, by + 8)], ink, 2)
    d.rectangle((10, 222, 62, 274), (255, 255, 255), (136, 136, 153))
    d.rectangle((16, 228, 44, 256), (255, 136, 68), (34, 34, 51))
    for r in range(4):                       # a map of the colors
        for c in range(44):
            hue = c / 44 * 6
            v = np.clip([abs(hue - 3) - 1, 2 - abs(hue - 2), 2 - abs(hue - 4)], 0, 1)
            v = v * (.5 + .5 * min(1, (r + 1) / 2.5)) + max(0, (r - 2) * .33) * (1 - v)
            d.rectangle((72 + c * 14, 368 + r * 15, 84 + c * 14, 381 + r * 15), tuple(int(round(q * 15)) * 17 for q in v))
    d.text((72, 441), "sunset   1280 x 720   239 of 4096 colors", (68, 68, 85), font(13), "lm")
    place(im, frame(p, "sunset - Paint", "light"), 36, 48)
    # A clock.
    z, c = 4, Image.new("RGB", (190 * 4, 190 * 4), (238, 238, 255))
    d = ImageDraw.Draw(c)
    d.ellipse((12 * z, 12 * z, 178 * z, 178 * z), (255, 255, 255), (68, 85, 136), 5 * z)
    for i in range(60):
        t = i * np.pi / 30
        r0 = 66 if i % 5 == 0 else 72
        d.line([((95 + r0 * np.sin(t)) * z, (95 - r0 * np.cos(t)) * z), ((95 + 76 * np.sin(t)) * z, (95 - 76 * np.cos(t)) * z)],
               (51, 51, 85), (3 if i % 5 == 0 else 1) * z)
    for t, r0, wd, col in ((8.1 / 12, 42, 6, (34, 34, 51)), (6 / 60, 62, 4, (34, 34, 51)), (35 / 60, 68, 2, (221, 51, 51))):
        t *= 2 * np.pi
        d.line([(95 * z, 95 * z), ((95 + r0 * np.sin(t)) * z, (95 - r0 * np.cos(t)) * z)], col, wd * z)
    d.ellipse((90 * z, 90 * z, 100 * z, 100 * z), (221, 51, 51))
    place(im, frame(c.resize((190, 190), Image.Resampling.LANCZOS), "Clock", "light", False), 980, 60)
    # A calculator.
    k = gradient((200, 232), (102, 102, 119), (51, 51, 68))
    d = ImageDraw.Draw(k)
    d.rounded_rectangle((10, 10, 190, 50), 5, (187, 221, 187), (34, 34, 34))
    d.text((184, 31), "65816", (17, 34, 17), font(26), "rm")
    for i, s in enumerate("7 8 9 / 4 5 6 x 1 2 3 - 0 . = +".split()):
        bx, by = 10 + i % 4 * 46, 60 + i // 4 * 42
        hot = i % 4 == 3 or s == "="
        d.rounded_rectangle((bx, by, bx + 41, by + 36), 6, (255, 153, 51) if hot else (238, 238, 238), (34, 34, 51))
        d.text((bx + 21, by + 18), s, (255, 255, 255) if hot else (34, 34, 51), font(19), "mm")
    place(im, frame(k, "Calculator", "light", False), 770, 60)
    dock(im, ["folder", "term", "paint", "pic", "calc", "clock", "note", "chip"], "light")
    sh = Image.open(HERE / "shell.png").convert("RGB").crop((0, 0, 562, 257))
    return im, frame(sh, "root@fgx: tcsh", "light")[0]


def caption_woz(im):
    """The name under him, on a strip that darkens the foot of the picture."""
    k = np.zeros((H, W))
    k[H - 130:] = np.linspace(0, .85, 130)[:, None]
    im = picture(mix(np.asarray(im).astype(float), (0, 0, 0), k))
    ImageDraw.Draw(im).text((W // 2, H - 44), "wzo", (255, 255, 255), font(64), "mm")
    return im


def main(photos, previews=None):
    photos = pathlib.Path(photos)
    previews = previews and pathlib.Path(previews)
    sun = sunset()
    cliffs = photo(photos / "cliffs.png", (0, 20, 2000, 1145))
    woz = Image.open(photos / "woz.jpg").convert("RGB").crop((0, 130, 1280, 850))
    for name, im, words in (
            ("sunset", sun, "Sunset"),
            ("cliffs", cliffs, "Cosmic Cliffs: NASA, ESA, CSA, STScI"),
            ("spring", photo(photos / "spring.jpg", (0, 150, 2000, 1275)),
             "Grand Prismatic Spring: National Park Service"),
            ("wzo", caption_woz(woz), "Photo: Al Luckow")):
        colors = choose(im, ())
        write(name, *encode(im, colors), colors, words, previews=previews)
    flat = [0x112, 0x222, 0x223, 0x334, 0x335, 0xFFF, 0xEEF, 0xDDE, 0x889, 0xCCD, 0xEEE, 0xF55, 0xFB3, 0x3C5]
    for name, (im, win), at in (("night", desk_night(cliffs), (720, 330)),
                                ("day", desk_day(sun), (640, 330))):
        both = Image.new("RGB", (W, H + win.height))
        both.paste(im, (0, 0))
        both.paste(win, (0, H))
        term = Image.open(HERE / ("dash.png" if name == "night" else "shell.png")).convert("RGB")
        keep = flat + [(r // 17 << 8) + (g // 17 << 4) + b // 17 for _, (r, g, b) in term.getcolors()]
        colors = choose(both, keep)
        write(name, *encode(im, colors), colors, "", previews=previews)
        write(name + "win", *encode(win, colors), colors, "", at, previews)


if __name__ == "__main__":
    if len(sys.argv) not in (2, 3):
        sys.exit(__doc__)
    main(*sys.argv[1:])
