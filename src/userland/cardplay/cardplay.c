/* starfall -- a flight through space, to music, on the A2FPGA card.
 *
 * FGX-Provenance: none.  Original FGX code.
 *
 * The card's three layers of cells are the stars and a station (B), clouds
 * that average with what is under them (A), and bridges over everything (C);
 * the bitmap is a planet.  Its sprites are the rest: shadows that darken the
 * station, squadrons that are one set of tiles in other hues, lights that
 * average, hits that brighten.  The music is the IIgs's own Ensoniq's.
 *
 * Nothing is decided here.  tools/mkstarfall.py has worked out who is where
 * at each of 4,096 ticks and what the Ensoniq is told at each, in
 * starfall.dat; its comment describes the file.  The kernel's 60 Hz tick
 * plays the music and counts, and the picture is drawn for that count, so a
 * slow machine shows fewer pictures and not a slower flight.
 */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <fcntl.h>
#include <unistd.h>
#include <fgx.h>
#include "../card/card.h"

#define DATA	"/usr/fgx/lib/starfall.dat"
#define TICKS	4096
#define SONG	16			/* where the music begins in its bank */

#define CR_LAYERS	0x0148
#define CR_CELLS	0x0150		/* the window, the starts, and $0164 */
#define WIDE		0x4000		/* index bit 14: $C0BC takes data too */

extern int __asm_w0, __asm_w1;
extern long __syscall();
extern int __syscall_c();

struct anim {
	unsigned tile;
	unsigned char size;		/* the sprite's byte 6 */
	unsigned char frames, log;	/* 1 << log ticks to a frame */
	unsigned char step;		/* tiles to a frame */
	unsigned char mode, flags;
};
#define AF_SHADOW	1
#define AF_HEADS	2		/* the frame is which way it heads */
#define AF_ONCE		4

struct object {
	unsigned t0, life;
	int x, y;
	unsigned char vx, vy;		/* signed, 1/16 dot a tick */
	unsigned char path, anim, hue, bits;
	unsigned late;
};

/* No more than these of each; mkstarfall.py knows them. */
#define NANIM	64
#define NOBJ	1024
#define NPOINT	2500
#define NPATH	32
#define NLIVE	64

struct anim anims[NANIM];
struct object objs[NOBJ];
int points[NPOINT * 2];
unsigned char heads[NPOINT];
unsigned paths[NPATH * 2];
unsigned char fades[12 * 512];
int nobj;

/* The sprite table, in the order things are in front of each other. */
#define NBAND	5
#define B_SHADOW 3
static int first[NBAND + 1] = { 0, 32, 80, 128, 160, 192 };
static int used[NBAND], was[NBAND];
unsigned char table[192 * 8];

static char *live[NLIVE];		/* the objects there are now */
static int nlive, next;

static int fd = -1;
static long block;			/* the music's memory, and its bank */
static unsigned long song;
static int playing;
static long began;

int w_i, w_n, w_o, snd_bank, d_ctl, d_ptr;

/* n bytes, an even number, of table from o to the card's registers at index:
 * two to a store, 64 with interrupts off. */
static void
wide(index, o, n)
int index, o, n;
{
	w_o = o;
	while (n > 0) {
		w_i = index | WIDE;
		w_n = w_o + (n > 64 ? 64 : n);
		__asm("PHP", "SEI", "SEP #$20", "MX %10",
		    "LDA w_i", "STAL $E0C0B7", "LDA w_i+1", "STAL $E0C0BC",
		    "REP #$20", "MX %00", "LDX w_o",
		    "@w_l", "LDA table,X", "STAL $E0C0BC", "INX", "INX",
		    "CPX w_n", "BCC @w_l",
		    "SEP #$20", "LDA #0", "STAL $E0C0B7", "PLP", "MX %00");
		w_o = w_n;
		index += 64;
		n -= 64;
	}
}

/* --- the sound ------------------------------------------------------------ */

/* The music's bank: the tick's count at 0, where it reads at 2, a counter at 4
 * and the volume at 5; from SONG, for each tick, how many registers are set,
 * and each one's number and value.  The routine is called in the interrupt
 * with any D and B, so it sets its own. */
static void
where()
{
	__asm("BRL @in",
	    "@tick", "PHB", "PHD", "SEP #$20", "MX %10",
	    "@bank", "LDA #0", "PHA", "PLB",
	    "REP #$20", "MX %00", "LDA #$C000", "TCD", "LDX |$0002",
	    "SEP #$20", "MX %10", "LDA |$0000,X", "INX", "STA |$0004", "CMP #0", "BEQ @none",
	    "LDAL $E100CA", "AND #$0F", "STA |$0005",
	    "@w1", "LDA $3C", "BMI @w1", "LDA |$0005", "STA $3C",
	    "@each", "LDA |$0000,X", "STA $3E", "LDA |$0001,X", "STA $3D",
	    "INX", "INX", "@w2", "LDA $3C", "BMI @w2", "DEC |$0004", "BNE @each",
	    "@none", "REP #$20", "MX %00", "STX |$0002",
	    "LDA |$0000", "INC", "CMP #4096", "BCC @on",
	    "LDA #16", "STA |$0002", "LDA #0", "@on", "STA |$0000",
	    "PLD", "PLB", "RTL",
	    "@in", "PHB", "LDA snd_bank", "PHK", "PLB", "SEP #$20", "MX %10", "STA |@bank+1",
	    "REP #$20", "MX %00", "PLB", "LDA #@tick", "STA __asm_w0",
	    "SEP #$20", "MX %10", "PHK", "PLA", "STA __asm_w1", "STZ __asm_w1+1",
	    "REP #$20", "MX %00");
}

static void
halt()
{
	__asm("PHP", "SEI", "SEP #$20", "MX %10",
	    "LDAL $E100CA", "AND #$0F", "ORA #$20", "STAL $E0C03C",
	    "LDA #$A2", "STAL $E0C03E", "LDX #30", "LDA #1",
	    "@h1", "XBA", "@h2", "LDAL $E0C03C", "BMI @h2", "XBA", "STAL $E0C03D", "DEX", "BNE @h1",
	    "@h3", "LDAL $E0C03C", "BMI @h3",
	    "LDAL $E100CA", "AND #$0F", "STAL $E0C03C",
	    "LDA #$E1", "STAL $E0C03E", "LDA #$3E", "STAL $E0C03D",
	    "PLP", "MX %00");
}

/* card_buf's n bytes to the Ensoniq's memory, 64 with interrupts off. */
static void
sound_ram(at, n)
unsigned at;
int n;
{
	w_o = 0;
	while (n > 0) {
		w_n = w_o + (n > 64 ? 64 : n);
		d_ptr = at;
		__asm("PHP", "SEI", "SEP #$20", "MX %10",
		    "LDAL $E100CA", "AND #$0F", "ORA #$60", "STAL $E0C03C",
		    "LDA d_ptr", "STAL $E0C03E", "LDA d_ptr+1", "STAL $E0C03F", "LDX w_o",
		    "@s1", "LDA card_buf,X", "STAL $E0C03D", "INX",
		    "@s2", "LDAL $E0C03C", "BMI @s2", "CPX w_n", "BCC @s1", "PLP", "MX %00");
		w_o = w_n;
		at += 64;
		n -= 64;
	}
}

static void
play(on)
int on;
{
	if (!song || playing == on)
		return;
	if (on) {
		*(unsigned *)song = 0;
		*(unsigned *)(song + 2) = SONG;
		snd_bank = (int)(song >> 16);
		where();
		__syscall(137, __asm_w0, __asm_w1, 0);	/* SYS_SOUND_TICK */
		if (__syscall_c() == 0) {
			song = 0;
			return;
		}
	} else {
		__syscall(137, 0, 0, 0);
		halt();
	}
	playing = on;
}

static unsigned
clock()
{
	if (playing)
		return *(volatile unsigned *)song;
	return (unsigned)(ticks() - began) & (TICKS - 1);
}

/* --- the file ------------------------------------------------------------- */

static int
take(to, n)
char *to;
int n;
{
	int k;

	while (n > 0) {
		if ((k = read(fd, to, n)) <= 0)
			return (-1);
		to += k;
		n -= k;
	}
	return (0);
}

/* Is there room for a chunk in the program's own memory, and where? */
static char *
place(kind, len)
int kind;
long len;
{
	char *p;
	long room;

	switch (kind) {
	case 18: p = (char *)anims; room = sizeof anims; break;
	case 19: p = (char *)objs; room = sizeof objs; nobj = (int)(len / sizeof objs[0]); break;
	case 20: p = (char *)points; room = sizeof points; break;
	case 21: p = (char *)paths; room = sizeof paths; break;
	case 22: p = (char *)fades; room = sizeof fades; break;
	case 23: p = (char *)heads; room = sizeof heads; break;
	default: return (NULL);
	}
	return (len <= room ? p : NULL);
}

static int
load()
{
	static unsigned char head[10];
	long at, len;
	char *p;
	int kind, n;

	lseek(fd, 0L, 0);
	for (;;) {
		if (take(head, 10) < 0)
			return (-1);
		kind = head[0];
		at = *(long *)&head[2];
		len = *(long *)&head[6];
		if (kind == 0xFF)
			return (0);
		if (kind >= 18) {
			if ((p = place(kind, len)) == NULL || take(p, (int)len) < 0)
				return (-1);
			if (kind == 22) {	/* the first: something to look at */
				memcpy(card_buf, fades + 7 * 512, 512);
				card_palette(1);
				card_text(4, 42, 11, 0, CF_CLEAR, "s t a r f a l l");
			}
			continue;
		}
		if (kind < 16)
			card_target(kind);
		for (; len > 0; len -= n) {
			n = len > 4096 ? 4096 : (int)len;
			if (take(card_buf, n) < 0)
				return (-1);
			if (kind < 16)
				card_stream(at, n);
			else if (kind == 16 && song)
				sound_ram((unsigned)at, n);
			else if (kind == 17 && song)
				memcpy((char *)(song + SONG + at), card_buf, n);
			at += n;
		}
	}
}

/* --- the picture ---------------------------------------------------------- */

struct line {
	unsigned t;
	char *s;
};
static struct line lines[] = {
	{ 0, "" },
	{ 100, " the A2FPGA card, FGX, and an Apple IIgs " },
	{ 500, " clouds that average with the stars behind them " },
	{ 900, " one set of tiles, a hue for every squadron " },
	{ 1500, " shadows: sprites that halve what is under them " },
	{ 1770, " three layers of cells: the bridges pass over the ships " },
	{ 2640, " 2,048 more tiles, for the mothership " },
	{ 2990, " light that averages " },
	{ 3560, "" },
	{ 3720, " the card draws all of it again 60 times a second " },
	{ 3896, "" },
	{ 9999, "" },
};
static int shown = -1, level = -1, layers;

static void
caption(t)
unsigned t;
{
	static char blank[72];
	int n;

	for (n = 0; lines[n + 1].t <= t; n++)
		;
	if (n == shown)
		return;
	if (shown < 0)
		memset(blank, ' ', sizeof blank - 1);
	shown = n;
	card_text(4, 42, 11, 0, CF_CLEAR, blank);
	if (*lines[n].s)
		card_text(4, 42, 11, 0, CF_PLAIN, lines[n].s);
}

/* From black, a flash as the mothership goes and one for the jump, to black. */
static void
fade(t)
unsigned t;
{
	int n;

	if (t < 56)
		n = t >> 3;
	else if (t >= 3556 && t < 3588)
		n = 11 - ((t - 3556) >> 3);
	else if (t >= 3896 && t < 3928)
		n = 11 - ((t - 3896) >> 3);
	else if (t >= 4040)
		n = 7 - ((t - 4040) >> 3);
	else
		n = 7;
	/* The planet is left behind in the second. */
	if ((t >= 3904 ? 30 : 31) != layers) {
		layers = t >= 3904 ? 30 : 31;
		card_reg(CR_LAYERS, layers);
	}
	if (n == level)
		return;
	level = n;
	memcpy(card_buf, fades + n * 512, 512);
	card_palette(1);
}

static void
begin()
{
	card_mode(CARD_640);
	card_reg(CR_LAYERS, 1);			/* the bitmap alone, and black */
	memset(card_buf, 0, 512);
	card_palette(1);
	level = shown = -1;
	card_fill(0, 0, 640, 360, 0);
	card_wait();
	memset(table, 0, sizeof table);
	wide(CR_TABLE, 0, sizeof table);
	memset(card_buf, 0, 512);		/* the 64 that are never used */
	card_regs(CR_TABLE + sizeof table, 512);
	card_reg(CR_SPRITES, 0);
	card_textover();
	card_vblank();
}

static int ship;				/* its place across, from the middle */

static void
scroll(t)
unsigned t;
{
	int n, x;
	unsigned y;
	unsigned char *p;

	memset(card_buf, 0, 8);
	*(int *)&card_buf[2] = 640;
	*(int *)&card_buf[6] = 360;
	p = &card_buf[8];
	for (n = 0; n < 3; n++) {
		y = (TICKS - t) << n;
		x = 192 + (ship >> (4 - n));
		*p++ = x % 24;
		*p++ = x / 24;
		x = y / 28;
		*p++ = x;
		*p++ = x >> 8 | (y - x * 28) << 3;
	}
	*p = 3;				/* cells, and layer A averages */
	card_regs(CR_CELLS, 21);
}

static char hues[8] = { 2, 3, 4, 5, 6, 7, 8, 9 };	/* a rainbow */

static void
draw(t)
unsigned t;
{
	struct object *o;
	struct anim *a;
	unsigned age, k;
	int n, m, x, y, f, tile, band, b5, b7;
	int *p;
	unsigned char *q;

	while (next < nobj && objs[next].t0 <= t) {
		if (nlive < NLIVE)
			live[nlive++] = (char *)&objs[next];
		next++;
	}
	for (n = 0; n < NBAND; n++)
		used[n] = 0;
	for (n = m = 0; n < nlive; n++) {
		o = (struct object *)live[n];
		age = t - o->t0;
		if (age >= o->life)
			continue;
		live[m++] = (char *)o;
		a = &anims[o->anim];
		x = o->x;
		y = o->y;
		f = 0;
		if (o->path) {
			k = o->path * 2 - 2;
			age += o->late;
			f = age & ((1 << paths[k + 1]) - 1);
			k = paths[k] + (age >> paths[k + 1]);
			p = &points[k * 2];
			if (f) {
				tile = paths[o->path * 2 - 1];
				x += p[0] + (((p[2] - p[0]) * f) >> tile);
				y += p[1] + (((p[3] - p[1]) * f) >> tile);
			} else {
				x += p[0];
				y += p[1];
			}
			f = heads[k];
		} else {
			if (o->vx)
				x += (((o->vx ^ 0x80) - 0x80) * (int)age) >> 4;
			if (o->vy)
				y += (((o->vy ^ 0x80) - 0x80) * (int)age) >> 4;
		}
		if (o->anim == 0)
			ship = x - 320;
		if (!(a->flags & AF_HEADS)) {
			f = age >> a->log;
			if (a->flags & AF_ONCE) {
				if (f >= a->frames)
					f = a->frames - 1;
			} else
				f &= a->frames - 1;
		}
		tile = a->tile;
		if (f)
			tile += f * a->step;
		x -= ((a->size & 3) << 3) + 8;
		y -= ((a->size & 12) << 1) + 8;
		b5 = (tile >> 8 & 7) | (o->bits & 8) | 0x80;
		if (a->mode != 3)
			b7 = a->mode;
		else if (o->hue & 0x80 && o->bits == 0)
			b7 = hues[(o->hue + (t >> 3)) & 7] << 4 | 3;
		else
			b7 = o->hue | 3;
		band = o->bits & 3;
		if (band == 3)
			band = 4;
		k = first[band] + used[band];
		if (k < first[band + 1]) {
			used[band]++;
			q = &table[k << 3];
			((int *)q)[0] = x;
			((int *)q)[1] = y;
			q[4] = tile;
			q[5] = b5;
			q[6] = a->size;
			q[7] = b7;
		}
		if (a->flags & AF_SHADOW && used[B_SHADOW] < first[B_SHADOW + 1] - first[B_SHADOW]) {
			q = &table[(first[B_SHADOW] + used[B_SHADOW]++) << 3];
			((int *)q)[0] = x + 13;
			((int *)q)[1] = y + 17;
			q[4] = tile;
			q[5] = b5;
			q[6] = a->size;
			q[7] = 1;
		}
	}
	nlive = m;
}

/* What is in the table, and nothing where something was. */
static void
send()
{
	int n, k, end;

	for (n = 0; n < NBAND; n++) {
		k = first[n] + used[n];
		end = first[n] + was[n];
		for (; k < end; k++)
			table[(k << 3) + 5] = 0;
		end = used[n] > was[n] ? used[n] : was[n];
		was[n] = used[n];
		if (end)
			wide(CR_TABLE + (first[n] << 3), first[n] << 3, end << 3);
	}
	card_reg(CR_SPRITES, 0);
}

int
main(argc, argv)
int argc;
char **argv;
{
	unsigned t, last;
	unsigned long base;
	long start, frames, limit;
	int k, quiet, tell;
	char *name;

	name = DATA;
	quiet = tell = 0;
	limit = 0;
	while (argc > 1 && argv[1][0] == '-') {
		if (strcmp(argv[1], "-q") == 0)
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
		fprintf(stderr, "usage: starfall [-qv] [-t seconds]\n");
		return (1);
	}
	if ((fd = open(name, O_RDONLY)) < 0) {
		perror(name);
		return (1);
	}
	if (card_open("starfall") < 0)
		return (1);
	if (!(card_get(0x0E) & 0x80) || !(card_get(0x11) & 0x80)) {
		card_close();
		fprintf(stderr, "starfall: the card's firmware is too old for this\n");
		return (1);
	}
	/* A bank to itself, wherever the 128K begin. */
	if (!quiet && (block = mm_alloc(131072L, &base)) != 0)
		song = (base + 65535L) & 0xFF0000L;
	begin();
	if (song)
		halt();
	if (load() < 0)
		goto bad;
again:
	card_target(CT_PAGE);
	layers = 0;
	start = began = ticks();
	play(1);
	frames = 0;
	last = TICKS;
	for (;;) {
		k = card_key();
		if (k == 'q' || k == 27)
			break;
		if (card_lost()) {		/* it is all to be done again */
			play(0);
			begin();
			if (load() < 0)
				goto bad;
			goto again;
		}
		t = clock();
		if (t < last)
			next = nlive = ship = 0;
		last = t;
		draw(t);
		while (card_rd(14) & 0x04)	/* the last one is being taken */
			;
		send();
		scroll(t);
		fade(t);
		caption(t);
		card_vblank();
		frames++;
		if (limit && ticks() - start >= limit)
			break;
	}
	start = ticks() - start;
	play(0);
	card_close();
	if (block)
		mm_free(block);
	if (tell)
		printf("starfall: %ld pictures in %ld ticks\n", frames, start);
	return (0);
bad:
	card_close();
	fprintf(stderr, "starfall: %s is not what this program was made with\n", name);
	return (1);
}
