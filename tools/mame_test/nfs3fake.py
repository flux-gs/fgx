#!/usr/bin/env python3
"""nfs3fake.py -- an NFS version 3 server for the client's tests: the port
mapper's GETPORT, MOUNT3 and NFS3 on ONE unprivileged TCP port, serving a small
tree that is generated here and held in memory.

It is read-only.  A procedure that would change a file answers NFS3ERR_ROFS and
is logged `WRITE-CLASS <name>'; the last line printed is `write-class calls: N'
and the exit status is 1 when N is not 0, which is how a test shows that a
read-only mount sent nothing that writes.

It can be told to misbehave, one fault a run:

  --fh64            file handles are 64 bytes (the protocol's most)
  --big-ids         file numbers and directory cookies need more than 32 bits
  --drop-after N    the connection is closed after every Nth NFS reply
  --stall PROC      the first PROC call is never answered
  --oversize PROC   the first PROC reply is a 6,000-byte record
  --stale NAME      NAME's handle answers NFS3ERR_STALE to all but LOOKUP
  --change-after N  hello.txt becomes "Changed.\\n" at the Nth NFS call
  --slow S          each port mapper reply waits S seconds, as a real network
                    and server can: a mount then sleeps while others run

As a test's host program (run.py `host_proc') it leaves by itself: --idle-exit S
ends it S seconds after the last call once a client has connected, --max-secs
bounds the whole run, and it does not outlive the program that started it.  Every call is printed as `<program> <procedure>'.

The tree: hello.txt ("It works.\\n"), big (70,000 bytes, byte i = (i*7+3)&255),
sub/deep/leaf ("leaf\\n"), link -> hello.txt, many/f000..f299, huge (says it is
5,000,000,000 bytes), longname/<a 100-byte name>, owned (uid 70000).

  nfs3fake.py --self-test
"""
import argparse, os, socket, socketserver, struct, sys, threading, time

NFS_PROCS = ("NULL GETATTR SETATTR LOOKUP ACCESS READLINK READ WRITE CREATE MKDIR "
             "SYMLINK MKNOD REMOVE RMDIR RENAME LINK READDIR READDIRPLUS FSSTAT "
             "FSINFO PATHCONF COMMIT").split()
WRITE_CLASS = set("SETATTR WRITE CREATE MKDIR SYMLINK MKNOD REMOVE RMDIR RENAME "
                  "LINK COMMIT".split())
NF_REG, NF_DIR, NF_LNK = 1, 2, 5
OK, ERR_NOENT, ERR_IO, ERR_NOTDIR, ERR_ROFS, ERR_STALE = 0, 2, 5, 20, 30, 70
ERR_BAD_COOKIE, ERR_NOTSUPP = 10003, 10004
BASE_TIME = 1700000000
BIG = (1 << 40)                 # what --big-ids adds to a file number or cookie
VERF = b"FGXverf1"


def pad(b):
    return b + b"\0" * (-len(b) % 4)


def opq(b):
    return struct.pack(">I", len(b)) + pad(b)


class Node:
    def __init__(self, ident, kind, mode, data=b"", uid=0, size=None):
        self.id, self.kind, self.mode, self.data = ident, kind, mode, data
        self.uid, self.size, self.kids, self.parent, self.ver = uid, size, {}, None, 0


class Tree:
    def __init__(self):
        self.nodes = {}
        self.root = self._new(NF_DIR, 0o755)
        self.root.parent = self.root
        self.add(self.root, "hello.txt", NF_REG, b"It works.\n")
        self.add(self.root, "big", NF_REG, bytes((i * 7 + 3) & 255 for i in range(70000)))
        sub = self.add(self.root, "sub", NF_DIR)
        deep = self.add(sub, "deep", NF_DIR)
        self.add(deep, "leaf", NF_REG, b"leaf\n")
        self.add(self.root, "link", NF_LNK, b"hello.txt")
        many = self.add(self.root, "many", NF_DIR)
        for i in range(300):
            self.add(many, "f%03d" % i, NF_REG, b"f%03d\n" % i)
        self.add(self.root, "huge", NF_REG, b"h" * 1024).size = 5000000000
        ln = self.add(self.root, "longname", NF_DIR)
        self.add(ln, "n" * 100, NF_REG, b"long\n")
        self.add(self.root, "owned", NF_REG, b"owned\n").uid = 70000

    def _new(self, kind, mode, data=b""):
        n = Node(len(self.nodes) + 2, kind, mode, data)
        self.nodes[n.id] = n
        return n

    def add(self, parent, name, kind, data=b""):
        n = self._new(kind, {NF_DIR: 0o755, NF_LNK: 0o777}.get(kind, 0o644), data)
        n.parent = parent
        parent.kids[name] = n
        return n


class Fake:
    def __init__(self, a):
        self.a, self.tree, self.lock = a, Tree(), threading.Lock()
        self.calls = self.writes = 0
        self.last = self.start = time.time()
        self.once = set()               # faults that have fired
        self.seen = False               # a client has connected
        self.port = a.port

    def say(self, line):
        print(line, flush=True)

    # -- handles and attributes ------------------------------------------
    def fh(self, n):
        raw = b"FGXFAKE" + struct.pack(">IQ", 1, n.id)
        return raw.ljust(64 if self.a.fh64 else 32, b"\x5a")

    def node(self, fh):
        if len(fh) < 19 or fh[:7] != b"FGXFAKE":
            return None
        return self.tree.nodes.get(struct.unpack(">Q", fh[11:19])[0])

    def fileid(self, n):
        return n.id + (BIG if self.a.big_ids else 0)

    def fattr(self, n):
        size = n.size if n.size is not None else (
            512 if n.kind == NF_DIR else len(n.data))
        t = struct.pack(">II", BASE_TIME + n.ver, 0)
        return (struct.pack(">IIIII", n.kind, n.mode, 2 if n.kind == NF_DIR else 1, n.uid, 0)
                + struct.pack(">QQ", size, size) + struct.pack(">II", 0, 0)
                + struct.pack(">QQ", 0x4647580001, self.fileid(n)) + t + t + t)

    def post(self, n):
        return struct.pack(">I", 1) + self.fattr(n) if n else struct.pack(">I", 0)

    # -- one call ---------------------------------------------------------
    def nfs(self, proc, x):
        name = NFS_PROCS[proc] if proc < len(NFS_PROCS) else "PROC%d" % proc
        with self.lock:
            self.calls += 1
            if self.a.change_after and self.calls == self.a.change_after:
                h = self.tree.root.kids["hello.txt"]
                h.data, h.ver = b"Changed.\n", h.ver + 1
        if name in WRITE_CLASS:
            with self.lock:
                self.writes += 1
            self.say("WRITE-CLASS " + name)
            two = name in ("RENAME", "LINK")
            return name, struct.pack(">I", ERR_ROFS) + b"\0" * (16 if two else 8)
        if name not in ("LOOKUP", "READ"):
            self.say("nfs " + name)
        if name == "NULL":
            return name, b""
        st = struct.pack(">I", OK)
        n = self.node(x.opq())
        if n is None:
            return name, struct.pack(">I", ERR_STALE) + (b"" if name == "GETATTR" else self.post(None))
        if self.a.stale and name != "LOOKUP" and n is self.tree.root.kids.get(self.a.stale):
            return name, struct.pack(">I", ERR_STALE) + (b"" if name == "GETATTR" else self.post(None))
        if name == "GETATTR":
            return name, st + self.fattr(n)
        if name == "LOOKUP":
            nm = x.opq().decode("utf-8", "replace")
            self.say("nfs LOOKUP " + nm)
            if n.kind != NF_DIR:
                return name, struct.pack(">I", ERR_NOTDIR) + self.post(n)
            c = n if nm == "." else n.parent if nm == ".." else n.kids.get(nm)
            if c is None:
                return name, struct.pack(">I", ERR_NOENT) + self.post(n)
            return name, st + opq(self.fh(c)) + self.post(c) + self.post(n)
        if name == "ACCESS":
            return name, st + self.post(n) + struct.pack(">I", x.u32() & 0x23)
        if name == "READLINK":
            return name, st + self.post(n) + opq(n.data)
        if name == "READ":
            off, cnt = x.u64(), x.u32()
            self.say("nfs READ at %d" % off)
            d = n.data[off:off + min(cnt, 8192)]
            eof = 1 if off + len(d) >= len(n.data) else 0
            return name, st + self.post(n) + struct.pack(">II", len(d), eof) + opq(d)
        if name == "READDIR":
            cookie, verf, count = x.u64(), x.raw(8), x.u32()
            if n.kind != NF_DIR:
                return name, struct.pack(">I", ERR_NOTDIR) + self.post(n)
            base = BIG if self.a.big_ids else 0
            if cookie and verf != VERF:
                return name, struct.pack(">I", ERR_BAD_COOKIE) + self.post(n)
            ents = [(".", n), ("..", n.parent)] + sorted(n.kids.items())
            i = cookie - base if cookie else 0
            body, eof = b"", 1
            head = st + self.post(n) + VERF
            while i < len(ents):
                nm, c = ents[i]
                e = (struct.pack(">IQ", 1, self.fileid(c)) + opq(nm.encode())
                     + struct.pack(">Q", base + i + 1))
                if len(head) + len(body) + len(e) + 8 > count:
                    eof = 0
                    break
                body, i = body + e, i + 1
            return name, head + body + struct.pack(">II", 0, eof)
        if name == "READDIRPLUS":
            return name, struct.pack(">I", ERR_NOTSUPP) + self.post(n)
        if name == "FSSTAT":
            return name, st + self.post(n) + struct.pack(">QQQQQQI", 1 << 30, 1 << 29, 1 << 29,
                                                         1000, 600, 600, 0)
        if name == "FSINFO":
            return name, st + self.post(n) + struct.pack(">IIIIIII", 8192, 8192, 512, 8192, 8192,
                                                         512, 8192) + struct.pack(
                                                             ">QIII", (1 << 63) - 1, 1, 0, 0x1B)
        if name == "PATHCONF":
            return name, st + self.post(n) + struct.pack(">IIIIII", 255, 255, 1, 1, 0, 1)
        return name, struct.pack(">I", ERR_NOTSUPP)

    def mount(self, proc, x):
        name = {0: "NULL", 1: "MNT", 3: "UMNT"}.get(proc, "PROC%d" % proc)
        self.say("mount " + name)
        if name == "MNT":
            path = x.opq().decode("utf-8", "replace")
            n = self.tree.root
            for part in [c for c in path.split("/") if c]:
                n = n.kids.get(part) if n.kind == NF_DIR else None
                if n is None:
                    return struct.pack(">I", ERR_NOENT)
            return struct.pack(">I", OK) + opq(self.fh(n)) + struct.pack(">II", 1, 1)
        return b""

    def portmap(self, proc, x):
        self.say("portmap " + ("GETPORT" if proc == 3 else "PROC%d" % proc))
        if self.a.slow:
            time.sleep(self.a.slow)
        return struct.pack(">I", self.port if proc == 3 else 0)


class X:
    def __init__(self, b):
        self.b, self.o = b, 0

    def u32(self):
        (v,) = struct.unpack(">I", self.b[self.o:self.o + 4]); self.o += 4; return v

    def u64(self):
        (v,) = struct.unpack(">Q", self.b[self.o:self.o + 8]); self.o += 8; return v

    def raw(self, n):
        v = self.b[self.o:self.o + n]; self.o += n; return v

    def opq(self):
        n = self.u32(); v = self.b[self.o:self.o + n]; self.o += n + (-n % 4); return v


class Handler(socketserver.BaseRequestHandler):
    def rd(self, n):
        b = b""
        while len(b) < n:
            c = self.request.recv(n - len(b))
            if not c:
                raise EOFError
            b += c
        return b

    def handle(self):
        f = self.server.fake
        f.say("connect")
        f.seen, f.last = True, time.time()
        try:
            while True:
                msg = b""
                while True:
                    (m,) = struct.unpack(">I", self.rd(4))
                    msg += self.rd(m & 0x7FFFFFFF)
                    if m & 0x80000000:
                        break
                x = X(msg)
                xid, mtype, rpcv, prog, vers, proc = (x.u32() for _ in range(6))
                x.u32(); x.opq(); x.u32(); x.opq()        # credentials, verifier
                f.last = time.time()
                ok = struct.pack(">IIIIII", xid, 1, 0, 0, 0, 0)
                name = ""
                if prog == 100000:
                    body = f.portmap(proc, x)
                elif prog == 100005:
                    body = f.mount(proc, x)
                elif prog == 100003:
                    name, body = f.nfs(proc, x)
                else:
                    ok, body = struct.pack(">IIIIII", xid, 1, 0, 0, 0, 1), b""  # PROG_UNAVAIL
                if name and name == f.a.stall and "stall" not in f.once:
                    f.once.add("stall")
                    f.say("stalling " + name)
                    self.rd(1 << 30)                    # until the client leaves
                rep = ok + body
                if name and name == f.a.oversize and "oversize" not in f.once:
                    f.once.add("oversize")
                    f.say("oversize " + name)
                    rep = rep.ljust(6000, b"A")
                self.request.sendall(struct.pack(">I", 0x80000000 | len(rep)) + rep)
                if prog == 100003 and f.a.drop_after and f.calls % f.a.drop_after == 0:
                    f.say("dropping the connection")
                    return
        except (EOFError, OSError, struct.error):
            return


class Server(socketserver.ThreadingTCPServer):
    allow_reuse_address = True
    daemon_threads = True


def serve(a):
    srv = Server(("0.0.0.0", a.port), Handler)
    srv.fake = fake = Fake(a)
    fake.port = srv.server_address[1]
    threading.Thread(target=srv.serve_forever, daemon=True).start()
    return srv, fake


def args(argv):
    p = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    p.add_argument("--port", type=int, default=20490)
    p.add_argument("--fh64", action="store_true")
    p.add_argument("--big-ids", action="store_true")
    p.add_argument("--drop-after", type=int, default=0)
    p.add_argument("--stall", default="")
    p.add_argument("--oversize", default="")
    p.add_argument("--stale", default="")
    p.add_argument("--change-after", type=int, default=0)
    p.add_argument("--slow", type=float, default=0)
    p.add_argument("--idle-exit", type=float, default=0)
    p.add_argument("--max-secs", type=float, default=600)
    p.add_argument("--self-test", action="store_true")
    return p.parse_args(argv)


def self_test():
    sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
    from nfs3probe import Rpc, X as PX, opaque

    def up(*flags):
        srv, fake = serve(args(["--port", "0"] + list(flags)))
        port = fake.port
        m = Rpc("127.0.0.1", port, 100005, 3)
        x = PX(m.call(1, opaque(b"/"))[0])
        assert x.u32() == 0, "MNT"
        return srv, fake, Rpc("127.0.0.1", port, 100003, 3), x.opq()

    def lookup(n, dfh, name):
        x = PX(n.call(3, opaque(dfh) + opaque(name))[0])
        assert x.u32() == 0, name
        return x.opq(), x.post_attr()

    srv, fake, n, root = up()
    assert len(root) == 32
    x = PX(n.call(1, opaque(root))[0])
    assert x.u32() == 0 and x.fattr()["type"] == 2, "root is a directory"
    big, a = lookup(n, root, b"big")
    assert a["size"] == 70000
    x = PX(n.call(6, opaque(big) + struct.pack(">QI", 69000, 2000))[0])
    assert x.u32() == 0; x.post_attr()
    assert (x.u32(), x.u32()) == (1000, 1), "a short read at the end, with eof"
    many, _ = lookup(n, root, b"many")
    names, cookie, verf, eof, calls = [], 0, b"\0" * 8, 0, 0
    while not eof:
        x = PX(n.call(16, opaque(many) + struct.pack(">Q", cookie) + verf + struct.pack(">I", 1024))[0])
        assert x.u32() == 0; x.post_attr(); calls += 1
        verf = x.b[x.o:x.o + 8]; x.o += 8
        while x.u32():
            x.u64(); names.append(x.opq()); cookie = x.u64()
        eof = x.u32()
    assert calls > 1 and len([s for s in names if s.startswith(b"f")]) == 300, (calls, len(names))
    huge, a = lookup(n, root, b"huge")
    assert a["size"] == 5000000000
    assert lookup(n, root, b"owned")[1]["uid"] == 70000
    x = PX(n.call(7, opaque(big) + struct.pack(">QII", 0, 4, 2) + opaque(b"oops"))[0])
    assert x.u32() == ERR_ROFS and fake.writes == 1, "a WRITE is refused and counted"
    srv.shutdown(); srv.server_close()

    srv, fake, n, root = up("--fh64", "--big-ids")
    assert len(root) == 64
    x = PX(n.call(1, opaque(root))[0]); x.u32()
    assert x.fattr()["fileid"] > 1 << 32
    srv.shutdown(); srv.server_close()

    srv, fake, n, root = up("--stale", "hello.txt")
    h, _ = lookup(n, root, b"hello.txt")
    assert PX(n.call(1, opaque(h))[0]).u32() == ERR_STALE
    srv.shutdown(); srv.server_close()

    srv, fake, n, root = up("--drop-after", "2")
    n.call(1, opaque(root)); n.call(1, opaque(root))
    try:
        n.call(1, opaque(root)); raise AssertionError("the connection should be gone")
    except (EOFError, OSError):
        pass
    srv.shutdown(); srv.server_close()

    srv, fake, n, root = up("--oversize", "FSINFO")
    assert n.call(19, opaque(root))[1] == 6000
    srv.shutdown(); srv.server_close()

    srv, fake, n, root = up("--change-after", "2")
    h, _ = lookup(n, root, b"hello.txt")
    x = PX(n.call(6, opaque(h) + struct.pack(">QI", 0, 100))[0]); x.u32(); x.post_attr()
    x.u32(); x.u32()
    assert x.opq() == b"Changed.\n"
    srv.shutdown(); srv.server_close()
    print("self-test: ok")


def main():
    a = args(sys.argv[1:])
    if a.self_test:
        return self_test()
    srv, fake = serve(a)
    fake.say("nfs3fake: port %d" % fake.port)
    while True:
        time.sleep(0.5)
        now = time.time()
        if now - fake.start > a.max_secs:
            break
        if a.idle_exit and fake.seen and now - fake.last > a.idle_exit:
            break
        if os.getppid() == 1:           # whoever started this has gone
            break
    fake.say("write-class calls: %d" % fake.writes)
    sys.exit(1 if fake.writes else 0)


if __name__ == "__main__":
    main()
