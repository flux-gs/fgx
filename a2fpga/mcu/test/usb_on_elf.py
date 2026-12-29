#!/usr/bin/env python3
# SPDX-License-Identifier: MIT
"""usb_on_elf.py cardmcu_bl616.elf [ms [late [away [who]]]] -- the BL616's program itself, as it was linked,
asked for its USB port and run against a made-up EHCI port with a hub, a keyboard, a mouse,
a DualSense and a card reader.  The DualSense's place for reports is its fourth, after three
for sound; what the program tells it is looked at, and a rumble must end by itself.

It wants pip's unicorn and pyelftools.  Memory that nobody clears is full of $A5; a USB
register that is looked at while the block has no clock ends the run, and so do an access
to memory that is not there, a function that does not come back, and an interrupt that does
not end.  The hub's first word of its ports is spoiled.  The hub is noticed `late' ms after the port was reset, 20 if it does not say; at
0 the driver forgets it.  From `away' ms on nobody looks at the port for half a minute, as while
the FPGA gets a new program, and no interrupt is taken.  The end is good if all were found, what they sent came in, and
the reader's card was only read.

With `xbox' for who, the hub has an Xbox One's controller, which says nothing before it has been
started, and is deaf for two seconds as one is that was plugged in when the card began, a 360's with all its four interfaces, a keyboard and a reader; with `hid', a gamepad that is
known by its descriptor and a DualSense; with `odd', three that say of themselves what is not so,
and that gamepad; with `straight', that gamepad with no hub, deaf for two seconds.
"""
import sys, struct, ctypes
from elftools.elf.elffile import ELFFile
from unicorn import *
from unicorn.riscv_const import *
elf = ELFFile(open(sys.argv[1], 'rb')); MS = int(sys.argv[2]) if len(sys.argv) > 2 else 6000; LATE = int(sys.argv[3]) if len(sys.argv) > 3 else 20
AWAY = int(sys.argv[4]) if len(sys.argv) > 4 else MS
WHO = sys.argv[5] if len(sys.argv) > 5 else ''
sy = {}
for s in elf.get_section_by_name('.symtab').iter_symbols():
    sy.setdefault(s.name, []).append((s['st_value'], s['st_size']))
def sym(n, size=None): return next(v for v, z in sy[n] if size in (None, z))
uc = Uc(UC_ARCH_RISCV, UC_MODE_RISCV32)
R = 0x80000; ram = (ctypes.c_ubyte * R)(*([0xA5] * R))
for a in (0x22F80000, 0x62F80000 + 0): uc.mem_map_ptr(a, R, UC_PROT_ALL, ram)
uc.mem_map(0x63000000, 0x40000); uc.mem_write(0x63000000, b'\xA5' * 0x40000)
uc.mem_map(0xA0000000, 0x100000); uc.mem_map(0x90000000, 0x40000)
uc.mem_map(0x23000000, 0x80000)
uc.mem_map(0xE0800000, 0x4000)
STOP = 0x90000100; uc.mem_write(0x90000000, struct.pack('<I', 0x8082)); uc.mem_write(0x90015000, struct.pack('<I', 0x90000000) * 1024)
for s in elf.iter_sections():
    if s['sh_flags'] & 2 and s['sh_size']:
        a = s['sh_addr']
        if s['sh_type'] == 'SHT_NOBITS' or s.name in ('ram_nocache_noinit', 'ram_noinit', 'wifi_bss'):
            if s.name == 'ram_bss': uc.mem_write(a, bytes(s['sh_size']))
        elif 0x62F80000 <= a < 0x63040000 or 0xA0000000 <= a < 0xA0100000: uc.mem_write(a, s.data())
r32 = lambda a: struct.unpack('<I', uc.mem_read(a, 4))[0]
w32 = lambda a, v: uc.mem_write(a, struct.pack('<I', v & 0xffffffff))
class Stall(Exception): pass
fault = [None]
def stop(why): fault[0] = fault[0] or why; uc.emu_stop()
us = [1000000]; glb = {}; usb = {}
E = dict(cmd=0, sts=0x1000, intr=0, per=0, asy=0, port=0)
def glb_r(u, o, n, d): return glb.get(o & ~3, 0) >> (8 * (o & 3))
def glb_w(u, o, n, v, d): glb[o & ~3] = v
def usb_r(u, o, n, d):
    o += 0
    if not glb.get(0x584, 0) >> 13 & 1: stop('STALL: read of USB register %#x without a clock' % o); return 0
    if o < 0x10:
        cap = struct.pack('<BBHIII', 0x10, 0, 0x100, 1, 0, 0); return int.from_bytes(cap[o:o + n], 'little')
    return {0x10: E['cmd'], 0x14: E['sts'] | (0 if E['cmd'] & 1 else 0x1000) | (E['cmd'] & 0x30) << 10, 0x18: E['intr'], 0x1c: us[0] // 125,
            0x24: E['per'], 0x28: E['asy'], 0x30: E['port'], 0x80: 2 << 22 | usb.get(0x80, 0)}.get(o, usb.get(o, 0))
def usb_w(u, o, n, v, d):
    if not glb.get(0x584, 0) >> 13 & 1: stop('STALL: write of USB register %#x without a clock' % o); return
    if o == 0x10:
        if v & 2:
            v = 0; E['sts'] = 0
            if LATE: E['at'] = us[0] + LATE * 1000
            else: attach()
        if v & 0x40: E['sts'] |= 0x20; v &= ~0x40
        E['cmd'] = v
    elif o == 0x14: E['sts'] &= ~(v & 0x3f)
    elif o == 0x18: E['intr'] = v
    elif o == 0x24: E['per'] = v
    elif o == 0x28: E['asy'] = v
    elif o == 0x30:
        p = E['port']; p &= ~(v & 0x2a)
        if v & 0x100: p = p & ~4 | 0x100; hub.reset()
        elif p & 0x100: p = p & ~0x100 | 4
        E['port'] = p
    else: usb[o] = v
def attach(): E['port'] |= 3; E['sts'] |= 4
def tim_r(u, o, n, d):
    us[0] += 1
    return us[0] >> 32 if o == 0xffc else us[0] & 0xffffffff if o == 0xff8 else 0
uc.mmio_map(0x20000000, 0x10000, glb_r, None, glb_w, None); uc.mmio_map(0x20072000, 0x1000, usb_r, None, usb_w, None)
uc.mmio_map(0xE000B000, 0x1000, tim_r, None, lambda *a: None, None)
def bad(u, t, a, n, v, d): fault[0] = fault[0] or 'TRAP: access type %d to %#x at pc %#x' % (t, a, u.reg_read(UC_RISCV_REG_PC)); return False
uc.hook_add(UC_HOOK_MEM_INVALID, bad); uc.hook_add(UC_HOOK_INTR, lambda u, n, d: stop('TRAP: exception %d at %#x' % (n, u.reg_read(UC_RISCV_REG_PC))))

# ---- devices
def cfg(ifs, attr=0xe0, ma=100): b = b''.join(ifs); return struct.pack('<BBHBBBBB', 9, 2, 9 + len(b), len([1 for i in ifs if i[1] == 4]), 1, 0, attr, ma // 2) + b
class Dev:
    def __init__(s, name, speed, vid, pid, cls, conf, mps0=64, reports=()):
        s.name, s.speed, s.conf, s.reports = name, speed, conf, list(reports)
        s.dd = struct.pack('<BBHBBBBHHHBBBB', 18, 1, 0x200, cls, 0, 1 if cls == 9 else 0, mps0, vid, pid, 0x100, 0, 0, 0, 1); s.reset()
    simple = False; deaf = 0            # nothing answers before then, in us
    def reset(s): s.addr = 0; s.live = True; s.configured = 0; s.data = b''
    def setup(s, p):
        rt, rq, val, idx, ln = struct.unpack('<BBHHH', p); s.after = None; s.data = b''
        if rt == 0x80 and rq == 6: s.data = {1: s.dd, 2: s.conf}.get(val >> 8, None)
        elif rt == 0 and rq == 5: s.after = lambda: setattr(s, 'addr', val)
        elif rt == 0 and rq == 9: s.configured = val
        elif rt == 1 and rq == 11: pass
        else: s.data = s.own(rt, rq, val, idx, ln)
        if s.data is None: log('   %s STALLS %02x %02x %04x %04x %d' % (s.name, rt, rq, val, idx, ln)); return False
        s.data = s.data[:ln]; return True
    def own(s, rt, rq, val, idx, ln):
        if rt == 0x81 and rq == 6: return bytes(63)
        if rt == 0x21:
            if rq == 0x0b: s.simple = (val, idx) == (0, 0)
            return b''
    def intr(s, ep, n): return s.reports.pop(0) if s.reports and s.configured else None
class Hub(Dev):
    asked = 0
    def __init__(s, kids): s.kids = kids; s.st = {i + 1: 1 for i in range(len(kids))}; s.ch = {i + 1: 0 for i in s.st}; Dev.__init__(s, 'hub', 2, 0x05e3, 0x0608, 9, cfg([bytes([9, 4, 0, 0, 1, 9, 0, 0, 0, 7, 5, 0x81, 3, 1, 0, 12])]))
    def reset(s): Dev.reset(s); s.st = {i: 0 for i in range(1, 5)}; s.ch = {i: 0 for i in range(1, 5)}; [setattr(k, 'live', False) for k in s.kids]
    def own(s, rt, rq, val, idx, ln):
        if rt == 0xa0 and rq == 6: return bytes([9, 0x29, 4, 0xe0, 0, 50, 100, 0, 0xff])
        if rt == 0xa0 and rq == 0: return bytes(4)
        if rt == 0xa3: return struct.pack('<HH', s.st[idx], s.ch[idx])
        k = s.kids[idx - 1] if 0 < idx <= len(s.kids) else None
        if rt == 0x23 and rq == 3:
            if val == 8:
                s.st[idx] |= 0x100
                if k: s.st[idx] |= 1; s.ch[idx] |= 1
            if val == 4 and k: k.reset(); s.st[idx] = 0x103 | {0: 0, 1: 0x200, 2: 0x400}[k.speed]; s.ch[idx] |= 0x10
            return b''
        if rt == 0x23 and rq == 1:
            if val >= 16: s.ch[idx] &= ~(1 << val - 16)
            if val == 1 and k: s.st[idx] &= ~2; k.live = False
            return b''
        if rt == 0x20: return b''
    def intr(s, ep, n):
        s.asked += 1
        if s.asked == 1: return 'spoiled'
        m = sum(1 << i for i in s.ch if s.ch[i]); return bytes([m]) if m else None
hid = lambda sub, pro, ep, mps, iv, rl=63: bytes([9, 4, 0, 0, 1, 3, sub, pro, 0, 9, 0x21, 0x11, 1, 0, 1, 0x22, rl, 0, 7, 5, ep, 3, mps, 0, iv])
class Pad(Dev):
    """One at high speed, and its own program's version is 4.70."""
    told = []; asked = 0
    def own(s, rt, rq, val, idx, ln):
        if (rt, rq, val) == (0xa1, 1, 0x320): s.asked += idx == 3; return bytes([0x20]) + bytes(43) + b'\x46\x04' + bytes(18) if idx == 3 else None
        return Dev.own(s, rt, rq, val, idx, ln) if (rt, idx) != (0x21, 0) else None
    def out(s, ep, p): assert ep == 3 and p[0] == 2, 'told %d %s' % (ep, p.hex()); s.told = s.told + [p]; log('   pad is told ' + p.hex())
sound = lambda n, ep: bytes([9, 4, n, 0, 0, 1, 2, 0, 0, 9, 4, n, 1, 1, 1, 2, 0, 0, 7, 5, ep, 9, 0xc4, 0, 4])
# The real one's: left in the buffer that all share, it is an interface 51 to CherryUSB behind
# the 32 or 34 bytes that the next device has to say.
SPEAKER = bytes([10, 0x24, 1, 0, 1, 0x49, 0, 2, 1, 2, 12, 0x24, 2, 1, 1, 1, 6, 4, 0x33, 0, 0, 0])
PADDED = bytes([1, 0, 255, 128, 128, 200, 0, 1, 0x28, 1, 0, 0]) + bytes(21) + b'\x80' + bytes(19) + b'\x07' + bytes(10)
kids = [Dev('keyboard', 0, 0x046d, 0xc31c, 0, cfg([hid(1, 1, 0x81, 8, 10)]), 8, [bytes([0, 0, 4, 0, 0, 0, 0, 0]), bytes(8)]),
        Dev('mouse', 1, 0x046d, 0xc077, 0, cfg([hid(1, 2, 0x81, 4, 10)]), 8, [bytes([1, 5, 0xfb, 0])]),
        Pad('pad', 2, 0x054c, 0x0ce6, 0, cfg([bytes([9, 4, 0, 0, 0, 1, 1, 0, 0]) + SPEAKER, sound(1, 1), sound(2, 0x82),
            bytes([9, 4, 3, 0, 2, 3, 0, 0, 0, 9, 0x21, 0x11, 1, 0, 1, 0x22, 0x21, 1, 7, 5, 0x84, 3, 64, 0, 6, 7, 5, 3, 3, 64, 0, 6])], 0xc0, 500), 64, [PADDED])]
class Reader(Dev):
    """Bulk-only storage: a slot with nothing in it, and one whose card takes a while.  Anything
    but a look ends the run."""
    def own(s, rt, rq, val, idx, ln): return bytes([1]) if (rt, rq) == (0xa1, 0xfe) else None
    def reset(s): Dev.reset(s); s.q = []; s.noes = 14
    def out(s, ep, p):
        sig, tag, n, fl, lun, cl = struct.unpack('<IIIBBB', p[:15]); c = p[15:31]; no = 0; r = b''
        assert sig == 0x43425355 and len(p) == 31 and lun < 2
        if c[0] == 0x12: r = b'\0\x80\6\2\x1f\0\0\0' + b'MADE UP ' + b'READER %d        ' % lun + b'1.00'
        elif c[0] == 0: no = lun == 0 or s.noes > 0; s.noes -= lun
        elif c[0] == 3: r = bytes([0x70, 0, 2, 0, 0, 0, 0, 10, 0, 0, 0, 0, 0x3a if lun == 0 else 4, 1, 0, 0, 0, 0])
        elif lun and c[0] == 0x25: r = struct.pack('>II', 60000000 - 1, 512)
        elif lun and c[0] == 0x28 and c[2:6] == bytes(4) and c[7:9] == b'\0\1': r = bytes(446) + struct.pack('<BBBBBBBBII', 0, 0, 0, 0, 12, 0, 0, 0, 2048, 59997952) + bytes(48) + b'\x55\xaa'
        else: stop('disk %d was told %s' % (lun, c.hex())); return
        s.q += ([r[:n]] if n else []) + [struct.pack('<IIIB', 0x53425355, tag, n - len(r[:n]), no)]
    def intr(s, ep, n): return s.q.pop(0) if s.q else None
kids.append(Reader('reader', 2, 0x058f, 0x8468, 0, cfg([bytes([9, 4, 0, 0, 2, 8, 6, 0x50, 0, 7, 5, 1, 2, 0, 2, 0, 7, 5, 0x82, 2, 0, 2, 0])])))
class One(Dev):
    """Xbox One: GIP.  It says who it is, and what is pressed only after its start."""
    told = []; seq = guest = 0
    def intr(s, ep, n):
        if ep != 1 or not s.configured: return None
        if s.seq == 0: s.seq = 1; return bytes([2, 0x20, 1, 0x1c]) + bytes(28)
        # In it is another, as in an Elite 2, that says who it is twice a second.
        if us[0] - s.guest > 500000: s.guest = us[0]; return bytes([2, 0x21, 1, 0x1c]) + bytes(28)
        if len(s.told) < 3: return None
        return s.reports.pop(0) if s.reports else None
    def out(s, ep, p): assert ep == 1, 'told %d' % ep; s.told = s.told + [p]; log('   the One is told ' + p.hex())
class Old(Dev):
    """Xbox 360."""
    told = []
    def intr(s, ep, n): return s.reports.pop(0) if ep == 1 and s.reports and s.configured else None
    def out(s, ep, p): assert ep == 1, 'told %d' % ep; s.told = s.told + [p]; log('   the 360 is told ' + p.hex())
class Lite(Dev):
    """A gamepad, by its descriptor: as test_hidpad.c has it."""
    DESC = bytes.fromhex('05010905a1018503150025073500463b016514093975049501814265007504950181010930093109320935' '26ff00750895048102' '050209c409c595028102' '05091901290f25017501950f81029501' '8101' '050809437508' '9102c0')
    def own(s, rt, rq, val, idx, ln): return s.DESC if (rt, rq, val) == (0x81, 6, 0x2200) else Dev.own(s, rt, rq, val, idx, ln)
ff = lambda n, alt, eps, sub, pro, *ep: bytes([9, 4, n, alt, eps, 0xff, sub, pro, 0]) + b''.join(bytes([7, 5, a, k, m & 255, m >> 8, i]) for a, k, m, i in ep)
one = One('One', 0, 0x045e, 0x02dd, 0xff, cfg([ff(0, 0, 2, 0x47, 0xd0, (1, 3, 64, 4), (0x81, 3, 64, 4)), ff(1, 0, 0, 0x47, 0xd0) +
    ff(1, 1, 2, 0x47, 0xd0, (2, 1, 228, 1), (0x83, 1, 64, 1)), ff(2, 0, 0, 0x47, 0xd0) + ff(2, 1, 2, 0x47, 0xd0, (4, 2, 64, 0), (0x84, 2, 64, 0))], 0xa0, 500), 64,
    [bytes([0x20, 0, 2, 14, 0x10, 1, 255, 3, 0, 0, 255, 127, 0, 0, 0, 0, 0, 0]), bytes([7, 0x30, 0x55, 2, 1, 0x5b])])
old = Old('360', 0, 0x045e, 0x028e, 0xff, cfg([ff(0, 0, 2, 0x5d, 1)[:9] + bytes([17, 0x21, 0, 1, 1, 0x25, 0x81, 0x14, 0, 0, 0, 0, 0x13, 1, 8, 0, 0]) + ff(0, 0, 0, 0, 0, (0x81, 3, 32, 4), (1, 3, 32, 8))[9:],
    ff(1, 0, 4, 0x5d, 3)[:9] + bytes([27, 0x21]) + bytes(25) + ff(0, 0, 0, 0, 0, (0x82, 3, 32, 2), (2, 3, 32, 4), (0x83, 3, 32, 64), (3, 3, 32, 16))[9:],
    ff(2, 0, 1, 0x5d, 2)[:9] + bytes([9, 0x21, 0, 1, 1, 0x22, 0x84, 7, 0]) + ff(0, 0, 0, 0, 0, (0x84, 3, 32, 16))[9:], ff(3, 0, 0, 0xfd, 0x13) + bytes([6, 0x41, 0, 1, 1, 3])], 0xa0, 500), 8,
    [bytes([0, 20, 0x10, 0x20, 0, 255, 0, 0x80]) + bytes(12)])
lite = Lite('lite', 0, 0x2dc8, 0x5112, 0, cfg([bytes([9, 4, 0, 0, 2, 3, 0, 0, 0, 9, 0x21, 0x11, 1, 0, 1, 0x22, len(Lite.DESC), 0, 7, 5, 0x81, 3, 64, 0, 4, 7, 5, 2, 3, 64, 0, 4])]), 64,
    [bytes([3, 4, 0xff, 0x80, 0x80, 0x80, 0, 0, 2, 0])])
if WHO == 'xbox': kids = [one, old, kids[0], kids[3]]; one.deaf = 3000000
if WHO == 'hid': kids = [kids[0], lite, kids[2]]
if WHO == 'odd':
    # Interfaces that are said to be 255 and are one; that are numbered from 3; endpoints without
    # an interface, and 40 of one that said it has 1.  Behind them one that is as it should be.
    ep = bytes([7, 5, 0x81, 3, 8, 0, 10])
    liar = lambda name, n, body: Dev(name, 0, 0x1234, n, 0, struct.pack('<BBHBBBBB', 9, 2, 9 + len(body), n, 1, 0, 0xa0, 50) + body)
    kids = [liar('many', 255, hid(0, 0, 0x81, 8, 10)), liar('far', 1, bytes([9, 4, 3, 0, 1, 3, 0, 0, 0]) + ep), liar('loose', 1, ep * 3 + hid(0, 0, 0x81, 8, 10) + ep * 40), lite]
hub = Hub(kids)
if WHO == 'straight': hub, kids = lite, []; lite.speed = 2; lite.deaf = 3000000
def dev(addr): return next((d for d in [hub] + kids if d.live and d.addr == addr and us[0] >= d.deaf), None)
def log(s): print('%8.1f ms %s' % (us[0] / 1000 - 1000, s))
def phys(a): return a
def run_td(q, td, ep, d, periodic):
    tok = r32(td + 8); pid = tok >> 8 & 3; n = tok >> 16 & 0x7fff; b = r32(td + 12); err = 0; left = n
    if d is None: err = 0x40 | 8
    elif pid == 2:
        if not d.setup(bytes(uc.mem_read(b, 8))): d.bad = True
        else: d.bad = False
        left = 0
    elif ep == 0 and d.bad: err = 0x40
    elif pid == 1:
        if ep:
            x = d.intr(ep, n)
            if x is None: return None
            if x == 'spoiled': err = 0x40 | 8; x = b''
        else: x = d.data[:n]; d.data = d.data[n:]
        o = 0
        while o < len(x):
            pg = (b & 0xfff) + o >> 12; at = (r32(td + 12 + 4 * pg) & ~0xfff | (b + o) & 0xfff); m = min(len(x) - o, 0x1000 - (at & 0xfff)); uc.mem_write(at, x[o:o + m]); o += m
        left = n - len(x)
    else:
        left = 0
        if ep: d.out(ep, bytes(uc.mem_read(b, n)))
    if ep == 0 and pid != 2 and n == 0 and d and d.after: d.after(); d.after = None
    tok = tok & ~0x80 & ~(0x7fff << 16) | left << 16 | err; w32(td + 8, tok)
    if tok & 0x8000 or (left and not err): E['sts'] |= 1
    if err: E['sts'] |= 2
    return tok, left, err
def qh(q, periodic=False):
    ch = r32(q + 4); addr, ep = ch & 0x7f, ch >> 8 & 15
    if ch & 0x8000: return
    for _ in range(6):
        t = r32(q + 0x18)
        if t & 0x40: return
        if not t & 0x80:
            nx = r32(q + 0x10)
            if nx & 1: return
            td = nx & ~31; w32(q + 0xc, td); uc.mem_write(q + 0x10, bytes(uc.mem_read(td, 32)))
            if not r32(q + 0x18) & 0x80: return
        td = r32(q + 0xc) & ~31
        d = dev(addr); cap = r32(q + 8)
        if d and d in kids and d.speed < 2: assert (cap >> 16 & 0x7f, cap >> 23 & 0x7f) == (hub.addr, kids.index(d) + 1), 'the wrong hub or port: %#x' % cap
        if d: assert ch >> 12 & 3 == d.speed, 'the wrong speed'
        r = run_td(q, td, ep, d, periodic)
        if r is None: return
        w32(q + 0x18, r[0]); w32(q + 0x10, r32(td + (4 if r[1] and not r[2] and ep else 0)))
        if periodic: return
def bus():
    if E['cmd'] & 0x21 == 0x21:
        h = q = E['asy'] & ~31
        for _ in range(40):
            qh(q); q = r32(q) & ~31
            if q == h: break
    if E['cmd'] & 0x11 == 0x11:
        p = r32(E['per'] + 4 * (us[0] // 1000 % 1024))
        for _ in range(40):
            if p & 1: break
            qh(p & ~31, True); p = r32(p & ~31)

SP = sym('__StackTop') - 256; lowest = [1 << 32]
def call(f, *a):
    uc.reg_write(UC_RISCV_REG_SP, SP); uc.reg_write(UC_RISCV_REG_GP, sym('__global_pointer$')); uc.reg_write(UC_RISCV_REG_RA, STOP)
    keep = [0x5000 + i for i in range(12)]; regs = [UC_RISCV_REG_S0, UC_RISCV_REG_S1] + [UC_RISCV_REG_S2 + i for i in range(10)]
    for r, v in zip(regs, keep): uc.reg_write(r, v)
    for i, v in enumerate(a): uc.reg_write(UC_RISCV_REG_A0 + i, v)
    try: uc.emu_start(f, STOP, count=3000000)
    except UcError as e: fault[0] = fault[0] or 'TRAP: %s at pc %#x' % (e, uc.reg_read(UC_RISCV_REG_PC))
    if not fault[0] and uc.reg_read(UC_RISCV_REG_PC) != STOP: fault[0] = 'HANGS at pc %#x' % uc.reg_read(UC_RISCV_REG_PC)
    if not fault[0] and (uc.reg_read(UC_RISCV_REG_SP) != SP or [uc.reg_read(r) for r in regs] != keep): fault[0] = 'a register or the stack is not as it was'
    if fault[0]:
        pc = uc.reg_read(UC_RISCV_REG_PC); near = max(((v, n) for n, l in sy.items() for v, z in l if z and v <= pc < v + z), default=(0, '?'))
        print('*** ' + fault[0] + ', in ' + near[1]); said(); sys.exit(1)
    return uc.reg_read(UC_RISCV_REG_A0)
uc.reg_write(UC_RISCV_REG_MSTATUS, 0x3800)
text = sym('text', 2048); nsaid = [0]; all_ = [b'']; saidv = sym('said', 4)
def said():
    n = r32(saidv)
    if n > nsaid[0]:
        t = bytes(uc.mem_read(text, 2048)); all_[0] += bytes(t[i % 2048] for i in range(max(nsaid[0], n - 2048), n)); print(''.join(chr(t[i % 2048]) for i in range(max(nsaid[0], n - 2048), n)), end=''); nsaid[0] = n
print('usb_io_start:', call(sym('usb_io_start')))
seen = {}; inp = sym('usb_inputs'); isz = next(z for v, z in sy['usb_inputs']) // 8; plugged = 0
end = us[0] + MS * 1000; loops = 0
pad = next((k for k in kids if k.name == 'pad'), None); assert len(PADDED) == 64
def feel(req):
    at = 0x23000200; uc.mem_write(at, req.ljust(18, b'\0')); r = call(sym('pad_request'), at, len(req.ljust(18, b'\0')), us[0] // 1000)
    if r: print('BAD: the pad may not be told that: %d' % r); sys.exit(1)
MIDDLE = end - 2000000; buzzed = False
while us[0] < end:
    if us[0] > MIDDLE and not buzzed: buzzed = True; print('--- a rumble of half a second, and the right trigger snaps'); [feel(bytes([k, 1, 200, 90, 30])) for k in ((0,) if WHO in ('odd', 'straight') else (0, 1))] if WHO else feel(bytes([0, 0x11, 200, 90, 30, 0, 0, 0, 0, 0, 0, 0, 0, 2, 3, 6, 8]))
    if us[0] > E.get('at', end): del E['at']; attach()
    if us[0] >= AWAY * 1000:
        AWAY = 1 << 40; end += 30000000
        for _ in range(3000): bus(); us[0] += 10000
    call(sym('usb_io_work')); bus()
    if WHO == 'xbox' and loops % 200 == 0: call(sym('usb_event'), 0x23000300, us[0] // 1000)     # as the main loop does
    for _ in range(8):
        if E['sts'] & E['intr'] & 0x3f == 0: break
        call(sym('USBH_IRQ'), 37, 0)
    else: print('*** the interrupt never ends: sts %#x intr %#x' % (E['sts'], E['intr'])); said(); sys.exit(1)
    said(); us[0] += 50; loops += 1
    for i in range(8):
        b = bytes(uc.mem_read(inp + i * isz, isz))
        if seen.get(i) != b and any(b): seen[i] = b; print('   input %d: %s' % (i, b.hex(' ')[:120]))
st, sz = next((v, z) for v, z in sy['stack'] if z >= 4096); b = bytes(uc.mem_read(st, sz)); EV = 0x23000100
if WHO:
    says = sorted({(k, bytes(uc.mem_read(EV, 7)).hex()) for i in range(12) for k in [call(sym('usb_event'), EV, us[0] // 1000 + 1000 + 5 * i)] if k})
    print('the controllers say', says); print('thread stack: %d of %d bytes used' % (sz - next(i for i in range(sz) if b[i]), sz))
    # The One is deaf at first, and so the second.
    want = {'xbox': [(3, 'a511047f000000'), (3, 'a0202881000000'), (4, 'a1ff00ffffff0a'), (4, 'a000ffffffff0a')],
            'hid': [(3, 'c012007f000000'), (4, 'c00000ffffff0a')], 'odd': [(3, 'c012007f000000')], 'straight': [(3, 'c012007f000000')]}[WHO]
    bad = [w for w in want if w not in says]
    if WHO == 'xbox':
        t = [x.hex() for x in one.told]; o = [x.hex() for x in old.told]
        if t[:3] != ['0520010100', '0a200203000114', '062003020100'] or '01205509000720020000000000' not in t: bad.append('the start of the One')
        if len(one.told) != 6: bad.append('the One was told %d things' % len(one.told))
        if [(x[8], x[9]) for x in one.told if x[0] == 9] != [(100, 45), (0, 0)]: bad.append("the One's rumble")
        if o != ['010306', '000800c85a000000', '0008000000000000']: bad.append('what the 360 was told: %s' % o)
    left = [k.name for k in kids if k.reports]
    print('BAD: %s, nothing heard of %s' % (bad, left) if bad or left else 'good'); sys.exit(bool(bad or left))
if not (call(sym('usb_event'), EV, us[0] // 1000 + 1000) == 2 and bytes(uc.mem_read(EV, 7)) == bytes([4, 1, 0xff, 0, 0, 0, 0])):
    print('BAD: the mouse has no event, or another: ' + bytes(uc.mem_read(EV, 7)).hex()); sys.exit(1)
gone = [k.name for k in kids if k.reports or k.name in ('keyboard', 'mouse') and not k.simple] + ([] if b'type 0c, from 2048' in all_[0] and b'nothing in it' in all_[0] else ['reader'])
had = [(call(sym('usb_event'), EV, us[0] // 1000 + 1000 + 5 * i), bytes(uc.mem_read(EV, 7)).hex()) for i in range(4)]
print('the pad says', [h for h in had if h[0]]); print('it was told %d times, asked its version %d times' % (len(pad.told), pad.asked))
if [h for h in had if h[0]] != [(3, '801001817f0000'), (4, '80c800ffffff07')]: print('BAD: the pad says something else'); sys.exit(1)
lit, buzz, still = pad.told[1], [t for t in pad.told if t[3] or t[4]], pad.told[-1]
if not (pad.asked and (pad.told[0][39], pad.told[0][42]) == (2, 2) and lit[2] & 0x14 == 0x14 and any(lit[45:48]) and lit[44] and len(buzz) == 1 and (buzz[0][4], buzz[0][3]) == (200, 90) and buzz[0][11] == 0x25 and not still[3] | still[4]):
    print('BAD: the pad was not told right'); sys.exit(1)
print('thread stack: %d of %d bytes used' % (sz - next(i for i in range(sz) if b[i]), sz), 'after %d turns' % loops)
print('BAD: nothing heard of ' + ', '.join(gone) if gone else 'good'); sys.exit(bool(gone))
