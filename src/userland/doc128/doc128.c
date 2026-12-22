/* SPDX-License-Identifier: BSD-2-Clause
 * SPDX-FileCopyrightText: Copyright (c) 2026 flux and the FGX contributors
 *
 * FGX-Provenance: none.  Original FGX code.
 */
/* doc128 [-6] [-s] [file] -- play 128K of sound from the A2FPGA card's Ensoniq.
 *
 * The card's copy of the DOC has two 64K banks of sound RAM; a IIgs has one.
 * Both are reached through the card's own GLU window at $C0B8-$C0BB: bit 4
 * of its control register picks the bank the CPU writes, and bit 6 of an
 * oscillator's table-size register picks the bank it plays.  The IIgs's own
 * GLU at $C03C only reaches the lower bank, so this plays over HDMI alone.
 *
 * With no file it makes an eight-note scale, 16K a note, so notes 1-4 sit
 * in the lower bank and 5-8 in the upper.  A file is 8-bit unsigned samples
 * at 26320 Hz, up to 128K.  The sound is four 32K blocks.  Each side
 * plays them on a swap pair, 4/5 left and 6/7 right: when one oscillator's
 * block ends the DOC starts its partner on the next with no gap, and the
 * program loads the block after that into the one that stopped.  The last
 * block is one-shot, so it halts.  -6 keeps everything in the lower bank, as a 64K DOC
 * must: the second half lands on the first and is heard twice.
 *
 * -s takes a stereo file, left and right samples interleaved, up to 64K of
 * each: the left side fills the lower bank and the right the upper, and the
 * two play together, 2.5 s at 26320 Hz.  With -6 the same 2.5 s must fit
 * one bank, so each side is averaged to half the samples, 32K a side, and
 * played at 13160 Hz. */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <fcntl.h>
#include <unistd.h>
#include <time.h>
#include "../card/card.h"

#define CHUNK	64		/* bytes sent with interrupts off */
#define BLOCK	32768L		/* one oscillator table */
#define OSC	4		/* first oscillator; 0 is the kernel's bell */

unsigned char d_buf[CHUNK];
int d_ctl, d_ptr, d_v, d_n;

static int vol, low, stereo;
static unsigned char page0[256];

/* The control register keeps the system volume in its low four bits. */
static void
doc_wr(reg, v)
int reg, v;
{
	d_ctl = vol;
	d_ptr = reg;
	d_v = v;
	__asm("PHP", "SEI", "SEP #$20", "LDA d_ctl", "STAL $E0C0B8",
	    "LDA d_ptr", "STAL $E0C0BA", "LDA d_v", "STAL $E0C0B9",
	    "PLP", "MX %00");
}

static int
doc_rd(reg)
int reg;
{
	d_ctl = vol;
	d_ptr = reg;
	d_v = 0;
	__asm("PHP", "SEI", "SEP #$20", "LDA d_ctl", "STAL $E0C0B8",
	    "LDA d_ptr", "STAL $E0C0BA", "LDAL $E0C0B9", "LDAL $E0C0B9",
	    "STA d_v", "PLP", "MX %00");
	return d_v;
}

/* d_n bytes of d_buf to sound RAM at addr in bank, auto-incrementing. */
static void
ram_put(bank, addr, n)
int bank, n;
unsigned addr;
{
	d_ctl = 0x60 | bank << 4 | vol;
	d_ptr = addr;
	d_n = n;
	__asm("PHP", "SEI", "SEP #$20", "LDA d_ctl", "STAL $E0C0B8",
	    "LDA d_ptr", "STAL $E0C0BA", "LDA d_ptr+1", "STAL $E0C0BB",
	    "LDX #0", "@d_w", "LDA d_buf,X", "STAL $E0C0B9", "INX",
	    "CPX d_n", "BCC @d_w", "PLP", "MX %00");
}

/* The first read starts the fetch; bit 7 is busy until it is back. */
static int
ram_get(bank, addr)
int bank;
unsigned addr;
{
	d_ctl = 0x40 | bank << 4 | vol;
	d_ptr = addr;
	d_v = 0;
	__asm("PHP", "SEI", "SEP #$20", "LDA d_ctl", "STAL $E0C0B8",
	    "LDA d_ptr", "STAL $E0C0BA", "LDA d_ptr+1", "STAL $E0C0BB",
	    "LDAL $E0C0B9", "LDX #0", "@d_b", "DEX", "BEQ @d_t",
	    "LDAL $E0C0B8", "BMI @d_b", "@d_t", "LDAL $E0C0B9", "STA d_v",
	    "PLP", "MX %00");
	return d_v;
}

static int
banks_differ()
{
	unsigned a = 0x1234;

	d_buf[0] = 0x55;
	ram_put(0, a, 1);
	d_buf[0] = 0xAA;
	ram_put(1, a, 1);
	return ram_get(0, a) == 0x55 && ram_get(1, a) == 0xAA;
}

/* Note n of the scale, sample i of 16384: a triangle that fades to 0. */
static unsigned step[8];
static unsigned phase;
static int hz[8] = { 523, 587, 659, 698, 784, 880, 988, 1047 };

static int
note(n, i)
int n, i;
{
	int p, tri, amp, s;

	if (i == 0)
		phase = 0;
	phase += step[n];
	p = phase >> 8;
	tri = p < 128 ? 2 * p - 128 : 383 - 2 * p;
	amp = 127 - (i >> 7);
	s = 128 + tri * amp / 128;
	return s < 1 ? 1 : s;
}

/* A stereo file: left to the lower bank, right to the upper, or with -6
 * each side at half the samples, left at $0000 and right at $8000. */
static unsigned char lr[2 * CHUNK], side[2][CHUNK];

static int
load_stereo(fd)
int fd;
{
	long f;
	int i, got, n, blocks;

	blocks = 0;
	for (f = 0; f < 2 * BLOCK; f += CHUNK) {
		got = read(fd, (char *)lr, 2 * CHUNK);
		if (got <= 0)
			break;
		blocks = (int)(f / BLOCK) + 1;
		for (i = got; i < 2 * CHUNK; i++)
			lr[i] = 0x80;
		n = low ? CHUNK / 2 : CHUNK;
		for (i = 0; i < n; i++)
			if (low) {
				side[0][i] = (lr[4 * i] + lr[4 * i + 2]) / 2;
				side[1][i] = (lr[4 * i + 1] + lr[4 * i + 3]) / 2;
			} else {
				side[0][i] = lr[2 * i];
				side[1][i] = lr[2 * i + 1];
			}
		for (i = 0; i < 2; i++) {
			memcpy(d_buf, side[i], n);
			for (got = 0; got < n; got++)
				if (d_buf[got] == 0)
					d_buf[got] = 1;	/* 0 halts the DOC */
			if (low)
				ram_put(0, (unsigned)(i ? 0x8000 : 0) +
				    (unsigned)(f / 2), n);
			else
				ram_put(i, (unsigned)f, n);
		}
	}
	return low && blocks ? 1 : blocks;
}

/* Fill the four blocks; returns how many hold sound. */
static int
load(fd)
int fd;
{
	long off;
	int k, i, n, got, blocks;

	for (k = 0; k < 8; k++)
		step[k] = (unsigned)((long)hz[k] * 65536L / 26320L);
	blocks = fd < 0 ? 4 : 0;
	for (off = 0; off < 4 * BLOCK; off += CHUNK) {
		if (fd < 0) {
			n = (int)(off >> 14);
			for (i = 0; i < CHUNK; i++)
				d_buf[i] = note(n, (int)(off & 16383) + i);
		} else {
			got = fd < 0 ? 0 : read(fd, (char *)d_buf, CHUNK);
			if (got < 0)
				got = 0;
			if (got > 0)
				blocks = (int)(off / BLOCK) + 1;
			else
				fd = -2;
			for (i = 0; i < CHUNK; i++)
				if (i >= got)
					d_buf[i] = 0x80;
				else if (d_buf[i] == 0)
					d_buf[i] = 1;	/* 0 halts the DOC */
		}
		ram_put(low ? 0 : (int)(off >> 16), (unsigned)off, CHUNK);
	}
	return blocks;
}

/* Block k into the halted oscillator of each side's pair: swap if a block
 * follows it, one-shot if it is the last. */
static void
block(k, blocks)
int k, blocks;
{
	int side, o, n;

	for (side = 0; side < 2; side++) {
		o = OSC + 2 * side + (k & 1);
		for (n = 0; n < 10000 && !(doc_rd(0xA0 + o) & 1); n++)
			;			/* the right side ends a moment later */
		if (stereo && low) {		/* one bank, a half each */
			doc_wr(0x80 + o, side ? 0x80 : 0x00);
			doc_wr(0xC0 + o, 0x3F);
		} else if (stereo) {		/* a bank each */
			doc_wr(0x80 + o, k & 1 ? 0x80 : 0x00);
			doc_wr(0xC0 + o, side ? 0x7F : 0x3F);
		} else {
			doc_wr(0x80 + o, k & 1 ? 0x80 : 0x00);
			doc_wr(0xC0 + o, (!low && k > 1 ? 0x40 : 0) | 0x3F);
		}
		doc_wr(0xA0 + o, (k + 1 < blocks ? 0x07 : 0x03) | side << 4);
	}
}

static void
halt_all()
{
	int o;

	for (o = OSC; o < OSC + 8; o++)
		doc_wr(0xA0 + o, 0x03 | (o & 1) << 4);
}

int
main(argc, argv)
int argc;
char **argv;
{
	int k, o, fd, blocks, e1, n, ok;
	unsigned f;
	unsigned a;
	long t;

	fd = -1;
	for (k = 1; k < argc; k++)
		if (strcmp(argv[k], "-6") == 0)
			low = 1;
		else if (strcmp(argv[k], "-s") == 0)
			stereo = 1;
		else if (argv[k][0] == '-' || fd >= 0) {
			fprintf(stderr, "usage: doc128 [-6] [-s] [file]\n");
			return 2;
		} else if ((fd = open(argv[k], O_RDONLY)) < 0) {
			perror(argv[k]);
			return 1;
		}
	if (stereo && fd < 0) {
		fprintf(stderr, "doc128: -s needs a file\n");
		return 2;
	}
	if (card_here() < 0) {
		fprintf(stderr, "doc128: no A2FPGA card\n");
		return 1;
	}
	vol = card_rd(8) & 0x0F;		/* $C0B8 */
	/* Anything left running would play this program's data as noise.
	 * They stay halted after: restarted, they would play it at the end. */
	for (o = 0, k = 0; o < 32; o++)
		if (!((a = doc_rd(0xA0 + o)) & 1)) {
			doc_wr(0xA0 + o, a | 1);
			k++;
		}
	if (k)
		printf("doc128: halted %d running oscillators\n", k);
	halt_all();
	if (!banks_differ()) {
		fprintf(stderr, "doc128: the card has one bank of sound RAM\n");
		return 1;
	}
	printf("doc128: two banks of sound RAM\n");
	for (a = 0; a < 256; a++)		/* the bell's wave */
		page0[a] = ram_get(0, a);
	/* The scan rate is 894886 Hz / (oscillators + 2); the frequency is
	 * set from it, so the oscillator count is left as the IIgs has it,
	 * unless it is too few to reach oscillator 7. */
	e1 = doc_rd(0xE1);
	n = ((e1 >> 1) & 0x1F) + 1;
	if (n < OSC + 4)
		doc_wr(0xE1, (OSC + 3) << 1);
	f = (unsigned)((26320L * 512L * ((n < OSC + 4 ? OSC + 4 : n) + 2) +
	    447443L) / 894886L);
	if (stereo && low)
		f >>= 1;			/* half the samples */

	blocks = stereo ? load_stereo(fd) : load(fd);
	printf("doc128: %d blocks%s%s\n", blocks, stereo ? " a side" : "",
	    low ? ", all in the lower bank" : "");
	for (o = OSC; o < OSC + 8; o++) {
		doc_wr(0x00 + o, f & 0xFF);	/* 26320 Hz (13160 with -6 -s) */
		doc_wr(0x20 + o, f >> 8);
		doc_wr(0x40 + o, 0xFF);
	}
	block(0, blocks);
	if (blocks > 1)
		block(1, blocks);
	doc_wr(0xA0 + OSC, (blocks > 1 ? 0x06 : 0x02));		/* go */
	doc_wr(0xA0 + OSC + 2, (blocks > 1 ? 0x06 : 0x02) | 0x10);
	ok = 1;
	for (k = 0; k < blocks && ok; k++) {
		o = OSC + (k & 1);
		t = time((long *)0);
		while (!(doc_rd(0xA0 + o) & 1))
			if (time((long *)0) - t > 4) {
				fprintf(stderr, "doc128: block %d never ended\n",
				    k + 1);
				ok = 0;
				break;
			}
		if (k + 2 < blocks)	/* its partner plays k + 1 now */
			block(k + 2, blocks);
	}
	halt_all();
	for (a = 0; a < 256; a += CHUNK) {
		memcpy(d_buf, page0 + a, CHUNK);
		ram_put(0, a, CHUNK);
	}
	if (n < OSC + 4)
		doc_wr(0xE1, e1);
	return ok ? 0 : 1;
}
