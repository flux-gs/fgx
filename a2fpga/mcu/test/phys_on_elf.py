#!/usr/bin/env python3
# SPDX-License-Identifier: MIT
"""phys_on_elf.py cardmcu_bl616.elf [frames] -- the world of things in the BL616's program
itself, as it was linked, with the four worlds of tumble(1) and its keys pressed at random.

It wants pip's unicorn and pyelftools.  A world that runs out of its memory there is well on
a machine with more, so this says how much of it was taken.  The end is good if none did.
"""
import ctypes, os, random, struct, sys
from elftools.elf.elffile import ELFFile
from unicorn import *
from unicorn.riscv_const import *

elf = ELFFile(open(sys.argv[1], 'rb')); FRAMES = int(sys.argv[2]) if len(sys.argv) > 2 else 6000
sy = {}
for s in elf.get_section_by_name('.symtab').iter_symbols():
    sy.setdefault(s.name, []).append((s['st_value'], s['st_size']))
def sym(n): return sy[n][0][0]
uc = Uc(UC_ARCH_RISCV, UC_MODE_RISCV32)
R = 0x80000; ram = (ctypes.c_ubyte * R)(*([0xA5] * R))
for a in (0x22F80000, 0x62F80000): uc.mem_map_ptr(a, R, UC_PROT_ALL, ram)
for a, n in ((0x63000000, 0x40000), (0xA0000000, 0x100000), (0x90000000, 0x40000), (0x23000000, 0x10000)): uc.mem_map(a, n)
STOP, ARG, OUT, LEN = 0x90000100, 0x23000000, 0x23001000, 0x23002000
for s in elf.iter_sections():
    a = s['sh_addr']
    if s['sh_flags'] & 2 and s['sh_size']:
        if s.name == 'ram_bss': uc.mem_write(a, bytes(s['sh_size']))
        elif s['sh_type'] != 'SHT_NOBITS' and (0x62F80000 <= a < 0x63040000 or 0xA0000000 <= a < 0xA0100000): uc.mem_write(a, s.data())
uc.mem_write(0x90000000, struct.pack('<I', 0x8082)); uc.mem_write(0x90015000, struct.pack('<I', 0x90000000) * 1024)
uc.reg_write(UC_RISCV_REG_MSTATUS, 0x3800)

def ask(op, p):
    uc.mem_write(ARG, p); uc.mem_write(LEN, bytes(4))
    uc.reg_write(UC_RISCV_REG_SP, sym('__StackTop') - 256); uc.reg_write(UC_RISCV_REG_GP, sym('__global_pointer$')); uc.reg_write(UC_RISCV_REG_RA, STOP)
    for i, v in enumerate((op, ARG, len(p), OUT, 2044, LEN)): uc.reg_write(UC_RISCV_REG_A0 + i, v)
    try: uc.emu_start(sym('phys_request'), STOP)
    except UcError as e: sys.exit('BAD: %s at pc %#x' % (e, uc.reg_read(UC_RISCV_REG_PC)))
    n, = struct.unpack('<I', uc.mem_read(LEN, 4))
    return uc.reg_read(UC_RISCV_REG_A0), bytes(uc.mem_read(OUT, n))

# src/userland/tumble/tumble.c says what is in its file
d = open(os.path.join(os.path.dirname(os.path.abspath(__file__)), '../../../src/userland/tumble/tumble.dat'), 'rb').read()
at, worlds, bad, rnd = 0, [], 0, random.Random(1)
while len(worlds) < 4:
    kind, n = d[at], struct.unpack_from('<I', d, at + 6)[0]
    at = at + 10 if not d[at + 1] else (at + 10 + 1023) & ~1023
    if kind == 50 + len(worlds): worlds.append(d[at:at + n])
    at += n
for k, w in enumerate(worlds):
    sc = struct.unpack_from('<17h', w); adds = struct.unpack_from('<%dh' % sc[16], w, 34); p = 34 + 2 * sc[16]
    said = [ask(0xa0, w[p:p + 8])[0]]; p += 8
    for n in adds: said.append(ask(0xa1, w[p:p + n])[0]); p += n
    keys = []
    for n in sc[12:16]: keys.append(w[p:p + n]); p += n
    t = 0
    while t < FRAMES and not any(said):
        r, o = ask(0xa2, bytes([t & 255, sc[0]]) + (rnd.choice(keys) if rnd.random() < 0.06 else b''))
        if r or o[1] != sc[1]: said.append(r or -1)
        t += 1
    most, = struct.unpack('<I', uc.mem_read(sym('store_most'), 4))
    print('world %d: %d frames, %d bytes of the store so far%s' % (k + 1, t, most, ', REFUSED %d' % said[-1] if any(said) else '')); bad += any(said)
print('BAD' if bad else 'good'); sys.exit(bad != 0)
