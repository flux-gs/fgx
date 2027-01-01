#!/usr/bin/env python3
"""stkmap_check -- the bank-0 stack map counts what the live tasks reserve.

_stkArenaMap holds, for each page of the stack arena, how many reservations
cover it (src/kernel/task.s).  A reservation is a task's stack and the direct
page below it, [TCB_StackBase - 256, TCB_StackBase + TCB_StackSize); a fork
child that has not exec'd shares its parent's and counts for nothing.  A page
counted too low is given to the next program under its owner's feet, and one
counted too high is never given to anybody again.
Exit 0 pass, 1 fail, 2 inconclusive.  --self-test: a page too low and a page
too high must both fail.
"""
import binascii
import json
import os
import pathlib
import re
import struct
import sys

CFG = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "include", "config.s")
with open(CFG) as _f:
    _T = _f.read()
BASE = int(re.search(r"^CFG_STK_ARENA\s+EQU\s+\$([0-9A-Fa-f]+)", _T, re.M).group(1), 16)
PAGES = int(re.search(r"^CFG_STK_ARENA_PAGES\s+EQU\s+(\d+)", _T, re.M).group(1))
NPROC, TCB, SE = 32, 64, 32
STATUS, STKBASE, STKSIZE = 2, 12, 14            # include/kernel.s, the TCB
SE_FLAGS, CHILD = 16, 0x08 | 0x10               # SEF_VFORKCHILD, SEF_SNAPCHILD


def verdict(tcbs, sched, amap):
    want = [0] * PAGES
    n = 0
    for i in range(NPROC):
        st, = struct.unpack_from("<H", tcbs, i * TCB + STATUS)
        base, size = struct.unpack_from("<HH", tcbs, i * TCB + STKBASE)
        fl, = struct.unpack_from("<H", sched, i * SE + SE_FLAGS)
        if st == 0 or base < BASE or fl & CHILD:
            continue
        n += 1
        for p in range((base - 256 - BASE) >> 8, (base + size - BASE) >> 8):
            want[p] += 1
    bad = ["%04X counted %d, reserved %d" % (BASE + p * 256, amap[p], want[p])
           for p in range(PAGES) if amap[p] != want[p]]
    if n < 2:
        print("stkmap: inconclusive -- %d tasks hold a stack" % n)
        return 2
    print("stkmap: %d tasks, %d pages wrong%s" % (n, len(bad), "".join("; " + b for b in bad[:4])))
    print("stkmap: FAIL" if bad else "stkmap: PASS")
    return 1 if bad else 0


def main(path="dump.json"):
    if path == "--self-test":
        t, s, m = bytearray(NPROC * TCB), bytearray(NPROC * SE), bytearray(PAGES)
        for i, (pg, k) in enumerate(((0, 4), (2, 6), (2, 6))):
            struct.pack_into("<H", t, i * TCB + STATUS, 3)
            struct.pack_into("<HH", t, i * TCB + STKBASE, BASE + pg * 256 + 256, (k - 1) * 256)
            for p in range(pg, pg + k):
                m[p] += i != 2
        s[2 * SE + SE_FLAGS] = 0x10             # the third is the second's child
        assert verdict(t, s, m) == 0
        for p, v in ((3, 1), (100, 253)):
            bad = bytearray(m)
            bad[p] = v
            assert verdict(t, s, bad) == 1
        print("stkmap_check: self-test ok")
        return 0
    m = json.loads(pathlib.Path(path).read_text()).get("memory", {})
    try:
        r = [binascii.unhexlify(m[k]["hex"]) for k in ("tcbs", "sched", "stkmap")]
    except KeyError as e:
        print("stkmap: region %s is missing from the dump" % e)
        return 2
    return verdict(*r)


if __name__ == "__main__":
    sys.exit(main(*sys.argv[1:]))
