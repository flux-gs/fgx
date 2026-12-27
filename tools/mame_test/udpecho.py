#!/usr/bin/env python3
"""udpecho.py -- the host's end of the udpdirect test: a UDP server that gives
back what begins with an E and takes no notice of the rest.

Before every fifth echo it sends the client a datagram from another port, which a
connected socket must not be given.

As a test's host program (run.py `host_proc') it leaves by itself: --idle-exit S
ends it S seconds after the last datagram once one has come, --max-secs bounds
the whole run.  It prints how many it gave back.

  udpecho.py --self-test
"""
import argparse, socket, sys, threading, time


def serve(port, idle, most, ready=None):
    s = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
    s.bind(('', port))
    other = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
    s.settimeout(1)
    if ready:
        ready(s.getsockname()[1])
    start, last, n = time.monotonic(), None, 0
    while time.monotonic() - start < most and (last is None or time.monotonic() - last < idle):
        try:
            d, who = s.recvfrom(2048)
        except (socket.timeout, ConnectionError):
            continue
        last = time.monotonic()
        if d[:1] != b'E':
            continue
        n += 1
        if n % 5 == 0:
            other.sendto(b'E not from the port you called', who)
        s.sendto(d, who)
    return n


def self_test():
    got = {}
    up = threading.Event()
    t = threading.Thread(target=lambda: got.update(n=serve(0, 1, 20, lambda p: (got.update(port=p), up.set()))))
    t.start()
    up.wait(5)
    c = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
    c.settimeout(3)
    c.sendto(b'x', ('127.0.0.1', got['port']))
    strange = 0
    for i in range(10):
        c.sendto(b'E%d' % i, ('127.0.0.1', got['port']))
        d, who = c.recvfrom(100)
        if who[1] != got['port']:
            strange += 1
            d, who = c.recvfrom(100)
        assert d == b'E%d' % i, d
    t.join()
    assert (got['n'], strange) == (10, 2), (got, strange)
    print('udpecho: self-test ok')


a = argparse.ArgumentParser()
a.add_argument('--port', type=int, default=20491)
a.add_argument('--idle-exit', type=float, default=20)
a.add_argument('--max-secs', type=float, default=300)
a.add_argument('--self-test', action='store_true')
o = a.parse_args()
if o.self_test:
    self_test()
    sys.exit(0)
print('udpecho: %d echoes' % serve(o.port, o.idle_exit, o.max_secs), flush=True)
