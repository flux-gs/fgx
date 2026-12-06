#!/usr/bin/env python3
"""modcat.py -- one module file out of its FGXM images.

A module too big for one bank is built as several images.  This writes them
end to end, in load order, as the file modload(8) loads whole.  Every image but
the last is marked a part (FGXM_OFF_PART, include/fgxm.s), which the kernel
loads without announcing; the last takes the module's name, so the one
`module: <name> loaded' line comes up when the whole module is in.

Usage: modcat.py <out> <image>...
"""
import os
import sys

HDR, OFF_TEXT, OFF_NAME, NAME_LEN, OFF_PART = 40, 10, 16, 16, 36


def cat(name, images):
    out = bytearray()
    for i, img in enumerate(images):
        b = bytearray(img)
        text = b[OFF_TEXT] | b[OFF_TEXT + 1] << 8
        if b[:4] != b'FGXM' or len(b) != HDR + text:
            raise ValueError("image %d is not one FGXM image" % i)
        if i < len(images) - 1:
            b[OFF_PART] = 1
        else:
            b[OFF_NAME:OFF_NAME + NAME_LEN] = name.encode().ljust(NAME_LEN, b'\0')
        out += b
    return bytes(out)


def self_test():
    img = lambda n, t: (b'FGXM' + bytes(6) + bytes([len(t), 0]) + bytes(4)
                        + n.ljust(16, b'\0') + bytes(8) + t)
    o = cat("net", [img(b'a', b'xy'), img(b'b', b'z')])
    assert len(o) == 83 and o[36] == 1 and o[16:18] == b'a\0'
    assert o[42 + 36] == 0 and o[42 + 16:42 + 20] == b'net\0'
    try:
        cat("net", [img(b'a', b'xy') + b'!'])
    except ValueError:
        return
    raise AssertionError("an image with trailing bytes was accepted")


if __name__ == '__main__':
    self_test()
    if len(sys.argv) < 3:
        sys.exit(__doc__.strip().splitlines()[-1])
    name = os.path.basename(sys.argv[1])
    if len(name) >= NAME_LEN:
        sys.exit("modcat: %s: name too long" % name)
    data = cat(name, [open(p, 'rb').read() for p in sys.argv[2:]])
    with open(sys.argv[1], 'wb') as f:
        f.write(data)
