/* SPDX-License-Identifier: BSD-2-Clause
 * SPDX-FileCopyrightText: Copyright (c) 2026 flux and the FGX contributors
 * FGX-Provenance: none.  Original FGX code.
 */
/*
 * conmouse.c -- the console's mouse: a pointer, and text copied and pasted.
 * conmouse(4) is what it does; conmouse.s has the entry and the way to the console.
 *
 * It is called at the kernel's safe points and never sleeps.  Whatever is on the
 * screen is the console's: a cell is asked for when it is wanted, and what is marked
 * is told to the console, which draws it (console_mark.s).
 *
 * The pointer is 8 by 16 dots a cell, whatever shows it.  On the A2FPGA card it is
 * the card's own, laid over the picture; else the cell it is in is inverted.
 */
#include <sys/types.h>
#include <machine/vuid_event.h>

#define CLIP	2000
#define TWICE	30			/* ticks: a second click counts */
#define REST	300			/* and the pointer goes away */
#define CARD_POINTER	0x0120		/* x (2), y (2), show */
#define CARD_SHAPES	0x0800		/* 32 by 32, 0 is clear */
#define BLACK	16			/* of the console's palette; 0 is clear here */
#define WHITE	15

int cn_id, cn_val;			/* cn_next()'s event */
int cn_cols, cn_rows, cn_how;		/* cn_size()'s */
unsigned char cn_buf[32];		/* cn_regs()'s */

static int x, y, shown, shaped, vc;
static int sel[2];			/* the first cell, and the one after the last */
static int anchor[2], first, clicks, drag;
static unsigned when, rest;
static char clip[CLIP];
static int nclip, typed, line;		/* typed of them are, on the line */

static char arrow[17][13] = {
	"oo", "oXo", "oXXo", "oXXXo", "oXXXXo", "oXXXXXo", "oXXXXXXo", "oXXXXXXXo",
	"oXXXXXXXXo", "oXXXXXXXXXo", "oXXXXXXooooo", "oXXXoXXo", "oXXo oXXo",
	"oXo  oXXo", "oo    oXXo", "o     oXXo", "       oo"
};

static int
cell()
{
	return y / 16 * cn_cols + x / 8;
}

/* What is in a cell, for the clipboard: a line that is drawn becomes ASCII. */
static int
letter(c)
int c;
{
	c = cn_cell(c);
	if (c & 0x8000) {
		c &= 0xFF;
		return c == 'q' ? '-' : c == 'x' ? '|' : '+';
	}
	c &= 0xFF;
	return c < ' ' || c > '~' ? ' ' : c;
}

static void
shape()
{
	int i, k, end;

	for (i = 0; i < 32; i++) {
		for (end = k = 0; k < 32; k++) {
			if (i > 16 || k > 12 || arrow[i][k] == 0)
				end = 1;
			cn_buf[k] = end ? 0 : arrow[i][k] == 'X' ? BLACK : arrow[i][k] == 'o' ? WHITE : 0;
		}
		cn_regs(CARD_SHAPES + i * 32, 32);
	}
	shaped = 1;
}

static void
pointer(on)
int on;
{
	int px;

	if (cn_how < 0) {
		if (on && !shaped)
			shape();
		px = cn_cols == 80 ? 2 * x : x;
		cn_buf[0] = px;
		cn_buf[1] = px >> 8;
		cn_buf[2] = y;
		cn_buf[3] = y >> 8;
		cn_buf[4] = on;
		if (on || shown)
			cn_regs(CARD_POINTER, 5);
		cn_mark(sel[0], sel[1], 0);
	} else
		cn_mark(sel[0], sel[1], on ? cell() + 1 : 0);
	shown = on;
}

/* What a click there takes: a cell, a word, a row. */
static void
take(c, p)
int c, *p;
{
	int row;

	row = c - c % cn_cols;
	p[0] = c;
	p[1] = c + 1;
	if (clicks == 3) {
		p[0] = row;
		p[1] = row + cn_cols;
	} else if (clicks == 2 && letter(c) != ' ') {
		while (p[0] > row && letter(p[0] - 1) != ' ')
			p[0]--;
		while (p[1] < row + cn_cols && letter(p[1]) != ' ')
			p[1]++;
	}
}

static void
press()
{
	int c;

	c = cell();
	clicks = c == first && cn_ticks() - when < TWICE ? clicks % 3 + 1 : 1;
	first = c;
	when = cn_ticks();
	take(c, anchor);
	sel[0] = sel[1] = 0;
	if (clicks > 1) {
		sel[0] = anchor[0];
		sel[1] = anchor[1];
	}
	drag = 1;
}

static void
extend()
{
	int c, to[2];

	c = cell();
	if (clicks == 1 && c == first && sel[0] == sel[1])
		return;				/* a click, so far */
	take(c, to);
	sel[0] = anchor[0] < to[0] ? anchor[0] : to[0];
	sel[1] = anchor[1] > to[1] ? anchor[1] : to[1];
}

/* A row's blanks at its end are left out.  A row that is full goes on in the next one. */
static void
copy()
{
	int c, end, last;

	drag = 0;
	if (sel[0] == sel[1])
		return;
	for (nclip = 0, c = sel[0]; c < sel[1]; c = end) {
		last = end = c - c % cn_cols + cn_cols;
		if (end > sel[1])
			last = end = sel[1];
		else
			while (last > c && letter(last - 1) == ' ')
				last--;
		for (; c < last && nclip < CLIP; c++)
			clip[nclip++] = letter(c);
		if (last < end && end < sel[1] && nclip < CLIP)
			clip[nclip++] = '\n';
	}
	typed = nclip;
}

/* As if it were typed, as fast as it is read. */
static void
paste()
{
	int n, r;

	for (n = 0; typed < nclip && n < 64; n++) {
		r = cn_type(line, clip[typed] == '\n' ? '\r' : clip[typed]);
		if (r < 0)
			typed = nclip;
		if (r <= 0)
			break;
		typed++;
	}
}

static int
within(v, end)
int v, end;
{
	return v < 0 ? 0 : v >= end ? end - 1 : v;
}

/* taken: a program opens the mouse.  Else there are events, or what was asked for with
 * cn_due() has come. */
int
cm_work(taken)
int taken;
{
	int moved, k;

	if (taken || cn_busy()) {
		if (taken) {
			cn_size();
			sel[0] = sel[1] = 0;
			pointer(0);
		}
		while (cn_next())
			;
		shown = shaped = drag = 0;
		sel[0] = sel[1] = 0;
		return 0;
	}
	cn_size();
	k = cn_vc();
	if (k != vc || (cn_how & 1)) {		/* another console, or output */
		vc = k;
		sel[0] = sel[1] = drag = 0;
	}
	moved = 0;
	while (cn_next()) {
		k = cn_val;
		switch (cn_id) {
		case LOC_X_DELTA:
			x = within(x + k, cn_cols * 8);
			break;
		case LOC_Y_DELTA:
			y = within(y - k, cn_rows * 16);
			break;
		case MS_LEFT:
			if (k == 0) {
				copy();
				break;
			}
			if (!cn_option()) {
				press();
				break;
			}
			/* FALLTHROUGH */
		case MS_MIDDLE:
		case MS_RIGHT:
			if (k != 0) {
				typed = 0;
				line = cn_focus();
			}
			break;
		}
		if (drag)
			extend();
		moved = 1;
	}
	if (moved) {
		pointer(1);
		rest = cn_ticks();
	} else if (shown && cn_ticks() - rest >= REST)
		pointer(0);
	paste();
	cn_due(typed < nclip ? 1 : shown ? REST / 5 : 0);
	return 0;
}
