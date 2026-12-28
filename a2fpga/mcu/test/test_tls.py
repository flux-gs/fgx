#!/usr/bin/env python3
"""Whole TLS sessions: cardmcud's requests $B4 to $B7 on one side, openssl's server on the other.

    test_tls.py build/cardmcud

Every request goes twice, and in one session over a link that loses things.
SPDX-License-Identifier: MIT
"""
import concurrent.futures, hashlib, os, select, socket, struct, subprocess, sys, tempfile, threading, time
sys.path.insert(0, os.path.dirname(__file__))
from test_host import Client

BEGIN, ROOT, TURN, END = 0xB4, 0xB5, 0xB6, 0xB7
WORKING, SHAKING, WANTROOT, OPEN, ENDED, FAILED, BUSY, GONE = range(8)
VERIFY, EOF = 0x2700, 0x7280
EXPIRED, WRONG_NAME, NOT_TRUSTED = 1, 4, 8
BODY = b"".join(hashlib.sha256(b"%d" % i).digest() for i in range(9000))    # 288,000 bytes


def sh(*a):
    subprocess.run(a, check=True, capture_output=True)


def certificates(d):
    """A root, one between, and a server's, for RSA and for curves; and two bad ones."""
    os.chdir(d)
    with open("ca.ext", "w") as f:
        f.write("basicConstraints=critical,CA:TRUE\n")
    with open("s.ext", "w") as f:
        f.write("subjectAltName=DNS:good.test\n")
    for kind, new in ("rsa", ["rsa:2048"]), ("ec", ["ec", "-pkeyopt", "ec_paramgen_curve:P-384"]):
        sh("openssl", "req", "-x509", "-newkey", *new, "-nodes", "-keyout", kind + "root.key", "-out", kind + "root.pem",
           "-subj", "/O=Test/CN=%s root" % kind, "-days", "30")
        for name, by, ext in (("mid", "root", "ca.ext"), ("srv", "mid", "s.ext")):
            sh("openssl", "req", "-newkey", *new, "-nodes", "-keyout", kind + name + ".key", "-out", "r.csr",
               "-subj", "/O=Test/CN=%s %s" % (kind, name))
            sh("openssl", "x509", "-req", "-in", "r.csr", "-CA", kind + by + ".pem", "-CAkey", kind + by + ".key",
               "-set_serial", str(2 + len(name + by + kind)), "-days", "20", "-extfile", ext, "-out", kind + name + ".pem")
        sh("openssl", "x509", "-in", kind + "root.pem", "-outform", "DER", "-out", kind + "root.der")


def subject(der):
    """A certificate's subject, as it is in it: the sixth part, for ours have a version."""
    def part(at):
        n, at = der[at + 1], at + 2
        if n & 0x80:
            k = n & 0x7F
            n, at = int.from_bytes(der[at:at + k], "big"), at + k
        return at, at + n
    at = part(part(0)[0])[0]
    for _ in range(5):
        at = part(at)[1]
    return der[at:part(at)[1]]


class Server:
    """openssl does the TLS and a thread the talking: BODY, and then the end, as how says."""
    def __init__(self, kind, *options, how="good"):
        s = socket.socket()
        s.bind(("127.0.0.1", 0))
        self.port = s.getsockname()[1]
        s.close()
        self.how = how
        self.proc = subprocess.Popen(["openssl", "s_server", "-accept", "127.0.0.1:%d" % self.port, "-cert", kind + "srv.pem",
            "-key", kind + "srv.key", "-cert_chain", kind + "mid.pem", "-quiet", "-naccept", "1", *options],
            stdin=subprocess.PIPE, stdout=subprocess.PIPE, stderr=subprocess.DEVNULL)
        for _ in range(200):
            if subprocess.run(["lsof", "-nPiTCP:%d" % self.port, "-sTCP:LISTEN"], capture_output=True).stdout:
                break
            time.sleep(0.02)
        self.heard = b""
        threading.Thread(target=self.talk, daemon=True).start()

    def talk(self):
        while not self.heard.endswith(b"\r\n\r\n"):
            c = os.read(self.proc.stdout.fileno(), 4096)
            if not c:
                return
            self.heard += c
        try:
            self.proc.stdin.write(BODY)
            self.proc.stdin.flush()
            if self.how == "good":
                self.proc.stdin.close()
        except OSError:
            pass


class Session:
    """What FGX's side will do.  Each request goes twice, and must have one answer."""
    def __init__(self, c, port, name="good.test", roots=(), flags=0, now=None, ident=None, twice=True, lossy=False):
        self.c, self.number, self.twice, self.asked = c, 0, twice, 0
        self.send = c.sure if lossy else c.two
        self.id = ident or os.urandom(4)
        self.roots, self.reason, self.verify, self.text, self.turns = roots, 0, 0, b"", 0
        self.state = self.ask(BEGIN, self.id + struct.pack("<IB", int(now or time.time()), flags) + name.encode())[0]
        self.s = socket.create_connection(("127.0.0.1", port)) if port else None

    def ask(self, op, args):
        a = self.send(op, args)
        if self.twice and op != BEGIN:
            assert self.send(op, args) == a, "another answer to the same request"
        return a

    def turn(self, net=b"", text=b"", closed=0):
        self.number = (self.number + 1) % 256
        self.turns += 1
        a = self.ask(TURN, self.id + struct.pack("<BBH", self.number, closed, len(net)) + net + text)
        assert a[0] == self.number and len(a) >= 12
        self.state, self.reason, self.verify, took, said, n = struct.unpack("<BHHHHH", a[1:12])
        return took, said, a[12:12 + n], a[12 + n:]

    def root(self, der, last):
        self.number = (self.number + 1) % 256
        self.state = self.ask(ROOT, self.id + bytes([self.number, last]) + der)[1]

    def run(self, say=b"", stop=None, cut=None):
        net, closed, got = b"", 0, 0
        self.s.settimeout(0)
        end = time.time() + 60
        while time.time() < end:
            if len(net) < 1900 and not closed:
                try:
                    more = self.s.recv(1900 - len(net))
                    closed = not more
                    net += more
                    got += len(more)
                    if cut and got > cut:
                        self.s.close()
                        closed, cut = 1, None
                except BlockingIOError:
                    pass
            took, said, out, text = self.turn(net, say[:100], closed and not net)
            net, say = net[took:], say[said:]
            if out:
                try:
                    self.s.setblocking(True)
                    self.s.sendall(out)
                    self.s.settimeout(0)
                except OSError:
                    closed = 1
            if self.state == WANTROOT:
                self.asked += 1
                fit = [r for r in self.roots if subject(r) == text]
                for i, r in enumerate(fit or [b""]):
                    self.root(r, i == max(len(fit), 1) - 1)
                continue
            self.text += text
            if self.state >= ENDED and not text and not out:
                return self
            if stop and len(self.text) >= stop:
                return self
            if not (text or net or say or closed) and self.state != WORKING:
                select.select([self.s], [], [], 1)
        raise AssertionError("no end, state %d, %d bytes" % (self.state, len(self.text)))

    def end(self):
        self.send(END, self.id)
        if self.s:
            self.s.close()


GET = b"GET / HTTP/1.0\r\nHost: good.test\r\n" + b"X-Long: %s\r\n" % (b"x" * 3000) + b"\r\n"


def main(prog):
    prog = os.path.abspath(prog)
    d = tempfile.mkdtemp()
    certificates(d)
    rsa, ec = (open(k + "root.der", "rb").read() for k in ("rsa", "ec"))
    def good(what, kind, *options, roots=(rsa, ec), **k):
        c, v = Client(prog), Server(kind, *options)
        assert c.two(0x81)[2] & 4, "it says that it has TLS"
        s = Session(c, v.port, roots=roots, **k).run(GET)
        assert (s.state, s.reason) == (ENDED, 0), (what, s.state, hex(s.reason), s.verify)
        assert s.text == BODY and v.heard == GET, (what, len(s.text), len(v.heard))
        s.end()
        c.proc.terminate()
        return "%s: %d turns, %d roots asked for" % (what, s.turns, s.asked)

    def fails(what, reason, verify, name="good.test", roots=(rsa, ec), now=None):
        c, v = Client(prog), Server("rsa")
        s = Session(c, v.port, name, roots, now=now).run(GET)
        assert (s.state, s.reason, s.verify) == (FAILED, reason, verify), (what, s.state, hex(s.reason), s.verify)
        assert s.text == b"" and v.heard == b"", what
        s.end()
        v.proc.kill()
        c.proc.terminate()
        return "%s: refused" % what

    def no_cipher():
        c, v = Client(prog), Server("rsa", "-tls1_2", "-cipher", "AES128-SHA256")
        s = Session(c, v.port, roots=(rsa,)).run(GET)
        assert s.state == FAILED and s.reason and not s.text
        v.proc.kill()
        c.proc.terminate()
        return "no cipher in common: refused"

    def cut_off():
        """No end that could be taken for the whole."""
        c, v = Client(prog), Server("rsa")
        s = Session(c, v.port, roots=(rsa,)).run(GET, cut=100000)
        assert s.state == FAILED and s.reason == EOF, (s.state, hex(s.reason))
        assert s.text == BODY[:len(s.text)] and 50000 < len(s.text) < len(BODY)
        v.proc.kill()
        c.proc.terminate()
        return "cut off: failed, after %d bytes" % len(s.text)

    def one_at_a_time():
        c, v = Client(prog), Server("rsa", how="silent")
        s = Session(c, v.port, roots=(rsa,)).run(GET, stop=len(BODY))
        assert s.text == BODY and s.state == OPEN
        assert Session(c, None).state == BUSY
        assert Session(c, None, ident=s.id).state == OPEN
        c.two(END, b"none")
        assert s.turn()[3] == b"" and s.state == OPEN
        s.end()
        s.turn()
        assert s.state == GONE
        v.proc.kill()
        c.proc.terminate()
        return "one session at a time"

    def lossy():
        c, v = Client(prog, "-l", "6"), Server("ec")
        c.again = 0
        s = Session(c, v.port, roots=(ec,), twice=False, lossy=True).run(GET, stop=60000)
        assert s.text == BODY[:len(s.text)] and c.again > 3
        v.proc.kill()
        c.proc.terminate()
        return "a link that loses one answer in six: %d bytes good, %d requests sent again" % (len(s.text), c.again)

    # Each has a cardmcud and a server of its own, so they need not wait for each other.
    with concurrent.futures.ThreadPoolExecutor(6) as pool:
        jobs = [pool.submit(f, *a, **k) for f, a, k in (
            (lossy, (), {}),
            (good, ("1.3, RSA", "rsa", "-tls1_3"), {}),
            (good, ("1.3, P-384", "ec", "-tls1_3"), {}),
            (good, ("1.3, AES-128-GCM", "rsa", "-tls1_3", "-ciphersuites", "TLS_AES_128_GCM_SHA256"), {}),
            (good, ("1.3, AES-256-GCM", "ec", "-tls1_3", "-ciphersuites", "TLS_AES_256_GCM_SHA384"), {}),
            (good, ("1.3, a second hello, P-256", "rsa", "-tls1_3", "-groups", "P-256"), {}),
            (good, ("1.2, ChaCha20", "rsa", "-tls1_2", "-cipher", "ECDHE-RSA-CHACHA20-POLY1305"), {}),
            (good, ("1.2, P-384", "ec", "-tls1_2"), {}),
            (good, ("two roots of one name", "rsa"), {"roots": (ec, rsa, rsa)}),
            (good, ("not checked, no root", "rsa"), {"roots": (), "flags": 1}),
            (good, ("not checked, wrong name", "rsa"), {"roots": (), "flags": 1, "name": "bad.test"}),
            (fails, ("unknown root", VERIFY, NOT_TRUSTED), {"roots": (ec,)}),
            (fails, ("wrong name", VERIFY, WRONG_NAME), {"name": "bad.test"}),
            (fails, ("too old", VERIFY, EXPIRED), {"now": time.time() + 25 * 86400}),
            (no_cipher, (), {}), (cut_off, (), {}), (one_at_a_time, (), {}))]
        for j in jobs:
            print("  " + j.result(), flush=True)
    print("tls: good")


main(sys.argv[1])
