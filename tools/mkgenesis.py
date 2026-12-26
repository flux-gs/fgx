#!/usr/bin/env python3
# SPDX-License-Identifier: BSD-2-Clause
# SPDX-FileCopyrightText: Copyright (c) 2026 flux and the FGX contributors
"""mkgenesis -- genesis(1)'s world, story and music, one file.

    tools/mkgenesis.py [-w music.wav] [-p previews] [out]

Everything is drawn and composed here; there is no other source.  cardplay.py
describes the file.  The world is the card's living layer: this says what it is
at the beginning, what its 16 materials are and make of each other, and when
its sources give what.  What comes of it is not worked out here, nor by the
program: the rain finds the lake, the fire the trees, and the lake the fire
under the mountain, by themselves.

A quarter is 36 ticks and a bar 144; 30 bars are 4,320 ticks.
"""
import math
import pathlib
import sys

import numpy as np
from PIL import Image, ImageDraw

import cardplay
from cardplay import (A as LA, B as LB, C as LC, ACROSS, CELLREG, DOWN, FADE, LAYERS, LINES, NOTE, PHASE, Doc, Model, Show,
                      Sound, bayer, glow, noise, saw, shade, square)

ROOT = pathlib.Path(__file__).resolve().parent.parent
Q = 36
BAR = 4 * Q
BARS = 30
TICKS = BARS * BAR
rng = np.random.default_rng(1969)

# --------------------------------------------------------------- materials ---
(EMPTY, STONE, SOIL, CLOUD, WATER, WOOD, LEAF, FIRE,
 LAVA, STEAM, SMOKE, EMBER, SNOW, FLOWER, TIP, NIGHT) = range(16)
STOPS = {
    EMPTY: [(0, 0, 0), (120, 120, 126), (255, 255, 255)],
    STONE: [(12, 12, 26), (84, 82, 108), (214, 206, 214)],
    SOIL: [(24, 12, 8), (112, 72, 44), (206, 160, 104)],
    CLOUD: [(20, 26, 54), (110, 124, 164), (236, 240, 255)],
    WATER: [(2, 14, 50), (18, 92, 190), (160, 232, 255)],
    WOOD: [(20, 10, 6), (100, 60, 34), (200, 146, 90)],
    LEAF: [(4, 28, 14), (34, 124, 46), (180, 232, 90)],
    FIRE: [(60, 4, 0), (236, 62, 0), (255, 190, 30), (255, 255, 210)],
    LAVA: [(60, 4, 6), (206, 36, 0), (255, 136, 10), (255, 236, 130)],
    STEAM: [(60, 74, 110), (150, 170, 200), (240, 248, 255)],
    SMOKE: [(14, 12, 20), (56, 50, 62), (130, 120, 124)],
    EMBER: [(30, 14, 16), (130, 30, 10), (255, 120, 20), (255, 226, 130)],
    SNOW: [(110, 130, 190), (196, 214, 244), (255, 255, 255)],
    FLOWER: [(90, 10, 60), (240, 80, 150), (255, 220, 230)],
    TIP: [(40, 90, 10), (130, 210, 40), (236, 255, 150)],
    NIGHT: [(4, 6, 22), (44, 56, 118), (170, 190, 244)],
}
PAL = cardplay.palette(STOPS)
SHOW = Show(TICKS, PAL, wide=True, needs=7)
WIRES = cardplay.Wires(SHOW)
WORLD = cardplay.Living(SHOW)
mat, react = WORLD.material, WORLD.react

# What nothing weighs, 4: what is lighter rises.
mat(EMPTY, 4, moves=1)
mat(STONE, 15, born=(5, 3))
mat(SOIL, 15, born=(5, 5))
mat(CLOUD, 15, born=(9, 3))
mat(WATER, 8, moves=1, slides=1, flows=1, born=(7, 3))
mat(WOOD, 15, born=(5, 5))
mat(LEAF, 15, born=(5, 7))
mat(FIRE, 3, moves=1, slides=1, flows=1, ready=7, born=(12, 3), age=84, dies=SMOKE)
mat(LAVA, 11, moves=1, slides=1, flows=1, ready=4, born=(11, 4))
mat(STEAM, 2, moves=1, slides=1, flows=1, ready=9, born=(9, 6), age=9, dies=EMPTY)
mat(SMOKE, 1, moves=1, slides=1, flows=1, ready=5, born=(8, 7), age=44, dies=EMPTY)
mat(EMBER, 6, moves=1, slides=1, ready=7, born=(12, 3), age=13, dies=EMPTY)
mat(SNOW, 6, moves=1, slides=1, ready=3, born=(12, 3))
mat(FLOWER, 15, born=(9, 6))
mat(TIP, 15, born=(12, 3), age=64, dies=LEAF)
mat(NIGHT, 15, born=(8, 7))

# In the end `how` is one chance in 2 to the (15 - how) each time they meet.
react(EMPTY, TIP, TIP, 9)               # it grows
react(WATER, SOIL, TIP, 7)              # rain on the ground
react(LEAF, WATER, FLOWER, 5)
for m, fire, ember in ((LEAF, 13, 11), (TIP, 13, 11), (FLOWER, 13, 11)):
    react(m, FIRE, FIRE, fire)
    react(m, EMBER, FIRE, ember)
    react(m, LAVA, FIRE, 13)
react(WOOD, FIRE, EMBER, 9)
react(WOOD, EMBER, FIRE, 10)
react(WOOD, LAVA, FIRE, 12)
react(FIRE, WATER, STEAM, 14)
react(WATER, FIRE, STEAM, 9)
react(EMBER, WATER, EMPTY, 11)
react(LAVA, EMPTY, STONE, 4)            # it cools where air is
react(LAVA, WATER, STONE, 3)
react(WATER, LAVA, STEAM, 12)
react(SNOW, WATER, WATER, 8)
react(SNOW, LAVA, WATER, 13)
react(SNOW, FIRE, WATER, 13)
react(SNOW, EMBER, WATER, 11)

# --------------------------------------------------------------- the world ---
W, H = 320, 180
PEAK = 78                               # the mountain's middle
VENT = range(PEAK - 3, PEAK + 4)
CRATER = 50
SINK = range(168, 176)                  # where the lake's floor is thin
TREES = [(214, 26), (232, 36), (249, 30), (268, 42), (287, 32), (305, 38)]


def ground(x):
    wob = 1.5 * math.sin(x * .19) + 1.2 * math.sin(x * .47 + 1)
    d = abs(x - PEAK)
    y = 118 + wob * .7
    if d < 64:
        y = min(y, 46 + 72 * (d / 64) ** .82 + wob)
    if 136 <= x < 206:
        y = 114 + 20 * math.sin((x - 136) / 70 * math.pi) ** .8
    elif x >= 206:
        y = 113 - (x - 206) * .10 + wob * .5
    return y


SURFACE = [int(round(ground(x))) for x in range(W)]


def world():
    """The land as it is in the beginning, bytes of the living layer."""
    y, x = np.mgrid[0:H, 0:W].astype(float)
    top = np.array(SURFACE)[None, :]
    solid = y >= top
    big, mid, fine = noise(180, 320, 20, 3), noise(180, 320, 10, 4), noise(180, 320, 4, 5)
    wall = big * 9 + mid * 5
    chamber = ((x - PEAK) / 47) ** 2 + ((y - 156) / 17) ** 2 < .82 + .03 * wall
    cavern = ((x - 180) / 40) ** 2 + ((y - 150) / 10) ** 2 < .82 + .03 * wall
    neck = (x > 78) & (x < 172) & (y > 129 + (x - 78) * .15) & (y < 162 - (x - 104) * .06)
    vent = (abs(x - PEAK - 1.6 * np.sin(y * .16)) < 3.4 + np.clip(y - 118, 0, 24) * .22) & (y > CRATER) & (y < 158)
    bowl = (abs(x - PEAK) < 9 - (y - 44) * .55) & (y < 60)
    sink = (abs(x - 172 - 1.2 * np.sin(y * .5)) < 6) & (y > 128) & (y < 152)
    empty = chamber | cavern | neck | vent | bowl | sink
    rock = solid & ~empty
    # Rock in bent layers, lit where it faces up and to the left of a hollow.
    layers = np.sin((y + 7 * np.sin(x * .025 + 1) + 9 * mid) * .55)
    v = 5.2 + 1.5 * layers + 3.2 * (fine - .5) + 2 * (big - .5) - np.clip((y - top) * .018, 0, 1.6)
    up = rock & ~np.roll(rock, 1, 0)
    v += 3.4 * up + 1.6 * (np.roll(up, 1, 0) & rock) + 1.2 * (rock & ~np.roll(rock, 1, 1))
    v -= 2.2 * (rock & ~np.roll(rock, -1, 0))
    a = np.where(rock, STONE * 16 + np.clip(np.floor(v + bayer(H, W) * .8), 1, 14).astype(int), 0)
    # Earth on it where it is not steep.
    for c in range(W):
        if abs(c - PEAK) > 60 and not 140 < c < 202:
            for k in range(4 + int(2 * fine[90, c])):
                a[SURFACE[c] + k, c] = SOIL * 16 + int(np.clip(10 - 1.4 * k + 3 * (fine[SURFACE[c] + k, c] - .5), 2, 13))
    # Crystals in the cave.
    for c, r, ln, s in [(153, 146, 4, 1), (161, 144, 6, 0), (187, 143, 8, -1), (195, 144, 6, 0), (203, 146, 4, 1),
                        (190, 158, -7, 0), (198, 157, -9, 1), (205, 155, -5, -1)]:
        n = abs(ln)
        for k in range(n + 6):
            wide = max(0, min(2, (n + 5 - k) // 4))
            for q in range(-wide, wide + 1):
                yy, xx = r - 4 + k if ln > 0 else r + 4 - k, c + q + s * k // 4
                if 0 <= yy < H and not solid[yy, xx] or empty[min(yy, H - 1), xx] or k < 5:
                    a[min(yy, H - 1), xx] = NIGHT * 16 + (13 if q < 0 else 10 if q == 0 else 6) - k // 5
    # The plugs, and the fire below.
    for yy in range(CRATER + 6, CRATER + 18):
        for c in range(PEAK - 9, PEAK + 10):
            if a[yy, c] == 0:
                a[yy, c] = STONE * 16 + 6 + int(4 * fine[yy, c])
    for yy in range(131, 137):
        for c in range(166, 179):
            if a[yy, c] == 0:
                a[yy, c] = STONE * 16 + 6 + int(4 * fine[yy, c])
    for yy in range(160, 176):
        for c in range(24, 130):
            if a[yy, c] == 0:
                a[yy, c] = LAVA * 16 + int(np.clip(9 + (yy - 160) * .5 + 5 * (fine[yy, c] - .5) + rng.random() * 1.5, 6, 15))
    return a.astype(np.uint8)


# ------------------------------------------------------------ what is behind ---
def far():
    """Mountains a long way off, 768 across, the sky left clear."""
    a = np.zeros((364, 768), int)
    x = np.arange(768) * 2 * math.pi / 768
    n = noise(364, 768, 14, 21, 16)
    for base, high, k, sh, ph in ((196, 46, (2, 5, 11, 23), 7.5, 1.0), (226, 40, (3, 7, 13, 29), 5.0, 2.2), (262, 30, (2, 6, 17, 31), 3.0, .4)):
        top = base - high * sum((1 - np.abs(np.sin(x * q / 2 + ph * q))) / (i + 1) ** 1.1 for i, q in enumerate(k)) / 1.3
        y = np.arange(364)[:, None]
        on = y >= top[None, :]
        lean = np.sin(x[None, :] * 26 + (y - top[None, :]) * .16) + .6 * np.sin(x[None, :] * 61 - (y - top[None, :]) * .21)
        v = sh + 1.1 * lean * np.exp(-(y - top[None, :]) / 40) + 2.6 * (n - .5) + 2.2 * np.exp(-(y - top[None, :]) / 5) - .3
        a = np.where(on, NIGHT * 16 + np.clip(np.floor(v + bayer(364, 768) * .9), 1, 13).astype(int), a)
    return a


def clouds():
    a = np.zeros((168, 768), int)
    n = (noise(168, 768, 56, 31, 96) + .55 * noise(168, 768, 28, 32, 48) + .3 * noise(168, 768, 14, 33, 24) + .15 * noise(168, 768, 7, 34, 12)) / 2
    y = np.arange(168)[:, None]
    body = n * 1.25 + .42 - (y / 168) ** 1.1 * .95
    under = np.roll(body, -9, 0) - body
    v = 5.5 + 9 * (body - .5) + 16 * under + 2.5
    b = bayer(168, 768)
    return np.where(body > .47 + .16 * b, CLOUD * 16 + np.clip(np.floor(v + b), 2, 13).astype(int), a)


def stars():
    a = np.zeros((360, 640), np.uint8)
    for _ in range(210):
        x, y = int(rng.integers(0, 640)), int(250 * rng.random() ** 1.4)
        a[y, x] = 15 if rng.random() < .25 else int(rng.integers(6, 12))
        if rng.random() < .05 and 0 < x < 639 and 0 < y:
            a[y, x - 1] = a[y, x + 1] = a[y - 1, x] = a[y + 1, x] = 5
    return a


def disc(size, hue, level, spots=0):
    y, x = np.mgrid[0:size, 0:size] - size / 2 + .5
    d = np.hypot(x, y) / (size / 2)
    v = level - 3 * d ** 3
    for k in range(spots):
        q = np.random.default_rng(k + 5).random(3)
        v -= 2.6 * (np.hypot(x - (q[0] - .5) * size * .7, y - (q[1] - .5) * size * .7) < 2 + q[2] * 4)
    return shade(v, np.full((size, size), hue), d < 1, .5)


def bird(k):
    a = np.zeros((16, 16), np.uint8)
    w = (-3, 0, 3, 0)[k]
    im = Image.new("L", (64, 64))
    ImageDraw.Draw(im).line([(6, 30 + w * 4), (20, 24 + w * 2), (32, 32), (44, 24 + w * 2), (58, 30 + w * 4)], fill=255, width=6)
    return np.where(np.asarray(im.resize((16, 16), Image.BOX)) > 90, 1, a).astype(np.uint8)


def sky(*stops):
    """Colors from the top row to the 240th, and that one on down."""
    c = np.array(stops, float)
    at = np.clip(np.arange(360) / 240, 0, 1) * (len(c) - 1)
    k = np.minimum(at.astype(int), len(c) - 2)
    v = c[k] + (at - k)[:, None] * (c[k + 1] - c[k])
    v = np.clip(np.floor(v / 17 + np.array([.25, .75])[np.arange(360) % 2][:, None]), 0, 15).astype(int)
    return b"".join(bytes((g << 4 | b, r)) for r, g, b in v)


DARK = ((0, 0, 0), (0, 0, 0), (0, 0, 0))
DUSK = ((2, 4, 22), (14, 20, 58), (52, 48, 96))
GRAY = ((20, 26, 48), (42, 54, 84), (84, 96, 120))
DAWN = ((40, 60, 130), (150, 120, 160), (255, 190, 130))
DAY = ((40, 100, 200), (110, 170, 235), (215, 235, 245))
RED = ((14, 4, 14), (72, 14, 18), (190, 66, 20))
STORM = ((16, 14, 26), (44, 40, 62), (92, 78, 92))
SNOWY = ((6, 12, 40), (36, 52, 104), (124, 140, 186))
mix = lambda a, b, f: tuple(tuple(p + (q - p) * f for p, q in zip(u, v)) for u, v in zip(a, b))

# --------------------------------------------------------------- the story ---
at_bar = lambda b: int(b * BAR)

# What the music's voices are played on; 0 and 1 are the kernel's bell.
PAD, BASS, HARP, LEAD, LECHO, HORN = range(2, 8), (8, 9), range(10, 14), (14, 15), 16, (17, 18)
DRUM, TICK, RUMBLE, BELL, HISS = (19, 20), 21, 22, (23, 24), 25


def rain(rate, what=WATER):
    """Seven clouds' worth, from the top."""
    return [(6 + 45 * k, 0, 40, 1, what, rate, "born") for k in range(7)]


def story():
    s, show, w = WORLD, SHOW, WIRES
    show.maps = [np.zeros((512, 32), int) for _ in range(3)]
    show.maps[0][:13] = show.cut(far())
    show.maps[2][:6] = show.cut(clouds())
    show.bitmap = stars()
    show.move(0, LINES, 2)
    show.move(0, CELLREG, 5)
    # Stars by night, all else all the time.
    for b, on in ((0, 1), (4, 0), (11.5, 0), (25.5, 1)):
        show.move(at_bar(b), LAYERS, 0x3A | on)
    for k in range(8):
        show.move(k * 7, FADE, k)
        show.move(TICKS - 8 - k * 9, FADE, k)
    for k, f in enumerate((0, .3, .65, 1)):
        show.store(k * 14, 0x8C00, sky(*mix(DARK, DUSK, f)))
        show.store(TICKS - 10 - k * 18, 0x8C00, sky(*mix(DARK, SNOWY, f)))
    now = DUSK
    for b, long, to in ((2, 1.4, GRAY), (5.2, 1.2, DAWN), (7, 1.6, DAY), (10.4, 1.4, RED), (18.2, 1.4, STORM), (24.6, 1.4, SNOWY)):
        for k in range(1, 6):
            show.store(at_bar(b + long * k / 5), 0x8C00, sky(*mix(now, to, k / 5)))
        now = to
    # Clouds come down from above, and go up again.
    show.move(0, DOWN + LC, 200)
    show.move(0, ACROSS + LC, 0, .35)
    for b, long, a, z in ((1.4, 1.6, 200, 4), (5, 1.4, 4, 200), (10, 1.6, 200, 60), (17.8, 1.4, 60, 0), (24.8, 1.6, 0, 40)):
        show.move(at_bar(b), DOWN + LC, a, (z - a) / (long * BAR))
        show.move(at_bar(b + long), DOWN + LC, z)
    show.move(0, ACROSS + LB, 0, .04)

    # The sun behind the far mountains, up and away; the moon at both ends.
    sun = show.anim([disc(32, FIRE, 15)])
    moon = show.anim([disc(32, SNOW, 13, 6)])
    behind = dict(front=3, bits=0x18)
    show.add(at_bar(5), 5 * BAR, sun, 330, 250, vx=3, vy=-5, **behind)
    show.add(0, 2.4 * BAR, moon, 470, 92, vx=1, vy=0, **behind)
    show.add(at_bar(25.6), 4.4 * BAR - 2, moon, 330, 200, vx=2, vy=-3, **behind)
    flock = show.anim([bird(k) for k in range(4)], log=3)
    for k, (dx, dy) in enumerate(((0, 0), (-18, 9), (-20, -10), (-38, 17), (-40, -19), (-58, 24))):
        show.add(at_bar(7.6) + k * 3, 3.0 * BAR, flock, -20 + dx, 120 + dy, vx=26, vy=-2 - k % 2, front=2)
        show.add(at_bar(11.4) + k * 2, 1.2 * BAR, flock, 560 + dx, 150 + dy, vx=60, vy=-28 + 2 * k, front=2)

    s.begin(world())
    # Magma goes on being hot while there is any.
    hot = [(52, 161, 52, 2, LAVA, 5, "born all")]
    s.sources(3, hot)
    s.sources(at_bar(2), rain(0) + hot)
    s.sources(at_bar(3), rain(2) + hot)
    s.sources(at_bar(5.2), rain(0)[:4] + hot)
    # Trees: their trunks, and then what grows on them.
    trunks = [(x - 1 - (h > 34), SURFACE[x] - h, 3 + (h > 34), h + 1, WOOD, 34, "born") for x, h in TREES]
    s.sources(at_bar(5.8), trunks + hot)
    s.sources(at_bar(7), [(x - 8, SURFACE[x] - h - 7, 17, 13, TIP, 5, "born") for x, h in TREES] + hot)
    s.sources(at_bar(7.6), [(x - 8, SURFACE[x] - h - 7, 17, 13, TIP, 2, "born") for x, h in TREES] + hot)
    s.sources(at_bar(8.2), hot)
    # The mountain: smoke first, then its plug goes.
    s.sources(at_bar(10), [(PEAK - 2, 49, 5, 2, SMOKE, 40, "born")] + hot)
    s.sources(at_bar(11), [(PEAK - 2, 49, 5, 2, SMOKE, 110, "born"), (PEAK - 1, 50, 3, 1, FIRE, 20, "born")] + hot)
    s.sources(at_bar(12), [(PEAK - 5, CRATER + 2, 11, 19, EMPTY, 255, "all")] + hot)
    fire = [(PEAK - 2, 53, 5, 3, LAVA, 34, "born"), (PEAK - 3, 47, 7, 3, FIRE, 40, "born"),
            (PEAK - 2, 120, 5, 3, FIRE, 60, "born"),
            (PEAK - 26, 14, 52, 14, EMBER, 0, "born"), (PEAK + 20, 6, 110, 8, EMBER, 0, "born"),
            (PEAK - 5, 28, 11, 16, FIRE, 0, "born")] + hot
    s.sources(at_bar(12) + 8, fire)
    s.sources(at_bar(13.7), fire + [(228, 4, 88, 6, EMBER, 1, "born")])
    s.sources(at_bar(15), fire + [(228, 4, 88, 6, EMBER, 2, "born")])
    burnt = [(226, 58, 94, 36, EMPTY, 3, "all")]
    s.sources(at_bar(17), [(PEAK - 2, 53, 5, 3, LAVA, 14, "born"), (PEAK - 3, 47, 7, 3, FIRE, 14, "born")] + hot + burnt)
    # The lake's floor goes, and the lake down on the fire.
    s.sources(at_bar(18), [(164, 129, 17, 10, EMPTY, 255, "all")] + hot)
    s.sources(at_bar(18) + 8, hot + burnt)
    s.sources(at_bar(20.4), rain(0) + hot + burnt)
    new = [(190, 104, 130, 6, TIP, 1, "born"), (2, 112, 24, 6, TIP, 1, "born")]
    s.sources(at_bar(21.4), rain(3) + hot)
    s.sources(at_bar(22.4), rain(3) + new)
    s.sources(at_bar(23.6), rain(0))
    s.sources(at_bar(24.6), [])
    s.sources(at_bar(25.4), rain(2, SNOW))
    s.sources(at_bar(26.4), rain(5, SNOW))
    s.sources(at_bar(29), rain(2, SNOW))
    for b, f in ((12, 11), (18, 10)):
        for k in range(f - 7):
            show.move(at_bar(b) + 2 * k, FADE, f - k)
        show.move(at_bar(b) + 2 * (f - 7), FADE, 7)

    # What the music does to it: nobody else says when.
    S_, H_ = w.SOURCE, w.HUE
    drops = [(HARP, S_ + k, 3, 40, 2) for k in range(7)]
    air = [(PAD, H_ + NIGHT, 14, 0, 4), (BELL, H_ + SNOW, 20, 0, 3)]
    quake = [(DRUM, w.PLACE + 1, 5, 30, 1), (DRUM, w.PLACE + 5, 9, 30, 2)]
    w.set(0, air)
    w.set(at_bar(2), drops + air)
    w.set(at_bar(5.2), [(LEAD, H_ + LEAF, 15, 0, 3), (HARP, H_ + FLOWER, 40, 0, 3), (LEAD, H_ + TIP, 12, 0, 3)] + air)
    w.set(at_bar(10), quake + air + [(RUMBLE, H_ + LAVA, 24, 0, 2)])
    w.set(at_bar(12), quake + [(DRUM, S_, 14, 20, 2), (DRUM, S_ + 1, 60, 20, 2), (DRUM, S_ + 3, 14, 60, 1), (DRUM, S_ + 4, 5, 60, 1),
                               (DRUM, S_ + 5, 70, 60, 2), (DRUM, H_ + LAVA, 22, 20, 3), (DRUM, H_ + FIRE, 22, 20, 3),
                               (HORN, H_ + CLOUD, 12, 0, 3), (HORN, H_ + NIGHT, 16, 0, 3)])
    w.set(at_bar(18) + 8, quake + [(HISS, H_ + STEAM, 40, 0, 3), (HISS, H_ + WATER, 30, 0, 3)] + air)
    w.set(at_bar(20.4), drops + air)
    w.set(at_bar(24.6), air + [(BELL, H_ + NIGHT, 30, 0, 3)])

    say = show.say
    say(0, "")
    say(40, "genesis: every grain is alive, and moved by the card alone")
    say(at_bar(1.8), "The harp makes the rain, and the rain finds the lake")
    say(at_bar(4.6), "")
    say(at_bar(6.4), "What water touches, grows")
    say(at_bar(9), "")
    say(at_bar(10.4), "The drums wake the mountain")
    say(at_bar(12.4), "")
    say(at_bar(14.6), "Embers find the forest by themselves")
    say(at_bar(16.6), "")
    say(at_bar(18), "The lake's floor gives way")
    say(at_bar(19.8), "")
    say(at_bar(22), "Rain")
    say(at_bar(23.6), "")
    say(at_bar(26), "Snow")
    say(at_bar(27.4), "")


# --------------------------------------------------------------- the music ---
W_PAD, W_BASS, W_HARP, W_LEAD, W_HORN, W_BELL = 1, 4, 5, 8, 9, 12
S_DRUM, S_TICK, S_HISS, S_RUMBLE = 32, 64, 72, 96


def instruments():
    s = Sound()
    for k, n in enumerate((5, 9, 14)):
        s.wave(W_PAD + k, [(q, v * (1.3 if q % 2 else .7), q * q * .7) for q, v, _ in saw(n)])
    s.wave(W_BASS, [(1, 1, 0), (2, .55, .5), (3, .3, 1), (4, .16, 2), (5, .1, 0)])
    for k, n in enumerate((2, 5, 10)):
        s.wave(W_HARP + k, [(q, 1 / q ** 1.1, q) for q in range(1, n + 1)])
    s.wave(W_LEAD, [(1, 1, 0), (2, .28, 1), (3, .16, 0), (4, .05, 2)])
    for k, n in enumerate((6, 12, 20)):
        s.wave(W_HORN + k, saw(n))
    s.wave(W_BELL, [(1, 1, 0), (3, .4, 1), (6, .32, 2), (9, .15, 0), (14, .1, 1)])
    r = np.random.default_rng(2)
    n = np.arange(8192) / RATE_
    hit = np.sin(2 * math.pi * (52 * n + 34 * (1 - np.exp(-n * 26)) / 26 * 2.4)) * np.exp(-n * 11) * 1.25 + r.normal(0, .5, 8192) * np.exp(-n * 60)
    s.sample(S_DRUM, np.tanh(hit * 1.3), 8192)
    k = np.arange(2048) / RATE_
    s.sample(S_TICK, np.diff(r.normal(0, .45, 2049)) * np.exp(-k * 70), 2048)
    h = r.normal(0, .3, 4096)
    s.sample(S_HISS, np.clip(h - .5 * np.roll(h, 1), -1, 1), 4096)
    low = np.cumsum(r.normal(0, 1, 8192))
    low -= np.linspace(low[0], low[-1], 8192)
    for _ in range(3):
        low = (low + np.roll(low, 1) + np.roll(low, 2)) / 3
    low -= np.convolve(np.concatenate([low, low, low]), np.ones(700) / 700, "same")[8192:16384]
    s.sample(S_RUMBLE, low / np.abs(low).max(), 8192)
    return s.ram


RATE_ = cardplay.RATE
# A root for the bass, and four notes over it.
CH = {"Dm": (38, 62, 65, 69, 74), "Bb": (34, 58, 62, 65, 70), "F": (41, 60, 65, 69, 72), "C": (36, 60, 64, 67, 72), "Gm": (43, 58, 62, 67, 70),
      "A": (33, 57, 61, 64, 69), "D": (38, 62, 66, 69, 74), "G": (43, 59, 62, 67, 71), "Bm": (35, 59, 62, 66, 71), "Em": (40, 59, 64, 67, 71),
      "Am": (33, 57, 60, 64, 69)}
SONG = ("Dm Dm  Dm Bb F C  D G  Bm G  D A  Dm Dm Bb C Dm A  Bb Gm Dm A  F C Dm Bb  Bb C F Gm Dm Dm").split()
# Bar, eighth, how many eighths, the note.
FLUTE = [(6, 0, 3, 74), (6, 3, 1, 76), (6, 4, 4, 78), (7, 0, 3, 79), (7, 3, 1, 78), (7, 4, 4, 74), (8, 0, 3, 78), (8, 3, 1, 81), (8, 4, 2, 83),
         (8, 6, 2, 81), (9, 0, 4, 79), (9, 4, 2, 78), (9, 6, 2, 76), (10, 0, 6, 74), (11, 0, 4, 73)]
AFTER = [(21, 0, 3, 72), (21, 3, 1, 74), (21, 4, 4, 76), (22, 0, 4, 77), (22, 4, 2, 76), (22, 6, 2, 74), (23, 0, 6, 72), (23, 6, 2, 69), (24, 0, 8, 70)]
HORNS = [(12, 0, 3, 62), (12, 3, 1, 62), (12, 4, 4, 65), (13, 0, 4, 69), (13, 4, 4, 65), (14, 0, 3, 70), (14, 3, 1, 69), (14, 4, 4, 65),
         (15, 0, 6, 67), (15, 6, 2, 64), (16, 0, 3, 74), (16, 3, 1, 72), (16, 4, 4, 69), (17, 0, 8, 73), (18, 0, 8, 70), (19, 0, 8, 67)]
BOX = [(25, 0, 89), (25, 2, 86), (25, 4, 82), (25, 6, 86), (26, 0, 88), (26, 2, 84), (26, 4, 91), (26, 6, 88), (27, 0, 89), (27, 2, 84), (27, 4, 81), (27, 6, 84),
       (28, 0, 86), (28, 3, 82), (28, 6, 79), (29, 0, 86), (29, 4, 81), (0, 1, 86), (0, 5, 81), (1, 2, 89), (1, 6, 81)]


def music():
    d = Doc(TICKS)
    for k, o in enumerate(PAD):
        d.start(o, W_PAD, 0, k & 1)
    for k in (0, 1):
        d.start(BASS[k], W_BASS, 0, k)
        d.start(LEAD[k], W_LEAD, 0, k)
        d.start(HORN[k], W_HORN, 0, k)
        d.start(BELL[k], W_BELL, 0, k)
        d.start(DRUM[k], S_DRUM, 0x2D, k)
    for k, o in enumerate(HARP):
        d.start(o, W_HARP + 2, 0, k & 1)
    d.start(LECHO, W_LEAD, 0, 1)
    d.start(TICK, S_TICK, 0x1B, 1)
    d.start(HISS, S_HISS, 0x24, 0)
    d.start(RUMBLE, S_RUMBLE, 0x2D, 1)
    for o in (*PAD, *BASS, *LEAD, *HORN, *BELL, *HARP, LECHO, HISS, RUMBLE):
        d.free(o)
    d.set(0, HISS, 0)
    d.set(0, 0x20 + HISS, 2)
    d.set(0, RUMBLE, 90)
    d.set(0, 0x20 + RUMBLE, 0)
    E = Q // 2
    curve = lambda pts: (lambda t: float(np.interp(t / BAR, *zip(*pts))))

    loud = curve([(0, 0), (1, 70), (5, 70), (6, 96), (10, 80), (12, 110), (18, 96), (20, 60), (24, 84), (28, 70), (29.8, 0), (30, 0)])
    dark = lambda b: 2 if 12 <= b < 18 else 1 if 6 <= b < 10 else 0
    for b, name in enumerate(SONG):
        t0 = b * BAR
        for k, o in enumerate(PAD):
            n = CH[name][1 + k // 2] - (12 if b < 2 or 10 <= b < 12 else 0)
            d.tune(t0, o, NOTE(n) * (1.0025 if k & 1 else .9975))
            d.set(t0, 0x80 + o, W_PAD + dark(b))
            fresh = b == 0 or SONG[b - 1] != name
            for t in range(0, BAR, 6):
                d.vol(t0 + t, o, loud(t0 + t) * (min(1, (t + 8) / 26) if fresh else 1) * min(1, (BAR - t + 10) / 16))
    # The bass.
    for b, name in enumerate(SONG):
        if b < 2 or b >= 28:
            continue
        root = CH[name][0]
        hot = 12 <= b < 18
        beats = range(0, 16, 1) if hot else (0, 6, 8) if 6 <= b < 10 else (0, 2, 4, 6, 8, 10, 12, 14) if b in (10, 11) else (0, 8)
        beats = list(beats)
        for i, q in enumerate(beats):
            t0 = b * BAR + q * Q // 4
            n = ((beats[i + 1] if i + 1 < len(beats) else 16) - q) * Q // 4
            up = 12 if hot and q % 4 == 2 else 7 if hot and q % 8 == 7 else 0
            for k in (0, 1):
                d.tune(t0, BASS[k], NOTE(root + up) * (1.002 if k else .998))
                for t in range(0, n, 3):
                    v = (190 if hot else 150 if b < 21 else 110) * math.exp(-t / (16 if hot else 60)) * min(1, (n - t) / 6)
                    d.vol(t0 + t, BASS[k], v)
                d.vol(t0 + n - 1, BASS[k], 0)
    # The harp, a drop to a note.
    string = 0
    for b, name in enumerate(SONG):
        busy = {**{k: 1 for k in range(2, 6)}, **{k: .8 for k in range(6, 10)}, **{k: 1 for k in range(20, 25)}, 25: .5, 26: .5, 27: .4}.get(b, 0)
        if not busy:
            continue
        c = CH[name]
        run = [c[1], c[3], c[2], c[4], c[1] + 12, c[4], c[3], c[2]] if b % 2 else [c[4], c[2], c[3], c[1], c[3], c[4], c[2] + 12, c[4]]
        for q in range(16 if 3 <= b < 6 or 21 <= b < 24 else 8):
            step = Q // 4 if 3 <= b < 6 or 21 <= b < 24 else E
            t0 = b * BAR + q * step
            o = HARP[string]
            string = (string + 1) % 4
            d.tune(t0, o, NOTE(run[q % 8] + 12))
            v0 = 165 * busy * (1.1 if q % 4 == 0 else .82)
            life = 4 * step - 1
            for t in range(0, life, 4):
                d.vol(t0 + t, o, v0 * math.exp(-t / 13))
                if t in (0, 8):
                    d.set(t0 + t, 0x80 + o, W_HARP + (2 if t == 0 else 0))

    def line(notes, voice, wave, level, attack, echo=None):
        for b, q, ln, n in notes:
            t0, dur = b * BAR + q * E, ln * E
            for i, o in enumerate(voice):
                for lag, g, oo in ((0, 1, o),) + (((echo[1], .4, echo[0]),) if echo and i == 0 else ()):
                    for t in range(0, dur, 4):
                        vib = 1 + .006 * math.sin((t0 + t) / 60 * 2 * math.pi * 5) * min(1, max(0, t - 14) / 24)
                        d.tune(t0 + lag + t, oo, NOTE(n) * (.998 if i else 1.002) * vib)
                        d.vol(t0 + lag + t, oo, level * g * min(1, (t + 2) / attack) * min(1, (dur - t) / 7) * (.82 + .18 * math.sin(t / dur * math.pi)))
                    d.vol(t0 + lag + dur - 1, oo, 0)
                    d.set(t0 + lag, 0x80 + oo, wave)
    line(FLUTE, LEAD, W_LEAD, 165, 7, (LECHO, 27))
    line(AFTER, LEAD, W_LEAD, 140, 8, (LECHO, 27))
    line(HORNS, HORN, W_HORN + 2, 150, 6)
    line([(b, q, ln, n - 12) for b, q, ln, n in HORNS if b < 18], LEAD, W_HORN + 1, 110, 6)
    for b, q, n in BOX:
        t0 = b * BAR + q * E
        for k, o in enumerate(BELL):
            d.tune(t0, o, NOTE(n) * (1.001 if k else .999))
            for t in range(0, 32, 4):
                d.vol(t0 + t, o, 120 * math.exp(-t / 14))
            d.vol(t0 + 32, o, 0)
    # The drums.
    hot = ((0, 235), (3, 130), (6, 190), (8, 225), (10, 120), (11, 140), (14, 200))
    for b in range(30):
        pat = {10: ((0, 150), (8, 110)), 11: ((0, 170), (4, 120), (8, 170), (12, 130), (14, 150), (15, 180)), 18: ((0, 255),), 19: ((0, 180), (8, 120)),
               17: ((0, 235), (4, 210), (8, 225), (10, 190), (12, 215), (13, 200), (14, 225), (15, 240)), 20: ((0, 130),)}.get(b, hot if 12 <= b < 17 else
               ((0, 105), (10, 70)) if 6 <= b < 10 else ())
        for q, v in pat:
            for k, o in enumerate(DRUM):
                d.hit(b * BAR + q * Q // 4, o, v, (470 if v > 200 else 560) + 6 * k)
        if 6 <= b < 10 or 12 <= b < 18:
            for q in range(0, 16, 2):
                d.hit(b * BAR + q * Q // 4, TICK, (110, 50, 80, 50)[q // 2 % 4], 520)
    deep = curve([(0, 0), (9.6, 0), (11, 110), (12, 220), (13, 120), (17, 110), (18, 235), (19.5, 120), (20.6, 0), (30, 0)])
    air = curve([(0, 0), (2, 0), (2.8, 26), (5, 26), (5.8, 0), (11.9, 0), (12, 150), (12.8, 36), (17.9, 26), (18, 120), (18.7, 60), (19.6, 110), (20.6, 60),
                 (21.4, 34), (24, 30), (25.4, 0), (30, 0)])
    for t in range(0, TICKS, 6):
        d.vol(t, RUMBLE, deep(t))
        d.vol(t, HISS, air(t))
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
    dst = pathlib.Path(args[0]) if args else ROOT / "src/userland/cardplay/genesis.dat"
    dst.write_bytes(SHOW.build(ram, song))
    if prev:
        SHOW.previews(prev, (("far", far()), ("clouds", clouds()), ("world", world())))
    if wav:
        cardplay.write_wav(wav, ram, song, TICKS)


if __name__ == "__main__":
    main()
