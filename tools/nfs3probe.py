#!/usr/bin/env python3
"""nfs3probe.py HOST EXPORT [UID [PORT]] -- a read-only look at an NFS version 3 export
over TCP, from an unprivileged port: what the server offers and how it answers.

It calls MOUNT3 MNT and UMNT, and NFS3 NULL, GETATTR, ACCESS, FSINFO, PATHCONF,
FSSTAT, READDIR, READDIRPLUS, LOOKUP and READ.  Nothing that changes a file, and
no file's name is printed.  With PORT the port mapper is not asked: mountd and
nfs are both taken to be there, as tools/mame_test/nfs3fake.py serves them.  Rpc and X are also the client tools/mame_test/
nfs3fake.py tests itself with.
"""
import socket, struct, sys, time, random


def pad(b):
    return b + b"\0" * (-len(b) % 4)


def opaque(b):
    return struct.pack(">I", len(b)) + pad(b)


class Rpc:
    def __init__(self, host, port, prog, vers, uid=0, gid=0):
        self.s = socket.create_connection((host, port), timeout=8)
        self.prog, self.vers, self.uid, self.gid = prog, vers, uid, gid
        self.xid = random.randrange(1 << 31)
        self.sport = self.s.getsockname()[1]

    def call(self, proc, args=b""):
        self.xid += 1
        cred = struct.pack(">I", 0) + opaque(b"probe") + struct.pack(
            ">III", self.uid, self.gid, 0)
        msg = struct.pack(">IIIIII", self.xid, 0, 2, self.prog, self.vers, proc)
        msg += struct.pack(">I", 1) + opaque(cred) + struct.pack(">II", 0, 0)
        msg += args
        self.s.sendall(struct.pack(">I", 0x80000000 | len(msg)) + msg)
        data = b""
        while True:
            hdr = self._rd(4)
            (m,) = struct.unpack(">I", hdr)
            data += self._rd(m & 0x7FFFFFFF)
            if m & 0x80000000:
                break
        xid, mtype, stat = struct.unpack(">III", data[:12])
        assert xid == self.xid and mtype == 1, (xid, mtype)
        if stat != 0:
            raise RuntimeError("RPC denied: %r" % (struct.unpack(">II", data[12:20]),))
        flav, vlen = struct.unpack(">II", data[12:20])
        off = 20 + vlen + (-vlen % 4)
        (astat,) = struct.unpack(">I", data[off:off + 4])
        if astat != 0:
            raise RuntimeError("RPC accept_stat %d" % astat)
        return data[off + 4:], len(data)

    def _rd(self, n):
        b = b""
        while len(b) < n:
            c = self.s.recv(n - len(b))
            if not c:
                raise EOFError("server closed")
            b += c
        return b


class X:
    def __init__(self, b):
        self.b, self.o = b, 0

    def u32(self):
        (v,) = struct.unpack(">I", self.b[self.o:self.o + 4]); self.o += 4; return v

    def u64(self):
        (v,) = struct.unpack(">Q", self.b[self.o:self.o + 8]); self.o += 8; return v

    def opq(self):
        n = self.u32(); v = self.b[self.o:self.o + n]; self.o += n + (-n % 4); return v

    def fattr(self):
        t, mode, nlink, uid, gid = (self.u32() for _ in range(5))
        size, used = self.u64(), self.u64()
        self.o += 8                      # rdev
        fsid, fileid = self.u64(), self.u64()
        self.o += 24                     # atime mtime ctime
        return dict(type=t, mode=mode, nlink=nlink, uid=uid, gid=gid, size=size,
                    fsid=fsid, fileid=fileid)

    def post_attr(self):
        return self.fattr() if self.u32() else None


def main():
    global HOST, EXPORT, UID, n
    HOST, EXPORT = sys.argv[1], sys.argv[2]
    UID = int(sys.argv[3]) if len(sys.argv) > 3 else 0
    PORT = int(sys.argv[4]) if len(sys.argv) > 4 else 0

    def getport(prog, vers):
        if PORT:
            return PORT
        r = Rpc(HOST, 111, 100000, 2)
        res, _ = r.call(3, struct.pack(">IIII", prog, vers, 6, 0))
        return struct.unpack(">I", res[:4])[0]


    mport, nport = getport(100005, 3), getport(100003, 3)
    print("ports: mountd/3/tcp=%d nfs/3/tcp=%d" % (mport, nport))

    m = Rpc(HOST, mport, 100005, 3, UID)
    res, _ = m.call(1, opaque(EXPORT.encode()))
    x = X(res)
    st = x.u32()
    print("MNT from source port %d (unreserved): status %d" % (m.sport, st))
    if st != 0:
        sys.exit("mount refused: 13 = EACCES (a reserved port or another client is wanted)")
    fh = x.opq()
    flav = [x.u32() for _ in range(x.u32())]
    print("root handle: %d bytes; auth flavors %s" % (len(fh), flav))

    n = Rpc(HOST, nport, 100003, 3, UID)
    print("NFS connection from source port %d (unreserved), uid %d" % (n.sport, UID))
    try:
        n.call(0)
        print("NULL: ok")
        res, _ = n.call(1, opaque(fh)); x = X(res); st = x.u32()
        print("GETATTR root: status %d %s" % (st, x.fattr() if st == 0 else ""))
    except Exception as e:
        sys.exit("NFS refused on an unreserved port: %s" % e)

    res, _ = n.call(19, opaque(fh)); x = X(res); st = x.u32(); x.post_attr()
    if st == 0:
        names = "rtmax rtpref rtmult wtmax wtpref wtmult dtpref".split()
        vals = [x.u32() for _ in names]
        maxfile = x.u64(); tdelta = (x.u32(), x.u32()); props = x.u32()
        print("FSINFO:", dict(zip(names, vals)), "maxfilesize=%d time_delta=%s properties=%#x"
              % (maxfile, tdelta, props))
    res, _ = n.call(20, opaque(fh)); x = X(res); st = x.u32(); x.post_attr()
    if st == 0:
        print("PATHCONF: linkmax=%d name_max=%d no_trunc=%d chown_restricted=%d "
              "case_insensitive=%d case_preserving=%d" % tuple(x.u32() for _ in range(6)))
    res, _ = n.call(4, opaque(fh) + struct.pack(">I", 0x3F)); x = X(res); st = x.u32()
    x.post_attr()
    print("ACCESS root (asked 0x3f): status %d granted %#x" % (st, x.u32() if st == 0 else 0))

    # READDIR with a small count, to see cookies, fileids and the reply for a tight count.
    ents, cookie, verf, eof, calls, biggest = [], 0, b"\0" * 8, 0, 0, 0
    while not eof and calls < 6:
        res, rl = n.call(16, opaque(fh) + struct.pack(">Q", cookie) + verf + struct.pack(">I", 1024))
        calls += 1; biggest = max(biggest, rl)
        x = X(res); st = x.u32(); x.post_attr()
        if st != 0:
            print("READDIR status", st); break
        verf = x.b[x.o:x.o + 8]; x.o += 8
        while x.u32():
            fid = x.u64(); name = x.opq(); cookie = x.u64()
            ents.append((fid, name.decode("utf-8", "replace"), cookie))
        eof = x.u32()
    print("READDIR count=1024: %d entries in %d calls (eof=%d), largest reply %d bytes, verf %s"
          % (len(ents), calls, eof, biggest, verf.hex()))
    if ents:
        fids = [e[0] for e in ents]; cks = [e[2] for e in ents]
        print("  fileid range %d..%d (%d bits); cookie max %d (%d bits); longest name %d"
              % (min(fids), max(fids), max(fids).bit_length(), max(cks), max(cks).bit_length(),
                 max(len(e[1].encode()) for e in ents)))
        folded = {}
        for f in fids:
            folded.setdefault((f ^ (f >> 16) ^ (f >> 32) ^ (f >> 48)) & 0xFFFF, []).append(f)
        print("  folded to 16 bits: %d distinct of %d" % (len(folded), len(fids)))

    # READDIRPLUS once, to size it.
    try:
        res, rl = n.call(17, opaque(fh) + struct.pack(">Q", 0) + b"\0" * 8 + struct.pack(">II", 512, 2048))
        x = X(res); print("READDIRPLUS dircount=512 maxcount=2048: status %d, reply %d bytes" % (x.u32(), rl))
    except Exception as e:
        print("READDIRPLUS:", e)

    # Walk down at most three levels (LOOKUP and READDIR only) to a regular file,
    # and read from it at several sizes.  No names are printed.
    def listdir(dfh):
        res, _ = n.call(16, opaque(dfh) + struct.pack(">Q", 0) + b"\0" * 8 + struct.pack(">I", 4096))
        x = X(res)
        if x.u32() != 0:
            return []
        x.post_attr(); x.o += 8
        out = []
        while x.u32():
            x.u64(); nm = x.opq(); x.u64()
            if nm not in (b".", b".."):
                out.append(nm)
        return out[:40]

    def find(dfh, depth):
        subs = []
        for nm in listdir(dfh):
            res, _ = n.call(3, opaque(dfh) + opaque(nm)); x = X(res)
            if x.u32() != 0:
                continue
            cfh = x.opq(); a = x.post_attr()
            if not a:
                continue
            if a["type"] == 1 and a["size"] >= 16384:
                return cfh, a
            if a["type"] == 2:
                subs.append(cfh)
        if depth:
            for c in subs[:8]:
                r = find(c, depth - 1)
                if r:
                    return r
        return None

    r = find(fh, 3)
    if r:
        cfh, a = r
        print("found a regular file: handle %d bytes, size %d, fileid %d bits"
              % (len(cfh), a["size"], a["fileid"].bit_length()))
        for cnt in (512, 1024, 2048, 4096, 8192):
            t0 = time.time()
            res, rl = n.call(6, opaque(cfh) + struct.pack(">QI", 0, cnt))
            x = X(res); st = x.u32(); x.post_attr()
            if st == 0:
                got, eofr = x.u32(), x.u32()
                print("READ count=%d: got %d eof=%d, whole reply %d bytes, %.1f ms"
                      % (cnt, got, eofr, rl, (time.time() - t0) * 1000))
            else:
                print("READ count=%d: status %d" % (cnt, st))
        res, _ = n.call(4, opaque(cfh) + struct.pack(">I", 0x3F)); x = X(res); st = x.u32(); x.post_attr()
        print("ACCESS on it as uid %d: granted %#x (0x04 modify, 0x08 extend)" % (UID, x.u32() if st == 0 else 0))
    else:
        print("no regular file of 16 KB or more within three levels")

    res, _ = n.call(18, opaque(fh)); x = X(res); st = x.u32(); x.post_attr()
    if st == 0:
        tb, fb, ab = x.u64(), x.u64(), x.u64()
        print("FSSTAT: total %.1f GB free %.1f GB" % (tb / 1e9, fb / 1e9))
    m.call(3, opaque(EXPORT.encode()))
    print("UMNT sent")


if __name__ == "__main__":
    main()
