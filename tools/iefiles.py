#!/usr/bin/env python3
# SPDX-License-Identifier: BSD-2-Clause
# SPDX-FileCopyrightText: Copyright (c) 2026 flux and the FGX contributors
"""iefiles -- the Infinity Engine's pictures, as numpy arrays: TIS and WED (an area),
BAM (whatever moves).  From the IESDP's descriptions, https://iesdp.bgforge.net, and
GemRB's importers (gemrb/plugins/{TIS,WED,BAM}Importer) for what those leave open.
"""
import struct
import zlib

import numpy as np


def tis(data):
    """The tiles of a TIS with palettes: n by 64 by 64 by 3, 0 to 255."""
    at = 24 if data[:4] == b"TIS " else 0
    n = (len(data) - at) // 5120
    a = np.frombuffer(data, np.uint8, n * 5120, at).reshape(n, 5120)
    pal = a[:, :1024].reshape(n, 256, 4)[:, :, 2::-1]
    return np.stack([pal[k][a[k, 1024:]] for k in range(n)]).reshape(n, 64, 64, 3)


class Wed:
    """Which tile is where, and the polygons of what people go behind."""

    def __init__(self, data):
        assert data[:8] == b"WED V1.3"
        nover, ndoor, over, second, doors, _ = struct.unpack_from("<6I", data, 8)
        npoly, polys, verts, groups, _ = struct.unpack_from("<5I", data, second)
        self.w, self.h = struct.unpack_from("<2H", data, over)
        name, _, tilemap, lookup = struct.unpack_from("<8sIII", data, over + 4)
        self.tis = name.rstrip(b"\0").decode().lower()
        self.tiles = np.zeros((self.h, self.w), int)
        for k in range(self.w * self.h):
            first = struct.unpack_from("<H", data, tilemap + 10 * k)[0]
            self.tiles[k // self.w, k % self.w] = struct.unpack_from("<H", data, lookup + 2 * first)[0]
        self.walls = []                 # flags, height, points
        for k in range(npoly):
            first, n, flags, high = struct.unpack_from("<IIBB", data, polys + 18 * k)
            self.walls.append((flags, high, [struct.unpack_from("<2h", data, verts + 4 * (first + j))
                                             for j in range(n)]))

    def picture(self, tiles):
        return tiles[self.tiles].transpose(0, 2, 1, 3, 4).reshape(self.h * 64, self.w * 64, 3)


class Bam:
    """frames: (picture of palette indices, x and y of the feet in it); cycles: lists of
    frames; pal: 256 by 3; clear: the index that is not seen."""

    def __init__(self, data):
        if data[:4] == b"BAMC":
            data = zlib.decompress(data[12:])
        assert data[:8] == b"BAM V1  "
        nframe, ncycle, self.clear, frames, pal, lookup = struct.unpack_from("<HBBIII", data, 8)
        p = np.frombuffer(data, np.uint8, 1024, pal).reshape(256, 4)
        self.pal = p[:, 2::-1].copy()
        self.frames = []
        for k in range(nframe):
            w, h, x, y, at = struct.unpack_from("<HHhhI", data, frames + 12 * k)
            plain, at, n = at >> 31, at & 0x7FFFFFFF, w * h
            if plain:
                a = np.frombuffer(data, np.uint8, n, at)
            else:
                a, j = bytearray(), at
                while len(a) < n:
                    c = data[j]
                    j += 1
                    if c == self.clear:
                        a += bytes([c]) * (data[j] + 1)
                        j += 1
                    else:
                        a.append(c)
                a = np.frombuffer(bytes(a[:n]), np.uint8)
            self.frames.append((a.reshape(h, w), x, y))
        self.cycles = []
        for k in range(ncycle):
            n, first = struct.unpack_from("<2H", data, frames + 12 * nframe + 4 * k)
            self.cycles.append([struct.unpack_from("<H", data, lookup + 2 * (first + j))[0] for j in range(n)])
