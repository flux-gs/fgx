#!/usr/bin/env python3
# SPDX-License-Identifier: BSD-2-Clause
# SPDX-FileCopyrightText: Copyright (c) 2026 flux and the FGX contributors
"""mktumble -- tumble(1)'s four scenes, their pictures and its sounds, one file.

    tools/mktumble.py [-w music.wav] [-p previews] [out]

A scene is the requests that make its world (a2fpga/mcu/PROTOCOL.md, "A world of
things"), a picture for each body, what the keys do, and what a hand does that is
not there.  src/userland/tumble/tumble.c describes the file.
"""
import ctypes
import math
import pathlib
import struct
import sys

import numpy as np
from PIL import Image, ImageDraw

import cardplay
import mkstarfall as sf
from cardplay import align, Model, chunk, noise, shade

ROOT = pathlib.Path(__file__).resolve().parent.parent
TAU = 2 * math.pi
(SKY, STEEL, WOOD, RUST, GRAY, YELLOW, RED, BLUE, GREEN, SKIN, DIRT, GRASS, CONCRETE, ORANGE, PURPLE, INK) = range(16)
PAL = cardplay.palette({
    SKY: [(24, 30, 62), (110, 140, 190), (250, 226, 190)], STEEL: [(8, 12, 22), (86, 104, 128), (224, 236, 248)],
    WOOD: [(26, 12, 4), (160, 104, 50), (250, 212, 150)], RUST: [(28, 8, 2), (170, 76, 30), (255, 190, 130)],
    GRAY: [(6, 6, 8), (116, 116, 122), (250, 250, 250)], YELLOW: [(40, 22, 0), (236, 176, 20), (255, 246, 180)],
    RED: [(34, 2, 4), (200, 40, 36), (255, 190, 170)], BLUE: [(4, 8, 36), (40, 90, 200), (190, 220, 255)],
    GREEN: [(4, 20, 6), (50, 150, 60), (200, 250, 180)], SKIN: [(50, 22, 12), (214, 150, 110), (255, 230, 200)],
    DIRT: [(18, 10, 6), (106, 74, 48), (204, 168, 122)], GRASS: [(10, 20, 4), (84, 130, 44), (206, 230, 130)],
    CONCRETE: [(18, 18, 22), (104, 106, 112), (210, 212, 214)], ORANGE: [(40, 12, 0), (238, 116, 16), (255, 220, 160)],
    PURPLE: [(18, 4, 30), (120, 60, 170), (226, 196, 255)], INK: [(0, 0, 0), (24, 26, 34), (70, 76, 92)],
})
BOX, BALL, POLY, LINE = 1, 2, 3, 4
PIVOT, PIN, ROPE, SPRING, GROOVE, MOTOR, LIMIT, STIFF = range(16, 24)
SPEED, PUSH, TURN, CUT, PLACE, SPIN = 1, 2, 3, 4, 5, 6
w = lambda *v: struct.pack("<%dh" % len(v), *(int(round(x)) for x in v))
WOODEN, IRON, SOFT, STONE = range(4)


# ---------------------------------------------------------------- pictures ---
class Art:
    def __init__(self):
        self.tiles, self.anims, self.frames = [np.zeros((16, 16), np.uint8)], [], []

    def add(self, pictures, angles, hue=None):
        """Pictures at `angles' to a turn; fewer than that when it looks the same sooner."""
        h, wide = pictures[0].shape
        first = len(self.frames)
        n = h * wide // 256 * len(pictures)
        if len(self.tiles) < 2048 < len(self.tiles) + n:
            self.tiles += [np.zeros((16, 16), np.uint8)] * (2048 - len(self.tiles))
        for a in pictures:
            self.frames.append(len(self.tiles))
            self.tiles += [a[y:y + 16, x:x + 16] for y in range(0, h, 16) for x in range(0, wide, 16)]
        assert len(self.tiles) <= 4096
        self.anims.append((first, len(pictures) - 1, {256: 0, 128: 1, 64: 2, 32: 3, 16: 4, 1: 8}[angles], wide, h,
                           0 if hue is None else hue << 4 | 3))
        return len(self.anims) - 1

    def like(self, n, hue):
        self.anims.append(self.anims[n][:5] + (hue << 4 | 3,))
        return len(self.anims) - 1

    def turned(self, model, count, angles=64):
        return self.add([model.draw(turn=k * TAU / angles) for k in range(count)], angles)


ART = Art()


def rect(x0, y0, x1, y1):
    return [(x0, y0), (x1, y0), (x1, y1), (x0, y1)]


def pictures():
    A = {}
    m = Model(32, 32)
    m.poly(rect(-11, -11, 11, 11), 6, WOOD, 7, 1.2)
    for x0, y0, x1, y1 in ((-11, -11, 11, -7.5), (-11, 7.5, 11, 11), (-11, -11, -7.5, 11), (7.5, -11, 11, 11)):
        m.poly(rect(x0, y0, x1, y1), 9, WOOD, 11, .8)
    m.poly([(-8, -6), (-6, -8), (8, 6), (6, 8)], 8, WOOD, 10, .8)
    A["crate"] = ART.turned(m, 32)
    m = Model(32, 32)
    m.poly(rect(-11, -11, 11, 11), 7, STEEL, 9, 1.6)
    m.poly(rect(-7, -7, 7, 7), 5, STEEL, 6, 1)
    for x in (-8.6, 8.6):
        for y in (-8.6, 8.6):
            m.oval(x, y, 1.5, 1.5, 10, STEEL, 13)
    A["steel"] = ART.turned(m, 16)
    m = Model(32, 32)
    m.oval(0, 0, 11, 11, 7, RUST, 9, 1.4).oval(0, 0, 8.4, 8.4, 5, RUST, 6, 1).oval(4.4, -3, 2, 2, 8, GRAY, 9)
    m.poly(rect(-7, 1.6, 7, 4), 7, YELLOW, 10, .6)
    A["barrel"] = ART.turned(m, 64)
    m = Model(48, 48)
    m.oval(0, 0, 21.5, 21.5, 26, STEEL, 7).oval(0, 0, 4, 4, 30, STEEL, 9)
    A["ball"] = ART.add([m.draw()], 1)
    m = Model(16, 16)
    m.oval(0, 0, 5, 5, 6, GRAY, 10, 1.4).oval(0, 0, 2, 2, 3, INK, 4)
    A["link"] = ART.add([m.draw()], 1)
    m = Model(48, 32)
    m.poly(rect(-20, -8, 20, 6), 8, YELLOW, 10, 1.6).poly(rect(-15, -5, -2, 3), 9, BLUE, 11, .8).poly(rect(3, -4, 16, 2), 9, INK, 8, .8)
    A["trolley"] = ART.add([m.draw()], 1)
    m = Model(64, 64)
    m.poly([(-28, 1), (28, 1), (28, 11), (-28, 11)], 6, RED, 9, 1.6)
    m.poly([(7, -14), (19, -14), (28, 0), (28, 6), (7, 6)], 8, RED, 11, 1.6)
    m.poly([(11, -11), (18, -11), (24, -1), (11, -1)], 9, BLUE, 12, .8)
    m.poly(rect(-28, -5, -25, 4), 8, STEEL, 10, .8).poly(rect(2, -5, 5, 4), 8, STEEL, 10, .8)
    m.oval(27, 5, 1.8, 1.8, 10, YELLOW, 14, glow=True).poly(rect(-28, 8, 28, 11), 7, INK, 9, .8)
    A["truck"] = ART.turned(m, 64)
    m = Model(32, 32)
    m.oval(0, 0, 10, 10, 6, INK, 9, 1.6).oval(0, 0, 6, 6, 8, STEEL, 10, 1.2)
    for k in range(4):
        m.oval(3.7 * math.cos(k * TAU / 4), 3.7 * math.sin(k * TAU / 4), 1.3, 1.3, 9, INK, 5)
    A["wheel"] = ART.turned(m, 16)
    m = Model(32, 32)
    m.poly(rect(-13, -3.4, 13, 3.4), 6, WOOD, 10, 1.2).oval(-10, 0, 1.4, 1.4, 8, INK, 8).oval(10, 0, 1.4, 1.4, 8, INK, 8)
    A["plank"] = ART.turned(m, 32)
    m = Model(32, 32)
    m.poly([(-6, -9), (6, -9), (7, -4), (5.5, 10), (-5.5, 10), (-7, -4)], 9, BLUE, 10, 2.4).poly(rect(-5.5, 7, 5.5, 9), 10, INK, 9, .6)
    A["body"] = ART.turned(m, 64)
    m = Model(16, 16)
    m.oval(0, 0, 6.6, 6.6, 10, SKIN, 11).poly([(-6.6, -1), (-5, -6), (0, -7), (5, -6), (6.6, -1), (0, -3)], 12, WOOD, 7, 1).oval(3, 0, 1, 1.2, 14, INK, 2)
    A["head"] = ART.turned(m, 64)
    m = Model(32, 32)
    m.poly([(-2.6, -9), (2.6, -9), (2.4, 9), (-2.4, 9)], 7, SKIN, 10, 1.6).poly([(-3, -9), (3, -9), (2.8, 1), (-2.8, 1)], 8, BLUE, 10, 1.4)
    A["arm"] = ART.turned(m, 64)
    m = Model(32, 32)
    m.poly([(-3.4, -10), (3.4, -10), (2.6, 9), (-2.6, 9)], 7, INK, 12, 1.6).poly(rect(-3, 8, 3, 11), 9, RED, 9, 1)
    A["leg"] = ART.turned(m, 64)
    m = Model(64, 64)
    m.poly(rect(-30, -4, 30, 4), 8, ORANGE, 10, 1.8).poly(rect(-4, -30, 4, 30), 8, ORANGE, 10, 1.8).oval(0, 0, 8, 8, 13, STEEL, 9, 2)
    A["paddle"] = ART.turned(m, 16)
    m = Model(32, 32)
    m.oval(0, 0, 9.5, 9.5, 14, GRAY, 10).poly([(-9, -2.5), (9, -2.5), (9, 2.5), (-9, 2.5)], 15, GRAY, 14, 1)
    A["beach"] = ART.turned(m, 32)
    m = Model(32, 32)
    m.poly(rect(-9, -9, 9, 9), 8, GRAY, 10, 2.6).oval(-4, -4, 1.7, 1.7, 10, INK, 3).oval(4, 4, 1.7, 1.7, 10, INK, 3).oval(0, 0, 1.7, 1.7, 10, INK, 3)
    A["die"] = ART.turned(m, 32)
    m = Model(32, 32)
    m.poly([(0, -11), (10, 7), (-10, 7)], 8, GRAY, 10, 2)
    A["wedge"] = ART.turned(m, 64)
    for what in ("beach", "die", "wedge"):
        A[what] = [ART.like(A[what], h) for h in (RED, YELLOW, GREEN, BLUE, PURPLE, ORANGE)]
    # What the drum's arms are made of, a ball to each piece.
    m = Model(16, 16)
    m.oval(0, 0, 6.6, 6.6, 9, ORANGE, 10)
    A["knob"] = ART.add([m.draw()], 1)
    m = Model(48, 48)
    m.oval(0, 0, 20, 20, 12, STEEL, 9, 2).oval(0, 0, 12, 12, 16, ORANGE, 10, 2).poly(rect(-3, -18, 3, 18), 18, STEEL, 12, 1)
    A["hub"] = ART.turned(m, 32)
    return A


# ------------------------------------------------------------------ scenes ---
class Scene:
    def __init__(self, name, gravity=150, rounds=10, keep=65480, rest=40, parts=2):
        self.name, self.parts = name, parts
        self.new = w(0, gravity) + bytes((rounds,)) + struct.pack("<H", keep) + bytes((rest,))
        self.adds, self.now = [], bytearray((0,))
        self.bodies, self.joints, self.told = 0, 0, []
        self.keys, self.script, self.stops, self.lines = {}, [], [], []
        self.ground, self.rods = [], None

    def item(self, b):
        if len(self.now) + len(b) > 2000:
            self.adds.append(bytes(self.now))
            self.now = bytearray((len(self.adds),))
        self.now += b

    def solid(self, kind, x, y, mass, shape, art=None, stuff=WOODEN, angle=0, group=0, bounce=6, grip=44, flags=0):
        """art: its picture, or None for a body that is not seen."""
        head = bytes((kind, flags | (art is not None), group)) + w(mass * 16) + bytes((bounce, grip)) + w(x * 16, y * 16) + bytes((angle & 255,))
        if kind == POLY:
            head += bytes((len(shape),)) + b"".join(struct.pack("<bb", round(a), round(b)) for a, b in shape)
        else:
            head += b"\0" + w(*(v * 16 for v in shape))
        self.item(head)
        if art is not None:
            self.told.append((art, self.bodies, stuff))
        self.stuff = getattr(self, "stuff", []) + [stuff]
        self.bodies += 1
        return self.bodies - 1

    def box(self, x, y, wide, high, mass, art=None, stuff=WOODEN, **how):
        return self.solid(BOX, x, y, mass, (wide, high), art, stuff, **how)

    def ball(self, x, y, r, mass, art=None, stuff=IRON, **how):
        return self.solid(BALL, x, y, mass, (r,), art, stuff, **how)

    def line(self, x0, y0, x1, y1, thick=4, bounce=8, grip=52, group=0):
        self.item(bytes((LINE, group, bounce, grip, thick)) + w(x0, y0, x1, y1))
        self.ground.append((x0, y0, x1, y1, thick))

    def tie(self, kind, a, b, at=(0, 0), bt=(0, 0), bears=0, x=0, y=0):
        self.item(bytes((kind, 255 if a is None else a, 255 if b is None else b)) + w(bears * 16, *at, *bt, x, y))
        self.joints += 1
        return self.joints - 1

    def key(self, name, *commands):
        self.keys[name] = b"".join(bytes((c, n)) + w(x, y) for c, n, x, y in commands)

    def done(self):
        self.adds.append(bytes(self.now))
        return self


def yard(A):
    s = Scene("THE YARD: a crane, a ball of a ton, and what somebody stacked", rounds=12)
    s.line(-40, 344, 680, 344, 8)
    s.line(-12, -200, -12, 344, 12)
    s.line(652, -200, 652, 344, 12)
    t = s.box(150, 40, 40, 14, 40, A["trolley"], IRON, flags=2)
    last, chain = t, 9
    for k in range(chain):
        n = s.ball(150, 58 + k * 13, 4, 1.6, A["link"], group=1)
        s.tie(PIVOT, last, n, (0, 6 if k == 0 else 6), (0, -7))
        last = n
    ball = s.ball(150, 58 + chain * 13 + 17, 21, 60, A["ball"], group=1, bounce=10)
    s.tie(PIVOT, last, ball, (0, 6), (0, -24 + 1))
    s.tie(ROPE, t, ball, bears=0, x=chain * 13 + 38)
    for row in range(8):
        for col in range(5):
            steel = row in (0, 4) or (row + col) % 5 == 0
            s.box(420 + col * 22.6, 325 - row * 22, 22, 22, 2.4 if steel else 1, A["steel" if steel else "crate"], IRON if steel else WOODEN)
    for k in range(3):
        s.ball(443 + k * 23, 325 - 8 * 22, 11, 1, A["barrel"])
    s.key("left", (SPEED, t, -2.6 * 256, 0))
    s.key("right", (SPEED, t, 2.6 * 256, 0))
    s.key("stop", (SPEED, t, 0, 0))
    s.key("go", (PUSH, ball, 60 * 3.4 * 16, 0))
    s.stops = [(t, 40, 600)]
    s.script = [(40, "left"), (76, "right"), (150, "left"), (182, "right"), (262, "stop"), (330, "left"), (420, "right"), (560, "left"), (640, "stop"), (660, "go"), (700, "right"), (790, "stop")]
    s.lines = [(0, "40 crates and 3 barrels, a chain of 9 links, and a ball that weighs as much as all of them"), (330, "left and right move the crane, down stops it, up kicks the ball")]
    return s.done()


BEARS = 60


def bridge(A):
    s = Scene("THE BRIDGE: springs, ropes, and as much as they bear", rounds=16, parts=3)
    L, Rr, Y = 156, 484, 214
    s.line(-40, 150, 40, 150, 6)
    s.line(40, 150, L - 12, Y + 4, 6)
    s.line(L - 14, Y + 4, L, Y + 4, 6)
    s.line(Rr, Y + 4, Rr + 14, Y + 4, 6)
    s.line(Rr + 14, Y + 4, 600, Y - 26, 6)
    s.line(600, Y - 26, 690, Y - 26, 6)
    s.line(L, Y + 4, L - 16, 344, 6)
    s.line(Rr, Y + 4, Rr + 16, 344, 6)
    s.line(-40, 352, 680, 352, 6)
    s.line(652, -100, 652, 200, 8)
    n = 13
    gap = (Rr - L) / n
    planks = [s.box(L + gap * (k + .5), Y + 2, gap - 1, 6, 1.5, A["plank"], WOODEN, group=0, grip=60) for k in range(n)]
    h = int(round(gap / 2))
    for a, b in zip([None] + planks, planks + [None]):
        s.tie(PIVOT, a, b, (L, Y + 2) if a is None else (h, 0), (Rr, Y + 2) if b is None else (-h, 0), bears=BEARS)
    x, y = 24, 126
    truck = s.solid(POLY, x, y, 9, [(-28, 1), (7, -14), (19, -14), (28, 0), (28, 9), (-28, 9)], A["truck"], IRON, group=2, grip=30)
    wheels = []
    for dx in (-18, 18):
        q = s.ball(x + dx, y + 16, 10, 2, A["wheel"], SOFT, group=2, grip=110)
        s.tie(GROOVE, truck, q, (dx, 6), (0, 0), x=16)
        s.tie(SPRING, truck, q, (dx, -10), (0, 0), x=.42 * 256, y=.55 * 256)
        wheels.append((q, s.tie(MOTOR, truck, q, x=0, y=5)))
    drops = [s.ball(300 + 40 * k, -80 - 60 * k, 21, 34, A["ball"], STONE, flags=0, bounce=4) for k in range(1)]
    hold = s.tie(PIN, None, drops[0], (300, -90), (0, 0))
    for k in range(5):
        s.box(610 + (k % 2) * 23, Y - 26 - 6 - 11 - (k // 2) * 22, 22, 22, .7, A["crate"], WOODEN)
    roll = lambda v, f=6: [(TURN, m, v * 256, f) for _, m in wheels]
    s.key("right", *roll(-9))
    s.key("left", *roll(9))
    s.key("stop", *roll(0, 40))
    s.key("go", (CUT, hold, 0, 0))
    s.script = [(30, "right"), (330, "stop"), (380, "left"), (540, "stop"), (560, "go")]
    s.lines = [(0, "a truck on two springs; 13 planks, each hung on the next"), (520, "each joint bears so much and no more")]
    return s.done()


def doll(s, A, x, y, group, vx=0):
    how = dict(stuff=SOFT, group=group, grip=30, bounce=20)
    t = s.box(x, y, 12, 20, 2, A["body"], **how)
    h = s.ball(x, y - 17, 6.6, .8, A["head"], **how)
    s.tie(PIVOT, t, h, (0, -10), (0, 7))
    s.tie(LIMIT, t, h, x=-24 * 256, y=24 * 256)
    for side in (-1, 1):
        a = s.box(x + 7 * side, y, 5, 18, .5, A["arm"], **how)
        s.tie(PIVOT, t, a, (6 * side, -8), (0, -8))
        g = s.box(x + 4 * side, y + 19, 6, 20, .8, A["leg"], **how)
        s.tie(PIVOT, t, g, (4 * side, 9), (0, -9))
        s.tie(LIMIT, t, g, x=-40 * 256, y=40 * 256)
    return t


GIVES = 250


def fall(A):
    s = Scene("THE FALL: nobody was hurt", gravity=120, rounds=12)
    s.line(-10, -300, -10, 344, 12, bounce=30)
    s.line(650, -300, 650, 344, 12, bounce=30)
    s.line(-40, 346, 680, 346, 8, bounce=GIVES)
    paddles = []
    for k, (x, y, v) in enumerate(((170, 130, 3), (320, 210, -3.4), (470, 130, 3))):
        for a in (0, 64):
            n = s.solid(BOX, x, y, 50, (60, 8), A["paddle"] if a == 0 else None, IRON, angle=a, flags=2, bounce=20, grip=50)
            paddles.append((n, v * 12))
    for x, y in ((95, 210), (245, 250), (395, 250), (545, 210), (320, 100), (60, 110), (580, 110)):
        s.ball(x, y, 6.6, 10, A["knob"], IRON, flags=2, bounce=40)
    dolls = [doll(s, A, 150 + 85 * k, -30 - 46 * (k % 2) - 6 * k, 3 + k) for k in range(5)]
    spin = lambda f: [(SPIN, n, v * f, 0) for n, v in paddles]
    s.key("right", *spin(22))
    s.key("left", *spin(-22))
    s.key("stop", *spin(0))
    s.key("go", *[(SPEED, d, (-1) ** k * 500, -14 * 256) for k, d in enumerate(dolls)])
    s.script = [(1, "right"), (300, "go"), (420, "left"), (640, "go")]
    s.lines = [(0, "five dolls of 6 parts, 40 joints, and a floor that gives back more than it gets"), (300, "up throws them again; left and right turn the paddles")]
    return s.done()


def drum(A):
    s = Scene("THE DRUM: all of it at once", rounds=8, parts=1, rest=0)
    cx, cy, r, n = 320, 178, 158, 28
    for k in range(n):
        a, b = k * TAU / n, (k + 1) * TAU / n
        s.line(round(cx + r * math.cos(a)), round(cy + r * math.sin(a)), round(cx + r * math.cos(b)), round(cy + r * math.sin(b)), 6)
    bars = []
    for a in (0, 64):
        bars.append(s.box(cx, cy, 296, 11, 100, A["hub"] if a == 0 else None, IRON, angle=a, flags=2, grip=60))
    k = 0
    for ring in range(4):
        for i in range(17):
            a = TAU * (i + .5 * (ring & 1)) / 17
            q = 50 + ring * 26
            if min(abs(math.cos(a)), abs(math.sin(a))) * q < 17:
                continue
            x, y = cx + q * math.cos(a), cy + q * math.sin(a)
            hue = (k * 5 + ring) % 6
            if k % 3 == 0:
                s.ball(x, y, 9.5, .8, A["beach"][hue], SOFT, bounce=34)
            elif k % 3 == 1:
                s.box(x, y, 18, 18, 1, A["die"][hue], WOODEN)
            else:
                s.solid(POLY, x, y, .8, [(0, -11), (10, 7), (-10, 7)], A["wedge"][hue], WOODEN)
            k += 1
    s.count = k
    s.key("right", *[(SPIN, b, .55 * 256, 0) for b in bars])
    s.key("left", *[(SPIN, b, -.55 * 256, 0) for b in bars])
    s.key("stop", *[(SPIN, b, 0, 0) for b in bars])
    s.key("go", *[(SPIN, b, 1.5 * 256, 0) for b in bars])
    s.rods = (0, A["knob"], [22 + 13.8 * k for k in range(10)])
    s.script = [(20, "right"), (360, "left"), (600, "go"), (700, "stop")]
    s.told.sort(key=lambda b: b[1])
    s.lines = [(0, "%d things that all touch each other" % k), (360, "left and right turn it, up turns it fast, down stops it")]
    return s.done()


# ------------------------------------------------------------ on this side ---
class World:
    """The card's own code, to see a scene with before the card does."""

    def __init__(self, lib):
        self.f = ctypes.CDLL(lib).phys_request

    def ask(self, op, data):
        out, n = ctypes.create_string_buffer(2048), ctypes.c_size_t(0)
        e = self.f(op, bytes(data), ctypes.c_size_t(len(data)), out, ctypes.c_size_t(2044), ctypes.byref(n))
        assert e == 0, "request %x: status %d" % (op, e)
        return out.raw[:n.value]

    def show(self, s, back, frames, every, columns=4):
        self.ask(0xA0, s.new)
        for a in s.adds:
            self.ask(0xA1, a)
        shots, script, broke, blows = [], list(s.script), 0, 0
        for f in range(frames):
            cmd = b""
            while script and script[0][0] <= f:
                cmd += s.keys[script.pop(0)[1]]
            r = self.ask(0xA2, bytes((f & 255, s.parts)) + cmd)
            n = r[1]
            hits = r[2 + 5 * n]
            blows += sum(struct.unpack_from("<h", r, 3 + 5 * n + 8 * k)[0] > 60 for k in range(hits))
            broke += r[3 + 5 * n + 8 * hits]
            if f % every == 0:
                p = back.copy()
                if s.rods:
                    a = r[2 + 5 * s.rods[0] + 4] * TAU / 256
                    first, mask, log, wide, high, mode = ART.anims[s.rods[1]]
                    for q in range(4):
                        for d in s.rods[2]:
                            X, Y = int(320 + d * math.cos(a + q * TAU / 4)) - 8, int(178 + d * math.sin(a + q * TAU / 4)) - 8
                            c = ART.tiles[ART.frames[first]]
                            b = p[Y:Y + 16, X:X + 16]
                            b[:] = np.where(c, c, b)
                for k in reversed(range(n)):
                    x, y, a = struct.unpack_from("<hhB", r, 2 + 5 * k)
                    first, mask, log, wide, high, mode = ART.anims[s.told[k][0]]
                    t = ART.frames[first + ((a + (1 << log >> 1) >> log) & mask if log < 8 else 0)]
                    X, Y = (x >> 4) - wide // 2, (y >> 4) - high // 2
                    for j in range(wide * high // 256):
                        tx, ty = X + j % (wide // 16) * 16, Y + j // (wide // 16) * 16
                        for v in range(max(0, -ty), min(16, 360 - ty)):
                            row = ART.tiles[t + j][v]
                            for u in np.nonzero(row)[0]:
                                if 0 <= tx + u < 640:
                                    p[ty + v, tx + u] = row[u] if not mode else mode & 0xF0 | row[u] & 15
                shots.append(p)
        rows = -(-len(shots) // columns)
        sheet = np.zeros((rows * 360, columns * 640), np.uint8)
        for k, p in enumerate(shots):
            sheet[k // columns * 360:k // columns * 360 + 360, k % columns * 640:k % columns * 640 + 640] = p
        print("%-60s %d bodies, %d told, %d joints; %d broke, %d blows; answers of %d" % (s.name[:60], s.bodies, len(s.told), s.joints, broke, blows, len(r)))
        return sheet


# --------------------------------------------------------------- backdrops ---
def sky(top, low, y0=0, y1=344, hue=SKY):
    """Lighter toward the ground."""
    y, x = np.mgrid[0:360, 0:640]
    lev = top + (low - top) * np.clip((y - y0) / (y1 - y0), 0, 1) ** 1.3
    return lev, np.full(lev.shape, hue)


def fill(lev, hue, points, tone, h, seed=1, rough=2.0, edge=4):
    """A solid with this outline: rough, and lighter along its upper edge."""
    im = Image.new("L", (640 * 2, 360 * 2))
    ImageDraw.Draw(im).polygon([(x * 2, y * 2) for x, y in points], fill=255)
    m = np.asarray(im.resize((640, 360), Image.BOX)) > 127
    n = noise(360, 640, 20, seed, 32) * .5 + noise(360, 640, 8, seed + 1) * .3 + noise(360, 640, 4, seed + 2) * .2
    above = np.zeros_like(m)
    above[edge:] = m[:-edge]
    lit = m & ~above
    l = tone + rough * 2 * (n - .5) + 4 * lit
    return np.where(m, l, lev), np.where(m, h, hue)


def painted(s):
    """What does not move, for each scene."""
    lev, hue = sky(3, 11)
    F = lambda *a, **k: fill(lev, hue, *a, **k)
    r = np.random.default_rng(len(s.name))
    if s.name.startswith("THE YARD"):
        for depth, tone in ((0, 6.5), (1, 4)):          # a city, twice
            x = -10
            while x < 650:
                wide, high = int(r.integers(26, 60)), int(r.integers(40, 130 - 30 * depth))
                lev, hue = F([(x, 340), (x, 330 - high), (x + wide, 330 - high), (x + wide, 340)], tone, SKY, rough=.3, edge=1)
                for wy in range(330 - high + 7, 326, 9):
                    for wx in range(x + 4, x + wide - 4, 7):
                        if r.random() < .3 and 0 <= wx < 636:
                            lev[wy:wy + 3, wx:wx + 3], hue[wy:wy + 3, wx:wx + 3] = 12, YELLOW
                x += wide + int(r.integers(0, 8))
        lev, hue = F([(0, 24), (640, 24), (640, 33), (0, 33)], 8, YELLOW, rough=.6, edge=2)      # the rail
        for x in range(-20, 640, 26):
            lev, hue = F([(x, 24), (x + 3, 24), (x + 16, 6), (x + 13, 6)], 7, YELLOW, rough=.3, edge=1)
            lev, hue = F([(x + 13, 6), (x + 16, 6), (x + 29, 24), (x + 26, 24)], 6, YELLOW, rough=.3, edge=1)
        lev, hue = F([(0, 4), (640, 4), (640, 8), (0, 8)], 8, YELLOW, rough=.3, edge=1)
        lev, hue = F([(0, 336), (640, 336), (640, 360), (0, 360)], 6, DIRT, seed=5)
    elif s.name.startswith("THE BRIDGE"):
        for y, tone, seed in ((190, 8, 3), (230, 6, 9)):
            n = noise(360, 640, 40, seed, 80)[0]
            pts = [(x, y - 90 * n[min(639, x)] - 20 * noise(360, 640, 20, seed + 4, 20)[0][min(639, x)]) for x in range(0, 641, 4)]
            lev, hue = F(pts + [(640, 360), (0, 360)], tone, SKY, rough=1, edge=2)
        L, R_, Y = 156, 484, 214
        for pts in ([(-1, 144), (40, 144), (L - 12, Y - 2), (L, Y - 2), (L + 5, Y + 8), (L - 11, 360), (-1, 360)],
                    [(641, Y - 32), (600, Y - 32), (R_ + 14, Y - 2), (R_, Y - 2), (R_ - 5, Y + 8), (R_ + 11, 360), (641, 360)]):
            lev, hue = F(pts, 6, DIRT, seed=5, rough=3)
            im = np.zeros((360, 640), bool)
            im[:-1] = (hue[1:] == DIRT) & (hue[:-1] != DIRT)
            for d in range(5):
                b = np.roll(im, d, 0) & (hue == DIRT)
                lev, hue = np.where(b, 11 - d * 1.4, lev), np.where(b, GRASS, hue)
        lev, hue = F([(100, 346), (540, 346), (540, 360), (100, 360)], 5, CONCRETE, seed=8)
        for x in (L - 6, R_ + 6):                       # posts
            lev, hue = F([(x - 4, Y - 40), (x + 4, Y - 40), (x + 4, Y), (x - 4, Y)], 9, WOOD, edge=2)
    elif s.name.startswith("THE FALL"):
        y, x = np.mgrid[0:360, 0:640]
        dots = np.hypot((x + 20 * (y // 40 % 2)) % 40 - 20, y % 40 - 20) < 6
        lev, hue = 3.4 + 2 * (y / 360) + 1.5 * dots, np.full((360, 640), PURPLE)
        for a, b in ((0, 3), (637, 640)):
            lev[:, a:b], hue[:, a:b] = 9, ORANGE
        lev, hue = F([(0, 338), (640, 338), (640, 346), (0, 346)], 9, BLUE, edge=2)
        for k in range(0, 640, 16):                     # its springs
            lev, hue = F([(k + 2, 346), (k + 6, 346), (k + 12, 360), (k + 8, 360)], 9, STEEL, rough=.4, edge=1)
    else:
        lev, hue = sky(2.5, 4.5, hue=INK)
        y, x = np.mgrid[0:360, 0:640]
        d, a = np.hypot(x - 320, y - 178), np.arctan2(y - 178, x - 320)
        ring = (d > 152) & (d < 172)
        lev = np.where(d <= 152, 4.6 - 2 * (y - 178) / 180, lev)
        hue = np.where(d <= 152, BLUE, hue)
        lev = np.where(ring, 8 + 5 * np.cos((d - 158) / 6) * .7 - 3 * np.sin(a + .8), lev)
        hue = np.where(ring, STEEL, hue)
        bolt = ring & (np.abs(((a * 28 / TAU) % 1) - .5) < .1) & (np.abs(d - 163) < 3)
        lev = np.where(bolt, 13, lev)
        for x0 in (190, 430):
            lev, hue = F([(x0, 318), (x0 + 20, 318), (x0 + 44 if x0 > 320 else x0 + 4, 360), (x0 + 16 if x0 > 320 else x0 - 24, 360)], 7, STEEL, edge=2)
    a = shade(lev, hue, np.ones((360, 640), bool), .8)
    return a


# ---------------------------------------------------------------- the sound ---
S_WOOD, S_IRON, S_SOFT, S_STONE = 0x90, 0xA0, 0xB0, 0xB8     # pages; sizes in tumble.c
BAR = 96
CH = {"Am": (57, 60, 64), "F": (53, 57, 60), "C": (55, 60, 64), "G": (55, 59, 62), "Dm": (57, 62, 65), "E": (56, 59, 64)}
RT = {"Am": 33, "F": 29, "C": 36, "G": 31, "Dm": 38, "E": 28}
SONG = "Am Am F G Am Am Dm E C G F Am Dm Am E E".split()
RIFF = {8: [(0, 2, 76), (3, 2, 74), (6, 4, 72), (12, 2, 67)], 9: [(0, 2, 74), (3, 2, 71), (6, 6, 67)], 10: [(0, 2, 69), (3, 2, 72), (6, 4, 77), (12, 2, 76)],
        11: [(0, 6, 72), (8, 6, 69)], 12: [(0, 2, 74), (3, 2, 77), (6, 4, 81), (12, 2, 77)], 13: [(0, 6, 76), (8, 6, 72)], 14: [(0, 8, 71), (8, 8, 74)], 15: [(0, 14, 76)]}


def sounds():
    r = np.random.default_rng(3)
    ram = sf.instruments()
    s = cardplay.Sound()
    s.ram = ram
    t = np.arange(4096) / cardplay.RATE
    tone = lambda f, d: np.sin(TAU * f * t) * np.exp(-t * d)
    nz = r.normal(0, 1, 4096)
    s.sample(S_WOOD, np.tanh(1.4 * (tone(330, 60) + .6 * tone(870, 90) + .3 * nz * np.exp(-t * 200))), 4096)
    s.sample(S_IRON, .55 * (tone(410, 14) + .7 * tone(1130, 18) + .6 * tone(2270, 22) + .4 * tone(3310, 30)) + .3 * nz * np.exp(-t * 300), 4096)
    low = np.convolve(nz, np.hanning(41) / 20, "same")
    s.sample(S_SOFT, np.tanh((tone(120, 50) + .8 * low * np.exp(-t * 60))[:2048]), 2048)
    s.sample(S_STONE, np.tanh(1.6 * (tone(62, 16) + .9 * low * np.exp(-t * 26)))[:2048], 2048)
    return s.ram


def music():
    ticks = BAR * len(SONG)
    d = cardplay.Doc(ticks)
    BASS, KEYS, LEAD, HAT, KICK = (2, 3), range(4, 10), (10, 11), 12, (13, 14)
    for some, page in ((BASS, sf.W_SAW + 2), (KEYS, sf.W_SOFT), (LEAD, sf.W_PULSE)):
        for k, o in enumerate(some):
            d.start(o, page, 0, k & 1)
            d.free(o)
    d.start(HAT, sf.S_HAT, 0x1B, 1)
    for k, o in enumerate(KICK):
        d.start(o, sf.S_KICK, 0x24, k)
    note = cardplay.NOTE
    for b, name in enumerate(SONG):
        t0, root = b * BAR, RT[name] + (12 if RT[name] < 31 else 0)
        for q, up in ((0, 0), (3, 0), (4, 12), (6, 7), (8, 0), (11, 0), (12, 10), (14, 12)):    # it walks
            for k, o in enumerate(BASS):
                d.tune(t0 + q * 6, o, note(root + up) * (1.002 if k else .998))
                for t in range(0, 12, 2):
                    d.vol(t0 + q * 6 + t, o, 130 * math.exp(-t / 7))
        for q in (2, 6, 10, 14):
            for k, o in enumerate(KEYS):
                d.tune(t0 + q * 6, o, note(CH[name][k // 2] + 12 * (k & 1)))
                for t in range(0, 12, 2):
                    d.vol(t0 + q * 6 + t, o, 62 * math.exp(-t / 5))
        for q in range(16):
            if q % 2 == 0:
                d.hit(t0 + q * 6, HAT, 64 if q % 4 else 36)
            if q in (0, 8, 11):
                for o in KICK:
                    d.hit(t0 + q * 6, o, 110)
        for q, ln, n in RIFF.get(b, ()):
            for k, o in enumerate(LEAD):
                d.tune(t0 + q * 6, o, note(n) * (1.003 if k else .997))
                for t in range(0, ln * 6, 3):
                    d.vol(t0 + q * 6 + t, o, 74 * min(1, (t + 3) / 6) * min(1, (ln * 6 - t) / 9))
                d.vol(min(ticks - 1, t0 + (q + ln) * 6), o, 0)
    return d.stream(), ticks


# ----------------------------------------------------------------- the file ---
KEYS = ("left", "right", "stop", "go")


def packed(s):
    """A scene for tumble.c: its numbers, and then what they count."""
    rods = s.rods or (-1, 0, [])
    stop = s.stops[0] if s.stops else (-1, 0, 0)
    told = [b for _, b, _ in s.told]
    keys = [s.keys[k] for k in KEYS]
    out = struct.pack("<16h", s.parts, len(s.told), s.bodies, s.joints, len(s.script), len(s.lines), told.index(stop[0]) if stop[0] >= 0 else -1, stop[1], stop[2],
                      rods[0], len(rods[2]), rods[1], *(len(k) for k in keys))
    out += struct.pack("<h", len(s.adds)) + struct.pack("<%dh" % len(s.adds), *map(len, s.adds))
    out += s.new + b"".join(s.adds) + b"".join(keys)
    out += b"".join(struct.pack("<h", a) for a, _, _ in s.told) + bytes(s.stuff + [0] * (len(s.stuff) & 1))
    out += b"".join(struct.pack("<hh", t, KEYS.index(k)) for t, k in s.script)
    out += b"".join(struct.pack("<h110s", t, l.encode()) for t, l in [(0, s.name)] + s.lines)
    return out


def main():
    args, wav, prev = sys.argv[1:], None, None
    while args and args[0] in ("-w", "-p"):
        if args[0] == "-w":
            wav = args[1]
        else:
            prev = pathlib.Path(args[1])
        args = args[2:]
    A = pictures()
    scenes = [f(A) for f in (yard, bridge, fall, drum)]
    ram = sounds()
    song, ticks = music()
    if wav:
        cardplay.write_wav(wav, ram, song, ticks)
    anims = b"".join(struct.pack("<8h", w_ * 8, h * 8, first * 2, mask, (1 << log >> 1) if log < 8 else 0, log if log < 8 else 0,
                                 (w_ // 16 - 1) | (h // 16 - 1) << 2 | (ART.frames[first] >> 11) << 4 | (mode << 8 ^ 0x8000) - 0x8000, 0)
                     for first, mask, log, w_, h, mode in ART.anims)
    radii = next(s.rods[2] for s in scenes if s.rods)
    turn = b"".join(struct.pack("<256h", *(int(round(d * math.cos(a * TAU / 256))) for a in range(256))) for d in radii)
    out = chunk(22, 0, b"".join(struct.pack("<H", int(r) << 8 | int(g) << 4 | int(b)) for r, g, b in PAL))
    out += chunk(40, 0, anims) + chunk(41, 0, struct.pack("<%dH" % len(ART.frames), *(f & 0x7FF | 0x8000 for f in ART.frames))) + chunk(42, 0, turn)
    out += chunk(43, 0, struct.pack("<h", ticks))
    first = len(out)
    out += chunk(1, 256, b"".join(t.tobytes() for t in ART.tiles[1:2048])) + chunk(6, 0, b"".join(t.tobytes() for t in ART.tiles[2048:]))
    out += chunk(16, 256, ram[256:].tobytes()) + chunk(17, 0, song) + chunk(255, 0, b"")
    out = out[:first] + chunk(44, 0, struct.pack("<l", len(out) - first)) + out[first:]
    for k, s in enumerate(scenes):
        b = packed(s)
        assert len(b) < 7000, len(b)
        out += chunk(50 + k, 0, b) + chunk(0, 0, painted(s).tobytes())
    dst = pathlib.Path(args[0]) if args else ROOT / "src/userland/tumble/tumble.dat"
    dst.write_bytes(align(out))
    print("%d tiles, %d frames, %d bytes; scenes of %s" % (len(ART.tiles), len(ART.frames), len(out), [len(packed(s)) for s in scenes]))


if __name__ == "__main__" and len(sys.argv) > 2 and sys.argv[1] == "--try":
    A = pictures()
    print(len(ART.tiles), "tiles", len(ART.frames), "frames")
    W = World(sys.argv[2])
    for f in (yard, bridge, fall, drum):
        s = f(A)
        Image.fromarray((PAL * 17).astype(np.uint8)[W.show(s, painted(s), 840, 70)]).resize((1920, 810), Image.LANCZOS).save(sys.argv[3] + "/try_%s.png" % f.__name__)
elif __name__ == "__main__":
    main()
