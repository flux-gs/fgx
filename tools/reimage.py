#!/usr/bin/env python3
# SPDX-License-Identifier: BSD-2-Clause
# SPDX-FileCopyrightText: Copyright (c) 2026 flux and the FGX contributors
"""reimage.py -- serve a root disk image to reimage(8).

    tools/reimage.py disk/fgxroot.fs [port]

Serves the image over HTTP, less the blocks that hold nothing, until it is
interrupted, and prints the command to type on the FGX machine.

What is served, every number a 32-bit little-endian one counting 1 KB blocks:

    "FGXIMG1\\n"  blocks that follow  size of the volume
    then runs:    first block  count (1 to 16)  the blocks
    and the end:  0  0

A block is left out only when it is on the free list AND all zero.  The free
list is chained through some of the free blocks, and those have to arrive.
"""
import http.server
import os
import socket
import struct
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import fgxfs

BLK, RUN = fgxfs.DEV_BSIZE, 16


def pack(path):
    vol = fgxfs.Volume(path)
    free = set(vol.free_blocks())
    vol.close()
    img = open(path, "rb").read()
    n = len(img) // BLK
    zero = bytes(BLK)
    want = [b for b in range(n)
            if b not in free or img[b * BLK:(b + 1) * BLK] != zero]
    out = [b"FGXIMG1\n" + struct.pack("<LL", len(want), n)]
    i = 0
    while i < len(want):
        k = 1
        while k < RUN and i + k < len(want) and want[i + k] == want[i] + k:
            k += 1
        out.append(struct.pack("<LL", want[i], k))
        out.append(img[want[i] * BLK:(want[i] + k) * BLK])
        i += k
    out.append(struct.pack("<LL", 0, 0))
    return b"".join(out), len(want), n


def unpack(data, n):
    """What the disk holds afterwards, given that it was all $FF before."""
    disk = bytearray(b"\xff" * (n * BLK))
    at = 16
    while True:
        first, k = struct.unpack_from("<LL", data, at)
        at += 8
        if not k:
            return bytes(disk)
        disk[first * BLK:(first + k) * BLK] = data[at:at + k * BLK]
        at += k * BLK


def main():
    if len(sys.argv) not in (2, 3):
        sys.exit("usage: reimage.py image [port]")
    path = sys.argv[1]
    port = int(sys.argv[2]) if len(sys.argv) == 3 else 8000
    data, used, n = pack(path)

    class Serve(http.server.BaseHTTPRequestHandler):
        def do_GET(self):
            self.send_response(200)
            self.send_header("Content-Length", str(len(data)))
            self.end_headers()
            try:
                self.wfile.write(data)
            except OSError:         # it only looked, or it will come back
                pass

    print(f"{path}: {used} of {n} KB to send")
    s = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
    try:
        s.connect(("192.0.2.1", 9))     # sends nothing; picks our address
        me = s.getsockname()[0]
    except OSError:
        me = "this-machine"
    print(f"on FGX, as root:  reimage {me} {port}", flush=True)
    http.server.ThreadingHTTPServer(("", port), Serve).serve_forever()


if __name__ == "__main__":
    try:
        main()
    except KeyboardInterrupt:
        pass
