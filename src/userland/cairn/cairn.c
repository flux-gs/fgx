/* cairn -- cairn(1): three people, a riddle, a ring of stones and the cave behind
 * it, seen as the Infinity Engine's games are, on the A2FPGA card's 1280x720 dots.
 *
 * FGX-Provenance: none.  Original FGX code.  The areas are those of GemRB's demo
 * (vendor/gemrb-demo), and tools/mkcairn.py makes of them what is read here.
 *
 * All of both areas is on the card, in blocks of 64x48: on page 1 above the panel, and
 * in the parts of the card's memory that nothing else uses, which the movable page
 * reaches.  Page 0 has the 20 by 15 that are seen or nearly, and the card shows it from
 * any place on, round its edges.  To scroll is to copy a row of blocks, which the
 * blitter does, and to go from one area to the other is to copy 300.  The cave's come
 * in while the ring of stones is played.
 *
 * People are sprites, and so is what is seen of a stone when somebody is behind it.
 * All places are dots of the area; a person's own is his feet, in 1/16 dot.
 *
 * The file, /usr/fgx/lib/shows/cairn.dat, is chunks of a type byte, a
 * zero, an address (4 bytes), a length (4 bytes) and that many bytes.
 *
 *	16, 17	the Ensoniq's memory and the music (../cardplay/tune.c)
 *	22	an area's palette; the address says of which, 0 or 1, as with those to 53
 *	47	numbers (struct area)
 *	50	for each 16x12 dots, 0 if nobody can be there, or which of the points
 *		on the way sees it, from 1
 *	51, 52	those points; and from each to each, by which one to go
 *	53	which block is where, or -1 for black
 *	54	the pictures (struct pic)
 *	55	4K of the sprites' tiles, runs of zeros by their length
 *	56	the pointer's two shapes
 *	57	what an area's stones hide: how far down the stone is, the place, the picture
 *	60	the last: the blocks, the panel's 60, the first area's and the second's.  Each
 *		is 4 palettes of 16 colors, for 32x24 dots, and two dots to a byte
 */
#include <sys/types.h>
#include <sys/ioctl.h>
#include <machine/vuid_event.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <fcntl.h>
#include <unistd.h>
#include <fgx.h>
#include "../card/card.h"
#include "../cardplay/tune.h"

#define CR_PLACE	0x0178		/* the page's, and $017E */
#define VIEW_W		1280
#define VIEW_H		592		/* the panel is below */
#define EDGE		32		/* dark at each side: a block comes in there */
#define BW		64
#define BH		48
#define COLS		20		/* blocks on page 0 */
#define ROWS		15
#define NBAND	88
#define PACKED	1600			/* a block in the file */
#define NPOINT	48
#define NPIC	640
#define NFRONT	64
#define HUE(h, s)	((h) << 4 | (s))

struct area {
	int w, h, camx, camy, gw, gh, npoint, nfront, across, down;
	int end, ticks;			/* the block after its last */
	int kind[4], riddler, rabbit, mark;	/* the first picture of each */
} area;
struct pic {
	unsigned tile;
	unsigned char size, x, y, w;	/* its corner from the feet, signed */
} pics[NPIC];
struct front {
	int deep, x, y, pic;
} *fronts;
unsigned char *grid, *next_;
int *points, *where;
unsigned char band[8000];
static unsigned char colors[512];

/* What there is of each area lies in a bank of its own: the parts by their chunk's
 * kind, and the second area after the first. */
#define AREA1	16384
static struct part {
	int kind, at;
} parts[] = {
	{ 22, 0 }, { 47, 512 }, { 51, 576 }, { 52, 768 }, { 57, 3072 }, { 53, 3584 }, { 50, 7040 }, { 0, 0 }
};
static long home;
static int here;			/* the area: 0 the ring of stones, 1 the cave */
#define AREA(n)	((struct area *)(home + ((n) ? AREA1 : 0) + 512))
static int loaded;			/* blocks that are on the card */

/* What a figure does, and its pictures: so many of each for five directions, and
 * then four of its fall. */
#define STAND	0
#define WALK	1
#define STRIKE	2
#define FALL	3
#define RISE	4
#define LIE	5

/* The marks after area.mark. */
#define M_SHADOW 0
#define M_GREEN	1
#define M_RED	2
#define M_TALK	3
#define M_GOAL	4
#define M_SMALL	6			/* a rabbit's shadow */
#define M_ARROW	7
#define M_DART	11
#define M_FIRE	14
#define M_HIT	20
#define M_DUST	22
#define M_HARM	22			/* and the number */
#define M_HEAL	46

#define NPARTY	3
#define LIGHT_X	2200			/* the light in the pool */
#define LIGHT_Y	955
#define RIDDLER	3
#define HUSKS	4
#define NHUSK	6
#define RABBITS	10
#define NWHO	12

struct who {
	char *name;
	int kind;			/* 0 to 3 of area.kind; 4 the riddler, 5 a rabbit,
					 * 6 the light in the cave, which is painted */
	int hp, most, ac, hit, dice, sides, plus, reach, pace;
	unsigned x, y;			/* 1/16 dot; 4,095 dots are not an int */
	int dir;			/* 0 down, and round by the left */
	int act, t;
	int gx, gy, tx, ty, going;	/* the goal, and this leg's end, in dots */
	int vx, vy, left;		/* a tick's way, and ticks to that end */
	int foe, wait, struck;
	int cast;
} who[NWHO];

#define NSHOT	8
struct shot {
	int kind, vx, vy, left, foe, harm;
	unsigned x, y;
} shots[NSHOT];
#define NNOTE	8
struct note {				/* a number that goes up, or a light */
	int pic, x, y, t;
} notes[NNOTE];

static char *me = "cairn";
static int fd = -1, mouse = -1;
int camx, camy, held_x, held_y, follow, picked, paused, aiming, fires, over, stage;
int mx = 640, my = 300, button, bx, by, bdown;
static int node = -1, demo;
long polls;

static int
rnd(n)
int n;
{
	return ((rand() >> 3) % n);
}

/* ---- the card ---- */

int d_end, d_n, d_x, d_seg, d_lo, d_last;
long d_at;

/* d_end bytes of band to card_buf: 0 to 127, one more than that as they are; from 128
 * on, 127 less zeros. */
static void
unrun()
{
	__asm("LDX #0", "LDY #0", "SEP #$20", "MX %10",
	    "@ur", "LDA band,X", "INX", "CMP #$80", "BCS @uz", "STA d_n",
	    "@ul", "LDA band,X", "STA card_buf,Y", "INX", "INY", "DEC d_n", "BPL @ul", "BRA @un",
	    "@uz", "SBC #127", "STA d_n", "LDA #0",
	    "@u0", "STA card_buf,Y", "INY", "DEC d_n", "BNE @u0",
	    "@un", "CPX d_end", "BCC @ur", "REP #$20", "MX %00");
}

/* Where the bands of blocks are: the first 15 on page 1, of which the panel has three, and
 * the others on the movable page, which goes in steps of 32K: 5 of them are 128 rows. */
static struct {
	int unit, y;			/* the page's place, or 0; and the row on it */
} bands[NBAND];

static void
stretches()
{
	static int room[5][2] = { { 0, 15 }, { 116, 23 }, { 176, 29 }, { 235, 11 }, { 13, 10 } };
	int k, n, b;

	for (b = k = 0; k < 5; k++)
		for (n = 0; n < room[k][1] * BH; n += BH, b++) {
			bands[b].unit = k ? room[k][0] + (n >> 7) * 5 : 0;
			bands[b].y = k ? CB_MOVABLE | n & 127 : (n + 576) % 720;
		}
}

/* Of block n, packed at p of band, some rows to their place. */
static void
unpack(n, p, row, rows)
int n, p, row, rows;
{
	int b;

	b = n / COLS;
	d_at = (long)((bands[b].y & ~CB_MOVABLE) + row) * 1280 + n % COLS * BW;
	card_wait();
	if (bands[b].unit) {
		card_reg(CR_PLACES + 1, bands[b].unit);
		card_target(CT_MOVABLE);
	} else
		card_mode(CARD_1280 | CARD_DRAW1);
	d_x = p + 64 + row * 32;
	for (rows += row; row < rows; row++, d_at += 1280) {
		d_seg = row < 24 ? p : p + 32;
		d_last = d_seg + 32;
		__asm("SEP #$20", "LDA d_at", "STAL $E0C0B3", "LDA d_at+1", "STAL $E0C0B4", "LDA d_at+2", "STAL $E0C0B6",
		    "REP #$20", "LDX d_x",
		    "@us", "TXA", "CLC", "ADC #16", "STA d_end", "LDA d_seg", "SEP #$20", "MX %10", "STA d_lo",
		    "@up", "LDA band,X", "AND #$0F", "ORA d_lo", "TAY", "LDA band,Y", "STAL $E0C0B2",
		    "LDA band,X", "LSR", "LSR", "LSR", "LSR", "ORA d_lo", "TAY", "LDA band,Y", "STAL $E0C0B2",
		    "INX", "CPX d_end", "BCC @up", "REP #$20", "MX %00",
		    "LDA d_seg", "CLC", "ADC #16", "STA d_seg", "CMP d_last", "BCC @us", "STX d_x");
	}
	card_wait();
	if (bands[b].unit)
		card_target(CT_PAGE);
	else
		card_mode(CARD_1280);
}

/* The area's block (c, r) onto page 0. */
static void
fetch(c, r)
int c, r;
{
	static int from;
	int n, x, y, b;

	x = c % COLS * BW;
	y = r % ROWS * BH;
	if ((n = where[r * area.across + c]) < 0) {
		card_blit(CB_FILL, x, y, BW, BH, 0, 0, 0);
		return;
	}
	b = n / COLS;
	if (bands[b].unit && bands[b].unit != from)
		card_reg(CR_PLACES, from = bands[b].unit);
	card_blit(bands[b].unit ? CB_COPY : CB_COPY | CB_FROM1, x, y, BW, BH, n % COLS * BW, bands[b].y, 0);
}

/* What comes into view is fetched; all of it if nothing was held yet. */
static void
look()
{
	int x, y, k;

	x = (camx + BW / 2) / BW;
	if (x > area.across - COLS)
		x = area.across - COLS;
	y = camy / BH;
	if (y > area.down - ROWS)
		y = area.down - ROWS;
	if (held_x < 0) {
		held_y = y - ROWS;
		held_x = x;
	}
	for (; held_x < x; held_x++)
		for (k = 0; k < ROWS; k++)
			fetch(held_x + COLS, held_y + k);
	for (; held_x > x; held_x--)
		for (k = 0; k < ROWS; k++)
			fetch(held_x - 1, held_y + k);
	for (; held_y < y; held_y++)
		for (k = 0; k < COLS; k++)
			fetch(held_x + k, held_y + ROWS);
	for (; held_y > y; held_y--)
		for (k = 0; k < COLS; k++)
			fetch(held_x + k, held_y - 1);
}

static void
place()
{
	int *p = (int *)card_buf;

	p[0] = (camx + 1280) % 1280;
	p[1] = camy % 720;
	p[2] = VIEW_H;
	card_buf[6] = 0x47;
	card_regs(CR_PLACE, 7);
}

static void
black()
{
	memset((char *)card_buf, 0, 512);
	card_palette(1);
	card_vblank();
}

/* ---- the sprites ---- */

unsigned char table[2048];
int nsprite, lastsprite;

/* A picture with its feet at (x, y) of the view, or turned about them. */
static void
sprite(n, x, y, turned, mode)
int n, x, y, turned, mode;
{
	struct pic *p = &pics[n];
	unsigned char *q;
	int ox = (p->x ^ 0x80) - 0x80;

	if (nsprite == 256)
		return;
	q = &table[nsprite++ << 3];
	((int *)q)[0] = turned ? x - ox - p->w : x + ox;
	((int *)q)[1] = y + (p->y ^ 0x80) - 0x80;
	q[4] = p->tile;
	q[5] = p->tile >> 8 & 7 | (turned ? 0xC0 : 0x80);
	q[6] = p->size | (p->tile & 0x800 ? 0x10 : 0);
	q[7] = mode;
}

static int walks[4] = { 8, 8, 8, 6 };

static void
figure(p, x, y)
struct who *p;
int x, y;
{
	int d, n, k;

	if (p->kind == 6)
		return;
	d = p->dir > 4 ? 8 - p->dir : p->dir;
	if (p->kind == 5) {
		sprite(area.rabbit + d * 6 + (p->act == WALK ? p->t / 5 % 6 : 0), x, y, p->dir > 4, 0);
		return;
	}
	if (p->kind == 4) {
		sprite(area.riddler + d * 4 + (p->t >> 4 & 3), x, y, p->dir > 4, 0);
		return;
	}
	n = walks[p->kind] + 6;
	k = area.kind[p->kind];
	switch (p->act) {
	case FALL:	k += 5 * n + (p->t >> 3 > 3 ? 3 : p->t >> 3); break;
	case RISE:	k += 5 * n + (p->t < 0 ? 3 : p->t >> 4 > 3 ? 0 : 3 - (p->t >> 4)); break;
	case LIE:	k += 5 * n + 3; break;
	case WALK:	k += d * n + 1 + p->t / 5 % walks[p->kind]; break;
	case STRIKE:	k += d * n + 1 + walks[p->kind] + (p->t / 7 > 4 ? 4 : p->t / 7); break;
	default:	k += d * n;
	}
	sprite(k, x, y, p->dir > 4, 0);
}

static void
sprites()
{
	static int order[NWHO];
	int n, i, k, x, y, f, last;
	struct who *p;
	struct front *w;
	struct shot *s;
	struct note *e;

	nsprite = 0;
	for (e = notes; e < &notes[NNOTE]; e++)
		if (e->pic)
			sprite(e->pic < 0 ? area.mark + M_FIRE + e->t / 6 : e->pic, e->x - camx,
			    e->y - camy - (e->pic < 0 ? 0 : e->t >> 1), 0, 0);
	for (s = shots; s < &shots[NSHOT]; s++)
		if (s->kind) {
			x = abs(s->vx);
			y = abs(s->vy);
			k = s->kind == 2 ? M_DART + (s->left & 7) / 3 :
			    M_ARROW + (y > 2 * x ? 3 : y > x ? 2 : 3 * y > x ? 1 : 0);
			sprite(area.mark + k, (s->x >> 4) - camx, (s->y >> 4) - camy,
			    s->kind == 1 && (s->vx > 0) != (s->vy > 0), 0);
		}
	/* Everyone who is seen, the nearest first. */
	for (n = i = 0; i < NWHO; i++) {
		p = &who[i];
		if (p->kind < 0)
			continue;
		x = (p->x >> 4) - camx;
		y = (p->y >> 4) - camy;
		if (x < -10 || x > VIEW_W + 10 || y < -10 || y > VIEW_H + 70)
			continue;
		for (k = n++; k > 0 && who[order[k - 1]].y < p->y; k--)
			order[k] = order[k - 1];
		order[k] = i;
	}
	/* The stones that somebody is behind, each before the first who is. */
	last = -1;
	w = fronts;
	for (i = 0; i <= n; i++) {
		y = i < n ? who[order[i]].y >> 4 : -1;
		for (; w < &fronts[area.nfront] && w->deep > y; w++) {
			if (w->deep != last) {
				last = w->deep;
				f = 0;
				for (k = i; k < n; k++) {
					p = &who[order[k]];
					if (abs((p->x >> 4) - w->x - 40) < 110 && (int)(p->y >> 4) > w->y - 10)
						f = 1;
				}
			}
			if (f)
				sprite(w->pic, w->x - camx, w->y - camy, 0, 0);
		}
		if (i < n) {
			p = &who[order[i]];
			figure(p, (p->x >> 4) - camx, y - camy);
		}
	}
	/* What is on the ground under them. */
	for (i = 0; i < n; i++) {
		k = order[i];
		p = &who[k];
		x = (p->x >> 4) - camx;
		y = (p->y >> 4) - camy;
		if (p->act == LIE || p->act == FALL || p->kind == 6)
			continue;
		if (k < NPARTY && picked >> k & 1)
			sprite(area.mark + M_GREEN, x, y, 0, 0);
		else if (p->kind == 3)
			sprite(area.mark + M_RED, x, y, 0, 0);
		else if (p->kind == 4)
			sprite(area.mark + M_TALK, x, y, 0, 0);
		if (k < NPARTY && picked >> k & 1 && p->going)
			sprite(area.mark + M_GOAL + ((int)ticks() >> 3 & 1), p->gx - camx, p->gy - camy, 0, 0);
		sprite(area.mark + (p->kind == 5 ? M_SMALL : M_SHADOW), p->kind == 5 ? x : x - 3, y, 0, 1);
	}
	if (bdown && (abs(mx - bx) > 12 || abs(my - by) > 12))		/* a box about some */
		for (k = 0; k < 4; k++)
			sprite(area.mark + M_GOAL + 1, k & 1 ? mx : bx, k & 2 ? my : by, 0, 0);
	k = nsprite > lastsprite ? nsprite : lastsprite;
	for (i = nsprite; i < k; i++)
		table[(i << 3) + 5] = 0;
	lastsprite = nsprite;
	while (card_rd(14) & 0x04)		/* the last ones are being taken */
		;
	memcpy((char *)card_buf, (char *)table, k << 3);
	card_regs(CR_TABLE, k << 3);
	card_reg(CR_SPRITES, 0);
}

/* ---- the panel ---- */

#define LINES	6
#define WIDE	89
static char said[LINES][WIDE + 1];
static unsigned char ink_[LINES];

static void
line_(n, color, s)
int n, color;
char *s;
{
	static char b[WIDE + 1];
	int k;

	strncpy(b, s, WIDE);
	for (k = strlen(b); k < WIDE; k++)
		b[k] = ' ';
	card_text(41, 38 + n, color, 0, CF_CLEAR, b);
}

static void
log_()
{
	int n;

	for (n = 0; n < LINES; n++)
		line_(n, ink_[n], said[n]);
}

static void
say(color, s)
int color;
char *s;
{
	int n;

	for (n = 0; n < LINES - 1; n++) {
		strcpy(said[n], said[n + 1]);
		ink_[n] = ink_[n + 1];
	}
	strncpy(said[n], s, WIDE);
	ink_[n] = color;
	if (node < 0)
		log_();
}

#define PLAIN	HUE(13, 11)
#define TOLD	HUE(14, 11)
#define HARM	HUE(9, 12)
#define GOOD	HUE(11, 13)
#define DIM	HUE(13, 7)

static void
status()
{
	static int bars[NPARTY];
	int k, n, c;
	char s[32];

	for (k = 0; k < NPARTY; k++) {
		n = who[k].hp <= 0 ? 0 : (int)((long)who[k].hp * 80 / who[k].most);
		card_blit(CB_FILL | CB_TO1, 20 + 96 * k, 706, 80, 6, 0, 0, HUE(1, 1));
		if (n)
			card_blit(CB_FILL | CB_TO1, 20 + 96 * k, 706, n, 6, 0, 0,
			    n > 40 ? HUE(11, 10) : n > 20 ? HUE(12, 9) : HUE(9, 9));
		c = picked >> k & 1 ? HUE(11, 13) : HUE(2, 3);
		card_blit(CB_FILL | CB_TO1, 17 + 96 * k, 601, 86, 2, 0, 0, c);
		card_blit(CB_FILL | CB_TO1, 17 + 96 * k, 701, 86, 2, 0, 0, c);
		card_blit(CB_FILL | CB_TO1, 17 + 96 * k, 601, 2, 102, 0, 0, c);
		card_blit(CB_FILL | CB_TO1, 101 + 96 * k, 601, 2, 102, 0, 0, c);
		sprintf(s, "%-7s %2d/%2d", who[k].name, who[k].hp < 0 ? 0 : who[k].hp, who[k].most);
		card_text(134, 38 + k, picked >> k & 1 ? GOOD : PLAIN, 0, CF_CLEAR, s);
	}
	sprintf(s, "c  Sunfire  %d", fires);
	card_text(134, 42, aiming ? HUE(12, 14) : fires ? PLAIN : DIM, 0, CF_CLEAR, s);
	card_text(134, 43, paused ? HUE(12, 14) : DIM, 0, CF_CLEAR, paused ? "PAUSED        " : "space  pause  ");
}

/* ---- where one can go ---- */

/* Along the line from one place of the grid to another: is there ground all the way?
 * tools/mkcairn.py's sees(), which the points are chosen by. */
static int
sees(x0, y0, x1, y1)
int x0, y0, x1, y1;
{
	int dx, dy, sx, sy, e, f, down;
	unsigned char *g;

	dx = abs(x1 - x0);
	dy = abs(y1 - y0);
	sx = x1 > x0 ? 1 : -1;
	sy = y1 > y0 ? 1 : -1;
	down = sy * area.gw;
	g = &grid[y0 * area.gw + x0];
	for (e = dx - dy;;) {
		if (*g == 0)
			return (0);
		if (x0 == x1 && y0 == y1)
			return (1);
		f = 2 * e;
		if (f > -dy && f < dx && (g[sx] == 0 || g[down] == 0))
			return (0);
		if (f > -dy) {
			e -= dy;
			x0 += sx;
			g += sx;
		}
		if (f < dx) {
			e += dx;
			y0 += sy;
			g += down;
		}
	}
}

static int
ground(x, y)
int x, y;
{
	if (x < 0 || y < 0 || x >= area.w || y >= area.h)
		return (0);
	return (grid[y / 12 * area.gw + (x >> 4)]);
}

/* How far, about, as the ground lies: down the picture is a third longer. */
static int
far(dx, dy)
int dx, dy;
{
	dx = abs(dx);
	dy = abs(dy);
	dy += dy / 3;
	return (dx > dy ? dx + dy * 3 / 8 : dy + dx * 3 / 8);
}

static int
heading(dx, dy)
int dx, dy;
{
	int ax = abs(dx), ay = abs(dy) * 4 / 3;

	if (ax > 2 * ay)
		return (dx < 0 ? 2 : 6);
	if (ay > 2 * ax)
		return (dy > 0 ? 0 : 4);
	return (dy > 0 ? (dx < 0 ? 1 : 7) : (dx < 0 ? 3 : 5));
}

/* The next stretch of the way: to the goal if it is seen from here, or else to the
 * farthest point on the way to it that is. */
static void
leg(p)
struct who *p;
{
	int x = p->x >> 4, y = p->y >> 4, a, b, n, d;

	p->tx = p->gx;
	p->ty = p->gy;
	if (!sees(x >> 4, y / 12, p->gx >> 4, p->gy / 12)) {
		a = grid[y / 12 * area.gw + (x >> 4)] - 1;
		b = grid[p->gy / 12 * area.gw + (p->gx >> 4)] - 1;
		if (a < 0)
			a = b;
		while (a != b) {
			n = next_[a * area.npoint + b];
			if (!sees(x >> 4, y / 12, points[n * 2] >> 4, points[n * 2 + 1] / 12))
				break;
			a = n;
		}
		p->tx = points[a * 2];
		p->ty = points[a * 2 + 1];
	}
	d = far(p->tx - x, p->ty - y);
	if (d == 0)
		d = 1;
	p->left = (int)(((long)d << 4) / p->pace) + 1;
	p->vx = (int)(((long)(p->tx - x) << 4) / p->left);
	p->vy = (int)(((long)(p->ty - y) << 4) / p->left);
	p->dir = heading(p->tx - x, p->ty - y);
}

static void
stop(p)
struct who *p;
{
	p->going = 0;
	if (p->act == WALK)
		p->act = STAND;
}

/* On the way to (x, y), or as near as there is ground. */
static void
walk(p, x, y)
struct who *p;
int x, y;
{
	int r, k;
	static int ox[8] = { 0, 1, 1, 1, 0, -1, -1, -1 }, oy[8] = { 1, 1, 0, -1, -1, -1, 0, 1 };

	if (p->act > STRIKE)
		return;
	if (!ground(x, y)) {
		for (r = 16; r < 400; r += 16)
			for (k = 0; k < 8; k++)
				if (ground(x + ox[k] * r, y + oy[k] * r))
					goto found;
		return;
found:
		x += ox[k] * r;
		y += oy[k] * r;
	}
	p->gx = x;
	p->gy = y;
	p->going = 1;
	if (p->act != STRIKE) {
		p->act = WALK;
		leg(p);
	}
}

/* ---- what happens ---- */

static void
note(pic, x, y)
int pic, x, y;
{
	int k;

	for (k = 0; k < NNOTE - 1 && notes[k].pic; k++)
		;
	notes[k].pic = pic;
	notes[k].x = x;
	notes[k].y = y;
	notes[k].t = 0;
}

static void
harm(p, n)
struct who *p;
int n;
{
	char s[90];

	p->hp -= n;
	note(area.mark + M_HARM + (n > 24 ? 24 : n), p->x >> 4, (p->y >> 4) - 62);
	if (p->hp <= 0) {
		p->hp = 0;
		p->act = FALL;
		p->t = 0;
		p->going = 0;
		p->foe = -1;
		tune_hit(22, 0, 0x80, 0x36, p->kind == 3 ? 420 : 640, 190);
		sprintf(s, p->kind == 3 ? "%s comes apart." : "%s falls.", p->name);
		say(p->kind == 3 ? GOOD : HARM, s);
	}
	if (p < &who[NPARTY])
		status();
}

/* n dice, and what goes with them. */
static int
roll(p)
struct who *p;
{
	int k, n = p->plus;

	for (k = 0; k < p->dice; k++)
		n += 1 + rnd(p->sides);
	return (n);
}

static void
shoot(kind, p, q, n)
int kind, n;
struct who *p, *q;
{
	struct shot *s;

	for (s = shots; s < &shots[NSHOT - 1] && s->kind; s++)
		;
	s->kind = kind;
	s->x = p->x;
	s->y = p->y - (38 << 4);
	s->foe = q - who;
	s->harm = n;
	s->left = far((q->x >> 4) - (p->x >> 4), (q->y >> 4) - (p->y >> 4)) / (kind == 1 ? 11 : 7) + 1;
	s->vx = (int)(q->x - s->x) / s->left;
	s->vy = (int)(q->y - (30 << 4) - s->y) / s->left;
}

/* The blow falls, the arrow goes. */
static void
blow(p)
struct who *p;
{
	struct who *q;
	int d, k, n, dx, dy;
	char s[90];

	if (p->cast) {				/* the fire: on whoever is near, friend or foe */
		p->cast = 0;
		for (k = 0; k < 5; k++)
			note(-1, p->tx + (k % 3 - 1) * 46, p->ty + (k / 2 - 1) * 30 + (k & 1) * 12);
		tune_hit(23, 1, 0x80, 0x36, 300, 255);
		tune_hit(22, 0, 0x80, 0x36, 210, 255);
		say(HUE(12, 13), "Osmund: Sunfire!");
		for (k = 0; k < NWHO; k++) {
			q = &who[k];
			dx = (q->x >> 4) - p->tx;
			dy = (q->y >> 4) - p->ty;
			if (q->kind >= 0 && q->kind < 4 && q->act < FALL && far(dx, dy) < 95)
				harm(q, 3 + rnd(6) + rnd(6) + rnd(6));
		}
		return;
	}
	if (p->foe < 0 || (q = &who[p->foe])->act > STRIKE)
		return;
	if (p->kind == 2) {			/* the dart does not miss */
		n = roll(p);
		sprintf(s, "%s: a dart of light, for %d.", p->name, n);
		say(PLAIN, s);
		shoot(2, p, q, n);
		tune_hit(24, 1, 0x50, 0x24, 500, 120);
		return;
	}
	d = 1 + rnd(20);
	n = d == 20 || (d > 1 && d + p->hit >= q->ac) ? roll(p) : 0;
	if (d == 20)
		n *= 2;
	sprintf(s, "%s: %d + %d = %d, %s", p->name, d, p->hit, d + p->hit,
	    d == 20 ? "a critical hit" : n ? "a hit" : "a miss");
	if (n)
		sprintf(s + strlen(s), " for %d.", n);
	else
		strcat(s, ".");
	say(p->kind == 3 && n ? HARM : PLAIN, s);
	if (p->kind == 1) {
		shoot(1, p, q, n);
		tune_hit(24, 0, 0x40, 0x1B, 260, 150);
		return;
	}
	tune_hit(p->kind == 3 ? 21 : 20, p->kind == 3, n ? 0x60 : 0x70, 0x24, p->kind == 3 ? 300 : 512, n ? 170 : 90);
	if (n) {
		note(area.mark + M_HIT + (n & 1), q->x >> 4, (q->y >> 4) - 34);
		harm(q, n);
	}
}

static int
nearest(p, from, to, within)
struct who *p;
int from, to, within;
{
	int k, d, best = -1;

	for (k = from; k < to; k++)
		if (who[k].kind >= 0 && who[k].act < FALL) {
			d = far((who[k].x >> 4) - (p->x >> 4), (who[k].y >> 4) - (p->y >> 4));
			if (d < within) {
				within = d;
				best = k;
			}
		}
	return (best);
}

/* One of them, on by dt ticks. */
static void
live(p, dt)
struct who *p;
int dt;
{
	int k, x, y;
	struct who *q;

	p->t += dt;
	if (p->wait > 0)
		p->wait -= dt;
	switch (p->act) {
	case FALL:
		if (p->t > 32)
			p->act = LIE;
		return;
	case RISE:
		if (p->t > 64)
			p->act = STAND;
		return;
	case LIE:
		return;
	case STRIKE:
		if (!p->struck && p->t >= 18) {
			p->struck = 1;
			blow(p);
		}
		if (p->t < 36)
			return;
		p->act = STAND;
		if (p->going)
			walk(p, p->gx, p->gy);
		break;
	}
	if (p->kind == 5) {			/* a rabbit goes about, and from people */
		if (!p->going && rnd(90) == 0)
			walk(p, (p->x >> 4) + rnd(200) - 100, (p->y >> 4) + rnd(140) - 70);
	} else if (p->kind < 4) {
		if (p->foe >= 0 && who[p->foe].act >= FALL && who[p->foe].act != RISE)
			p->foe = -1;
		if (p->foe < 0 && !p->going && !p->cast)
			p->foe = p->kind == 3 ? nearest(p, 0, NPARTY, 2000) : nearest(p, HUSKS, HUSKS + NHUSK, 420);
		if (p->foe >= 0 && node < 0) {
			q = &who[p->foe];
			x = (q->x >> 4) - (p->x >> 4);
			y = (q->y >> 4) - (p->y >> 4);
			if (far(x, y) <= p->reach && (p->reach < 100 ||
			    sees(p->x >> 8, (p->y >> 4) / 12, q->x >> 8, (q->y >> 4) / 12))) {
				stop(p);
				p->dir = heading(x, y);
				if (p->wait <= 0) {
					p->act = STRIKE;
					p->t = p->struck = 0;
					p->wait = 105 + rnd(40);
				}
				return;
			}
			if (!p->going || far(p->gx - (q->x >> 4), p->gy - (q->y >> 4)) > 60) {
				k = p - who;	/* each from a side of his own */
				walk(p, (q->x >> 4) + (k % 3 - 1) * 30, (q->y >> 4) + (k & 1 ? 14 : -10));
			}
		}
	}
	if (!p->going)
		return;
	if (dt >= p->left) {
		p->x = p->tx << 4;
		p->y = p->ty << 4;
		if (p->tx == p->gx && p->ty == p->gy)
			stop(p);
		else
			leg(p);
		return;
	}
	p->left -= dt;
	p->x += p->vx * dt;
	p->y += p->vy * dt;
}

/* ---- the riddler ---- */

static struct node {
	char *say[3];
	struct {
		char *line;
		int go;
	} r[3];
} nodes[] = {
	{ { "The Riddler: Three of you. The stones said three. They have been wrong before.",
	    "One question, and then you may go in, or you may not.", "" },
	  { { "Ask it.", 1 }, { "What is in the cave?", 2 }, { "We were just leaving.", -1 } } },
	{ { "The Riddler: I was the mountain's, and now I am the ring's.",
	    "When I am the wind's, nobody will be able to count me. What am I?", "" },
	  { { "Time.", 3 }, { "A stone.", 4 }, { "You are a man in blue trousers.", 3 } } },
	{ { "The Riddler: What was in there before the mountain. It has had time to think.",
	    "Will you hear the question?", "" },
	  { { "We will.", 1 }, { "No.", -1 }, { NULL, 0 } } },
	{ { "The Riddler: No. But they heard you, and they are getting up.",
	    "All six of them.", "" },
	  { { "Swords!", -2 }, { NULL, 0 }, { NULL, 0 } } },
	{ { "The Riddler: A stone. And sand, one day. Two of them like you for it, and will",
	    "stay where they are. The other four would sooner see for themselves.", "" },
	  { { "Swords!", -3 }, { NULL, 0 }, { NULL, 0 } } },
	{ { "The Riddler: So. They are stones again, and you are three still, or nearly.",
	    "Hold still. This does not hurt me at all.", "" },
	  { { "Thank you. And the cave?", 6 }, { "Who are you?", 6 }, { NULL, 0 } } },
	{ { "The Riddler: That is another riddle, and it is not mine.",
	    "It is open. Up behind me, and mind the step.", "" },
	  { { "Farewell.", -4 }, { NULL, 0 }, { NULL, 0 } } },
	{ { "Nothing speaks. But all three of you know now what was said, and it was:",
	    "THREE. THE RING SAID THREE.", "" },
	  { { "What are you?", 8 }, { "Who were those four?", 9 }, { "We were just leaving.", -1 } } },
	{ { "WHAT WAS HERE. THEN THE MOUNTAIN CAME, AND ASKED IF THE PLACE WAS TAKEN.",
	    "NOBODY HAD EVER ASKED. SO IT WAS LET IN.", "" },
	  { { "And who were those four?", 9 }, { "We will tell nobody.", 10 }, { NULL, 0 } } },
	{ { "THEY CAME TO COUNT THE LIGHTS, AND WERE NOT SURE, AND COUNTED AGAIN.",
	    "THAT WAS SOME TIME AGO.", "" },
	  { { "How many are there?", 10 }, { "What are you?", 8 }, { NULL, 0 } } },
	{ { "TELL WHOEVER ASKS THAT IT IS ALL STILL HERE.",
	    "AND SHUT THE MOUNTAIN BEHIND YOU.", "" },
	  { { "Farewell.", -4 }, { NULL, 0 }, { NULL, 0 } } }
};

static void
speak(n)
int n;
{
	int k, row;
	char s[WIDE + 1];
	struct node *p;

	node = n;
	if (n < 0) {
		log_();
		return;
	}
	p = &nodes[n];
	for (row = 0; row < 3; row++)
		line_(row, TOLD, p->say[row]);
	for (k = 0; k < 3; k++) {
		if (p->r[k].line)
			sprintf(s, "%d.  %s", k + 1, p->r[k].line);
		else
			s[0] = 0;
		line_(3 + k, GOOD, s);
	}
	tune_hit(25, 0, 0x0E, 0, 420, 0);
}

static int stones[2][NHUSK][2] = {
	{ { 640, 580 }, { 900, 478 }, { 1080, 600 }, { 620, 772 }, { 850, 912 }, { 1060, 812 } },
	{ { 1080, 950 }, { 1400, 960 }, { 1110, 1130 }, { 1360, 1130 } }
};

static void
wake(n)
int n;
{
	int k;
	struct who *p;

	for (k = 0; k < n; k++) {
		p = &who[HUSKS + k];
		p->kind = 3;
		p->x = stones[here][k][0] << 4;
		p->y = stones[here][k][1] << 4;
		p->hp = p->most = 16;
		p->act = RISE;
		p->t = -k * 9;
		p->foe = -1;
		p->wait = 40;
		note(area.mark + M_DUST, stones[here][k][0], stones[here][k][1] - 10);
	}
	tune_hit(22, 0, 0x80, 0x36, 150, 255);
	tune_hit(23, 1, 0x80, 0x36, 120, 255);
	say(HARM, here ? "Four of them get up from the benches. They have had no visitors for a while." :
	    "The ground shakes. The stones have let something go.");
	stage = 1;
}

/* Whoever was hurt is well again, and stands. */
static void
heal()
{
	int k, n;

	for (k = 0; k < NPARTY; k++) {
		n = who[k].most - who[k].hp;
		if (n == 0)
			continue;
		who[k].hp = who[k].most;
		if (who[k].act >= FALL) {
			who[k].act = STAND;
			who[k].foe = -1;
		}
		note(area.mark + M_HEAL + (n > 12 ? 12 : n), who[k].x >> 4, (who[k].y >> 4) - 62);
	}
	fires = 2;
}

static void
answer(k)
int k;
{
	int n;
	char s[90];
	struct node *p = &nodes[node];

	if (node < 0 || k < 0 || k > 2 || !p->r[k].line)
		return;
	sprintf(s, "%s: %s", who[0].hp > 0 ? who[0].name : "You", p->r[k].line);
	n = p->r[k].go;
	speak(n < 0 ? -1 : n);
	say(PLAIN, s);
	if (n >= 0)
		speak(n);
	if (n == -2)
		wake(6);
	else if (n == -3)
		wake(4);
	else if (n == 6)
		heal();
	else if (n == -4) {
		stage = 3;
		if (here)
			heal();
		say(GOOD, here ? "That was all of it: r begins again, q quits." :
		    "The way into the rock is open, up behind him.");
	}
	status();
}

/* ---- from one area to the other ---- */

static struct {
	int l, t, r, b;			/* a click there is to go through */
	int x, y;			/* where one comes in */
} doors[2] = {
	{ 466, 90, 590, 240, 546, 262 }, { 1600, 1770, 1990, 1968, 1777, 1730 }
};
static struct who others[NWHO - NPARTY];	/* who is in the area where the party is not, */
static int othstage;				/*   and how far things are there */
static int leaving;			/* the party is on its way to the door, */
static int spoken;			/*   or to speak with whoever is there */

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

/* The blocks up to one, five at a time, and how far that is. */
static int
blocks(to, got, all)
int to;
long got, all;
{
	int n, k;

	while (loaded < to) {
		n = to - loaded < 5 ? to - loaded : 5;
		if (take((char *)band, n * PACKED) < 0)
			return (-1);
		for (k = 0; k < n; k++)
			unpack(loaded++, k * PACKED, 0, BH);
		got += n * PACKED;
		card_bar(23, HUE(13, 9), HUE(6, 2), got, all);
		yield();
	}
	card_bar(23, 0, 0, 0L, 0L);
	return (0);
}

/* A little of the cave's next block: it is read, and then 12 rows go to their place. */
static int turn;
static long took, ready;		/* the ticks for the first area's; when all were there */

static void
more()
{
	if (loaded == AREA(1)->end)
		return;
	if (turn == 0) {
		if (take((char *)band, PACKED) < 0)
			memset((char *)band, 0, PACKED);
	} else
		unpack(loaded, 0, (turn - 1) * 12, 12);
	if (++turn == 5) {
		turn = 0;
		if (++loaded == AREA(1)->end)
			ready = ticks();
	}
}

/* All that are not there yet, with the thermometer. */
static void
rest()
{
	int n;

	while (turn)
		more();
	if ((n = AREA(1)->end - loaded) == 0)
		return;
	card_reg(CR_LAYERS, 1);			/* no sprites; and of the colors the text's */
	memset((char *)card_buf, 0, 512);
	memcpy((char *)card_buf + 192, (char *)colors + 192, 320);
	card_palette(1);
	card_text(72, 21, PLAIN, 0, CF_CLEAR, "T H E  C A V E");
	card_bar(23, HUE(13, 9), HUE(6, 2), 0L, 1L);
	blocks(AREA(1)->end, 0L, (long)n * PACKED);
	card_text(72, 21, 0, 0, CF_CLEAR, "              ");
	black();
	card_reg(CR_LAYERS, 9);
}

/* What there is of area n is what there is. */
static void
arrive(n)
int n;
{
	long at = home + (n ? AREA1 : 0);

	here = n;
	memcpy((char *)colors, (char *)at, 512);
	memcpy((char *)&area, (char *)(at + 512), sizeof area);
	points = (int *)(at + 576);
	next_ = (unsigned char *)(at + 768);
	fronts = (struct front *)(at + 3072);
	where = (int *)(at + 3584);
	grid = (unsigned char *)(at + 7040);
	held_x = -1;
}

/* The view stays in the area. */
static void
bounds()
{
	if (camx < -EDGE)
		camx = -EDGE;
	if (camx > area.w - VIEW_W + EDGE)
		camx = area.w - VIEW_W + EDGE;
	if (camy < 0)
		camy = 0;
	if (camy > area.h - VIEW_H)
		camy = area.h - VIEW_H;
}

static void
travel(n)
int n;
{
	int k;
	struct who *p;

	black();
	if (n)
		rest();
	memcpy((char *)card_buf, (char *)others, sizeof others);
	memcpy((char *)others, (char *)&who[NPARTY], sizeof others);
	memcpy((char *)&who[NPARTY], (char *)card_buf, sizeof others);
	k = stage;
	stage = othstage;
	othstage = k;
	arrive(n);
	memset((char *)shots, 0, sizeof shots);
	memset((char *)notes, 0, sizeof notes);
	for (p = who; p < &who[NPARTY]; p++) {
		p->x = doors[n].x + ((int)(p - who) - 1) * 44 << 4;
		p->y = doors[n].y + (p == &who[1] ? 0 : 26) << 4;
		p->foe = -1;
		p->going = 0;
		p->dir = n ? 3 : 7;
		if (p->act == WALK || p->act == STRIKE)
			p->act = STAND;
	}
	camx = doors[n].x - VIEW_W / 2;
	camy = doors[n].y - VIEW_H / 2;
	bounds();
	follow = 1;
	leaving = spoken = aiming = 0;
	look();
	sprites();
	place();
	card_wait();
	card_vblank();
	status();
	say(PLAIN, n == 0 ? "The daylight is as it was." : stage ? "It is as you left it." :
	    "The way down is short. Somebody has slept here, and kept a fire, and gone, or not gone.");
	memcpy((char *)card_buf, (char *)colors, 512);
	card_palette(1);
}

/* ---- the mouse ---- */

static int
at_(x, y)
int x, y;
{
	int k, best = -1, d;

	x += camx;
	y += camy;
	for (k = 0; k < RABBITS; k++) {
		if (who[k].kind < 0 || (who[k].act >= FALL && who[k].act != RISE))
			continue;
		if (who[k].kind == 6) {		/* where it is painted */
			if (best < 0 && abs(x - LIGHT_X) < 60 && abs(y - LIGHT_Y) < 70)
				best = k;
			continue;
		}
		d = y - (who[k].y >> 4);
		if (abs(x - (who[k].x >> 4)) < 22 && d < 10 && d > -62 &&
		    (best < 0 || who[k].y > who[best].y))
			best = k;
	}
	return (best);
}

static void
order(x, y)
int x, y;
{
	static int ox[3] = { 0, -46, 46 }, oy[3] = { 0, 30, 34 };
	int k, n;

	x = x < 66 ? 66 : x > area.w - 66 ? area.w - 66 : x;
	for (k = n = 0; k < NPARTY; k++)
		if (picked >> k & 1 && who[k].act < FALL) {
			who[k].foe = -1;
			walk(&who[k], x + ox[n], y + oy[n]);
			n++;
		}
}

static void
click(x, y)
int x, y;
{
	int k, n;

	if (y >= VIEW_H) {			/* the panel */
		if (node >= 0) {
			if (x > 316 && x < 1044)
				answer(y / 16 - 41);
			return;
		}
		k = (x - 20) / 96;
		if (x >= 20 && k < NPARTY && who[k].hp > 0) {
			picked = 1 << k;
			follow = 1;
		} else if (x > 1064 && y / 16 == 42)
			aiming = fires > 0 && who[2].hp > 0;
		else if (x > 1064 && y / 16 == 43)
			paused = !paused;
		status();
		return;
	}
	if (node >= 0)
		return;
	if (aiming) {
		aiming = 0;
		fires--;
		stop(&who[2]);
		who[2].tx = x + camx;
		who[2].ty = y + camy;
		who[2].dir = heading(who[2].tx - (who[2].x >> 4), who[2].ty - (who[2].y >> 4));
		who[2].cast = 1;
		who[2].act = STRIKE;
		who[2].t = who[2].struck = 0;
		status();
		return;
	}
	k = at_(x, y);
	if (k >= HUSKS) {
		for (n = 0; n < NPARTY; n++)
			if (picked >> n & 1 && who[n].act < FALL) {
				who[n].foe = k;
				who[n].going = 0;
				if (who[n].act == WALK)
					who[n].act = STAND;
			}
	} else if (k == RIDDLER) {
		if (stage == 1)
			say(TOLD, here ? "It waits." : "The Riddler: You have company.");
		else {
			order((who[k].x >> 4) + (here ? 0 : 40), (who[k].y >> 4) + (here ? 0 : 36));
			spoken = 1;
			leaving = 0;
		}
	} else if (k >= 0) {
		picked = 1 << k;
		status();
	} else {
		x += camx;
		y += camy;
		k = x >= doors[here].l && x < doors[here].r && y >= doors[here].t && y < doors[here].b;
		if (k && !here && stage < 3) {
			say(TOLD, "The Riddler: Not before the question.");
			return;
		}
		if (k)				/* all of them, or none */
			picked = 7;
		order(x, y);
		leaving = k;
		spoken = 0;
		follow = 1;
	}
}

static void
press(down)
int down;
{
	int k, x, y, n;

	if (down) {
		bx = mx;
		by = my;
		bdown = 1;
		return;
	}
	if (!bdown)
		return;
	bdown = 0;
	if ((abs(mx - bx) <= 12 && abs(my - by) <= 12) || by >= VIEW_H || node >= 0) {
		click(mx, my);
		return;
	}
	for (n = k = 0; k < NPARTY; k++) {
		x = (who[k].x >> 4) - camx;
		y = (who[k].y >> 4) - camy;
		if (who[k].hp > 0 && (x > mx) != (x > bx) && (y > my) != (y > by))
			n |= 1 << k;
	}
	if (n)
		picked = n;
	status();
}

static void
mice()
{
	static struct firm_event ev[8];
	struct firm_event *e;
	int n;

	while (mouse >= 0 && (n = read(mouse, (char *)ev, sizeof ev)) > 0)
		for (e = ev; n > 0; n -= sizeof ev[0], e++)
			switch (e->id) {
			case LOC_X_DELTA: mx += e->value; break;
			case LOC_Y_DELTA: my -= e->value; break;
			case MS_LEFT:
				press(e->value == VKEY_DOWN);
				break;
			}
	mx = mx < 0 ? 0 : mx > 1279 ? 1279 : mx;
	my = my < 0 ? 0 : my > 719 ? 719 : my;
}

/* ---- by itself ---- */

/* What the program does with -d: w waits, m clicks on a place of the area, h on a
 * husk, t on the riddler, a answers, p picks somebody, c throws the fire at the husks,
 * e waits for their end. */
static struct step {
	char what;
	int a, b;
} steps[] = {
	{ 'w', 100, 0 }, { 'm', 760, 720 }, { 'w', 190, 0 }, { 't', 0, 0 }, { 'w', 240, 0 }, { 'a', 1, 0 }, { 'w', 270, 0 },
	{ 'a', 0, 0 }, { 'w', 300, 0 }, { 'a', 1, 0 }, { 'w', 350, 0 }, { 'a', 0, 0 }, { 'w', 110, 0 }, { 'c', 0, 0 }, { 'w', 80, 0 },
	{ 'p', 0, 0 }, { 'h', 0, 0 }, { 'w', 200, 0 }, { 'c', 0, 0 }, { 'w', 60, 0 }, { 'p', 1, 0 }, { 'h', 0, 0 }, { 'e', 0, 0 }, { 'w', 80, 0 },
	{ 'p', 3, 0 }, { 't', 0, 0 }, { 'w', 260, 0 }, { 'a', 0, 0 }, { 'w', 280, 0 }, { 'a', 0, 0 }, { 'w', 100, 0 }, { 'm', 546, 190 }, { 'w', 420, 0 },
#define DEEP	33			/* the first step in the cave */
	{ 'w', 150, 0 }, { 'm', 1550, 1390 }, { 'w', 330, 0 }, { 'm', 1240, 1050 }, { 'w', 330, 0 }, { 'c', 0, 0 }, { 'w', 80, 0 },
	{ 'p', 0, 0 }, { 'h', 0, 0 }, { 'w', 200, 0 }, { 'c', 0, 0 }, { 'w', 60, 0 }, { 'p', 1, 0 }, { 'h', 0, 0 }, { 'e', 0, 0 }, { 'w', 80, 0 },
	{ 'p', 3, 0 }, { 't', 0, 0 }, { 'w', 560, 0 }, { 'a', 0, 0 }, { 'w', 300, 0 }, { 'a', 0, 0 }, { 'w', 280, 0 }, { 'a', 0, 0 }, { 'w', 260, 0 },
	{ 'a', 0, 0 }, { 'w', 200, 0 }, { 'm', 1500, 800 }, { 'w', 400, 0 }, { 'm', 1777, 1850 }, { 'w', 900, 0 },
	{ 0, 0, 0 }
};
static struct step *s = steps;

static void
byself(dt)
int dt;
{
	static int left, wasted;
	int x, y, k, d, n;
	struct who *p;

	if (left > 0) {
		left -= dt;
		return;
	}
	x = mx;
	y = my;
	switch (s->what) {
	case 0:
		return;
	case 'w':
		left = s++->a;
		return;
	case 'm':
		x = s->a - camx;
		y = s->b - camy;
		break;
	case 'a':
		if (node < 0) {			/* he has not come yet */
			if ((wasted += dt) > 900) {
				wasted = 0;
				s++;
			}
			return;
		}
		x = 400;
		y = 41 * 16 + 8 + s->a * 16;
		break;
	case 'p':
		if (s->a == NPARTY) {
			picked = 7;
			status();
			s++;
			return;
		}
		x = 60 + 96 * s->a;
		y = 650;
		break;
	case 't':
		x = (here ? LIGHT_X : who[RIDDLER].x >> 4) - camx;
		y = (here ? LIGHT_Y : (who[RIDDLER].y >> 4) - 26) - camy;
		break;
	case 'c':
	case 'h':
	case 'e':
		k = nearest(&who[s->what == 'c' ? 2 : 0], HUSKS, HUSKS + NHUSK, 3000);
		if (k < 0) {
			s++;
			return;
		}
		if (s->what == 'e')
			return;
		if (s->what == 'c') {
			if (fires == 0 || who[2].hp <= 0) {
				s++;
				return;
			}
			if (!aiming) {
				aiming = 1;
				status();
			}
			for (d = HUSKS; d < HUSKS + NHUSK; d++)		/* one that is off from friends */
				if (who[d].kind == 3 && who[d].act < FALL && nearest(&who[d], 0, NPARTY, 125) < 0)
					k = d;
		}
		p = &who[k];
		x = (p->x >> 4) - camx;
		y = (p->y >> 4) - camy - (s->what == 'h' ? 26 : 0);
		break;
	}
	if (s->what != 'a' && s->what != 'p' && (x < 100 || x > VIEW_W - 100 || y < 70 || y > VIEW_H - 40)) {
		follow = 0;			/* not in view: look there first */
		d = 6 * dt;
		k = camx;
		n = camy;
		camx += x < 100 ? -d : x > VIEW_W - 100 ? d : 0;
		camy += y < 70 ? -d : y > VIEW_H - 40 ? d : 0;
		bounds();
		if (k != camx || n != camy)
			return;
	}
	y = y < 4 ? 4 : y > 715 ? 715 : y;
	x = x < 4 ? 4 : x > 1275 ? 1275 : x;
	d = 11 * dt;
	k = x - mx;
	mx += k > d ? d : k < -d ? -d : k;
	k = y - my;
	my += k > d ? d : k < -d ? -d : k;
	if (mx == x && my == y) {
		s++;
		left = 12;
		press(1);
		press(0);
	}
}

/* ---- the beginning ---- */

static struct {
	char *name;
	int kind, hp, ac, hit, dice, sides, plus, reach, pace, x, y;
} cast[] = {
	{ "Aldric", 0, 34, 17, 6, 1, 8, 4, 62, 26, 1000, 850 },
	{ "Wren", 1, 24, 14, 6, 1, 8, 3, 420, 28, 1060, 890 },
	{ "Osmund", 2, 18, 12, 2, 2, 4, 2, 380, 24, 960, 900 },
	{ "Riddler", 4, 1, 99, 0, 0, 1, 0, 0, 0, 735, 290 },
	{ "Husk", 3, 16, 12, 4, 1, 6, 2, 62, 15, 0, 0 },
	{ "rabbit", 5, 1, 99, 0, 0, 1, 0, 0, 30, 0, 0 },
	{ "The light", 6, 1, 99, 0, 0, 1, 0, 0, 0, 1985, 1010 }
};

static void
start()
{
	int n, k;
	struct who *p;

	arrive(0);
	memset((char *)who, 0, sizeof who);
	memset((char *)shots, 0, sizeof shots);
	memset((char *)notes, 0, sizeof notes);
	for (n = 0; n < NWHO; n++) {
		k = n < HUSKS ? n : n < RABBITS ? 4 : 5;
		p = &who[n];
		p->name = cast[k].name;
		p->kind = n >= HUSKS && n < RABBITS ? -1 : cast[k].kind;
		p->hp = p->most = cast[k].hp;
		p->ac = cast[k].ac;
		p->hit = cast[k].hit;
		p->dice = cast[k].dice;
		p->sides = cast[k].sides;
		p->plus = cast[k].plus;
		p->reach = cast[k].reach;
		p->pace = cast[k].pace;
		p->x = cast[k].x << 4;
		p->y = cast[k].y << 4;
		p->foe = -1;
		p->dir = 3;
	}
	memcpy((char *)others, (char *)&who[NPARTY], sizeof others);
	others[0].kind = 6;			/* the light is there, and no rabbits */
	others[0].name = cast[6].name;
	others[0].x = cast[6].x << 4;
	others[0].y = cast[6].y << 4;
	others[RABBITS - NPARTY].kind = others[RABBITS + 1 - NPARTY].kind = -1;
	othstage = 0;
	camx = area.camx;
	camy = area.camy;
	who[RIDDLER].dir = 7;
	who[RABBITS].x = 1250 << 4;
	who[RABBITS].y = 700 << 4;
	who[RABBITS + 1].x = 420 << 4;
	who[RABBITS + 1].y = 640 << 4;
	picked = 7;
	fires = 2;
	follow = 1;
	stage = aiming = paused = spoken = leaving = 0;
	node = -1;
	memset((char *)said, 0, sizeof said);
	say(PLAIN, "Six stones, a cave, and somebody who has been waiting for you.");
	say(DIM, demo ? "" : "Click to go, strike or speak.  Drag, 1 2 3 or = to pick.  Arrows to look.  q quits.");
	status();
}

static int
load()
{
	static unsigned char head[10];
	long at, len, room, got, all;
	char *p;
	int kind, n, k;

	all = lseek(fd, 0L, 2);
	lseek(fd, 0L, 0);
#define IS(a)	p = (char *)a; room = sizeof a; break
	for (got = 0;;) {
		if (take(head, 10) < 0)
			return (-1);
		kind = head[0];
		at = *(long *)&head[2];
		len = *(long *)&head[6];
		p = NULL;
		for (k = 0; parts[k].kind && parts[k].kind != kind; k++)
			;
		if (parts[k].kind) {
			p = (char *)(home + (at ? AREA1 : 0) + parts[k].at);
			room = kind == 50 ? 30000 : parts[k + 1].at - parts[k].at;
		}
		switch (kind) {
		case 54: IS(pics);
		case 55: IS(band);
		case 56: IS(card_buf);
		}
		if (p) {
			if (len > room || take(p, (int)len) < 0)
				return (-1);
			if (kind == 22 && at == 0) {
				/* the text's; the area is not to be seen coming in */
				memset((char *)card_buf, 0, 512);
				memcpy((char *)card_buf + 192, p + 192, 320);
				card_palette(1);
				card_text(74, 21, PLAIN, 0, CF_CLEAR, "C  A  I  R  N");
				card_bar(23, HUE(13, 9), HUE(6, 2), 0L, all);
			} else if (kind == 55) {
				d_end = (int)len;
				unrun();
				card_target(at < 524288L ? CT_TILES : 6);
				card_stream(at < 524288L ? at : at - 524288L, 4096);
				card_wait();
				card_target(CT_PAGE);
			} else if (kind == 56)
				for (n = 0; n < 2048; n += 32) {	/* the registers are taken 32 at a time */
					memcpy((char *)band, (char *)card_buf + n, 32);
					if (n == 0)
						memcpy((char *)band + 4096, (char *)card_buf, 2048);
					memcpy((char *)card_buf, (char *)band + 4096 + n, 32);
					card_regs(CR_SHAPES + n, 32);
				}
			got += len;
			card_bar(23, HUE(13, 9), HUE(6, 2), got, all);
			yield();
			continue;
		}
		if (kind == 60) {			/* the panel's blocks and the first area's */
			all -= (long)(AREA(1)->end - AREA(0)->end) * PACKED;
			loaded = turn = 0;
			took = ticks();
			if (blocks(AREA(0)->end, got, all) < 0)
				return (-1);
			took = ticks() - took;
			card_text(74, 21, 0, 0, CF_CLEAR, "           ");
			return (0);
		}
		if (kind == 17)
			at = song + TUNE_AT;
		got += len;
		for (; len > 0; len -= n, at += n) {
			n = len > 4096 ? 4096 : (int)len;
			if (take(card_buf, n) < 0)
				return (-1);
			yield();
			if (kind == 17)
				memcpy((char *)at, card_buf, n);
			else if (snd_bank)
				tune_ram((unsigned)at, n);
		}
		card_bar(23, HUE(13, 9), HUE(6, 2), got, all);
	}
}

/* The picture as it is to be, from what is on the pages. */
static void
show()
{
	card_mode(CARD_1280);
	card_textover();
	place();
	card_reg(CR_LAYERS, 9);
	log_();
	status();
	memcpy((char *)card_buf, (char *)colors, 512);
	card_palette(1);
}

static void
things(dt)
int dt;
{
	struct shot *s;
	struct note *e;
	struct who *p;
	int k, up;

	for (p = who; p < &who[NWHO]; p++)
		if (p->kind >= 0)
			live(p, dt);
	for (s = shots; s < &shots[NSHOT]; s++) {
		if (!s->kind)
			continue;
		s->x += s->vx * dt;
		s->y += s->vy * dt;
		if ((s->left -= dt) <= 0) {
			s->kind = 0;
			if (s->harm && who[s->foe].act < FALL) {
				note(area.mark + M_HIT, who[s->foe].x >> 4, (who[s->foe].y >> 4) - 32);
				tune_hit(21, 1, 0x70, 0x24, 440, 150);
				harm(&who[s->foe], s->harm);
			}
		}
	}
	for (e = notes; e < &notes[NNOTE]; e++)
		if (e->pic && (e->t += dt) >= (e->pic < 0 ? 36 : e->pic <= area.mark + M_DUST ? 9 : 50))
			e->pic = 0;
	if (spoken && node < 0) {		/* is one of them there? */
		k = nearest(&who[RIDDLER], 0, NPARTY, 95);
		if (k >= 0 && !who[k].going) {
			spoken = 0;
			who[RIDDLER].dir = heading((who[k].x >> 4) - (who[RIDDLER].x >> 4), (who[k].y >> 4) - (who[RIDDLER].y >> 4));
			speak(here ? (stage == 3 ? 10 : 7) : stage == 0 ? 0 : stage == 2 ? 5 : 6);
		}
	}
	if (leaving)				/* has the first of them come through? */
		for (k = 0; k < NPARTY; k++)
			if (who[k].hp > 0 && !who[k].going) {
				travel(!here);
				return;
			}
	if (here && stage == 0)
		for (k = 0; k < NPARTY; k++)
			if (far((int)(who[k].x >> 4) - 1240, (int)(who[k].y >> 4) - 1050) < 150) {
				wake(4);
				break;
			}
	for (up = k = 0; k < NPARTY; k++)
		up += who[k].hp > 0;
	if (up == 0 && stage < 4) {
		stage = 4;
		say(HARM, "Nobody is left to tell it. r begins again, q quits.");
	}
	if (stage == 1 && nearest(&who[RIDDLER], HUSKS, HUSKS + NHUSK, 5000) < 0) {
		for (k = HUSKS; k < HUSKS + NHUSK; k++)
			if (who[k].kind == 3 && who[k].act == RISE)
				return;
		stage = 2;
		say(GOOD, here ? "They lie down again. In the pool to the east something has grown brighter." :
		    "They are stones again. The Riddler has watched all of it.");
	}
}

static void
camera(dt)
int dt;
{
	int k, n, x, y, d;

	d = 0;
	if (!demo && my < VIEW_H && mouse >= 0) {	/* at an edge the view goes on */
		d = 6 * dt;
		n = camx;
		k = camy;
		if (mx < 6)
			camx -= d;
		else if (mx > 1273)
			camx += d;
		if (my < 6)
			camy -= d;
		if (camx != n || camy != k)
			follow = 0;
	}
	if (follow) {				/* those that are picked, in the middle */
		for (x = y = n = k = 0; k < NPARTY; k++)
			if (picked >> k & 1 && who[k].hp > 0) {
				x += who[k].x >> 4;
				y += who[k].y >> 4;
				n++;
			}
		if (n) {
			d = 5 * dt;
			x = x / n - VIEW_W / 2 - camx;
			y = y / n - VIEW_H / 2 - 20 - camy;
			camx += x > d ? d : x < -d ? -d : x;
			camy += y > d ? d : y < -d ? -d : y;
		}
	}
	bounds();
}

int
main(argc, argv)
int argc;
char **argv;
{
	int k, n, dt, tell, quiet, deep, late;
	unsigned spare, slice;
	long now, last, begun, limit, frames_, whole, first;

	tell = quiet = deep = late = 0;
	limit = 0;
	while (argc > 1 && argv[1][0] == '-') {
		if (strcmp(argv[1], "-d") == 0)
			demo = 1;
		else if (strcmp(argv[1], "-q") == 0)
			quiet = 1;
		else if (strcmp(argv[1], "-c") == 0)
			deep = 1;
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
		fprintf(stderr, "usage: cairn [-cdqv] [-t seconds]\n");
		return (1);
	}
	if ((fd = open("/usr/fgx/lib/shows/cairn.dat", O_RDONLY)) < 0) {
		perror("/usr/fgx/lib/shows/cairn.dat");
		return (1);
	}
	if ((song = (long)malloc(65536L)) == 0 || (home = (long)malloc(65536L)) == 0) {
		fprintf(stderr, "cairn: not enough memory\n");
		return (1);
	}
	if (!quiet)
		snd_bank = (int)(song >> 16);
	if (card_open(me) < 0)
		return (1);
	if ((card_get(0x12) & 0x48) != 0x48) {	/* sprites at 1280x720, and the movable page */
		card_close();
		fprintf(stderr, "cairn: the card's firmware is too old for this\n");
		return (1);
	}
	memset((char *)card_buf, 0, 512);
	card_palette(1);
	card_mode(CARD_1280);
	card_fill(0, 0, 1280, 720, 0);
	card_wait();
	card_textover();
	memset((char *)card_buf, 0, 2048);
	card_regs(CR_TABLE, 2048);
	if (snd_bank)
		tune_halt();
	card_blank();
	polls = 0;
	for (n = 0; n < 8; n++)
		polls += card_blank();
	whole = polls / 8;
	stretches();
	k = load();
	if (k < 0) {
		card_close();
		fprintf(stderr, "cairn: cairn.dat is not what this program was made with\n");
		return (1);
	}
	if ((mouse = open("/dev/mouse", O_RDONLY)) >= 0) {
		k = 1;
		ioctl(mouse, FIONBIO, (char *)&k);
	}
	slice = (unsigned)(whole * took / (AREA(0)->end * 5L)) + 1;
	first = begun = ticks();
	srand(demo ? 11 : (int)begun);
	start();
	look();
	show();
	if (deep) {
		stage = 3;
		travel(1);
		s = &steps[DEEP];
	}
	tune_play(1, area.ticks);
	begun = last = ticks();
	frames_ = polls = 0;
	for (;;) {
		now = ticks();
		dt = (int)(now - last);
		last = now;
		if (dt > 10)			/* somebody stopped it */
			dt = 10;
		k = card_key();
		if (k == 'q')
			break;
		if (card_lost()) {
			show();
			continue;
		}
		if (k == 033) {			/* an arrow, or it is over */
			if (card_key() != '[')
				break;
			k = card_key();
			follow = 0;
			camy += k == 'A' ? -48 : k == 'B' ? 48 : 0;
			camx += k == 'C' ? 64 : k == 'D' ? -64 : 0;
		} else if (node >= 0 && k >= '1' && k <= '3')
			answer(k - '1');
		else if (k >= '1' && k <= '3' && who[k - '1'].hp > 0) {
			picked = 1 << k - '1';
			follow = 1;
			status();
		} else if (k == '=') {
			picked = 7;
			follow = 1;
			status();
		} else if (k == ' ') {
			paused = !paused;
			status();
		} else if (k == 'c' && node < 0) {
			aiming = !aiming && fires > 0 && who[2].hp > 0;
			status();
		} else if (k == 'r')
			start();
		mice();
		if (demo)
			byself(dt);
		if (!paused && node < 0)
			things(dt);
		else if (node >= 0)
			who[RIDDLER].t += dt;
		camera(dt);
		look();
		sprites();
		place();
		k = my < VIEW_H && (aiming || at_(mx, my) >= HUSKS);
		card_pointer(mx - 2, my - 2, k ? 3 : 1);
		spare = card_blank();
		polls += spare;
		frames_++;
		/* What time there was, is for the cave now, by the time a slice takes; and one
		 * now and then if there was none. */
		n = (int)(spare / slice);
		if (n == 0 && ++late > 5)
			n = 1;
		if (n)
			late = 0;
		for (n = n > 6 ? 6 : n; n > 0; n--)
			more();
		if (limit && ticks() - begun >= limit)
			break;
	}
	begun = ticks() - begun;
	tune_play(0, 0);
	black();
	card_close();
	if (tell)
		printf("cairn: %ld pictures in %ld ticks, %ld%% of the time to spare; loaded in %ld and %ld\n",
		    frames_, begun, whole && frames_ > 100 ? polls / (whole * frames_ / 100) : 0L, took, ready ? ready - first : 0L);
	return (0);
}
