#!/usr/bin/env python3
# SPDX-License-Identifier: BSD-2-Clause
# SPDX-FileCopyrightText: Copyright (c) 2026 flux and the FGX contributors
"""mkstarfall -- starfall(1)'s pictures, flight and music, one file.

    tools/mkstarfall.py [-w music.wav] [-p previews] [out]

Everything is drawn and composed here; there is no other source.  cardplay.py
describes the file.  A sixteenth note is 8 ticks and a bar 128, so the 32 bars
are 4,096 ticks, and then all of it begins again.
"""
import math
import pathlib
import sys

import numpy as np
from PIL import Image, ImageDraw, ImageFilter

import cardplay
from cardplay import (A as LA, ACROSS, B as LB, BAYER, C as LC, CELLREG, DOWN, FADE, LAYERS, NOTE, SS, Doc, Model, Show,
                      Sound, glow, noise, saw, shade, square)

ROOT = pathlib.Path(__file__).resolve().parent.parent
TICKS = 4096
BAR = 128
rng = np.random.default_rng(1977)

# ----------------------------------------------------------------- palette ---
# 16 hues of 16 shades: what the card's sprite modes take an index to be.
GRAY, STEEL, BLUE, CYAN, TEAL, GREEN, YELLOW, ORANGE = range(8)
RED, MAGENTA, PURPLE, ROCK, FIRE, ICE, PINK, VIOLET = range(8, 16)

STOPS = {
    GRAY: [(0, 0, 0), (120, 120, 126), (255, 255, 255)],
    STEEL: [(6, 8, 18), (80, 98, 130), (222, 236, 255)],
    BLUE: [(0, 0, 24), (20, 70, 210), (190, 220, 255)],
    CYAN: [(0, 12, 24), (0, 160, 200), (210, 255, 255)],
    TEAL: [(0, 14, 16), (0, 120, 110), (170, 255, 230)],
    GREEN: [(0, 16, 0), (40, 180, 40), (220, 255, 200)],
    YELLOW: [(24, 14, 0), (220, 170, 20), (255, 255, 210)],
    ORANGE: [(24, 6, 0), (230, 100, 10), (255, 230, 180)],
    RED: [(24, 0, 0), (210, 30, 30), (255, 210, 200)],
    MAGENTA: [(24, 0, 20), (210, 30, 160), (255, 210, 245)],
    PURPLE: [(12, 0, 28), (120, 50, 210), (230, 210, 255)],
    ROCK: [(10, 6, 4), (120, 92, 70), (240, 222, 200)],
    FIRE: [(40, 0, 0), (220, 40, 0), (255, 170, 20), (255, 255, 220)],
    ICE: [(0, 4, 40), (30, 90, 220), (120, 200, 255), (255, 255, 255)],
    PINK: [(16, 0, 20), (170, 40, 130), (255, 170, 200)],
    VIOLET: [(6, 2, 22), (70, 44, 150), (190, 160, 255)],
}


PAL = cardplay.palette(STOPS)

# ----------------------------------------------------------------- drawing ---
SHOW = Show(TICKS, PAL)
cell, cut, tiles, anim = SHOW.cell, SHOW.cut, SHOW.tiles, SHOW.anim


def fighter():
    m = Model(48, 48)
    m.poly([(3, -4), (22, 9), (22, 14), (12, 13), (3, 15)], 5, STEEL, 9, mirror=True)
    m.poly([(19, 2), (21.5, 2), (22.5, 15), (18.5, 15)], 7, RED, 11, .8, mirror=True)
    m.poly([(7, 1), (15, 8), (15, 10), (7, 7)], 7, BLUE, 10, .8, mirror=True)
    m.poly([(4, 8), (9, 8), (8.5, 19), (4.5, 19)], 8, GRAY, 8, 1.2, mirror=True)
    m.poly([(0, -22), (3, -12), (5, 2), (4, 17), (-4, 17), (-5, 2), (-3, -12)], 11, STEEL, 11, 2)
    m.oval(0, -4, 2.4, 6, 14, CYAN, 12)
    m.poly([(1.6, 12), (5, 19), (3, 20)], 13, RED, 10, .7, mirror=True)
    return m


def raider():
    """All in one hue: recolored on the card, it is every squadron's."""
    m = Model(32, 32)
    m.poly([(2, -3), (13, -13), (14.5, -3), (9, 8), (3, 6)], 5, RED, 9, 1.2, mirror=True)
    m.poly([(12, -14), (14, -14), (15, 4), (12.5, 4)], 8, RED, 12, .7, mirror=True)
    m.poly([(0, 14), (4, 5), (4, -8), (-4, -8), (-4, 5)], 10, RED, 10, 1.6)
    m.oval(0, 4, 2, 4, 13, RED, 15)
    return m


def gunship():
    m = Model(48, 48)
    m.poly([(4, -14), (20, -19), (23, -5), (18, 12), (5, 9)], 6, PURPLE, 9, 1.6, mirror=True)
    m.poly([(9, -12), (17, -14), (18, -6), (10, -4)], 9, STEEL, 10, 1, mirror=True)
    m.oval(14, 7, 3.2, 8, 11, GRAY, 9, mirror=True)
    m.poly([(0, 21), (6, 9), (7, -16), (-7, -16), (-6, 9)], 11, PURPLE, 11, 2.2)
    m.oval(0, 6, 3.2, 5.5, 14, ORANGE, 13)
    m.oval(0, -9, 3, 3, 14, RED, 9, glow=True)
    return m


def mothership():
    m = Model(192, 128)
    m.poly([(10, -44), (60, -52), (92, -22), (94, 6), (66, 30), (34, 40), (10, 34)],
           10, STEEL, 8, 3, mirror=True)
    m.poly([(70, -38), (88, -20), (90, 2), (74, 12), (64, -8)], 15, PURPLE, 9, 2, mirror=True)
    m.poly([(26, -44), (52, -48), (58, -30), (30, -24)], 15, GRAY, 9, 2, mirror=True)
    for x in (34, 44, 54):
        m.poly([(x, -20), (x + 6, -21), (x + 6, 14), (x, 16)], 14, STEEL, 10, 1, mirror=True)
    m.poly([(60, 14), (72, 10), (70, 44), (62, 44)], 17, GRAY, 9, 1.4, mirror=True)
    m.oval(66, 45, 4, 4, 18, FIRE, 12, glow=True, mirror=True)
    m.poly([(0, 60), (16, 38), (22, -30), (12, -56), (-12, -56), (-22, -30), (-16, 38)],
           20, STEEL, 10, 4)
    m.poly([(8, -50), (12, -24), (8, 30), (4, 30), (4, -50)], 24, PURPLE, 11, 1.2, mirror=True)
    m.oval(0, 10, 11, 14, 27, GRAY, 8)
    m.oval(0, 10, 7.5, 10, 30, RED, 8, glow=True)
    m.oval(-1, 6, 3.5, 4.5, 31, RED, 12, glow=True)
    for y in range(-46, -20, 8):
        m.oval(0, y, 2, 2, 27, CYAN, 14, glow=True)
    for x, y in ((80, -14), (82, -4), (78, 4), (28, 26), (40, -38), (48, -40)):
        m.oval(x, y, 1.6, 1.6, 20, YELLOW, 14, glow=True, mirror=True)
    return m


def asteroid(turn, size=32):
    """A lumpy ball, turned about an upright axis."""
    n = size * 3
    y, x = np.mgrid[0:n, 0:n]
    x, y = (x - n / 2 + .5) / (n / 2), (y - n / 2 + .5) / (n / 2)

    def lump(px, py, pz):
        a = 0
        for k, (u, v, w, s) in enumerate(((2.1, .7, 1.3, .1), (.9, 2.6, 1.7, 1.9), (3.3, 2.9, 3.7, .7),
                                          (5.1, 4.3, 5.9, 2.2))):
            a = a + np.sin(px * u + s) * np.sin(py * v + s * 2) * np.sin(pz * w + s * 3) / (1 + k * .7)
        return a

    r = np.full((n, n), .78)
    for _ in range(4):                      # where the ray meets the surface, near enough
        z = np.sqrt(np.clip(r ** 2 - x ** 2 - y ** 2, 0, None))
        X, Z = x * math.cos(turn) + z * math.sin(turn), -x * math.sin(turn) + z * math.cos(turn)
        r = .78 + .17 * lump(X * 2, y * 2, Z * 2)
    solid = x ** 2 + y ** 2 < r ** 2
    z = np.sqrt(np.clip(r ** 2 - x ** 2 - y ** 2, 0, None))
    X, Z = x * math.cos(turn) + z * math.sin(turn), -x * math.sin(turn) + z * math.cos(turn)
    bumps = z + .05 * lump(X * 7, y * 7, Z * 7)
    gy, gx = np.gradient(bumps * n / 2)
    light = np.clip((gx * .55 + gy * .6 + .6) / np.sqrt(gx ** 2 + gy ** 2 + 1), 0, 1)
    box = lambda a: a.reshape(size, 3, size, 3).mean((1, 3))
    cover = box(solid.astype(float))
    return shade(2 + 11 * box(light * solid) / np.maximum(cover, .01), np.full((size, size), ROCK), cover > .5)


def blast(k, size=48, frames=8):
    y, x = np.mgrid[0:size, 0:size] - size / 2 + .5
    d = np.hypot(x, y) / (size / 2)
    a = np.arctan2(y, x)
    n = noise(size, size, 6, 50) * .6 + noise(size, size, 12, 51) * .7
    t = (k + .6) / frames
    edge = .35 + .62 * t ** .5 + .16 * (np.sin(a * 5 + 1) + np.sin(a * 9 + k * .4)) * .5
    hole = max(0, (t - .45) * 1.7)
    body = (d < edge * (.6 + .55 * n)) & (d > hole * (.4 + .8 * n))
    heat = 15 * (1.25 - t) * (1.15 - d * .7) * (.7 + .5 * n)
    return shade(np.clip(heat, 2, 15), np.full(d.shape, FIRE), body, 1.0)


def flame(k):
    y, x = np.mgrid[0:32, 0:16]
    long_ = (26, 31, 23, 29)[k]
    t = y / long_
    wide = 5.2 * np.clip(1 - t, 0, 1) ** .7 * (1 + .12 * np.sin(y * .9 + k * 2))
    v = np.clip(1 - np.abs(x - 7.5) / np.maximum(wide, .01), 0, 1) * np.clip(1.15 - t, 0, 1)
    return shade(v * 17 + 2, np.full((32, 16), ICE), v > .04, .8)


def bolt():
    y, x = np.mgrid[0:16, 0:16]
    v = np.clip(1 - np.abs(np.abs(x - 7.5) - 5) / 2.2, 0, 1) * np.clip(1.1 - np.abs(y - 7.5) / 8, 0, 1)
    return shade(v * 15 + 3, np.full((16, 16), CYAN), v > .12, .3)


def spark(k):
    y, x = np.mgrid[0:16, 0:16]
    d = np.hypot(x - 7.5, y - 7.5) / (5.5 + .9 * k)
    return shade(np.clip(17 * (1.1 - d), 3, 15), np.full((16, 16), ORANGE), d < 1, .3)


def shield():
    y, x = np.mgrid[0:64, 0:64] - 31.5
    d = np.hypot(x, y) / 31.5
    v = np.where(d < 1, .12 + .9 * d ** 5, 0) + .5 * np.clip(1 - np.hypot(x + 13, y + 15) / 9, 0, 1)
    hexes = (np.sin(x * .55) + np.sin(x * .275 + y * .48) + np.sin(x * .275 - y * .48)) > 1.1
    b = np.tile(BAYER, (16, 16))
    return shade(np.clip(v * 14 + hexes * 3, 1, 15), np.full(d.shape, CYAN), (d < 1) & (v + hexes * .3 > b * .55), .6)


def streak():
    y, x = np.mgrid[0:64, 0:16]
    v = np.clip(1 - np.abs(x - 7.5) / 1.6, 0, 1) * (y / 63) ** 1.6
    return shade(v * 15 + 1, np.full((64, 16), ICE), v > .05, .5)


def beam():
    y, x = np.mgrid[0:64, 0:32]
    v = np.clip(1.05 - np.abs(x - 15.5) / (13 + 2 * np.sin(y / 64 * 2 * math.pi * 2)), 0, 1)
    return shade(v ** .8 * 15 + 1, np.full((64, 32), MAGENTA), v > .06, .8)


def letters(text):
    """Chrome capitals, 64 x 64, drawn as strokes of my own."""
    strokes = {
        "S": [(50, 14, 18, 14), (18, 14, 14, 20), (14, 20, 14, 26), (14, 26, 18, 32), (18, 32, 46, 32),
              (46, 32, 50, 38), (50, 38, 50, 44), (50, 44, 46, 50), (46, 50, 14, 50)],
        "T": [(12, 14, 52, 14), (32, 14, 32, 50)],
        "A": [(12, 50, 28, 14), (28, 14, 36, 14), (36, 14, 52, 50), (20, 38, 44, 38)],
        "R": [(14, 50, 14, 14), (14, 14, 44, 14), (44, 14, 50, 20), (50, 20, 50, 27), (50, 27, 44, 33),
              (44, 33, 14, 33), (32, 33, 50, 50)],
        "F": [(14, 50, 14, 14), (14, 14, 50, 14), (14, 32, 42, 32)],
        "L": [(14, 14, 14, 50), (14, 50, 50, 50)],
    }
    out = {}
    for ch in sorted(set(text)):
        n = 64 * SS
        im = Image.new("L", (n, n))
        d = ImageDraw.Draw(im)
        r = 5.2 * SS
        for x0, y0, x1, y1 in strokes[ch]:
            d.line([(x0 * SS, y0 * SS), (x1 * SS, y1 * SS)], fill=255, width=int(2 * r))
            for x, y in ((x0, y0), (x1, y1)):
                d.ellipse([x * SS - r, y * SS - r, x * SS + r, y * SS + r], fill=255)
        mask = np.asarray(im) > 0
        soft = np.asarray(im.filter(ImageFilter.GaussianBlur(2.4 * SS)), float) / 255
        gy, gx = np.gradient(soft * 3.4 * SS)
        light = (-gx * -.4 - gy * -.8 + .35) / np.sqrt(gx ** 2 + gy ** 2 + .3)
        yy = np.mgrid[0:n, 0:n][0] / SS
        chrome = np.where(yy < 32, 8 + (yy - 9) * .28, 4 + (yy - 32) * .42)
        box = lambda a: a.reshape(64, SS, 64, SS).mean((1, 3))
        cover = box(mask.astype(float))
        lev = box((chrome + light * 5.5) * mask) / np.maximum(cover, .01)
        out[ch] = shade(np.where(cover < .85, lev * .5, lev), np.full((64, 64), BLUE), cover > .45, .4)
    return out


# ------------------------------------------------------------- cells, maps ---


def star_cells():
    out = []
    for _ in range(10):
        a = np.zeros((28, 24), np.uint8)
        for _ in range(rng.integers(1, 4)):
            y, x = rng.integers(1, 27), rng.integers(1, 23)
            s = rng.integers(5, 14)
            a[y, x] = rng.choice([GRAY, ICE, ICE, YELLOW, VIOLET]) * 16 + s
        out.append(cell(a))
    y, x = 13, 11                           # and one bright one
    a = np.zeros((28, 24), np.uint8)
    for d in range(1, 5):
        for dy, dx in ((0, d), (0, -d), (d, 0), (-d, 0)):
            a[y + dy, x + dx] = ICE * 16 + 13 - 3 * d
    a[y, x] = ICE * 16 + 15
    out.append(cell(a))
    return out


def plate(w=1, h=1, hue=STEEL, tone=6.5, seed=0):
    """A panel of the station, with a lit edge above and left, a dark one below."""
    H, W = h * 28, w * 24
    lev = tone + (noise(H * 2, W * 2, 4, 900 + seed)[:H, :W] - .5) * 1.4
    lev[0], lev[:, 0] = tone + 3, tone + 2
    lev[-1], lev[:, -1] = 1.5, 2
    lev[-2], lev[:, -2] = tone - 2, tone - 1.5
    for y in (4, H - 6):
        for x in (4, W - 6):
            lev[y, x], lev[y + 1, x + 1] = tone + 5, 2
    return lev, np.full((H, W), hue)


def station():
    """{name: table of cells}"""
    t = {}
    put = lambda name, lev, hue: t.__setitem__(name, cut(shade(lev, hue, np.ones(lev.shape, bool), .5)))
    for k in range(5):
        put("plate%d" % k, *plate(seed=k, tone=(6.5, 6, 7, 5.5, 6.5)[k], hue=(STEEL, STEEL, GRAY, STEEL, GRAY)[k]))
    lev, hue = plate(2, 1, seed=9)
    lev[10:12, 6:42], lev[16:18, 6:42] = 3, 9
    put("wide", lev, hue)
    lev, hue = plate(seed=11)                # louvres
    for y in range(6, 22, 4):
        lev[y:y + 2, 4:20], lev[y + 2, 4:20] = 1.5, 10
    put("vent", lev, hue)
    lev, hue = plate(seed=12)                # a window row
    lev[8:20, 3:21] = 2
    for x in range(4, 20, 4):
        lev[10:18, x:x + 3], hue[10:18, x:x + 3] = 13, YELLOW
    put("windows", lev, hue)
    lev, hue = plate(seed=13)
    lev[11:17, 9:15], hue[11:17, 9:15] = 14, RED
    lev[12:14, 10:12] = 15
    put("lamp", lev, hue)
    lev, hue = plate(seed=14)                # pipes, across
    for y, hu in ((6, ORANGE), (13, TEAL), (20, GRAY)):
        for d, s in enumerate((6, 11, 13, 10, 6, 3)):
            lev[y + d - 2], hue[y + d - 2] = s, hu
    put("pipes", lev, hue)
    # The trench: a wall, a floor with lights, a wall.
    W = 24 * 4
    lev = np.full((28, W), 3.0) + (noise(56, W * 2, 4, 77)[:28, :W] - .5)
    hue = np.full((28, W), BLUE)
    for x in range(0, 14):
        lev[:, x], hue[:, x] = 8 - x * .45, STEEL
        lev[:, W - 1 - x], hue[:, W - 1 - x] = 2.5 + x * .1, STEEL
    lev[:, 14:18] = 1
    for x in (30, 62):
        lev[4:12, x:x + 4], hue[4:12, x:x + 4] = 14, CYAN
    lev[20:22, 18:78] = 6
    put("trench", lev, hue)
    # A dome, 3 by 3, and a turret, 2 by 2.
    for name, n, r, hu in (("dome", 3, 33, TEAL), ("turret", 2, 19, ROCK)):
        lev, hue = plate(n, n, seed=20 + n)
        H, W = lev.shape
        y, x = np.mgrid[0:H, 0:W]
        d = np.hypot(x - W / 2 + .5, y - H / 2 + .5)
        z = np.sqrt(np.clip(r * r - d * d, 0, None))
        l = np.clip((-(x - W / 2) * .5 - (y - H / 2) * .55 + z * .7) / r, 0, 1)
        sh = np.hypot(x - W / 2 - 7, y - H / 2 - 9) < r + 1
        lev = np.where(sh, lev * .45, lev)
        lev = np.where(d < r + 3, 4 + 6 * (y < H / 2), lev)
        rib = (np.abs(np.sin(np.arctan2(y - H / 2, x - W / 2) * 6)) < .13) | (np.abs(d - r * .62) < .8)
        lev = np.where(d < r, 3 + 12 * l - 2.5 * rib, lev)
        hue = np.where(d < r, hu, hue)
        if name == "turret":
            for dx in (-7, 4):
                lev[H // 2:, W // 2 + dx:W // 2 + dx + 4] = [12, 9, 6, 3]
                hue[H // 2:, W // 2 + dx:W // 2 + dx + 4] = GRAY
        put(name, lev, hue)
    lev, hue = plate(4, 3, GRAY, 4.5, 31)    # a landing pad
    H, W = lev.shape
    y, x = np.mgrid[0:H, 0:W]
    d = np.hypot(x - W / 2 + .5, y - H / 2 + .5)
    ring = (np.abs(d - 34) < 1.6)
    lev[ring], hue[ring] = 12, YELLOW
    h_ = ((np.abs(np.abs(x - W / 2 + .5) - 10) < 2.6) & (np.abs(y - H / 2 + .5) < 15)) | \
         ((np.abs(y - H / 2 + .5) < 2.6) & (np.abs(x - W / 2 + .5) < 10))
    lev[h_], hue[h_] = 12, YELLOW
    for yy, xx in ((6, 6), (6, W - 9), (H - 9, 6), (H - 9, W - 9)):
        lev[yy:yy + 3, xx:xx + 3], hue[yy:yy + 3, xx:xx + 3] = 14, GREEN
    put("pad", lev, hue)
    # The station's near and far edges: ragged, with space beyond.
    for name, flip in (("edge_near", False), ("edge_far", True)):
        a = np.zeros((28, 24 * 16), np.uint8)
        for c in range(0, 16, 2):
            deep = int(rng.integers(8, 26))
            lev, hue = plate(2, 1, seed=40 + c)
            lev[deep - 2:deep] = 10 if flip else 2
            b = shade(lev, hue, np.ones(lev.shape, bool), .5)
            b[deep:] = 0
            a[:, c * 24:c * 24 + 48] = b[::-1] if flip else b
        t[name] = cut(a)
    return t


def station_map(rows):
    """Rows of the station, the first the farthest on."""
    t = station()
    m = np.zeros((rows, 16), int)
    pick = lambda: t[rng.choice(["plate0", "plate0", "plate1", "plate2", "plate3", "plate4", "vent", "windows",
                                 "lamp", "pipes"], p=[.16, .12, .14, .12, .12, .12, .07, .07, .04, .04])][0, 0]
    for y in range(rows):
        for x in range(16):
            m[y, x] = pick()
    for y in range(1, rows - 1):
        m[y, 10:14] = t["trench"][0]
    for y in range(2, rows - 5, 6):
        k = (y // 6) % 3
        if k == 0:
            m[y:y + 3, 1:5] = t["pad"]
            m[y + 1:y + 3, 7:9] = t["turret"]
        elif k == 1:
            m[y:y + 3, 5:8] = t["dome"]
            m[y + 2:y + 4, 1:3] = t["turret"]
        else:
            m[y:y + 3, 1:4] = t["dome"]
            m[y + 1, 6:8] = t["wide"][0]
            m[y + 3, 14:16] = t["wide"][0]
    m[0] = t["edge_far"][0]
    m[-1] = t["edge_near"][0]
    return m


def haze():
    """Clouds that repeat, 16 cells by 8, in two hues, stippled at their edges; and
    the two rows they thin out over at their far end and at their near one."""
    H, W = 224, 384
    n = noise(H, W, 56, 5, 64) * .55 + noise(H, W, 28, 6, 32) * .28 + noise(H, W, 14, 7, 16) * .17
    tint = noise(H, W, 56, 8, 64)
    v = np.clip((n - .47) / .3, 0, 1)
    b = np.tile(BAYER, (H // 4, W // 4))
    hue = np.where(tint + (b - .5) * .25 > .52, PINK, VIOLET)
    draw = lambda v: shade(v * 13 + 2, hue, v > b * .45 + .02, 1.0)
    up = np.clip((np.arange(H) + .5) / 56, 0, 1)[:, None]
    return cut(draw(v)), cut(draw(v * up)[:56]), cut(draw(v * up[::-1])[-56:])


def girder():
    """A bridge over everything, 16 cells by 3."""
    H, W = 84, 384
    m = np.zeros((H, W), np.uint8)
    y, x = np.mgrid[0:H, 0:W]
    for y0 in (6, 62):                       # two booms
        for d in range(16):
            m[y0 + d] = STEEL * 16 + (5, 12, 14, 12, 10, 9, 9, 8, 8, 7, 7, 6, 5, 4, 3, 2)[d]
        for c in range(4, W, 16):
            m[y0 + 6:y0 + 9, c:c + 3] = GRAY * 16 + 13
            m[y0 + 8, c:c + 3] = GRAY * 16 + 3
    zig = np.abs(((x + 24) % 96) - 48)       # and a lattice
    brace = (np.abs(zig - (y - 22) * 48 / 40) < 5) & (y >= 22) & (y < 62)
    m[brace] = STEEL * 16 + 7
    m[brace & (np.abs(zig - (y - 22) * 48 / 40) < 1.5)] = STEEL * 16 + 11
    for c in range(24, W, 96):
        m[30:52, c - 9:c + 9] = ROCK * 16 + 5
        m[32:50, c - 7:c + 7] = ROCK * 16 + 8
        m[38:43, c - 3:c + 3] = RED * 16 + 14
    return cut(m)


# -------------------------------------------------------------- the planet ---
def planet(size=320):
    """Most of a banded world with a ring, for the bitmap's lower right corner."""
    y, x = np.mgrid[0:size, 0:size]
    cx, cy, r = size * .74, size * .74, size * .46
    dx, dy = (x - cx) / r, (y - cy) / r
    d = np.hypot(dx, dy)
    z = np.sqrt(np.clip(1 - d * d, 0, None))
    tilt = dy * math.cos(.35) + dx * math.sin(.35)
    along = dx * math.cos(.35) - dy * math.sin(.35)
    warp = noise(size + 100, size + 100, 25, 60)[:size, :size]
    band = np.sin(tilt * 15 + 2.2 * warp + 1.2 * np.sin(along * 5 + tilt * 9)) * .5 + .5
    light = np.clip(-dx * .62 - dy * .50 + z * .55, 0, 1)
    hue = np.where(band > .62, ORANGE, np.where(band > .3, ROCK, PINK))
    lev = light * (6 + 3.5 * band) + .6
    out = shade(lev, hue, d < 1, 1.0)
    air = (d >= 1) & (d < 1.035) & (light * 0 + (-dx * .62 - dy * .5) > .1)
    out[air] = PINK * 16 + 3
    u = dx * math.cos(-.42) - dy * math.sin(-.42)    # the ring, a thin ellipse
    v = (dx * math.sin(-.42) + dy * math.cos(-.42)) / .20
    q = np.hypot(u, v)
    ring = (q > 1.25) & (q < 1.75) & ~((q > 1.50) & (q < 1.55))
    front = v > 0
    shadow = (d < 1.0)
    b = np.tile(BAYER, (size // 4, size // 4))
    lv = 4 + 2 * np.sin(q * 40)
    drawn = ring & (front | ~shadow) & (b < .82)
    out = np.where(drawn, (YELLOW * 16 + np.clip(lv, 2, 12).astype(int)).astype(np.uint8), out)
    return out


# ------------------------------------------------------------- the DOC's RAM ---
W_SAW = 1                       # eight of these, from dull to bright
W_PULSE = 9                     # four
W_SOFT = 13
W_BELL = 14
S_KICK, S_SNARE, S_HAT, S_BOOM, S_ZAP, S_WIND = 0x20, 0x30, 0x40, 0x80, 0x50, 0xC0


def instruments():
    s = Sound()
    for k, n in enumerate((2, 3, 5, 7, 10, 14, 20, 28)):
        s.wave(W_SAW + k, saw(n))
    for k, (n, d) in enumerate(((5, .5), (9, .4), (15, .3), (22, .22))):
        s.wave(W_PULSE + k, square(n, d))
    s.wave(W_SOFT, [(1, 1, 0), (2, .35, .3), (3, .12, 0)])
    s.wave(W_BELL, [(1, 1, 0), (3, .3, 1), (4, .5, 0), (7, .22, 0), (11, .1, 0)])
    r = np.random.default_rng(9)
    t = np.arange(4096) / cardplay.RATE
    kick = np.sin(2 * math.pi * (47 * t + 7.5 * (1 - np.exp(-t * 34)) / 3.0)) * np.exp(-t * 17)
    kick += r.normal(0, .5, 4096) * np.exp(-t * 900)
    s.sample(S_KICK, np.tanh(kick * 1.5), 4096)
    nz = r.normal(0, .55, 4096)
    snare = (nz - .4 * np.roll(nz, 1)) * np.exp(-t * 21) + .7 * np.sin(2 * math.pi * 188 * t) * np.exp(-t * 34)
    s.sample(S_SNARE, np.tanh(snare * 1.3), 4096)
    nz = r.normal(0, .5, 2048)
    s.sample(S_HAT, np.tanh((nz - np.roll(nz, 1)) * .9) * np.exp(-t[:2048] * 75), 2048)
    f = 190 + 1500 * np.exp(-t * 26)
    s.sample(S_ZAP, np.sign(np.sin(2 * math.pi * np.cumsum(f) / cardplay.RATE)) * .5 * np.exp(-t * 24), 4096)
    t = np.arange(16384) / cardplay.RATE
    nz = np.cumsum(r.normal(0, 1, 16384))
    nz = nz - np.convolve(nz, np.ones(161) / 161, "same")
    s.sample(S_BOOM, np.tanh(nz / nz.std() * .9) * np.exp(-t * 6.5) * (1 - np.exp(-t * 300)), 16384)
    nz = r.normal(0, 1, 16384)
    nz = np.convolve(np.concatenate([nz[-32:], nz, nz[:32]]), np.hanning(9) / 4, "same")[32:-32]
    s.sample(S_WIND, nz / np.abs(nz).max(), 16384)
    s.ram[S_WIND * 256 + 16376:S_WIND * 256 + 16384] = np.clip(128 + 126 * nz[-8:] / np.abs(nz).max(), 1, 255)
    return s.ram


# ---------------------------------------------------------------- the music ---
CHORDS = {"Am": (57, 60, 64), "F": (53, 57, 60), "C": (55, 60, 64), "G": (55, 59, 62), "Dm": (57, 62, 65),
          "Bb": (58, 62, 65), "E": (56, 59, 64), "Em": (55, 59, 64)}
ROOTS = {"Am": 33, "F": 29, "C": 36, "G": 31, "Dm": 38, "Bb": 34, "E": 28, "Em": 28}
SONG = ("Am Am F G " "Am Am F F C C G G " "Dm Dm Bb Bb F F E E " "Am F C G Am F Dm E " "F G Am Am").split()


def music(script):
    d = Doc(TICKS)
    start, tune, vol, hit = d.start, d.tune, d.vol, d.hit

    # Oscillators.  0 and 1, and page 0, are the kernel's bell.
    PAD, BASS, ARP, ECHO, LEAD, LECHO = range(2, 8), (8, 9), 10, 11, (12, 13), 14
    KICK, SNARE, HAT, ZAP, BOOM, WIND = (15, 16), (17, 18), 19, (20, 21), (22, 23), 24
    for k, o in enumerate(PAD):
        start(o, W_SAW + 1, 0, k & 1)
    for k, o in enumerate(BASS):
        start(o, W_SAW + 4, 0, k)
    start(ARP, W_PULSE + 1, 0, 0)
    start(ECHO, W_PULSE, 0, 1)
    for k, o in enumerate(LEAD):
        start(o, W_PULSE + 2, 0, k)
    start(LECHO, W_PULSE, 0, 1)
    for k in (0, 1):
        start(KICK[k], S_KICK, 0x24, k)
        start(SNARE[k], S_SNARE, 0x24, k)
        start(ZAP[k], S_ZAP, 0x24, k)
        start(BOOM[k], S_BOOM, 0x36, k)
    start(HAT, S_HAT, 0x1B, 0)
    start(WIND, S_WIND, 0x36, 1)
    for o in (*PAD, *BASS, ARP, ECHO, *LEAD, LECHO, WIND):
        vol(0, o, 0)
        d.free(o)
    d.set(0, WIND, 0)
    d.set(0, 0x20 + WIND, 1)

    # Pads: the three notes, each on both sides a little apart.
    level = lambda b: (30 if b < 2 else 44 if b < 4 else 34 if b < 12 else 46 if b < 20 else 36 if b < 28 else 50)
    for b, name in enumerate(SONG):
        t0 = b * BAR
        fresh = b == 0 or SONG[b - 1] != name
        last = b == 31 or SONG[b + 1] != name
        for k in range(6):
            tune(t0, PAD[k], NOTE(CHORDS[name][k // 2]) * (1.0035 if k & 1 else .9965))
            for t in range(0, BAR, 8):
                up = min(1, (t + 10) / 40) if fresh else 1
                down = min(1, (BAR - t + 4) / 24) if last else 1
                pump = 1 if b < 4 or b >= 28 or 12 <= b < 20 else .55 + .45 * min(1, (t % 32) / 24)
                vol(t0 + t, PAD[k], 1.9 * level(b) * up * down * pump)
        for t in range(0, BAR, 16):              # opening and closing
            bright = 1 + 2.6 * (.5 - .5 * math.cos((b * BAR + t) / 1024 * 2 * math.pi))
            for k in range(6):
                d.set(t0 + t, 0x80 + PAD[k], W_SAW + int(bright))

    # Bass: eighths that go up an octave, or long notes over the station.
    for b, name in enumerate(SONG):
        root = ROOTS[name] + (12 if ROOTS[name] < 31 else 0)
        if b < 4 or b >= 30:
            steps = [(0, 16, 0)] if b in (2, 3, 30, 31) else []
        elif 12 <= b < 20:
            steps = [(0, 6, 0), (6, 2, 0), (8, 5, 0), (14, 2, 7)]
        else:
            steps = [(s, 2, 12 if s % 8 in (6,) else 0) for s in range(0, 16, 2)]
        for s, long_, up in steps:
            t0 = b * BAR + s * 8
            for k in (0, 1):
                tune(t0, BASS[k], NOTE(root + up) * (1.002 if k else .998))
            n = long_ * 8
            for t in range(0, n, 2):
                e = math.exp(-t / (18 if n < 20 else 60))
                v = 235 * (.25 + .75 * e) * min(1, (n - t) / 4)
                for k in (0, 1):
                    vol(t0 + t, BASS[k], v)
                    if t % 4 == 0:
                        d.set(t0 + t, 0x80 + BASS[k], W_SAW + 1 + int(4.9 * e))
            for k in (0, 1):
                vol(t0 + n - 1, BASS[k], 0)

    # The arpeggio, and its echo three sixteenths later on the other side.
    order = (0, 1, 2, 3, 2, 1, 4, 2, 0, 2, 1, 3, 4, 3, 2, 1)
    for b, name in enumerate(SONG):
        c = CHORDS[name]
        notes = [c[0] + 12, c[1] + 12, c[2] + 12, c[0] + 24, c[1] + 24]
        slow = 12 <= b < 20
        for s in range(0, 16, 2 if slow else 1):
            t0 = b * BAR + s * 8
            hz = NOTE(notes[order[s]])
            a = (26 + 34 * (b * 16 + s) / 64) if b < 4 else 44 if slow else 52
            if b >= 28:
                a *= 1 - (b * 16 + s - 448) / 80
            for o, late, g in ((ARP, 0, 1), (ECHO, 24, .45)):
                tune(t0 + late, o, hz)
                for t in range(0, 16 if slow else 8, 2):
                    vol(t0 + late + t, o, 2 * a * g * math.exp(-t / (9 if slow else 5)))

    # The tune.  (bar, sixteenth, long, note)
    A = [(8, 0, 6, 76), (8, 6, 2, 74), (8, 8, 4, 72), (8, 12, 4, 74), (9, 0, 10, 76), (9, 12, 4, 79),
         (10, 0, 6, 81), (10, 6, 2, 79), (10, 8, 8, 74), (11, 0, 6, 74), (11, 6, 2, 76), (11, 8, 8, 71)]
    B = [(14, 0, 12, 77), (14, 12, 4, 74), (15, 0, 14, 70), (17, 0, 8, 72), (17, 8, 8, 69), (18, 0, 16, 71),
         (19, 0, 8, 68), (19, 8, 8, 76)]
    C = [(20, 0, 4, 81), (20, 4, 2, 79), (20, 6, 6, 76), (20, 12, 4, 72), (21, 0, 6, 77), (21, 6, 6, 76),
         (21, 12, 4, 72), (22, 0, 6, 79), (22, 6, 2, 76), (22, 8, 8, 72), (23, 0, 6, 74), (23, 6, 2, 76),
         (23, 8, 8, 79), (24, 0, 4, 81), (24, 4, 2, 84), (24, 6, 6, 83), (24, 12, 4, 79), (25, 0, 6, 77),
         (25, 6, 6, 81), (25, 12, 4, 84), (26, 0, 8, 86), (26, 8, 4, 84), (26, 12, 4, 81), (27, 0, 8, 80),
         (27, 8, 8, 83)]
    D = [(28, 0, 16, 81), (29, 0, 8, 83), (29, 8, 8, 79), (30, 0, 28, 76)]
    for bar, s, long_, n in A + B + C + D:
        t0, dur = bar * BAR + s * 8, long_ * 8
        loud = 130 if 12 <= bar < 20 else 165
        for o, late, g in ((LEAD[0], 0, 1), (LEAD[1], 0, 1), (LECHO, 48, .4)):
            det = 1.003 if o == LEAD[1] else .997
            for t in range(0, dur, 4):
                bend = 1 + (.0045 * math.sin(t / 60 * 2 * math.pi * 5.2) * min(1, max(0, t - 20) / 30))
                tune(t0 + late + t, o, NOTE(n) * det * bend)
                e = min(1, (t + 3) / 6) * (.72 + .28 * math.exp(-t / 30)) * min(1, (dur - t) / 8)
                vol(t0 + late + t, o, loud * g * e)
            vol(t0 + late + dur - 1, o, 0)

    # Drums.
    for b in range(32):
        t0 = b * BAR
        full = 4 <= b < 12 or 20 <= b < 28
        for s in range(16):
            t = t0 + s * 8
            if full and s % 4 == 0 or 12 <= b < 20 and s in (0, 10) or b in (2, 3) and s % 8 == 0:
                for o in KICK:
                    hit(t, o, 255)
            if full and s % 8 == 4 or 12 <= b < 20 and s == 8:
                for o in SNARE:
                    hit(t, o, 235)
            if b in (3, 11, 19, 27) and s >= 12:             # a fill into what comes next
                for k, o in enumerate(SNARE):
                    hit(t, o, 110 + 40 * (s - 12), 512 + 40 * (s - 12))
            if full or 12 <= b < 20 and s % 2 == 0:
                hit(t, HAT, (120, 56, 92, 66)[s % 4])

    # Wind: it rises into the flight, and into the jump.
    for a, z, top in ((1.5, 4, 90), (18.5, 20, 60), (28.6, 31.0, 150)):
        lo, hi = int(a * BAR), int(z * BAR)
        for t in range(lo, hi, 4):
            u = (t - lo) / (hi - lo)
            vol(t, WIND, top * u * u)
            d.set(t, 0x20 + WIND, 1 + int(3.9 * u))
        for t in range(hi, hi + 48, 4):
            vol(t, WIND, top * (1 - (t - hi) / 48) ** 2)
        vol(hi + 48, WIND, 0)

    # What the flight says.
    for t, kind, side in script.sounds:
        if kind == "zap":
            hit(t, ZAP[side], 84, 560 + 60 * side)
        elif kind == "boom":
            hit(t, BOOM[side], 190, 620)
        else:
            for o in BOOM:
                hit(t, o, 255, 300 if o & 1 else 280)
    return d.stream()


# --------------------------------------------------------------- the flight ---
def flight():
    s = SHOW
    ship = fighter()
    A = {}
    A["ship"] = anim([ship.draw(roll=r) for r in (-.75, -.4, 0, .4, .75)], shadow=True, turns=True)
    A["flame"] = anim([flame(k) for k in range(4)], 1, 2)
    A["shield"] = anim([shield()], 0, 2)
    r = raider()
    A["raider"] = anim([r.draw(turn=k * math.pi / 8) for k in range(16)], mode=3, shadow=True, turns=True)
    A["gunship"] = anim([gunship().draw()], shadow=True)
    A["rock"] = anim([asteroid(k * math.pi / 8) for k in range(16)], 3, 0)
    A["dust"] = anim([asteroid(k * math.pi / 4 + 1, 16) for k in range(8)], 2, 3)
    A["blast"] = anim([blast(k) for k in range(8)], 2, 0, once=True)
    A["flash"] = anim([glow(64, 64, FIRE)], 0, 2)
    A["bolt"] = anim([bolt()], 0, 0)
    A["spark"] = anim([spark(0), spark(1)], 2, 0)
    A["streak"] = anim([streak()], 0, 2)
    A["warp"] = anim([streak()], 0, 0)
    A["beam"] = anim([beam()], 0, 2)
    A["muzzle"] = anim([glow(32, 32, ICE)], 0, 2)
    big = mothership().draw()
    part = [big[y:y + 64, x:x + 64] for y in (0, 64) for x in (0, 64, 128)]
    A["mother"] = []
    A["struck"] = []
    for p in part:
        n = tiles([p], True)
        A["mother"].append(anim([p], 0, 0, shadow=True, first=n))
        A["struck"].append(anim([p], 0, 3, first=n))
    word = letters("STARFALL")
    first = {c: tiles([word[c]], True) for c in word}
    A["word"] = [anim([word[c]], 0, 3, first=first[c]) for c in "STARFALL"]

    # --- the title: letters fall in one by one, ripple, and go
    for k in range(8):
        x = 64 + k * 64 + 32
        t0 = 96 + k * 12
        pts = []
        for j in range(126):
            age = j * 4
            drop = -190 * math.exp(-age / 26) * math.cos(age / 17)
            wave = 9 * math.sin((age + t0) / 25 + k * .7) * min(1, age / 120)
            left = 560 - t0 - age
            out = 0 if left > 48 else (48 - left) ** 2 * .11
            pts.append((x, 128 + drop + wave - out))
        p = s.path(pts, 2)
        s.add(t0, 560 - t0 + 20, A["word"][k], path=p, rainbow=k, front=0)
    for k in range(3):                       # a light sweeps along them
        s.add(260 + k * 14, 110, A["flash"], 40, 128, vx=82, front=0, hue=0)

    # --- near stars, streaming; many in the jump
    for t in range(0, 3560, 26):
        s.add(t, 100 if t % 52 else 84, A["streak"], rng.integers(0, 640), -40, vy=72 if t % 52 else 90, front=3)
    for t in range(3664, 4040):              # more and more of them
        if t % max(2, 9 - (t - 3664) // 26) == 0:
            s.add(t, 54, A["warp"], rng.integers(0, 640), -40, vy=126, front=3)

    # --- who comes, which way, and when each is hit
    loop = lambda u, x0, side: (x0 + side * 190 * math.sin(u * 5.2), -30 + 330 * u - 150 * math.sin(u * 6.5) ** 2 * u)
    swoop = lambda u, x0, side: (x0 + side * (420 * u - 60), 40 + 210 * math.sin(u * math.pi) + 30 * math.sin(u * 9))
    dive = lambda u, x0, side: (x0 + side * 60 * math.sin(u * 7), -30 + 420 * u)
    waves = [   # t, how, x0, side, n, apart, ticks on the way, hue, share of the way when hit
        (900, loop, 320, 1, 6, 16, 250, RED, .56), (1110, swoop, 80, 1, 6, 14, 240, GREEN, .5),
        (1290, swoop, 560, -1, 6, 14, 240, MAGENTA, .5), (1400, loop, 320, -1, 5, 16, 240, ORANGE, .52),
        (1700, swoop, 100, 1, 6, 16, 250, YELLOW, .46), (1900, dive, 220, 1, 4, 22, 240, CYAN, .45),
        (1930, dive, 430, -1, 4, 22, 240, CYAN, .48), (2140, loop, 320, 1, 7, 14, 250, RED, .55),
        (2330, swoop, 540, -1, 6, 14, 230, GREEN, .5)]
    kills = []
    for t0, how, x0, side, n, apart, way, hue, when in waves:
        count = way // 4 + 1
        pts = [how(j / (count - 1), x0, side) for j in range(count + 1)]
        p = s.path(pts, 2)
        for k in range(n):
            t = t0 + k * apart
            hit = int(way * (when + .05 * (k % 3)))
            escapes = k % 6 == 5
            life = way if escapes else hit
            s.add(t, life, A["raider"], path=p, hue=hue << 4 | 0x0, front=2, bits=8)
            if not escapes:
                x, y = s.at(p, hit)
                kills.append((t + hit, x, y, False))
            if k % 2 == 0:                   # it fires
                f = int(way * .28)
                x, y = s.at(p, f)
                s.add(t + f, 120, A["spark"], x, y + 10, vx=int((320 - x) / 10), vy=42, front=1, bits=8)
    for t0, x0, hit in ((1560, 180, 150), (1620, 460, 160), (2060, 320, 150), (2430, 170, 110), (2450, 470, 120)):
        pts = [(x0 + 26 * math.sin(j / 9), -40 + 170 * (1 - math.exp(-j / 14)) + j * .6) for j in range(66)]
        p = s.path(pts, 2)
        s.add(t0, hit, A["gunship"], path=p, front=2, bits=8)
        for q in (50, 90):
            x, y = s.at(p, q)
            for side in (-1, 1):
                s.add(t0 + q, 110, A["spark"], x + 14 * side, y + 14, vx=6 * side, vy=48, front=1, bits=8)
        for q in (30, 18):                   # struck twice: white, then gone
            x, y = s.at(p, hit - q)
            s.add(t0 + hit - q, 4, A["flash"], x, y, front=1, bits=8)
        x, y = s.at(p, hit)
        kills.append((t0 + hit, x, y, True))
    for k in range(13):                      # rocks before the first of them
        t = 560 + k * 27
        x, vy = rng.integers(40, 600), int(rng.integers(22, 40))
        life = min(260, 440 * 16 // vy)
        if k % 3 == 1:
            hit = int((150 + rng.integers(0, 60)) * 16 / vy)
            kills.append((t + hit, x + 0.0, -30 + vy * hit / 16, False))
            life = hit
            for q in range(4):
                s.add(t + hit, 60, A["dust"], x, -30 + vy * hit / 16, vx=(-26, 22, -12, 30)[q], vy=(6, 14, 38, 30)[q],
                      hue=ROCK << 4, front=2, bits=8)
        s.add(t, life, A["rock"], x, -30, vx=int(rng.integers(-5, 6)) if k % 3 != 1 else 0, vy=vy, front=2, bits=8)

    # --- the mothership
    M0, M1 = 2620, 3560
    pts = []
    for j in range((M1 - M0) // 8 + 2):
        t = j * 8
        y = -90 + 185 * (1 - math.exp(-t / 110))
        pts.append((320 + 105 * math.sin(t / 150) * min(1, t / 300), y + 7 * math.sin(t / 40)))
    mp = s.path(pts, 3)
    for k in range(6):
        ox, oy = (k % 3 - 1) * 64, (k // 3) * 64 - 32
        s.add(M0, M1 - M0, A["mother"][k], ox, oy, path=mp, front=2, bits=8)
    strikes = [2880 + k * 46 for k in range(14)]
    for n, t in enumerate(strikes):
        for k in range(6):
            s.add(t, 4, A["struck"][k], (k % 3 - 1) * 64, (k // 3) * 64 - 32, path=mp, late=t - M0,
                  hue=GRAY << 4 | 0xC, front=1, bits=8)
        x, y = s.at(mp, t - M0)
        s.add(t, 32, A["blast"], x + rng.integers(-60, 60), y + rng.integers(-20, 40), front=1, bits=8)
        s.sounds.append((t, "boom", n & 1))
    for t in range(2820, 3500, 34):          # its guns
        x, y = s.at(mp, t - M0)
        side = 1 if (t // 34) & 1 else -1
        s.add(t, 100, A["spark"], x + 66 * side, y + 44, vx=int((320 - x) / 14) - 8 * side, vy=52, front=1, bits=8)
    for t0 in (2990, 3270):                  # and its beam
        for k in range(4):
            s.add(t0, 72, A["beam"], 0, 92 + k * 64, path=mp, late=t0 - M0, front=1, bits=8)
        s.sounds.append((t0, "BOOM", 0))
    for k in range(16):                      # the end of it
        t = 3500 + k * 7
        x, y = s.at(mp, min(t, M1 - 1) - M0)
        s.add(t, 32, A["blast"], x + rng.integers(-85, 85), y + rng.integers(-45, 45), front=0, bits=8)
        s.add(t, 14, A["flash"], x + rng.integers(-85, 85), y + rng.integers(-45, 45), front=0, bits=8)
        if k % 3 == 0:
            s.sounds.append((t, "boom", k & 1))
    s.sounds.append((3552, "BOOM", 0))
    x, y = s.at(mp, M1 - 1 - M0)
    for k in range(12):
        a = k * math.pi / 6 + .2
        s.add(3556, 110, A["dust"], x, y, vx=int(44 * math.cos(a)), vy=int(44 * math.sin(a)) + 8, hue=STEEL << 4,
              front=1, bits=8)

    # --- the ship: under what it is to hit when its bolts have to leave
    speed = 110                              # of a bolt, 1/16 dot a tick
    want = [(470, 320, 400), (560, 320, 296), (640, 250, 290)]
    fire = []
    for t, x, y, heavy in sorted(kills):
        if y < 10 or x < 30 or x > 610:
            continue
        py = 292
        go = t - int((py - 24 - y) * 16 / speed)
        fire.append((go, x, y, t, heavy))
        want.append((go, x, py))
        s.add(t, 32, A["blast"], x, y, front=1, bits=8)
        s.add(t, 10, A["flash"], x, y, front=1, bits=8)
        s.sounds.append((t, "BOOM" if heavy else "boom", int(x > 320)))
    for n, t in enumerate(strikes):
        x, y = s.at(mp, t - M0)
        go = t - int((292 - 24 - y - 40) * 16 / speed)
        aim = x + 24 * math.sin(n * 2.1)
        for t0 in (2990, 3270):              # not in the beam
            if t0 - 24 < go < t0 + 84:
                aim = x + (96 if x < 320 else -96)
        fire.append((go, aim, y + 40, t, False))
        want.append((go, aim, 292))
    want += [(3600, 320, 280), (3690, 320, 250), (3760, 320, 262), (3850, 320, 240), (3900, 320, -80), (4095, 320, -80)]
    want.sort()
    merged = []
    for w in want:                           # two at once: between them
        if merged and w[0] - merged[-1][0] < 14:
            continue
        merged.append(w)
    T = np.array([w[0] for w in merged], float)
    grid = np.arange(0, TICKS + 9, 1)
    smooth = lambda v: np.convolve(np.pad(np.interp(grid, T, v), 20, "edge"), np.hanning(27) / np.hanning(27).sum(),
                                   "same")[20:-20]
    X = smooth([w[1] for w in merged])
    Y = smooth([w[2] for w in merged])
    START, END = 472, 3960
    step = 8
    where = range(START, END + 2 * step, step)
    sp = s.path([(X[t], Y[t]) for t in where], 3,       # it banks
                [int(np.clip(round(2 + (X[min(t + step, TICKS)] - X[t - step]) / 14), 0, 4)) for t in where])
    s.add(START, END - START, A["ship"], path=sp, front=2, bits=8)
    s.add(START, END - START, A["flame"], 0, 33, path=sp, front=2, bits=8)
    for t, long_ in ((1480, 90), (2380, 100), (3000, 76), (3276, 80), (3700, 190)):
        s.add(t, long_, A["shield"], path=sp, late=t - START, front=1, bits=8)
    for go, x, y, t, heavy in sorted(fire):
        x0, y0 = X[go], Y[go] - 24
        n = max(2, t - go)
        vy = int(round((y - y0) * 16 / n))
        vx = int(round((x - x0) * 16 / n))
        for q in range(3 if heavy else 2):   # the last to leave is the one that hits
            b = go - q * 7
            if b > START + 90:
                s.add(b, n, A["bolt"], X[b], Y[b] - 24, vx=max(-60, min(60, vx)), vy=max(-127, vy), front=1, bits=8)
        s.add(go, 5, A["muzzle"], 0, -26, path=sp, late=go - START, front=1, bits=8)
        s.sounds.append((go, "zap", int(x > 320)))

    # --- the layers: down at 1, 2 and 4 dots a tick, and a little across with the ship
    for n, layer in enumerate((LB, LA, LC)):
        s.move(0, DOWN + layer, TICKS << n, -(1 << n))
        for t in range(0, TICKS, 32):
            at = lambda u: 192 + (X[min(u, TICKS)] - 320 if START <= u < END else 0) / (16 >> n)
            s.move(t, ACROSS + layer, at(t), (at(t + 32) - at(t)) / 32)
    s.move(0, CELLREG, 3)                    # layer A averages
    s.move(0, LAYERS, 31)
    s.move(3904, LAYERS, 30)                 # the planet is left behind
    for t, first_, last in ((0, 0, 7), (3556, 11, 7), (3896, 11, 7), (4040, 7, 0)):
        d = 1 if last > first_ else -1
        for k, f in enumerate(range(first_, last + d, d)):
            s.move(t + 8 * k, FADE, f)
    for t, line in ((0, ""), (100, "the A2FPGA card, FGX, and an Apple IIgs"),
                    (500, "clouds that average with the stars behind them"),
                    (900, "one set of tiles, a hue for every squadron"),
                    (1500, "shadows: sprites that halve what is under them"),
                    (1770, "three layers of cells: the bridges pass over the ships"),
                    (2640, "2,048 more tiles, for the mothership"), (2990, "light that averages"), (3560, ""),
                    (3720, "the card draws all of it again 60 times a second"), (3896, "")):
        s.say(t, line)


# -------------------------------------------------------------------- files ---
B_ROWS, A_ROWS, C_ROWS = 162, 308, 600       # what 4,096 ticks go past, and a screen


def maps():
    """Layers B, A and C, row 0 the last that comes on.  A layer that goes v dots a
    tick begins with 4096 v at the top of the screen."""
    row = lambda v, t: int((TICKS * v - t * v) // 28)       # at the top edge at t
    b = np.zeros((B_ROWS, 16), int)
    stars = star_cells()
    for y in range(B_ROWS):
        for x in range(16):
            if rng.random() < .42:
                b[y, x] = stars[-1] if rng.random() < .05 else rng.choice(stars[:-1])
    near, far = row(1, 1500), row(1, 2570)
    b[far:near + 1] = station_map(near - far + 1)
    a = np.zeros((A_ROWS, 16), int)
    h, far_, near_ = haze()
    for t0, t1 in ((0, 1380), (2790, 3560)):
        y0, y1 = row(2, t1) // 8 * 8, (row(2, t0) + 16) // 8 * 8       # whole repeats
        for y in range(max(0, y0), min(A_ROWS, y1)):
            a[y] = far_[y - y0] if y - y0 < 2 else near_[y - y1 + 2] if y >= y1 - 2 else h[y % 8]
    c = np.zeros((C_ROWS, 16), int)
    g = girder()
    for t in (1760, 2010, 2060, 2300, 2520):
        y = row(4, t)
        c[y:y + 3] = g
    return b, a, c


def main():
    args, wav, prev = sys.argv[1:], None, None
    while args and args[0] in ("-w", "-p"):
        if args[0] == "-w":
            wav = args[1]
        else:
            prev = pathlib.Path(args[1])
        args = args[2:]
    flight()
    SHOW.maps = maps()
    p = planet()
    SHOW.bitmap = np.zeros((360, 640), np.uint8)
    SHOW.bitmap[360 - p.shape[0]:, 640 - p.shape[1]:] = p
    ram, song = instruments(), music(SHOW)
    dst = pathlib.Path(args[0]) if args else ROOT / "src/userland/cardplay/starfall.dat"
    dst.write_bytes(SHOW.build(ram, song))
    if prev:
        SHOW.previews(prev, (("planet", p), ("mother", mothership().draw())))
    if wav:
        cardplay.write_wav(wav, ram, song, TICKS)


if __name__ == "__main__":
    main()
