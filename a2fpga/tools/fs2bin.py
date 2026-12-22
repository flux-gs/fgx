#!/usr/bin/env python3
# SPDX-License-Identifier: MIT
"""fs2bin.py IN.fs OUT.bin: Gowin's text of ones and zeros as the bytes it stands for.

The bytes are what the FPGA's flash holds from address 0, and what cardflash(8) takes.
It is the same file as the .bin that Gowin's tools write beside the .fs when asked to.
"""
import hashlib
import sys


def convert(text):
    bits = "".join(line.strip() for line in text.splitlines() if not line.startswith("//"))
    if set(bits) - {"0", "1"} or len(bits) % 8:
        raise ValueError("not a Gowin .fs file")
    data = int(bits, 2).to_bytes(len(bits) // 8, "big")
    at = data.find(b"\xa5\xc3")
    if not 0 <= at <= 54 or data[:at].strip(b"\xff") or data[at + 6:at + 10] != b"\0\0\x08\x1b":
        raise ValueError("not for a GW2AR-18")
    return data


if __name__ == "__main__":
    if len(sys.argv) != 3:
        sys.exit(__doc__.splitlines()[0])
    try:
        out = convert(open(sys.argv[1], encoding="ascii").read())
    except (ValueError, OSError) as e:
        sys.exit(f"fs2bin.py: {sys.argv[1]}: {e}")
    open(sys.argv[2], "wb").write(out)
    print(f"{sys.argv[2]}: {len(out)} bytes, sha256 {hashlib.sha256(out).hexdigest()}")
