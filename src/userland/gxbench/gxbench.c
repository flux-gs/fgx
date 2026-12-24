/* gxbench -- Phase 0 feasibility measurements for running recompiled
 * console games on an IIgs with the A2FPGA card.
 *
 * FGX-Provenance: none.  Original FGX code.  Every picture, tile and sound
 * here is generated; no game data is used.
 *
 *   gxbench t                 timers: VBL periods, scanline clock, syscall cost
 *   gxbench x WHAT REPS [N]   one transfer, REPS times (see xfer())
 *   gxbench c UNITS [V]       the CPU workload; V 0 C, 1 asm loads, 2 far RAM
 *   gxbench f FRAMES S D W M P A [K Q]
 *                             the combined frame loop:
 *                               S sprites, D % of them changed a frame,
 *                               W CPU units a frame, M map cells a frame,
 *                               P pattern bytes every K frames (K default 8),
 *                               A audio bytes a frame to the motherboard DOC,
 *                               Q palette entries a frame
 *   gxbench o K SECS          K 64x64 sprites side by side on one line
 *   gxbench g MODE SECS       the geometry card: 0 1x, 1 2x cropped
 *   gxbench e                 mark the end of a run for the test harness
 *
 * Results go to the screen and are appended to /root/gxbench.csv.  Times
 * are in microseconds of the machine it runs on; under MAME, of MAME's
 * clock, which charges card registers far less than a real IIgs does
 * (docs/testing.md), so every row also carries the counts of card reads and
 * writes that tools/gxmodel.py needs to estimate a real machine.
 */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <fgx.h>
#include "../card/card.h"
#include "gxcpu.h"

long ticks();

/* ------------------------------------------------------------------ */
/* Counts of what went to the card, and a CSV out. */

long n_iowr, n_iord, n_bytes, n_trans;
FILE *csv;

void out(char *line)
{
	printf("%s\n", line);
	if (csv == NULL)
		csv = fopen("/root/gxbench.csv", "a");
	if (csv != NULL) {
		fprintf(csv, "%s\n", line);
		fflush(csv);
	}
}

char line[200];

/* ------------------------------------------------------------------ */
/* The scanline clock.  The IIgs's vertical counter runs from $FA to $1FF,
 * 262 lines of 65 1.02 MHz cycles, 63.7 us, whatever the CPU's speed.  The
 * kernel's ticks() counts the same frames, so ticks * 262 + the line since
 * the tick is a clock with 64 us steps that does not wrap. */

int vc_v, vc_h, tick_line;
#define XAUDIO 14
#define XAUDIORAW 16
#define LINE_US		63.69
#define LINE_NS		63694L

int vline(void)
{
	/* The two halves come from two reads: read the high one on both
	 * sides of the low one and go again if it moved. */
	__asm("SEP #$20", "@gx_vl", "LDAL $E0C02E", "STA vc_v", "LDAL $E0C02F",
	    "STA vc_h", "LDAL $E0C02E", "CMP vc_v", "BNE @gx_vl", "REP #$20");
	return (((vc_v & 0xFF) << 1) | ((vc_h >> 7) & 1)) - 0xFA;
}

/* Lines since the start of the IIgs frame that ticks() counts. */
long lclock(void)
{
	long t, t2;
	int v, p;

	do {
		t = ticks();
		v = vline();
		t2 = ticks();
	} while (t != t2);
	p = v - tick_line;
	if (p < 0)
		p += 262;
	return t * 262 + p;
}

/* Find the line at which ticks() moves. */
void calibrate(void)
{
	long t;
	int v, n, hist[262];

	for (n = 0; n < 262; n++)
		hist[n] = 0;
	for (n = 0; n < 8; n++) {
		t = ticks();
		while (ticks() == t)
			;
		v = vline();
		hist[v < 0 ? 0 : v > 261 ? 261 : v]++;
	}
	v = 0;
	for (n = 0; n < 262; n++)
		if (hist[n] > hist[v])
			v = n;
	tick_line = v;
}

/* ------------------------------------------------------------------ */
/* The card, at the register level, counting every access.  Each routine's
 * loop is written out so the count is exact. */

int g_a, g_v, g_n, g_i;

int keyboard(void)
{
	n_iord++;
	__asm("SEP #$20", "LDAL $E0C000", "STA g_v", "REP #$20");
	return g_v & 0x7F;
}

void cwr(int port, int v)
{
	n_iowr++;
	card_wr(port, v);
}

/* card_buf[0..n) to the register file at index, interrupts off for each
 * 32 bytes (card.c's card_regs). */
void regs(int index, int n)
{
	n_iowr += n + 2 * ((n + 31) / 32);
	n_bytes += n;
	n_trans++;
	card_regs(index, n);
}

/* card_buf[0..n) to the streaming port from pointer at, the C library's
 * loop. */
void stream(long at, int n)
{
	n_iowr += n + 3;
	n_bytes += n;
	n_trans++;
	card_stream(at, n);
}

/* The same, eight stores to an iteration. */
void stream8(long at, int n)
{
	n_iowr += n + 3;
	n_bytes += n;
	n_trans++;
	card_wr(3, (int)at & 0xFF);
	card_wr(4, (int)(at >> 8) & 0xFF);
	card_wr(6, (int)(at >> 16) & 0x0F);
	g_n = n & ~7;
	__asm("SEP #$20", "LDX #0", "@gx_s8",
	    "LDA card_buf,X", "STAL $E0C0B2", "LDA card_buf+1,X", "STAL $E0C0B2",
	    "LDA card_buf+2,X", "STAL $E0C0B2", "LDA card_buf+3,X", "STAL $E0C0B2",
	    "LDA card_buf+4,X", "STAL $E0C0B2", "LDA card_buf+5,X", "STAL $E0C0B2",
	    "LDA card_buf+6,X", "STAL $E0C0B2", "LDA card_buf+7,X", "STAL $E0C0B2",
	    "REP #$21", "TXA", "ADC #8", "TAX", "SEP #$20", "CPX g_n",
	    "BCC @gx_s8", "REP #$20");
}

/* n reads of the register file from index. */
void regreads(int index, int n)
{
	n_iord += n;
	n_iowr += 2;
	n_trans++;
	g_i = index;
	g_n = n;
	__asm("PHP", "SEI", "SEP #$20",
	    "LDA g_i", "STAL $E0C0B7", "LDA g_i+1", "STAL $E0C0BC",
	    "LDX #0", "@gx_rr", "LDAL $E0C0BD", "STA card_buf,X", "INX",
	    "CPX g_n", "BCC @gx_rr", "PLP", "MX %00");
}

/* Sprites first..first+k-1 of the table: one index, then 8k bytes. */
unsigned char table[2048];

void sprites_run(int first, int k)
{
	memcpy(card_buf, &table[first * 8], k * 8);
	regs(CR_TABLE + first * 8, k * 8);
}

/* k scattered sprites, an index each: 2 + 8 bytes with interrupts off. */
int scat[256];

void sprites_scattered(int k)
{
	int j, s;

	for (j = 0; j < k; j++) {
		s = scat[j];
		memcpy(card_buf, &table[s * 8], 8);
		regs(CR_TABLE + s * 8, 8);
	}
}

void commit(void)
{
	card_buf[0] = 0;
	regs(CR_SPRITES, 1);
}

void target(int t)
{
	card_buf[0] = t;
	regs(CR_TARGET, 1);
}

/* Wait for the card's own vertical blank to begin, with a timeout; the
 * number of reads it took is kept. */
long polls;

int card_vbl(void)
{
	long n;

	n = 0;
	while (card_rd(14) & 0x04)
		if (++n > 200000L)
			return -1;
	while (!(card_rd(14) & 0x04))
		if (++n > 200000L)
			return -1;
	polls += n;
	n_iord += n;
	return 0;
}

int drain(void)
{
	long n;

	n = 0;
	while (card_rd(14) & 0x61) {
		n_iord++;
		if (++n > 200000L)
			return -1;
	}
	n_iord++;
	return 0;
}

int blit(int op, int dx, int dy, int w, int h, int sx, int sy, int c)
{
	n_iowr += 15;
	n_iord += 1;
	n_bytes += 13;
	n_trans++;
	card_blit(op, dx, dy, w, h, sx, sy, c);
	if (card_rd(14) & 0x10) {
		card_wr(14, 1);
		return -1;
	}
	return 0;
}

/* ------------------------------------------------------------------ */
/* The motherboard DOC: oscillator 30 runs free over a 4 KB ring at $8000
 * of sound RAM with its interrupt off; a frame's audio is streamed into the
 * ring behind it. */

int doc_at, doc_on, doc_saved;

int docrd(int r)
{
	g_a = r;
	__asm("SEP #$20", "@gx_d1", "LDAL $E0C03C", "BMI @gx_d1",
	    "AND #$0F", "STAL $E0C03C",		/* registers, no increment */
	    "LDA g_a", "STAL $E0C03E",
	    "LDAL $E0C03D", "LDAL $E0C03D", "STA g_v", "REP #$20");
	n_iord += 4;
	n_iowr += 2;
	return g_v & 0xFF;
}

void docwr(int r, int v)
{
	g_a = r;
	g_v = v;
	__asm("SEP #$20", "@gx_d2", "LDAL $E0C03C", "BMI @gx_d2",
	    "AND #$0F", "STAL $E0C03C",
	    "LDA g_a", "STAL $E0C03E", "LDA g_v", "STAL $E0C03D", "REP #$20");
	n_iord += 1;
	n_iowr += 3;
}

void doc_start(void)
{
	doc_saved = docrd(0xE1);
	if ((doc_saved >> 1) < 31)
		docwr(0xE1, 31 << 1);		/* 32 oscillators enabled */
	docwr(0x1E, 0x00);			/* frequency low */
	docwr(0x3E, 0x04);			/* high: about 22 kHz */
	docwr(0x5E, 0x10);			/* volume */
	docwr(0x9E, 0x80);			/* wavetable at $8000 */
	docwr(0xDE, 0x24);			/* 4 KB table, resolution 4 */
	docwr(0xBE, 0x00);			/* free run, no interrupt, on */
	doc_on = 1;
}

void doc_stop(void)
{
	if (!doc_on)
		return;
	docwr(0xBE, 0x01);			/* halted */
	docwr(0xE1, doc_saved);
	doc_on = 0;
}

/* n bytes of a generated wave into the ring. */
void doc_gen(int n)
{
	int i;

	for (i = 0; i < n; i++)
		card_buf[i] = (unsigned char)(128 + ((doc_at + i) & 63) - 32) | 1;
}

void doc_feed(int n)
{
	g_a = 0x8000 + (doc_at & 0x0FFF);
	g_n = n;
	__asm("SEP #$20", "@gx_d3", "LDAL $E0C03C", "BMI @gx_d3",
	    "AND #$0F", "ORA #$60", "STAL $E0C03C",	/* RAM, increment */
	    "LDA g_a", "STAL $E0C03E", "LDA g_a+1", "STAL $E0C03F",
	    "LDX #0", "@gx_d4", "LDA card_buf,X", "STAL $E0C03D", "INX",
	    "CPX g_n", "BCC @gx_d4", "REP #$20");
	n_iord += 1;
	n_iowr += n + 3;
	doc_at += n;
}

/* ------------------------------------------------------------------ */
/* Pictures. */

int opened;

void finish(void)
{
	doc_stop();
	if (opened)
		card_close();
	opened = 0;
}

int open_card(int layers)
{
	if (card_open("gxbench") < 0)
		return -1;
	opened = 1;
	card_mode(CARD_640);
	card_buf[0] = layers;
	card_regs(CR_SCROLLS + 8, 1);
	return 0;
}

/* Tile n: a frame of color e around a field of color c, its number's low
 * four bits as a bar from the left. */
void make_tile(int n, int c, int e)
{
	int x, y;

	for (y = 0; y < 16; y++)
		for (x = 0; x < 16; x++)
			card_buf[y * 16 + x] =
			    x == 0 || y == 0 || x == 15 || y == 15 ? e :
			    y >= 6 && y < 10 && x < 2 + (n & 15) ? e : c;
}

void tiles(int first, int n)
{
	int k;

	target(CT_TILES);
	for (k = first; k < first + n; k++) {
		make_tile(k, 16 + (k * 7) % 216, 15);
		stream8((long)k << 8, 256);
	}
}

/* A map of tiles 1..255 in a pattern; lay is CT_MAPA or CT_MAPB. */
void map(int lay, int base)
{
	int r, c, *p;

	target(lay);
	p = (int *)card_buf;
	for (r = 0; r < 64; r++) {
		for (c = 0; c < 64; c++)
			p[c] = ((r * 3 + c + base) % 15 == 0) ? 0 :
			    1 + (r * 64 + c + base) % 254;
		stream8((long)r * 128, 128);
	}
}

void scrolls(int bx, int by, int ax, int ay, int layers)
{
	int *p;

	p = (int *)card_buf;
	p[0] = bx & 1023;
	p[1] = by & 1023;
	p[2] = ax & 1023;
	p[3] = ay & 1023;
	card_buf[8] = layers;
	regs(CR_SCROLLS, 9);
}

void sprite(int s, int x, int y, int tile, int flags, int w, int h)
{
	unsigned char *p;

	p = &table[s * 8];
	p[0] = x & 0xFF;
	p[1] = (x >> 8) & 0xFF;
	p[2] = y & 0xFF;
	p[3] = (y >> 8) & 0xFF;
	p[4] = tile & 0xFF;
	p[5] = ((tile >> 8) & 7) | flags;
	p[6] = (w - 1) | ((h - 1) << 2);
	p[7] = 0;
}

/* ------------------------------------------------------------------ */
/* t: timers. */

/* 300 card frames, each interval in IIgs lines from the vertical counter
 * unwrapped at every poll (so it works with interrupts off): how many were
 * longer than one and a half frames, and the longest.  sei: interrupts off
 * for the whole run. */
int vm_flag;

void vbl_misses(int sei)
{
	long lc, start, last, longest, misses, n;
	int v, pv, d, was, now, edges;

	if (sei)
		__asm("SEI");
	pv = vline();
	lc = 0;
	was = card_rd(14) & 4;
	edges = 0;
	last = start = -1;
	longest = misses = 0;
	n = 0;
	while (edges < 301 && ++n < 2000000L) {
		v = vline();
		d = v - pv;
		if (d < 0)
			d += 262;
		lc += d;
		pv = v;
		now = card_rd(14) & 4;
		if (now && !was) {
			if (last >= 0) {
				if (lc - last > longest)
					longest = lc - last;
				if (lc - last > 393)
					misses += (lc - last + 131) / 262 - 1;
			} else
				start = lc;
			last = lc;
			edges++;
		}
		was = now;
	}
	if (sei)
		__asm("CLI");
	sprintf(line, "T,vbl_sei%d,polls=%ld,lines=%ld,frames=%d,lines_x100=%ld,longest=%ld,missed=%ld",
	    sei, n, lc, edges - 1, edges > 1 ? (last - start) * 100 / (edges - 1) : 0L,
	    longest, misses);
	out(line);
}


int timers(void)
{
	long t0, t1, l0, l1, n;
	int i;

	calibrate();
	sprintf(line, "T,tick_line,%d", tick_line);
	out(line);
	/* The IIgs frame against the scanline clock: 600 ticks. */
	t0 = ticks();
	while (ticks() == t0)
		;
	l0 = lclock();
	t0 = ticks();
	while (ticks() < t0 + 600)
		;
	l1 = lclock();
	sprintf(line, "T,iigs_frame_lines_x100,%ld", (l1 - l0) * 100 / 600);
	out(line);
	/* The cost of ticks() itself. */
	n = 2000;
	t0 = ticks();
	for (i = 0; i < (int)n; i++)
		ticks();
	t1 = ticks();
	sprintf(line, "T,ticks_call_us,%ld", (t1 - t0) * 16667L / n);
	out(line);
	/* The card's frame. */
	if (open_card(1) < 0)
		return 1;
	card_vbl();
	l0 = lclock();
	for (i = 0; i < 600; i++)
		if (card_vbl() < 0) {
			out("T,card_vbl,TIMEOUT");
			break;
		}
	l1 = lclock();
	sprintf(line, "T,card_frame_lines_x100,%ld", (l1 - l0) * 100 / 600);
	out(line);
	sprintf(line, "T,card_vbl_polls_per_frame,%ld", polls / 601);
	out(line);
	vbl_misses(0);
	vbl_misses(1);
	finish();
	return 0;
}

/* ------------------------------------------------------------------ */
/* x: transfers.  Each runs REPS times between two IIgs frame edges; the row
 * gives the time of one, and the card reads and writes of one. */

char *xnames[] = { "stream", "stream8", "regs", "reads", "sprrun", "sprscat", "pattern", "fill", "copy", "overlap", "keycopy", "vbl", "scroll", "palette", "audio", "null", "audioraw", NULL };

int xfer(char *what, long reps, int n)
{
	long t0, t1, i, us100;
	long w0, r0, b0, x0;
	int k, op;

	if (open_card(15) < 0)
		return 1;
	for (k = 0; k < 256; k++) {
		sprite(k, (k % 16) * 40, (k / 16) * 22, 1 + k % 64, 0x80, 1, 1);
		scat[k] = (k * 97) % 256;	/* every sprite, in a scattered order */
	}
	for (k = 0; k < 4096; k++)
		card_buf[k] = (unsigned char)k;
	target(CT_PAGE);
	for (op = 0; xnames[op] != NULL; op++)
		if (!strcmp(what, xnames[op]))
			break;
	if (op == XAUDIO || op == XAUDIORAW) {
		doc_start();
		doc_gen(n);
	}
	n_iowr = n_iord = n_bytes = n_trans = 0;
	t0 = ticks();
	while (ticks() == t0)
		;
	t0++;
	w0 = n_iowr; r0 = n_iord; b0 = n_bytes; x0 = n_trans;
	for (i = 0; i < reps; i++) {
		if (op == 0)
			stream(0L, n);
		else if (op == 1)
			stream8(0L, n);
		else if (op == 2)
			regs(CR_TABLE, n);
		else if (op == 3)
			regreads(0, n);
		else if (op == 4) {
			sprites_run(0, n);
			commit();
		} else if (op == 5) {
			sprites_scattered(n);
			commit();
		} else if (op == 6) {
			target(CT_TILES);
			stream8(256L * (1 + (i & 63)), n);
			target(CT_PAGE);
		} else if (op == 7) {
			blit(CB_FILL, 0, 0, n, n, 0, 0, (int)i);
			drain();
		} else if (op == 8) {
			blit(CB_COPY, 0, 0, n, n, 320, 0, 0);
			drain();
		} else if (op == 9) {
			blit(CB_COPY, 8, 4, n, n, 0, 0, 0);
			drain();
		} else if (op == 10) {
			blit(CB_COPYKEY, 0, 0, n, n, 320, 0, 0);
			drain();
		} else if (op == 11) {
			card_vbl();
		} else if (op == 12) {
			scrolls((int)i, 0, (int)i * 2, 0, 15);
		} else if (op == 13) {
			for (k = 0; k < n; k++) {
				card_buf[2 * k] = (unsigned char)(k + i);
				card_buf[2 * k + 1] = 0;
			}
			regs(CR_PALETTE + 2 * 16, 2 * n);
		} else if (op == XAUDIO) {
			doc_gen(n);
			doc_feed(n);
		} else if (op == XAUDIORAW) {
			doc_feed(n);
		} else if (op == 15) {
			;
		} else {
			finish();
			fprintf(stderr, "gxbench: no transfer %s\n", what);
			return 2;
		}
	}
	t1 = ticks();
	finish();
	us100 = (t1 - t0) * 1666667L / reps;	/* hundredths of a us */
	sprintf(line, "X,%s,%d,%ld,%ld.%02ld,%ld,%ld,%ld,%ld", what, n, reps,
	    us100 / 100, us100 % 100, (n_iowr - w0) / reps, (n_iord - r0) / reps,
	    (n_bytes - b0) / reps, (n_trans - x0) / reps);
	out(line);
	return 0;
}

/* ------------------------------------------------------------------ */
/* c: the CPU workload. */

int cpu(long units, int v)
{
	long t0, t1, i, us;
	unsigned char *ram;
	unsigned long s;

	ram = gx_ram;
	/* $F000 or more is a bank of its own (userland-abi.md 1.1): the far case. */
	if (v == 2 && (ram = (unsigned char *)malloc(0xF000)) == NULL) {
		fprintf(stderr, "gxbench: no memory\n");
		return 1;
	}
	gx_asm = v == 1;
	gx_init(ram);
	t0 = ticks();
	while (ticks() == t0)
		;
	t0++;
	for (i = 0; i < units; i++)
		gx_unit();
	t1 = ticks();
	gx_asm = 0;
	s = gx_sum();
	us = (t1 - t0) * 16667L;
	sprintf(line, "C,%d,%ld,%lu,%lu,%08lx,%ld,%ld,%lx", v, units, g_insn,
	    g_acyc, s, us, us / units, (unsigned long)ram >> 16);
	out(line);
	return 0;
}

/* ------------------------------------------------------------------ */
/* f: the combined frame loop. */

#define NBIN	1024
int hist[NBIN];				/* frames by active lines */

int pct(long frames, int p)
{
	long want, n;
	int b;

	want = (frames * p + 99) / 100;
	n = 0;
	for (b = 0; b < NBIN; b++) {
		n += hist[b];
		if (n >= want)
			return b;
	}
	return NBIN - 1;
}

int sx[256], sy[256], svx[256], svy[256];
char dirty[256];

int frameloop(long frames, int ns, int dpct, int work, int cells, int pat,
	int audio, int every, int pals)
{
	long f, a0, a1, prev, gap, missed, lines, tick0, tick1;
	long w0, r0, b0, x0, worst;
	int k, j, d, v, dv, tl, run, scx, kbd, col, pal0;
	unsigned long s;

	if (open_card(15) < 0)
		return 1;
	tiles(1, 255);
	map(CT_MAPA, 0);
	map(CT_MAPB, 77);
	card_textover();
	for (k = 0; k < 256; k++) {
		sx[k] = (k * 37) % 600;
		sy[k] = (k * 23) % 320;
		svx[k] = 1 + k % 3;
		svy[k] = 1 + (k / 3) % 2;
		sprite(k, sx[k], sy[k], 1 + k % 200, k < ns ? 0x80 : 0, 2, 2);
	}
	sprites_run(0, 128);
	sprites_run(128, 128);
	commit();
	gx_init(gx_ram);
	if (audio)
		doc_start();
	calibrate();
	for (k = 0; k < NBIN; k++)
		hist[k] = 0;
	n_iowr = n_iord = n_bytes = n_trans = 0;
	missed = worst = 0;
	scx = col = pal0 = 0;
	kbd = 0;
	card_vbl();
	prev = lclock();
	w0 = r0 = b0 = x0 = 0;
	tick0 = ticks();
	for (f = 0; f < frames + 60; f++) {
		if (f == 60) {			/* warm-up done */
			w0 = n_iowr; r0 = n_iord; b0 = n_bytes; x0 = n_trans;
			missed = worst = 0;
			for (k = 0; k < NBIN; k++)
				hist[k] = 0;
			tick0 = ticks();
		}
		/* The card has started a new frame: this frame's work begins. */
		a0 = lclock();
		gap = a0 - prev;
		if (f > 60 && gap > 262 + 131)
			missed += (gap + 131) / 262 - 1;
		prev = a0;

		/* Input. */
		kbd = keyboard();

		/* Application work. */
		for (k = 0; k < work; k++)
			gx_unit();

		/* Graphics preparation: move the sprites, mark the changed. */
		/* Which change this frame: (7f + 13k) mod 100 < D, kept as a
		 * running value so no division is done per sprite. */
		d = 0;
		dv = (int)((f * 7) % 100);
		tl = (int)((f / 4) % 200);
		for (k = 0; k < ns; k++) {
			dirty[k] = 0;
			v = dv;
			if ((dv += 13) >= 100)
				dv -= 100;
			if (++tl >= 200)
				tl = 0;
			if (v >= dpct)
				continue;
			sx[k] += svx[k];
			if (sx[k] < 0 || sx[k] > 608)
				svx[k] = -svx[k];
			sy[k] += svy[k];
			if (sy[k] < 0 || sy[k] > 328)
				svy[k] = -svy[k];
			sprite(k, sx[k], sy[k], 1 + tl, 0x80, 2, 2);
			dirty[k] = 1;
			d++;
		}

		/* Transfers: the changed sprites, as runs of neighbors. */
		if (d) {
			for (k = 0; k < ns; k = j) {
				if (!dirty[k]) {
					j = k + 1;
					continue;
				}
				for (j = k; j < ns && dirty[j] && j - k < 64; j++)
					;
				sprites_run(k, j - k);
			}
			commit();
		}
		scx += 2;
		scrolls(scx >> 1, 0, scx, 0, 15);
		/* Map cells: a new column of layer A, cells at a time. */
		if (cells) {
			target(CT_MAPA);
			for (k = 0; k < cells; k++) {
				card_buf[0] = 1 + (int)((f + k) % 250);
				card_buf[1] = 0;
				stream((long)((k % 64) * 128 + (col & 63) * 2), 2);
			}
			col++;
		}
		if (pat && f % every == 0) {
			target(CT_TILES);
			make_tile((int)f, 16 + (int)(f % 200), 15);
			for (k = 256; k < pat; k++)
				card_buf[k] = card_buf[k & 255];
			stream8(256L * (200 + (int)(f % 50)), pat);
		}
		if (pals) {
			for (k = 0; k < pals; k++) {
				card_buf[2 * k] = (unsigned char)(pal0 + k);
				card_buf[2 * k + 1] = 0x0F;
			}
			regs(CR_PALETTE + 2 * 240, 2 * pals);
			pal0++;
		}
		if (audio) {
			doc_gen(audio);
			doc_feed(audio);
		}
		/* A counter in the text over the picture: 8 cells. */
		sprintf((char *)card_buf + 64, "%8ld", f);
		card_buf[0] = 2;
		card_buf[1] = 1;
		regs(CR_CELL, 2);
		for (k = 0; k < 8; k++) {
			card_buf[4 * k] = card_buf[64 + k];
			card_buf[4 * k + 1] = 15;
			card_buf[4 * k + 2] = 0;
			card_buf[4 * k + 3] = CF_PLAIN;
		}
		regs(CR_CELL + 2, 32);

		/* Done: how long it took, then wait for the next card frame. */
		a1 = lclock();
		lines = a1 - a0;
		if (lines < 0)
			lines = 0;
		if (f >= 60) {
			hist[lines >= NBIN ? NBIN - 1 : (int)lines]++;
			if (lines > worst)
				worst = lines;
		}
		if (card_key() == 'q')
			break;
		if (card_vbl() < 0) {
			out("F,card_vbl,TIMEOUT");
			break;
		}
	}
	tick1 = ticks();
	f -= 60;
	s = gx_sum();
	finish();
	if (f <= 0)
		return 1;
	sprintf(line,
	    "F,%d,%d,%d,%d,%d,%d,%d,%d,%ld,%ld,%ld,%ld,%ld,%ld,%ld,%ld,%ld,%ld,%ld,%ld,%lu,%08lx",
	    ns, dpct, work, cells, pat, every, audio, pals, f,
	    (long)(pct(f, 50) * LINE_NS / 1000), (long)(pct(f, 95) * LINE_NS / 1000),
	    (long)(pct(f, 99) * LINE_NS / 1000), worst * LINE_NS / 1000,
	    missed, (tick1 - tick0) * 100 / f,
	    (n_iowr - w0) / f, (n_iord - r0) / f, (n_bytes - b0) / f,
	    (n_trans - x0) / f, (long)work * 442, g_insn, s);
	out(line);
	return 0;
}

/* ------------------------------------------------------------------ */
/* o: K sprites of 64x64 on one line, each its own color with a white left
 * edge, so what is dropped shows. */

int overlap(int k, int secs)
{
	int s, t, x, y, c;
	long t0;

	if (open_card(9) < 0)		/* bitmap and sprites */
		return 1;
	card_fill(0, 0, 640, 360, GRAY(4));
	/* 17 colors of 16 tiles each: tiles 16c..16c+15 make a 64x64 block. */
	target(CT_TILES);
	for (c = 0; c < 17; c++)
		for (t = 0; t < 16; t++) {
			for (y = 0; y < 16; y++)
				for (x = 0; x < 16; x++)
					card_buf[y * 16 + x] = (t & 3) == 0 && x < 2 ? 15 :
					    y == 0 && t < 4 ? 15 : RGB(c % 6, (c / 6) * 2 + 1, 5 - c % 6);
			stream8(256L * (16 * (c + 1) + t), 256);
		}
	for (s = 0; s < 256; s++)
		sprite(s, 0, 0, 0, 0, 1, 1);
	for (s = 0; s < k; s++)
		/* 40 apart, so all of every one's left edge shows. */
		sprite(s, 4 + s * 37, 140, 16 * (s % 17 + 1), 0x80, 4, 4);
	sprites_run(0, 128);
	sprites_run(128, 128);
	commit();
	card_textover();
	sprintf(line, "%d sprites of 64x64 on rows 140-203: %d strips a line", k, 4 * k);
	card_text(2, 2, 15, 0, CF_CLEAR, line);
	t0 = ticks();
	while (ticks() < t0 + 60L * secs && card_key() != 'q')
		;
	finish();
	sprintf(line, "O,%d,%d", k, 4 * k);
	out(line);
	return 0;
}

/* ------------------------------------------------------------------ */
/* g: the geometry card.  A 320x224 field of numbered 8x8 cells, its edges
 * marked, shown as mode 0 (each field pixel one card pixel, 320x224 boxed
 * in the middle) or mode 1 (each field pixel 2x2: 640x448, only 360 lines
 * of it, centered, 44 field lines lost). */

/* Digits 3x5. */
int glyph[10] = { 0x7B6F, 0x2C97, 0x73E7, 0x73CF, 0x5BC9, 0x79CF, 0x79EF,
		  0x7249, 0x7BEF, 0x7BCF };

int geometry(int mode, int secs)
{
	int x, y, cx, cy, z, c, k, d, ox, oy, rows, top;
	long t0;

	if (open_card(1) < 0)
		return 1;
	z = mode ? 2 : 1;
	ox = mode ? 0 : 160;
	oy = mode ? -44 : 68;
	card_fill(0, 0, 640, 360, GRAY(2));
	top = 0;
	rows = 360;
	for (y = 0; y < 224 * z; y++) {
		if (oy + y < top || oy + y >= rows)
			continue;
		for (x = 0; x < 320 * z; x++) {
			cx = x / z / 8;
			cy = y / z / 8;
			k = (x / z) % 8;
			d = (y / z) % 8;
			c = (cx + cy) & 1 ? RGB(1, 1, 3) : RGB(1, 2, 1);
			if (k == 0 || d == 0)
				c = GRAY(10);
			/* The cell's row number in its top left, column in its
			 * top right, 3x5 digits. */
			if (d >= 1 && d <= 5 && k >= 1 && k <= 3 &&
			    (glyph[cy % 10] >> ((5 - d) * 3 + (3 - k))) & 1)
				c = 15;
			if (d >= 1 && d <= 5 && k >= 4 && k <= 6 &&
			    (glyph[cx % 10] >> ((5 - d) * 3 + (6 - k))) & 1)
				c = 11;
			/* Edge markers: the field's outermost cells. */
			if (cx == 0 || cy == 0 || cx == 39 || cy == 27)
				c = (cx + cy) & 1 ? 9 : 14;
			card_buf[x] = c;
		}
		stream8((long)(oy + y) * 640 + ox, 320 * z);
	}
	card_textover();
	sprintf(line, mode ? "2x: 640x448 field, lines %d-%d of 448 shown (44 field lines lost)" :
	    "1x: 320x224 field boxed at %d,%d", mode ? 44 : ox, mode ? 403 : oy);
	card_text(2, 43, 15, 0, CF_CLEAR, line);
	t0 = ticks();
	while (ticks() < t0 + 60L * secs && card_key() != 'q')
		;
	finish();
	sprintf(line, "G,%d", mode);
	out(line);
	return 0;
}

/* ------------------------------------------------------------------ */
/* m: sprite modes (descriptor byte 7).  The bitmap, a pattern with every
 * index once in its first four rows (to read colours back as indices), and
 * 96 sprites of 2x2 tiles: 4 rows, one to a mode, of 12, each with a sprite
 * of the next mode overlapping it from behind.  tools/gxbench/modes_check.py
 * works the same picture out and compares. */
int mode_px(int x, int y)
{
	if (y < 4)
		return x < 256 ? x : 0;
	return (x * 7 + y * 3) & 0xFF;
}

int mode_tile_px(int t, int u, int v)
{
	int c;

	if ((u * 3 + v * 5 + t) % 11 == 0)
		return 0;
	c = (((t * 3 + u / 4) & 15) << 4) | ((u + v * 2 + t) & 15);
	return c ? c : 1;
}

int modes(int secs)
{
	int x, y, t, m, k, s;
	long t0;

	if (open_card(1 | 8) < 0)
		return 1;
	for (y = 0; y < 360; y++) {
		for (x = 0; x < 640; x++)
			card_buf[x] = mode_px(x, y);
		stream8((long)y * 640, 640);
	}
	target(CT_TILES);
	for (t = 1; t <= 4; t++) {
		for (y = 0; y < 16; y++)
			for (x = 0; x < 16; x++)
				card_buf[y * 16 + x] = mode_tile_px(t, x, y);
		stream8((long)t << 8, 256);
	}
	target(CT_PAGE);
	memset(table, 0, sizeof table);
	for (m = 0; m < 4; m++)
		for (k = 0; k < 12; k++) {
			s = m * 12 + k;
			sprite(s, 24 + k * 48, 24 + m * 80, 1, 0x80, 2, 2);
			table[s * 8 + 7] = m | ((k + 3) << 4);
			sprite(48 + s, 40 + k * 48, 40 + m * 80, 1, 0x80 | (k & 1 ? 0x40 : 0), 2, 2);
			table[(48 + s) * 8 + 7] = ((m + 1) & 3) | (k << 4);
		}
	sprites_run(0, 96);
	commit();
	t0 = ticks();
	while (ticks() < t0 + 60L * secs && card_key() != 'q')
		;
	finish();
	out("M");
	return 0;
}

/* ------------------------------------------------------------------ */

int usage(void)
{
	fprintf(stderr, "usage: gxbench t | x WHAT REPS [N] | c UNITS [V] |\n"
	    "       f FRAMES S D W M P A [K Q] | o K SECS | g MODE SECS | m [SECS]\n");
	return 2;
}

int main(int argc, char **argv)
{
	int r;

	if (argc < 2)
		return usage();
	switch (argv[1][0]) {
	case 't':
		r = timers();
		break;
	case 'x':
		if (argc < 4)
			return usage();
		r = xfer(argv[2], atol(argv[3]), argc > 4 ? atoi(argv[4]) : 0);
		break;
	case 'c':
		if (argc < 3)
			return usage();
		r = cpu(atol(argv[2]), argc > 3 ? atoi(argv[3]) : 0);
		break;
	case 'm':
		r = modes(argc > 2 ? atoi(argv[2]) : 999);
		break;
	case 'f':
		if (argc < 9)
			return usage();
		r = frameloop(atol(argv[2]), atoi(argv[3]), atoi(argv[4]),
		    atoi(argv[5]), atoi(argv[6]), atoi(argv[7]), atoi(argv[8]),
		    argc > 9 ? atoi(argv[9]) : 8, argc > 10 ? atoi(argv[10]) : 0);
		break;
	case 'o':
		if (argc < 4)
			return usage();
		r = overlap(atoi(argv[2]), atoi(argv[3]));
		break;
	case 'e':
		/* The harness's end marker (exit_marker E0077B == $A5): slot
		 * 3's screen hole, which is the card's and unused. */
		__asm("SEP #$20", "LDA #$A5", "STAL $E0077B", "REP #$20");
		return 0;
	case 'g':
		if (argc < 4)
			return usage();
		r = geometry(atoi(argv[2]), atoi(argv[3]));
		break;
	default:
		return usage();
	}
	if (csv != NULL)
		fclose(csv);
	return r;
}
