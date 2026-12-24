#!/usr/bin/env python3
# SPDX-License-Identifier: BSD-2-Clause
# SPDX-FileCopyrightText: Copyright (c) 2026 flux and the FGX contributors
"""mktinband -- tinband(1)'s stage, band and music, one file.

    tools/mktinband.py [-w music.wav] [-p previews] [out]

Everything is drawn and composed here; there is no other source.  cardplay.py
describes the file.  Nobody is animated: wire() says once which of the
Ensoniq's oscillators moves what, and from then on the card does it.  The
program plays the music and sends not a byte of the picture.

A sixteenth is 8 ticks and a bar 128, so the 34 bars are 4,352 ticks.
"""
import math
import pathlib
import struct
import sys

import numpy as np
from PIL import Image, ImageDraw, ImageFilter

import cardplay
from cardplay import (B as LB, C as LC, ACROSS, CELLREG, DOWN, FADE, LAYERS, LINES, NOTE, PHASE, Doc, Model, Show, Sound,
                      bayer, noise, saw, shade, square)

ROOT = pathlib.Path(__file__).resolve().parent.parent
S16 = 8
BAR = 16 * S16
BARS = 34
TICKS = BARS * BAR

# ----------------------------------------------------------------- palette ---
(GRAY, STEEL, NIGHT, BRASS, COPPER, MINT, BLUSH, SKIN,
 L_RED, L_GOLD, L_GREEN, L_CYAN, L_BLUE, L_PINK, ARC, WOOD) = range(16)
STOPS = {
    GRAY: [(0, 0, 0), (110, 112, 124), (255, 255, 255)],
    STEEL: [(10, 14, 28), (96, 112, 146), (240, 248, 255)],
    NIGHT: [(4, 2, 14), (34, 20, 60), (120, 90, 170)],
    BRASS: [(30, 14, 4), (196, 134, 40), (255, 246, 190)],
    COPPER: [(30, 8, 6), (190, 84, 50), (255, 220, 190)],
    MINT: [(2, 22, 22), (50, 160, 140), (220, 255, 240)],
    BLUSH: [(34, 6, 24), (206, 76, 130), (255, 220, 236)],
    SKIN: [(20, 16, 40), (110, 96, 190), (232, 226, 255)],
    L_RED: [(6, 0, 4), (150, 16, 30), (255, 150, 130)],
    L_GOLD: [(6, 4, 0), (150, 100, 10), (255, 236, 150)],
    L_GREEN: [(0, 6, 4), (16, 130, 50), (170, 255, 150)],
    L_CYAN: [(0, 6, 8), (10, 120, 150), (160, 250, 255)],
    L_BLUE: [(2, 2, 12), (30, 50, 190), (160, 190, 255)],
    L_PINK: [(8, 0, 8), (160, 26, 130), (255, 170, 240)],
    ARC: [(0, 4, 20), (40, 110, 255), (235, 250, 255)],
    WOOD: [(12, 6, 10), (84, 44, 40), (200, 140, 100)],
}
PAL = cardplay.palette(STOPS)
SHOW = Show(TICKS, PAL, wide=True, step=88, needs=3)
WIRES = cardplay.Wires(SHOW)

FLOOR = 282                             # the row the stage's front edge is on


# ------------------------------------------------------------- the stage ---
def put(dst, src, x, y):
    x, y = int(x), int(y)
    h, w = src.shape
    y0, x0, y1, x1 = max(0, y), max(0, x), min(dst.shape[0], y + h), min(dst.shape[1], x + w)
    if y1 > y0 and x1 > x0:
        s = src[y0 - y:y1 - y, x0 - x:x1 - x]
        dst[y0:y1, x0:x1] = np.where(s, s, dst[y0:y1, x0:x1])


LAMPS = [(50, L_RED, 118), (158, L_GOLD, 190), (266, L_GREEN, 262), (374, L_CYAN, 378), (482, L_BLUE, 450), (590, L_PINK, 522)]


def wall():
    """Behind the band: bricks in the dark, six lamps and what they light."""
    y, x = np.mgrid[0:364, 0:768].astype(float)
    n = noise(364, 768, 28, 3, 32)
    row = (y // 12).astype(int)
    seam = (y % 12 < 1) | ((x + (row % 2) * 12) % 24 < 1)
    v = 2.6 + 1.6 * n + .9 * (noise(364, 768, 4, 4, 6) - .5) - 1.4 * seam - 1.2 * np.exp(-y / 40)
    a = NIGHT * 16 + np.clip(np.floor(v + bayer(364, 768)), 1, 6).astype(int)
    b = bayer(364, 768)
    # A beam is a cone; where two meet, dots of each.
    pick = np.zeros((364, 768))
    for k, (lx, hue, tx) in enumerate(LAMPS):
        down = np.clip((y - 16) / (FLOOR - 16), 0, 1.4)
        mid = lx + (tx - lx) * down
        half = 7 + 58 * down
        inside = np.clip(1 - np.abs(x - mid) / half, 0, 1)
        g = inside ** .7 * (1 - .55 * down) * (y > 16)
        show = g > np.maximum(pick, .06 + .22 * np.roll(b, k, 1))
        level = 2.2 + 4.4 * g - 1.0 * seam
        a = np.where(show, hue * 16 + np.clip(np.floor(level + b * .9), 1, 9).astype(int), a)
        pick = np.where(show, g, pick)
    # The floor: boards, and a pool of each lamp's light.
    on = y >= FLOOR - 26
    deep = np.clip((y - FLOOR + 40) / 40, .1, None)
    board = np.abs(((x - 320) / deep) % 26) < 1.2 / np.maximum(deep, .2)
    f = WOOD * 16 + np.clip(np.floor(4.5 + 2.5 * noise(364, 768, 4, 9, 48) - 2 * board + b - (y > FLOOR + 14) * 3), 1, 11).astype(int)
    for k, (_, hue, tx) in enumerate(LAMPS):
        d = ((x - tx) / 62) ** 2 + ((y - FLOOR + 6) / 17) ** 2
        f = np.where((1 - d) > .75 * b + .12, hue * 16 + np.clip(np.floor(3.5 + 4 * (1 - d) + b), 1, 9).astype(int), f)
    a = np.where(on, f, a)
    a = np.where(y >= FLOOR + 16, NIGHT * 16 + np.clip(np.floor(4.5 - (y - FLOOR - 16) * .12 + b), 1, 5).astype(int), a)
    # The truss the lamps hang on.
    for k in range(27):
        im = Image.new("L", (64, 32))
        ImageDraw.Draw(im).line([(0, 28), (32, 2), (64, 28)], fill=255, width=4)
        put(a, np.where(np.asarray(im.resize((32, 16), Image.BOX)) > 100, STEEL * 16 + 6, 0), k * 24 - 4, 0)
    for r, s in ((0, 9), (1, 7), (14, 8), (15, 5)):
        a[r, :] = STEEL * 16 + s
    for lx, hue, tx in LAMPS:
        m = Model(32, 32)
        lean = (tx - lx) / 700
        m.poly([(-7, -12), (7, -12), (9 + lean * 14, 8), (-9 + lean * 14, 8)], 9, STEEL, 9, 3)
        m.oval(lean * 14, 8, 9, 3.4, 11, hue, 14, 1, glow=True)
        put(a, m.draw(), lx - 16, 6)
    return a


def person(w, h):
    return Model(w, h)


def drums():
    m = Model(192, 144)
    # The riser, the big drum's shell, two small ones and the cymbals.
    m.poly([(-92, 50), (92, 50), (92, 70), (-92, 70)], 6, STEEL, 6, 2)
    for x in range(-84, 90, 24):
        m.oval(x, 60, 3, 3, 9, L_GOLD, 13, 1, glow=True)
    for x, y, r in ((-58, 12, 21), (58, 12, 21)):
        m.poly([(x - r, y - 8), (x + r, y - 8), (x + r - 2, y + 26), (x - r + 2, y + 26)], 8, BLUSH, 9, 6)
        m.oval(x, y - 8, r, 6, 14, GRAY, 13, 3)
        for s in (-1, 1):
            m.poly([(x + s * 14 - 1.4, y + 24), (x + s * 14 + 1.4, y + 24), (x + s * 20 + 1.4, 50), (x + s * 20 - 1.4, 50)], 5, STEEL, 9, 1)
    for x, y in ((-80, -26), (80, -26)):
        m.poly([(x - 1.3, y), (x + 1.3, y), (x + 1.3, 50), (x - 1.3, 50)], 4, STEEL, 9, 1)
        m.oval(x, y, 23, 4.5, 12, BRASS, 12, 2)
    m.oval(0, 24, 34, 34, 9, BLUSH, 7, 4)
    return m.draw()


def drummer():
    m = Model(96, 96)
    m.poly([(-22, -20), (22, -20), (27, 40), (-27, 40)], 10, COPPER, 9, 8)
    for x in (-10, 0, 10):
        m.oval(x, -6, 2.6, 2.6, 16, L_GOLD, 14, 1, glow=True)
    m.oval(-27, -14, 8, 8, 13, STEEL, 9)
    m.oval(27, -14, 8, 8, 13, STEEL, 9)
    m.poly([(-5, -30), (5, -30), (6, -18), (-6, -18)], 8, STEEL, 7, 3)
    return m.draw()


def pianist():
    m = Model(168, 144)
    m.poly([(26, -28), (62, -28), (66, 34), (22, 34)], 10, MINT, 9, 9)
    m.poly([(34, 34), (54, 34), (54, 62), (34, 62)], 7, STEEL, 7, 4)
    for y in (-14, -4, 6):
        m.poly([(36, y - 2), (52, y - 2), (52, y + 1), (36, y + 1)], 16, STEEL, 5, 1)
    # The keyboard and its legs.
    m.poly([(-70, 10), (22, 10), (26, 26), (-70, 26)], 14, STEEL, 7, 3)
    for x in range(-66, 20, 6):
        m.poly([(x, 9), (x + 5, 9), (x + 5, 16), (x, 16)], 18, GRAY, 13 if x % 18 else 9, 1)
    for a, b in ((-60, -20), (-20, -60)):
        m.poly([(a - 2, 26), (a + 2, 26), (b + 2, 64), (b - 2, 64)], 8, STEEL, 8, 1)
    for x in range(-64, 18, 14):
        m.oval(x, 21, 2, 2, 20, L_CYAN, 13, .8, glow=True)
    return m.draw()


def cabinet():
    m = Model(96, 224)
    m.poly([(-44, -108), (44, -108), (44, 108), (-44, 108)], 8, NIGHT, 9, 5)
    m.poly([(-38, -102), (38, -102), (38, 102), (-38, 102)], 9, GRAY, 3, 3)
    for y in (-70, -4, 62):
        m.oval(0, y, 34, 34 if y != -70 else 24, 12, STEEL, 6, 4)
    for x in (-38, 38):
        for y in (-102, 102):
            m.oval(x, y, 3, 3, 14, BRASS, 11, 1)
    return m.draw()


def tower():
    """What an arc jumps between, above and below."""
    m = Model(72, 56)
    for k in range(4):
        m.poly([(-20 + k, 24 - k * 8), (20 - k, 24 - k * 8), (20 - k, 18 - k * 8), (-20 + k, 18 - k * 8)], 7 + k, COPPER if k % 2 else STEEL, 9, 2)
    m.oval(0, -14, 22, 9, 14, STEEL, 11)
    m.oval(0, -20, 6, 5, 20, ARC, 13, 2, glow=True)
    return m.draw()


ARC_TOP, ARC_END = 44, 196
ARC_X = (228, 412)


def stage():
    a = np.zeros((364, 768), int)
    for x in (0, 546):
        put(a, cabinet(), x, FLOOR - 224 + 10)
    put(a, drums(), 320 - 96, 138)
    put(a, drummer(), 320 - 48, 98)
    put(a, pianist(), 416, 160)
    t = tower()
    for x in ARC_X:
        put(a, t[::-1], x - 36, ARC_TOP - 42)
        put(a, t, x - 36, ARC_END - 12)
    return a


def arcs():
    """One bright line down each side: a row's own place is the sound's."""
    a = np.zeros((364, 768), int)
    for x in ARC_X:
        for dx, s in ((-5, 2), (-4, 4), (-3, 6), (-2, 10), (-1, 14), (0, 15), (1, 15), (2, 13), (3, 9), (4, 6), (5, 4), (6, 2)):
            for y in range(ARC_TOP, ARC_END):
                if 3 < s or (y + dx) % 2:
                    a[y, x + dx] = ARC * 16 + s
    return a


# --------------------------------------------------------------- the band ---
def cone(k, size, hue):
    """A speaker's cone, k of 7 of the way out."""
    y, x = np.mgrid[0:size, 0:size] - size / 2 + .5
    d = np.hypot(x, y) / (size / 2 - 1)
    ang = np.arctan2(y, x)
    push = k / 7
    v = 8 - 6 * d * np.cos(ang - math.pi * .25 - math.pi) * (1 - 1.1 * push) - 3 * (1 - d) + 3 * push
    v = np.where((d > .84) & (d < .93), 3, v)
    r = .30 + .10 * push
    cap = d < r
    v = np.where(cap, 10 + 2 * push - 8 * d * np.cos(ang - math.pi * .25), v)
    ring = (abs(d - (.55 + .14 * push)) < .03)
    v = np.where(ring, v + 2.5, v)
    return shade(v, np.where(cap, hue, GRAY), d < .98, .6)


def beater(k):
    """The big drum's head, struck k of 7."""
    y, x = np.mgrid[0:64, 0:64] - 31.5
    d = np.hypot(x, y) / 31
    v = 12 - 2.5 * d + (k / 7) * 3 * np.cos(d * 14 - k * .9)
    star = np.cos(5 * np.arctan2(x, -y)) * .16 + .44
    return shade(v, np.where(d < star, BLUSH, np.where(d > .9, BRASS, GRAY)), d < 1, .5)


def head(k, face, hat, mouth=False, size=64):
    """A robot's head from the front; its mouth, or its eyes, k of 7 open."""
    m = Model(size, size)
    m.poly([(-18, -14), (-14, -19), (14, -19), (18, -14), (19, 14), (13, 20), (-13, 20), (-19, 14)], 10, face, 10, 7)
    for s in (-1, 1):
        m.oval(s * 21, 0, 3.6, 7, 9, STEEL, 9)
        m.oval(s * 8.5, -5, 6.5, 6.5, 15, STEEL, 5, 2)
        o = 5 if mouth else 2.2 + 3 * k / 7
        m.oval(s * 8.5, -5, 5, o, 18, L_GOLD if mouth else L_CYAN, 14, 1, glow=True)
        m.oval(s * 8.5 + s * -.6, -4.6, 1.8, min(1.9, o), 22, GRAY, 1, .5, glow=True)
    if mouth:
        o = 1.2 + 9.5 * k / 7
        m.oval(0, 11 + o * .12, 10 - k * .35, o + 1.6, 14, STEEL, 5, 1)
        m.oval(0, 11 + o * .12, 8.6 - k * .35, o, 18, L_RED, 6 + k, 1, glow=True)
    else:
        for x in range(-9, 10, 3):
            m.poly([(x - 1, 9), (x + 1, 9), (x + 1, 14), (x - 1, 14)], 14, STEEL, 5, .5)
    if hat == "horn":
        m.poly([(-2, -30), (2, -30), (2, -18), (-2, -18)], 6, STEEL, 9, 1)
        m.oval(0, -28, 3.6 + k * .25, 3.6 + k * .25, 12, L_RED, 10 + k * .7, 1, glow=True)
    elif hat == "bowl":
        m.oval(0, -20, 23, 3.6, 16, NIGHT, 9, 2)
        m.poly([(-13, -31), (13, -31), (15, -20), (-15, -20)], 14, NIGHT, 9, 5)
        m.poly([(-15, -23), (15, -23), (15, -20.5), (-15, -20.5)], 20, BLUSH, 11, 1)
    elif hat == "hair":
        for x in range(-15, 16, 6):
            m.poly([(x - 3.5, -17), (x + 3.5, -17), (x * 1.35, -30 + abs(x) * .3)], 12, BLUSH, 10, 2)
    elif hat == "fin":
        m.poly([(-3, -31), (4, -28), (4, -16), (-4, -16)], 16, L_GREEN, 12, 2)
    return m.draw()


def stick(k, side):
    """An arm and its stick; k of 7 of the way down."""
    a = math.radians(-62 + 74 * k / 7)
    m = Model(64, 64)
    c, s = math.cos(a), math.sin(a)
    rot = lambda x, y: (side * (x * c - y * s - 18), x * s + y * c + 4)
    m.poly([rot(0, -4), rot(20, -3), rot(20, 3), rot(0, 4)], 10, COPPER, 9, 4)
    m.poly([rot(18, -1.4), rot(47, -1), rot(47, 1), rot(18, 1.4)], 12, WOOD, 13, 1)
    m.oval(*rot(20, 0), 5, 5, 16, STEEL, 10)
    m.oval(*rot(47, 0), 2.6, 2.6, 16, WOOD, 14)
    m.oval(*rot(0, 0), 5.5, 5.5, 14, STEEL, 9)
    return m.draw()


def bassman():
    m = Model(128, 128)
    m.poly([(-10, 40), (-2, 40), (-3, 62), (-14, 62)], 7, STEEL, 7, 3)
    m.poly([(8, 40), (16, 40), (22, 62), (10, 62)], 7, STEEL, 7, 3)
    m.poly([(-20, -26), (22, -26), (20, 40), (-14, 40)], 9, SKIN, 9, 9)
    m.poly([(-5, -38), (6, -38), (7, -25), (-6, -25)], 7, STEEL, 7, 3)
    m.oval(-22, -18, 8, 8, 12, STEEL, 9)
    m.oval(24, -18, 8, 8, 12, STEEL, 9)
    # The bass, up to the left.
    c, s = math.cos(math.radians(-28)), math.sin(math.radians(-28))
    rot = lambda x, y: (x * c - y * s + 6, x * s + y * c + 14)
    m.poly([rot(*p) for p in ((-14, -13), (8, -15), (24, -8), (24, 9), (8, 15), (-14, 13), (-8, 0))], 15, L_RED, 11, 5)
    m.poly([rot(*p) for p in ((24, -3), (64, -2.4), (64, 2.4), (24, 3))], 17, WOOD, 11, 1.5)
    m.poly([rot(*p) for p in ((64, -5), (74, -4), (74, 4), (64, 5))], 17, L_RED, 10, 2)
    for q in (-1.4, 0, 1.4):
        m.poly([rot(*p) for p in ((-6, q - .3), (66, q - .3), (66, q + .3), (-6, q + .3))], 24, GRAY, 14, .3)
    m.poly([(24, -18), (30, -14), rot(40, -5), rot(46, 0), rot(40, 4)], 12, SKIN, 10, 3)
    m.oval(*rot(44, 0), 5, 5, 26, STEEL, 11)
    return m.draw()


def pluck(k):
    m = Model(32, 32)
    m.oval(0, -4 + k, 6, 5.5, 14, STEEL, 11)
    for q in (-3, 0, 3):
        m.poly([(q - 1.3, -2 + k), (q + 1.3, -2 + k), (q + .8, 7 + k * .6), (q - .8, 7 + k * .6)], 16, STEEL, 10, 1)
    return m.draw()


def singer():
    m = Model(128, 128)
    m.poly([(-24, 56), (24, 56), (30, 63), (-30, 63)], 7, STEEL, 7, 3)
    m.poly([(-9, 22), (9, 22), (14, 57), (-14, 57)], 8, STEEL, 8, 5)
    m.poly([(-17, -26), (17, -26), (24, 24), (0, 34), (-24, 24)], 10, BLUSH, 9, 9)
    m.poly([(-5, -36), (5, -36), (6, -24), (-6, -24)], 8, STEEL, 7, 3)
    m.poly([(-11, -18), (11, -18), (0, 2)], 16, GRAY, 13, 2)
    for y in (6, 14):
        m.oval(0, y, 2.4, 2.4, 20, L_GOLD, 14, 1, glow=True)
    for s in (-1, 1):
        m.oval(s * 21, -20, 7, 7, 14, STEEL, 10)
        m.poly([(s * 19, -22), (s * 25, -20), (s * 42, -2), (s * 37, 2)], 12, BLUSH, 10, 3)
        m.poly([(s * 37, 2), (s * 43, -2), (s * 50, -26), (s * 45, -27)], 12, STEEL, 10, 3)
        m.oval(s * 40, 0, 4.6, 4.6, 16, STEEL, 11)
        m.oval(s * 48, -30, 5.6, 5.6, 16, STEEL, 12)
    return m.draw()


def hand(k):
    m = Model(32, 32)
    m.poly([(6, -14), (12, -11), (3, 3), (-2, 0)], 9, MINT, 10, 3)
    m.oval(0, 1, 5.5, 5, 14, STEEL, 11)
    for q in (-4, -1, 2):
        m.poly([(q - 1.2, 2), (q + 1.2, 2), (q + .8, 10), (q - .8, 10)], 15, STEEL, 10, 1)
    return m.draw()


def fan(k):
    """One of the crowd, from behind."""
    m = Model(32, 48)
    q = np.random.default_rng(k + 40)
    m.poly([(-13, 24), (-11, 6), (11, 6), (13, 24)], 8, NIGHT, 8, 6)
    if k % 3 == 0:
        m.oval(0, -4, 9, 10, 10, NIGHT, 9)
    elif k % 3 == 1:
        m.poly([(-9, -13), (9, -13), (10, 6), (-10, 6)], 10, NIGHT, 9, 4)
        m.poly([(-1, -22), (1, -22), (1, -12), (-1, -12)], 8, NIGHT, 11, 1)
        m.oval(0, -21, 2.4, 2.4, 12, (L_CYAN, L_PINK, L_GREEN)[k // 3 % 3], 12, 1, glow=True)
    else:
        m.poly([(-8, -12), (8, -12), (12, 4), (-12, 4)], 10, NIGHT, 9, 5)
        for s in (-1, 1):
            m.poly([(s * 8, -20), (s * 11, -20), (s * 9, -8), (s * 6, -8)], 9, NIGHT, 9, 1)
    return m.draw()


def note(k):
    im = Image.new("L", (64, 64))
    p = ImageDraw.Draw(im)
    p.ellipse((10, 40, 30, 56), fill=255)
    p.line([(28, 48), (28, 8)], fill=255, width=5)
    if k:
        p.ellipse((38, 34, 58, 50), fill=255)
        p.line([(56, 42), (56, 6)], fill=255, width=5)
        p.line([(28, 10), (56, 6)], fill=255, width=9)
    else:
        p.line([(28, 10), (44, 24)], fill=255, width=7)
    a = np.asarray(im.resize((16, 16), Image.BOX)).astype(float) / 255
    return shade(a * 15, np.full((16, 16), L_GOLD), a > .4, .1)


# What the music's voices are played on; 0 and 1 are the kernel's bell.
KEYS, BASS, LEAD, LECHO, STAB = range(2, 8), (8, 9), (10, 11), 12, (13, 14)
KICK, SNARE, HAT, CLAP = (15, 16), (17, 18), 19, 20
LOW, HIGH = range(2, 5), range(5, 8)    # the keyboard's two hands
C_BACK = 0x08                           # between the stage and the arcs


def band():
    """The sprite table, 16 to a group and a group to whatever moves alone."""
    out = bytearray(2048)

    def group(g, things):
        assert len(things) <= 16
        for n, (first, w, h, x, y, flags) in enumerate(things):
            at = (g * 16 + n) * 8
            out[at:at + 8] = struct.pack("<hhBBBB", int(x - w / 2), int(y - h / 2), first & 255, 0x80 | flags | first >> 8 & 7,
                                         (w // 16 - 1) | (h // 16 - 1) << 2 | (first >> 11) << 4, 0)

    t = SHOW.tiles
    eight = range(8)

    def whole(a):
        """A picture larger than a sprite: its first tile and its quarters."""
        h, w = a.shape
        parts = [(xx, yy) for yy in range(0, h, 64) for xx in range(0, w, 64)]
        return [(t([a[yy:yy + 64, xx:xx + 64]]), 64, 64, xx + 32 - w / 2, yy + 32 - h / 2) for xx, yy in parts]

    sing = t([head(k, BLUSH, "hair", True) for k in eight])
    low = t([head(k, SKIN, "bowl") for k in eight])
    tick = t([head(k, COPPER, "horn") for k in eight])
    keys = t([head(k, MINT, "fin") for k in eight])
    left, right = t([stick(k, -1) for k in eight]), t([stick(k, 1) for k in eight])
    skin = t([beater(k) for k in eight])
    big = t([cone(k, 64, BRASS) for k in eight])
    small = t([cone(k, 48, L_CYAN) for k in eight])
    fingers, fist = t([pluck(k) for k in eight]), t([hand(0)])
    crowd = t([fan(k) for k in range(9)])
    notes = t([note(0), note(1)])
    group(0, [(sing, 64, 64, 320, 210, 0)])
    group(1, [(f, w, h, 320 + x, 268 + y, 0) for f, w, h, x, y in whole(singer())])
    group(2, [(fingers, 32, 32, 158, 226, 0)])
    group(3, [(low, 64, 64, 151, 163, 0)])
    group(4, [(f, w, h, 150 + x, 220 + y, 0) for f, w, h, x, y in whole(bassman())])
    group(5, [(left, 64, 64, 286, 148, C_BACK)])
    group(6, [(right, 64, 64, 354, 148, C_BACK)])
    group(7, [(tick, 64, 64, 320, 102, C_BACK)])
    group(8, [(skin, 64, 64, 320, 234, C_BACK)])
    group(9, [(keys, 64, 64, 544, 190, 0)])
    group(10, [(fist, 32, 32, 454, 238, 0)])
    group(11, [(fist, 32, 32, 494, 238, 0)])
    group(12, [(big, 64, 64, x, y, 0) for x in (48, 594) for y in (FLOOR - 224 + 10 + 112 - 4, FLOOR - 224 + 10 + 112 + 62)])
    group(13, [(small, 48, 48, x, FLOOR - 224 + 10 + 112 - 70, 0) for x in (48, 594)])
    group(14, [(crowd + 6 * (k * 5 % 9), 32, 48, 22 + 66 * k, 344, 0) for k in range(10)])
    group(15, [(crowd + 6 * (k * 4 % 9 + 0), 32, 48, 55 + 66 * k, 350, 0) for k in range(9)])
    return bytes(out), notes


def wire():
    """Who hears whom.  This is all the animation there is."""
    w = WIRES
    X, Y, PIC, HUE = w.SPRITE_X, w.SPRITE_Y, w.SPRITE_TILE, w.HUE
    w.set(0, [
        (LEAD, PIC + 0, 3, 8, 2), (LEAD, Y + 0, -4, 8, 3), (LEAD, Y + 1, -2, 8, 3), (LEAD, HUE + L_GOLD, 58, 0, 3),
        (BASS, PIC + 2, 2, 20, 1), (BASS, Y + 2, 3, 20, 2), (BASS, Y + 3, 4, 20, 2), (BASS, PIC + 3, 2, 20, 2), (BASS, Y + 4, 2, 20, 2),
        (BASS, X + 4, -2, 20, 3), (BASS, X + 3, -3, 20, 3), (BASS, X + 2, -2, 20, 3), (BASS, HUE + L_RED, 58, 0, 3),
        (SNARE, PIC + 5, 2, 20, 2), (HAT, PIC + 6, 4, 10, 2), (KICK, Y + 7, 4, 30, 2), (SNARE, PIC + 7, 2, 30, 3),
        (KICK, PIC + 8, 2, 20, 1), (SNARE, HUE + L_GREEN, 60, 20, 3),
        (KEYS, PIC + 9, 3, 10, 3), (HIGH, Y + 9, 5, 10, 3), (LOW, Y + 10, 9, 10, 2), (HIGH, Y + 11, 9, 10, 2), (KEYS, HUE + L_BLUE, 100, 0, 3),
        (KICK, PIC + 12, 2, 10, 2), (HAT, PIC + 13, 4, 0, 1), (KICK, HUE + L_PINK, 52, 20, 3),
        (KICK, Y + 14, -5, 20, 2), (SNARE + (CLAP,), Y + 15, -5, 20, 2), (STAB, HUE + L_CYAN, 80, 0, 3),
        (range(2, 20), w.SIZE, 60, 0, 2), (range(2, 20), HUE + ARC, 40, 0, 2),
    ])
    w.picture(0, BASS, size=3, turns=3)   # higher notes would tear them


def story():
    s = SHOW
    s.maps = [np.zeros((512, 32), int) for _ in range(3)]
    for k, a in ((0, wall()), (1, stage()), (2, arcs())):
        s.maps[k][:13] = s.cut(a)
    s.move(0, LINES, 0x0D)                  # the rows' table, the sound's picture, and no waves but its
    s.move(0, CELLREG, 5)
    s.move(0, LAYERS, 0x1E)
    # Each row of layer C goes across by the sound, less toward the ends.
    rows = bytearray(360 * 8)
    for y in range(ARC_TOP, ARC_END):
        part = (y - ARC_TOP) / (ARC_END - ARC_TOP)
        rows[y * 8 + 4] = 0x40
        rows[y * 8 + 5] = int(120 * math.sin(part * math.pi) ** .7)
    s.store(0, 0x8000, rows)
    table, _ = band()
    s.store(0, 0x3000, table)
    wire()
    for k in range(8):
        s.move(k * 5, FADE, k)
        s.move(TICKS - 6 - k * 10, FADE, k)
    say = s.say
    say(0, "")
    say(30, "tinband: nobody here is animated")
    say(2 * BAR, "The card hears each voice, and moves what is wired to it")
    say(5 * BAR, "")
    say(int(6 * BAR), "Bass")
    say(int(7.5 * BAR), "")
    say(10 * BAR, "Keys")
    say(int(11.5 * BAR), "")
    say(14 * BAR, "And the one who sings")
    say(int(16 * BAR), "")
    say(24 * BAR, "Not one byte of this picture comes from the computer")
    say(27 * BAR, "")


# --------------------------------------------------------------- the music ---
W_KEY, W_BASS, W_LEAD, W_STAB = 1, 5, 8, 12
S_KICK, S_SNARE, S_HAT, S_CLAP = 32, 48, 64, 80


def instruments():
    s = Sound()
    for k, n in enumerate((3, 6, 10)):
        s.wave(W_KEY + k, [(q, (1 if q % 2 else .45) / q ** 1.15, q * .9) for q in range(1, n + 1)])
    for k, n in enumerate((4, 9, 16)):
        s.wave(W_BASS + k, saw(n))
    for k, (n, duty) in enumerate(((6, .5), (12, .33), (20, .2))):
        s.wave(W_LEAD + k, square(n, duty))
    s.wave(W_STAB, saw(18))
    r = np.random.default_rng(12)
    t = np.arange(4096) / cardplay.RATE
    kick = np.sin(2 * math.pi * (50 * t + 8 * (1 - np.exp(-t * 36)) / 3)) * np.exp(-t * 16) + r.normal(0, .5, 4096) * np.exp(-t * 800)
    s.sample(S_KICK, np.tanh(kick * 1.6), 4096)
    nz = r.normal(0, .6, 4096)
    s.sample(S_SNARE, np.tanh(((nz - .4 * np.roll(nz, 1)) * np.exp(-t * 20) + .8 * np.sin(2 * math.pi * 196 * t) * np.exp(-t * 32)) * 1.3), 4096)
    nz = r.normal(0, .5, 2048)
    s.sample(S_HAT, np.tanh((nz - np.roll(nz, 1)) * .9) * np.exp(-t[:2048] * 70), 2048)
    nz = r.normal(0, .7, 4096)
    nz = nz - np.convolve(nz, np.ones(9) / 9, "same")
    env = sum(np.exp(-np.maximum(t - q, 0) * (300 if q < .02 else 34)) * (t >= q) for q in (0, .010, .021))
    s.sample(S_CLAP, np.tanh(nz * env * 1.1), 4096)
    return s.ram


CH = {"Am": (57, 60, 64, 67), "F": (53, 57, 60, 64), "C": (55, 60, 64, 67), "G": (55, 59, 62, 65), "Dm": (53, 57, 62, 65), "E": (56, 59, 62, 64)}
ROOT_ = {"Am": 33, "F": 29, "C": 36, "G": 31, "Dm": 38, "E": 28}
SONG = ("Am Am Am Am  Am Am F E  Am Am F E  Am F C G  Am F C G  Dm Am F E  Am F C G  Am F C G  Am Am").split()
# Sixteenth of the bar, how many, the note: the tune is four bars, and an answer.
TUNE = [[(0, 3, 76), (3, 3, 74), (6, 2, 72), (8, 4, 69), (12, 2, 72), (14, 2, 74)], [(0, 6, 72), (8, 2, 69), (10, 2, 72), (12, 4, 77)],
        [(0, 3, 76), (3, 3, 79), (6, 2, 76), (8, 6, 72), (14, 2, 74)], [(0, 4, 74), (4, 4, 71), (8, 3, 74), (11, 5, 79)]]
ANSWER = [[(0, 2, 81), (3, 2, 81), (6, 2, 79), (8, 4, 76), (13, 1, 74), (14, 2, 76)], [(0, 3, 77), (3, 3, 76), (6, 4, 72), (12, 2, 69), (14, 2, 72)],
          [(0, 3, 79), (3, 3, 76), (6, 2, 74), (8, 3, 76), (11, 5, 72)], [(0, 2, 74), (2, 2, 76), (4, 4, 79), (8, 2, 83), (10, 6, 79)]]
MIDDLE = [[(0, 8, 77), (10, 2, 74), (12, 4, 77)], [(0, 8, 76), (10, 2, 72), (12, 4, 69)], [(0, 6, 72), (6, 6, 74), (12, 4, 76)], [(0, 4, 80), (4, 4, 76), (8, 8, 71)]]


def music():
    d = Doc(TICKS)
    for k, o in enumerate(KEYS):
        d.start(o, W_KEY + 1, 0, k & 1)
    for k in (0, 1):
        d.start(BASS[k], W_BASS + 1, 0, k)
        d.start(LEAD[k], W_LEAD + 1, 0, k)
        d.start(STAB[k], W_STAB, 0, k)
        d.start(KICK[k], S_KICK, 0x24, k)
        d.start(SNARE[k], S_SNARE, 0x24, k)
    d.start(LECHO, W_LEAD, 0, 1)
    d.start(HAT, S_HAT, 0x1B, 0)
    d.start(CLAP, S_CLAP, 0x24, 1)
    for o in (*KEYS, *BASS, *LEAD, *STAB, LECHO):
        d.free(o)
    note_ = lambda n: NOTE(n)

    def line(b, notes, level, wave, up=0):
        for q, ln, n in notes:
            t0, dur = b * BAR + q * S16, ln * S16 - 1
            for i, o in enumerate(LEAD):
                for lag, g, oo in ((0, 1, o),) + (((24, .36, LECHO),) if i == 0 else ()):
                    for t in range(0, dur, 3):
                        vib = 1 + .007 * math.sin((t0 + t) / 60 * 2 * math.pi * 5.5) * min(1, max(0, t - 12) / 16)
                        slide = 1 - .03 * math.exp(-t / 2.5)
                        d.tune(t0 + lag + t, oo, note_(n + up) * (.997 if i else 1.003) * vib * slide)
                        # A mouth has something to open for: each note swells and falls away.
                        e = min(1, (t + 2) / 5) * (.55 + .45 * math.exp(-t / 14)) * min(1, (dur - t) / 6)
                        d.vol(t0 + lag + t, oo, level * g * e)
                    d.vol(t0 + lag + dur, oo, 0)
                    d.set(t0 + lag, 0x80 + oo, W_LEAD + wave)

    for b, name in enumerate(SONG):
        t0 = b * BAR
        end = b >= 32
        # The drums begin alone.
        beat = {0: "x.......x.......", 1: "x.......x.x....."}.get(b, "x...x...x...x..." if b % 4 != 3 else "x...x...x..xx.x.")
        back = "" if b < 1 else "....x.......x..." if b % 4 != 3 else "....x.......x.xx"
        hats = "" if b < 2 else "x.x.x.x.x.x.x.x." if b < 12 else "x.xxx.xxx.xxx.xx"
        if 20 <= b < 24:
            beat, back, hats = "x.........x.....", "........x.......", "x...x...x...x..."
        if b == 23:
            back = "x...x...x.x.xxxx"
        if end:
            beat, back, hats = ("x" if b == 32 else ""), ("x" if b == 32 else ""), ""
        for q in range(16):
            t = t0 + q * S16
            if beat[q:q + 1] == "x":
                for k, o in enumerate(KICK):
                    d.hit(t, o, 235, 520 + 5 * k)
            if back[q:q + 1] == "x":
                for k, o in enumerate(SNARE):
                    d.hit(t, o, 200 if q % 4 == 0 else 150, 520 + 8 * k)
                if b >= 14 and q % 8 == 4:
                    d.hit(t, CLAP, 150, 540)
            if hats[q:q + 1] == "x":
                d.hit(t, HAT, 130 if q % 4 == 2 else 70, 520)
        # The bass, from the fourth bar.
        if 4 <= b < 32:
            root = ROOT_[name] + (12 if ROOT_[name] < 31 else 0)
            pat = [(0, 2, 0), (3, 1, 0), (4, 2, 12), (6, 2, 0), (8, 2, 7), (11, 1, 0), (12, 2, 12), (14, 2, 10)] if not 20 <= b < 24 else [(0, 6, 0), (8, 6, 7)]
            for q, ln, up in pat:
                t, n = t0 + q * S16, ln * S16
                for k in (0, 1):
                    d.tune(t, BASS[k], note_(root + up) * (1.003 if k else .997))
                    for u in range(0, n, 3):
                        d.vol(t + u, BASS[k], 205 * math.exp(-u / 15) * min(1, (n - u) / 5))
                        if u in (0, 6, 12):
                            d.set(t + u, 0x80 + BASS[k], W_BASS + {0: 2, 6: 1, 12: 0}[u])
                    d.vol(t + n - 1, BASS[k], 0)
        # The keys: the left hand on the beat, the right off it.
        if b >= 8:
            c = CH[name]
            for oscs, notes, hits in ((LOW, c[:3], (0, 6, 8) if not end else (0,)), (HIGH, [n + 12 for n in c[1:]], (2, 5, 10, 13) if not end else (0,))):
                for i, q in enumerate(hits):
                    t = t0 + q * S16
                    n = (hits[i + 1] - q if i + 1 < len(hits) else 16 - q + hits[0]) * S16
                    n = min(n, BAR * BARS - t)
                    if end and b == 33:
                        continue
                    for o, m in zip(oscs, notes):
                        d.tune(t, o, note_(m))
                        for u in range(0, n, 4):
                            v = (150 if b < 12 else 112) * math.exp(-u / (60 if end else 12))
                            d.vol(t + u, o, v)
                            if u in (0, 8):
                                d.set(t + u, 0x80 + o, W_KEY + (2 if u == 0 else 1))
        # The song.
        if 12 <= b < 20:
            line(b, TUNE[b % 4], 185, 1)
        elif 20 <= b < 24:
            line(b, MIDDLE[b % 4], 170, 0)
        elif 24 <= b < 32:
            line(b, (ANSWER if b < 28 else TUNE)[b % 4], 195, 2 if b < 28 else 1)
        elif b == 32:
            line(b, [(0, 14, 81)], 180, 1)
        # Brass, to answer it.
        if 16 <= b < 20 or 24 <= b < 32:
            for q in ((6, 14) if b % 2 else (7, 10)):
                t = t0 + q * S16
                for k, o in enumerate(STAB):
                    d.tune(t, o, note_(CH[name][k + 1] + 12))
                    for u in range(0, 15, 3):
                        d.vol(t + u, o, 150 * math.exp(-u / 7))
                    d.vol(t + 15, o, 0)
    return d.stream()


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
    dst = pathlib.Path(args[0]) if args else ROOT / "src/userland/cardplay/tinband.dat"
    dst.write_bytes(SHOW.build(ram, song))
    if prev:
        a = wall()
        s = stage()
        a = np.where(s, s, a)
        s = arcs()
        SHOW.previews(prev, (("stage", np.where(s, s, a)[:, :640]),))
    if wav:
        cardplay.write_wav(wav, ram, song, TICKS)


if __name__ == "__main__":
    main()
