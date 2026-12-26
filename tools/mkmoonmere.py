#!/usr/bin/env python3
# SPDX-License-Identifier: BSD-2-Clause
# SPDX-FileCopyrightText: Copyright (c) 2026 flux and the FGX contributors
"""mkmoonmere -- moonmere(1)'s pictures, story and music, one file.

    tools/mkmoonmere.py [-w music.wav] [-p previews] [out]

Everything is drawn and composed here; there is no other source.  cardplay.py
describes the file.  An eighth note is 14 ticks and a bar, of six, 84, so the 48
bars are 4,032 ticks: four scenes of twelve bars.  Each is built on the card's
rows' effects: a lake that mirrors and ripples, meadows in perspective, a cave
whose air shimmers, and the lake again as its sky turns to day.
"""
import math
import pathlib
import struct
import sys

import numpy as np
from PIL import Image, ImageDraw, ImageFilter

import cardplay
from cardplay import (A as LA, ACROSS, B as LB, C as LC, CELLREG, DOWN, FADE, LAYERS, LINES, NOTE, PAN, PHASE, SS, Doc,
                      Model, Show, Sound, bayer, glow, noise, saw, shade, square)

ROOT = pathlib.Path(__file__).resolve().parent.parent
E8 = 14
BAR = 6 * E8
SCENE = 12 * BAR
TICKS = 4 * SCENE
SHORE = 232                     # the row the water begins at
rng = np.random.default_rng(1066)

# ----------------------------------------------------------------- palette ---
GRAY, NIGHT, BLUE, CYAN, JADE, GREEN, GOLD, ORANGE = range(8)
RED, ROSE, PURPLE, WOOD, FIRE, ICE, PINK, STONE = range(8, 16)
STOPS = {
    GRAY: [(0, 0, 0), (120, 120, 126), (255, 255, 255)],
    NIGHT: [(2, 2, 10), (28, 30, 66), (92, 104, 160)],
    BLUE: [(4, 8, 30), (30, 70, 150), (170, 215, 255)],
    CYAN: [(0, 14, 28), (0, 150, 180), (215, 255, 255)],
    JADE: [(0, 18, 14), (10, 140, 96), (200, 255, 200)],
    GREEN: [(4, 16, 8), (50, 120, 50), (215, 240, 140)],
    GOLD: [(30, 16, 0), (215, 155, 35), (255, 248, 200)],
    ORANGE: [(26, 6, 0), (225, 100, 20), (255, 225, 170)],
    RED: [(24, 0, 4), (190, 30, 40), (255, 200, 190)],
    ROSE: [(26, 4, 22), (205, 70, 130), (255, 215, 235)],
    PURPLE: [(10, 6, 30), (88, 70, 150), (215, 205, 250)],
    WOOD: [(16, 8, 4), (128, 80, 44), (245, 210, 160)],
    FIRE: [(40, 0, 0), (220, 40, 0), (255, 170, 20), (255, 255, 220)],
    ICE: [(8, 12, 40), (110, 140, 200), (235, 240, 255), (255, 255, 250)],
    PINK: [(20, 6, 30), (190, 100, 150), (255, 220, 205)],
    STONE: [(10, 10, 20), (100, 98, 120), (238, 226, 214)],
}
PAL = cardplay.palette(STOPS)
SHOW = Show(TICKS, PAL, wide=True, shadow=(10, 40), shore=SHORE, step=9, needs=1)


# ----------------------------------------------------------------- the lake ---
def paste(dst, src, x, y):
    h, w = src.shape
    for dx in (-dst.shape[1], 0, dst.shape[1]):          # round the edges
        x0, x1 = max(0, x + dx), min(dst.shape[1], x + dx + w)
        y0, y1 = max(0, y), min(dst.shape[0], y + h)
        if x0 < x1 and y0 < y1:
            s = src[y0 - y:y1 - y, x0 - x - dx:x1 - x - dx]
            d = dst[y0:y1, x0:x1]
            d[s > 0] = s[s > 0]


def moon(r=38):
    n = 2 * r + 2
    y, x = np.mgrid[0:n, 0:n] - r - .5
    d = np.hypot(x, y) / r
    seas = sum(np.exp(-((x - a) ** 2 + (y - b) ** 2) / c) for a, b, c in
               ((-12, -10, 120), (6, -16, 60), (12, 4, 150), (-8, 14, 90), (-20, 4, 40)))
    lev = 14.5 - 5 * np.clip(seas, 0, 1) - 3 * d ** 4 - 1.2 * (noise(n, n, 6, 3)[:n, :n] - .5)
    return shade(lev, np.full((n, n), ICE), d < 1, .6)


def ridge(h, w, base, rise, seed, hue, light, dark, snow=None):
    """A line of mountains, the same at both ends, lit from the moon's side."""
    x = np.arange(w)
    r = np.random.default_rng(seed)
    top = np.zeros(w)
    for k in range(1, 40):
        a = r.normal() / k ** 1.05
        top += a * np.abs(np.sin((x / w * k + r.random()) * math.pi)) if k < 9 else a * .7 * np.sin(
            (x / w * k + r.random()) * 2 * math.pi)
    top = (top - top.min()) / (top.max() - top.min())
    line = base - 8 - rise * top
    y = np.mgrid[0:h, 0:w][0]
    depth = y - line
    slope = np.gradient(np.convolve(np.pad(line, 6, "wrap"), np.ones(5) / 5, "same"))[6:-6]
    face = noise(h - h % 4 + 4, w, 4, seed + 1, 8)[:h] * .6 + noise(h - h % 16 + 16, w, 16, seed + 2, 24)[:h] * .8
    lit = np.clip(.5 + slope * .5 + (face - .7) * 1.1, 0, 1)
    lev = dark + (light - dark) * lit - np.clip(depth / rise, 0, 1) * 1.5
    hu = np.full((h, w), hue)
    if snow is not None:
        cap = (depth < 6 + 20 * face * top) & (top > .45)
        hu = np.where(cap, ICE, hu)
        lev = np.where(cap, 5 + 7 * lit, lev)
    return shade(np.clip(lev, 1, 14), hu, (depth >= 0) & (y < base), .8)


def castle():
    """On its rock, 260 x 176, the windows lit."""
    m = Model(256, 176)
    Y = lambda y: y - 88
    win = lambda x, y, w=1.7, h=3.4: m.poly([(x - w, Y(y) + h), (x - w, Y(y) - h + 1), (x, Y(y) - h - 1.5), (x + w, Y(y) - h + 1),
                                             (x + w, Y(y) + h)], 40, GOLD, 13, .3, glow=True)

    def wall(x0, x1, top, bottom, high, tone=8.5):
        m.poly([(x0, Y(top)), (x1, Y(top)), (x1, Y(bottom)), (x0, Y(bottom))], high, STONE, tone, 1.2)
        for x in np.arange(x0, x1 - 1, 5):               # merlons
            m.poly([(x, Y(top) - 3.5), (x + 3, Y(top) - 3.5), (x + 3, Y(top) + 1), (x, Y(top) + 1)], high + .6, STONE, tone + 1, .5)

    def tower(x, r, top, bottom, high, roof, hue=PURPLE):
        m.poly([(x - r, Y(top)), (x + r, Y(top)), (x + r, Y(bottom)), (x - r, Y(bottom))], high, STONE, 9.5, r * .9)
        m.poly([(x - r - 1.6, Y(top) - 1), (x + r + 1.6, Y(top) - 1), (x + r + 1.6, Y(top) + 3), (x - r - 1.6, Y(top) + 3)],
               high + 2, STONE, 11, 1.2)
        if roof:
            m.poly([(x, Y(top) - roof), (x + r + 2.6, Y(top) - .5), (x - r - 2.6, Y(top) - .5)], high + 3, hue, 9.5, r * .8)
            m.poly([(x, Y(top) - roof - 9), (x + 6, Y(top) - roof - 7), (x, Y(top) - roof - 4.5)], high + 3, RED, 11, .3)
            m.poly([(x - .5, Y(top) - roof - 9), (x + .5, Y(top) - roof - 9), (x + .5, Y(top) - roof + 2), (x - .5, Y(top) - roof + 2)],
                   high + 3, GRAY, 9, .2)
    r = np.random.default_rng(4)                         # the rock
    pts = [(-126, Y(176)), (-118, Y(158)), (-92, Y(150)), (-80, Y(136)), (-52, Y(130)), (40, Y(128)), (66, Y(134)),
           (86, Y(150)), (112, Y(156)), (126, Y(176))]
    m.poly(pts, 6, NIGHT, 10, 5)
    for _ in range(26):
        x, y = r.uniform(-100, 100), r.uniform(150, 174)
        s = r.uniform(4, 10)
        m.poly([(x - s, Y(y) + s * .6), (x - s * .3, Y(y) - s * .6), (x + s * .6, Y(y) - s * .3), (x + s, Y(y) + s * .6)],
               8, NIGHT, 12, 2)
    tower(-58, 7, 92, 140, 12, 22)
    tower(58, 7, 96, 140, 12, 20)
    wall(-60, 60, 112, 142, 10, 8)
    tower(-32, 9, 66, 136, 16, 30)
    tower(34, 8, 74, 136, 16, 26)
    wall(-30, 34, 92, 138, 14, 9)
    tower(0, 13, 44, 136, 22, 38)
    tower(17, 5.5, 34, 80, 24, 20)
    tower(-88, 6, 118, 156, 10, 16)
    wall(-90, -58, 130, 156, 8, 7.5)
    m.poly([(-7, Y(140)), (-7, Y(126)), (0, Y(120)), (7, Y(126)), (7, Y(140))], 26, WOOD, 7, 1)     # the gate
    for x, y in ((0, 58), (-5, 74), (5, 74), (0, 92), (17, 46), (-32, 80), (-32, 98), (34, 88), (34, 104), (-58, 104), (58, 108),
                 (-18, 106), (18, 108), (-88, 130), (-45, 124), (46, 124)):
        win(x, y)
    return m.draw()


def far_side(dawn):
    """The far shore, 768 x 232, the sky left clear for the rows' colors."""
    H, W = 252, 768                                      # 9 cells down
    a = np.zeros((H, W), np.uint8)
    base = SHORE
    if not dawn:
        r = np.random.default_rng(12)
        for _ in range(150):
            y, x = int(r.integers(2, 150)), int(r.integers(0, W))
            a[y, x] = (ICE if r.random() < .7 else GOLD) * 16 + int(r.integers(5, 14))
        paste(a, moon(), 470, 26)
    paste(a, ridge(H, W, base, 118, 5, PURPLE, 7, 2.8, True), 0, 0)
    paste(a, ridge(H, W, base, 58, 9, NIGHT, 9, 3), 0, 0)
    paste(a, castle(), 150, base - 172)
    rr = np.random.default_rng(6)                        # woods along the water
    for _ in range(230):
        x = int(rr.integers(0, W))
        if 176 < x < 380:
            continue
        paste(a, pine(int(rr.integers(12, 30)), NIGHT, 4, int(rr.integers(99))), x,
              base - int(rr.integers(10, 27)))
    a[base:] = 0
    return a


def pine(h, hue, tone, seed=0):
    r = np.random.default_rng(seed)
    w = max(6, h * 9 // 20 * 2)
    y, x = np.mgrid[0:h, 0:w]
    t = y / h
    tier = (t * h / max(4, h / 5)) % 1
    half = w / 2 * (.12 + .78 * t) * (.6 + .4 * tier)
    d = np.abs(x - w / 2 + .5)
    lev = tone + 2.4 * (x < w / 2) - 2.2 * tier + r.normal(0, .5, (h, w))
    return shade(np.clip(lev, 1, 14), np.full((h, w), hue), d < half, .5)


def water():
    """The light on the water, 192 across: streaks, longer and farther apart near us."""
    H, W = 140, 192
    a = np.zeros((H, W), np.uint8)
    r = np.random.default_rng(8)
    y = 0.0
    while y < H - 1:
        near = y / H
        for _ in range(int(9 - 4 * near)):
            x, n = int(r.integers(0, W)), int(6 + 34 * near * r.random() + 8 * r.random())
            thick = 1 + int(2.2 * near * r.random())
            s = int(3 + 6 * r.random() * (1 - .3 * near))
            for k in range(n):
                edge = min(k, n - 1 - k)
                for q in range(thick if edge > 2 else 1):
                    if int(y) + q < H:
                        a[int(y) + q, (x + k) % W] = BLUE * 16 + max(2, s - (edge < 2) * 2)
        y += 1 + 3.2 * near
    body = shade(np.full((H, W), 4.0) + 2 * noise(H, W, 14, 2, 24), np.full((H, W), BLUE), bayer(H, W) < .42, .9)
    return np.where(a > 0, a, body)


def near_trees():
    """What stands on our side of the lake: trunks, boughs and reeds, 768 across."""
    H, W = 364, 768
    a = np.zeros((H, W), np.uint8)
    r = np.random.default_rng(21)
    ys = np.mgrid[0:H, 0:W][0]
    ground = 344 - 10 * noise(H, W, 26, 4, 96)[0] * 2
    grass = noise(H, W, 4, 5, 3)
    paste(a, shade(2 + 2.4 * grass, np.full((H, W), NIGHT), ys > ground + 6 * grass, .8), 0, 0)
    for x0, high, lean in ((40, 350, 14), (700, 360, -18)):
        im = Image.new("L", (3 * W, H))                  # room to reach over the edges
        d = ImageDraw.Draw(im)
        x0 += W
        px = x0
        for k in range(30):
            y = 356 - k * high / 30
            x = x0 + lean * math.sin(k / 9) * 2
            wd = 13 - k * .34
            d.line([(px, y + high / 30 + 1), (x, y)], fill=255, width=max(2, int(wd)))
            if k > 9 and k % 2 == 0:                     # boughs, with leaves in clumps
                side = 1 if k % 4 else -1
                bx, by = x, y
                for j in range(12):
                    nx, ny = bx + side * 5.5, by - 2.4 + j * .5
                    d.line([(bx, by), (nx, ny)], fill=255, width=max(1, 4 - j // 3))
                    bx, by = nx, ny
                    if j > 2:
                        for _ in range(5):
                            q = r.uniform(2, 6.5)
                            ex, ey = bx + r.normal(0, 6), by + r.normal(0, 5)
                            d.ellipse([ex - q, ey - q * .8, ex + q, ey + q * .8], fill=255)
            px = x
        m = (np.asarray(im) > 0).reshape(H, 3, W).any(1)
        paste(a, shade(2.2 + 2.2 * noise(H, W, 4, 31, 4), np.full((H, W), NIGHT), m, .8), 0, 0)
    for _ in range(90):                                  # reeds
        x, h = int(r.integers(0, W)), int(r.integers(14, 52))
        bend = r.normal(0, 5)
        for k in range(h):
            xx = int(x + bend * (k / h) ** 2) % W
            yy = 352 - k
            a[yy, xx] = NIGHT * 16 + 3 + (k > h * .6)
            if h > 34 and k > h - 9:
                a[yy, (xx + 1) % W] = a[yy, xx] = WOOD * 16 + 4
    return a


# --------------------------------------------------------------- the meadows ---
HORIZON = 212


def strips():
    """The meadow's rows in strips, deeper the nearer: a strip moves as one, so
    that what grows in it keeps its shape."""
    out, y, deep = [], HORIZON + 5, 3.0
    while y < 360:
        out.append((y, min(360, y + int(deep))))
        y += int(deep)
        deep *= 1.2
    return out


def meadow():
    """Hills, then flowers, drawn as they are seen, 384 across; each row is moved by
    its own share of pan, and is the same at both edges."""
    H, W = 364, 384
    a = np.zeros((H, W), np.uint8)
    paste(a, ridge(H, W, HORIZON + 6, 66, 41, PURPLE, 9, 5), 0, 0)
    paste(a, ridge(H, W, HORIZON + 6, 30, 44, GREEN, 8, 4), 0, 0)
    r = np.random.default_rng(17)
    for y in range(HORIZON + 4, H):
        z = (y - HORIZON) / (H - HORIZON)                # 0 far, 1 near
        n = np.random.default_rng(1000 + int(7 / (z + .05))).random(W // 4)
        cells = max(4, int(W / (3 + 40 * z)))
        row = np.random.default_rng(500 + int(9 * math.log(z + .02) * 4)).random(cells)
        tone = np.interp(np.arange(W) / W * cells, np.arange(cells + 1), np.append(row, row[0]))
        lev = 5.5 + 3.2 * tone + 1.4 * math.sin(14 / (z + .12))
        hue = np.full(W, GREEN)
        a[y] = shade(lev[None], hue[None], np.ones((1, W), bool), 1.0)[0]
    beds = strips()
    for _ in range(620):                                 # flowers, larger nearer
        y0, y1 = beds[int(len(beds) * r.random())]
        z = ((y0 + y1) / 2 - HORIZON) / (360 - HORIZON)
        s = .5 + 3.6 * z
        y, x = int(r.uniform(y0 + s, max(y0 + s + .1, y1 - s))), int(r.integers(0, W))
        hue = int(r.choice([ROSE, GOLD, ICE, PURPLE, RED]))
        for dy in range(-int(s), int(s) + 1):
            for dx in range(-int(s), int(s) + 1):
                if dx * dx + dy * dy * 1.8 <= s * s and y + dy < H:
                    c = 14 if dx * dx + dy * dy < s * s * .2 else 10 - (dy > 0) * 2
                    a[y + dy, (x + dx) % W] = (GOLD if c == 14 and hue != GOLD else hue) * 16 + c
    return a


def clouds():
    """Heaped clouds, lit from the left, 384 x 196."""
    H, W = 196, 384
    r = np.random.default_rng(33)
    high = np.zeros((H, W))
    y, x = np.mgrid[0:H, 0:W]
    for cx, cy, s in ((90, 60, 1.0), (240, 130, .75), (320, 56, .7)):
        heap = np.zeros((H, W))
        for _ in range(34):
            px, py = cx + r.normal(0, 40 * s), cy - abs(r.normal(0, 15 * s))
            q = r.uniform(7, 24) * s
            dx = (x - px + W / 2) % W - W / 2
            d2 = dx ** 2 + (y - py) ** 2 * 1.3
            heap = np.maximum(heap, np.sqrt(np.clip(q * q - d2, 0, None)) + (py < cy) * 2)
        high = np.maximum(high, np.where(y > cy + 5 * s + 1.5 * np.sin(x / 5), 0, heap))      # flat below
    gy, gx = np.gradient(high)
    light = np.clip((gx * .6 + gy * .7 + .5) / np.sqrt(gx ** 2 + gy ** 2 + .7), 0, 1)
    hue = np.where(light > .45, PINK, PURPLE)
    return shade(7 + 7.5 * light, hue, high > 2.5, .9)


def islands():
    """Meadows that float, with falls, 768 x 252."""
    H, W = 252, 768
    a = np.zeros((H, W), np.uint8)
    for cx, cy, w, h, seed in ((150, 88, 84, 74, 1), (420, 150, 52, 48, 2), (620, 70, 66, 62, 3)):
        m = Model(w * 2 + 8, h + 40)
        r = np.random.default_rng(seed)
        y0 = -h / 2 + 4
        rock = [(-w * .92, y0)] + [(-w * .92 * (1 - k / 7) + r.normal(0, 4), y0 + h * (k / 7) ** .7 + r.normal(0, 3)) for k in range(1, 7)]
        rock += [(r.normal(0, 4), y0 + h)] + [(w * .92 * (1 - k / 7) + r.normal(0, 4), y0 + h * (k / 7) ** .7 + r.normal(0, 3)) for k in range(6, 0, -1)] + [(w * .92, y0)]
        m.poly(rock, 9, WOOD, 7.5, 6)
        for _ in range(12):
            x, t = r.uniform(-.7, .7) * w, r.uniform(.05, .6)
            if abs(x) < w * .8 * (1 - t):
                m.poly([(x - 5, y0 + h * t + 10), (x - 2, y0 + h * t), (x + 4, y0 + h * t + 2), (x + 6, y0 + h * t + 12)], 11, WOOD, 9, 2)
        top = [(-w, y0 + 2)] + [(x, y0 - 6 - 4 * math.sin((x + w) / w * 1.57) + r.normal(0, 1)) for x in np.linspace(-w * .9, w * .9, 9)] + [(w, y0 + 2)]
        m.poly(top + [(x, y0 + 7 + r.uniform(0, 7)) for x in np.linspace(w * .9, -w * .9, 15)], 13, GREEN, 9.5, 3)
        b = m.draw()
        for _ in range(9):
            t = pine(int(r.integers(14, 28)), GREEN, 7, int(r.integers(99)))
            paste(b, t, int(b.shape[1] / 2 + r.uniform(-.7, .7) * w), int(b.shape[0] / 2 + y0 - 4 - t.shape[0]))
        fx = int(b.shape[1] / 2 + w * .45)               # the water that falls from it
        for y in range(int(b.shape[0] / 2 + y0), b.shape[0]):
            for dx in range(-3, 4):
                if r.random() < .8 - (y / b.shape[0]) * .5:
                    b[y, fx + dx] = CYAN * 16 + int(9 + 4 * r.random() - abs(dx))
        paste(a, b, cx - b.shape[1] // 2, cy - b.shape[0] // 2 + 10)
    return a


# ------------------------------------------------------------------ the cave ---
LAVA = 262


def cave():
    """The far wall and the river of fire, 384 x 364."""
    H, W = 364, 384
    y, x = np.mgrid[0:H, 0:W]
    q = np.random.default_rng(60)
    best, second, light = np.full((H, W), 1e9), np.full((H, W), 1e9), np.zeros((H, W))
    warp = 9 * (noise(H, W, 13, 63, 16) - .5)
    for _ in range(170):                                 # facets, each with its own slope
        px, py, tilt = q.uniform(0, W), q.uniform(-10, H), q.uniform(.12, .95)
        d = np.hypot((x - px + warp + W / 2) % W - W / 2, (y - py + warp) * 1.25)
        closer = d < best
        second = np.where(closer, best, np.minimum(second, d))
        light = np.where(closer, tilt + (y - py) * .012, light)
        best = np.where(closer, d, best)
    light = np.clip(light * np.clip((second - best) / 3.5, .25, 1) + .12 * (noise(H, W, 4, 64) - .5), 0, 1)   # from the fire below
    near = np.clip((y - 60) / (LAVA - 60), 0, 1)
    lev = 1.5 + 7.5 * light * (.25 + .75 * near)
    hue = np.where(light * near + (bayer(H, W) - .5) * .3 > .52, RED, PURPLE)
    a = shade(lev, hue, np.ones((H, W), bool), 1.0)
    r = np.random.default_rng(71)
    for cx, cy, hu in ((60, 205, CYAN), (180, 120, ROSE), (300, 225, JADE)):
        for _ in range(6):                               # crystals
            ang, ln, wd = r.uniform(-1, 1), r.uniform(14, 34), r.uniform(3, 6)
            im = Image.new("L", (W, H))
            ux, uy = math.sin(ang), -math.cos(ang)
            tip = (cx + ux * ln, cy + uy * ln)
            side = (cx + ux * ln * .75 - uy * wd, cy + uy * ln * .75 + ux * wd)
            for pts, tone in (((cx + uy * wd, cy - ux * wd), (cx + ux * ln * .75 + uy * wd, cy + uy * ln * .75 - ux * wd), tip, (cx, cy)), 13), \
                             (((cx, cy), tip, side, (cx - uy * wd, cy + ux * wd)), 8):
                d = Image.new("L", (W, H))
                ImageDraw.Draw(d).polygon(pts, fill=255)
                a[np.asarray(d) > 0] = hu * 16 + tone
    for yy in range(LAVA, H):                            # the river, in perspective as the meadow is
        z = (yy - LAVA) / (H - LAVA)
        cells = max(4, int(W / (8 + 70 * z)))
        q = np.random.default_rng(900 + int(6 * math.log(z + .03) * 3)).random(cells)
        t = np.interp(np.arange(W) / W * cells, np.arange(cells + 1), np.append(q, q[0]))
        crust = t < .36
        lev = np.where(crust, 2 + 6 * t, 7 + 9 * (t - .36) + 2 * math.sin(20 / (z + .15)))
        a[yy] = shade(np.clip(lev, 1, 15)[None], np.where(crust, RED, FIRE)[None], np.ones((1, W), bool), 1.0)[0]
    a[LAVA - 2:LAVA + 1] = FIRE * 16 + 13
    return a


def teeth():
    """Stone that hangs and stone that stands, near, 384 x 364."""
    H, W = 364, 384
    a = np.zeros((H, W), np.uint8)
    r = np.random.default_rng(81)
    y, x = np.mgrid[0:H, 0:W]
    for k in range(8):
        cx, ln, w = k * 48 + r.uniform(-12, 12), r.uniform(40, 150) * (1 if k % 4 else 1.25), r.uniform(12, 27)
        dx = (x - cx + W / 2) % W - W / 2
        t = np.clip(1 - y / ln, 0, 1)
        half = w * t ** .75 * (1 + .12 * np.sin(y * .35 + k))
        s = np.abs(dx) < half
        l = np.clip(.55 - dx / np.maximum(half, 1) * .5, 0, 1)
        lev = 1.5 + 4.5 * l * (.4 + .6 * y / ln) + (y % 9 < 2)
        paste(a, shade(lev, np.full((H, W), NIGHT), s, .8), 0, 0)
    for k in range(4):
        cx, ln, w = k * 96 + r.uniform(-25, 25), r.uniform(24, 74), r.uniform(16, 34)
        dx = (x - cx + W / 2) % W - W / 2
        t = np.clip(1 - (H - 6 - y) / ln, 0, 1)
        half = w * t ** .8
        s = (np.abs(dx) < half) & (y > H - ln)
        edge = np.clip(1.25 - np.abs(np.abs(dx) - half) / 3, 0, 1)
        paste(a, shade(2 + 7 * edge, np.where(edge > .5, RED, NIGHT), s, .8), 0, 0)
    return a


# ------------------------------------------------------------------- sprites ---
def upright(draw):
    """16 headings of something seen from the side, never on its back: 0 is down,
    and each a sixteenth clockwise.  draw(flip) makes the model heading down with
    its back to the left (x > 0 is up when it goes right)."""
    out = []
    for k in range(16):
        t = k * math.pi / 8
        out.append(draw(-1 if 0 < k < 8 else 1).draw(turn=t))
    return out


def head(f):
    m = Model(64, 64)
    P = lambda pts: [(x * f, y) for x, y in pts]
    for q in range(7):                                   # the mane streams back
        a = -1.2 + q * .36
        m.poly(P([(4 * math.cos(a) + 3, -7 - 3 * math.sin(a)), (10 + 7 * math.cos(a), -22 - 3 * q % 5), (9 * math.cos(a) - 1, -9)]), 5, ORANGE, 10, 1)
    m.poly(P([(-11, -8), (-15, -24), (-5, -11)]), 5, ORANGE, 9, 1)
    m.poly(P([(-2, 2), (-8, 6), (-9, 18), (-6, 23), (-3, 17)]), 7, JADE, 7, 1.5)                    # the jaw
    m.poly(P([(-4, 6), (-3, 20), (-1, 20), (0, 6)]), 9, RED, 8, 1)
    m.oval(0, -4, 11.5, 12, 10, JADE, 10)
    m.poly(P([(7, 0), (6, 14), (8, 22), (4, 26), (-1, 25), (-2, 12), (-6, 2)]), 13, JADE, 11, 2.6)  # the snout
    m.oval(5.5 * f, 22, 2.6, 2.6, 16, JADE, 13)
    m.oval(5.5 * f, 23.5, 1, 1, 18, NIGHT, 2)
    for y in (13, 17, 21):
        m.poly(P([(-1.5, y), (-5, y + 1.5), (-1.5, y + 3)]), 15, ICE, 14, .4)
    m.oval(6 * f, 3, 3.6, 3.6, 15, GOLD, 13, glow=True)
    m.oval(6.4 * f, 4, 1.3, 2.2, 17, NIGHT, 1, glow=True)
    m.poly(P([(9, -1), (12, 5), (7, 8), (7, 5)]), 17, JADE, 8, 1)                                    # the brow
    for dx in (0, 5):                                    # horns
        m.poly(P([(7 - dx, -6), (17 - dx, -16), (17 - dx, -26), (12 - dx, -17), (4 - dx, -10)]), 16 - dx, GOLD, 12, 1.2)
    m.poly(P([(-1, 23), (-7, 28), (-14, 27), (-7, 26)]), 16, GOLD, 11, .5)                           # whiskers
    m.poly(P([(-1, 21), (-12, 22), (-19, 15), (-11, 20)]), 15, GOLD, 11, .5)
    return m


def coil(size, w=32):
    """A length of its body: scales, a pale belly, and the fins along its back."""
    def make(f):
        m = Model(w, w)
        m.poly([(f * size * .5, -size * .55), (f * (size + 5.2 * size / 11), -size * .95), (f * size * .75, size * .35)], 4, ORANGE, 11, 1)
        m.oval(0, 0, size, size, 10, JADE, 10)
        m.oval(-f * size * .52, 0, size * .42, size * .85, 11, GOLD, 10, bevel=1.5)
        for k in (-1, 0, 1):
            m.oval(f * size * .3, k * size * .5, size * .3, size * .26, 13, JADE, 12, bevel=1)
        return m
    return make


def tail(f):
    m = Model(32, 32)
    m.poly([(0, 14), (6, 4), (13, -13), (4, -5), (0, -15), (-4, -5), (-13, -13), (-6, 4)], 7, ORANGE, 11, 1.5)
    m.poly([(0, 15), (3, 4), (0, -8), (-3, 4)], 9, JADE, 11, 1.2)
    return m


def galleon():
    m = Model(128, 128)
    Y = lambda y: y - 64
    m.poly([(-46, Y(84)), (-52, Y(76)), (-34, Y(80)), (30, Y(82)), (44, Y(76)), (60, Y(70)), (52, Y(86)), (40, Y(100)), (24, Y(108)), (-22, Y(108)),
            (-40, Y(98))], 12, WOOD, 9, 5)
    for k in range(4):
        m.poly([(-44 + k * 2, Y(86 + k * 5)), (50 - k * 5, Y(86 + k * 5)), (50 - k * 5, Y(87.2 + k * 5)), (-44 + k * 2, Y(87.2 + k * 5))], 14, WOOD, 6, .4)
    m.poly([(-52, Y(76)), (-54, Y(62)), (-30, Y(66)), (-30, Y(80))], 14, WOOD, 10, 2)                # the stern castle
    m.poly([(-55, Y(61)), (-29, Y(65)), (-29, Y(68)), (-55, Y(64))], 16, GOLD, 11, .6)
    m.poly([(-46, Y(80)), (54, Y(76)), (54, Y(78.5)), (-46, Y(83))], 16, GOLD, 11, .6)
    m.poly([(58, Y(71)), (64, Y(54)), (62, Y(54)), (50, Y(74))], 13, WOOD, 11, .8)                    # the bowsprit
    for x in range(-36, 40, 13):
        m.oval(x, Y(93), 2.6, 2.6, 16, GOLD, 13, glow=True)
    m.poly([(-50, Y(68)), (-44, Y(69)), (-44, Y(74)), (-50, Y(73))], 17, GOLD, 14, .4, glow=True)
    m.poly([(-41, Y(69.5)), (-35, Y(70.5)), (-35, Y(75.5)), (-41, Y(74.5))], 17, GOLD, 14, .4, glow=True)
    for x, top, sails in ((-22, 18, ((22, 42, 13), (45, 68, 16))), (12, 6, ((10, 30, 13), (33, 52, 17), (55, 74, 19))), (38, 24, ((28, 46, 10), (49, 68, 12)))):
        m.poly([(x - 1.2, Y(top)), (x + 1.2, Y(top)), (x + 1.4, Y(82)), (x - 1.4, Y(82))], 9, WOOD, 9, .7)
        for y0, y1, w in sails:
            belly = 7
            pts = [(x - w, Y(y0)), (x + w * .8, Y(y0)), (x + w * .8 + belly, Y((y0 + y1) / 2)), (x + w, Y(y1)), (x, Y(y1 - 3)), (x - w, Y(y1)),
                   (x - w + belly * .8, Y((y0 + y1) / 2))]
            m.poly(pts, 15, ICE, 9.5, 4)
        m.poly([(x, Y(top) - 1), (x - 16, Y(top) - 5), (x - 11, Y(top) - 1), (x - 16, Y(top) + 2)], 10, RED, 11, .7)
    m.poly([(16, Y(38)), (22, Y(34)), (27, Y(42)), (20, Y(47))], 17, GOLD, 11, 1)                     # a device on the mainsail
    m.poly([(46, Y(52)), (62, Y(56)), (46, Y(72))], 12, ICE, 9, 2)
    return m.draw()


def fire(k):
    y, x = np.mgrid[0:32, 0:32] - 15.5
    d = np.hypot(x, y) / (8 + 2.4 * k)
    n = noise(32, 32, 8, 90 + k) + .5 * noise(32, 32, 4, 95 + k)
    v = np.clip(1.25 - d - .35 * n, 0, 1)
    return shade(v * (18 - 1.5 * k), np.full((32, 32), FIRE), v > .08 + .03 * k, 1.0)


def petal(k):
    m = Model(16, 16)
    a = k * math.pi / 2
    m.oval(0, 0, 1.2 + 2 * abs(math.cos(a / 2 + .4)), 3.6, 6, ROSE, 11)
    return m.draw(turn=a / 2)


def ember(k):
    y, x = np.mgrid[0:16, 0:16] - 7.5
    d = np.hypot(x, y) / (1.4 + .5 * (k & 1))
    return shade(np.clip(18 - 5 * d, 3, 15), np.full((16, 16), FIRE), d < 1.6, .3)


def ring(k):
    """A splash: a ring that widens."""
    y, x = np.mgrid[0:16, 0:64]
    d = np.hypot((x - 31.5) / 31, (y - 7.5) / 7)
    r = (k + 1) / 4.3
    v = np.clip(1 - np.abs(d - r) / .13, 0, 1)
    return shade(v * (15 - 2.4 * k), np.full((16, 64), ICE), v > .1, .8)


def letters(text):
    """Gold capitals, 64 x 64, thick and thin."""
    arc = lambda cx, cy, rx, ry, a0, a1, n=14: [(cx + rx * math.cos(a0 + (a1 - a0) * k / n), cy + ry * math.sin(a0 + (a1 - a0) * k / n)) for k in range(n + 1)]
    strokes = {
        "M": [[(14, 52), (16, 14)], [(16, 14), (31, 42)], [(31, 42), (47, 14)], [(47, 14), (50, 52)]],
        "O": [arc(32, 33, 19, 20, 0, 2 * math.pi, 30)],
        "N": [[(14, 52), (14, 14)], [(14, 14), (49, 52)], [(49, 52), (49, 14)]],
        "E": [[(16, 14), (16, 52)], [(16, 14), (48, 14)], [(16, 32), (40, 32)], [(16, 52), (49, 52)]],
        "R": [[(15, 52), (15, 14)], [(15, 14), (34, 14)] + arc(34, 24, 13, 10, -math.pi / 2, math.pi / 2) + [(15, 34)], [(30, 34), (51, 52)]],
    }
    out = {}
    for ch in sorted(set(text)):
        n = 64 * SS
        im = Image.new("L", (n, n))
        d = ImageDraw.Draw(im)
        for line in strokes[ch]:
            for (x0, y0), (x1, y1) in zip(line, line[1:]):
                steps = int(max(abs(x1 - x0), abs(y1 - y0)) * 3) + 1
                slant = math.atan2(y1 - y0, x1 - x0)
                r = 2.1 + 3.0 * abs(math.sin(slant + .55))           # as a broad pen makes it
                for k in range(steps + 1):
                    x, y = x0 + (x1 - x0) * k / steps, y0 + (y1 - y0) * k / steps
                    d.ellipse([(x - r) * SS, (y - r) * SS, (x + r) * SS, (y + r) * SS], fill=255)
            for x, y in (line[0], line[-1]):
                if ch != "O":
                    d.polygon([((x - 7) * SS, (y + 2) * SS), ((x + 7) * SS, (y + 2) * SS), ((x + 5) * SS, (y - 2) * SS), ((x - 5) * SS, (y - 2) * SS)], fill=255)
        mask = np.asarray(im) > 0
        soft = np.asarray(im.filter(ImageFilter.GaussianBlur(2 * SS)), float) / 255
        gy, gx = np.gradient(soft * 3.2 * SS)
        light = (-gx * -.5 - gy * -.8 + .3) / np.sqrt(gx ** 2 + gy ** 2 + .3)
        box = lambda a: a.reshape(64, SS, 64, SS).mean((1, 3))
        cover = box(mask.astype(float))
        lev = box((7.2 + 6.5 * light) * mask) / np.maximum(cover, .01)
        out[ch] = shade(np.where(cover < .8, lev * .5, lev), np.full((64, 64), GOLD), cover > .4, .5)
    return out


# ------------------------------------------------------------ the rows' rules ---
def rule(b=0, a=0, c=0, down=0, takes=0, waves=0, amp=0, sink=False):
    clip = lambda v: int(max(-128, min(127, round(v)))) & 255
    down = int(down)
    assert -256 <= down < 256 and 0 <= amp < 256
    return struct.pack("<8B", clip(b), clip(a), clip(c), down & 255, (down >> 8 & 1) | takes << 1 | waves << 4 | sink << 7, int(amp), 0, 0)


def lake_rules():
    out = b""
    for r in range(360):
        if r < SHORE:
            out += rule(3, 0, 26)
        else:                                            # the far shore again, upside down
            z = (r - SHORE) / (360 - SHORE)
            out += rule(3, 6 + 60 * z, 26, 2 * SHORE - 1 - 2 * r, 1, 3, 14 + 150 * z, True)
    return out


def meadow_rules():
    out = b""
    speed = {y: 5 + 118 * ((y0 + y1) / 2 - HORIZON) / (360 - HORIZON) for y0, y1 in strips() for y in range(y0, y1)}
    for r in range(360):
        if r < HORIZON + 5:                              # the higher clouds are nearer
            out += rule(3, 22 if r < 80 else 13, 34)
        else:
            out += rule(speed[r], 0, 34)
    return out


def cave_rules():
    out = b""
    for r in range(360):
        if r < LAVA:
            hot = np.clip((r - 70) / (LAVA - 70), 0, 1) ** 2
            out += rule(10, 0, 40, waves=1, amp=8 + 66 * hot)
        else:
            z = (r - LAVA) / (360 - LAVA)
            out += rule(14 + 100 * z, 0, 40, waves=1, amp=30 + 60 * z)
    return out


def sky(stops):
    """Colors for the rows, from {row: (r, g, b)}, spread so that 4 bits do."""
    rows = sorted(stops)
    err = np.zeros(3)
    out = b""
    for r in range(360):
        want = np.array([np.interp(r, rows, [stops[k][c] for k in rows]) for c in range(3)]) / 17
        got = np.clip(np.rint(want + err), 0, 15)
        err = np.clip(want + err - got, -.6, .6)
        out += struct.pack("<H", int(got[0]) << 8 | int(got[1]) << 4 | int(got[2]))
    return out


def mix(a, b, t):
    return {k: tuple(a[k][c] + (b[k][c] - a[k][c]) * t for c in range(3)) for k in a}


S0 = SHORE
NIGHT_SKY = {0: (4, 4, 22), 90: (14, 14, 58), 170: (34, 40, 104), S0 - 1: (74, 92, 160), S0: (30, 40, 92), 290: (12, 16, 52), 359: (4, 6, 26)}
DUSK = {0: (52, 32, 110), 90: (150, 64, 130), 170: (240, 130, 96), S0 - 1: (255, 208, 128), S0: (120, 100, 70), 290: (90, 80, 60), 359: (60, 50, 40)}
DAWN1 = {0: (18, 14, 60), 90: (72, 40, 110), 170: (190, 80, 110), S0 - 1: (250, 150, 100), S0: (170, 90, 110), 290: (70, 40, 100), 359: (24, 18, 66)}
DAWN2 = {0: (52, 90, 180), 90: (120, 150, 220), 170: (250, 190, 170), S0 - 1: (255, 236, 170), S0: (230, 190, 160), 290: (130, 140, 200), 359: (60, 90, 170)}
CAVE = {0: (4, 2, 12), 90: (20, 4, 20), 170: (60, 8, 10), S0 - 1: (120, 30, 6), S0: (130, 34, 6), 290: (150, 50, 8), 359: (180, 80, 12)}


# ----------------------------------------------------------------- the music ---
CH = {"Dm": (50, 57, 62, 65), "C": (48, 55, 60, 64), "Bb": (46, 53, 58, 62), "F": (53, 57, 60, 65), "Gm": (43, 50, 58, 62), "A": (45, 52, 57, 61),
      "Eb": (51, 55, 58, 63), "D": (50, 57, 62, 66), "G": (43, 50, 59, 62), "Bm": (47, 54, 59, 62)}
SONG = ("Dm Dm C C Bb F Gm A Dm C Bb A " "F F C C Dm Dm Bb C F C Bb C " "Dm Dm Eb Eb Dm Dm Bb A Gm Gm A A " "D G D A Bm G D A Bb C D D").split()
#        bar, eighth, eighths long, note
FLUTE = [(2, 0, 3, 79), (2, 3, 2, 76), (2, 5, 1, 74), (3, 0, 4, 72), (3, 4, 1, 74), (3, 5, 1, 76), (4, 0, 3, 77), (4, 3, 2, 74), (4, 5, 1, 70),
         (5, 0, 4, 72), (5, 4, 2, 69), (6, 0, 2, 70), (6, 2, 1, 72), (6, 3, 3, 74), (7, 0, 5, 73), (8, 0, 2, 74), (8, 2, 1, 76), (8, 3, 2, 77),
         (8, 5, 1, 79), (9, 0, 3, 76), (9, 3, 3, 72), (10, 0, 2, 74), (10, 2, 1, 72), (10, 3, 3, 70), (11, 0, 6, 69),
         (12, 0, 2, 77), (12, 2, 1, 79), (12, 3, 2, 81), (12, 5, 1, 79), (13, 0, 3, 77), (13, 3, 3, 72), (14, 0, 2, 76), (14, 2, 1, 77),
         (14, 3, 2, 79), (14, 5, 1, 76), (15, 0, 5, 72), (16, 0, 2, 74), (16, 2, 1, 76), (16, 3, 2, 77), (16, 5, 1, 81), (17, 0, 3, 81),
         (17, 3, 2, 77), (17, 5, 1, 74), (18, 0, 2, 74), (18, 2, 1, 77), (18, 3, 3, 82), (19, 0, 3, 79), (19, 3, 3, 76), (20, 0, 2, 81),
         (20, 2, 1, 84), (20, 3, 3, 81), (21, 0, 2, 79), (21, 2, 1, 81), (21, 3, 3, 79), (22, 0, 2, 77), (22, 2, 1, 79), (22, 3, 2, 77),
         (22, 5, 1, 74), (23, 0, 6, 76)]
HORNS = [(24, 0, 5, 62), (24, 5, 1, 65), (25, 0, 6, 69), (26, 0, 5, 67), (26, 5, 1, 63), (27, 0, 6, 70), (28, 0, 3, 69), (28, 3, 3, 65),
         (29, 0, 6, 62), (30, 0, 3, 65), (30, 3, 3, 70), (31, 0, 6, 73), (32, 0, 3, 74), (32, 3, 3, 70), (33, 0, 3, 67), (33, 3, 3, 70),
         (34, 0, 3, 69), (34, 3, 3, 73), (35, 0, 6, 76)]
FINALE = [(36, 0, 3, 78), (36, 3, 2, 81), (36, 5, 1, 78), (37, 0, 3, 79), (37, 3, 3, 83), (38, 0, 3, 81), (38, 3, 2, 78), (38, 5, 1, 74),
          (39, 0, 5, 76), (39, 5, 1, 78), (40, 0, 3, 78), (40, 3, 2, 74), (40, 5, 1, 71), (41, 0, 3, 74), (41, 3, 2, 79), (41, 5, 1, 83),
          (42, 0, 3, 81), (42, 3, 2, 78), (42, 5, 1, 81), (43, 0, 3, 85), (43, 3, 3, 81), (44, 0, 3, 82), (44, 3, 3, 86), (45, 0, 3, 84),
          (45, 3, 3, 79), (46, 0, 10, 86)]
W_STR, W_HARP, W_FLUTE, W_HORN, W_BELL, W_CELLO = 1, 5, 9, 11, 15, 16
S_DRUM, S_TAMB, S_BREATH, S_ROAR, S_WASH = 0x20, 0x40, 0x48, 0x60, 0x80


def instruments():
    s = Sound()
    for k, n in enumerate((3, 5, 8, 12)):
        s.wave(W_STR + k, [(j, v * (1 + .25 * math.sin(j * 1.7)), j * j * .7) for j, v, _ in saw(n)])
    for k, n in enumerate((2, 4, 7, 12)):                # a string plucked near its end
        s.wave(W_HARP + k, [(j, math.sin(math.pi * j * .18) / j ** .9 * (1 - j / (n + 1)) ** .5, 0) for j in range(1, n + 1)])
    s.wave(W_FLUTE, [(1, 1, 0), (2, .28, .4), (3, .1, 1), (4, .04, 0)])
    s.wave(W_FLUTE + 1, [(1, 1, 0), (2, .5, .4), (3, .22, 1), (4, .1, 0), (5, .05, 2)])
    for k, n in enumerate((3, 5, 8, 12)):
        s.wave(W_HORN + k, [(j, 1 / j ** .75 * (1 - j / (n + 1)) ** .8, j * .5) for j in range(1, n + 1)])
    s.wave(W_BELL, [(1, 1, 0), (3, .35, 1), (4, .5, 0), (6, .25, 0), (9, .15, 0)])
    s.wave(W_CELLO, [(j, v, j * j * .5) for j, v, _ in saw(7)])
    r = np.random.default_rng(2)
    t = np.arange(8192) / cardplay.RATE
    drum = np.sin(2 * math.pi * (73.4 * t + 1.4 * (1 - np.exp(-t * 30)))) * np.exp(-t * 7.5) + .35 * np.sin(2 * math.pi * 116 * t) * np.exp(-t * 14)
    drum += r.normal(0, .3, 8192) * np.exp(-t * 260)
    s.sample(S_DRUM, np.tanh(drum * 1.2), 8192)
    nz = r.normal(0, .5, 2048)
    t2 = t[:2048]
    s.sample(S_TAMB, (nz - np.roll(nz, 1)) * np.exp(-t2 * 48) * .6 + .25 * sum(np.sin(2 * math.pi * f * t2) for f in (5230, 6870, 8110)) * np.exp(-t2 * 40), 2048)
    nz = r.normal(0, .5, 4096)
    s.sample(S_BREATH, np.convolve(nz, np.hanning(7) / 3, "same") * np.exp(-t[:4096] * 24), 4096)
    t = np.arange(8192) / cardplay.RATE
    growl = np.sign(np.sin(2 * math.pi * np.cumsum(62 + 26 * np.sin(t * 13) + r.normal(0, 14, 8192)) / cardplay.RATE)) * .4 + r.normal(0, .35, 8192)
    growl = np.convolve(growl, np.hanning(23) / 11, "same")
    s.sample(S_ROAR, np.tanh(growl * 1.6) * np.sin(math.pi * np.clip(t / t[-1], 0, 1)) ** .6, 8192)
    n = 32768                                            # the lake, over and over
    nz = np.fft.irfft(np.fft.rfft(r.normal(0, 1, n)) * np.exp(-np.arange(n // 2 + 1) / 1800) , n)
    s.sample(S_WASH, nz / np.abs(nz).max(), n)
    s.ram[S_WASH * 256 + n - 8:S_WASH * 256 + n] = np.clip(128 + 126 * nz[-8:] / np.abs(nz).max(), 1, 255)
    return s.ram


def music():
    d = Doc(TICKS)
    # 0 and 1 are the kernel's bell.
    STR, BASS, HARP, LEAD, LECHO, HORN, DRUM, TAMB, BREATH, BELL, ROAR, WASH = (
        range(2, 8), (8, 9), range(10, 16), (16, 17), 18, (19, 20), (21, 22), 23, 24, (25, 26), (27, 28), 29)
    for k, o in enumerate(STR):
        d.start(o, W_STR, 0, k & 1)
    for k in (0, 1):
        d.start(BASS[k], W_CELLO, 0, k)
        d.start(LEAD[k], W_FLUTE, 0, k)
        d.start(HORN[k], W_HORN, 0, k)
        d.start(DRUM[k], S_DRUM, 0x2D, k)
        d.start(BELL[k], W_BELL, 0, k)
        d.start(ROAR[k], S_ROAR, 0x2D, k)
    for k, o in enumerate(HARP):
        d.start(o, W_HARP + 2, 0, k & 1)
    d.start(LECHO, W_FLUTE, 0, 1)
    d.start(TAMB, S_TAMB, 0x1B, 1)
    d.start(BREATH, S_BREATH, 0x24, 0)
    d.start(WASH, S_WASH, 0x3F, 0)
    for o in (*STR, *BASS, *HARP, *LEAD, LECHO, *HORN, *BELL, WASH):
        d.free(o)
    d.set(0, WASH, 200)
    d.set(0, 0x20 + WASH, 0)

    scene = lambda b: b // 12
    # Strings: three notes, a little apart from side to side, swelling with the scene.
    loud = (66, 104, 98, 132)
    for b, name in enumerate(SONG):
        t0 = b * BAR
        fresh, last = b == 0 or SONG[b - 1] != name, b == 47 or SONG[b + 1] != name
        for k, o in enumerate(STR):
            n = CH[name][1 + k // 2] + (12 if scene(b) in (1, 3) and k // 2 == 0 else 0)
            d.tune(t0, o, NOTE(n) * (1.003 if k & 1 else .997))
            for t in range(0, BAR, 7):
                up = min(1, (t + 14) / 40) if fresh else 1
                down = min(1, (BAR - t + 6) / 22) if last else 1
                swell = .8 + .2 * math.sin((b * BAR + t) / (4 * BAR) * 2 * math.pi)
                end = max(0, 1 - max(0, b * BAR + t - 47 * BAR) / BAR)
                begin = min(1, (b * BAR + t) / 200)
                d.vol(t0 + t, o, loud[scene(b)] * up * down * swell * end * begin)
            d.set(t0, 0x80 + o, W_STR + (0, 1, 1, 2)[scene(b)] + (b % 12 > 8))
    # Cello, or basses under the mountain.
    for b, name in enumerate(SONG):
        root = CH[name][0] - (12 if CH[name][0] > 47 else 0)
        s = scene(b)
        steps = {0: [(0, 6)], 1: [(0, 3), (3, 3)], 2: [(0, 2), (2, 1), (3, 3)], 3: [(0, 3), (3, 2), (5, 1)]}[s]
        if b < 1:
            continue
        for q, ln in steps:
            t0, n = b * BAR + q * E8, ln * E8
            note = root + (7 if s in (1, 3) and q == 3 else 0)
            for k in (0, 1):
                d.tune(t0, BASS[k], NOTE(note) * (1.002 if k else .998))
                for t in range(0, n, 3):
                    v = (100, 165, 205, 190)[s] * min(1, (t + 4) / 8) * (.55 + .45 * math.exp(-t / 40)) * min(1, (n - t) / 8)
                    d.vol(t0 + t, BASS[k], v)
                d.vol(t0 + n - 1, BASS[k], 0)
    # The harp: up the chord and down it, each note left to ring on the next string.
    up = (0, 1, 2, 3, 2, 1)
    string = 0
    for b, name in enumerate(SONG):
        s = scene(b)
        c = CH[name]
        run = [c[0], c[1], c[2], c[3], c[0] + 12 if c[0] + 12 > c[3] else c[0] + 24, c[1] + 12]
        for q in range(12 if s in (1, 3) else 6):
            if s == 2 and q % 2:
                continue
            step = E8 / 2 if s in (1, 3) else E8
            t0 = int(b * BAR + q * step)
            n = run[(0, 1, 2, 3, 4, 5, 4, 3, 2, 3, 2, 1)[q]] if s in (1, 3) else run[(0, 2, 3, 5, 3, 2)[q]]
            if b >= 46:
                if q > 5 or b == 47:
                    continue
            o = HARP[string]
            string = (string + 1) % 6
            v0 = (160, 122, 96, 130)[s] * (1.15 if q % 3 == 0 else .9)
            d.tune(t0, o, NOTE(n + 12))
            life = min(int(step * 5), 66)
            for t in range(0, life, 4):
                d.vol(t0 + t, o, v0 * math.exp(-t / 19))
                if t in (0, 8, 24):
                    d.set(t0 + t, 0x80 + o, W_HARP + {0: 3, 8: 2, 24: 1}[t])
    # The tune: a flute, horns under the mountain, and both at the end.
    def line(notes, voice, wave_, level, attack, late=None):
        for b, q, ln, n in notes:
            t0, dur = b * BAR + q * E8, ln * E8
            for i, o in enumerate(voice):
                for lag, g, oo in ((0, 1, o),) + (((late[1], .38, late[0]),) if late and i == 0 else ()):
                    for t in range(0, dur, 4):
                        vib = 1 + .0055 * math.sin((t0 + t) / 60 * 2 * math.pi * 5) * min(1, max(0, t - 16) / 24)
                        d.tune(t0 + lag + t, oo, NOTE(n) * (.998 if i else 1.002) * vib)
                        e = min(1, (t + 2) / attack) * (.8 + .2 * math.sin(t / dur * math.pi)) * min(1, (dur - t) / 7)
                        d.vol(t0 + lag + t, oo, level * e * g)
                    d.vol(t0 + lag + dur - 1, oo, 0)
                    d.set(t0 + lag, 0x80 + oo, wave_)
    line(FLUTE, LEAD, W_FLUTE, 172, 7, (LECHO, 42))
    line(FINALE, LEAD, W_FLUTE + 1, 185, 6, (LECHO, 42))
    line(HORNS, HORN, W_HORN + 1, 172, 12)
    line([(b, q, ln, n - 12) for b, q, ln, n in FINALE], HORN, W_HORN + 2, 116, 10)
    for b, q, ln, n in FLUTE:
        d.hit(b * BAR + q * E8, BREATH, 40, 700)
    # Bells now and then, high up.
    for b, q, n in [(0, 0, 86), (0, 3, 93), (1, 0, 89), (1, 3, 98), (7, 5, 97), (11, 3, 93), (11, 5, 97), (12, 0, 101), (16, 0, 98), (20, 0, 101),
                    (23, 3, 96), (36, 0, 102), (38, 0, 105), (40, 0, 102), (42, 0, 105), (44, 0, 101), (46, 0, 102), (46, 3, 105), (47, 0, 110)]:
        t0 = b * BAR + q * E8
        for k, o in enumerate(BELL):
            d.tune(t0, o, NOTE(n) * (1.001 if k else .999))
            for t in range(0, 40, 4):
                d.vol(t0 + t, o, 84 * math.exp(-t / 13))
            d.vol(t0 + 40, o, 0)
    # Drums.
    for b in range(48):
        s = scene(b)
        for q in range(6):
            t = b * BAR + q * E8
            v = {0: 0, 1: {0: 130, 3: 84}.get(q, 0), 2: {0: 235, 2: 110, 3: 180, 5: 120}.get(q, 0), 3: {0: 190, 3: 130}.get(q, 0)}[s]
            if b in (11, 23, 35) and q >= 3:             # a roll into what comes next
                v = 100 + 40 * (q - 3)
                for h in (0, 7):
                    for o in DRUM:
                        d.hit(t + h, o, min(255, v + h * 3), 560)
            elif v and b < 46:
                for o in DRUM:
                    d.hit(t, o, v, 512 if s == 2 else 600)
            if s in (1, 3) and b < 46:
                d.hit(t, TAMB, (116, 42, 56, 92, 42, 60)[q])
    # The water, by the lake.
    for t in range(0, TICKS, 12):
        near = np.interp(t, [0, 60, SCENE - 60, SCENE, 3 * SCENE, 3 * SCENE + 60, TICKS - 60, TICKS], [0, 1, 1, 0, 0, 1, 1, 0])
        d.vol(t, WASH, 72 * near * (.7 + .3 * math.sin(t / 95)))
    # What the story says.
    for t, kind, side in SHOW.sounds:
        if kind == "roar":
            for k, o in enumerate(ROAR):
                d.hit(t, o, 215, 300 + 9 * k)
        elif kind == "fire":
            d.hit(t, ROAR[side], 110, 900)
        elif kind == "splash":
            d.hit(t, BREATH, 130, 260)
    return d.stream()


# ----------------------------------------------------------------- the story ---
def smooth(points, step=8, log=3):
    """A dragon's way: through the points, round, at an even speed, in steps of
    1 << log ticks.  Speed in dots a tick is step / (1 << log)."""
    p = np.array(points, float)
    k = np.arange(len(p))
    fine = np.linspace(0, len(p) - 1, 4000)
    out = np.zeros((4000, 2))
    for c in range(2):                                   # Catmull-Rom
        i = np.clip(fine.astype(int), 0, len(p) - 2)
        f = fine - i
        q = lambda j: p[np.clip(i + j, 0, len(p) - 1), c]
        out[:, c] = .5 * (2 * q(0) + (q(1) - q(-1)) * f + (2 * q(-1) - 5 * q(0) + 4 * q(1) - q(2)) * f ** 2 +
                          (3 * q(0) - q(-1) - 3 * q(1) + q(2)) * f ** 3)
    far = np.concatenate([[0], np.cumsum(np.hypot(*np.diff(out, axis=0).T))])
    at = np.arange(0, far[-1], step)
    return [(np.interp(a, far, out[:, 0]), np.interp(a, far, out[:, 1])) for a in at], log


def story():
    s = SHOW
    A = {}
    A["head"] = s.anim(upright(head), turns=True, mirror=True)
    A["thick"] = s.anim(upright(coil(11.5)), turns=True, mirror=True)
    A["mid"] = s.anim(upright(coil(9)), turns=True, mirror=True)
    A["thin"] = s.anim(upright(coil(6.5)), turns=True, mirror=True)
    A["tail"] = s.anim(upright(tail), turns=True, mirror=True)
    A["wisp"] = s.anim([glow(32, 32, CYAN, 1.8)], 0, 2, mirror=True)
    A["spark"] = s.anim([glow(16, 16, GOLD, 1.2)], 0, 2, mirror=True)
    A["glow"] = s.anim([glow(64, 64, FIRE, 1.6)], 0, 2)
    A["fire"] = s.anim([fire(k) for k in range(4)], 3, 0, once=True)
    A["petal"] = s.anim([petal(k) for k in range(8)], 3, 0)
    A["ember"] = s.anim([ember(k) for k in range(2)], 2, 0)
    A["ring"] = s.anim([ring(k) for k in range(4)], 3, 2, once=True)
    big = galleon()
    A["ship"] = []
    for y in (0, 64):
        for x in (0, 64):
            part = big[y:y + 64, x:x + 64]
            A["ship"].append(s.anim([part], 0, 0, mirror=True, first=s.tiles([part], True)))
    word = letters("MOONMERE")
    first = {c: s.tiles([word[c]], True) for c in word}
    A["word"] = {c: s.anim([word[c]], 0, 0, mirror=True, first=first[c]) for c in word}

    def dragon(t0, life, way, speed=2.6, plain=False, length=20):
        """Its head and each length of it on one path, one behind the other."""
        pts, log = smooth(way, speed * 8)
        need = (life + 8 >> log) + 3
        while len(pts) < need:
            (x0, y0), (x1, y1) = pts[-2:]
            pts.append((2 * x1 - x0, 2 * y1 - y0))
        p = s.path(pts, log)
        gap = 11.5 / speed
        for k in range(length + 1):
            a = A["head"] if k == 0 else A["thick"] if k < length * .55 else A["mid"] if k < length * .75 else A["thin"] if k < length else A["tail"]
            wait = int(round(gap * (k + (.6 if k else 0))))
            s.add(t0 + wait, life - wait, a, path=p, front=1 if k == 0 else 2, plain=plain)
        return p

    def ship(t0, life, pts, plain=False):
        p = s.path(pts, 3, [0] * len(pts))
        for k in range(4):
            s.add(t0, life, A["ship"][k], (k & 1) * 64 - 32, (k >> 1) * 64 - 32, path=p, front=2, plain=plain)

    # --- layers' pictures, one under the other in each map: 512 rows of 28
    maps = [np.zeros((512, 32), int) for _ in range(3)]

    def put(layer, row, picture):
        h = -(-picture.shape[0] // 28) * 28
        a = np.zeros((h, 768), np.uint8)
        tile = np.tile(picture, (1, 768 // picture.shape[1]))
        a[:tile.shape[0]] = tile
        m = s.cut(a)
        maps[layer][row:row + m.shape[0]] = m
        return row * 28
    lake = put(LB, 20, far_side(False))
    day = put(LB, 40, far_side(True))
    field = put(LB, 60, meadow())
    wall = put(LB, 80, cave())
    ripple = put(LA, 20, water())
    heaps = put(LA, 60, clouds())
    trees = put(LC, 20, near_trees())
    float_ = put(LC, 60, islands())
    stone = put(LC, 80, teeth())
    s.maps = maps

    # --- the scenes: where the layers look, the rows' rules, the sky
    ONE, TWO, THREE, FOUR = 0, SCENE, 2 * SCENE, 3 * SCENE
    s.move(0, LINES, 3)
    s.move(0, PHASE, 0, 1.4)
    rules = {ONE: lake_rules(), TWO: meadow_rules(), THREE: cave_rules(), FOUR: lake_rules()}
    skies = {ONE: NIGHT_SKY, TWO: DUSK, THREE: CAVE, FOUR: DAWN1}
    for t, (b, a, c, cells, pan) in {ONE: (lake, ripple - SHORE, trees, 7, .9), TWO: (field, heaps, float_, 5, 2.0),
                                     THREE: (wall, 0, stone, 5, 1.1), FOUR: (day, ripple - SHORE, trees, 7, .9)}.items():
        s.move(t, DOWN + LB, b)
        s.move(t, DOWN + LA, a)
        s.move(t, DOWN + LC, c)
        s.move(t, CELLREG, cells)
        s.move(t, PAN, 0, pan)
        s.move(t, ACROSS + LB, {ONE: 0, TWO: 0, THREE: 0, FOUR: 40}[t])
        s.move(t, ACROSS + LA, 0)
        s.move(t, ACROSS + LC, {ONE: 0, TWO: 80, THREE: 0, FOUR: 0}[t])
        s.move(t, LAYERS, 0b11110)
        s.store(t, 0x8000, rules[t])
        dark = {k: (0, 0, 0) for k in skies[t]}
        s.store(t, 0x8C00, sky(dark))                    # it comes and goes with the rest
        s.store(t + 14, 0x8C00, sky(mix(dark, skies[t], .45)))
        s.store(t + 28, 0x8C00, sky(skies[t]))
        last = skies[t] if t < FOUR else DAWN2
        s.store(t + SCENE - 32, 0x8C00, sky(mix(dark, last, .45)))
        s.store(t + SCENE - 16, 0x8C00, sky(dark))
    for k in range(1, 11):                               # the day comes
        s.store(FOUR + 150 + k * 60, 0x8C00, sky(mix(DAWN1, DAWN2, k / 10)))
    for t in (ONE, TWO, THREE, FOUR):
        for k in range(8):
            s.move(t + 5 * k, FADE, k)
            s.move(t + SCENE - 42 + 5 * k, FADE, 7 - k)

    # --- 1: the lake
    for k, c in enumerate("MOONMERE"):
        x = 64 + k * 64 + 32
        t0 = 150 + k * 10
        pts = []
        for j in range(60):
            age = j * 8
            rise = 150 * math.exp(-age / 34)             # each comes up out of the water
            left = 600 - t0 - age
            out = max(0, 60 - left) ** 2 * .06
            pts.append((x, 150 + rise + 5 * math.sin((age + t0) / 26 + k * .8) + out))
        p = s.path(pts, 3, [0] * len(pts))
        s.add(t0, 600 - t0, A["word"][c], path=p, front=1)
        s.add(t0 + 4, 32, A["ring"], x, SHORE + 6, front=0, plain=True)
    r = np.random.default_rng(55)
    for scene, n in ((ONE, 12), (FOUR, 5)):              # lights over the water
        for k in range(n):
            x0, y0 = r.uniform(30, 610), r.uniform(150, 215)
            pts = [(x0 + 34 * math.sin(j / 7 + k) + j * r.uniform(-.2, .2), y0 + 16 * math.sin(j / 5 + 2 * k)) for j in range(SCENE // 16 + 4)]
            p = s.path(pts, 4, [0] * len(pts))
            t0 = scene + 30 + int(r.integers(0, 90))
            s.add(t0, SCENE - 80 - (t0 - scene), A["wisp" if k % 3 == 0 else "spark"], path=p, front=0)
    s.sounds.append((588, "splash", 0))
    s.sounds.append((640, "roar", 0))
    for k in range(5):
        s.add(560 + k * 16, 32, A["ring"], 500 + int(r.integers(-30, 30)), SHORE + 10 + 4 * k, front=0, plain=True)
    dragon(572, SCENE - 572 - 2, [(500, 330), (496, 250), (470, 150), (380, 80), (270, 96), (240, 170), (320, 200), (420, 160), (430, 80), (330, 40),
                                  (180, 60), (90, 130), (150, 190), (290, 170), (480, 110), (720, 60), (1000, 20)])

    # --- 2: the meadows
    pts = [(-90 + 330 * (1 - math.exp(-j / 26)) + .5 * j, 150 + 9 * math.sin(j / 5.5) - 12 * math.sin(j / 21)) for j in range(SCENE // 8 + 4)]
    ship(TWO, SCENE - 2, pts, True)
    for t in range(TWO, THREE - 170, 13):                # petals on the wind
        s.add(t, 160, A["petal"], 660, int(r.integers(40, 330)), vx=int(r.integers(-84, -56)), vy=int(r.integers(-6, 16)), front=0 if r.random() < .5 else 2, bits=0)
    dragon(TWO + 330, SCENE - 334, [(720, 90), (560, 60), (420, 100), (330, 60), (200, 50), (120, 120), (200, 230), (360, 262), (500, 210), (560, 110),
                                    (460, 50), (330, 70), (240, 180), (330, 260), (520, 240), (760, 160), (1100, 60)], plain=True)
    s.sounds.append((TWO + 344, "roar", 0))

    # --- 3: under the mountain
    way = [(-60, 120), (80, 90), (220, 130), (330, 190), (450, 170), (500, 100), (420, 50), (290, 60), (180, 120), (150, 200), (250, 236), (400, 220),
           (540, 160), (600, 80), (500, 40), (330, 50), (170, 80), (60, 150), (100, 220), (260, 236), (430, 200), (560, 130), (740, 90), (1100, 50)]
    dp = dragon(THREE + 40, SCENE - 44, way, 2.8, True, 24)
    for t0, long_ in ((THREE + 190, 84), (THREE + 420, 100), (THREE + 660, 120), (THREE + 860, 80)):
        s.sounds.append((t0 - 14, "roar", 0))
        for k in range(0, long_, 5):                     # what it breathes
            t = t0 + k
            age = t - (THREE + 40)
            (x0, y0), (x1, y1) = s.at(dp, age), s.at(dp, age + 6)
            n = math.hypot(x1 - x0, y1 - y0) or 1
            ux, uy = (x1 - x0) / n, (y1 - y0) / n
            v = 92 + int(r.integers(-10, 10))
            s.add(t, 32, A["fire"], x0 + ux * 26, y0 + uy * 26 + 4, vx=int(np.clip(ux * v, -127, 127)), vy=int(np.clip(uy * v + r.integers(-9, 9), -127, 127)), front=0, plain=True)
            if k % 15 == 0:
                s.add(t, 15, A["glow"], x0 + ux * 50, y0 + uy * 50, vx=int(ux * 44), vy=int(uy * 44), front=0, plain=True)
                s.sounds.append((t, "fire", k // 15 & 1))
    for t in range(THREE, FOUR - 124, 7):
        s.add(t, 120, A["ember"], int(r.integers(0, 640)), int(r.integers(280, 350)), vx=int(r.integers(-9, 9)), vy=int(r.integers(-34, -18)), front=0 if r.random() < .4 else 3)

    # --- 4: the day
    pts = [(730 - 430 * (1 - math.exp(-j / 40)) - .35 * j, 132 + 7 * math.sin(j / 6)) for j in range(SCENE // 8 + 4)]
    ship(FOUR + 20, SCENE - 24, pts)
    dragon(FOUR + 140, SCENE - 146, [(-60, 60), (90, 80), (200, 150), (320, 190), (430, 150), (520, 70), (430, 30), (290, 50), (150, 110), (110, 180), (220, 206),
                                     (380, 180), (500, 120), (600, 60), (520, 24), (360, 40), (160, 30), (-200, 10)])
    s.sounds.append((FOUR + 150, "roar", 0))
    for t in range(FOUR + 480, TICKS - 170, 17):
        s.add(t, 160, A["petal"], int(r.integers(60, 660)), -12, vx=int(r.integers(-30, 4)), vy=int(r.integers(14, 24)), front=0)

    for t, words in ((0, ""), (60, "each row looks somewhere else: the far shore, upside down"), (330, "a sine wave moves each row: water"),
                     (620, "sprites have reflections too"), (TWO - 44, ""), (TWO + 60, "each row goes at its own speed: a floor in perspective"),
                     (TWO + 520, "a color for each row: the sky is not in the palette"), (THREE - 44, ""), (THREE + 60, "the same wave: the air over a fire"),
                     (FOUR - 44, ""), (FOUR + 150, "720 bytes change the sky"), (FOUR + 620, "the Apple IIgs sends the rows' effects 5 bytes a frame"), (TICKS - 60, "")):
        s.say(t, words)


def main():
    args, wav, prev = sys.argv[1:], None, None
    while args and args[0] in ("-w", "-p"):
        if args[0] == "-w":
            wav = args[1]
        else:
            prev = pathlib.Path(args[1])
        args = args[2:]
    story()
    ram, song = instruments(), music()
    dst = pathlib.Path(args[0]) if args else ROOT / "src/userland/cardplay/moonmere.dat"
    dst.write_bytes(SHOW.build(ram, song))
    if prev:
        SHOW.previews(prev, (("lake", far_side(False)), ("ship", galleon()), ("meadow", meadow()), ("clouds", clouds()), ("islands", islands()),
                             ("cave", cave()), ("teeth", teeth()), ("trees", near_trees())))
    if wav:
        cardplay.write_wav(wav, ram, song, TICKS)


if __name__ == "__main__":
    main()
