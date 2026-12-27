#!/usr/bin/env python3
# SPDX-License-Identifier: BSD-2-Clause
# SPDX-FileCopyrightText: Copyright (c) 2026 flux and the FGX contributors
"""reimage.py -- serve a root disk image to reimage(8).

    tools/reimage.py [-t] disk/fgxroot.fs [port]
    tools/reimage.py --manifest disk/fgxroot.fs

Serves the image over HTTP until it is interrupted, and prints the commands to
type on the FGX machine.  --manifest prints the image's manifest, which
make_ufsboot.sh puts on the volume as /etc/manifest.

GET is the whole volume, less the blocks that hold nothing.  Every number is a
32-bit little-endian one counting 1 KB blocks:

    "FGXIMG1\\n"  blocks that follow  size of the volume
    then runs:    first block  count (1 to 16)  the blocks
    and the end:  0  0

-u leaves out /testbin and /testdata, 4 MB that only the tests in the emulator use, and
removes them from a machine that has them; -t sends them too.  The whole volume always has
them.

The shows' pictures and music are on a disk of their own.  To a machine that has them on
its root, or by a link elsewhere, -u sends what is new in the fgxshows.fs beside the image.

A block is left out only when it is on the free list AND all zero.  The free
list is chained through some of the free blocks, and those have to arrive.

POST carries the machine's /etc/manifest and is answered with what differs
between that and the image, file by file: lines, each a letter and its
arguments, and after an `f' line the file's bytes.

    s kb path more                    kb are needed on the root, and more where path is,
                                      which may be a link to another disk
    # text                            for the person watching
    ! text                            this cannot be done
    d mode uid gid path               make the directory
    f mode uid gid mtime size path    the file, left beside path for now
    m crc path                        put it in path's place
    h target path                     path becomes a link to target
    l target path                     path becomes a symbolic link
    c mode uid gid number path        path becomes a character device
    b mode uid gid number path        or a block one
    x crc path                        remove it
    r                                 the machine has to restart
    .                                 the end

Every f comes before the first m, so nothing has changed if the transfer stops.
The crc is what the machine's manifest says the old file was, for a file people
edit: one that is different now is kept, and the new one left as path.new.
`-' is a file nobody edits.

A system without mknod(2) does not say `Devices: yes', and cannot make one.  It gets the
rest, which has mknod(2), and the next -u brings the devices.
"""
import http.server
import os
import socket
import struct
import sys
import zlib

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import fgxfs

BLK, RUN = fgxfs.DEV_BSIZE, 16
MANIFEST = "/etc/manifest"
MARK = "/.fgxshows"             # what /etc/rc knows the shows' disk by
EDITED = ("/etc/", "/root/", "/home/", "/var/", "/usr/adm/")
SHOWS = "/usr/fgx/lib/shows"
TESTS = ("/testbin", "/testdata")
RESTART = ("/fgxunix", "/lib/", "/netnix", "/sbin/init")    # read at boot only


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


def files(path, skip=()):
    """The volume's names but for those of skip, parents first:
    path -> (manifest line, inode)."""
    vol = fgxfs.Volume(path)
    out, seen = {}, {}

    def walk(dp, at):
        for ino, name, _, _ in sorted(vol.readdir(dp), key=lambda e: e[1]):
            p = f"{at}/{name}"
            if name in (".", "..") or p in ("/lost+found", MANIFEST) + skip:
                continue
            if " " in p:
                raise fgxfs.FsError(f"{p!r}: a manifest cannot hold a space")
            e = vol.iget(ino)
            own = f"{e.mode & 0o7777:o} {e.uid} {e.gid}"
            if e.isdir():
                out[p] = f"d {own} {p}", None
                walk(e, p)
            elif ino in seen:
                out[p] = f"h {seen[ino]} {p}", None
            elif e.isdev():
                kind = "c" if e.ifmt == fgxfs.IFCHR else "b"
                out[p] = f"{kind} {own} {e.addr[0] & 0xFFFF} {p}", None
            else:
                data = vol.read_file(e)
                if e.isreg():
                    seen[ino] = p
                    out[p] = (f"f {own} {zlib.crc32(data):08x} {e.size} {p}",
                              (e.mtime, data))
                else:
                    out[p] = f"l {data.decode('ascii')} {p}", None

    walk(vol.iget(fgxfs.ROOTINO), "")
    sector = vol.bread(0)
    vol.close()
    return out, f"B {zlib.crc32(sector):08x} -"


def manifest(path, skip=()):
    names, boot = files(path, skip)
    return "".join(f"{line}\n" for line in
                   [boot] + [line for line, _ in names.values()])


def with_shows(names, was, path):
    """The shows are not on the root image, but a machine may have them on its root, or
    by a link on a disk of its own.  Its manifest says so.  Then they are part of
    what it has: as the image of the shows' disk, path, has them, or without one
    as they are."""
    under = SHOWS + "/"
    if not any(p.startswith(under) for p in was):
        return
    if path is None:
        names.update((p, (line, None)) for p, line in was.items() if p.startswith(under))
        return
    for p, (line, what) in files(path, (MARK,))[0].items():
        names[SHOWS + p] = line[:-len(p)] + SHOWS + p, what


def changes(path, old, skip=(), shows_image=None, devices=True):
    """The answer to a machine whose /etc/manifest is `old'."""
    names, boot = files(path, skip)
    was = {}
    for line in old.splitlines():
        w = line.split(" ")
        if w[0] not in "Bfdhlcb" or len(w) < 3:
            return b"! /etc/manifest is not one this understands\n"
        was[w[-1]] = line
    with_shows(names, was, shows_image)

    def crc(p):
        w = was.get(p, "").split(" ")
        if not p.startswith(EDITED):
            return "-"
        return w[4] if w[0] == "f" else "0"

    new = [p for p, (line, _) in names.items() if was.get(p) != line]
    gone = [p for p in reversed(was) if p != "-" and p not in names]
    if was.get("-") != boot or "/boot" in new:
        return (b"! the boot program is not the same, which a file at a time "
                b"cannot change; use reimage\n")
    if any(p in was and (was[p][0] == "d") != (names[p][0][0] == "d")
           for p in new):
        return b"! a directory became a file or a file a directory; use reimage\n"
    later = [p for p in new if names[p][0][0] in "cb" and not devices]
    for p in later:                     # as they are, there and in its manifest
        new.remove(p)
        if p in was:
            names[p] = was[p], None
        else:
            del names[p]
    if not new and not gone:
        return b"# it is the same already\n.\n"

    sent, dirs, body, put, rest = 0, [], [], [], []
    room, shows = 64, 0
    for p in new:
        line, what = names[p]
        w = line.split(" ")
        if w[0] == "f":
            mtime, data = what
            body.append(f"f {w[1]} {w[2]} {w[3]} {mtime} {len(data)} {p}\n"
                        .encode() + data)
            put.append(f"m {crc(p)} {p}\n")
            sent += len(data)
            if p.startswith(SHOWS + "/"):
                shows += len(data) // 1024 + 2
            else:
                room += len(data) // 1024 + 2
        elif w[0] == "d":
            dirs.append(line + "\n")
        else:
            rest.append(line + "\n")
    # a new file is a new inode, so the other names of an old one follow it
    for p, (line, _) in names.items():
        if line[0] == "h" and p not in new and line.split(" ")[1] in new:
            rest.append(line + "\n")
    rest += [f"x {crc(p)} {p}\n" for p in gone]
    text = "".join(f"{line}\n" for line in
                   [boot] + [line for line, _ in names.values()]).encode()
    body.append(f"f 644 0 0 0 {len(text)} {MANIFEST}\n".encode() + text)
    rest.append(f"m - {MANIFEST}\n")
    if any(p.startswith(RESTART) for p in new + gone):
        rest.append("r\n")
    room += len(text) // 1024 + 2
    head = [f"s {room} {SHOWS} {shows}\n", f"# {len(put)} files, {sent // 1024} KB; "
            f"{len(gone)} to remove\n"]
    if later:
        head.append(f"# {' '.join(later)}: say this again when it is done, "
                    "for this system cannot make a device\n")
    return b"".join([s.encode() for s in head + dirs] + body +
                    [s.encode() for s in put + rest] + [b".\n"])


def self_test():
    """An update must not take a machine's shows away."""
    import subprocess
    import tempfile
    tool = os.path.join(os.path.dirname(os.path.abspath(__file__)), "fgxfs.py")

    with tempfile.TemporaryDirectory() as td:
        def volume(name, **what):
            img, cmds = os.path.join(td, name), []
            for k, data in what.items():
                f = os.path.join(td, name + k)
                with open(f, "w") as o:
                    o.write(data)
                cmds.append(f"put\t{f}\t/{k.replace('__', '.').replace('_', '/')}")
            for a in (["mkfs", img, "--size", "200"], ["batch", img]):
                subprocess.run([sys.executable, tool] + a, check=True, text=True,
                               input="".join(f"mkdir\t{d}\n" for d in
                                             ("/usr", "/usr/fgx", "/usr/fgx/lib", SHOWS))
                               * (name == "root") + "\n".join(cmds) + "\n",
                               stdout=subprocess.DEVNULL)
            return img

        root = volume("root", motd="new")
        disk = volume("disk", a__dat="new a", b__dat="b", __fgxshows="1")
        same = manifest(root)
        shown = {p: line for p, (line, _) in files(disk)[0].items()}
        line = shown["/b.dat"]
        b = line[:-len("/b.dat")] + SHOWS + "/b.dat\n"
        a = f"f 644 0 0 00000000 5 {SHOWS}/a.dat\n"

        def answer(old, shows):
            return changes(root, old, (), shows).decode()

        cases = [
            ("none here, none are sent", answer(same, disk) == "# it is the same already\n.\n"),
            ("without their disk they stay", answer(same + a + b, None) ==
             "# it is the same already\n.\n"),
            ("a new one is sent", f" {SHOWS}/a.dat\nnew a" in answer(same + a + b, disk)),
            ("one that is the same is not",
             f"m - {SHOWS}/b.dat" not in answer(same + a + b, disk)),
            ("none is removed", "\nx " not in answer(same + a + b, disk)),
            ("and they stay in its manifest", b in answer(same + a + b, disk)),
            ("one that is no more is removed", f"\nx - {SHOWS}/c.dat\n" in
             answer(same + a + b + a.replace("a.dat", "c.dat"), disk)),
            ("another file of the system's is", "\nx - /bin/old\n" in
             answer(same + "f 755 0 0 00000000 5 /bin/old\n" + b, None)),
        ]
        subprocess.run([sys.executable, tool, "mknod", root, "/joy", "c", "40", "666"],
                       check=True, stdout=subprocess.DEVNULL)
        dev, was = "c 666 0 0 40 /joy\n", same.replace("motd", "old")
        first = changes(root, was, devices=False).decode()
        cases += [
            ("a new device is made", f"\n{dev}x - /old\n" in answer(was, None)),
            ("and is in the manifest", answer(was, None).count(dev) == 2),
            ("a system that cannot gets the rest", dev not in first and
             "\nm - /motd\n" in first and "say this again" in first),
            ("and the device alone the next time", f"\n{dev}m - " in answer(same, None)
             and "/motd\n" not in answer(same, None).split(MANIFEST)[-1]),
            ("one that changed too", f"\n{dev}m - " in
             answer(same + dev.replace("40", "39"), None)),
        ]
    for name, ok in cases:
        print("  %s %s" % ("ok   " if ok else "WRONG", name))
    sys.exit(0 if all(ok for _, ok in cases) else "reimage: SELF-TEST FAILED")


def main():
    if sys.argv[1:] == ["--self-test"]:
        self_test()
    if len(sys.argv) == 3 and sys.argv[1] == "--manifest":
        sys.stdout.write(manifest(sys.argv[2]))
        return
    skip = TESTS
    if sys.argv[1:2] == ["-t"]:
        skip = ()
        del sys.argv[1]
    if len(sys.argv) not in (2, 3):
        sys.exit("usage: reimage.py [-t] image [port]")
    path = sys.argv[1]
    port = int(sys.argv[2]) if len(sys.argv) == 3 else 8000
    whole, used, n = pack(path)
    shows = os.path.join(os.path.dirname(path), "fgxshows.fs")
    shows = shows if os.path.exists(shows) and not os.path.samefile(shows, path) else None

    class Serve(http.server.BaseHTTPRequestHandler):
        def answer(self, data):
            self.send_response(200)
            self.send_header("Content-Length", str(len(data)))
            self.end_headers()
            try:
                self.wfile.write(data)
            except OSError:         # it only looked, or it will come back
                pass

        def do_GET(self):
            self.answer(whole)

        def do_POST(self):
            size = int(self.headers.get("Content-Length", 0))
            data = changes(path, self.rfile.read(size).decode("ascii", "replace"),
                           skip, shows, self.headers.get("Devices") == "yes")
            print(f"{len(data)} bytes of changes", flush=True)
            self.answer(data)

    s = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
    try:
        s.connect(("192.0.2.1", 9))     # sends nothing; picks our address
        me = s.getsockname()[0]
    except OSError:
        me = "this-machine"
    print(f"on FGX, as root:\n"
          f"  reimage -u {me} {port}    the files that changed\n"
          f"  reimage {me} {port}       the whole disk, {used} KB", flush=True)
    http.server.ThreadingHTTPServer(("", port), Serve).serve_forever()


if __name__ == "__main__":
    try:
        main()
    except KeyboardInterrupt:
        pass
