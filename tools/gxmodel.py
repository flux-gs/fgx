#!/usr/bin/env python3
"""gxmodel -- gxbench(1) rows from a MAME run, estimated for a real IIgs.

    gxmodel.py xfer CSV [--hw twgs15] [--mame mame16]
    gxmodel.py frame CSV [--hw twgs15] [--mame mame16] [--wr-per-us N]
    gxmodel.py cpu DUMP_SMALL DUMP_LARGE UNITS [--hw twgs15] [--mame mame16]

The same formula as tools/busmodel.py, row by row:

    T_hw = T_mame * r + n_iowr * (h_iowr - m_iowr * r)
                      + n_iord * (h_iord - m_iord * r)
                      + n_wr   * (h_wr   - m_wr   * r)

r is the machine's store-free loop over MAME's (busrate's ram=), h and m the
extra ns of each kind of access on the machine and on MAME.  gxbench counts
every card and DOC access it makes, so n_iowr and n_iord are exact for the
transfer rows.  n_wr, bytes written to fast RAM, is zero in the hand-written
transfer loops; for the C-heavy frame rows it is estimated from the CPU runs'
bus counts (--wr-per-us: bytes written a microsecond of MAME C time), and for
the CPU rows it comes straight from the plugin's counts.

It is an estimate: an accelerator's cache misses are not in it, and MAME's
DOC and card timing are functional, not exact (a2fpga/emulation/mame).
"""
import argparse
import csv
import json
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
from busmodel import parse  # noqa: E402

FRAME_US = 1e6 / 60.0


def profiles(hw, mame):
    prof = json.load(open(os.path.join(HERE, "busmodel.json")))
    h = parse(prof[hw]["line"])
    m = parse(prof[mame]["line"])
    return h, m, h["ram"] / float(m["ram"])


def est_us(t_mame_us, iowr, iord, wr, h, m, r):
    return (t_mame_us * r + iowr * (h["io_wr"] - m["io_wr"] * r) / 1000.0
            + iord * (h["io_rd"] - m["io_rd"] * r) / 1000.0
            + wr * (h["wr"] - m["wr"] * r) / 1000.0)


def xfer(args):
    h, m, r = profiles(args.hw, args.mame)
    rows = [x for x in csv.reader(open(args.csv)) if x and x[0] == "X"]
    print("what,n,mame_us,iowr,iord,bytes,trans,%s_us,%s_KiB_s,%s_us_per_byte"
          % (args.hw, args.hw, args.hw))
    null = 0.0
    total_wr = 0
    for x in rows:
        what, n, reps, us = x[1], int(x[2]), int(x[3]), float(x[4])
        iowr, iord, b, t = (int(v) for v in x[5:9])
        total_wr += reps * iowr
        if what == "null":
            null = us
            continue
        us -= null
        hw = est_us(us, iowr, iord, 0, h, m, r)
        rate = b / hw * 1e6 / 1024 if b and hw > 0 else 0
        print("%s,%d,%.1f,%d,%d,%d,%d,%.1f,%.1f,%s" % (
            what, n, us, iowr, iord, b, t, hw, rate,
            "%.2f" % (hw / b) if b else ""))
    print("# r=%.3f; card+DOC writes counted by gxbench over the run: %d"
          % (r, total_wr), file=sys.stderr)


def frame(args):
    h, m, r = profiles(args.hw, args.mame)
    rows = [x for x in csv.reader(open(args.csv)) if x and x[0] == "F"]
    print("S,D,W,M,P,K,A,Q,frames,mame_p50,mame_p95,mame_p99,mame_max,"
          "mame_missed,ticks_per_frame_x100,iowr,iord_incl_vbl_polls,bytes,trans,%s_p50,%s_p99,%s_max,"
          "%s_p99_margin_pct,%s_verdict" % ((args.hw,) * 5))
    for x in rows:
        v = [int(a) if a.lstrip("-").isdigit() else a for a in x[1:]]
        (s, d, w, mm, p, k, a, q, f, p50, p95, p99, mx, missed, tpf, iowr,
         iord, b, t) = v[:19]
        # The scanline clock counts card accesses at MAME's price; the rest
        # of the active time is C, which writes to fast RAM as it goes.
        # iord counts the VBL polls made while waiting, which are not
        # active time: the reads inside the active part are the keyboard
        # and the DOC's status, about two a frame.
        rd = 2

        def hw(t_us):
            io_us = (iowr * m["io_wr"] + rd * m["io_rd"]) / 1000.0
            c_us = max(t_us - io_us, 0)
            return est_us(t_us, iowr, rd, c_us * args.wr_per_us, h, m, r)
        e50, e99, emx = hw(p50), hw(p99), hw(mx)
        margin = (1 - e99 / FRAME_US) * 100
        if emx <= FRAME_US and margin >= 20:
            verdict = "60Hz, >=20% margin"
        elif e99 <= FRAME_US:
            verdict = "60Hz, thin margin"
        elif e99 <= FRAME_US * 60 / 45:
            verdict = "45-59 fps"
        elif e99 <= FRAME_US * 2:
            verdict = "30-44 fps"
        else:
            verdict = "below 30 fps"
        print("%s,%.0f,%.0f,%.0f,%.0f,%s" % (
            ",".join(str(a) for a in v[:19]), e50, e99, emx, margin, verdict))


def cpu(args):
    h, m, r = profiles(args.hw, args.mame)
    a = json.load(open(args.small))
    b = json.load(open(args.large))
    frames = (b["bus_count_to"] - b["bus_count_from"]) - \
             (a["bus_count_to"] - a["bus_count_from"])
    t_mame = frames / 60.0 * 1e6
    d = dict((k, b["bus_counts"][k] - a["bus_counts"][k])
             for k in b["bus_counts"])
    t_hw = t_mame * r + sum(d[k] * (h[k] - m[k] * r) for k in d) / 1000.0
    u = args.units
    print("units=%d mame_ms_per_unit=%.2f %s_ms_per_unit=%.2f "
          "bytes_written_per_unit=%d wr_per_mame_us=%.2f"
          % (u, t_mame / u / 1000, args.hw, t_hw / u / 1000, d["wr"] / u,
             d["wr"] / t_mame))
    insns = 442.0
    print("68k_insns_per_s_mame=%.0f 68k_insns_per_s_%s=%.0f "
          "realtime_fraction_%s=%.4f (68000: 127840 cycles, about 10400 "
          "of these instructions, a frame)"
          % (insns * u / t_mame * 1e6, args.hw, insns * u / t_hw * 1e6,
             args.hw, (10400 * 60) and insns * u / t_hw * 1e6 / (10400 * 60)))


def main():
    ap = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    ap.add_argument("mode", choices=("xfer", "frame", "cpu"))
    ap.add_argument("csv", nargs="?")
    ap.add_argument("large", nargs="?")
    ap.add_argument("units", nargs="?", type=int)
    ap.add_argument("--hw", default="twgs15")
    ap.add_argument("--mame", default="mame16")
    ap.add_argument("--wr-per-us", type=float, default=2.49)
    args = ap.parse_args()
    if args.mode == "cpu":
        args.small = args.csv
        cpu(args)
    elif args.mode == "xfer":
        xfer(args)
    else:
        frame(args)


if __name__ == "__main__":
    main()
