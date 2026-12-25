#!/usr/bin/env python3
# SPDX-License-Identifier: BSD-2-Clause
# SPDX-FileCopyrightText: Copyright (c) 2026 flux and the FGX contributors
"""mkdrywell -- drywell(1)'s town, its people and its music, one file.

    tools/mkdrywell.py [-w music.wav] [-p previews] [out]

Everything is modeled here as solids and drawn from above at an angle, each thing
twice from one rendering: for 1280x720, and half as large for 640x360.  A tile is
96x48 dots of the first and 48x24 of the second, so both show as much of the town.
src/userland/drywell/drywell.c describes the file.
"""
import math
import multiprocessing
import pathlib
import struct
import sys

import numpy as np
from PIL import Image

import cardplay
import mkstarfall as sf
from cardplay import align, chunk, noise, shade

ROOT = pathlib.Path(__file__).resolve().parent.parent
SS = 3
UNIT = 48 * math.sqrt(2)                # dots to a tile's side
TAU = 2 * math.pi

(SAND, ROAD, CONCRETE, STEEL, RUST, WOOD, LEATHER, SKIN, CLOTH, GREEN, RED, FIRE, DUST, BONE, AMBER, INK) = range(16)
PAL = cardplay.palette({
    SAND: [(34, 18, 10), (150, 104, 62), (236, 204, 150)],
    ROAD: [(14, 14, 18), (82, 78, 78), (170, 164, 156)],
    CONCRETE: [(22, 22, 26), (120, 116, 108), (228, 222, 206)],
    STEEL: [(8, 14, 22), (84, 104, 120), (214, 230, 236)],
    RUST: [(26, 8, 4), (150, 66, 28), (240, 168, 100)],
    WOOD: [(20, 10, 6), (112, 72, 42), (214, 170, 118)],
    LEATHER: [(16, 8, 4), (98, 58, 32), (206, 156, 104)],
    SKIN: [(40, 16, 10), (180, 116, 82), (255, 214, 178)],
    CLOTH: [(8, 12, 28), (58, 82, 128), (176, 200, 226)],
    GREEN: [(0, 12, 6), (30, 130, 50), (170, 255, 150)],
    RED: [(26, 2, 2), (168, 40, 32), (255, 170, 140)],
    FIRE: [(50, 6, 0), (226, 70, 6), (255, 190, 50), (255, 255, 220)],
    DUST: [(60, 40, 26), (190, 148, 100), (250, 226, 180)],
    BONE: [(30, 26, 22), (170, 158, 134), (255, 250, 232)],
    AMBER: [(24, 12, 0), (200, 130, 10), (255, 236, 150)],
    INK: [(0, 0, 0), (26, 30, 32), (74, 82, 84)],
})

# -------------------------------------------------------------- the camera ---
R = np.array([1, -1, 0]) / math.sqrt(2)
F = np.array([-math.cos(math.pi / 6) / math.sqrt(2)] * 2 + [-.5])
U = np.array([-.5 / math.sqrt(2)] * 2 + [math.cos(math.pi / 6)])
L = -.62 * R + .55 * U - .60 * F
L = L / np.linalg.norm(L)
BIG = 1e3


# ------------------------------------------------------------------ solids ---
def box(p, at, half, r=.0):
    q = np.abs(p - np.array(at)) - np.array(half) + r
    return np.linalg.norm(np.maximum(q, 0), axis=-1) + np.minimum(q.max(-1), 0) - r


def ball(p, at, r):
    r = np.broadcast_to(np.array(r, float), (3,))
    q = (p - np.array(at)) / r
    k = np.linalg.norm(q, axis=-1)
    return (k - 1) * r.min()


def limb(p, a, b, r0, r1=None):
    a, b = np.array(a, float), np.array(b, float)
    ab = b - a
    h = np.clip(((p - a) @ ab) / (ab @ ab), 0, 1)
    return np.linalg.norm(p - a - h[..., None] * ab, axis=-1) - (r0 + ((r1 if r1 is not None else r0) - r0) * h)


def drum(p, at, r, half, axis=2):
    q = p - np.array(at)
    along = np.abs(q[..., axis]) - half
    other = [k for k in range(3) if k != axis]
    out = np.hypot(q[..., other[0]], q[..., other[1]]) - r
    return np.minimum(np.maximum(out, along), 0) + np.hypot(np.maximum(out, 0), np.maximum(along, 0))


def turned(p, angle, at=(0, 0)):
    c, s = math.cos(angle), math.sin(angle)
    x, y = p[..., 0] - at[0], p[..., 1] - at[1]
    return np.stack([x * c + y * s, y * c - x * s, p[..., 2]], -1)


def join(*parts):
    """(distance, material) of whichever is nearest."""
    d, m = parts[0][0], np.full(parts[0][0].shape, parts[0][1])
    for dist, mat in parts[1:]:
        m = np.where(dist < d, mat, m)
        d = np.minimum(d, dist)
    return d, m


def lumps(p, f, seed=0.):
    return (np.sin(p[..., 0] * f + seed) * np.sin(p[..., 1] * f * 1.13 + seed * 2.1) * np.sin(p[..., 2] * f * .93 + seed * .7) +
            .5 * np.sin(p[..., 0] * f * 2.3 + seed * 3) * np.sin(p[..., 1] * f * 2.1 + 1) * np.sin(p[..., 2] * f * 2.6 + seed))


def draw(solid, w, h, ax, ay, ground=True, seed=0, scale=1.0):
    """The solid with its origin at (ax, ay) of a picture w by h, and the same half as
    large: palette indices, 0 where there is nothing.  With ground each comes with its
    shadow, and then without.  solid(p) gives distances and
    materials, hue * 100 + tone."""
    W, H = w * SS, h * SS
    y, x = np.mgrid[0:H, 0:W]
    px, py = ((x + .5) / SS - ax) / UNIT / scale, ((y + .5) / SS - ay) / UNIT / scale
    p0 = px[..., None] * R - py[..., None] * U
    t = np.full((H, W), -7.0)
    alive = np.ones((H, W), bool)
    for _ in range(90):
        i = np.nonzero(alive)
        if not len(i[0]):
            break
        d = solid(p0[i] + t[i][:, None] * F)[0]
        t[i] += np.maximum(d, .002) * .9
        alive[i] = (d > .003) & (t[i] < 7)
    p = p0 + t[..., None] * F
    hit = (t < 7) & (p[..., 2] > -.02)
    lev, hue = np.zeros((H, W)), np.zeros((H, W), int)
    i = np.nonzero(hit)

    def dark(q):                            # is the light kept from it?
        s, out = np.full(len(q), .06), np.zeros(len(q), bool)
        for _ in range(28):
            d = solid(q + s[:, None] * L)[0]
            out |= d < .006
            s += np.maximum(d, .03)
        return out

    if len(i[0]):
        q = p[i]
        e = .008
        n = np.stack([solid(q + np.eye(3)[k] * e)[0] - solid(q - np.eye(3)[k] * e)[0] for k in range(3)], -1)
        n /= np.linalg.norm(n, axis=-1, keepdims=True) + 1e-9
        m = solid(q)[1]
        sun = np.clip(n @ L, 0, 1) * np.where(dark(q + n * .02), .25, 1)
        near = np.clip(solid(q + n * .14)[0] / .14, .3, 1)
        tone = m % 100
        lit = tone >= 50                    # it shines by itself
        lev[i] = np.where(lit, tone - 50, tone * (.36 + .22 * np.clip(n[:, 2], 0, 1) + .72 * sun) * (.6 + .4 * near) +
                          .8 * lumps(q, 21, seed))
        hue[i] = (m // 100).astype(int)
    if ground:                              # and what falls on the ground beside it
        tz = (0 - p0[..., 2]) / F[2]
        g = p0 + tz[..., None] * F
        i = np.nonzero(~hit)
        s = dark(g[i] + np.array([0, 0, .01]))
        b = np.indices((H, W))
        checks = ((b[0] // SS + b[1] // SS) % 2 == 0)[i]
        fall = np.zeros((H, W), bool)
        fall[i] = s
    out = []
    for k in (SS, SS * 2):
        hh, ww = H // k, W // k
        mean = lambda a: a.reshape(hh, k, ww, k).mean((1, 3))
        cover = mean(hit.astype(float))
        l = mean(lev * hit) / np.maximum(cover, 1e-6)
        cells = hue.reshape(hh, k, ww, k).transpose(0, 2, 1, 3).reshape(hh, ww, -1)
        on = hit.reshape(hh, k, ww, k).transpose(0, 2, 1, 3).reshape(hh, ww, -1)
        hu, most = np.zeros((hh, ww), int), np.zeros((hh, ww))
        for q in range(16):
            c = ((cells == q) & on).sum(2)
            hu = np.where(c > most, q, hu)
            most = np.maximum(most, c)
        a = shade(np.where(cover < .8, l * .7, l), hu, cover >= .5, .45)
        bare = a
        if ground:
            yy, xx = np.mgrid[0:hh, 0:ww]
            a = np.where((a == 0) & (mean(fall.astype(float)) > .5) & ((yy + xx) % 2 == 0), SAND * 16 + 2, a).astype(np.uint8)
        out.append((a, bare) if ground else a)
    return out


# --------------------------------------------------------------- the floors ---
def world(n, seed, step):
    """Noise over n by n tiles that goes on from one edge to the other, 32 samples a tile."""
    return noise(n * 32, n * 32, step, seed)


def floor(kind, i, j):
    """Tile (i, j) of the 4 by 4 that repeat, large and small."""
    out = []
    for w, h in ((96, 48), (48, 24)):
        y, x = np.mgrid[0:h * SS, 0:w * SS]
        u, v = (x + .5) / SS / w - .5, (y + .5) / SS / h
        a, b = v + u, v - u                 # along the tile's two sides
        inside = (a >= 0) & (a < 1) & (b >= 0) & (b < 1)
        A, B = np.clip(((a + i) * 32).astype(int), 0, 127) % 128, np.clip(((b + j) * 32).astype(int), 0, 127) % 128
        N = lambda seed, step: world(4, seed, step)[A, B]
        fine = N(5, 2)
        if kind == "sand":
            t = N(1, 32) * .5 + N(2, 16) * .3 + N(3, 8) * .2
            wind = np.sin((a + i) * 9 + (b + j) * TAU * 3 / 4 * 4 / 3 + 5 * N(4, 32))
            lev = 6.6 + 3.6 * (t - .5) * 2 + .55 * wind + 1.5 * (fine - .5) - 3.2 * (N(9, 4) > .93)
            hue = np.full(a.shape, SAND)
        elif kind == "road":
            t = N(11, 16)
            crack = np.abs(N(12, 16) - .5) < .02
            lev = 5.4 + 2 * (t - .5) + 1.8 * (fine - .5) - 3 * crack
            hue = np.full(a.shape, ROAD)
            if j == 1:                      # a line, worn
                line = (np.abs(b - .97) < .05) & (N(13, 8) > .38) & ((a + i) % 2 < 1.3)
                lev, hue = np.where(line, 11 - 2 * fine, lev), np.where(line, AMBER, hue)
            drift = N(14, 16) + .3 * (N(15, 4) - .5) > .84
            lev, hue = np.where(drift, 7 + 2 * (fine - .5), lev), np.where(drift, SAND, hue)
        elif kind == "slab":
            t = N(21, 16)
            seam = np.minimum(np.minimum(a, 1 - a), np.minimum(b, 1 - b)) < .025
            crack = np.abs(N(22, 16) - .52) < .014
            lev = 7.4 + 2.6 * (t - .5) + 1.4 * (fine - .5) - 3 * seam - 3 * crack
            hue = np.full(a.shape, CONCRETE)
            stain = N(23, 16) + .25 * (fine - .5) > .80
            hue = np.where(stain, SAND, hue)
        else:                               # planks
            k = (b * 5).astype(int)
            lev = 6.6 + ((k * 7 + i * 3) % 4) * .6 + 1.6 * np.sin((a + i) * 26 + k * 2 + 3 * N(31, 8)) * .5 + (fine - .5) - \
                3.4 * ((b * 5) % 1 < .1) - 3 * (((a + k * .37) % 1) < .03)
            hue = np.full(a.shape, WOOD)
        box_ = lambda q: q.reshape(h, SS, w, SS).mean((1, 3))
        # Of two tiles that share an edge a dot belongs to one: the one with its middle.
        mid = inside[SS // 2::SS, SS // 2::SS]
        cov = np.maximum(box_(inside.astype(float)), 1e-6)
        lv = np.where(box_(inside.astype(float)) > 0, box_(lev * inside) / cov, 6)
        hu = hue[SS // 2::SS, SS // 2::SS]
        out.append(shade(lv, hu, mid, .7))
    return out


def fringe(side):
    """Sand that has blown over one side of a tile, 0 to 3: a = 0, a = 1, b = 0, b = 1."""
    big = floor("sand", side, 2)
    out = []
    for a_, (w, h) in zip(big, ((96, 48), (48, 24))):
        y, x = np.mgrid[0:h, 0:w]
        u, v = (x + .5) / w - .5, (y + .5) / h
        a, b = v + u, v - u
        d = (a, 1 - a, b, 1 - b)[side]
        along = b if side < 2 else a
        reach = .16 + .09 * np.sin(along * TAU + side) + .05 * np.sin(along * TAU * 3 + 2 * side)
        r = np.random.default_rng(side).random((48, 96))[:h, :w]
        out.append(np.where(d < reach * (.55 + .75 * r), a_, 0).astype(np.uint8))
    return out


# -------------------------------------------------------------- the things ---
def wall(mask, high, seed, window=False):
    """A wall through the middle of its tile, with an arm toward each neighbor that is
    a wall too: 1 +x, 2 -x, 4 +y, 8 -y.  Origin: the tile's far corner."""
    def solid(p):
        q = p - np.array([.5, .5, 0])
        d = box(q, (0, 0, high / 2), (.12, .12, high / 2))
        for bit, (dx, dy) in ((1, (1, 0)), (2, (-1, 0)), (4, (0, 1)), (8, (0, -1))):
            if mask & bit:
                d = np.minimum(d, box(q, (dx * .26, dy * .26, high / 2), (.26 if dx else .12, .26 if dy else .12, high / 2)))
        top = high - .10 - .16 * (np.sin(q[..., 0] * 7 + seed * 2.7 + q[..., 1] * 5) + .6 * np.sin(q[..., 0] * 17 - q[..., 1] * 13 + seed))
        if high > .5:
            d = np.maximum(d, (p[..., 2] - np.clip(top, .4, high)) * .6)
        if window:
            d = np.maximum(d, -box(q, (0, 0, .72), (.3, .3, .22)))
        d = d + .012 * lumps(p + seed, 9)
        course = (np.abs((p[..., 2] * 4.6) % 1 - .5) > .44) & (high > .5)
        base = p[..., 2] < .13
        plaster = lumps(p + seed * 3, 3.1) > .25
        m = np.where(base, CONCRETE * 100 + 6, np.where(plaster, SAND * 100 + 12, np.where(course, RUST * 100 + 6, RUST * 100 + 9)))
        return d, np.where(p[..., 2] > np.clip(top, .4, high) - .03, CONCRETE * 100 + 10, m)
    return solid


def barrel(hue=RUST, lying=False):
    def solid(p):
        q = p - np.array([.5, .5, 0])
        ax, at = (0, (0, 0, .2)) if lying else (2, (0, 0, .29))
        d = drum(q, at, .2, .29, ax)
        z = q[..., ax] - at[ax]
        d = np.minimum(d, np.minimum(drum(q, at, .215, .02, ax), np.abs(np.abs(z) - .27) + np.abs(np.hypot(*(q[..., k] - at[k] for k in range(3) if k != ax)) - .2) - .02))
        return d, np.where(lumps(p, 8, 2) > .5, RUST * 100 + 6, hue * 100 + 10)
    return solid


def crate(p):
    q = turned(p, .35, (.5, .5))
    a = box(q, (0, 0, .24), (.26, .26, .24), .01)
    rim = np.minimum(np.abs(np.abs(q[..., 0]) - .24), np.abs(np.abs(q[..., 1]) - .24)) < .03
    return a, np.where(rim | (np.abs(q[..., 2] - .24) > .2), WOOD * 100 + 11, np.where((q[..., 2] * 9) % 1 < .12, WOOD * 100 + 4, WOOD * 100 + 8))


def cactus(p):
    q = p - np.array([.5, .5, 0])
    d = limb(q, (0, 0, 0), (0, 0, 1.15), .12, .10)
    for s, z in ((1, .5), (-1, .68)):
        d = np.minimum(d, np.minimum(limb(q, (0, 0, z), (.27 * s, -.27 * s, z + .05), .07), limb(q, (.27 * s, -.27 * s, z + .05), (.27 * s, -.27 * s, z + .36), .07, .06)))
    ribs = .014 * np.sin(np.arctan2(q[..., 1], q[..., 0]) * 9)
    return d + ribs, np.full(d.shape, GREEN * 100 + 7)


def deadtree(p):
    q = p - np.array([.5, .5, 0])
    d = limb(q, (0, 0, 0), (.05, -.03, .7), .09, .055)
    for a, b, r in (((.05, -.03, .7), (.35, -.25, 1.25), .05), ((.05, -.03, .65), (-.25, .2, 1.1), .045), ((.2, -.15, .98), (.22, .2, 1.4), .03),
                    ((-.1, .1, .87), (-.42, -.05, 1.2), .028), ((.3, -.2, 1.15), (.6, -.3, 1.3), .025)):
        d = np.minimum(d, limb(q, a, b, r, .012))
    return d + .01 * lumps(p, 16), np.full(d.shape, WOOD * 100 + 8)


def boulder(seed, size):
    def solid(p):
        q = p - np.array([.5, .5, .05])
        return ball(q, (0, 0, 0), (size, size * .8, size * .75)) + .07 * lumps(p + seed, 5) + .02 * lumps(p, 13), \
            np.where(lumps(p, 4, seed) > .3, SAND * 100 + 9, CONCRETE * 100 + 8)
    return solid


def fence(p):
    """Along x, two rails and a post."""
    q = p - np.array([.5, .5, 0])
    d = limb(q, (-.42, 0, 0), (-.40, .02, .62), .045)
    d = np.minimum(d, box(q, (0, .05, .46), (.54, .015, .045)))
    return np.minimum(d, box(turned(q, .06), (0, .05, .24), (.54, .015, .045))), np.full(d.shape, WOOD * 100 + 10)


def car(p):
    """A wreck, 3 tiles by 2."""
    q = turned(p, .12, (1.5, 1.0))
    z = q[..., 2]
    body = box(q, (0, 0, .34), (1.22, .50, .17), .10)
    cab = box(q, (-.12, 0, .62), (.56 - .12 * np.clip(z[..., None][..., 0] - .5, 0, .4).mean(), .43, .20), .10)
    hollow = np.minimum(box(q, (-.12, 0, .62), (.44, .60, .115), .02), box(q, (-.12, 0, .62), (.75, .34, .115), .02))
    cab = np.maximum(cab, -hollow)
    d = np.minimum(body, cab)
    for sx in (-.78, .80):
        for sy in (-.48, .48):
            d = np.maximum(d, -drum(q, (sx, sy, .2), .25, .14, 1))
    d = d + .012 * lumps(p, 6)
    parts = [(d, 0)]
    for sx in (-.78, .80):
        for sy in (-.46, .46):
            if (sx, sy) != (.80, .46):
                parts.append((drum(q, (sx, sy, .19), .19, .07, 1), INK * 100 + 9))
                parts.append((drum(q, (sx, sy, .19), .10, .08, 1), RUST * 100 + 8))
    parts.append((box(q, (1.22, 0, .28), (.04, .44, .05), .02), STEEL * 100 + 9))
    for sy in (-.34, .34):
        parts.append((ball(q, (1.2, sy, .40), .07), BONE * 100 + 11))
    d, m = join(*parts)
    paint = np.where(lumps(p, 5, 1.3) + .3 * lumps(p, 15) > .45, RUST * 100 + 8, CLOTH * 100 + 11)
    return d, np.where(m == 0, np.where(np.abs(q[..., 1]) < .05, RUST * 100 + 6, paint), m)


def tower(p):
    """The water tower, 2 tiles by 2."""
    q = p - np.array([1, 1, 0])
    parts = []
    for sx in (-1, 1):
        for sy in (-1, 1):
            parts.append((limb(q, (sx * .72, sy * .72, 0), (sx * .5, sy * .5, 2.1), .05), WOOD * 100 + 9))
    for sx, sy, tx, ty in ((-1, 1, 1, 1), (1, 1, 1, -1)):
        parts.append((limb(q, (sx * .68, sy * .68, .3), (tx * .53, ty * .53, 1.8), .025), WOOD * 100 + 7))
        parts.append((limb(q, (tx * .68, ty * .68, .3), (sx * .53, sy * .53, 1.8), .025), WOOD * 100 + 7))
    parts.append((drum(q, (0, 0, 2.12), .80, .04), WOOD * 100 + 10))
    tank = drum(q, (0, 0, 2.62), .66, .46)
    a = np.arctan2(q[..., 1], q[..., 0])
    bands = np.abs((q[..., 2] - 2.3) % .32 - .16) > .145
    parts.append((tank + .008 * np.sin(a * 40), np.where(bands, RUST * 100 + 6, STEEL * 100 + 9)))
    z = q[..., 2] - 3.08
    parts.append((np.maximum(np.hypot(q[..., 0], q[..., 1]) - (.74 - z * 1.5), -z) * .55, RUST * 100 + 9))
    parts.append((limb(q, (.0, .0, 0), (0, 0, 2.1), .05), STEEL * 100 + 7))
    return join(*parts)


def well(p):
    q = p - np.array([.5, .5, 0])
    ring = np.maximum(drum(q, (0, 0, .2), .44, .2), -drum(q, (0, 0, .3), .30, .3)) + .012 * lumps(p, 11)
    parts = [(ring, CONCRETE * 100 + 10), (drum(q, (0, 0, .03), .3, .02), INK * 100 + 3)]
    for s in (-1, 1):
        parts.append((limb(q, (.36 * s, -.36 * s, .1), (.36 * s, -.36 * s, 1.0), .04), WOOD * 100 + 9))
    parts.append((limb(q, (.44, -.44, .98), (-.44, .44, .98), .05), WOOD * 100 + 8))
    parts.append((limb(q, (0, 0, .95), (0, 0, .55), .012), BONE * 100 + 9))
    parts.append((drum(q, (0, 0, .48), .09, .08), STEEL * 100 + 11))
    return join(*parts)


def bed(p):
    q = p - np.array([.5, .5, 0])
    return join((box(q, (0, 0, .16), (.46, .28, .05), .01), STEEL * 100 + 7), (box(q, (0, 0, .24), (.44, .26, .06), .04), BONE * 100 + 8),
                (box(q, (-.32, 0, .31), (.1, .2, .04), .03), BONE * 100 + 12), (box(q, (.14, 0, .27), (.3, .275, .06), .03), CLOTH * 100 + 8),
                (box(q, (-.46, 0, .28), (.02, .27, .26)), STEEL * 100 + 8))


def table(p):
    q = p - np.array([.5, .5, 0])
    d = box(q, (0, 0, .42), (.42, .30, .03))
    for sx in (-.36, .36):
        for sy in (-.24, .24):
            d = np.minimum(d, box(q, (sx, sy, .2), (.03, .03, .2)))
    return join((d, WOOD * 100 + 10), (box(q, (-.1, .02, .56), (.17, .12, .11), .02), STEEL * 100 + 7),
                (box(q, (-.1, .135, .57), (.11, .01, .06)), GREEN * 100 + 62), (drum(q, (.26, -.1, .49), .05, .05), AMBER * 100 + 11))


def fireplace(p):
    q = p - np.array([.5, .5, 0])
    parts = [(ball(q, (.27 * math.cos(k * TAU / 8), .27 * math.sin(k * TAU / 8), .04), (.10, .10, .08)) + .01 * lumps(p, 15), CONCRETE * 100 + 8) for k in range(8)]
    parts += [(limb(q, (.2 * math.cos(a), .2 * math.sin(a), .05), (-.1 * math.cos(a), -.1 * math.sin(a), .14), .035), WOOD * 100 + 5) for a in (.3, 2.3, 4.4)]
    parts.append((drum(q, (0, 0, .03), .2, .02), FIRE * 100 + 57))
    return join(*parts)


def sign(p):
    q = p - np.array([.5, .5, 0])
    b = box(turned(q, -.25), (0, 0, .82), (.40, .025, .17), .01)
    s = turned(q, -.25)
    text = (np.abs(s[..., 2] - .86) < .035) & (np.abs(s[..., 0]) < .3) & ((s[..., 0] * 9) % 1 > .3) | \
           (np.abs(s[..., 2] - .75) < .02) & (np.abs(s[..., 0]) < .22)
    return join((limb(q, (-.02, 0, 0), (0, 0, .95), .035), WOOD * 100 + 7), (b, np.where(text, RED * 100 + 9, BONE * 100 + 9)))


def bones(p):
    q = turned(p, .8, (.5, .5))
    parts = [(ball(q, (-.34, 0, .10), (.14, .10, .09)), BONE * 100 + 11), (limb(q, (-.2, 0, .06), (.42, .03, .05), .03), BONE * 100 + 10)]
    for k in range(4):
        for s in (-1, 1):
            parts.append((limb(q, (.0 + k * .1, 0, .07), (.02 + k * .1, .16 * s, .15), .018), BONE * 100 + 11))
            parts.append((limb(q, (.02 + k * .1, .16 * s, .15), (.03 + k * .1, .2 * s, .02), .016), BONE * 100 + 10))
    for s in (-1, 1):
        parts.append((limb(q, (-.38, .08 * s, .14), (-.46, .26 * s, .24), .02, .008), BONE * 100 + 12))
    return join(*parts)


# -------------------------------------------------------------- the people ---
def person(heading, step, look):
    """step: None standing, or 0 to 1 through two paces."""
    coat, trousers, hat, extra = {"wanderer": (LEATHER, CLOTH, LEATHER, "rifle"), "trader": (RED, WOOD, BONE, "pack")}[look]
    s = 0 if step is None else math.sin(step * TAU)
    c = 0 if step is None else math.cos(step * TAU)
    bob = 0 if step is None else .018 * math.cos(step * 2 * TAU)

    def solid(p):
        q = turned(p, heading)
        z = np.array([0, 0, bob])
        parts = []
        for side, k, lift in ((1, s, c), (-1, -s, -c)):         # x is forward, y to the left
            hip, foot = np.array([0, .065 * side, .42]) + z, np.array([.17 * k, .07 * side, .05 + .07 * max(0, lift if step is not None else 0)])
            knee = (hip + foot) / 2 + np.array([.05 + .03 * max(0, lift), 0, .01])
            parts += [(limb(q, hip, knee, .062, .052), trousers * 100 + 8), (limb(q, knee, foot, .05, .042), trousers * 100 + 7),
                      (limb(q, foot, foot + np.array([.075, 0, -.015]), .042, .034), INK * 100 + 12)]
            hand = np.array([-.13 * k + .03, .185 * side, .47]) + z
            if extra == "rifle":
                hand = np.array([.17, .05 * side + .05, .55]) + z
            elbow = np.array([-.05 * k - .02, .20 * side, .58]) + z
            parts += [(limb(q, np.array([0, .13 * side, .76]) + z, elbow, .05, .042), coat * 100 + 10), (limb(q, elbow, hand, .04, .034), coat * 100 + 9),
                      (ball(q, hand, .036), SKIN * 100 + 11)]
        # The coat: open below, and swinging a little.
        low = (.80 - (q[..., 2] - bob)) / .5
        wide = .115 + .055 * np.clip(low, 0, 1)
        body = np.maximum(np.hypot((q[..., 0] + .03 * s * np.clip(low, 0, 1)) / .78, q[..., 1]) - wide, np.abs(q[..., 2] - bob - .57) - .25) * .75
        parts.append((body - .015, np.where(np.abs(q[..., 2] - bob - .55) < .018, INK * 100 + 11, coat * 100 + 9)))
        parts.append((ball(q, np.array([.015, 0, .92]) + z, (.075, .07, .085)), SKIN * 100 + 11))
        parts.append((drum(q, np.array([.01, 0, .965]) + z, .155 if look == "wanderer" else .125, .008), hat * 100 + 9))
        parts.append((ball(q, np.array([0, 0, .98]) + z, (.085, .08, .075)), hat * 100 + 10))
        if extra == "rifle":
            parts.append((limb(q, np.array([-.06, -.06, .60]) + z, np.array([.40, .14, .54]) + z, .018), STEEL * 100 + 10))
            parts.append((limb(q, np.array([-.13, -.10, .57]) + z, np.array([.04, -.02, .59]) + z, .028), WOOD * 100 + 10))
            parts.append((limb(q, np.array([.04, .10, .80]) + z, np.array([.04, -.12, .52]) + z, .11, .10) + .1, RED * 100 + 9))
        else:
            parts.append((box(q, np.array([-.17, 0, .67]) + z, (.075, .13, .15), .03), GREEN * 100 + 6))
            parts.append((limb(q, np.array([-.17, -.15, .85]) + z, np.array([-.17, .15, .85]) + z, .045), CLOTH * 100 + 9))
        return join(*parts)
    return solid


def beetle(heading, step):
    def solid(p):
        q = turned(p, heading)
        parts = [(np.maximum(ball(q, (-.07, 0, .13), (.27, .19, .16)), -np.abs(q[..., 1]) * .5 + .004) , RED * 100 + 7),
                 (ball(q, (.19, 0, .11), (.10, .13, .09)), INK * 100 + 12), (ball(q, (.29, 0, .09), (.07, .08, .06)), INK * 100 + 13)]
        for s in (-1, 1):
            parts.append((limb(q, (.33, .04 * s, .08), (.43, .02 * s, .06), .02, .008), AMBER * 100 + 9))
            parts.append((ball(q, (.32, .055 * s, .12), .018), AMBER * 100 + 63))
            for k in range(3):
                a = .13 * math.sin(step * TAU + k * 2.1 + (s > 0) * math.pi)
                knee = (.15 - .16 * k + a * .5, .25 * s, .17)
                parts += [(limb(q, (.12 - .13 * k, .12 * s, .1), knee, .02), INK * 100 + 11),
                          (limb(q, knee, (.18 - .2 * k + a, .37 * s, 0), .016, .01), INK * 100 + 11)]
        return join(*parts)
    return solid


def flames(k):
    out = []
    for w, h in ((32, 48), (16, 24)):
        n = 4
        y, x = np.mgrid[0:h * n, 0:w * n] / n
        x, y = (x - w / 2) / w * 32, (h - y) / h * 48
        lev = np.zeros(x.shape)
        for q in range(4):
            a = k * TAU / 8 + q * 1.7
            cx, tall = 4.2 * (q - 1.5) + 1.6 * math.sin(a), 24 + 11 * math.sin(a * (1 + q % 2) + q)
            t = np.clip(y / tall, 0, 1.2)
            wide = 6.6 * np.clip(1 - t, 0, 1) ** .8 * np.clip(.45 + t * 3, 0, 1)
            sway = 2.2 * t * np.sin(y * .22 - k * TAU / 8 + q)
            lev = np.maximum(lev, np.clip(1 - np.abs(x - cx - sway) / np.maximum(wide, .01), 0, 1) * (1.25 - t))
        lev = lev.reshape(h, n, w, n).mean((1, 3))
        out.append(shade(lev * 14 + 3, np.full((h, w), FIRE), lev > .12, .5))
    return out


# ---------------------------------------------------------------- the town ---
N = 36                                  # tiles each way
OX, OY = N * 48, 160                    # the corner of tile (0, 0) in the world, 1280x720 dots
BUCKET = (256, 192)                     # what drywell.c draws at a time lies in one of these
KINDS = {                               # (solid, w, h, ax, ay, tiles it stands on, where its depth is taken)
    "barrel": (barrel(), 96, 96, 48, 48, ((0, 0),), (.5, .5)), "oil": (barrel(GREEN, True), 96, 96, 48, 48, ((0, 0),), (.5, .5)),
    "crate": (crate, 96, 96, 48, 44, ((0, 0),), (.5, .5)), "cactus": (cactus, 128, 144, 56, 86, ((0, 0),), (.5, .5)),
    "tree": (deadtree, 160, 144, 64, 86, ((0, 0),), (.5, .5)), "rock": (boulder(1, .42), 96, 96, 48, 44, ((0, 0),), (.5, .5)),
    "stone": (boulder(4, .30), 96, 96, 48, 44, ((0, 0),), (.5, .5)), "well": (well, 128, 144, 56, 80, ((0, 0),), (.5, .5)),
    "fence": (fence, 128, 96, 48, 44, ((0, 0),), (.5, .5)), "bed": (bed, 96, 96, 48, 40, ((0, 0),), (.5, .5)),
    "table": (table, 96, 96, 48, 44, ((0, 0),), (.5, .5)), "fire": (fireplace, 96, 64, 48, 16, ((0, 0),), (.5, .5)),
    "sign": (sign, 128, 112, 56, 66, ((0, 0),), (.5, .5)), "bones": (bones, 96, 64, 48, 16, (), (.5, .5)),
    "car": (car, 288, 192, 100, 64, tuple((i, j) for i in range(3) for j in range(2)), (1.5, 1)),
    "tower": (tower, 256, 288, 96, 200, tuple((i, j) for i in range(2) for j in range(2)), (1, 1)),
}


def town():
    """The floor's kind for every tile, and what stands where."""
    kind = [["sand"] * N for _ in range(N)]
    for i in range(N):
        for j in (17, 18):
            kind[i][j] = "road"
    put, walls = [], {}

    def house(i0, j0, i1, j1, what, doors, windows):
        for i in range(i0, i1 + 1):
            for j in range(j0, j1 + 1):
                kind[i][j] = what
                if i in (i0, i1) or j in (j0, j1):
                    if (i, j) not in doors:
                        # Those toward the eye are broken low, so that one sees in.
                        walls[i, j] = (1.3 if (i == i0 or j == j0) and not (i == i1 or j == j1) else .3, (i, j) in windows)
    house(6, 8, 12, 14, "wood", {(9, 14), (6, 11)}, {(8, 8), (11, 8), (6, 9)})
    house(20, 7, 28, 13, "slab", {(24, 13), (25, 13), (28, 10)}, {(23, 8), (22, 7), (26, 7), (20, 10)})
    for i, j in ((20, 21), (21, 21), (22, 21), (20, 22), (21, 22), (22, 22), (23, 22), (21, 23), (22, 23), (23, 23), (22, 24)):
        kind[i][j] = "slab"
    put += [("bed", 7, 10), ("table", 9, 9), ("crate", 11, 12), ("barrel", 11, 10), ("crate", 21, 8), ("crate", 22, 8), ("barrel", 27, 8), ("barrel", 26, 8),
            ("oil", 21, 11), ("table", 24, 9), ("car", 22, 15), ("tower", 13, 21), ("well", 18, 22), ("fire", 22, 22), ("table", 20, 21), ("crate", 23, 21),
            ("barrel", 20, 24), ("sign", 8, 19), ("barrel", 14, 15), ("oil", 15, 15), ("car", 30, 18), ("bones", 26, 27), ("bones", 6, 24), ("bones", 17, 4),
            ("rock", 17, 12), ("stone", 16, 13), ("rock", 29, 25), ("stone", 28, 26), ("rock", 10, 26), ("stone", 11, 27), ("rock", 3, 13), ("stone", 24, 30),
            ("cactus", 4, 22), ("cactus", 9, 23), ("cactus", 16, 28), ("cactus", 25, 26), ("cactus", 31, 23), ("cactus", 16, 8), ("cactus", 31, 9), ("cactus", 3, 8),
            ("cactus", 20, 30), ("cactus", 14, 5), ("cactus", 12, 31), ("tree", 15, 25), ("tree", 27, 21), ("tree", 5, 28), ("tree", 17, 10), ("tree", 30, 14),
            ("tree", 10, 5), ("tree", 24, 4), ("cactus", 33, 28), ("rock", 32, 32)]
    put += [("fence", i, 25) for i in (17, 18, 19)] + [("fence", i, 6) for i in (6, 7, 8)] + [("fence", i, 27) for i in (6, 7, 8)]
    return kind, put, walls


START, TRADER, FIRE_AT = (3, 18), (22, 24), (22, 22)
BEETLES = ((27, 25), (29, 28), (24, 28))


def route(blocked, a, b):
    """The way from a to b, as the numbers of drywell.c's eight directions."""
    import heapq
    step = ((1, 0), (1, 1), (0, 1), (-1, 1), (-1, 0), (-1, -1), (0, -1), (1, -1))
    heap, seen = [(0, a, "")], set()
    while heap:
        far, at, way = heapq.heappop(heap)
        if at == b:
            return way
        if at in seen:
            continue
        seen.add(at)
        for k, (di, dj) in enumerate(step):
            c = at[0] + di, at[1] + dj
            if min(c) < 0 or max(c) >= N or c in blocked or (di and dj and ((at[0] + di, at[1]) in blocked or (at[0], at[1] + dj) in blocked)):
                continue
            heapq.heappush(heap, (far + (1.42 if di and dj else 1) + (0 if way and way[-1] == str(k) else .3), c, way + str(k)))
    raise SystemExit("no way from %s to %s" % (a, b))


# --------------------------------------------------------------- the pages ---
class Sheet:
    """Page 1 of the card above the panel, at 1280x720; at 640x360 all of it is half."""

    def __init__(self):
        self.big, self.small = np.zeros((720, 1280), np.uint8), np.zeros((360, 640), np.uint8)
        self.y, self.shelves = 144, []

    def put(self, a, b, x, y):
        self.big[y:y + a.shape[0], x:x + a.shape[1]] = a
        self.small[y // 2:y // 2 + b.shape[0], x // 2:x // 2 + b.shape[1]] = b

    def add(self, a, b):
        h, w = a.shape
        for s in self.shelves:
            if h <= s[1] and s[2] + w <= 1280:
                break
        else:
            s = [self.y, h, 0]
            self.shelves.append(s)
            self.y += h
            assert self.y <= 592, "the page is full"
        x, y = s[2], s[0]
        s[2] += w
        self.put(a, b, x, y)
        return x, y


class Tiles:
    """The sprites' store; a picture's tiles are in rows, and in one half of it."""

    def __init__(self):
        self.a, self.n = np.zeros((4096, 16, 16), np.uint8), 1

    def add(self, a):
        h, w = a.shape[0] // 16, a.shape[1] // 16
        if self.n < 2048 < self.n + w * h:
            self.n = 2048
        n = self.n
        self.a[n:n + w * h] = a.reshape(h, 16, w, 16).transpose(0, 2, 1, 3).reshape(-1, 16, 16)
        self.n += w * h
        assert self.n <= 4096, "no room for more tiles"
        return n

    def cut(self, a):
        """A larger picture as sprites of 4 tiles each way or less, in rows."""
        first = None
        if self.n < 2048 < self.n + a.size // 256:
            self.n = 2048
        for y in range(0, a.shape[0], 64):
            for x in range(0, a.shape[1], 64):
                n = self.add(a[y:y + 64, x:x + 64])
                first = n if first is None else first
        return first


def within(a, by=2):
    """Where there is anything of it: x, y, w, h, each a multiple of `by'."""
    ys, xs = np.nonzero(a.any(1))[0], np.nonzero(a.any(0))[0]
    x, y = xs[0] // 2 * 2, ys[0] // 2 * 2
    return x, y, -(-(xs[-1] + 1 - x) // by) * by, -(-(ys[-1] + 1 - y) // by) * by


def out_of(a, x, y, w, h):
    b = np.zeros((h, w), np.uint8)
    c = a[y:y + h, x:x + w]
    b[:c.shape[0], :c.shape[1]] = c
    return b


def job(a):
    kind, args = a[0], a[1:]
    if kind == "person":
        return draw(person(*args), 48, 64, 24, 58, ground=False, scale=.88)
    if kind == "beetle":
        return draw(beetle(*args), 64, 48, 32, 32, ground=False)
    if kind == "wall":
        mask, high, window, seed = args
        return draw(wall(mask, high, seed, window), 128, 144, 56, 96, seed=seed)
    if kind == "face":
        return draw(person(1.0, None, "wanderer"), 96, 96, 48, 238, ground=False, scale=3.6)
    solid, w, h, ax, ay = KINDS[kind][:5]
    return draw(solid, w, h, ax, ay)


def panel(face):
    """The rows below the town: a steel plate with a green screen in it."""
    out = []
    for k, f in ((1, face[0]), (2, face[1])):
        w, h = 1280 // k, 128 // k
        y, x = np.mgrid[0:h, 0:w] * k
        n = np.repeat(np.repeat(noise(128, 1280, 16, 3) * .6 + noise(128, 1280, 4, 4) * .4, 1, 0), 1, 1)[::k, ::k]
        lev, hue = 5 + 2.4 * (n - .5), np.full((h, w), STEEL)
        hue = np.where(noise(128, 1280, 32, 8)[::k, ::k] > .68, RUST, hue)
        lev = np.where(y < 3 * k, 11, np.where(y > 124, 2, lev))

        def inset(x0, y0, x1, y1, hu, tone):
            nonlocal lev, hue
            r = (x >= x0 - 4) & (x < x1 + 4) & (y >= y0 - 4) & (y < y1 + 4)
            lev = np.where(r, np.where((x < x0) | (y < y0), 2, 10), lev)
            i = (x >= x0) & (x < x1) & (y >= y0) & (y < y1)
            lev, hue = np.where(i, tone, lev), np.where(i, hu, hue)
        inset(24, 14, 856, 116, GREEN, 1.6 + .5 * (y % 4 < 2))
        inset(884, 14, 980, 110, SAND, 3 + (y - 14) / 24)
        inset(1008, 14, 1256, 116, GREEN, 1.6 + .5 * (y % 4 < 2))
        for bx in (10, 870, 994, 1268):
            for by in (10, 116):
                d = np.hypot(x - bx, y - by)
                lev = np.where(d < 4.5, 12 - (x - bx + y - by) * .7, lev)
        a = shade(lev, hue, np.ones((h, w), bool), .5)
        fy, fx = 14 // k, 884 // k
        b = a[fy:fy + f.shape[0], fx:fx + f.shape[1]]
        b[:] = np.where(f, f, b)
        out.append(a)
    return out


def dust():
    """What blows over the 640x360 town: cells that average with it."""
    H, W = 224, 384
    n = noise(H, W, 56, 5, 64) * .5 + noise(H, W, 28, 6, 32) * .3 + noise(H, W, 7, 7, 32) * .2
    v = np.clip((n - .56) / .34, 0, 1)
    a = shade(v * 9 + 5, np.full((H, W), DUST), v > cardplay.bayer(H, W) * .9 + .04, .8)
    s = cardplay.Show(2, PAL)
    table_ = s.cut(a)
    m = np.zeros((1024, 16), int)
    for y in range(1024):
        m[y] = table_[y % 8]
    cells = np.zeros((len(s.cells), 32, 32), np.uint8)
    for k, c in enumerate(s.cells):
        cells[k, :28, :24] = c
    return cells, m


# ---------------------------------------------------------------- the music ---
BAR = 192
CHORD = {"Dm": (50, 57, 62, 65), "C": (48, 55, 60, 64), "Bb": (46, 53, 58, 62), "Am": (45, 52, 57, 60), "Gm": (43, 50, 58, 62), "F": (41, 48, 57, 60)}
SONG = "Dm Dm C Dm Bb C Dm Am Dm F C Gm Bb Am Dm Dm".split()
TUNE = {2: [(4, 3, 67), (8, 6, 69)], 3: [(0, 10, 62)], 4: [(4, 3, 65), (8, 4, 62), (12, 4, 58)], 5: [(0, 6, 60), (8, 6, 64)], 6: [(0, 14, 62)],
        8: [(0, 3, 74), (3, 3, 72), (6, 8, 69)], 9: [(0, 3, 72), (3, 3, 69), (6, 8, 65)], 10: [(0, 6, 67), (8, 6, 64)], 11: [(0, 14, 62)],
        12: [(0, 4, 65), (4, 4, 67), (8, 6, 70)], 13: [(0, 6, 69), (8, 6, 64)], 14: [(0, 15, 62)]}


def music():
    ticks = BAR * len(SONG)
    d = cardplay.Doc(ticks)
    ram = sf.instruments()
    PAD, PLUCK, LEAD, LECHO, WIND, DRUM = range(2, 8), range(8, 14), (14, 15), 16, 17, (18, 19)
    for k, o in enumerate(PAD):
        d.start(o, sf.W_SOFT, 0, k & 1)
    for k, o in enumerate(PLUCK):
        d.start(o, sf.W_SAW + 3, 0, k & 1)
    for k, o in enumerate(LEAD):
        d.start(o, sf.W_PULSE, 0, k)
    d.start(LECHO, sf.W_SOFT, 0, 1)
    d.start(WIND, sf.S_WIND, 0x36, 0)
    for k, o in enumerate(DRUM):
        d.start(o, sf.S_KICK, 0x24, k)
    for o in (*PAD, *PLUCK, *LEAD, LECHO, WIND):
        d.free(o)
    q16 = BAR // 16
    for b, name in enumerate(SONG):
        t0, c = b * BAR, CHORD[name]
        for k, o in enumerate(PAD):
            d.tune(t0, o, cardplay.NOTE(c[k // 2 + 1]) * (1.002 if k & 1 else .998))
            for t in range(0, BAR, 8):
                d.vol(t0 + t, o, 66 * min(1, (t + 10) / 60) * min(1, (BAR - t + 10) / 50))
        for n, (q, note) in enumerate(((0, c[0]), (3, c[1]), (6, c[2]), (8, c[3]), (10, c[2]), (13, c[1]))):
            o = PLUCK[(n + b * 6) % 6]
            d.tune(t0 + q * q16, o, cardplay.NOTE(note))
            for t in range(0, 60, 3):
                d.vol(t0 + q * q16 + t, o, (170 if n == 0 else 120) * math.exp(-t / 17) * min(1, (60 - t) / 9))
                if t in (0, 6, 15):
                    d.set(t0 + q * q16 + t, 0x80 + o, sf.W_SAW + {0: 4, 6: 2, 15: 0}[t])
        for t in range(0, BAR, 6):
            u = t0 + t
            d.vol(u, WIND, 40 + 26 * math.sin(u / 230) + 16 * math.sin(u / 91 + 1))
            if t % 12 == 0:
                f = int(330 + 120 * math.sin(u / 170) + 60 * math.sin(u / 63))
                d.set(u, WIND, f & 255)
                d.set(u, 0x20 + WIND, f >> 8)
        if b >= 7:
            for q in (0, 10):
                for o in DRUM:
                    d.hit(t0 + q * q16, o, 120, 380)
        for q, ln, note in TUNE.get(b, ()):
            dur = ln * q16
            for i, (o, lag, g) in enumerate(((LEAD[0], 0, 1), (LEAD[1], 0, 1), (LECHO, 30, .6))):
                for t in range(0, dur, 4):
                    at = min(ticks - 3, t0 + q * q16 + lag + t)
                    d.tune(at, o, cardplay.NOTE(note) * (1.003 if i == 1 else .997) * (1 + .006 * math.sin(at / 60 * TAU * 4.6) * min(1, max(0, t - 24) / 30)))
                    d.vol(at, o, 84 * g * min(1, (t + 4) / 14) * min(1, (dur - t) / 16))
                d.vol(min(ticks - 2, t0 + q * q16 + lag + dur), o, 0)
    return ram, d.stream(), ticks


# ----------------------------------------------------------------- the file ---
def main():
    args, wav, prev = sys.argv[1:], None, None
    while args and args[0] in ("-w", "-p"):
        if args[0] == "-w":
            wav = args[1]
        else:
            prev = pathlib.Path(args[1])
        args = args[2:]
    kind, put, walls = town()
    looks = [("person", d * math.pi / 4, None if f == 0 else (f - 1) / 8, "wanderer") for d in range(8) for f in range(9)]
    looks += [("person", d * math.pi / 4, None if f == 0 else (f - 1) / 4, "trader") for d in range(8) for f in range(5)]
    crawl = [("beetle", d * math.pi / 4, f / 4) for d in range(8) for f in range(4)]
    around = lambda i, j: sum(b for b, (di, dj) in ((1, (1, 0)), (2, (-1, 0)), (4, (0, 1)), (8, (0, -1))) if (i + di, j + dj) in walls)
    shape = {at: ("wall", around(*at), hi, win, (at[0] * 3 + at[1]) % 2 if hi > 1 else 0) for at, (hi, win) in walls.items()}
    things = sorted({p[0] for p in put}) + sorted(set(shape.values()))
    jobs = looks + crawl + [t if isinstance(t, tuple) else (t,) for t in things] + [("face",)]
    with multiprocessing.Pool() as pool:
        got = dict(zip(jobs, pool.map(job, jobs, chunksize=2)))

    sheet, tiles = Sheet(), Tiles()
    floors, n = {}, 0
    for what, ni, nj in (("sand", 4, 4), ("road", 4, 2), ("slab", 2, 2), ("wood", 2, 2)):
        for i in range(ni):
            for j in range(nj):
                a, b = floor(what, i, j)
                sheet.put(a, b, n % 13 * 96, n // 13 * 48)
                floors[what, i, j] = n
                n += 1
    fringes = n
    for side in range(4):
        a, b = fringe(side)
        sheet.put(a, b, n % 13 * 96, n // 13 * 48)
        n += 1
    many = {"sand": (4, 4), "road": (4, 2), "slab": (2, 2), "wood": (2, 2)}

    # Sprites: people and beetles, large and small, then the fire, shadows, a glow.
    big, small = [], []
    pad = lambda a, x, w, h: np.pad(a, ((0, h - a.shape[0]), (x, w - x - a.shape[1])))
    for j in looks + crawl:
        a, b = got[j]
        big.append(tiles.add(a))
        small.append(tiles.add(pad(b, 4 if j[0] == "person" else 0, 32, 32)))
    for k in range(8):
        a, b = flames(k)
        big.append(tiles.add(a))
        small.append(tiles.add(pad(b, 0, 16, 32)))
    oval = lambda w, h: np.where(np.hypot(*np.meshgrid((np.arange(w) + .5) / w * 2 - 1, (np.arange(h) + .5) / h * 2 - 1)) < .95, INK * 16 + 1, 0).astype(np.uint8)
    big.append(tiles.add(np.pad(oval(40, 16), ((0, 0), (4, 4)))))
    small.append(tiles.add(np.pad(oval(20, 8), ((0, 8), (6, 6)))))
    big.append(tiles.add(cardplay.glow(64, 64, FIRE, 1.2, 13)))
    small.append(tiles.add(cardplay.glow(32, 32, FIRE, 1.2, 13)))

    # What stands in the town: on the page with its shadow, and as sprites without,
    # for when somebody is behind it.
    where = {}
    for t in sorted(things, key=lambda t: -within(got[t if isinstance(t, tuple) else (t,)][0][0])[3]):
        (a, abare), (b, bbare) = got[t if isinstance(t, tuple) else (t,)]
        x, y, w, h = within(a, 2)
        px, py = sheet.add(out_of(a, x, y, w, h), out_of(b, x // 2, y // 2, w // 2, h // 2))
        ax, ay = (56, 96) if isinstance(t, tuple) else KINDS[t][3:5]
        rec = [x - ax, y - ay, w, h, px, py]
        X, Y, W, H = within(abare, 32)
        if H > 40 and t != "bones":
            rec += [X - ax, Y - ay, W, H, tiles.cut(out_of(abare, X, Y, W, H)), tiles.cut(out_of(bbare, X // 2, Y // 2, W // 2, H // 2))]
        else:
            rec += [0] * 6
        where[t] = rec
    print("page 1 to row %d, %d sprite tiles" % (sheet.y, tiles.n))

    objects, blocked = [], set(walls)
    for what, i, j in put + [(shape[at], *at) for at in walls]:
        r = where[what]
        x, y = OX + (i - j) * 48, OY + (i + j) * 24
        ci, cj = (.5, .5) if isinstance(what, tuple) else KINDS[what][6]
        deep = int(OY + (i + ci + j + cj) * 24)
        objects.append([x + r[0], y + r[1], *r[2:6], deep, x + r[6], y + r[7], *r[8:]])
        if not isinstance(what, tuple):
            for di, dj in KINDS[what][5]:
                blocked.add((i + di, j + dj))
    objects.sort(key=lambda o: o[6])
    assert len(objects) < 160, len(objects)
    cols, rows = -(-2 * OX // BUCKET[0]), -(-(OY + N * 48 + 128) // BUCKET[1])
    index, lists = [], bytearray()
    for r in range(rows):
        for c in range(cols):
            index.append(len(lists))
            x0, y0 = c * BUCKET[0], r * BUCKET[1]
            for k, o in enumerate(objects):
                if o[0] < x0 + BUCKET[0] and o[0] + o[2] > x0 and o[1] < y0 + BUCKET[1] and o[1] + o[3] > y0:
                    lists.append(k)
    index.append(len(lists))
    ground = []
    for i in range(N):
        for j in range(N):
            k = kind[i][j]
            v = floors[k, i % many[k][0], (j - 17) % 2 if k == "road" else j % many[k][1]]
            if (i, j) in blocked:
                v |= 0x80
            if k != "sand":
                for side, (di, dj) in enumerate(((-1, 0), (1, 0), (0, -1), (0, 1))):
                    if 0 <= i + di < N and 0 <= j + dj < N and kind[i + di][j + dj] == "sand" and k != "wood":
                        v |= 0x100 << side
            ground.append(v)

    # What it does by itself.
    blocked |= {TRADER, FIRE_AT}
    way, at = "", START
    for to, then in (((8, 18), "Lww"), ((15, 18), ""), ((17, 20), "m"), ((21, 24), "TTT"), ((24, 24), "m"), ((25, 25), "SwS"), ((24, 23), ""), ((24, 14), "m"),
                     ((24, 11), "wwm"), ((24, 14), ""), ((13, 16), "m"), ((9, 15), ""), ((9, 11), "wwm"), ((9, 16), ""), ((3, 18), "w")):
        way += route(blocked, at, to) + then
        at = to
    print("%d objects, %d places in the lists, a way of %d" % (len(objects), len(lists), len(way)))

    ram, song, ticks = music()
    if wav:
        cardplay.write_wav(wav, ram, song, ticks)
    cells, cellmap = dust()
    face = got[("face",)]
    a, b = panel(face)
    sheet.big[592:], sheet.small[296:] = a, b
    ints = lambda v: struct.pack("<%dh" % len(v), *v)
    pal = np.rint(PAL).astype(int)
    out = chunk(22, 0, b"".join(struct.pack("<H", int(r) << 8 | int(g) << 4 | int(b)) for r, g, b in pal))
    out += chunk(47, 0, ints([N, OX, OY, ticks, cols, rows, *START, *TRADER, *FIRE_AT, *(v for b in BEETLES for v in b), len(objects), fringes]))
    out += chunk(40, 0, struct.pack("<%dH" % len(ground), *ground)) + chunk(41, 0, ints([v for o in objects for v in o]))
    out += chunk(42, 0, ints(index)) + chunk(43, 0, bytes(lists)) + chunk(44, 0, ints(big + small)) + chunk(46, 0, way.encode() + b"\0")
    out += chunk(8, 256, tiles.a[1:2048].tobytes()) + chunk(6, 0, tiles.a[2048:tiles.n].tobytes())
    out += chunk(5, 0, cells.tobytes()) + chunk(4, 32768, cellmap.astype("<u2").tobytes())
    out += chunk(1, 0, sheet.small.tobytes()) + chunk(0, 0, sheet.big.tobytes())
    out += chunk(16, 256, ram[256:].tobytes()) + chunk(17, 0, song) + chunk(255, 0, b"")
    dst = pathlib.Path(args[0]) if args else ROOT / "src/userland/drywell/drywell.dat"
    dst.write_bytes(align(out))
    print("%d bytes" % len(out))
    if prev:
        prev.mkdir(parents=True, exist_ok=True)
        rgb = (PAL * 17).astype(np.uint8)
        Image.fromarray(rgb[sheet.big]).save(prev / "page.png")
        Image.fromarray(rgb[sheet.small]).save(prev / "small.png")
        Image.fromarray(rgb[cardplay.sheet(list(tiles.a[:tiles.n]), 80)]).save(prev / "tiles.png")


if __name__ == "__main__":
    main()
