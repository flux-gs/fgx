#!/usr/bin/env python3
# SPDX-License-Identifier: BSD-2-Clause
# SPDX-FileCopyrightText: Copyright (c) 2026 flux and the FGX contributors
"""cardplay -- what mkstarfall.py and mkmoonmere.py share: drawing, the DOC, and
the file that src/userland/cardplay plays.  It needs numpy and Pillow, which
building FGX does not: the files are committed, as cardshow's pictures are.

THE CLOCK.  One tick is 1/60 s.  The music and the picture are worked out for
the same ticks: a shot's sound is a note.

THE FILE is chunks: a type byte, a zero (or 1: see align()), the address (4 bytes, little-endian),
the length (4 bytes), and that many bytes.

    0        rows of the card's bitmap, at the address
    1, 4, 5, 6  likewise, other targets of its stream: tiles, the cell layers'
             maps, cells, tiles from 2,048
    16       the DOC's memory
    17       the music: for each tick a count, and so many of register, value
    18       animations, 8 bytes each (Show.anim())
    19       objects, 18 bytes each, in the order they begin (Show.add()); 16 bytes of
             nothing after each 3,640, which fill a bank with them
    20       paths: 2 words of place for each point
    21       where each path begins in 20 (bytes), and twice its step's log
    22       palettes of 512 bytes: 8 from black to full, then 4 on to white
    23       paths: for each point which way it heads there, a frame's number
    24       captions, 64 bytes each: from when, and what
    25       steps, 10 bytes each: from when which value moves how fast from what
    26       stores, 8 bytes each: when, to which register, from where in 27, how much
    27       what they store
    28       the frames of the animations: a sprite's bytes 4 and 5
    29       settings: ticks, a shadow's x and y, twice the water's edge, the
             sine's step from a row to the next, and what of the card's third
             feature byte it needs
    30       the living layer as it is when the show begins
    31       the path of the MP3 it was made to, if it was, and a zero
    0xFF     the end
"""
import math
import struct
import wave

import numpy as np
from PIL import Image, ImageDraw, ImageFilter

SS = 6                          # drawn so many times as large
BAYER = np.array([[0, 8, 2, 10], [12, 4, 14, 6], [3, 11, 1, 9], [15, 7, 13, 5]]) / 16


def palette(stops_):
    """16 hues of 16 shades: what the card's sprite modes take an index to be."""
    pal = np.zeros((256, 3))
    for hue, stops in stops_.items():
        for s in range(16):
            at = s / 15 * (len(stops) - 1)
            k = min(int(at), len(stops) - 2)
            pal[hue * 16 + s] = np.array(stops[k]) + (at - k) * (
                np.array(stops[k + 1], float) - np.array(stops[k]))
    pal[0] = 0
    return np.rint(pal / 17).astype(int)


def shade(level, hue, solid, dither=0.55):
    """Shades 0 to 15 (float) and hues to palette indices; 0 where not solid."""
    h, w = level.shape
    b = np.tile(BAYER, (h // 4 + 1, w // 4 + 1))[:h, :w]
    s = np.clip(np.floor(level + 0.5 + (b - 0.5) * dither), 1, 15).astype(int)
    return np.where(solid, hue * 16 + s, 0).astype(np.uint8)


class Model:
    """A thing seen from above: shapes with a height, lit from the upper left."""

    def __init__(self, w, h):
        self.w, self.h, self.parts = w, h, []

    def poly(self, points, height, hue, tone=9.0, bevel=1.4, mirror=False, glow=False):
        self.parts.append((points, height, hue, tone, bevel, glow))
        if mirror:
            self.parts.append(([(-x, y) for x, y in points], height, hue, tone, bevel, glow))
        return self

    def oval(self, x, y, rx, ry, height, hue, tone=9.0, bevel=None, mirror=False, glow=False):
        pts = [(x + rx * math.cos(a * math.pi / 16), y + ry * math.sin(a * math.pi / 16))
               for a in range(32)]
        return self.poly(pts, height, hue, tone, min(rx, ry) * .9 if bevel is None else bevel,
                         mirror, glow)

    def draw(self, turn=0.0, roll=0.0):
        W, H = self.w * SS, self.h * SS
        height = np.zeros((H, W))
        hue = np.zeros((H, W), int)
        tone = np.zeros((H, W))
        solid = np.zeros((H, W), bool)
        lit = np.zeros((H, W), bool)
        c, s = math.cos(turn), math.sin(turn)
        for pts, high, hu, tn, bevel, glow in self.parts:
            im = Image.new("L", (W, H))
            out = []
            for x, y in pts:
                x = x * math.cos(roll) + high * math.sin(roll) * .5
                out.append(((x * c - y * s + self.w / 2) * SS, (x * s + y * c + self.h / 2) * SS))
            ImageDraw.Draw(im).polygon(out, fill=255)
            mask = np.asarray(im) > 0
            round_ = np.asarray(im.filter(ImageFilter.GaussianBlur(bevel * SS * .6)), float) / 255
            top = high * np.clip(round_ * 2 - .75, 0, 1) + high * .25
            over = mask & (top >= height * .55)
            height = np.where(over, np.maximum(top, height * .6), height)
            hue = np.where(over, hu, hue)
            tone = np.where(over, tn, tone)
            lit = np.where(over, glow, lit)
            solid |= mask
        gy, gx = np.gradient(height)
        n = np.sqrt(gx ** 2 + gy ** 2 + .30)
        light = (-gx * (-.55 - math.sin(roll) * .5) - gy * -.62 + .55 * .55) / n
        level = np.where(lit, tone, tone * (.42 + .62 * light) + 5 * np.clip(light - .82, 0, 1) * 5)
        box = lambda a: a.reshape(self.h, SS, self.w, SS).mean((1, 3))
        cover = box(solid.astype(float))
        lev = box(level * solid) / np.maximum(cover, 1e-6)
        mid = hue.reshape(self.h, SS, self.w, SS).transpose(0, 2, 1, 3).reshape(self.h, self.w, -1)
        hu = np.zeros((self.h, self.w), int)
        cnt = np.zeros((self.h, self.w))
        ok = solid.reshape(self.h, SS, self.w, SS).transpose(0, 2, 1, 3).reshape(self.h, self.w, -1)
        for k in range(16):
            c_ = ((mid == k) & ok).sum(2)
            hu = np.where(c_ > cnt, k, hu)
            cnt = np.maximum(cnt, c_)
        edge = (cover < .85) & (cover >= .45)
        return shade(np.where(edge, lev * .55, lev), hu, cover >= .45, .35)


def noise(h, w, step, seed, across=None):
    """Smooth, and the same at both edges where the steps go into the size."""
    r = np.random.default_rng(seed)
    across = across or step
    g = r.random((h // step, w // across))
    ys, xs = np.arange(h) / step, np.arange(w) / across
    y0, x0 = ys.astype(int), xs.astype(int)
    fy, fx = ys - y0, xs - x0
    fy, fx = (3 - 2 * fy) * fy * fy, (3 - 2 * fx) * fx * fx
    G = lambda a, b: g[a % g.shape[0]][:, b % g.shape[1]]
    top = G(y0, x0) * (1 - fx) + G(y0, x0 + 1) * fx
    bot = G(y0 + 1, x0) * (1 - fx) + G(y0 + 1, x0 + 1) * fx
    return top * (1 - fy)[:, None] + bot * fy[:, None]


def bayer(h, w):
    return np.tile(BAYER, (h // 4 + 1, w // 4 + 1))[:h, :w]


def glow(w, h, hue, power=1.4, top=15, seed=None, floor=.12):
    """A soft light, for the mode that averages: thinned out toward its edge."""
    y, x = np.mgrid[0:h, 0:w]
    d = np.hypot((x - w / 2 + .5) / (w / 2), (y - h / 2 + .5) / (h / 2))
    v = np.clip(1 - d, 0, 1) ** power
    b = np.tile(BAYER, (h // 4 + 1, w // 4 + 1))[:h, :w]
    return shade(v * top + 1, np.full((h, w), hue), v > floor * b * 2.2 + .01, .8)


# ------------------------------------------------------------- the DOC's RAM ---
RATE = 26320                    # 32 oscillators
NOTE = lambda n: 440 * 2 ** ((n - 69) / 12)
FREQ = lambda hz: max(1, min(65535, int(round(hz * 131072 / RATE))))     # a one-page wave


class Sound:
    def __init__(self):
        self.ram = np.full(65536, 128, np.uint8)

    def wave(self, page, harm):
        t = np.arange(256) / 256 * 2 * math.pi
        a = sum(v * np.sin(t * k + p) for k, v, p in harm)
        a = a / np.abs(a).max()
        self.ram[page * 256:page * 256 + 256] = np.clip(np.rint(128 + 126 * a), 1, 255)

    def sample(self, page, a, size):
        b = np.full(size, 128.0)
        b[:len(a)] = 128 + 126 * np.clip(a[:size], -1, 1)
        b[-8:] = 128
        self.ram[page * 256:page * 256 + size] = np.clip(np.rint(b), 1, 255)


def saw(n):
    return [(k, 1 / k * (1 - k / (n + 1)) ** .6, 0) for k in range(1, n + 1)]


def square(n, duty=.5):
    return [(k, math.sin(math.pi * k * duty) / k * (1 - k / (n + 1)) ** .6, math.pi / 2) for k in range(1, n + 1)]


class Doc:
    """What the DOC's registers are to be, tick by tick."""

    def __init__(self, ticks):
        self.ticks = ticks
        self.w = [[] for _ in range(ticks)]
        self.now = {}
        self.ch = {}

    def set(self, t, reg, v):
        self.w[t % self.ticks].append((reg, int(v) & 255))

    def stream(self):
        out = bytearray()
        for t in range(self.ticks):          # the first tick sets everything, each time round
            n, puts = 0, bytearray()
            for reg, v in self.w[t]:
                if reg < 0xA0 or reg >= 0xC0:
                    if self.now.get(reg) == v:
                        continue
                    self.now[reg] = v
                puts += bytes((reg, v))
                n += 1
            assert n < 256
            out.append(n)
            out += puts
        return bytes(out)

    # An oscillator's side is the low bit of its channel.
    def start(self, o, page, size, ch, vol=0):
        self.ch[o] = ch
        self.set(0, 0x80 + o, page)
        self.set(0, 0xC0 + o, size)
        self.vol(0, o, vol)

    def free(self, o):
        """Let it run: its volume says whether it is heard."""
        self.set(0, 0xA0 + o, self.ch[o] << 4)

    def tune(self, t, o, hz):
        f = FREQ(hz)
        self.set(t, o, f & 255)
        self.set(t, 0x20 + o, f >> 8)

    def vol(self, t, o, v):
        self.set(t, 0x40 + o, max(0, min(255, int(v))) & 0xFC)

    def hit(self, t, o, v, rate=512):
        """A sample, once, from its beginning."""
        self.set(t, o, rate & 255)
        self.set(t, 0x20 + o, rate >> 8)
        self.vol(t, o, v)
        self.set(t, 0xA0 + o, 0x03 | self.ch[o] << 4)
        self.set(t, 0xA0 + o, 0x02 | self.ch[o] << 4)


def render(ram, stream, ticks):
    """The music as a DOC would play it, to look at: stereo, -1 to 1 where 1 is
    eight oscillators flat out."""
    reg = np.zeros(256, int)
    reg[0xA0:0xC0] = 1
    acc = np.zeros(32, np.int64)
    out = np.zeros((int(ticks * RATE / 59.92) + 2, 2))
    at = p = 0
    for t in range(ticks):
        n = stream[p]
        for k in range(n):
            r, v = stream[p + 1 + 2 * k], stream[p + 2 + 2 * k]
            reg[r] = v
            if 0xA0 <= r < 0xC0 and v & 1:
                acc[r - 0xA0] = 0
        p += 1 + 2 * n
        end = int((t + 1) * RATE / 59.92)
        m = end - at
        for o in range(2, 32):
            ctl = reg[0xA0 + o]
            if ctl & 1:
                continue
            f, size, res = reg[o] | reg[0x20 + o] << 8, reg[0xC0 + o] >> 3 & 7, reg[0xC0 + o] & 7
            a = acc[o] + f * np.arange(1, m + 1)
            span = 1 << (17 + res)
            idx = (a % span) >> (9 + res - size)
            wave = ram[(reg[0x80 + o] * 256 + idx) & 65535].astype(float) - 128
            if ctl >> 1 & 3 == 1:
                wave[a >= span] = 0
                if a[-1] >= span:
                    reg[0xA0 + o] |= 1
            acc[o] = a[-1]
            out[at:end, 1 - (ctl >> 4 & 1)] += wave * reg[0x40 + o] / (128 * 255 * 8)
        at = end
    return out[:at]


def write_wav(name, ram, song, ticks):
    pcm = render(ram, song, ticks)
    print("music: peak %.2f  rms %.3f %.3f" % (np.abs(pcm).max(), *np.sqrt((pcm ** 2).mean(0))))
    with wave.open(name, "wb") as f:
        f.setnchannels(2)
        f.setsampwidth(2)
        f.setframerate(RATE)
        f.writeframes((np.clip(pcm, -1, 1) * 32767).astype("<i2").tobytes())


# ----------------------------------------------------------------- the show ---
def chunk(kind, at, data):
    return struct.pack("<BBII", kind, 0, at, len(data)) + bytes(data)


def align(out):
    """The file with every long chunk for the card's memory at a multiple of 1,024, from where
    the SD card can give it to the card without the IIgs (mmc(4), FIOCARD)."""
    new, at = bytearray(), 0
    while at < len(out):
        kind, _, to, n = struct.unpack_from("<BBII", out, at)
        assert not out[at + 1], "done already"
        new += out[at:at + 10]
        if kind < 16 and n >= 4096 and to % 4 == 0:
            new[-9] = 1
            new += bytes(-len(new) % 1024)
        new += out[at + 10:at + 10 + n]
        at += 10 + n
    return bytes(new)


# What moves by itself: the layers' places, and the rows' effects.
B, A, C = 0, 1, 2
ACROSS, DOWN, PAN, PHASE, LAYERS, CELLREG, LINES, FADE = 0, 3, 6, 7, 8, 9, 10, 11


class Show:
    def __init__(self, ticks, pal, wide=False, shadow=(13, 17), shore=0, step=0, needs=0):
        """needs: 1 the rows' effects, 2 wires from the sound, 4 the living layer."""
        self.ticks, self.pal, self.wide = ticks, pal, wide
        self.settings = (ticks, *shadow, 2 * shore, step, needs)
        self.tiles_ = [np.zeros((16, 16), np.uint8)]
        self.high = []                  # tiles from 2,048
        self.cells = [np.zeros((28, 24), np.uint8)]
        self.anims, self.modes, self.frames = [], [], []
        self.obj, self.paths, self.turns, self.sounds = [], [], [], []
        self.steps, self.stores, self.blob, self.lines = [], [], b"", []
        self.maps = [None] * 3
        self.bitmap = None
        self.living = None
        self.mp3 = None

    # --- pictures
    def cell(self, a):
        key = a.astype(np.uint8).tobytes()
        if not hasattr(self, "known"):
            self.known = {self.cells[0].tobytes(): 0}
        if key not in self.known:
            self.known[key] = len(self.cells)
            self.cells.append(a.astype(np.uint8))
        return self.known[key]

    def cut(self, a):
        """A picture of whole cells to a table of their numbers."""
        h, w = a.shape[0] // 28, a.shape[1] // 24
        return np.array([[self.cell(a[y * 28:y * 28 + 28, x * 24:x * 24 + 24]) for x in range(w)] for y in range(h)])

    def tiles(self, frames, high=False):
        """Pictures of whole tiles into the store; the number of the first."""
        store = self.high if high else self.tiles_
        first = len(store) + (2048 if high else 0)
        for a in frames:
            for y in range(0, a.shape[0], 16):
                for x in range(0, a.shape[1], 16):
                    store.append(a[y:y + 16, x:x + 16])
        return first

    def anim(self, frames, log=2, mode=0, shadow=False, turns=False, once=False, high=False, first=None,
             mirror=False, size=None):
        """mode: 0 cover, 1 shadow, 2 average, 3 the object's own hue."""
        h, w = size or frames[0].shape
        n = first if first is not None else self.tiles(frames, high)
        count = len(frames) if frames else 1
        assert turns or once or count & (count - 1) == 0
        self.anims.append(struct.pack("<HBBBBH", 2 * len(self.frames), (w // 16 - 1) | (h // 16 - 1) << 2 | (n >> 11) << 4,
                                      count - 1, log, turns << 1 | once << 2 | (count == 1 and not turns) << 3, 0))
        self.modes.append((mode, 0x10 if shadow else 0x20 if mirror else 0))
        self.frames += [(n + k * (w * h // 256)) & 0x7FF | 0x8000 for k in range(count)]
        return len(self.anims) - 1

    # --- who is where
    def path(self, points, log, turns=None):
        """turns: for each point a frame's number; or it is drawn heading down, and
        in 16 turned clockwise."""
        self.paths.append((points, log))
        if turns is None:
            turns = []
            for k in range(len(points)):
                (x0, y0), (x1, y1) = points[max(0, k - 1)][:2], points[min(len(points) - 1, k + 1)][:2]
                turns.append(int(round(math.atan2(x0 - x1, y1 - y0) / (math.pi / 8))) % 16)
        self.turns.append(turns)
        return len(self.paths)

    def at(self, path, age):
        pts, log = self.paths[path - 1]
        k = min(age >> log, len(pts) - 2)
        f = (age - (k << log)) / (1 << log)
        return tuple(pts[k][i] + (pts[k + 1][i] - pts[k][i]) * min(f, 1) for i in (0, 1))

    def add(self, t, life, a, x=0, y=0, vx=0, vy=0, path=0, late=0, hue=0, front=1, bits=0, rainbow=None,
            plain=False):
        """vx, vy in 1/16 dot a tick; late: how far along its path it begins;
        front: 0 to 3, 0 before all; bits: more of the sprite's byte 5; rainbow: every
        hue in turn, beginning with this one; plain: no shadow nor reflection."""
        t, life = int(t), int(life)
        assert -128 <= vx < 128 and -128 <= vy < 128, (t, vx, vy)
        assert path or max(abs(x * 16 + vx * n) for n in (0, life)) < 32000 > max(abs(y * 16 + vy * n) for n in (0, life))
        assert 0 <= t and life > 0 and t + life <= self.ticks, (t, life)
        if path:                             # and a point beyond, to go toward
            pts, log = self.paths[path - 1]
            assert (late + life - 1 >> log) + 1 < len(pts), (t, life, path, len(pts))
        mode, more = self.modes[a]
        b7 = rainbow & 7 if rainbow is not None else hue | 3 if mode == 3 else mode
        b = (4 if front == 3 else front) | (0 if plain else more) | (0x80 if rainbow is not None else 0)
        v = late if path else (vx & 255) | (vy & 255) << 8
        self.obj.append((t, struct.pack("<HHhhHHHHBB", t, t + life, int(round(x)), int(round(y)), v, a * 8, path * 4,
                                        bits << 8, b, b7)))

    # --- what moves, and when
    def move(self, t, what, value, rate=0.0):
        """From t on, value and rate more each tick; or, from LAYERS on, value."""
        self.steps.append((int(t), len(self.steps), what, rate, value))

    def store(self, t, index, data):
        data = bytes(data)
        at = self.blob.find(data)
        if at < 0:
            at = len(self.blob)
            self.blob += data
        self.stores.append((int(t), len(self.stores), index, at, len(data)))

    def say(self, t, text):
        assert len(text) < 60
        self.lines.append((t, " " + text + " " if text else ""))

    # --- the file
    def build(self, ram, song):
        pal = self.pal
        fades = [np.rint(pal * k / 7) for k in range(8)] + [np.rint(pal + (15 - pal) * k / 4) for k in range(1, 5)]
        out = chunk(29, 0, struct.pack("<6h", *self.settings))
        out += chunk(22, 0, b"".join(struct.pack("<H", int(r) << 8 | int(g) << 4 | int(b)) for f in fades for r, g, b in f))
        out += chunk(1, 256, b"".join(t.tobytes() for t in self.tiles_[1:]))
        if self.high:
            out += chunk(6, 0, b"".join(t.tobytes() for t in self.high))
        cells = np.zeros((len(self.cells), 32, 32), np.uint8)
        for n, k in enumerate(self.cells):
            cells[n, :28, :24] = k
        out += chunk(5, 0, cells.tobytes())
        for k, m in enumerate(self.maps):
            assert m.shape[1] == (32 if self.wide else 16) and m.max() < len(self.cells)
            out += chunk(4, 32768 * k, m.astype("<u2").tobytes())
        if self.bitmap is not None:
            for y in range(360):
                on = np.flatnonzero(self.bitmap[y])
                if len(on):
                    out += chunk(0, y * 640 + on[0], self.bitmap[y, on[0]:on[-1] + 1].tobytes())
        if self.living is not None:
            out += chunk(30, 0, self.living.tobytes())
        out += chunk(16, 256, ram[256:].tobytes())
        out += chunk(17, 0, song)
        out += chunk(18, 0, b"".join(self.anims))
        out += chunk(28, 0, struct.pack("<%dH" % len(self.frames), *self.frames))
        self.obj.sort(key=lambda o: o[0])
        every = [o for _, o in self.obj]
        out += chunk(19, 0, bytes(16).join(b"".join(every[k:k + 3640]) for k in range(0, len(every), 3640)))
        if self.mp3:
            out += chunk(31, 0, self.mp3.encode() + b"\0")
        pts, index, heads = b"", b"\0" * 4, b""
        for (path, log), turns in zip(self.paths, self.turns):
            index += struct.pack("<HH", len(pts), log * 2)
            pts += b"".join(struct.pack("<hh", int(round(p[0])), int(round(p[1]))) for p in path)
            heads += bytes(turns)
        out += chunk(20, 0, pts) + chunk(21, 0, index) + chunk(23, 0, heads)
        lines = sorted(self.lines) or [(0, "")]
        out += chunk(24, 0, b"".join(struct.pack("<H62s", t, s.encode()) for t, s in lines))
        steps = sorted(self.steps)
        out += chunk(25, 0, b"".join(struct.pack("<HBBhl", t, what, 0, int(round(rate * 256)), int(round(value * 256)))
                                     for t, _, what, rate, value in steps))
        stores = sorted(self.stores)
        out += chunk(26, 0, b"".join(struct.pack("<HHHH", t, i, at, n) for t, _, i, at, n in stores))
        if self.blob:
            out += chunk(27, len(song), self.blob)
        out += chunk(255, 0, b"")
        live = np.zeros(self.ticks + 1, int)
        for t, o in self.obj:
            live[t:struct.unpack_from("<H", o, 2)[0]] += 1
        print("tiles %d + %d  cells %d  music %d + %d  objects %d (most at once %d, at %d)  points %d  steps %d  in all %d"
              % (len(self.tiles_), len(self.high), len(self.cells), len(song), len(self.blob), len(self.obj), live.max(),
                 live.argmax(), len(pts) // 4, len(steps), len(out)))
        # What cardplay.c has room for.
        for what, n, most in (("animations", len(self.anims), 128), ("frames", len(self.frames), 640),
                              ("objects", len(self.obj), 10920), ("points", len(heads), 3000),
                              ("paths", len(self.paths) + 1, 64), ("steps", len(steps), 1300), ("stores", len(stores), 160),
                              ("captions", len(lines), 32), ("live objects", live.max(), 112),
                              ("tiles", len(self.tiles_), 2048), ("high tiles", len(self.high), 2048),
                              ("cells", len(self.cells), 1024), ("bytes of music", len(song) + len(self.blob), 65500),
                              ("bytes stored at once", max([n for *_, n in stores] or [0]), 4096)):
            assert n <= most, "%d %s, and there is room for %d" % (n, what, most)
        return align(out)

    def previews(self, where, more=()):
        where.mkdir(parents=True, exist_ok=True)
        rgb = (self.pal * 17).astype(np.uint8)
        for name, a in (("tiles", sheet(self.tiles_, 48)), ("cells", sheet(self.cells, 32)), *more,
                        *((("high", sheet(self.high, 16)),) if self.high else ())):
            Image.fromarray(rgb[a]).resize((a.shape[1] * 2, a.shape[0] * 2), 0).save(where / (name + ".png"))


class Living:
    """The card's living layer (a2fpga/hdl/video/living.sv), as stores of a show."""

    def __init__(self, show):
        self.show = show
        self.materials, self.reactions = bytearray(128), bytearray(256)

    def material(self, m, weight, moves=0, slides=0, flows=0, ready=15, born=(8, 0), age=0, dies=0):
        """born: the least shade and what of a random number is added; age: chances in
        256 a frame of a shade less; dies: what it is after its last."""
        self.materials[m * 8:m * 8 + 5] = bytes((weight | moves << 4 | slides << 5 | flows << 6, ready, born[0] | born[1] << 4,
                                                 age, dies))

    def react(self, a, b, to, how):
        """a that touches b becomes `to`, one time in 2 to the (15 - how)."""
        self.reactions[a * 16 + b] = to << 4 | how

    def begin(self, cells, edge=0):
        """What there is when the show begins, each time it does."""
        assert cells.shape == (180, 320)
        self.show.living = cells
        self.show.store(0, 0x0180, self.materials)
        self.show.store(0, 0x9000, self.reactions)
        self.show.store(0, 0x0170, (1, edge))

    def sources(self, t, some):
        """From t on, these and no others: x, y, width, height, what (a material, or a
        cell if over 15), how often in 256, and "born" for its own shades, "all" to
        replace whatever is there."""
        out = bytearray(128)
        assert len(some) <= 16
        for n, (x, y, w, h, what, rate, how) in enumerate(some):
            x, y, w, h = int(x), int(y), int(w), int(h)
            assert 0 <= x < 320 and 0 <= y < 180 and w < 256 and h < 256
            out[n * 8:n * 8 + 8] = bytes((x & 255, x >> 8, y, w, h, what << 4 if what < 16 else what, rate,
                                          ("all" in how) | ("born" in how) << 1))
        self.show.store(t, 0x9100, out)


class Wires:
    """What the sound moves (a2fpga/hdl/video/sound_wires.sv)."""
    HUE, PAN, PHASE, SIZE, PLACE, SOURCE, SPRITE_X, SPRITE_Y, SPRITE_TILE = 0x10, 0x20, 0x21, 0x22, 0x24, 0x30, 0x40, 0x50, 0x60

    def __init__(self, show):
        self.show = show

    def set(self, t, some, on=1):
        """From t on: which oscillators, what they move, by how much (64 is all of it),
        above what, how slowly it falls (0 to 7), or "sum" to go on and on."""
        out = bytearray(256)
        assert len(some) <= 32
        for n, (oscs, what, amount, least, fall) in enumerate(some):
            mask = sum(1 << o for o in ((oscs,) if isinstance(oscs, int) else oscs))
            out[n * 8:n * 8 + 8] = mask.to_bytes(4, "little") + bytes((what, amount & 255, least, 0x80 if fall == "sum" else fall))
        self.show.store(t, 0x9200, out)
        self.show.store(t, 0x0172, (on, 0))

    def picture(self, t, oscs, size=3, turns=1):
        """The sound's own picture: of which oscillators, how large, how slow."""
        mask = sum(1 << o for o in oscs)
        self.show.store(t, 0x0172, (1, size | turns - 1 << 4) + tuple(mask.to_bytes(4, "little")))


def sheet(tiles_, across=32):
    rows = -(-len(tiles_) // across)
    h, w = tiles_[0].shape
    a = np.zeros((rows * h, across * w), np.uint8)
    for n, t in enumerate(tiles_):
        a[n // across * h:n // across * h + h, n % across * w:n % across * w + w] = t
    return a
