/* drywell -- drywell(1): a town in the desert, seen from above at an angle, with
 * the A2FPGA card's 1280x720 dots or its 640x360.
 *
 * FGX-Provenance: none.  Original FGX code.
 *
 * Page 1 of the card holds the pictures of the ground and of what stands on it,
 * and the panel; page 0 is the part of the town that is seen, which the card
 * shows from any place on, round its edges.  So to go somewhere is to draw what
 * comes into view, with the blitter, in pieces.  People are sprites.  Somebody
 * behind a wall is a sprite too, and so then is the wall.
 *
 * Both formats have pages of their own, and all the pictures are there twice, so
 * that m goes from one to the other.  All places here are 1280x720 dots, of the
 * whole town; at 640x360 they are halved as they go to the card.
 *
 * The file, /usr/fgx/lib/shows/drywell.dat, is made by tools/mkdrywell.py: chunks of a
 * type byte, a zero, an address (4 bytes), a length (4 bytes) and that many bytes.
 *
 *	0, 1	page 1 of 1280x720, and of 640x360
 *	4-6, 8	the card's stream targets: maps, cells, high tiles, and 8 the low ones
 *	16, 17	the Ensoniq's memory and the music (../cardplay/tune.c)
 *	22	the palette
 *	40	the ground, an int a tile: its picture, $80 one cannot walk there,
 *		$100 on: sand blows in over a side
 *	41	what stands there (struct thing), the farthest first
 *	42, 43	for each 256x192 dots of the town where its list begins; the lists
 *	44	the sprites' first tiles: at 1280x720, then at 640x360
 *	46	what the wanderer does without anybody at the keys
 *	47	numbers (struct town)
 */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <fcntl.h>
#include <unistd.h>
#include <fgx.h>
#include "../card/card.h"
#include "../cardplay/tune.h"

#define CR_PLACE	0x0178		/* the page's, and $017E */
#define CR_WINDOW	0x0150		/* the cells', and $0164 */
#define VIEW_H		592		/* the town's rows; the panel is below */
#define BW		32		/* a block, what is drawn at least */
#define BH		24
#define COLS		40		/* of them on the page */
#define ROWS		30
#define MAXN		36
#define NTHING		160
#define NLIST		600
#define NBEETLE		3

struct thing {
	int x, y, w, h;			/* where it is seen, with its shadow */
	int ax, ay;			/* its picture on page 1 */
	int deep;			/* where its foot is, down */
	int sx, sy, sw, sh;		/* it without the shadow, as sprites; or 0 */
	int big, small;			/*   and their tiles */
};
struct town {
	int n, ox, oy, ticks, cols, rows;
	int i, j, ti, tj, fi, fj;	/* the wanderer, the trader and the fire */
	int beetle[NBEETLE * 2];
	int nthing, fringe;
} town;

int ground[MAXN * MAXN];
struct thing things[NTHING];
int first[200];
unsigned char lists[NLIST];
int tile_[400];
char way[256];

/* Who there is: 0 the wanderer, 1 the trader, and beetles. */
#define NWHO	(2 + NBEETLE)
struct who {
	int i, j;			/* the tile it is on or goes to */
	int x, y;			/* its feet */
	int fx, fy, tx, ty;		/* from and to */
	int t, len;			/* how far, in ticks, of how many */
	int dir, dead;
} who[NWHO];

static int di[8] = { 1, 1, 0, -1, -1, -1, 0, 1 }, dj[8] = { 0, 1, 1, 1, 0, -1, -1, -1 };

int lo;					/* 640x360 */
int camx, camy, held_x, held_y;		/* the view, and the first block that is drawn */
long polls;
static char *name = "drywell";
static int fd = -1, flash;

/* ---- drawing the town ---- */

int b_x, b_y, b_w, b_h, b_ax, b_ay;
int bx0, by0, bx1, by1, px, py;		/* the piece, and where on the page it is */

static void
pic(x, y, w, h, ax, ay)
int x, y, w, h, ax, ay;
{
	if (x < bx0) {
		ax += bx0 - x;
		w -= bx0 - x;
		x = bx0;
	}
	if (y < by0) {
		ay += by0 - y;
		h -= by0 - y;
		y = by0;
	}
	if (x + w > bx1)
		w = bx1 - x;
	if (y + h > by1)
		h = by1 - y;
	if (w <= 0 || h <= 0)
		return;
	b_x = x + px;
	b_y = y + py;
	b_w = w;
	b_h = h;
	b_ax = ax;
	b_ay = ay;
	/* card_blit(CB_COPYKEY | CB_FROM1, ...): there are 2,000 in a view. */
	__asm("LDA lo", "BEQ @bf",
	    "LSR b_x", "LSR b_y", "LSR b_w", "LSR b_h", "LSR b_ax", "LSR b_ay",
	    "@bf", "SEP #$20", "MX %10", "@bw", "LDAL $E0C0BE", "AND #$20", "BNE @bw",
	    "LDA #$80", "STAL $E0C0B6",
	    "LDA b_x", "STAL $E0C0B2", "LDA b_x+1", "STAL $E0C0B2",
	    "LDA b_y", "STAL $E0C0B2", "LDA b_y+1", "STAL $E0C0B2",
	    "LDA b_w", "STAL $E0C0B2", "LDA b_w+1", "STAL $E0C0B2",
	    "LDA b_h", "STAL $E0C0B2", "LDA b_h+1", "STAL $E0C0B2",
	    "LDA b_ax", "STAL $E0C0B2", "LDA b_ax+1", "STAL $E0C0B2",
	    "LDA b_ay", "STAL $E0C0B2", "LDA b_ay+1", "STAL $E0C0B2",
	    "LDA #0", "STAL $E0C0B2", "LDA #$D3", "STAL $E0C0B6", "REP #$20", "MX %00");
}

static void
ground1(n, x, y)
int n, x, y;
{
	int row;

	for (row = 0; n >= 13; n -= 13)
		row += 48;
	pic(x, y, 96, 48, n * 96, row);
}

/* nw by nh blocks from (bx, by) on, all in one bucket and not across the page's
 * edge: the ground, then what stands on it, the farthest first. */
static void
piece(bx, by, nw, nh)
int bx, by, nw, nh;
{
	int s, s1, d, d0, d1, i, j, v, k, x, y, n, next, *g;
	struct thing *p;

	bx0 = bx * BW;
	by0 = by * BH;
	bx1 = bx0 + nw * BW;
	by1 = by0 + nh * BH;
	px = bx % COLS * BW - bx0;
	py = by % ROWS * BH - by0;
	s = (by0 - town.oy + 2352) / 24 - 99;
	s1 = (by1 - town.oy + 2399) / 24 - 100;
	d0 = (bx0 - town.ox + 4752) / 48 - 99;
	d1 = (bx1 - town.ox + 4847) / 48 - 100;
	next = town.n - 1;
	for (; s <= s1; s++) {
		y = town.oy + s * 24;
		d = d0 + ((s ^ d0) & 1);
		x = town.ox + d * 48 - 48;
		i = (s + d) >> 1;
		j = (s - d) >> 1;
		g = &ground[i * town.n + j];
		for (; d <= d1; d += 2, x += 96, i++, j--, g += next) {
			if (i < 0 || j < 0 || i >= town.n || j >= town.n) {
				ground1((i & 3) << 2 | (j & 3), x, y);
				continue;
			}
			v = *g;
			ground1(v & 0x7F, x, y);
			if (v & 0xF00)
				for (k = 0; k < 4; k++)
					if (v & 0x100 << k)
						ground1(town.fringe + k, x, y);
		}
	}
	i = by / 8 * town.cols + bx / 8;
	if (by / 8 >= town.rows || bx / 8 >= town.cols)
		return;
	for (n = first[i]; n < first[i + 1]; n++) {
		p = &things[lists[n]];
		pic(p->x, p->y, p->w, p->h, p->ax, p->ay);
	}
}

/* What is still to be drawn, in blocks. */
#define NTODO	16
struct todo {
	int x, y, w, h;
} todo[NTODO];
int ntodo;

/* One piece of the first of them. */
static void
some()
{
	struct todo *p = todo;
	int w, h;

	w = 8 - (p->x & 7);
	h = 8 - (p->y & 7);
	if (w > p->w)
		w = p->w;
	if (h > p->h)
		h = p->h;
	if (w > COLS - p->x % COLS)
		w = COLS - p->x % COLS;
	if (h > ROWS - p->y % ROWS)
		h = ROWS - p->y % ROWS;
	piece(p->x, p->y, w, h);
	/* The rest of this row of pieces, and then the rows below it. */
	if (w < p->w && h < p->h) {
		if (ntodo < NTODO) {
			todo[ntodo] = *p;
			todo[ntodo].y += h;
			todo[ntodo++].h -= h;
			p->h = h;
		}
		p->x += w;
		p->w -= w;
	} else if (w < p->w) {
		p->x += w;
		p->w -= w;
	} else if (h < p->h) {
		p->y += h;
		p->h -= h;
	} else {
		ntodo--;
		memcpy((char *)todo, (char *)(todo + 1), ntodo * sizeof todo[0]);
	}
}

static void
want(x, y, w, h)
int x, y, w, h;
{
	while (ntodo >= NTODO - 1)
		some();
	todo[ntodo].x = x;
	todo[ntodo].y = y;
	todo[ntodo].w = w;
	todo[ntodo++].h = h;
}

/* The page holds COLS by ROWS blocks from (held_x, held_y) on; where the view has
 * gone on by one, a column or a row of them is new. */
static void
look()
{
	int x, y;

	x = (camx + BW / 2) / BW;
	y = camy / BH - 2;
	if (y < 0)
		y = 0;
	while (held_x < x)
		want(held_x++ + COLS, held_y, 1, ROWS);
	while (held_x > x)
		want(--held_x, held_y, 1, ROWS);
	while (held_y < y)
		want(held_x, held_y++ + ROWS, COLS, 1);
	while (held_y > y)
		want(held_x, --held_y, COLS, 1);
}

/* ---- the sprites ---- */

unsigned char table[2048];
int nsprite, lastsprite;

static void
sprite(x, y, tile, size, mode)
int x, y, tile, size, mode;
{
	unsigned char *p;

	if (nsprite == 256)
		return;
	p = &table[nsprite++ << 3];
	((int *)p)[0] = x;
	((int *)p)[1] = y;
	p[4] = tile;
	p[5] = tile >> 8 & 7 | 0x80 | (lo ? 0x10 : 0);	/* behind the dust */
	p[6] = size | (tile & 0x800 ? 0x10 : 0);
	p[7] = mode;
}

/* A thing, over whoever is behind it. */
static void
cover(p)
struct thing *p;
{
	int x, y, w, h, n, x0, y0, tw, th;

	x0 = p->sx - camx;
	y0 = p->sy - camy;
	w = p->sw;
	h = p->sh;
	n = p->big;
	if (lo) {
		x0 >>= 1;
		y0 >>= 1;
		w >>= 1;
		h >>= 1;
		n = p->small;
	}
	for (y = 0; y < h; y += 64) {
		th = h - y > 64 ? 4 : (h - y) >> 4;
		for (x = 0; x < w; x += 64) {
			tw = w - x > 64 ? 4 : (w - x) >> 4;
			sprite(x0 + x, y0 + y, n, tw - 1 | (th - 1) << 2, 0);
			n += tw * th;
		}
	}
}

/* The tiles of tile_[]: who by direction and step. */
#define T_WANDER	0		/* 8 of 9: standing, and 8 steps */
#define T_TRADER	72		/* 8 of 5 */
#define T_BEETLE	112		/* 8 of 4 */
#define T_FLAME		144
#define T_SHADOW	152
#define T_GLOW		153
#define NTILE		154

static void
person(n, t)
int n, t;
{
	struct who *p = &who[n];
	int x, y, k, moves;

	x = p->x - camx;
	y = p->y - camy;
	if (x < -60 || x > 1340 || y < -60 || y > VIEW_H + 70)
		return;
	moves = p->len != 0;
	if (n == 0)
		k = T_WANDER + p->dir * 9 + (moves ? 1 + (t / 4 & 7) : 0);
	else if (n == 1)
		k = T_TRADER + p->dir * 5 + (moves ? 1 + (t / 8 & 3) : 0);
	else
		k = T_BEETLE + p->dir * 4 + (moves ? t / 3 & 3 : 0);
	if (!lo) {
		if (n < 2)
			sprite(x - 24, y - 58, tile_[k], 14, 0);
		else
			sprite(x - 32, y - 32, tile_[k], 11, 0);
	} else {
		x >>= 1;
		y >>= 1;
		sprite(x - 16, n < 2 ? y - 29 : y - 16, tile_[NTILE + k], 5, 0);
	}
	if (p->dead)
		table[(nsprite - 1 << 3) + 5] |= 0x20;		/* on its back */
}

static void
shadow(n)
int n;
{
	int x = who[n].x - camx, y = who[n].y - camy;

	if (lo)
		sprite((x >> 1) - 16, (y >> 1) - 4, tile_[NTILE + T_SHADOW], 1, 1);
	else
		sprite(x - 24, y - 8, tile_[T_SHADOW], 2, 1);
}

/* Everyone, and what covers them, the nearest first. */
static void
sprites(t)
int t;
{
	static int deep[NWHO + 1 + 24], what[NWHO + 1 + 24];
	int n, i, k, m, c, b, x, y, d;
	struct thing *p;

	nsprite = 0;
	n = 0;
	for (i = 0; i <= NWHO; i++) {
		if (i < NWHO) {
			x = who[i].x;
			y = who[i].y;
		} else {			/* the fire */
			x = town.ox + (town.fi - town.fj) * 48;
			y = town.oy + (town.fi + town.fj) * 24 + 27;
		}
		d = y;
		if (x < camx - 60 || x > camx + 1340 || y < camy - 60 || y > camy + VIEW_H + 70)
			continue;
		for (k = n++; k > 0 && deep[k - 1] < d; k--) {
			deep[k] = deep[k - 1];
			what[k] = what[k - 1];
		}
		deep[k] = d;
		what[k] = -1 - i;
		/* What is nearer and would hide some of it, in the four lists about it. */
		for (c = 0; c < 4; c++) {
			if (c == 0 || c == 2)
				b = ((y - c * 30 >> 6) / 3) * town.cols + (x - 24 >> 8);
			else if (x + 24 >> 8 == x - 24 >> 8)
				continue;
			else
				b++;
			if (b < 0 || b >= town.rows * town.cols)
				continue;
			for (m = first[b]; m < first[b + 1]; m++) {
				p = &things[lists[m]];
				if (p->deep <= d || p->sw == 0 || p->sx >= x + 24 || p->sx + p->sw <= x - 24 ||
				    p->sy >= y + 6 || p->sy + p->sh <= y - 58)
					continue;
				for (k = 0; k < n && what[k] != lists[m]; k++)
					;
				if (k < n || n == NWHO + 1 + 24)
					continue;
				for (k = n++; k > 0 && deep[k - 1] < p->deep; k--) {
					deep[k] = deep[k - 1];
					what[k] = what[k - 1];
				}
				deep[k] = p->deep;
				what[k] = lists[m];
			}
		}
	}
	if (flash) {				/* the shot */
		x = who[0].x - camx + (di[who[0].dir] - dj[who[0].dir]) * 22;
		y = who[0].y - camy - 32 + (di[who[0].dir] + dj[who[0].dir]) * 11;
		if (lo)
			sprite((x >> 1) - 16, (y >> 1) - 16, tile_[NTILE + T_GLOW], 5, 0);
		else
			sprite(x - 32, y - 32, tile_[T_GLOW], 15, 0);
	}
	for (i = 0; i < n; i++)
		if (what[i] >= 0)
			cover(&things[what[i]]);
		else if ((k = -1 - what[i]) < NWHO)
			person(k, t);
		else {
			x = town.ox + (town.fi - town.fj) * 48 - camx;
			y = town.oy + (town.fi + town.fj) * 24 + 27 - camy;
			k = T_FLAME + (t / 5 & 7);
			if (lo)
				sprite((x >> 1) - 8, (y >> 1) - 23, tile_[NTILE + k], 4, 0);
			else
				sprite(x - 16, y - 46, tile_[k], 9, 0);
		}
	for (i = 0; i < NWHO; i++)
		shadow(i);
	k = nsprite > lastsprite ? nsprite : lastsprite;
	for (i = nsprite; i < k; i++)
		table[(i << 3) + 5] = 0;
	lastsprite = nsprite;
	while (card_rd(14) & 0x04)		/* the last ones are being taken */
		;
	/* All of it, 32 bytes with interrupts off. */
	memcpy((char *)card_buf, (char *)table, k << 3);
	card_regs(CR_TABLE, k << 3);
}

/* ---- the panel ---- */

#define LINES	6
static char said[LINES][104];

static void
say(s)
char *s;
{
	static char line_[104];
	int n, k, was;

	for (n = 0; n < LINES; n++) {		/* no more of a line than has been in it */
		was = strlen(said[n]);
		strcpy(said[n], n < LINES - 1 ? said[n + 1] : s);
		strcpy(line_, said[n]);
		for (k = strlen(line_); k < was; k++)
			line_[k] = ' ';
		line_[k] = 0;
		card_text(4, 38 + n, n == LINES - 1 ? 0x9E : 0x99, 0, CF_CLEAR, line_);
	}
}

static int hits = 34, rounds = 12, water = 3;

static void
status()
{
	char s[40];

	sprintf(s, "HIT POINTS  %2d/34", hits);
	card_text(128, 38, 0x9D, 0, CF_CLEAR, s);
	sprintf(s, "ROUNDS      %2d   ", rounds);
	card_text(128, 39, 0x9B, 0, CF_CLEAR, s);
	sprintf(s, "WATER       %2d   ", water);
	card_text(128, 40, 0x9B, 0, CF_CLEAR, s);
	card_text(128, 42, 0x9F, 0, CF_CLEAR, lo ? "640 x 360   " : "1280 x 720  ");
	card_text(128, 43, 0x99, 0, CF_CLEAR, lo ? "m: 1280 x 720   " : "m: 640 x 360    ");
}

/* ---- the card ---- */

static void
place()
{
	int *p = (int *)card_buf;

	p[0] = camx % 1280;
	p[1] = camy % 720;
	p[2] = VIEW_H;
	if (lo) {
		p[0] >>= 1;
		p[1] >>= 1;
		p[2] >>= 1;
	}
	card_buf[6] = lo ? 0x27 : 0x47;
	card_regs(CR_PLACE, 7);
}

/* The dust, a layer that only 640x360 has: it drifts on, and stays with the town.  It is
 * 384 dots by 224, and is where it was after ROUND ticks: 14 times across, 3 times down. */
#define ROUND	5376L

static void
dust(t)
int t;
{
	int x, y, *p = (int *)card_buf;

	x = ((camx >> 1) + t) % 384;
	y = (camy >> 1) + (t >> 3) & 0x1FFF;
	memset((char *)card_buf, 0, 21);
	p[1] = 640;
	p[3] = VIEW_H / 2;
	card_buf[12] = x % 24;
	card_buf[13] = x / 24;
	x = y / 28;
	card_buf[14] = x;
	card_buf[15] = x >> 8 | (y % 28) << 3;
	card_buf[20] = 3;
	card_regs(CR_WINDOW, 21);
}

static void
black()
{
	memset((char *)card_buf, 0, 512);
	card_palette(1);
	card_vblank();
}

static unsigned char colors[512];

/* The format that lo says, with the view drawn from nothing. */
static void
show(t)
int t;
{
	black();
	card_mode(lo ? CARD_640 : CARD_1280);
	card_reg(CR_TEXTOVER, 7);
	held_x = (camx + BW / 2) / BW;
	held_y = camy / BH - 2;
	if (held_y < 0)
		held_y = 0;
	ntodo = 0;
	want(held_x, held_y, COLS, ROWS);
	while (ntodo)
		some();
	card_wait();
	sprites(t);
	card_reg(CR_SPRITES, 0);
	place();
	if (lo)
		dust(t);
	card_reg(CR_LAYERS, lo ? 13 : 9);
	status();
	card_vblank();
	memcpy((char *)card_buf, (char *)colors, 512);
	card_palette(1);
}

/* ---- the file ---- */

static int
take(to, n)
char *to;
int n;
{
	int k;

	for (; n > 0; n -= k, to += k)
		if ((k = read(fd, to, n)) <= 0)
			return (-1);
	return (0);
}

static int
load()
{
	static unsigned char head[10];
	long at, len, n, all, got = 0;
	char *p;
	int kind;
	long room;

	all = lseek(fd, 0L, 2);
	lseek(fd, 0L, 0);
#define IS(a)	p = (char *)a; room = sizeof a; break
	for (;;) {
		if (take(head, 10) < 0)
			return (-1);
		kind = head[0];
		at = *(long *)&head[2];
		len = *(long *)&head[6];
		if (head[1])
			card_even(fd);
		p = NULL;
		switch (kind) {
		case 0xFF:
			card_loaded();
			card_bar(23, 0, 0, 0L, 0L);
			return (0);
		case 22: IS(colors);
		case 40: IS(ground);
		case 41: IS(things);
		case 42: IS(first);
		case 43: IS(lists);
		case 44: IS(tile_);
		case 46: IS(way);
		case 47: p = (char *)&town; room = sizeof town; break;
		}
		if (p) {
			if (len > room || take(p, (int)len) < 0)
				return (-1);
			if (kind == 22) {
				memcpy((char *)card_buf, (char *)colors, 512);
				card_palette(1);
				card_text(72, 21, 0xEC, 0, CF_CLEAR, "D R Y W E L L");
				card_bar(23, 0xEC, 0xE8, 0L, all);
			}
			continue;
		}
		if (kind <= 1) {
			card_mode((kind ? CARD_640 : CARD_1280) | CARD_DRAW1);
			card_reg(CR_TEXTOVER, 7);
		} else if (kind < 16)
			card_target(kind == 8 ? CT_TILES : kind);
		else if (kind == 17)
			at = song + TUNE_AT;
		for (; len > 0; len -= n, at += n) {
			room = kind < 16 ? 32768L : 4096;
			n = len > room ? room : len;
			if (kind < 16 ? card_load(fd, at, n) < 0 : take(card_buf, (int)n) < 0)
				return (-1);
			yield();		/* others have work too */
			card_bar(23, 0xEC, 0xE8, got += n, all);
			if (kind < 16)
				continue;
			if (kind == 17)
				memcpy((char *)at, card_buf, (int)n);
			else if (snd_bank)
				tune_ram((unsigned)at, (int)n);
		}
		if (kind < 16) {
			card_wait();
			card_target(CT_PAGE);
		}
	}
}

/* ---- what goes on ---- */

static void
stand(n, i, j)
int n, i, j;
{
	struct who *p = &who[n];

	p->i = i;
	p->j = j;
	p->x = town.ox + (i - j) * 48;
	p->y = town.oy + (i + j) * 24 + 24;
	p->len = 0;
}

static int
freeat(i, j)
int i, j;
{
	int n;

	if (i < 0 || j < 0 || i >= town.n || j >= town.n || ground[i * town.n + j] & 0x80)
		return (0);
	for (n = 0; n < NWHO; n++)
		if (!who[n].dead && who[n].i == i && who[n].j == j)
			return (0);
	return (1);
}

/* A step that way, if it can be. */
static int
step(n, dir)
int n, dir;
{
	struct who *p = &who[n];
	int i = p->i + di[dir], j = p->j + dj[dir];

	p->dir = dir;
	if (!freeat(i, j) || di[dir] && dj[dir] && (ground[i * town.n + p->j] & 0x80 || ground[p->i * town.n + j] & 0x80))
		return (0);
	p->fx = p->x;
	p->fy = p->y;
	p->i = i;
	p->j = j;
	p->tx = town.ox + (i - j) * 48;
	p->ty = town.oy + (i + j) * 24 + 24;
	p->t = 0;
	p->len = dir == 3 || dir == 7 ? 38 : dir & 1 ? 24 : 22;
	return (1);
}

/* On by dt ticks; what is left over when it is there. */
static int
walk(n, dt)
int n, dt;
{
	struct who *p = &who[n];

	if (p->len == 0)
		return (dt);
	p->t += dt;
	if (p->t >= p->len) {
		dt = p->t - p->len;
		p->x = p->tx;
		p->y = p->ty;
		p->len = 0;
		return (dt);
	}
	p->x = p->fx + (p->tx - p->fx) * p->t / p->len;
	p->y = p->fy + (p->ty - p->fy) * p->t / p->len;
	return (0);
}

/* The direction from one to another. */
static int
toward(a, b)
struct who *a, *b;
{
	int x = b->i - a->i, y = b->j - a->j, n;

	x = x > 0 ? (abs(y) > 2 * x ? 0 : 1) : x < 0 ? (abs(y) > -2 * x ? 0 : -1) : 0;
	y = b->j - a->j;
	y = y > 0 ? (abs(b->i - a->i) > 2 * y ? 0 : 1) : y < 0 ? (abs(b->i - a->i) > -2 * y ? 0 : -1) : 0;
	for (n = 0; n < 8; n++)
		if (di[n] == x && dj[n] == y)
			return (n);
	return (a->dir);
}

static int
apart(a, b)
struct who *a, *b;
{
	int x = abs(a->i - b->i), y = abs(a->j - b->j);

	return (x > y ? x : y);
}

static void
talk()
{
	static char *line_[] = {
		"MARA: Water's two caps a cup. Looking's free.",
		"MARA: The pump quit Tuesday. Something with legs got down the pipe.",
		"MARA: Three of them, east of the fire. Bring me quiet and I'll bring you a full canteen."
	};
	static int n;

	who[0].dir = toward(&who[0], &who[1]);
	who[1].dir = toward(&who[1], &who[0]);
	say(line_[n]);
	n = (n + 1) % 3;
}

static void
shoot()
{
	int n, best = 0;
	char s[80];

	for (n = 2; n < NWHO; n++)
		if (!who[n].dead && apart(&who[0], &who[n]) < 7 &&
		    (!best || apart(&who[0], &who[n]) < apart(&who[0], &who[best])))
			best = n;
	if (!best) {
		say("You see nothing worth a bullet.");
		return;
	}
	if (rounds == 0) {
		say("Click.");
		return;
	}
	rounds--;
	who[0].dir = toward(&who[0], &who[best]);
	flash = 7;
	tune_hit(24, 0, 0x30, 0x24, 330, 255);
	tune_hit(25, 1, 0x80, 0x36, 700, 230);
	who[best].dead = 1;
	who[best].len = 0;
	sprintf(s, "You hit the well beetle for %d points. It is dead.", 9 + (best * 5 & 7));
	say(s);
	status();
}

static void
look_about()
{
	int n;

	if (who[0].i < 11 && who[0].j > 15)
		say("The sign says DRYWELL, and under it, smaller: PUMP BROKEN. ASK MARA.");
	else if (apart(&who[0], &who[1]) < 4)
		say("A trader, with everything she owns on her back.");
	else {
		for (n = 2; n < NWHO; n++)
			if (!who[n].dead && apart(&who[0], &who[n]) < 7) {
				say("A beetle the size of a dog. It has noticed you, too.");
				return;
			}
		say("Sand, and what the sand has not got to yet.");
	}
}

static void
blank()
{
	polls += card_blank();
}

static void
follow()
{
	camx = who[0].x - 640 & ~1;
	camy = who[0].y - 330 & ~1;
	if (camx < 0)
		camx = 0;
	if (camy < 0)
		camy = 0;
}

int
main(argc, argv)
int argc;
char **argv;
{
	int k, n, dt, demo, tell, quiet, pause, over;
	long now, last, start, limit, frames_, whole;
	char *w;

	demo = tell = quiet = 0;
	limit = 0;
	while (argc > 1 && argv[1][0] == '-') {
		if (strcmp(argv[1], "-d") == 0)
			demo = 1;
		else if (strcmp(argv[1], "-l") == 0)
			lo = 1;
		else if (strcmp(argv[1], "-q") == 0)
			quiet = 1;
		else if (strcmp(argv[1], "-v") == 0)
			tell = 1;
		else if (strcmp(argv[1], "-t") == 0 && argc > 2) {
			limit = atol(argv[2]) * 60;
			argc--;
			argv++;
		} else
			break;
		argc--;
		argv++;
	}
	if (argc > 1) {
		fprintf(stderr, "usage: drywell [-dlqv] [-t seconds]\n");
		return (1);
	}
	if ((fd = open("/usr/fgx/lib/shows/drywell.dat", O_RDONLY)) < 0) {
		perror("/usr/fgx/lib/shows/drywell.dat");
		return (1);
	}
	if ((song = (long)malloc(65536L)) == 0) {
		fprintf(stderr, "drywell: not enough memory\n");
		return (1);
	}
	if (!quiet)
		snd_bank = (int)(song >> 16);
	if (card_open(name) < 0)
		return (1);
	if (!(card_get(0x12) & 0x08)) {
		card_close();
		fprintf(stderr, "drywell: the card's firmware is too old for this\n");
		return (1);
	}
	memset((char *)card_buf, 0, 512);
	card_palette(1);
	for (n = 0; n < 2; n++) {		/* black, whichever format it loads in */
		card_mode(n ? CARD_1280 : CARD_640);
		card_fill(0, 0, n ? 1280 : 640, n ? 720 : 360, 0);
		card_wait();
	}
	card_textover();
	memset((char *)card_buf, 0, 2048);
	card_regs(CR_TABLE, 2048);
	if (snd_bank)
		tune_halt();
	blank();
	polls = 0;
	for (n = 0; n < 8; n++)
		blank();
	whole = polls / 8;
	k = load();
	close(fd);
	if (k < 0) {
		card_close();
		fprintf(stderr, "drywell: drywell.dat is not what this program was made with\n");
		return (1);
	}
	card_mode(CARD_1280);			/* the text, clear, whatever is shown */
	card_textover();
	card_wait();
	stand(0, town.i, town.j);
	stand(1, town.ti, town.tj);
	who[1].dir = 3;
	for (n = 0; n < NBEETLE; n++) {
		stand(n + 2, town.beetle[n * 2], town.beetle[n * 2 + 1]);
		who[n + 2].dir = n * 3;
	}
	follow();
	tune_play(1, town.ticks);
	start = last = ticks();
	show(0);
	say("Drywell. Forty souls before the war, and four since.");
	say(demo ? "" : "Arrows and y u b n walk, t talks, l looks, f fires, m changes the format, q quits.");
	w = way;
	pause = 60;
	frames_ = polls = 0;
	for (;;) {
		now = ticks();
		dt = (int)(now - last);
		last = now;
		now %= ROUND;			/* an int has room for nine minutes */
		if (dt > 12)			/* the format changed, or somebody stopped it */
			dt = 1;
		if (flash && (flash -= dt) < 0)
			flash = 0;
		k = card_key();
		if (k == 'q')
			break;
		if (card_lost()) {
			card_mode(CARD_1280);
			card_textover();
			show((int)now);
			last = ticks();
			continue;
		}
		if (k == 033 && !demo) {		/* an arrow, or it is over */
			if (card_key() != '[')
				break;
			k = card_key();
			k = k == 'A' ? 'k' : k == 'B' ? 'j' : k == 'C' ? 'l' - 'a' + 1 : k == 'D' ? 'h' : 0;
		}
		over = walk(0, dt);
		if (demo && who[0].len == 0 && (pause -= over) <= 0) {
			k = 0;
			pause = 0;
			if (*w == 0)
				w = way;
			n = *w++;
			if (n >= '0' && n <= '7') {
				if (!step(0, n - '0'))
					w--;
				else
					walk(0, over);
			} else {
				k = n == 'T' ? 't' : n == 'S' ? 'f' : n == 'L' ? 'l' : n;
				pause = n == 'T' ? 170 : n == 'm' ? 50 : n == 'S' ? 70 : 60;
			}
		}
		n = -1;
		switch (k) {
		case 'h': n = 3; break;
		case 'j': n = 1; break;
		case 'k': n = 5; break;
		case 'l' - 'a' + 1: n = 7; break;
		case 'y': n = 4; break;
		case 'u': n = 6; break;
		case 'b': n = 2; break;
		case 'n': n = 0; break;
		case 't':
			if (apart(&who[0], &who[1]) < 4)
				talk();
			else
				say("Nobody answers.");
			break;
		case 'l': look_about(); break;
		case 'f': shoot(); break;
		case 'm':
			lo = !lo;
			show((int)now);
			say(lo ? "640 by 360: a quarter of the dots, and dust that blows over all of it." :
			    "1280 by 720: four times the dots, and no layers over them.");
			last = ticks();
			continue;
		}
		if (n >= 0 && who[0].len == 0)
			step(0, n);
		for (n = 2; n < NWHO; n++) {		/* the beetles go about */
			if (who[n].dead)
				continue;
			if (who[n].len)
				walk(n, dt);
			else if ((rand() & 31) == 0)
				step(n, rand() >> 4 & 7);
		}
		follow();
		look();
		if (ntodo)
			some();
		if (ntodo > 2)
			some();
		sprites((int)now);
		place();
		if (lo)
			dust((int)now);
		card_reg(CR_SPRITES, 0);
		blank();
		frames_++;
		if (limit && ticks() - start >= limit)
			break;
	}
	start = ticks() - start;
	tune_play(0, 0);
	black();
	card_close();
	if (tell)
		printf("drywell: %ld pictures in %ld ticks, %ld%% of the time to spare\n",
		    frames_, start, whole && frames_ > 100 ? polls / (whole * frames_ / 100) : 0L);
	return (0);
}
