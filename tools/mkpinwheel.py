#!/usr/bin/env python3
# SPDX-License-Identifier: BSD-2-Clause
# SPDX-FileCopyrightText: Copyright (c) 2026 flux and the FGX contributors
"""mkpinwheel -- pinwheel(1)'s pictures, motion and music, one file.

    tools/mkpinwheel.py [-w music.wav] [-p previews] [out]

The card does not turn a sprite: every angle and every size here is a picture
drawn beforehand, and the player says which.  cardplay.py describes the file; the
ships, the rock and the instruments are mkstarfall.py's.  A sixteenth note is 6
ticks and a bar 96, so the 32 bars are 3,072 ticks.
"""
import math
import pathlib
import struct
import sys

import numpy as np
from PIL import Image, ImageDraw, ImageFont

import cardplay
import mkstarfall as sf
from cardplay import (A as LA, ACROSS, B as LB, CELLREG, DOWN, FADE, LAYERS, NOTE, Doc, Model, Show, glow, shade)
from mkstarfall import CYAN, GRAY, GREEN, ICE, MAGENTA, ORANGE, RED, ROCK, STEEL, VIOLET, YELLOW

ROOT = pathlib.Path(__file__).resolve().parent.parent
S16, BAR, BARS = 6, 96, 32
TICKS = BAR * BARS
ANGLES, FLIGHT, CLOCK, ROCKS, COINS = (BAR * b for b in (0, 6, 13, 20, 26))
SHOW = Show(TICKS, sf.PAL, shadow=(9, 12))
rng = np.random.default_rng(1908)
TAU = 2 * math.pi


# ---------------------------------------------------------------- pictures ---
def cog(size, teeth, pitch, spokes, hue, hub, turn):
    """A wheel with a tooth half a tooth's pitch from 3 o'clock for a pinion, and at
    3 o'clock for the others."""
    m = Model(size, size)
    depth = 4.6
    first = .5 if spokes == 4 else 0
    rim = []
    for k in range(teeth):
        for at, r in ((-.30, -depth), (-.15, depth), (.15, depth), (.30, -depth)):
            a = (k + first + at) / teeth * TAU
            rim.append(((pitch + r) * math.cos(a), (pitch + r) * math.sin(a)))
    m.poly(rim, 8, hue, 9, 1.6)
    inner = pitch - depth - 6
    m.oval(0, 0, inner, inner, 9, hue, 4, 1)
    for k in range(spokes):
        a = (k + .5) / spokes * TAU
        c, s, w = math.cos(a), math.sin(a), inner * .13
        m.poly([(c * r - s * q, s * r + c * q) for r, q in ((0, -w), (inner + 1, -w), (inner + 1, w), (0, w))],
               11, hue, 10, 1.4)
    m.oval(0, 0, inner * .36, inner * .36, 14, hub, 10, 2)
    m.oval(0, 0, inner * .13, inner * .13, 17, GRAY, 11, 1)
    return m.draw(turn)


def coin(turn, size=48):
    """A coin turned about an upright axis; half a turn shows its other, like face."""
    n, r, thick = size * 4, 21.5, 2.6
    y, x = np.mgrid[0:n, 0:n] / 4 - size / 2 + .125
    c, s = math.cos(turn), math.sin(turn)
    if c < 0:                               # the other face is the same one
        c, s = -c, -s
    wide = max(c, .001)
    half = np.sqrt(np.clip(r * r - y * y, 0, None))
    off = thick * s                         # the near face's middle
    u = (x - off) / wide
    face = (np.hypot(u, y) < r)
    solid = face | (np.abs(x) < half * wide + abs(off)) & (np.abs(y) < r) & (np.abs(x) - abs(off) < half * wide)
    d = np.hypot(u, y)
    a = np.arctan2(y, u)
    star = d < 11.5 * (.70 + .30 * np.cos(5 * (a + math.pi / 2))) ** .9 + 1.5
    shine = np.clip(1 - np.abs(u * .7 + y * .5 + 34 * math.sin(turn * 2)) / 9, 0, 1)
    lev = np.where(d > r - 3, 11 - 3 * (y + u * .6) / r, 7.5 + 2.5 * c - 2 * y / r)
    lev = np.where(star, 12.5 - 2.5 * y / r, lev) + 5 * shine
    lev = np.where(face, lev, 4.5 + 2.5 * (np.floor(y * .8) % 2) - 1.5 * y / r)
    box = lambda v: v.reshape(size, 4, size, 4).mean((1, 3))
    cover = box(solid.astype(float))
    return shade(box(lev * solid) / np.maximum(cover, .01), np.full((size, size), YELLOW), cover > .45, .4)


def label(text):
    im = Image.new("L", (64, 16))
    f = ImageFont.load_default(13)          # Pillow's own: Aileron, CC0
    ImageDraw.Draw(im).text((32, 8), text, 255, f, "mm")
    a = np.asarray(im) / 255
    return np.where(a > .35, GRAY * 16 + np.clip(a * 15, 6, 15).astype(int), 0).astype(np.uint8)


def dot(size, bright):
    y, x = np.mgrid[0:16, 0:16] - 7.5
    v = np.clip(size + .8 - np.hypot(x, y), 0, 1)
    return shade(v * bright, np.full((16, 16), ICE), v > .2, .2)


def star_maps():
    """Two layers of stars, the farther one fainter; the third is not used."""
    out = []
    for low, high, some in ((3, 8, .8), (8, 14, .3)):
        cells = [0]
        for _ in range(12):
            a = np.zeros((28, 24), np.uint8)
            for _ in range(rng.integers(1, 4)):
                a[rng.integers(0, 28), rng.integers(0, 24)] = rng.choice([GRAY, ICE, VIOLET, ICE]) * 16 + rng.integers(low, high)
            cells.append(SHOW.cell(a))
        m = np.array(cells)[rng.integers(1, 13, (160, 16))]
        out.append(np.where(rng.random(m.shape) < some, m, 0))
    return out + [np.zeros((160, 16), int)]


# -------------------------------------------------------------- the motion ---
def pick(first, which, w, h, log, mode=0, turns=False):
    """An animation of some of the pictures that are in the store already."""
    s = SHOW
    s.anims.append(struct.pack("<HBBBBH", 2 * len(s.frames), (w // 16 - 1) | (h // 16 - 1) << 2 | (first >> 11) << 4,
                               len(which) - 1, log, turns << 1, 0))
    s.modes.append((mode, 0x10))
    s.frames += [(first + k * (w * h // 256)) & 0x7FF | 0x8000 for k in which]
    return len(s.anims) - 1


def again(anim, log=None, mode=None, turns=None):
    """The same animation at another speed, in another mode, or as its path heads."""
    s = SHOW
    a = bytearray(s.anims[anim])
    if log is not None:
        a[4] = log
    if turns is not None:
        a[5] = turns << 1
    s.anims.append(bytes(a))
    s.modes.append((s.modes[anim][0] if mode is None else mode, s.modes[anim][1]))
    return len(s.anims) - 1


def heads(pts, n):
    """Which of n angles, clockwise from up, each point of a path is gone through at."""
    out = []
    for k in range(len(pts)):
        (x0, y0), (x1, y1) = pts[max(0, k - 1)], pts[min(len(pts) - 1, k + 1)]
        out.append(int(round(math.atan2(x1 - x0, y0 - y1) / TAU * n)) % n)
    return out


def angles():
    """The same ship in 8, 16, 32 and 64 angles, side by side, at one speed and at two."""
    s = SHOW
    ship, large = sf.fighter(), Model(64, 64)
    large.parts = [([(x * 4 / 3, y * 4 / 3) for x, y in pts], high * 4 / 3, hue, tone, bevel * 4 / 3, lit)
                   for pts, high, hue, tone, bevel, lit in ship.parts]
    first = s.tiles([large.draw(turn=k * TAU / 64) for k in range(64)])
    for k, n in enumerate((8, 16, 32, 64)):
        x = 110 + 140 * k
        a = pick(first, range(0, 64, 64 // n), 64, 64, 5 - k)
        s.add(ANGLES, 288, a, x, 165)
        s.add(ANGLES + 288, 288, again(a, log=4 - k), x, 165)
        s.add(ANGLES, 576, s.anim([label("%d angles" % n)], 0), x, 226)
    first = s.tiles([ship.draw(turn=k * TAU / 64) for k in range(64)])
    return pick(first, range(64), 48, 48, 0, turns=True)


def flight(ship):
    s = SHOW
    r = sf.raider()
    raider = s.anim([r.draw(turn=k * TAU / 64 + math.pi) for k in range(64)], 0, 3, shadow=True, turns=True)
    puff = s.anim([glow(16, 16, ICE, 1.0)], 0, 2)
    long_ = CLOCK - FLIGHT
    for side, hue, lag in ((1, RED, 0), (-1, GREEN, 0)):
        pts = []
        for j in range(long_ // 4 + 2):
            t = j * 4
            u = t / long_ * TAU
            away = max(0, 1 - t / 90) ** 2 + max(0, (t - long_ + 170) / 90) ** 2
            pts.append((320 + side * (235 * math.sin(u * 2 + .5) - 480 * away),
                        182 + side * 120 * math.sin(u * 3 + 1.1)))
        p = s.path(pts, 2, heads(pts, 64))
        s.add(FLIGHT, long_, ship, path=p, front=1)
        for k in range(5):
            wait = 26 + 17 * k
            s.add(FLIGHT + wait, long_ - wait, raider, path=p, hue=hue << 4, front=2)
        for t in range(24, long_ - 40, 6):  # what it leaves behind
            x, y = s.at(p, t - 7)
            if -20 < x < 660:
                s.add(FLIGHT + t, 34, puff, x, y, front=2)


def clockwork():
    """A wheel has 24 teeth and 8 spokes, so an eighth of a turn is all there is to
    draw; a pinion has 12 and 4, and goes twice as fast the other way."""
    s = SHOW
    big = [cog(128, 24, 55, 8, ORANGE, STEEL, k * TAU / 128) for k in range(16)]
    parts = []
    for y in (0, 64):
        for x in (0, 64):
            parts.append(s.anim([b[y:y + 64, x:x + 64] for b in big], 2, high=True))
    small = s.anim([cog(64, 12, 27.5, 4, STEEL, RED, -k * TAU / 64) for k in range(16)], 2, high=True)
    apart = 82.5
    c, d = apart * math.cos(math.pi / 3), apart * math.sin(math.pi / 3)
    e, f = apart * math.cos(math.pi / 6), apart * math.sin(math.pi / 6)
    at = [("w", 320, 180), ("p", 320 - apart, 180), ("p", 320 + apart, 180), ("w", 320 - 2 * apart, 180),
          ("w", 320 + 2 * apart, 180)]
    for sy in (-1, 1):
        for sx in (-1, 1):
            at.append(("p", 320 + sx * c, 180 + sy * d))
    for sy in (-1, 1):
        for sx in (-1, 1):
            at.append(("w", 320 + sx * (c + e), 180 + sy * (d + f)))
    for k, (kind, x, y) in enumerate(at):
        t = CLOCK + 64 * min(k, 5) if k < 5 else CLOCK + 320 if k < 9 else CLOCK + 384
        x, y = int(round(x)), int(round(y))
        if kind == "p":
            s.add(t, ROCKS - t, small, x, y, front=0)
        else:
            for n, a in enumerate(parts):
                s.add(t, ROCKS - t, a, x - 32 + 64 * (n & 1), y - 32 + 64 * (n >> 1), front=1)


def rocks():
    """Sizes in place of angles: a rock of 6 dots that comes to be one of 64."""
    s = SHOW
    way, most = 160, 64 / 6
    near = lambda t: 1 / (1 - t / way * (1 - 1 / most))
    sizes = [int(round(6 * near(t))) for t in range(0, way, 2)]
    pics = []
    for k, n in enumerate(sizes):
        box = 16 if n <= 16 else 32 if n <= 32 else 64
        a = np.zeros((box, box), np.uint8)
        q = (box - n) // 2
        a[q:q + n, q:q + n] = sf.asteroid(k * TAU / 48, n)
        pics.append(a)
    legs, k = [], 0                         # small, larger and large pictures in turn
    for box in (16, 32, 64):
        some = [a for a in pics if a.shape[0] == box]
        first = s.tiles(some, True)
        legs.append((k * 2, len(some) * 2, [one := s.anim(some, 1, once=True, first=first), again(one, mode=3)]))
        k += len(some)
    stars = [s.anim([dot(.4 + .1 * n, 7 + n) for n in range(8)], 4, once=True)]
    paths = []
    for k in range(20):
        a = k * 2.39996 + .3
        x, y = math.cos(a), math.sin(a)
        far = (1.02 + .3 * rng.random()) / max(abs(x) / 352, abs(y) / 212)
        paths.append(s.path([(320 + x * far * near(min(t, way)) / most, 180 + y * far * near(min(t, way)) / most)
                             for t in range(0, way + 8, 4)], 2, [0] * (way // 4 + 2)))
    n = 0
    for t in range(ROCKS, COINS - 8, 6):
        for at, long_, kinds in legs:
            life = min(long_, COINS - t - at)
            if life > 0:
                s.add(t + at, life, kinds[n % 3 == 2], path=paths[n % 20], late=at, hue=(ICE, ORANGE)[n // 3 % 2] << 4,
                      front=0 if at else 1)
        n += 1
    for k, t in enumerate(range(ROCKS, COINS - 8, 6)):
        s.add(t, min(120, COINS - t), stars[0], path=paths[(k * 7 + 3) % 20], late=40, front=2)


def coins():
    s = SHOW
    one = s.anim([coin(k * math.pi / 32) for k in range(32)], 0, shadow=True, turns=True, high=True)
    n, round_ = 22, 440
    pts = []
    for j in range((round_ + TICKS - COINS) // 2 + 2):
        u = j * 2 / round_ * TAU
        pts.append((320 + 255 * math.sin(u), 178 + 118 * math.sin(2 * u)))
    p = s.path(pts, 1, [j % 32 for j in range(len(pts))])
    for k in range(n):                      # they come in one after another
        t = COINS + 5 * k
        s.add(t, TICKS - t, one, path=p, late=round_ * k // n + 5 * k, front=1)


# ---------------------------------------------------------------- the music ---
CHORDS = {"C": (60, 64, 67), "G": (59, 62, 67), "Am": (57, 60, 64), "F": (57, 60, 65), "Dm": (57, 62, 65), "E": (56, 59, 64)}
ROOTS = {"C": 36, "G": 31, "Am": 33, "F": 29, "Dm": 38, "E": 28}
SONG = ("C C Am Am F G " "Am F C G Am F G " "C Am F G C Am G " "Dm Am Dm Am F G " "C G Am F G C").split()
# (sixteenth, long, note), a bar at a time
TUNE = {
    4: [(0, 4, 69), (4, 4, 72), (8, 8, 77)], 5: [(0, 4, 79), (4, 4, 77), (8, 8, 74)],
    6: [(0, 6, 76), (6, 2, 74), (8, 4, 72), (12, 4, 76)], 7: [(0, 6, 77), (6, 2, 76), (8, 8, 72)],
    8: [(0, 6, 79), (6, 2, 76), (8, 4, 72), (12, 4, 76)], 9: [(0, 12, 74), (12, 4, 79)],
    10: [(0, 6, 81), (6, 2, 79), (8, 4, 76), (12, 4, 72)], 11: [(0, 4, 77), (4, 4, 81), (8, 8, 84)],
    12: [(0, 6, 83), (6, 2, 81), (8, 8, 79)],
    15: [(0, 2, 77), (4, 2, 81), (8, 2, 77), (12, 2, 72)], 16: [(0, 2, 74), (4, 2, 79), (8, 2, 83), (12, 2, 79)],
    17: [(0, 2, 84), (4, 2, 79), (8, 2, 76), (12, 2, 79)], 18: [(0, 2, 81), (4, 2, 76), (8, 2, 72), (12, 2, 76)],
    19: [(0, 2, 79), (4, 2, 83), (8, 8, 86)],
    20: [(0, 16, 77)], 21: [(0, 16, 76)], 22: [(0, 8, 77), (8, 8, 81)], 23: [(0, 16, 84)],
    24: [(0, 4, 81), (4, 4, 77), (8, 4, 84), (12, 4, 81)], 25: [(0, 16, 83)],
    26: [(0, 6, 84), (6, 2, 83), (8, 4, 79), (12, 4, 76)], 27: [(0, 6, 83), (6, 2, 79), (8, 8, 74)],
    28: [(0, 6, 81), (6, 2, 79), (8, 4, 76), (12, 4, 72)], 29: [(0, 4, 77), (4, 4, 76), (8, 4, 74), (12, 4, 72)],
    30: [(0, 8, 74), (8, 4, 79), (12, 4, 83)], 31: [(0, 13, 84)],
}


def music():
    d = Doc(TICKS)
    PAD, BASS, ARP, ECHO, LEAD, LECHO = range(2, 8), (8, 9), 10, 11, (12, 13), 14
    KICK, SNARE, HAT = (15, 16), (17, 18), 19
    for some, page in ((PAD, sf.W_SAW + 2), (BASS, sf.W_SAW + 3), (LEAD, sf.W_PULSE + 1)):
        for k, o in enumerate(some):
            d.start(o, page, 0, k & 1)
    d.start(ARP, sf.W_BELL, 0, 0)
    d.start(ECHO, sf.W_BELL, 0, 1)
    d.start(LECHO, sf.W_PULSE, 0, 1)
    for k in (0, 1):
        d.start(KICK[k], sf.S_KICK, 0x24, k)
        d.start(SNARE[k], sf.S_SNARE, 0x24, k)
    d.start(HAT, sf.S_HAT, 0x1B, 0)
    for o in (*PAD, *BASS, ARP, ECHO, *LEAD, LECHO):
        d.free(o)
    for b, name in enumerate(SONG):
        t0, c = b * BAR, CHORDS[name]
        clock, float_, end = 13 <= b < 20, 20 <= b < 24, b == 31
        for k, o in enumerate(PAD):
            d.tune(t0, o, NOTE(c[k // 2]) * (1.003 if k & 1 else .997))
            for t in range(0, BAR, 6):
                v = (84 if float_ else 34 if clock else 52) * min(1, (t + 12) / 24) * min(1, (BAR - t + 6) / 18)
                d.vol(t0 + t, o, v * ((1 - t / BAR) if end else 1))
        root = ROOTS[name] + (12 if ROOTS[name] < 31 else 0)
        for q, ln, up in ([(0, 12, 0)] if end or b < 2 or float_ else [(0, 3, 0), (3, 3, 0), (6, 2, 12), (8, 3, 0), (11, 3, 7), (14, 2, 12)]):
            for k, o in enumerate(BASS):
                d.tune(t0 + q * S16, o, NOTE(root + up) * (1.002 if k else .998))
                for t in range(0, ln * S16, 3):
                    d.vol(t0 + q * S16 + t, o, 195 * math.exp(-t / (50 if ln > 4 else 14)) * min(1, (ln * S16 - t) / 5))
                d.vol(t0 + (q + ln) * S16 - 1, o, 0)
        notes = [c[0] + 12, c[1] + 12, c[2] + 12, c[0] + 24]
        for q in range(0, 16, 1 if not float_ else 2):          # the music box
            if end and q:
                continue
            for o, late, g in ((ARP, 0, 1), (ECHO, 18, .45)):
                d.tune(t0 + q * S16 + late, o, NOTE(notes[(0, 2, 1, 3, 2, 1, 3, 2)[q % 8]]))
                for t in range(0, 12 if float_ else 6, 2):
                    d.vol(t0 + q * S16 + late + t, o, (150 if clock or b < 6 else 90) * g * math.exp(-t / 9))
        for q, ln, n in TUNE.get(b, ()):
            dur = ln * S16 - 1
            for i, (o, late, g) in enumerate(((LEAD[0], 0, 1), (LEAD[1], 0, 1), (LECHO, 36, .35))):
                for t in range(0, dur, 3):
                    at = t0 + q * S16 + late + t
                    if at >= TICKS - 4:
                        break
                    d.tune(at, o, NOTE(n) * (1.003 if i == 1 else .997) * (1 + .005 * math.sin(at / 60 * TAU * 5.4) * min(1, max(0, t - 14) / 20)))
                    d.vol(at, o, 125 * g * min(1, (t + 3) / 6) * (.6 + .4 * math.exp(-t / 24)) * min(1, (dur - t) / 6))
                d.vol(min(TICKS - 2, t0 + q * S16 + late + dur), o, 0)
        if end:
            beat, back, hats = "x", "", ""
        elif float_:
            beat, back, hats = "x.........x.....", "", "x...x...x...x..."
        elif clock:                          # it ticks
            beat, back, hats = "x.......x.......", "....x.......x...", "x.x.x.x.x.x.x.x."
        elif b < 2:
            beat, back, hats = "", "", "x.x.x.x.x.x.x.x." if b else ""
        else:
            beat, back, hats = "x..x....x.x.....", "....x.......x..." if b not in (5, 12, 25) else "....x.....x.xxxx", "x.xxx.xxx.xxx.xx"
        for q in range(16):
            t = t0 + q * S16
            if beat[q:q + 1] == "x":
                for o in KICK:
                    d.hit(t, o, 235)
            if back[q:q + 1] == "x":
                for o in SNARE:
                    d.hit(t, o, 175 if q % 4 == 0 else 130, 520 + 20 * (o & 1))
            if hats[q:q + 1] == "x":
                d.hit(t, HAT, (150 if q % 8 == 0 else 110) if clock else 100 if q % 4 == 2 else 60, 700 if clock and q % 4 == 0 else 512)
    return d.stream()


def story():
    s = SHOW
    s.maps = star_maps()
    flight(angles())
    clockwork()
    rocks()
    coins()
    s.move(0, CELLREG, 1)
    s.move(0, LAYERS, 0b1110)               # B, A and the sprites
    for n, layer in enumerate((LB, LA)):
        s.move(0, ACROSS + layer, 64)
        s.move(0, DOWN + layer, 1600, -(.25 + .25 * n))
    s.move(ROCKS, LAYERS, 0b1010)           # one that goes down has no place there
    s.move(ROCKS, DOWN + LB, 700)
    s.move(COINS, LAYERS, 0b1110)
    s.move(COINS, DOWN + LB, 900, -.25)
    for t in (ANGLES, FLIGHT, CLOCK, ROCKS, COINS):
        for k in range(8):
            s.move(t + 3 * k, FADE, k)
    for t in (FLIGHT, CLOCK, ROCKS, COINS, TICKS):
        for k in range(8):
            s.move(t - 24 + 3 * k, FADE, 7 - k)
    for t, line in ((0, "one ship, drawn at more and more angles"), (288, "and twice as fast"),
                    (FLIGHT, "64 angles: every ship points where it goes"),
                    (FLIGHT + 336, "the light stays where it is, however they turn"),
                    (CLOCK, "an eighth of a turn is drawn, and it goes round for ever"),
                    (CLOCK + 384, "7 wheels and 6 pinions, from 32 pictures"),
                    (ROCKS, "sizes in place of angles: 80 of one rock"),
                    (COINS, "32 pictures of a coin make half a turn"),
                    (COINS + 288, "nothing here is turned by the card: all of it was drawn")):
        s.say(t, line)


def main():
    args, wav, prev = sys.argv[1:], None, None
    while args and args[0] in ("-w", "-p"):
        if args[0] == "-w":
            wav = args[1]
        else:
            prev = pathlib.Path(args[1])
        args = args[2:]
    story()
    ram, song = sf.instruments(), music()
    dst = pathlib.Path(args[0]) if args else ROOT / "src/userland/cardplay/pinwheel.dat"
    dst.write_bytes(SHOW.build(ram, song))
    if prev:
        SHOW.previews(prev)
    if wav:
        cardplay.write_wav(wav, ram, song, TICKS)


if __name__ == "__main__":
    main()
