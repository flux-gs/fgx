#!/usr/bin/env python3
# SPDX-License-Identifier: BSD-2-Clause
# SPDX-FileCopyrightText: Copyright (c) 2026 flux and the FGX contributors
"""mkcairn -- cairn(1)'s two areas, their people and the sounds, one file.

    tools/mkcairn.py [-w music.wav] [-p previews] [out]

The areas, a ring of stones and the cave behind it, are Infinity Engine ones, as
GemRB's demo has them (vendor/gemrb-demo): a TIS of tiles with a palette each, a WED
that says where they go and what people walk behind, and a search map of where they
can walk.  tools/iefiles.py reads them.  Two
figures are BAMs from there.  The party, the husks, the panel and the sounds are made
here, the figures with mkdrywell.py's solids.

What becomes of an area:

  its colors  five of the card's 16 hues, fitted to it, in 15 shades each
  its place   blocks of 64x48, those of the panel, the first area and the second one after
              another but for the black ones, 20 to a band.  The bands are the card's page 1
              and then the stretches of its memory that nothing else uses
  in the file a block is four palettes of 16 colors, for 32x24 pixels each, and then the
              rows, two pixels to a byte, the left one low
  the walls   what is inside the WED's polygons, as sprites, to be put over whoever is
              behind them
  the paths   points that between them see all of the ground, and from each to each
              which is next.  Who goes somewhere he cannot see goes by those

src/userland/cairn/cairn.c describes the file.
"""
import io
import math
import multiprocessing
import pathlib
import struct
import sys

import numpy as np
from PIL import Image, ImageDraw

import cardplay
import iefiles
import mkdrywell as dw
import mkstarfall as sf
from cardplay import NOTE, chunk, noise
from mkdrywell import ball, box, drum, join, limb, lumps, turned

ROOT = pathlib.Path(__file__).resolve().parent.parent
FROM = ROOT / "vendor/gemrb-demo"
TAU = 2 * math.pi
BW, BH = 64, 48                         # a block
VIEW = 1280, 592
GW, GH = 16, 12                         # a place of the search map
BANDS = 15, 23, 29, 11, 10              # of 48 rows, where there is room for them: cairn.c

INK, STEEL, LEATHER, SKIN, RED, BLUE, GREEN, FIRE, BONE, MAGIC, VIOLET = 0, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15
LAND = range(1, 6)
STOPS = {
    INK: [(0, 0, 0), (90, 90, 90), (190, 190, 186)],
    STEEL: [(8, 12, 20), (96, 112, 128), (236, 246, 250)],
    LEATHER: [(18, 8, 2), (116, 72, 36), (226, 180, 122)],
    SKIN: [(44, 18, 10), (188, 122, 86), (255, 222, 186)],
    RED: [(28, 2, 4), (166, 34, 30), (255, 160, 130)],
    BLUE: [(6, 8, 34), (44, 76, 160), (166, 206, 250)],
    GREEN: [(4, 18, 6), (52, 112, 48), (180, 226, 140)],
    FIRE: [(56, 6, 0), (228, 80, 6), (255, 196, 50), (255, 255, 224)],
    BONE: [(24, 22, 18), (160, 148, 124), (255, 250, 230)],
    MAGIC: [(0, 16, 30), (0, 136, 168), (150, 250, 250), (240, 255, 255)],
    VIOLET: [(16, 4, 30), (104, 54, 140), (224, 176, 244)],
}


# ---------------------------------------------------------------- the area ---
def brighter(rgb):
    """As a screen in a lit room wants it."""
    a = rgb / 255.
    return 255 * np.clip(1.04 * a ** .94, 0, 1)


def lit(rgb):
    """The cave: half of it is darker than a tenth."""
    return 255 * np.clip(1.18 * (rgb / 255.) ** .72, 0, 1)


def ramps(rgb, n):
    """n hues of 16 shades for a picture: its pixels are sorted by color, whatever their
    brightness, and each kind's color is taken at each brightness."""
    p = rgb.reshape(-1, 3)[::23]
    lum = p @ np.array([.3, .59, .11])
    tint = (p - lum[:, None]) / (lum[:, None] + 24)
    ok = lum > 14
    at = np.quantile(tint[ok, 0] - tint[ok, 2], (np.arange(n) + .5) / n)
    mid = np.stack([tint[ok][np.argmin(np.abs(tint[ok, 0] - tint[ok, 2] - v))] for v in at])
    for _ in range(25):
        k = ((tint[:, None] - mid) ** 2).sum(-1).argmin(1)
        mid = np.stack([tint[ok & (k == j)].mean(0) if (ok & (k == j)).any() else mid[j] for j in range(n)])
    top = np.quantile(lum, .9995)
    out = []
    for j in range(n):
        l = np.arange(16) / 15 * top
        out.append(np.clip(l[:, None] + mid[j] * (l[:, None] + 24) * min(1, .92), 0, 255) * (l[:, None] > 0))
    return np.stack(out), top


def fit(rgb, pal, hues):
    """Palette indices for a picture, of some hues: the hue by its color over a few
    pixels, the shade dithered."""
    h, w, _ = rgb.shape
    lp = pal @ np.array([.3, .59, .11])
    lum = rgb @ np.array([.3, .59, .11])
    best, err = np.zeros((h, w), int), np.full((h, w), 1e9)
    b = np.tile(cardplay.BAYER, (h // 4 + 1, w // 4 + 1))[:h, :w]
    soft = np.asarray(Image.fromarray(np.clip(rgb, 0, 255).astype(np.uint8)).resize((w // 2, h // 2), Image.BOX).resize((w, h), Image.BILINEAR), float)
    for hu in hues:
        l = np.maximum.accumulate(lp[hu * 16:hu * 16 + 16])
        s = np.interp(lum, l + np.arange(16) * 1e-3, np.arange(16))
        k = np.clip(np.floor(s + b * .8 + .1), 1, 15).astype(int)
        near = np.clip(np.rint(np.interp(soft @ np.array([.3, .59, .11]), l + np.arange(16) * 1e-3, np.arange(16))), 1, 15).astype(int)
        e = ((pal[hu * 16 + near] - soft) ** 2).sum(-1)
        best = np.where(e < err, hu * 16 + k, best)
        err = np.minimum(err, e)
    return best.astype(np.uint8)


def pack(block, pal):
    """48 by 64 indices to 4 palettes and 48 rows of nibbles; and how far off that is."""
    keeps, rows, lost = b"", np.zeros((BH, BW), np.uint8), 0
    for y in (0, 24):
        for x in (0, 32):
            a = block[y:y + 24, x:x + 32]
            v, n = np.unique(a, return_counts=True)
            keep = list(v[np.argsort(-n)][:16 if len(v) <= 16 else 8])
            left = {c: m for c, m in zip(v, n) if c not in keep}
            while left and len(keep) < 16:      # not the commonest alone: spread as well
                far = max(left, key=lambda c: min(((pal[c] - pal[k]) ** 2).sum() for k in keep) * left[c])
                keep.append(far)
                del left[far]
            keep = np.array(sorted(keep) + [0] * (16 - len(keep)), np.uint8)
            to = np.zeros(256, np.uint8)
            for c in v:
                to[c] = ((pal[keep] - pal[c]) ** 2).sum(-1).argmin()
            rows[y:y + 24, x:x + 32] = to[a]
            lost += np.abs(pal[keep[to[a]]] - pal[a]).sum()
            keeps += keep.tobytes()
    return keeps + (rows[:, 0::2] | rows[:, 1::2] << 4).tobytes(), lost / block.size / 3


def packed(job):
    return pack(*job)


# --------------------------------------------------------------- the paths ---
def sees(free, x0, y0, x1, y1):
    """cairn.c's sees(): along the line, a place at a time."""
    dx, dy = abs(x1 - x0), abs(y1 - y0)
    sx, sy = 1 if x1 > x0 else -1, 1 if y1 > y0 else -1
    e = dx - dy
    while True:
        if not free[y0][x0]:
            return False
        if x0 == x1 and y0 == y1:
            return True
        f = 2 * e
        if f > -dy and f < dx:          # by a corner: neither side of it may be a wall
            if not free[y0][x0 + sx] or not free[y0 + sy][x0]:
                return False
        if f > -dy:
            e -= dy
            x0 += sx
        if f < dx:
            e += dx
            y0 += sy


def known(free, ground):
    global FREE, GROUND
    FREE, GROUND = free.tolist(), ground


def seen_from(p):
    return {q for q in GROUND if sees(FREE, p[1], p[0], q[1], q[0]) and sees(FREE, q[1], q[0], p[1], p[0])}


def paths(free, step=4):
    """(grid, points, next): grid says for each place of the ground the point that serves
    it, from 1, or 0 where one cannot be."""
    h, w = free.shape
    # What hangs together with the middle of it.
    seed = max(((int(free[max(0, y - 4):y + 5, max(0, x - 4):x + 5].sum()), y, x) for y in range(0, h, 3) for x in range(0, w, 3) if free[y, x]))[1:]
    seen, todo = {seed}, [seed]
    while todo:
        y, x = todo.pop()
        for j, i in ((y, x + 1), (y, x - 1), (y + 1, x), (y - 1, x)):
            if 0 <= j < h and 0 <= i < w and free[j, i] and (j, i) not in seen:
                seen.add((j, i))
                todo.append((j, i))
    free = np.array([[(y, x) in seen for x in range(w)] for y in range(h)])
    ground = sorted(seen)
    # Points a little off the walls, each time the one that sees the most yet unseen.
    roomy = [(y, x) for y, x in ground if y % step == 0 and x % step == 0 and free[max(0, y - 1):y + 2, max(0, x - 1):x + 2].all()]
    with multiprocessing.Pool(initializer=known, initargs=(free, ground)) as pool:
        view = dict(zip(roomy, pool.map(seen_from, roomy, chunksize=4)))
    # Those that hang together, by seeing each other; what no such point sees is left out.
    had, todo = set(), [max(roomy, key=lambda p: (len(view[p]), p))]
    while todo:
        p = todo.pop()
        if p not in had:
            had.add(p)
            todo += [q for q in roomy if q not in had and q in view[p]]
    roomy = [p for p in roomy if p in had]
    left, pts = set(ground), []
    while left:
        p = max(roomy, key=lambda p: (len(view[p] & left) * (1 if not pts or any(q in view[p] for q in pts) else .01), p))
        if not view[p] & left:
            break
        pts.append(p)
        left -= view[p]
    # Those that no other sees are joined to the rest by the fewest points between.
    while True:
        had, todo = {pts[0]}, [pts[0]]
        while todo:
            p = todo.pop()
            more = [q for q in pts if q not in had and q in view[p]]
            had.update(more)
            todo += more
        if len(had) == len(pts):
            break
        came, row = {p: None for p in had}, sorted(had)
        while not any(p in came for p in pts if p not in had):
            nxt = []
            for p in row:
                for q in roomy:
                    if q not in came and q in view[p]:
                        came[q] = p
                        nxt.append(q)
            row = nxt
        q = came[next(p for p in pts if p not in had and p in came)]
        while q not in had:
            pts.append(q)
            q = came[q]
    if step > 2 and len(left) > len(ground) // 50:
        return paths(free, step // 2)
    print("%d of %d places left out" % (len(left), len(ground)))
    n = len(pts)
    D = np.full((n, n), 1e9)
    go = np.tile(np.arange(n), (n, 1))
    far = lambda a, b: math.hypot((a[1] - b[1]) * GW, (a[0] - b[0]) * GH * 4 / 3)
    for a in range(n):
        for b in range(n):
            if a == b or pts[b] in view[pts[a]]:
                D[a, b] = far(pts[a], pts[b])
    for k in range(n):
        for a in range(n):
            for b in range(n):
                if D[a, k] + D[k, b] < D[a, b] - 1e-6:
                    D[a, b] = D[a, k] + D[k, b]
                    go[a, b] = go[a, k]
    assert D.max() < 1e8, "the points do not all reach each other"
    grid = np.zeros((h, w), np.uint8)
    for q in ground:
        if q not in left:
            grid[q] = 1 + min((k for k in range(n) if q in view[pts[k]]), key=lambda k: far(pts[k], q))
    return grid, pts, go


# ------------------------------------------------------------- the figures ---
# The light is the area's, from the right: its stones' shadows fall to the left.
dw.L = .62 * dw.R + .55 * dw.U - .60 * dw.F
dw.L = dw.L / np.linalg.norm(dw.L)
HEADS = [math.pi / 4 * k for k in range(1, 6)]          # down, down left, left, up left, up


def tipped(p, turn):
    """Fallen over backward by an angle."""
    c, s = math.cos(turn), math.sin(turn)
    x, z = p[..., 0], p[..., 2] - .04
    return np.stack([x * c - z * s, p[..., 1], x * s + z * c + .04], -1)


def hero(look, heading, act, t):
    """act: stand, walk, strike, fall; t from 0 to 1."""
    top, legs, hood = {"knight": (STEEL, BLUE, STEEL), "archer": (GREEN, LEATHER, LEATHER), "mage": (VIOLET, VIOLET, BONE)}[look]
    s, c = (math.sin(t * TAU), math.cos(t * TAU)) if act == "walk" else (0, 0)
    bob = .018 * math.cos(t * 2 * TAU) if act == "walk" else 0
    z = np.array([0, 0, bob])
    swing = 0
    if act == "strike":                 # up and back, over, and down in front
        swing = {"knight": -1.0 + 2.6 * t ** 1.3, "archer": 0, "mage": math.sin(t * math.pi)}[look]
    lean = .07 * math.sin(t * math.pi) if act == "strike" and look == "knight" else 0

    def solid(p):
        q = turned(p, heading)
        if act == "fall":
            q = tipped(q, -t * math.pi / 2 * .97)
        parts = []
        robe = look == "mage"
        for side, k, lift in ((1, s, c), (-1, -s, -c)):
            hip = np.array([lean, .065 * side, .42]) + z
            foot = np.array([.17 * k + (.10 * side * (act == "strike")), .075 * side, .05 + (.07 * max(0, lift) if act == "walk" else 0)])
            knee = (hip + foot) / 2 + np.array([.05 + .03 * max(0, lift), 0, .01])
            parts += [(limb(q, hip, knee, .064, .054), legs * 100 + 8), (limb(q, knee, foot, .052, .044), (STEEL if look == "knight" else LEATHER) * 100 + 8),
                      (limb(q, foot, foot + np.array([.08, 0, -.015]), .044, .034), (STEEL if look == "knight" else LEATHER) * 100 + 6)]
            hand = np.array([-.13 * k + .06, .20 * side, .48]) + z
            if look == "knight" and side == 1:
                hand = np.array([.15, .19, .58]) + z
            if look == "knight" and side == -1 and act == "strike":
                hand = np.array([.06 + .24 * math.sin(max(0, swing)), -.20 + .10 * max(0, swing), .76 + .16 * math.cos(swing) - .16 * max(0, swing)])
            elif look == "knight" and side == -1:
                hand = np.array([.10 - .08 * k, -.21, .50]) + z
            if look == "archer" and act == "strike":
                hand = np.array([.30, .03, .74]) if side == 1 else np.array([.24 - .30 * min(1, t * 1.7), -.03, .75]) if t < .7 else np.array([-.12, -.10, .78])
            elif look == "archer" and side == 1:
                hand = np.array([.13, .19, .52]) + z
            if look == "mage" and side == -1:
                hand = np.array([.17 + .08 * swing, -.17, .56 + .08 * swing]) + z
            if look == "mage" and side == 1 and act == "strike":
                hand = np.array([.10 + .18 * swing, .14, .58 + .26 * swing])
            shoulder = np.array([lean, .13 * side, .76]) + z
            elbow = (shoulder + hand) / 2 + np.array([-.05, .045 * side, -.05])
            sleeve = .056 if robe else .046
            parts += [(limb(q, shoulder, elbow, .054, sleeve), top * 100 + 10), (limb(q, elbow, hand, sleeve, .038 if not robe else .055), (top if look != "archer" else LEATHER) * 100 + 9),
                      (ball(q, hand, .038), (STEEL if look == "knight" else SKIN) * 100 + 11)]
            if side == -1:
                right = hand
            else:
                left = hand
        # The body: a tunic to the hips, or a robe to the ground that swings.
        length = .76 if robe else .34
        low = np.clip((.80 - (q[..., 2] - bob)) / length, 0, 1)
        wide = .118 + (.085 if robe else .025) * low
        mid, half = .81 - length / 2, length / 2
        body = np.maximum(np.hypot((q[..., 0] - lean + .05 * s * low * robe) / .78, q[..., 1]) - wide, np.abs(q[..., 2] - bob - mid) - half) * .75
        stripe = np.abs(q[..., 2] - bob - .53) < .018
        cloth = top * 100 + 9 + (1.5 * np.sin(np.arctan2(q[..., 1], q[..., 0]) * 9) * low if robe else 0)
        parts.append((body - .015, np.where(stripe, (FIRE if robe else LEATHER) * 100 + 9, cloth)))
        head = np.array([.015 + lean * 1.3, 0, .925]) + z
        parts.append((ball(q, head, (.078, .072, .088)), SKIN * 100 + 11))
        for side in (1, -1):            # eyes, under brows; and a nose
            parts += [(ball(q, head + np.array([.071, .027 * side, .010]), .0125), INK * 100 + 3),
                      (limb(q, head + np.array([.074, .012 * side, .030]), head + np.array([.066, .044 * side, .032]), .006), (BONE if robe else LEATHER) * 100 + 7)]
        parts.append((limb(q, head + np.array([.076, 0, .005]), head + np.array([.090, 0, -.024]), .009, .013), SKIN * 100 + 12))
        if look == "knight":            # a helm that is open in front, and a crest
            helm = np.maximum(ball(q, head + np.array([-.008, 0, .012]), (.098, .092, .105)), -box(q, head + np.array([.09, 0, -.018]), (.06, .058, .062)))
            parts += [(helm, STEEL * 100 + 11), (box(q, head + np.array([-.02, 0, .115]), (.085, .012, .035), .01), RED * 100 + 10)]
            shield = np.maximum(np.hypot(q[..., 1] - left[1] - .02, (q[..., 2] - left[2] + .02) * .84) - .155, np.abs(q[..., 0] - left[0] - .05) - .014)
            boss = np.hypot(q[..., 1] - left[1] - .02, (q[..., 2] - left[2] + .02) * .84)
            parts.append((shield, np.where(boss > .125, STEEL * 100 + 11, np.where((np.abs(q[..., 1] - left[1] - .02) < .025) | (np.abs(q[..., 2] - left[2]) < .025), BONE * 100 + 12, BLUE * 100 + 9))))
            a = swing if act == "strike" else .5
            way = np.array([math.sin(a), 0, math.cos(a)]) if act == "strike" else np.array([.55, 0, .75])
            way = way / np.linalg.norm(way)
            parts += [(limb(q, right - way * .06, right + way * .05, .020), LEATHER * 100 + 8), (limb(q, right + way * .06, right + way * .38, .022, .012), STEEL * 100 + 14),
                      (limb(q, right + way * .06 + np.array([0, .07, 0]), right + way * .06 - np.array([0, .07, 0]), .016), FIRE * 100 + 10)]
        elif look == "archer":          # a hood, a cloak, a bow
            cap = np.maximum(ball(q, head + np.array([-.025, 0, .015]), (.105, .098, .112)), -(ball(q, head + np.array([.085, 0, -.012]), .092)))
            parts.append((cap, GREEN * 100 + 7))
            down = np.clip((.82 - q[..., 2]) / .5, 0, 1)
            cloak = np.maximum(np.abs(np.hypot((q[..., 0] + .02) / .9, q[..., 1]) - .155 - .05 * down) - .010, np.maximum(q[..., 0] + .035 - .03 * s * down, np.abs(q[..., 2] - .57) - .25)) * .7
            parts += [(cloak, GREEN * 100 + 7), (limb(q, np.array([-.13, -.05, .92]), np.array([-.17, .07, .60]), .038), LEATHER * 100 + 9),
                      (limb(q, np.array([-.125, -.055, .92]), np.array([-.118, -.075, 1.02]), .024), BONE * 100 + 13)]
            bend = [left + np.array([-.13 * u * u * 1.2, 0, .30 * u]) for u in np.linspace(-1, 1, 7)]
            parts += [(limb(q, bend[k], bend[k + 1], .016), LEATHER * 100 + 11) for k in range(6)]
            nock = right if act == "strike" and t < .7 else (bend[0] + bend[-1]) / 2
            parts += [(limb(q, bend[0], nock, .005), BONE * 100 + 12), (limb(q, nock, bend[-1], .005), BONE * 100 + 12)]
            if act == "strike" and t < .7:
                parts.append((limb(q, right, left + np.array([.12, 0, 0]), .008), BONE * 100 + 13))
        else:                           # white hair and beard, a staff with a light in it
            parts += [(ball(q, head + np.array([-.045, 0, .035]), (.088, .086, .088)), BONE * 100 + 11), (limb(q, head + np.array([.055, 0, -.075]), head + np.array([.09, 0, -.25]), .042, .012), BONE * 100 + 12)]
            tilt = np.array([.10 + .12 * swing, 0, 1.0])
            tilt = tilt / np.linalg.norm(tilt)
            tip = right + tilt * .42
            parts += [(limb(q, right - tilt * .52, tip, .017), LEATHER * 100 + 10), (ball(q, tip + tilt * .04, .045 + .035 * abs(swing)), MAGIC * 100 + 50 + 12 + 3 * abs(swing))]
        return join(*parts)
    return solid


def husk(heading, act, t):
    """What the stones wake: rocks that hang together, and a light inside."""
    s, c = (math.sin(t * TAU), math.cos(t * TAU)) if act == "walk" else (0, 0)
    up = math.sin(t * math.pi) if act == "strike" else 0

    def solid(p):
        q = turned(p, heading)
        grow = 1.0
        if act == "fall":               # it comes apart
            q = tipped(q, -t * 1.1)
            grow = 1 - .35 * t
        rough = .016 * lumps(q, 17, 3)
        parts = []
        for side, k, lift in ((1, s, c), (-1, -s, -c)):
            hip, foot = np.array([-.02, .10 * side, .36]), np.array([.16 * k, .12 * side, .07 + .07 * max(0, lift) * (act == "walk")])
            parts += [(limb(q, hip, foot, .085, .095), LAND[1] * 100 + 8)]
            hand = np.array([.12 - .14 * k, .30 * side, .22])
            if act == "strike":
                hand = np.array([.12 + .26 * up, (.30 - .12 * up) * side, .22 + .95 * up * (1 - .6 * t)])
            shoulder = np.array([.02, .21 * side, .74])
            elbow = (shoulder + hand) / 2 + np.array([-.04, .07 * side, 0])
            parts += [(ball(q, shoulder, .115), LAND[0] * 100 + 9), (limb(q, shoulder, elbow, .06, .07), LAND[1] * 100 + 8), (limb(q, elbow, hand, .075, .10), LAND[0] * 100 + 9)]
        parts += [(ball(q, np.array([0, 0, .60]), (.17, .21, .22)), LAND[0] * 100 + 9), (ball(q, np.array([-.05, .04, .83]), (.14, .17, .12)), LAND[1] * 100 + 10),
                  (ball(q, np.array([.10, 0, .90]), (.095, .09, .10)), LAND[0] * 100 + 10)]
        d, m = join(*parts)
        d = (d + rough) * .8 + (1 - grow) * .10
        crack = np.abs(np.sin(q[..., 1] * 15 + 2.2 * np.sin(q[..., 2] * 13)) + .3 * np.sin(q[..., 2] * 31)) < .10
        m = np.where(crack & (q[..., 0] > .05) & (q[..., 2] > .42) & (q[..., 2] < .80), FIRE * 100 + 50 + 9 * (1 - (t if act == "fall" else 0)) + 2, m)
        eyes = np.minimum(ball(q, np.array([.185, .036, .915]), .020), ball(q, np.array([.185, -.036, .915]), .020))
        m = np.where(eyes < d, FIRE * 100 + 50 + 14 * (1 - (t if act == "fall" else 0)) + 1, m)
        return np.minimum(d, eyes), m
    return solid


BOX = 96, 96, 48, 76                    # drawn in this, with its feet there


def job(a):
    if a[0] == "face":
        return dw.draw(hero(a[1], math.pi / 4 * 1.25, "stand", 0), 80, 96, 40, 236, ground=False, scale=3.5)[0]
    if a[0] == "husk":
        return dw.draw(husk(HEADS[a[1]], *a[2:]), *BOX, ground=False, scale=.84)[0]
    return dw.draw(hero(a[0], HEADS[a[1]], *a[2:]), *BOX, ground=False, scale=.80)[0]


class Sprites:
    """Tiles, and for each picture which are its: a first tile, a size, and where its
    corner is from the feet."""

    def __init__(self):
        self.tiles, self.pics, self.had = [np.zeros((16, 16), np.uint8)], [], {}

    def add(self, a, ax, ay):
        ys, xs = np.nonzero(a.any(1))[0], np.nonzero(a.any(0))[0]
        x, y, w, h = xs[0], ys[0], xs[-1] + 1 - xs[0], ys[-1] + 1 - ys[0]
        if h > 64:                      # the point of a sword held up: a sprite has 64 rows
            assert h <= 72, h
            y, h = y + h - 64, 64
        tw, th = -(-w // 16), -(-h // 16)
        assert tw <= 4, w
        b = np.zeros((th * 16, tw * 16), np.uint8)
        b[:h, :w] = a[y:y + h, x:x + w]
        key = b.tobytes() + bytes((tw, th))
        if key not in self.had:
            if len(self.tiles) <= 2048 < len(self.tiles) + tw * th:     # not across the two halves
                self.tiles += [self.tiles[0]] * (2048 - len(self.tiles))
            self.had[key] = len(self.tiles)
            self.tiles += [b[r * 16:r * 16 + 16, c * 16:c * 16 + 16] for r in range(th) for c in range(tw)]
        self.pics.append((self.had[key], tw - 1 | (th - 1) << 2, int(x) - ax, int(y) - ay, tw * 16))
        return len(self.pics) - 1


def recolored(bam, hues, drop=(0, 1)):
    """A BAM's frames in the card's hues.  Its palette's entries from 4 to 87 are seven
    materials of 12 shades: metal, two cloths, skin, leather, armor, hair."""
    lum = bam.pal.astype(float) @ np.array([.3, .59, .11])
    to = np.zeros(256, np.uint8)
    for g in range(7):
        at = np.arange(4 + g * 12, 16 + g * 12)
        for rank, k in enumerate(at[np.argsort(lum[at])]):
            to[k] = hues[g] * 16 + 2 + rank
    for k in range(88, 256):            # mixtures of those: whichever is nearest
        near = 4 + ((bam.pal[4:88].astype(int) - bam.pal[k].astype(int)) ** 2).sum(-1).argmin()
        to[k] = to[near]
    for k in drop:
        to[k] = 0
    return [(to[a], x, y) for a, x, y in bam.frames]


# ---------------------------------------------------------- lights and marks ---
def ring(w, h, hue, tone, thick=1.6, broken=False):
    y, x = np.mgrid[0:h, 0:w] + .5
    r = np.hypot((x - w / 2) / (w / 2 - 1), (y - h / 2) / (h / 2 - 1))
    e = np.abs(r - .93) * h / 2 < thick / 2
    if broken:
        e &= np.sin(np.arctan2(y - h / 2, x - w / 2) * 4) > -.3
    return np.where(e, hue * 16 + tone, 0).astype(np.uint8)


def number(text, hue):
    """Damage, in figures, with a dark edge."""
    rows = {"0": "699bd996", "1": "26222227", "2": "6911248f", "3": "69121196", "4": "1359f111", "5": "f8e11196", "6": "68e99996", "7": "f1122444", "8": "69969996", "9": "69999716"}
    ink = np.zeros((9, 16), bool)
    x0 = 8 - 3 * len(text)
    for n, ch in enumerate(text):
        for y, r in enumerate(rows[ch]):
            for x in range(4):
                if int(r, 16) >> (3 - x) & 1:
                    ink[1 + y, x0 + n * 6 + x + 1] = True
    ink = np.pad(np.repeat(np.repeat(ink, 2, 0), 2, 1), ((0, 2), (0, 0)))
    edge = np.zeros_like(ink)
    for dy in (-1, 0, 1):
        for dx in (-1, 0, 1):
            edge |= np.roll(np.roll(ink, dy, 0), dx, 1)
    return np.where(ink, hue * 16 + 13, np.where(edge, INK * 16 + 1, 0)).astype(np.uint8)


def pointers():
    """A gauntlet's place is an arrow; and a sword, over what can be struck."""
    out = []
    for kind in ("arrow", "sword"):
        im = Image.new("L", (128, 128))
        d = ImageDraw.Draw(im)
        if kind == "arrow":
            d.polygon([(4, 4), (4, 84), (24, 66), (40, 104), (56, 97), (40, 60), (68, 58)], fill=255)
        else:
            d.polygon([(4, 4), (22, 8), (86, 72), (74, 84), (8, 22)], fill=255)
            d.line([(60, 98), (98, 60)], fill=255, width=11)
            d.line([(84, 84), (116, 116)], fill=255, width=13)
        a = np.asarray(im.resize((32, 32), Image.BOX), float) / 255
        s = a > .5
        edge = np.zeros_like(s)
        for dy in (-1, 0, 1):
            for dx in (-1, 0, 1):
                edge |= np.roll(np.roll(s, dy, 0), dx, 1)
        y, x = np.mgrid[0:32, 0:32]
        tone = np.clip(14 - (x + y) // 8, 7, 15) if kind == "arrow" else np.where(np.abs(x - y) < 2, 15, 10)
        out.append(np.where(s, (BONE if kind == "arrow" else STEEL) * 16 + tone, np.where(edge, INK * 16 + 1, 0)).astype(np.uint8))
    return out


def panel(faces):
    """The 128 rows below the area: carved stone, three portraits, two dark insets."""
    w, h = 1280, 128
    y, x = np.mgrid[0:h, 0:w]
    n = noise(h, w, 24, 3) * .5 + noise(h, w, 6, 4) * .3 + noise(h, w, 2, 5) * .2
    lev = 6 + 5 * (n - .5)
    hue = np.full((h, w), LAND[1])
    lev = np.where(y < 3, 12, np.where(y < 6, 3, np.where(y > 124, 2, lev)))
    z = np.abs(x % 48 - 24) // 4        # a border of angles, cut in
    lev = np.where((y == 9 + z) | (y == 10 + z), 2.5, np.where(y == 11 + z, 10, lev))

    def inset(x0, y0, x1, y1, hu, tone):
        nonlocal lev, hue
        r = (x >= x0 - 3) & (x < x1 + 3) & (y >= y0 - 3) & (y < y1 + 3)
        lev = np.where(r, np.where((x < x0) | (y < y0), 1.5, 11), lev)
        i = (x >= x0) & (x < x1) & (y >= y0) & (y < y1)
        lev, hue = np.where(i, tone, lev), np.where(i, hu, hue)
    inset(316, 12, 1044, 116, LAND[0], 1.0)
    inset(1064, 12, 1264, 116, LAND[0], 1.0)
    for k in range(3):
        inset(20 + 96 * k, 12, 100 + 96 * k, 108, BLUE if k == 0 else GREEN if k == 1 else VIOLET, 2 + (y - 12) / 22)
        inset(20 + 96 * k, 114, 100 + 96 * k, 120, LAND[0], 1.0)
    a = cardplay.shade(lev, hue, np.ones((h, w), bool), .5)
    for k, f in enumerate(faces):
        b = a[12:108, 20 + 96 * k:100 + 96 * k]
        b[:] = np.where(f, f, b)
    return a


# --------------------------------------------------------------- the sounds ---
S_CLANG, S_THUD = 0x60, 0x70
CHORD = {"Dm": (38, 50, 57, 65), "Bb": (34, 46, 58, 65), "Gm": (31, 43, 58, 62), "A": (33, 45, 57, 64), "F": (29, 41, 57, 60), "C": (36, 48, 55, 64), "Eb": (39, 51, 55, 63)}
SONG = "Dm Dm Bb Bb Gm Gm A A Dm Dm F C Bb Gm A Dm".split()
TUNE = {2: [(0, 10, 65), (10, 6, 64)], 3: [(0, 14, 62)], 4: [(0, 6, 58), (6, 4, 60), (10, 6, 62)], 5: [(0, 14, 55)], 6: [(0, 8, 57), (8, 8, 61)], 7: [(0, 15, 64)],
        8: [(0, 6, 69), (6, 4, 67), (10, 6, 65)], 9: [(0, 14, 62)], 10: [(0, 6, 60), (6, 10, 65)], 11: [(0, 6, 67), (6, 10, 64)], 12: [(0, 6, 65), (6, 4, 62), (10, 6, 58)], 13: [(0, 14, 62)], 14: [(0, 8, 61), (8, 8, 57)], 15: [(0, 15, 62)]}
BAR = 208


def music():
    ticks = BAR * len(SONG)
    d = cardplay.Doc(ticks)
    ram = sf.instruments()
    t = np.arange(4096) / cardplay.RATE
    r = np.random.default_rng(4)
    clang = sum(np.sin(TAU * f * t + k) * np.exp(-t * (14 + 5 * k)) for k, f in enumerate((1130, 1710, 2590, 3370, 4460))) / 3 + r.normal(0, .5, 4096) * np.exp(-t * 160)
    thud = np.sin(TAU * (70 * t + 3 * (1 - np.exp(-t * 40)))) * np.exp(-t * 16) + r.normal(0, .4, 4096) * np.exp(-t * 70)
    for page, a in ((S_CLANG, clang), (S_THUD, thud)):
        ram[page * 256:page * 256 + 4096] = np.clip(128 + 126 * np.tanh(a) * np.linspace(1, 0, 4096) ** .2, 1, 255)
        ram[page * 256 + 4088:page * 256 + 4096] = 128
    PAD, HARP, LEAD, LECHO, WIND, DRUM = range(2, 10), range(10, 14), (14, 15), 16, 17, (18, 19)
    for k, o in enumerate(PAD):
        d.start(o, sf.W_SOFT if k < 4 else sf.W_SAW, 0, k & 1)
    for k, o in enumerate(HARP):
        d.start(o, sf.W_BELL, 0, k & 1)
    for k, o in enumerate(LEAD):
        d.start(o, sf.W_SOFT, 0, k)
    d.start(LECHO, sf.W_SOFT, 0, 1)
    d.start(WIND, sf.S_WIND, 0x36, 0)
    for k, o in enumerate(DRUM):
        d.start(o, sf.S_KICK, 0x24, k)
    for o in (*PAD, *HARP, *LEAD, LECHO, WIND):
        d.free(o)
    q16 = BAR // 16
    for b, name in enumerate(SONG):
        t0, c = b * BAR, CHORD[name]
        for k, o in enumerate(PAD):
            d.tune(t0, o, NOTE(c[k // 2]) * (1.003 if k & 1 else .997))
            for u in range(0, BAR, 8):
                d.vol(t0 + u, o, (62 if k < 4 else 26) * min(1, (u + 16) / 70) * min(1, (BAR - u + 16) / 60))
        for n, (q, note) in enumerate(((0, c[1] + 12), (4, c[2]), (7, c[3]), (10, c[2] + 12), (13, c[3]))):
            o = HARP[(n + b) % 4]
            d.tune(t0 + q * q16, o, NOTE(note))
            for u in range(0, 66, 3):
                d.vol(t0 + q * q16 + u, o, 92 * math.exp(-u / 20) * min(1, (66 - u) / 9))
        for u in range(0, BAR, 6):
            v = t0 + u
            d.vol(v, WIND, 34 + 20 * math.sin(v * TAU / ticks * 5) + 12 * math.sin(v * TAU / ticks * 13))
            if u % 12 == 0:
                f = int(300 + 90 * math.sin(v * TAU / ticks * 7) + 50 * math.sin(v * TAU / ticks * 17))
                d.set(v, WIND, f & 255)
                d.set(v, 0x20 + WIND, f >> 8)
        for q, v in ((0, 150), (3, 70), (8, 120)):
            for o in DRUM:
                d.hit(t0 + q * q16, o, v, 300)
        for q, ln, note in TUNE.get(b, ()):
            dur = ln * q16
            for i, (o, lag, g) in enumerate(((LEAD[0], 0, 1), (LEAD[1], 0, 1), (LECHO, 26, .55))):
                for u in range(0, dur, 4):
                    at = min(ticks - 3, t0 + q * q16 + lag + u)
                    d.tune(at, o, NOTE(note) * (1.003 if i == 1 else .997) * (1 + .007 * math.sin(at / 60 * TAU * 4.8) * min(1, max(0, u - 20) / 30)))
                    d.vol(at, o, 96 * g * min(1, (u + 4) / 18) * min(1, (dur - u) / 18))
                d.vol(min(ticks - 2, t0 + q * q16 + lag + dur), o, 0)
    return ram, d.stream(), ticks


# ----------------------------------------------------------------- the file ---
def squeezed(data):
    """Runs of zeros by their length: 0 to 127, so many bytes and one more as they are;
    128 to 255, so many less 127 zeros."""
    out, lit, k, n = bytearray(), bytearray(), 0, len(data)
    a = np.frombuffer(data, np.uint8)
    nz = np.flatnonzero(a)
    after = np.searchsorted(nz, np.arange(n))

    def flush():
        while lit:
            part = lit[:128]
            out.append(len(part) - 1)
            out.extend(part)
            del lit[:128]
    while k < n:
        if a[k]:
            lit.append(a[k])
            k += 1
            continue
        end = int(nz[after[k]]) if after[k] < len(nz) else n
        if end - k < 3:
            lit.extend(data[k:end])
        else:
            flush()
            for m in range(end - k, 0, -128):
                out.append(127 + min(m, 128))
        k = end
    flush()
    return bytes(out)


# Each area: its files' name, the rows left out at its top (rock), its size in blocks,
# how bright it is made, and where the view begins.
AREAS = [("ar0100", 144, (25, 21), brighter, (192, 288)), ("ar0110", 0, (41, 41), lit, (1120, 1376))]
HERO = [("stand", 1), ("walk", 8), ("strike", 5)]
HUSK = [("stand", 1), ("walk", 6), ("strike", 5)]
FALL = 4


def area(load, name, top, size, bright, cam):
    """One of them: its picture in the card's colors, and the ways in it."""
    wed = iefiles.Wed(load(name + ".wed"))
    raw = wed.picture(iefiles.tis(load(name + ".tis"))).astype(float)
    W, H = size[0] * BW, size[1] * BH
    assert raw.shape[1] == W and raw.shape[0] - top - H in range(BH), raw.shape
    raw = raw[top:top + H]
    rgb = bright(raw)
    land, _ = ramps(rgb, len(LAND))
    pal16 = cardplay.palette(STOPS)     # 0 to 15 each
    for k, hu in enumerate(LAND):
        pal16[hu * 16:hu * 16 + 16] = np.rint(land[k] / 17)
    pic = fit(rgb, pal16 * 17., LAND)
    pic[raw.max(-1) < 7] = 0            # what is black stays so
    # What the walls hide.
    walls = []
    for flags, high, pts in wed.walls:
        im = Image.new("L", (W, H))
        pts = [(x, y - top) for x, y in pts]
        ImageDraw.Draw(im).polygon(pts, fill=255)
        walls.append((max(p[1] for p in pts), np.where(np.asarray(im) > 0, pic, 0).astype(np.uint8)))
    # Where one can walk.
    free = ~np.isin(np.asarray(Image.open(io.BytesIO(load(name + "sr.bmp")))), (0, 8, 10, 12, 13))
    free = free[top // GH:(top + H) // GH, :W // GW].copy()
    free[:3] = free[-1:] = free[:, :1] = free[:, -1:] = False
    grid, pts, go = paths(free)
    print("%s %dx%d, %d walls, %d points" % (name, W, H, len(walls), len(pts)))
    assert cam[0] % BW == 0 or name != "ar0100"
    return dict(w=W, h=H, size=size, cam=cam, pal=pal16, pic=pic, walls=walls, grid=grid, pts=pts, go=go)


def main():
    args, wav, prev = sys.argv[1:], None, None
    while args and args[0] in ("-w", "-p"):
        if args[0] == "-w":
            wav = args[1]
        else:
            prev = pathlib.Path(args[1])
        args = args[2:]
    files = {p.name.lower(): p for p in FROM.iterdir()}
    load = lambda name: files[name.lower()].read_bytes()
    got = [area(load, *a) for a in AREAS]
    pal = got[0]["pal"] * 17.

    # Who there is.
    jobs, looks = [], ("knight", "archer", "mage")
    for look, acts in [(l, HERO) for l in looks] + [("husk", HUSK)]:
        jobs += [(look, d, act, (k / n if act == "walk" else k / max(1, n - 1))) for d in range(5) for act, n in acts for k in range(n)]
        jobs += [(look, 2, "fall", (k + 1) / FALL) for k in range(FALL)]
    jobs += [("face", l) for l in looks]
    with multiprocessing.Pool() as pool:
        done = dict(zip(jobs, pool.map(job, jobs, chunksize=2)))
    sp = Sprites()
    base = []
    for look in (*looks, "husk"):
        base.append(len(sp.pics))
        for j in jobs:
            if j[0] == look:
                sp.add(done[j], BOX[2], BOX[3])
    # The riddler stands, and turns to whoever speaks; the rabbits go about.
    people = recolored(iefiles.Bam(load("CHMB1G17.BAM")), (FIRE, INK, BLUE, SKIN, LEATHER, BLUE, BONE))
    cyc = iefiles.Bam(load("CHMB1G17.BAM")).cycles
    base.append(len(sp.pics))
    for d in range(5):
        c = cyc[63 + 2 * d]
        for k in range(4):
            sp.add(*people[c[k * len(c) // 4]])
    rab = iefiles.Bam(load("rabbG11.bam"))
    a = rab.pal.astype(float)
    mine = np.array([hu * 16 + k for hu in (LEATHER, BONE, INK) for k in range(1, 16)])
    to = mine[((np.clip(brighter(a) * 1.5, 0, 255)[:, None] - pal[mine]) ** 2).sum(-1).argmin(1)].astype(np.uint8)
    to[[0, 1]] = 0
    base.append(len(sp.pics))
    for d in range(5):
        c = rab.cycles[2 * d]
        for k in range(6):
            f, x, y = rab.frames[c[k * len(c) // 6]]
            sp.add(to[f], x, y)
    # The walls: how far down each reaches, its place, and its pictures.
    for g in got:
      fronts = g["fronts"] = []
      for deep, a in sorted(g["walls"], key=lambda w: -w[0]):         # the nearest first
        ys, xs = np.nonzero(a.any(1))[0], np.nonzero(a.any(0))[0]
        for y in range(ys[0], ys[-1] + 1, 64):
            for x in range(xs[0], xs[-1] + 1, 64):
                b = a[y:y + 64, x:x + 64]
                if b.any():
                    fronts += [deep, x, y, sp.add(b, 0, 0)]
    # Marks and lights.
    base.append(len(sp.pics))
    oval = lambda w, h: np.where(np.hypot(*np.meshgrid((np.arange(w) + .5) / w * 2 - 1, (np.arange(h) + .5) / h * 2 - 1)) < .97, INK * 16 + 1, 0).astype(np.uint8)
    for a in (oval(30, 13), ring(34, 18, GREEN, 13), ring(34, 18, RED, 12), ring(34, 18, MAGIC, 13), ring(26, 14, GREEN, 15, 1.6, True), ring(18, 10, GREEN, 15, 1.6, True), oval(16, 7)):
        sp.add(a, a.shape[1] // 2, a.shape[0] // 2)
    for k in range(4):                  # an arrow, by its slope: flat, a little down, half, down; the rest are turned
        im = Image.new("L", (32, 32))
        v = math.pi / 6 * k
        ImageDraw.Draw(im).line([(16 - 11 * math.cos(v), 16 - 11 * math.sin(v)), (16 + 11 * math.cos(v), 16 + 11 * math.sin(v))], fill=255, width=2)
        sp.add(np.where(np.asarray(im) > 0, BONE * 16 + 13, 0).astype(np.uint8), 16, 16)
    for k in range(3):                  # the mage's dart
        sp.add(cardplay.glow(24, 24, MAGIC, .9 + .25 * k, 15), 12, 12)
    for k in range(6):                  # and his fire
        sp.add(cardplay.glow(64, 64, FIRE, 1.0 + .28 * k, 15 - 2 * (k > 3) - 3 * (k > 4), seed=k + 1), 32, 40)
    for k in range(3):
        sp.add(cardplay.glow(20, 14, FIRE if k < 2 else BONE, 1.1 + .5 * k, 13), 10, 8)
    for v in range(1, 25):
        a = number(str(v), RED)
        sp.add(a, a.shape[1] // 2, 8)
    for v in range(1, 13):
        a = number(str(v), GREEN)
        sp.add(a, a.shape[1] // 2, 8)
    n = len(sp.tiles)
    print("%d pictures, %d tiles; bases %s" % (len(sp.pics), n, base))
    assert n <= 4096 and len(sp.pics) < 640

    ram, song, ticks = music()
    if wav:
        cardplay.write_wav(wav, ram, song, ticks)
    low = panel([done[("face", l)] for l in looks])
    # The blocks, and which each place of an area has, or -1 for black.  The panel's are the
    # first, with 16 black rows above it.
    low = np.vstack([np.zeros((16, 1280), np.uint8), low])
    store = [(low[r * BH:r * BH + BH, c * BW:c * BW + BW], pal) for r in range(3) for c in range(20)]
    ends = []
    for g in got:
        g["where"] = []
        for r in range(g["size"][1]):
            for c in range(g["size"][0]):
                b = g["pic"][r * BH:r * BH + BH, c * BW:c * BW + BW]
                g["where"].append(len(store) if b.any() else -1)
                if b.any():
                    store.append((b, g["pal"] * 17.))
        ends.append(len(store))
    with multiprocessing.Pool() as pool:
        raw = pool.map(packed, store, chunksize=8)
    print("%d blocks for %d; 16 colors for 32x24 pixels cost %.1f of 255" % (len(store), sum(BANDS) * 20, sum(r[1] for r in raw) / len(raw)))
    assert len(store) <= sum(BANDS) * 20
    raw = b"".join(r[0] for r in raw)
    ints = lambda v: struct.pack("<%dh" % len(v), *v)
    out = b""
    for n, g in enumerate(got):
        grid = g["grid"]
        out += chunk(22, n, b"".join(struct.pack("<H", int(r) << 8 | int(g_) << 4 | int(b)) for r, g_, b in g["pal"]))
        out += chunk(47, n, ints([g["w"], g["h"], *g["cam"], grid.shape[1], grid.shape[0], len(g["pts"]), len(g["fronts"]) // 4, *g["size"], ends[n], ticks, *base]))
        out += chunk(50, n, grid.tobytes()) + chunk(51, n, ints([v for y, x in g["pts"] for v in (x * GW + GW // 2, y * GH + GH // 2)]))
        out += chunk(52, n, g["go"].astype(np.uint8).tobytes()) + chunk(53, n, ints(g["where"]))
        out += chunk(57, n, ints([int(v) for v in g["fronts"]]))
    out += chunk(54, 0, b"".join(struct.pack("<HBbbB", t, s, x, y, w) for t, s, x, y, w in sp.pics))
    out += chunk(56, 0, b"".join(p.tobytes() for p in pointers()))
    out += chunk(16, 256, ram[256:].tobytes()) + chunk(17, 0, song)
    tiles = np.stack(sp.tiles).tobytes()
    for k in range(0, len(tiles), 4096):        # each 4K by itself
        out += chunk(55, k, squeezed(tiles[k:k + 4096]))
    out += chunk(60, 0, raw)            # the last: the second area's are read while the first is played
    print("%d bytes" % len(out))
    dst = pathlib.Path(args[0]) if args else ROOT / "src/userland/cairn/cairn.dat"
    dst.parent.mkdir(exist_ok=True)
    dst.write_bytes(out)
    if prev:
        prev.mkdir(parents=True, exist_ok=True)
        see = pal.astype(np.uint8)
        for n, g in enumerate(got):
            big = Image.fromarray((g["pal"] * 17).astype(np.uint8)[g["pic"]])
            big.save(prev / ("area%d.png" % n))
            d = ImageDraw.Draw(big)
            for (y, x) in g["pts"]:
                d.ellipse([x * GW, y * GH, x * GW + 14, y * GH + 11], outline=(255, 255, 0), width=3)
            for y, x in zip(*np.nonzero(g["grid"] == 0)):
                d.point([(x * GW + 8, y * GH + 6), (x * GW + 9, y * GH + 6)], fill=(255, 0, 0))
            big.save(prev / ("paths%d.png" % n))
        sheet = np.full((900, 1600), LAND[2] * 16 + 6, np.uint8)
        x = y = 0
        for t, s, _, _, w in sp.pics:
            tw, th = (s & 3) + 1, (s >> 2) + 1
            if x + tw * 16 > 1600:
                x, y = 0, y + 66
            for j in range(tw * th):
                b = sheet[y + j // tw * 16:y + j // tw * 16 + 16, x + j % tw * 16:x + j % tw * 16 + 16]
                if b.shape == (16, 16):
                    b[:] = np.where(sp.tiles[t + j], sp.tiles[t + j], b)
            x += tw * 16 + 2
        Image.fromarray(see[sheet]).save(prev / "people.png")
        Image.fromarray(see[np.arange(256).reshape(16, 16)]).resize((512, 512), 0).save(prev / "palette.png")


if __name__ == "__main__":
    main()
