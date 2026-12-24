/* gxcpu.c -- a synthetic workload in the shape of statically recompiled
 * 68000 code, for gxbench(1) and for a desktop reference build.
 *
 * FGX-Provenance: none.  Original FGX code.  No game code or data: the
 * "guest" routines below are invented, written in the style Genesis Recomp
 * (github.com/mstan/segagenesisrecomp, d05bf12a) emits -- registers in a
 * global struct, the status register rebuilt after every ALU instruction,
 * every memory access an out-of-line big-endian call, and per-instruction
 * cycle bookkeeping.
 *
 * Build on a desktop with:  cc -DHOST -O2 -o gxcpu gxcpu.c
 * and compare `gxcpu UNITS' with `gxbench c UNITS 0' on FGX.
 */
#ifdef HOST
#include <stdio.h>
#include <stdlib.h>
typedef unsigned int u32;
typedef int s32;
#else
#include <stdio.h>
#include <stdlib.h>
typedef unsigned long u32;
typedef long s32;
#endif
typedef unsigned short u16;
typedef short s16;
typedef unsigned char u8;

#include "gxcpu.h"

struct cpu { u32 d[8]; u32 a[8]; u16 sr; };
struct cpu g_cpu;
u32 g_insn, g_cyc, g_acyc, g_vthr, g_vbls;
u8 gx_ram[RAMSZ];		/* the guest's RAM, in this program's data bank */
u8 *g_ram;			/* where the accessors look: gx_ram or a far block */
int gx_asm;			/* 1: the hand-written big-endian accessors */

#define RAMMASK	(RAMSZ - 1)

/* ---- Memory: out-of-line, big-endian, as the emitter's m68k_read*. ---- */

u16 rd16c(u32 a)
{
	u8 *p;

	p = g_ram + ((u16)a & RAMMASK & 0xFFFE);
	return (u16)((p[0] << 8) | p[1]);
}

u8 rd8(u32 a)
{
	return g_ram[(u16)a & RAMMASK];
}

void wr8(u32 a, u8 v)
{
	g_ram[(u16)a & RAMMASK] = v;
}

void wr16c(u32 a, u16 v)
{
	u8 *p;

	p = g_ram + ((u16)a & RAMMASK & 0xFFFE);
	p[0] = (u8)(v >> 8);
	p[1] = (u8)v;
}

#ifndef HOST
/* The same two, by hand: one 16-bit load and an XBA.  They need the RAM in
 * the data bank (absolute,X), so they only run with g_ram == gx_ram. */
int gx_off, gx_val;

u16 rd16a(u32 a)
{
	gx_off = (u16)a & RAMMASK & 0xFFFE;
	__asm("LDX gx_off", "LDA gx_ram,X", "XBA", "STA gx_val");
	return (u16)gx_val;
}

void wr16a(u32 a, u16 v)
{
	gx_off = (u16)a & RAMMASK & 0xFFFE;
	gx_val = v;
	__asm("LDX gx_off", "LDA gx_val", "XBA", "STA gx_ram,X");
}
#define rd16(a)		(gx_asm ? rd16a(a) : rd16c(a))
#define wr16(a, v)	(gx_asm ? wr16a(a, v) : wr16c(a, v))
#else
#define rd16(a)		rd16c(a)
#define wr16(a, v)	wr16c(a, v)
#endif

u32 rd32(u32 a)
{
	u32 h;

	h = rd16(a);
	return (h << 16) | rd16(a + 2);
}

void wr32(u32 a, u32 v)
{
	wr16(a, (u16)(v >> 16));
	wr16(a + 2, (u16)v);
}

/* ---- Per-instruction bookkeeping and eager flags. ---- */

void vcheck(void)
{
	g_vthr += 127840L;		/* 68000 cycles in an NTSC frame */
	g_vbls++;
}

#define TICK(c)	{ g_insn++; g_cyc += (c); g_acyc += (c); \
		  if (g_cyc >= g_vthr) vcheck(); }
#define SR	g_cpu.sr
#define D	g_cpu.d
#define A	g_cpu.a

#define NZ32(v)	{ u32 _fv; _fv = (v); SR &= ~0x0F; \
		  if (!_fv) SR |= 4; if (_fv >> 31) SR |= 8; }
#define NZ16(v)	{ u16 _fw; _fw = (v); SR &= ~0x0F; \
		  if (!_fw) SR |= 4; if (_fw >> 15) SR |= 8; }
#define ADDF(a, b, r) { u32 _a, _b, _r; _a = (a); _b = (b); _r = (r); \
		  SR &= ~0x1F; if (!_r) SR |= 4; if (_r >> 31) SR |= 8; \
		  if (((_a ^ _r) & (_b ^ _r)) >> 31) SR |= 2; \
		  if (_r < _a) SR |= 0x11; }
#define SUBF(a, b, r) { u32 _a, _b, _r; _a = (a); _b = (b); _r = (r); \
		  SR &= ~0x0F; if (!_r) SR |= 4; if (_r >> 31) SR |= 8; \
		  if (((_a ^ _b) & (_a ^ _r)) >> 31) SR |= 2; \
		  if (_b > _a) SR |= 1; }
#define SUBW(a, b, r) { u16 _a, _b, _r; _a = (a); _b = (b); _r = (r); \
		  SR &= ~0x0F; if (!_r) SR |= 4; if (_r >> 15) SR |= 8; \
		  if (((_a ^ _b) & (_a ^ _r)) >> 15) SR |= 2; \
		  if (_b > _a) SR |= 1; }
#define SETW(r, v)	(r) = ((r) & 0xFFFF0000L) | (u16)(v)
#define BEQ	(SR & 4)
#define BNE	(!(SR & 4))
#define BGT	(!(SR & 4) && (!(SR & 8)) == (!(SR & 2)))
#define BMI	(SR & 8)

/* JSR/RTS keep a return address on the guest stack, as the emitter does. */
#define PUSH32(v)	{ A[7] -= 4; wr32(A[7], (v)); }
#define POP32()		(A[7] += 4, rd32(A[7] - 4))

/* ---- Guest routines ---- */

/* Copy d1+1 longs from (a0)+ to (a1)+, summing into d0 and folding into d3.
 *   loop: move.l (a0)+,d2 / add.l d2,d0 / move.l d2,(a1)+ / eor.l d2,d3
 *         lsr.l d4,d3 ... / dbra d1,loop */
void g_copy(void)
{
	u32 r, t;
	u16 c;

loop:
	t = rd32(A[0]); A[0] += 4; D[2] = t; NZ32(t); TICK(12);
	r = D[0] + D[2]; ADDF(D[0], D[2], r); D[0] = r; TICK(8);
	wr32(A[1], D[2]); A[1] += 4; NZ32(D[2]); TICK(12);
	D[3] ^= D[2]; NZ32(D[3]); TICK(8);
	c = (u16)D[4] & 63;
	if (c >= 32) D[5] = 0; else D[5] = D[3] >> c;
	SR &= ~0x0F; if (!D[5]) SR |= 4; if (D[5] >> 31) SR |= 8; TICK(8 + 2 * c);
	r = D[3] + D[5]; ADDF(D[3], D[5], r); D[3] = r; TICK(8);
	c = (u16)D[1] - 1; SETW(D[1], c); TICK(10);
	if (c != 0xFFFF) goto loop;
}

/* Sixteen objects of 16 bytes at a2: x.l, y.l, vx.w, vy.w, kind.w, n.w.
 * Move each, bounce it off a floor, and call a handler by its kind through
 * a table the way an indirect JSR is resolved: a binary search. */
typedef void (*handler)(void);

void h_none(void) { D[6] += 1; TICK(8); }
void h_spin(void)
{
	s32 p;

	p = (s32)(s16)D[7] * (s32)(s16)0x0123; D[7] = (u32)p; NZ32(D[7]); TICK(70);
}
void h_div(void)
{
	u32 q, rm;
	u16 d;

	d = (u16)(D[6] | 1);
	q = D[7] / d; rm = D[7] % d;
	if (q > 0xFFFFL) { SR |= 2; TICK(10); return; }
	D[7] = (rm << 16) | (u16)q; NZ16((u16)q); TICK(140);
}
void h_tab(void)
{
	u16 i;

	i = (u16)D[7] & 0xFF; D[0] = (D[0] & 0xFFFFFF00L) | rd8(0x3000L + i);
	NZ16((u16)D[0] & 0xFF); TICK(14);
}

u32 jaddr[8] = { 0x1000L, 0x1040L, 0x1100L, 0x1180L, 0x1200L, 0x1240L,
		 0x1300L, 0x1380L };
handler jfun[8];

void call_addr(u32 a)
{
	int lo, hi, mid;

	lo = 0; hi = 7;
	while (lo <= hi) {
		mid = (lo + hi) >> 1;
		if (jaddr[mid] == a) { (*jfun[mid])(); return; }
		if (jaddr[mid] < a) lo = mid + 1; else hi = mid - 1;
	}
	D[6] ^= 0x5A5A5A5AL;		/* "the interpreter" */
}

void g_objects(void)
{
	u32 r, x, k;
	u16 vy, y16;
	s32 vx;

	A[2] = 0x2000L;
	SETW(D[1], 15); TICK(4);
loop:
	x = rd32(A[2]); vx = (s32)(s16)rd16(A[2] + 8); TICK(16); TICK(4);	/* ext.l */
	r = x + (u32)vx; ADDF(x, (u32)vx, r); wr32(A[2], r); TICK(20);
	vy = rd16(A[2] + 10) + 3; NZ16(vy); TICK(12);
	y16 = rd16(A[2] + 6) + vy; NZ16(y16); TICK(12);
	SUBW(y16, (u16)200, (u16)(y16 - 200)); TICK(8);
	if (BGT) {
		y16 = 200; vy = (u16)(-(s16)(vy - (vy >> 3))); NZ16(vy); TICK(20);
	}
	wr16(A[2] + 6, y16); wr16(A[2] + 10, vy); TICK(24);
	k = rd16(A[2] + 12) & 7; D[7] += x; TICK(16);
	PUSH32(0x0400L); TICK(18);		/* jsr */
	call_addr(jaddr[(u16)k]);
	r = POP32(); TICK(16);			/* rts */
	A[2] += 16; TICK(8);
	r = (u16)D[1] - 1; SETW(D[1], r); TICK(10);
	if ((u16)r != 0xFFFF) goto loop;
}

/* ---- The workload ---- */

void gx_init(u8 *ram)
{
	int i;
	u32 s;

	g_ram = ram;
	jfun[0] = h_none; jfun[1] = h_spin; jfun[2] = h_div; jfun[3] = h_tab;
	jfun[4] = h_none; jfun[5] = h_spin; jfun[6] = h_tab; jfun[7] = h_div;
	s = 12345L;
	for (i = 0; i < RAMSZ; i++) {
		s = s * 1103515245L + 12345L;
		g_ram[i] = (u8)(s >> 16);
	}
	for (i = 0; i < 8; i++) { D[i] = 0; A[i] = 0; }
	A[7] = 0x3F00L;
	D[4] = 3;
	SR = 0x2700;
	g_insn = g_cyc = g_acyc = g_vbls = 0;
	g_vthr = 127840L;
}

/* One unit: a 32-long block copy and one pass over the objects. */
void gx_unit(void)
{
	A[0] = 0x0000L; A[1] = 0x1000L; SETW(D[1], 31); TICK(12);
	g_copy();
	g_objects();
	D[4] = (D[4] + 1) & 7;
}

u32 gx_sum(void)
{
	u32 s;
	int i;

	s = 0;
	for (i = 0; i < 8; i++)
		s = (s << 5 | s >> 27) ^ D[i] ^ A[i];
	for (i = 0; i < RAMSZ; i += 2)
		s = (s << 3 | s >> 29) + rd16((u32)i);
	return s ^ SR;
}

#ifdef HOST
int main(int argc, char **argv)
{
	long n, i;
	static u8 ram[RAMSZ];

	n = argc > 1 ? atol(argv[1]) : 100;
	gx_init(ram);
	for (i = 0; i < n; i++)
		gx_unit();
	printf("units=%ld insns=%u cycles=%u sum=%08x\n", n, g_insn, g_acyc,
	    gx_sum());
	return 0;
}
#endif
