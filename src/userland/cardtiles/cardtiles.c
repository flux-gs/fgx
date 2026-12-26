/* cardtiles -- the A2FPGA card's tile layers and sprites, in motion.
 *
 * FGX-Provenance: none.  Original FGX code.
 *
 * A sky in the bitmap, mountains in layer B and a wood in layer A scrolling
 * at half and at full speed, and up to 256 sprites in front of and behind it,
 * with a line of text over them all.  The card redraws all of that 60 times a
 * second; each frame the program sends the two scrolls and the sprites'
 * places.  Every tile is drawn here, when the program starts.  With -c the balls of
 * different colors knock each other away: the card says which have met.
 */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <fgx.h>
#include "../card/card.h"

/* Tiles.  0 is always empty. */
#define T_ROCK	1
#define T_SLOPE	2			/* rock below a rising diagonal */
#define T_SNOW	3			/* the same, in snow */
#define T_PEAK	4
#define T_GRASS	5
#define T_DIRT	6
#define T_TRUNK	7
#define T_BRICK	8
#define T_LEAF	16			/* a 48x48 crown, 3 by 3 */
#define T_BALL	32			/* 32x32 balls, 2 by 2, NCOL colors */
#define T_COIN	64			/* 16x16 coins, 8 turns */
#define NCOL	4
#define HFLIP	0x4000

#define GROUND	19			/* the grass's row of layer A */
#define FLOOR	((GROUND * 16 - 32) << 4)	/* a ball's top on the grass */

unsigned char table[2048];		/* the card's sprite table */
int px[256], py[256], vx[256], vy[256];	/* balls; in sixteenths of a dot */
int count = 64, speed = 2;
int knock;				/* -c */
unsigned char apart[256];		/* so many frames until it can be knocked again */
long knocks;
int sq[64];				/* squares of 0 to 63 */

int ramp[NCOL][8] = {
	{ RGB(1,0,0), RGB(2,0,0), RGB(3,0,0), RGB(4,0,0), RGB(5,0,0), RGB(5,1,1), RGB(5,3,3), RGB(5,5,5) },
	{ RGB(0,0,1), RGB(0,0,2), RGB(0,0,3), RGB(0,1,4), RGB(0,2,5), RGB(1,3,5), RGB(3,4,5), RGB(5,5,5) },
	{ RGB(1,1,0), RGB(2,1,0), RGB(3,2,0), RGB(4,3,0), RGB(5,4,0), RGB(5,5,1), RGB(5,5,3), RGB(5,5,5) },
	{ RGB(1,0,1), RGB(2,0,2), RGB(3,0,3), RGB(4,0,4), RGB(5,0,5), RGB(5,2,5), RGB(5,3,5), RGB(5,5,5) },
};

static unsigned int seed = 12345;

int rnd(n)
int n;
{
	seed = seed * 25173 + 13849;
	return (seed >> 4) % n;
}

void tile(n)
int n;
{
	card_stream((long)n << 8, 256);
}

/* One of the 16x16 parts of a ball 2r across, lit from the upper left. */
void ball(n, ox, oy, r, col)
int n, ox, oy, r, col;
{
	int x, y, i, d, dy, ly, l, dx, lx;

	i = 0;
	for (y = oy; y < oy + 16; y++) {
		dy = sq[y >= r ? y - r : r - 1 - y];
		ly = sq[y >= r - 6 ? y - r + 6 : r - 6 - y];
		for (x = ox; x < ox + 16; x++) {
			dx = x >= r ? x - r : r - 1 - x;
			d = sq[dx] + dy;
			if (d >= r * r) {
				card_buf[i++] = 0;
				continue;
			}
			lx = x >= r - 6 ? x - r + 6 : r - 6 - x;
			l = 7 - (sq[lx] + ly) / 70;
			if (d > (r - 2) * (r - 2))
				l = 0;
			card_buf[i++] = ramp[col][l < 0 ? 0 : l];
		}
	}
	tile(n);
}

void tiles()
{
	int i, x, y, n, d, dx, dy, c;

	card_target(CT_TILES);
	for (i = 0; i < 256; i++) {		/* rock, with a grain */
		c = rnd(8);
		card_buf[i] = c == 0 ? GRAY(7) : c == 1 ? GRAY(10) : GRAY(8);
	}
	tile(T_ROCK);
	for (n = T_SLOPE; n <= T_SNOW; n++) {
		for (y = 0; y < 16; y++)
			for (x = 0; x < 16; x++) {
				d = x + y - 15;
				c = n == T_SNOW && d < 10 ? GRAY(22) : d < 3 ? GRAY(11) : GRAY(8);
				card_buf[y * 16 + x] = d < 0 ? 0 : c;
			}
		tile(n);
	}
	for (i = 0; i < 256; i++)		/* under a peak: snow, then rock */
		card_buf[i] = i < 96 + rnd(64) ? GRAY(22) : GRAY(8);
	tile(T_PEAK);
	for (i = 0; i < 256; i++) {
		y = i >> 4;
		c = y < 3 ? RGB(1,5,1) : y < 6 + rnd(4) ? RGB(0,3,0) : rnd(5) ? RGB(2,1,0) : RGB(1,1,0);
		card_buf[i] = y == 0 && rnd(3) == 0 ? 0 : c;
	}
	tile(T_GRASS);
	for (i = 0; i < 256; i++)
		card_buf[i] = rnd(6) ? RGB(2,1,0) : rnd(2) ? RGB(1,1,0) : RGB(3,2,1);
	tile(T_DIRT);
	for (i = 0; i < 256; i++) {
		x = i & 15;
		card_buf[i] = x < 5 || x > 10 ? 0 : x < 7 ? RGB(2,1,0) : x < 9 ? RGB(3,2,1) : RGB(1,0,0);
	}
	tile(T_TRUNK);
	for (i = 0; i < 256; i++) {
		y = i >> 4;
		x = (i + ((y & 8) ? 8 : 0)) & 15;
		card_buf[i] = (y & 7) == 7 || x == 15 ? GRAY(14) : (y & 7) == 0 ? RGB(5,2,1) : RGB(4,1,0);
	}
	tile(T_BRICK);
	for (n = 0; n < 9; n++) {		/* a round crown with dapples */
		for (y = 0; y < 16; y++)
			for (x = 0; x < 16; x++) {
				dx = (n % 3) * 16 + x - 24;
				dy = (n / 3) * 16 + y - 24;
				d = sq[dx < 0 ? -dx : dx] + sq[dy < 0 ? -dy : dy] + rnd(60);
				c = d - (dx + dy) * 3 < 200 ? RGB(1,4,0) : rnd(3) ? RGB(0,2,0) : RGB(0,3,0);
				if (dx + dy < -14 && rnd(3))
					c = RGB(2,5,1);
				card_buf[y * 16 + x] = d > 560 ? 0 : c;
			}
		tile(T_LEAF + n);
	}
	for (c = 0; c < NCOL; c++)
		for (n = 0; n < 4; n++)
			ball(T_BALL + c * 4 + n, (n & 1) * 16, (n >> 1) * 16, 16, c);
	for (n = 0; n < 8; n++) {		/* a coin turning: a disc, squeezed */
		d = n < 4 ? 7 - 2 * n : 2 * n - 7;
		for (i = 0; i < 256; i++) {
			x = (i & 15) - 8;
			y = (i >> 4) - 8;
			if (x < 0)
				x = -1 - x;
			if (y < 0)
				y = -1 - y;
			dx = x * 7 / d;
			card_buf[i] = dx > 7 || sq[dx] + sq[y] > 58 ? 0 :
			    sq[dx] + sq[y] > 36 ? RGB(4,3,0) : RGB(5,5,0);
		}
		tile(T_COIN + n);
	}
}

unsigned int map[64];

/* A column of a map, one entry to a row. */
void column(n, from, to)
int n, from, to;
{
	int r;

	for (r = from; r < to; r++) {
		card_buf[0] = map[r];
		card_buf[1] = map[r] >> 8;
		card_stream((long)(r * 64 + n) * 2, 2);
	}
}

void maps()
{
	int n, r, h, up;

	/* Empty both: the maps hold whatever the memory held. */
	for (r = 0; r < 2; r++) {
		card_target(CT_MAPA + r);
		memset(card_buf, 0, 512);
		for (n = 0; n < 16; n++)
			card_stream((long)n * 512, 512);
	}
	h = 3;					/* the mountains' height */
	up = 1;
	for (n = 0; n < 64; n++) {
		for (r = 0; r < 24; r++)
			map[r] = 0;
		for (r = 22 - h; r < 24; r++)
			map[r] = T_ROCK;
		map[21 - h] = (h > 9 ? T_SNOW : T_SLOPE) | (up ? 0 : HFLIP);
		if (h > 9)
			map[22 - h] = T_PEAK;
		column(n, 0, 24);
		/* Up, or down; the two halves of a top share a height. */
		if (up && (h > 11 || (h > 5 && rnd(4) == 0) || 63 - n <= h - 3))
			up = 0;
		else if (!up && (h < 3 || (h < 8 && rnd(4) == 0)) && n < 52)
			up = 1;
		else
			h += up ? 1 : h > 2 ? -1 : 0;
	}
	card_target(CT_MAPA);
	for (n = 0; n < 64; n++) {
		for (r = 0; r < 24; r++)
			map[r] = r < GROUND ? 0 : r == GROUND ? T_GRASS : T_DIRT;
		h = n % 13;
		if (h < 3) {			/* a tree */
			for (r = 0; r < 3; r++)
				map[GROUND - 5 + r] = T_LEAF + r * 3 + h;
			if (h == 1)
				map[GROUND - 2] = map[GROUND - 1] = T_TRUNK;
		} else if (h > 6 && h < 11)	/* a wall to go behind */
			map[GROUND - 7 + (n & 3 ? 0 : 1)] = T_BRICK;
		column(n, 0, 24);
	}
	card_target(CT_PAGE);
}

void sky()
{
	int n, w;
	static int band[10] = { RGB(0,1,3), RGB(0,1,4), RGB(0,2,4), RGB(0,2,5),
	    RGB(1,3,5), RGB(2,4,5), RGB(3,4,5), RGB(4,4,4), RGB(5,4,3), RGB(5,3,2) };

	for (n = 0; n < 10; n++)
		card_fill(0, n * 36, 640, 36, band[n]);
	for (n = -32; n < 32; n++) {		/* the sun, a row at a time */
		for (w = 0; w < 32 && sq[w] + sq[n < 0 ? -n : n] < 1024; w++)
			;
		if (w > 0)
			card_fill(480 - w, 90 + n, w * 2, 1, n < -8 ? RGB(5,5,3) : n < 12 ? RGB(5,5,1) : RGB(5,4,0));
	}
}

void sprites()
{
	int n;
	unsigned char *p;

	for (n = 0; n < 256; n++) {
		p = &table[n * 8];
		if (n % 4 == 0) {		/* a ball */
			px[n] = rnd(608) << 4;
			py[n] = rnd(180) << 4;
			vx[n] = rnd(64) - 32;
			vy[n] = 0;
			p[4] = T_BALL + (n >> 2) % NCOL * 4;
			p[6] = 5 | CS_GROUP(knock ? ((n >> 2) + 1) % NCOL : 0);	/* 2 by 2 tiles */
			p[5] = n < count ? (n & 4 && !knock ? 0x90 : 0x80) : 0;
		} else {
			p[4] = T_COIN + (n & 7);
			p[6] = 0;
			p[5] = n < count ? 0x80 : 0;
		}
		p[7] = 0;
	}
}

/* A wave for the coins, 64 steps round, 0 to 100. */
int wave[64];

void waves()
{
	int n;

	for (n = 0; n < 32; n++)		/* two parabolas */
		wave[n] = 50 + (n * (32 - n) * 50) / 256;
	for (n = 32; n < 64; n++)
		wave[n] = 50 - ((n - 32) * (64 - n) * 50) / 256;
}

void move(f)
int f;
{
	int n, x, y;
	int *t;

	for (n = 0; n < count; n++) {
		t = (int *)&table[n * 8];
		if (n & 3) {
			x = (n * 10 - f * 2) % 672;
			if (x < 0)
				x += 672;
			t[0] = x - 16;
			t[1] = 24 + wave[(n * 3 + f) & 63] + (n >> 6) * 24;
			table[n * 8 + 4] = T_COIN + (((f >> 2) + n) & 7);
			continue;
		}
		x = px[n] + vx[n];
		y = py[n] + vy[n];
		if (x < 0 || x > 608 << 4) {
			vx[n] = -vx[n];
			x = px[n];
		}
		vy[n] += 4;
		if (y > FLOOR) {
			y = FLOOR;
			vy[n] = -(vy[n] - (vy[n] >> 4));
			if (vy[n] > -60)
				vy[n] = -110 - rnd(40);
		}
		px[n] = x;
		py[n] = y;
		t[0] = x >> 4;
		t[1] = y >> 4;
	}
}

/* Those that have met, a red, a blue or a yellow one with another, go on with each
 * other's speed; the fourth color passes through all.  Not again at once: they lie over
 * each other for some frames more. */
void meet()
{
	int n, a, b, v;

	for (n = 0; n < count; n += 4)
		if (apart[n])
			apart[n]--;
	for (n = card_hits(); --n >= 0; ) {
		a = card_buf[n * 2];
		b = card_buf[n * 2 + 1];
		if (apart[a] || apart[b])
			continue;
		apart[a] = apart[b] = 12;
		v = vx[a];
		vx[a] = vx[b];
		vx[b] = v;
		v = vy[a];
		vy[a] = vy[b];
		vy[b] = v;
		knocks++;
	}
}

void send()
{
	int n;

	for (n = 0; n < count * 8; n += 512) {
		memcpy(card_buf, &table[n], 512);
		card_regs(CR_TABLE + n, count * 8 - n > 512 ? 512 : count * 8 - n);
	}
	card_reg(CR_SPRITES, 0);
}

void setcount(n)
int n;
{
	int i;

	if (n < 4)
		n = 4;
	if (n > 256)
		n = 256;
	for (i = 0; i < 256; i++)
		table[i * 8 + 5] = i >= n ? 0 : (i & 3) || !(i & 4) || knock ? 0x80 : 0x90;
	count = 256;				/* send them all once */
	send();
	count = n;
}

void build()
{
	memset((char *)card_buf, 0, 512);
	card_palette(1);			/* the card still holds another's picture */
	card_mode(CARD_640);
	card_reg(CR_SCROLLS + 8, 1);		/* the bitmap alone, to begin */
	sky();
	tiles();
	maps();
	card_textover();
	card_text(2, 43, RGB(5,5,5), 0, CF_CLEAR,
	    "+ - sprites   < > speed   space stop   q quit");
	card_wait();
	card_palette(0);
}

int main(argc, argv)
int argc;
char **argv;
{
	int f, k, ax, bx, frames, limit, run;
	long start, last, now;
	char line[100];
	int *p = (int *)card_buf;

	limit = 0;
	while (argc > 1 && argv[1][0] == '-') {
		if (argv[1][1] == 'c') {
			knock = 1;
			argc--;
			argv++;
			continue;
		}
		if (argc < 3)
			break;
		if (argv[1][1] == 'n')
			count = atoi(argv[2]);
		else if (argv[1][1] == 't')
			limit = atoi(argv[2]);
		else
			break;
		argc -= 2;
		argv += 2;
	}
	if (argc > 1 || count < 4 || count > 256) {
		fprintf(stderr, "usage: cardtiles [-c] [-n sprites] [-t seconds]\n");
		return 1;
	}
	for (k = 0; k < 64; k++)
		sq[k] = k * k;
	waves();
	if (card_open("cardtiles") < 0)
		return 1;
	if (knock && !(card_get(0x12) & 0x80)) {
		card_close();
		fprintf(stderr, "cardtiles: the card's firmware is too old for -c\n");
		return 1;
	}
	build();
	sprites();
	setcount(count);
	f = ax = bx = frames = 0;
	run = 1;
	start = last = ticks();
	for (;;) {
		k = card_key();
		if (k == 'q' || k == 27)
			break;
		if (k == '+' || k == '=')
			setcount(count + 32);
		if (k == '-')
			setcount(count - 32);
		if (k == '>' || k == '.')
			speed++;
		if (k == '<' || k == ',')
			speed--;
		if (k == ' ')
			run = !run;
		if (card_lost()) {
			build();
			setcount(count);
		}
		if (run) {
			if (knock)
				meet();
			f++;
			ax += speed;
			bx = ax >> 1;
			move(f);
		}
		send();
		p[0] = bx & 1023;
		p[1] = 0;
		p[2] = ax & 1023;
		p[3] = 0;
		card_buf[8] = 15;		/* all four layers */
		card_regs(CR_SCROLLS, 9);
		card_vblank();
		frames++;
		now = ticks();
		if (now - last >= 60) {
			sprintf(line, "%d sprites, two tile layers and a bitmap, %d frames a second  ",
			    count, (int)(frames * 60L / (now - last)));
			card_text(2, 1, RGB(5,5,5), 0, CF_CLEAR, line);
			last = now;
			frames = 0;
		}
		if (limit && now - start >= limit * 60L)
			break;
	}
	card_close();
	if (knock)
		printf("cardtiles: %ld times two balls met\n", knocks);
	return 0;
}
