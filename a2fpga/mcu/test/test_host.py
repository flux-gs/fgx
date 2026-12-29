#!/usr/bin/env python3
"""End to end: cardmcud on one side of a pty, a small client on the other.

    test_host.py build/cardmcud

Checks its answers to random requests against hashlib, the system's openssl and
X25519 in plain Python, then noise, long requests, Ctrl-C and a lost port.
SPDX-License-Identifier: MIT
"""
import hashlib, hmac, os, random, select, signal, struct, subprocess, sys
import tempfile, time

ALG = {1: "sha1", 2: "sha256", 3: "sha512"}
R = random.Random(int(os.environ.get("SEED", "1")))


def crc(data):
    c = 0xFFFF
    for b in data:
        c ^= b << 8
        for _ in range(8):
            c = (c << 1 ^ (0x1021 if c & 0x8000 else 0)) & 0xFFFF
    return c


def check(c, data):
    """Protocol 2's: CRC-16, $8005, low bit first."""
    for b in data:
        c ^= b
        for _ in range(8):
            c = c >> 1 ^ (0xA001 if c & 1 else 0)
    return c


def frame(payload):
    body = struct.pack("<H", len(payload)) + payload
    return b"\xa5" + body + struct.pack("<H", crc(body))


class Client:
    def __init__(self, prog, *options):
        self.fd, slave = os.openpty()
        self.proc = subprocess.Popen([prog, *options, os.ttyname(slave)],
                                     stdout=subprocess.PIPE, stderr=subprocess.STDOUT)
        self.out = b""
        while b"Ctrl-C" not in self.out:
            part = os.read(self.proc.stdout.fileno(), 4096)
            assert part, "cardmcud did not start: " + self.out.decode()
            self.out += part
        os.close(slave)
        self.buf, self.seq, self.here = b"", 0, []

    def write(self, data):
        while data:
            r, w, _ = select.select([self.fd], [self.fd], [], 5)
            assert r or w, "cardmcud stopped reading"
            if r:
                self.buf += os.read(self.fd, 65536)
            if w:
                data = data[os.write(self.fd, data[:512]):]

    def answer(self, timeout):
        """The next frame's payload, or None; events are noted on the way."""
        end = time.time() + timeout
        while True:
            while self.buf:
                if self.buf[0] == 0x5A and len(self.buf) >= 10:
                    ev, self.buf = self.buf[:10], self.buf[10:]
                    assert sum(ev) % 256 == 0 and ev[1:9] == bytes(8), ev
                    self.here.append(time.time())
                elif self.buf[0] == 0xA5 and len(self.buf) >= 3:
                    n = struct.unpack("<H", self.buf[1:3])[0] + 5
                    if len(self.buf) < n:
                        break
                    f, self.buf = self.buf[:n], self.buf[n:]
                    assert f == frame(f[3:-2]), "bad frame from cardmcud"
                    return f[3:-2]
                else:
                    assert self.buf[0] in (0x5A, 0xA5), self.buf[:20]
                    break
            left = end - time.time()
            if left <= 0 or not select.select([self.fd], [], [], left)[0]:
                return None
            self.buf += os.read(self.fd, 65536)

    def ask(self, op, args=b"", timeout=10, status=0):
        self.seq = (self.seq + 1) % 256
        self.write(frame(bytes([self.seq, op]) + args))
        a = self.answer(timeout)
        assert a is not None, "no answer to op %#x" % op
        assert a[0] == self.seq and a[1] == status, (op, a[:2])
        return a[2:]


    def two(self, op, args=b"", status=0):
        """A request of protocol 2: checked both ways."""
        self.seq = (self.seq + 1) % 256
        q = bytes([self.seq, op]) + args
        c = check(0xFFFF, q)
        self.write(frame(q + struct.pack("<H", c)))
        a = self.answer(10)
        assert a is not None, "no answer to op %#x" % op
        assert check(c, a) == 0, "an answer to something else"
        assert a[0] == self.seq and a[1] == status, (hex(op), a[:2])
        return a[2:-2]


    def hear(self, until):
        """What comes by then, added to self.buf."""
        while (left := until - time.time()) > 0:
            if select.select([self.fd], [], [], left)[0]:
                self.buf += os.read(self.fd, 65536)
                return

    def sure(self, op, args=b"", status=0):
        """As two(), over a link that loses things, and as FGX's driver will do it:
        any trouble, and the same request goes again under the same number, after
        a silence in which a late answer comes to nothing."""
        self.seq = (self.seq + 1) % 256
        q = bytes([self.seq, op]) + args
        c = check(0xFFFF, q)
        for self.tries in range(1, 21):
            self.buf = b""
            self.write(frame(q + struct.pack("<H", c)))
            end = time.time() + 0.3
            while time.time() < end:
                self.hear(end)
                for i in range(len(self.buf) - 5):
                    n = struct.unpack("<H", self.buf[i + 1:i + 3])[0] + 5
                    f = self.buf[i:i + n]
                    if f[0] == 0xA5 and len(f) == n and f == frame(f[3:-2]):
                        a = f[3:-2]
                        if len(a) < 4 or check(c, a) or a[0] != self.seq:
                            end = 0                     # good only to the card
                            break
                        assert a[1] == status, (hex(op), a[:2])
                        self.again += self.tries - 1
                        return a[2:-2]
            end = time.time() + 0.4
            while time.time() < end:
                self.hear(end)
        assert False, "no luck in 20 tries"


ECHO, ABOUT, RAND, DIGEST, SEAL, OPEN, STRETCH, DH, EDPUB, EDSIGN, EDCHECK = \
    range(0x80, 0x8B)
CTR, CTS, CHACHA, LENGTH, POLY = 1, 2, 3, 4, 4


def pieces(two, op, cipher, mac, taglen, ckey, mkey, pre, iv, data, tag=b"",
           piece=1664, status=0):
    """A whole message by SEAL or OPEN: the data, the tag and the last iv."""
    out, state, at = b"", b"", 0
    while True:
        first, last = at == 0, len(data) - at <= piece + 16 * (cipher == CTS)
        part = data[at:] if last else data[at:at + piece]
        a = two(op, bytes([cipher, mac, first | last << 1, taglen, len(ckey),
                           len(mkey), len(pre) if first else 0]) + iv + ckey +
                mkey + (pre if first else state) +
                (tag if op == OPEN and last else b"") + part,
                status=status if last else 0)
        if last and status:
            return None
        n = len(part) if cipher else 0
        iv, state, out = a[:16], a[16:len(a) - n], out + a[len(a) - n:]
        at += len(part)
        if last:
            return out, state, iv


def poly1305(key, msg):
    r = int.from_bytes(key[:16], "little") & 0x0FFFFFFC0FFFFFFC0FFFFFFC0FFFFFFF
    h = 0
    for i in range(0, len(msg), 16):
        h = (h + int.from_bytes(msg[i:i + 16] + b"\1", "little")) * r % (2**130 - 5)
    return ((h + int.from_bytes(key[16:], "little")) % 2**128).to_bytes(16, "little")


def chacha(key, nonce, block, data):
    return subprocess.run(["openssl", "enc", "-chacha20", "-K", key.hex(), "-iv",
                           (struct.pack("<Q", block) + nonce).hex()], input=data,
                          stdout=subprocess.PIPE, check=True).stdout


def ssh_chacha(key, seq, packet):
    """chacha20-poly1305@openssh.com, as OpenSSH's PROTOCOL.chacha20poly1305 has it."""
    nonce = struct.pack(">Q", seq)
    out = chacha(key[32:], nonce, 0, packet[:4]) + chacha(key[:32], nonce, 1, packet[4:])
    return out, poly1305(chacha(key[:32], nonce, 0, bytes(32)), out)


def digest(two, alg, msg, piece=1920):
    state, at = b"", 0
    while True:
        last = len(msg) - at <= piece
        state = two(DIGEST, bytes([alg, (at == 0) | last << 1]) + state +
                    msg[at:at + piece])
        at += piece
        if last:
            return state


def stretch(two, alg, rounds, pw, salt, n):
    key, size = b"", {1: 20, 2: 32}[alg]
    for block in range(1, (n - 1) // size + 2):
        ut, left = b"", rounds
        while left:
            k = min(left, 2048)
            ut = two(STRETCH, struct.pack("<BBHB", alg, left == rounds, k, len(pw)) +
                     pw + (ut or struct.pack(">I", block) + salt))
            left -= k
        key += ut[size:]
    return key[:n]


def openssl_ed25519(seed, msg):
    """Its public key and signature, or None if it cannot."""
    with tempfile.TemporaryDirectory() as d:
        key, m = os.path.join(d, "key"), os.path.join(d, "msg")
        with open(key, "wb") as f:
            f.write(bytes.fromhex("302e020100300506032b657004220420") + seed)
        with open(m, "wb") as f:
            f.write(msg)
        a = subprocess.run(["openssl", "pkey", "-inform", "DER", "-in", key, "-pubout",
                            "-outform", "DER"], capture_output=True)
        b = subprocess.run(["openssl", "pkeyutl", "-sign", "-rawin", "-keyform", "DER",
                            "-inkey", key, "-in", m], capture_output=True)
        return None if a.returncode or b.returncode else (a.stdout[-32:], b.stdout)


def cross_check_two(c):
    done = dict.fromkeys(("digest", "seal", "stretch", "ed25519"), 0)
    for i in range(300):
        alg = R.choice((1, 2, 3))
        msg = R.randbytes(R.choice((0, R.randrange(300), R.randrange(9000))))
        assert digest(c.two, alg, msg, R.choice((128, 1920))) == \
            hashlib.new(ALG[alg], msg).digest()
        done["digest"] += 1
    for i in range(300):
        alg, pre = R.choice((1, 2, 3)), R.randbytes(R.randrange(21))
        ck, mk = R.randbytes(R.choice((16, 24, 32))), R.randbytes(R.randrange(129))
        iv = R.randbytes(R.randrange(17)).ljust(16, b"\xff")
        msg = R.randbytes(R.choice((0, R.randrange(300), R.randrange(6000))))
        want = openssl_aes(4, ck, iv, msg) if msg else b""
        tag = hmac.new(mk, pre + msg, ALG[alg]).digest()
        tag = tag[:R.randrange(1, len(tag) + 1)]
        piece = R.choice((128, 1664))
        end = (int.from_bytes(iv, "big") + (len(msg) + 15) // 16) % 2**128
        assert pieces(c.two, SEAL, CTR, alg, len(tag), ck, mk, pre, iv, msg,
                      piece=piece) == (want, tag, end.to_bytes(16, "big"))
        assert pieces(c.two, OPEN, CTR, alg, len(tag), ck, mk, pre, iv, want, tag,
                      piece)[0] == msg
        done["seal"] += 1
    for i in range(60):
        alg, rounds, n = R.choice((1, 2)), R.randrange(1, 9000), R.randrange(1, 80)
        salt, pw = R.randbytes(R.randrange(256)), R.randbytes(R.randrange(256))
        assert stretch(c.two, alg, rounds, pw, salt, n) == \
            hashlib.pbkdf2_hmac(ALG[alg], pw, salt, rounds, n)
        done["stretch"] += 1
    for i in range(25):
        seed, msg = R.randbytes(32), R.randbytes(R.randrange(1949))
        want = openssl_ed25519(seed, msg)
        if want is None:
            print("  this openssl has no Ed25519")
            break
        assert (c.two(EDPUB, seed), c.two(EDSIGN, seed + msg)) == want
        c.two(EDCHECK, want[0] + want[1] + msg)
        done["ed25519"] += 1
    # The longest packet ssh must take (RFC 4253, 6.1), both ways it may come.
    packet, key, seq = R.randbytes(35000), R.randbytes(64), R.randrange(2**32)
    pre, iv = struct.pack(">I", seq), R.randbytes(16)
    got = pieces(c.two, SEAL, CTR, 2, 32, key[:32], key[32:], pre, iv, packet)
    assert got[0] == openssl_aes(4, key[:32], iv, packet)
    assert got[1] == hmac.new(key[32:], pre + packet, "sha256").digest()
    iv = struct.pack(">Q", seq) + bytes(8)
    assert pieces(c.two, SEAL, CHACHA, POLY, 16, key, b"", b"", iv, packet)[:2] == \
        ssh_chacha(key, seq, packet)
    print("  protocol 2, the same:", done, "and packets of 35,000 bytes")


def check_loss(prog):
    """One answer in four spoiled, four ways, and still every one is right."""
    c = Client(prog, "-l", "4", "-w", "600")
    c.again, n = 0, 0
    assert c.sure(ABOUT)[0] == 2
    for i in range(15):
        msg, key = R.randbytes(R.randrange(4000)), R.randbytes(64)
        iv, packet = struct.pack(">Q", i) + bytes(8), msg + b"abcd"
        assert c.sure(ECHO, msg[:2000]) == msg[:2000]
        assert digest(c.sure, 2, msg) == hashlib.sha256(msg).digest()
        want, tag = ssh_chacha(key, i, packet)
        assert pieces(c.sure, SEAL, CHACHA, POLY, 16, key, b"", b"", iv, packet)[:2] \
            == (want, tag)
        assert pieces(c.sure, OPEN, CHACHA, POLY, 16, key, b"", b"", iv, want,
                      tag)[0] == packet
        assert stretch(c.sure, 1, 4096, b"pw", msg[:9], 32) == \
            hashlib.pbkdf2_hmac("sha1", b"pw", msg[:9], 4096, 32)
        assert c.sure(DH, key) == x25519(key[:32], key[32:])
        sig = c.sure(EDSIGN, key[:32] + msg[:500])
        c.sure(EDCHECK, c.sure(EDPUB, key[:32]) + sig + msg[:500])
        assert len(c.sure(RAND, b"\x20\0")) == 32
    c.proc.send_signal(signal.SIGINT)
    assert c.proc.wait(5) == 0
    said = c.proc.stdout.read().decode().strip().splitlines()[-1]
    served, spoiled = [int(w) for w in said.replace(",", "").split() if w.isdigit()]
    assert spoiled >= 60 and c.again == spoiled, (said, c.again)
    print("  every answer right, and", said)


def check_chacha(c):
    assert poly1305(bytes.fromhex(
        "85d6be7857556d337f4452fe42d506a80103808afb0db2fd4abff6af4149f51b"),
        b"Cryptographic Forum Research Group").hex() == \
        "a8061dc1305136c6c22b8baf0c0127a9"              # RFC 8439, 2.5.2
    for i in range(200):
        key = R.randbytes(64)
        seq = (0, 1, 2**32 - 1, R.randrange(2**32))[i % 4]
        n = R.choice((4, 5, R.randrange(4, 300), R.randrange(4, 6001), 4 + 1664))
        packet, piece = R.randbytes(n), (1664, 128)[i % 2]
        iv = struct.pack(">Q", seq) + bytes(8)
        want, tag = ssh_chacha(key, seq, packet)
        got = pieces(c.two, SEAL, CHACHA, POLY, 16, key, b"", b"", iv, packet,
                     piece=piece)
        assert got == (want, tag, iv[:8] + struct.pack("<Q", n)), (i, n, piece)
        assert pieces(c.two, OPEN, CHACHA, POLY, 16, key, b"", b"", iv, want, tag,
                      piece)[0] == packet
        head = bytes([LENGTH, 0, 3, 0, 64, 0, 0]) + iv + key
        assert c.two(OPEN, head + want[:4])[16:] == packet[:4]
        assert c.two(SEAL, head + packet[:4])[16:] == want[:4]
        k = R.randrange(16)
        bad = tag[:k] + bytes([tag[k] ^ 1]) + tag[k + 1:]
        pieces(c.two, OPEN, CHACHA, POLY, 16, key, b"", b"", iv, want, bad, piece, 5)
        late = struct.pack(">Q", seq + 1) + bytes(8)
        pieces(c.two, OPEN, CHACHA, POLY, 16, key, b"", b"", late, want, tag, piece, 5)
        want = bytes([want[0] ^ 1]) + want[1:]
        pieces(c.two, OPEN, CHACHA, POLY, 16, key, b"", b"", iv, want, tag, piece, 5)
    print("  200 ssh packets sealed and opened as openssl's ChaCha20 has them")


def openssl_aes(mode, key, iv, data):
    name = ["ecb", "ecb", "cbc", "cbc", "ctr"][mode]
    cmd = ["openssl", "enc", "-d" if mode in (1, 3) else "-e", "-nopad",
           "-aes-%d-%s" % (len(key) * 8, name), "-K", key.hex()]
    if name != "ecb":
        cmd += ["-iv", iv.hex()]
    return subprocess.run(cmd, input=data, stdout=subprocess.PIPE, check=True).stdout


def x25519(k, u):
    p = 2**255 - 19
    k = int.from_bytes(k, "little") & ~7 & (2**254 - 1) | 2**254
    x1 = int.from_bytes(u, "little") % 2**255
    x2, z2, x3, z3 = 1, 0, x1, 1
    for t in range(254, -1, -1):
        bit = k >> t & 1
        if bit:
            x2, z2, x3, z3 = x3, z3, x2, z2
        a, b, c, d = x2 + z2, x2 - z2, x3 + z3, x3 - z3
        aa, bb, da, cb = a * a, b * b, d * a, c * b
        e = aa - bb
        x3, z3 = (da + cb)**2 % p, x1 * (da - cb)**2 % p
        x2, z2 = aa * bb % p, e * (aa + 121665 * e) % p
        if bit:
            x2, z2, x3, z3 = x3, z3, x2, z2
    return (x2 * pow(z2, p - 2, p) % p).to_bytes(32, "little")


def cross_check(c):
    done = dict.fromkeys(("hash", "stream", "hmac", "pbkdf2", "aes", "x25519"), 0)
    for i in range(600):
        alg = R.choice((1, 2, 3))
        n = R.choice((R.randrange(300), R.randrange(2045)))
        msg = R.randbytes(n)
        assert c.ask(0x13, bytes([alg]) + msg) == hashlib.new(ALG[alg], msg).digest()
        done["hash"] += 1
        key = R.randbytes(R.randrange(256))
        msg = msg[:2044 - len(key)]
        assert c.ask(0x20, bytes([alg, len(key)]) + key + msg) == \
            hmac.new(key, msg, ALG[alg]).digest()
        done["hmac"] += 1
    for i in range(60):
        alg, slot, h = R.choice((1, 2, 3)), R.randrange(4), None
        h = hashlib.new(ALG[alg])
        c.ask(0x10, bytes([slot, alg]))
        for _ in range(R.randrange(8)):
            part = R.randbytes(R.randrange(2046))
            h.update(part)
            assert c.ask(0x11, bytes([slot]) + part) == b""
        assert c.ask(0x12, bytes([slot])) == h.digest()
        c.ask(0x12, bytes([slot]), status=3)
        done["stream"] += 1
    for i in range(60):
        alg, rounds, n = R.choice((1, 2, 3)), R.randrange(1, 300), R.randrange(1, 256)
        salt, pw = R.randbytes(R.randrange(256)), R.randbytes(R.randrange(300))
        assert c.ask(0x40, struct.pack("<BIBB", alg, rounds, n, len(salt)) + salt + pw) \
            == hashlib.pbkdf2_hmac(ALG[alg], pw, salt, rounds, n)
        done["pbkdf2"] += 1
    for i in range(300):
        key = R.randbytes(R.choice((16, 24, 32)))
        mode, slot, iv = i % 5, R.randrange(4), R.randbytes(16)
        if i % 3 == 0:                          # so that the count carries
            iv = iv[:R.randrange(16)].ljust(16, b"\xff")
        n = R.randrange(1, 2029) if mode == 4 else 16 * R.randrange(1, 127)
        data = R.randbytes(n)
        c.ask(0x30, bytes([slot, len(key)]) + key)
        cut = 16 * R.randrange(n // 16 + 1)     # in two requests
        a = c.ask(0x31, bytes([slot, mode]) + iv + data[:cut])
        b = c.ask(0x31, bytes([slot, mode]) + a[:16] + data[cut:])
        assert a[16:] + b[16:] == openssl_aes(mode, key, iv, data), (mode, n, cut)
        done["aes"] += 1
    for i in range(100):
        k, u = R.randbytes(32), R.randbytes(32)
        assert c.ask(0x50, k + u) == x25519(k, u)
        done["x25519"] += 1
    print("  same answers as hashlib, openssl and Python:", done)


def main(prog):
    c = Client(prog)
    info = c.ask(0x01)
    assert info[0] == 2
    print("  info:", info[1:].decode())
    whole = R.randbytes(2046)
    assert c.ask(0x00, whole) == whole
    a, b = c.ask(0x02, b"\xfe\x07"), c.ask(0x02, b"\xfe\x07")
    assert len(a) == len(b) == 2046 and a != b and len(set(a)) > 200
    c.ask(0x77, status=1)
    cross_check(c)
    cross_check_two(c)
    check_chacha(c)

    # Noise between requests, some of it like the head of a long frame.
    for i in range(60):
        noise = R.randbytes(R.randrange(200))
        if i % 4 == 0:
            noise += b"\xa5\x00\x08"
        c.write(noise)
        assert c.ask(0x00, b"hello %d" % i) == b"hello %d" % i
    # A request with a bad CRC gets no answer, and the next one does.
    f = bytearray(frame(b"\x01\x00abc"))
    f[5] ^= 1
    c.write(bytes(f))
    assert c.answer(0.5) is None
    assert c.ask(0x00, b"after") == b"after"
    print("  survives noise")

    # "I am here" twice a second, through a request that takes seconds too.
    c.here = []
    t = time.time()
    rounds = 2500000
    while time.time() - t < 3:
        key = c.ask(0x40, struct.pack("<BIBB", 2, rounds, 32, 4) + b"saltpw", 60)
    c.answer(0.6)
    gaps = [y - x for x, y in zip(c.here, c.here[1:])]
    print("  %d events, gaps %.2f to %.2f s; %d rounds at %.0f a second" %
          (len(c.here), min(gaps), max(gaps), rounds, rounds / (time.time() - t)))
    assert max(gaps) < 1.0 and min(gaps) > 0.3
    assert key == hashlib.pbkdf2_hmac("sha256", b"pw", b"salt", rounds, 32)

    c.proc.send_signal(signal.SIGINT)
    assert c.proc.wait(5) == 0
    print("  Ctrl-C:", c.proc.stdout.read().decode().strip())

    c = Client(prog)
    c.ask(0x00)
    os.close(c.fd)
    assert c.proc.wait(5) == 1
    print("  port lost:", c.proc.stdout.read().decode().strip().splitlines()[0])
    check_loss(prog)
    assert subprocess.run([prog, "/nonexistent"], stderr=subprocess.PIPE).returncode == 1
    for bad in ([], ["-l", "0", "x"], ["-l", "x", "x"], ["-w", "-1", "x"], ["-z", "x"]):
        assert subprocess.run([prog] + bad, stderr=subprocess.PIPE).returncode == 2
    print("host: good")


if __name__ == "__main__":
    main(sys.argv[1])
