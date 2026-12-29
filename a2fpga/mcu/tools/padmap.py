#!/usr/bin/env python3
# SPDX-License-Identifier: MIT
"""padmap.py gamecontrollerdb.txt -- core/padmap.c, the maps that the card has of its own.

From SDL's database of game controllers, https://github.com/mdqinc/SDL_GameControllerDB: its
entries for Linux and a USB cable.  Linux gives buttons and axes the numbers that
core/hidpad.c gives them, but for the makers whose controllers have a driver of their own
there; what those need stands in OWN.  An Xbox's is known by its interface and is not here.

    curl -O https://raw.githubusercontent.com/mdqinc/SDL_GameControllerDB/<commit>/gamecontrollerdb.txt
    tools/padmap.py gamecontrollerdb.txt <commit> > core/padmap.c
"""
import re, sys

PLACES = ("dpup dpdown dpleft dpright a b x y leftshoulder rightshoulder lefttrigger righttrigger "
          "back start leftstick rightstick guide touchpad misc1").split()
STICKS = ["leftx", "lefty", "rightx", "righty"]
SIZE = len(PLACES) + 2 * len(STICKS)
# Sony, Nintendo, Valve, and Google's Stadia: numbers of their own drivers, or no plain HID.
DRIVEN = {0x054c, 0x057e, 0x28de}
DS4 = ("a:b1,b:b2,x:b0,y:b3,leftshoulder:b4,rightshoulder:b5,back:b8,start:b9,leftstick:b10,rightstick:b11,"
       "guide:b12,touchpad:b13,lefttrigger:a3,righttrigger:a4,leftx:a0,lefty:a1,rightx:a2,righty:a5,"
       "dpup:h0.1,dpright:h0.2,dpdown:h0.4,dpleft:h0.8")
OWN = {(0x054c, p): DS4 for p in (0x05c4, 0x09cc)}      # the PlayStation 4's, as it describes itself


def source(s):
    """The byte pad.h has for b3, h0.4, a2, a2~, +a2 or -a2; None if there is no room for it."""
    m = re.fullmatch(r"b(\d+)", s)
    if m:
        return int(m[1]) + 1 if int(m[1]) < 60 else None
    m = re.fullmatch(r"h(\d+)\.([1248])", s)
    if m:
        return 0x40 + 4 * int(m[1]) + "1248".index(m[2]) if int(m[1]) < 2 else None
    m = re.fullmatch(r"([+-]?)a(\d+)(~?)", s)
    if m and int(m[2]) < 10:
        how = {"": 0, "+": 2, "-": 3}[m[1]]
        return 0x50 + 4 * int(m[2]) + (how ^ 1 if m[3] else how)
    return None


def compile_map(text):
    out = [0] * SIZE
    for part in filter(None, text.strip().split(",")):
        to, _, fr = part.partition(":")
        half = to[0] if to[0] in "+-" else ""
        to = to.lstrip("+-")
        b = source(fr)
        if b is None:
            continue
        if to in PLACES and not half:
            out[PLACES.index(to)] = b
        elif to in STICKS:
            at = len(PLACES) + 2 * STICKS.index(to)
            if half:
                out[at + (half == "+")] = b
            elif b >= 0x50 and b & 3 < 2:           # a whole axis: its two halves
                out[at], out[at + 1] = (b & ~3) + (2 if b & 1 else 3), (b & ~3) + (3 if b & 1 else 2)
    return bytes(out)


def entries(path):
    maps = {}
    for line in open(path, encoding="utf-8"):
        m = re.match(r"03000000([0-9a-f]{8})([0-9a-f]{8})([0-9a-f]{8}),([^,]*),(.*)platform:Linux", line)
        if not m or m[1][4:] != "0000" or m[2][4:] != "0000":
            continue
        ids = tuple(int(x[2:4] + x[:2], 16) for x in (m[1], m[2]))
        if ids[0] in DRIVEN or ids[0] == 0:
            continue
        version = int(m[3][2:4] + m[3][:2], 16)
        if version & 0x8000:                    # a driver of Linux's own, with other numbers
            continue
        if ids not in maps or version >= maps[ids][0]:
            maps[ids] = (version, m[4], compile_map(m[5]))
    for ids, text in OWN.items():
        maps[ids] = (0, "PlayStation 4 controller", compile_map(text))
    return maps


def main():
    maps = entries(sys.argv[1])
    print("""/*
 * padmap.c -- which button and axis of a game controller is what: see pad.h.
 * Made by tools/padmap.py from SDL_GameControllerDB, %s.  Do not edit.
 *
 * Copyright (C) 1997-2025 Sam Lantinga <slouken@libsdl.org>
 *
 * This software is provided 'as-is', without any express or implied
 * warranty.  In no event will the authors be held liable for any damages
 * arising from the use of this software.
 *
 * Permission is granted to anyone to use this software for any purpose,
 * including commercial applications, and to alter it and redistribute it
 * freely, subject to the following restrictions:
 *
 * 1. The origin of this software must not be misrepresented; you must not
 *    claim that you wrote the original software. If you use this software
 *    in a product, an acknowledgment in the product documentation would be
 *    appreciated but is not required.
 * 2. Altered source versions must be plainly marked as such, and must not be
 *    misrepresented as being the original software.
 * 3. This notice may not be removed or altered from any source distribution.
 */
#include "pad.h"

const uint8_t padmaps[][PADMAP] = {""" % (sys.argv[2] if len(sys.argv) > 2 else "?"))
    for (v, p), (_, name, m) in sorted(maps.items()):
        name = "".join(c if 32 <= ord(c) < 127 and c not in "*/\\?" else " " for c in name).strip()
        print("        { %s },  /* %s */" % (",".join(map(str, [v & 255, v >> 8, p & 255, p >> 8, *m])), name[:40]))
    print("};\nconst int npadmaps = %d;" % len(maps))


if __name__ == "__main__":
    main()
