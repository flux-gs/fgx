/* cardplay -- starfall(1), moonmere(1), genesis(1), tinband(1) and
 * pinwheel(1): shows for the A2FPGA card, to music.
 *
 * FGX-Provenance: none.  Original FGX code.
 *
 * The program plays the file /usr/fgx/lib/NAME.dat, NAME being what it was
 * called by.  Nothing is decided here: tools/mkstarfall.py, mkmoonmere.py,
 * mkgenesis.py, mktinband.py and mkpinwheel.py have worked out
 * who is where at each tick, how the layers move, and what the Ensoniq is told;
 * tools/cardplay.py describes the file.
 *
 * The kernel's 60 Hz tick plays the music and counts, and the picture is drawn
 * for that count, so a slow machine shows fewer pictures and not a slower show.
 *
 * A show may have been made to an MP3, or be given one with -m.  mp3play(1)
 * plays it over HDMI, and the show begins when it says that it is heard.
 */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <fcntl.h>
#include <signal.h>
#include <errno.h>
#include <unistd.h>
#include <sys/time.h>
#include <sys/resource.h>
#include <sys/wait.h>
#include <fgx.h>
#include "../card/card.h"
#include "tune.h"

#define MP3PLAY	"/usr/fgx/bin/mp3play"

#define CT_LIVING 7
#define CR_LIVE	0x0170
#define LIVING	57600L			/* bytes of it */

#define CR_LAYERS	0x0148
#define CR_CELLS	0x0150		/* the window, the starts, and $0164 */
#define CR_LINEAT	0x0168		/* pan, phase, step, and $016C */
#define WIDE		0x4000		/* index bit 14: $C0BC takes data too */


/* The file's records, which the assembly in draw() knows by their offsets. */
struct anim {
	unsigned frames;		/* where its tiles are in frames[], times 2 */
	unsigned char size;		/* the sprite's byte 6 */
	unsigned char last;		/* the last frame's number */
	unsigned char log;		/* 1 << log ticks to a frame */
	unsigned char flags;		/* 2 the frame is the path's, 4 once, 8 one frame */
	unsigned spare;
};
struct object {
	unsigned t0, end;
	int x, y;
	unsigned v;			/* across and down, signed, 1/16 dot a tick; or, */
					/* on a path, how far along it is at t0 */
	unsigned anim;			/* times 8 */
	unsigned path;			/* times 4, or 0 */
	unsigned b5;			/* more for the sprite's byte 5, times 256 */
	unsigned char bits;		/* 0-7 the band, $10 a shadow, $20 a reflection and */
	unsigned char b7;		/* nothing under the water, $80 every hue in turn */
};
struct step {				/* from t a value moves by rate a tick */
	unsigned t;
	unsigned char what, spare;
	int rate;			/* 1/256 */
	long value;			/* 1/256 */
};
struct store {				/* at t these go to the card's registers */
	unsigned t, index, from, n;
};
struct caption {
	unsigned t;
	char s[62];
};

/* No more than these of each; tools/cardplay.py knows them. */
#define NANIM	128
#define NFRAME	640
#define NPOINT	3000
#define NPATH	64
#define NSTEP	1300
#define NSTORE	160
#define NCAPTION 32
#define NLIVE	112
#define PERBANK	3640			/* objects to 64K: 16 bytes are left over */
#define NBANK	3

struct anim anims[NANIM];
unsigned frames[NFRAME];
struct object objs[NLIVE + 1];		/* those there are now, each in a place */
int points[NPOINT * 2];
unsigned char heads[NPOINT];
unsigned paths[NPATH * 2];
struct step steps[NSTEP];
struct store stores[NSTORE];
struct caption captions[NCAPTION];
unsigned char fades[12 * 512];
struct {
	int ticks;			/* how long it is */
	int across, down;		/* where a shadow falls */
	int mirror;			/* twice the water's edge */
	int step;			/* the sine's, from a row to the next */
	int needs;			/* what of the card's third feature byte */
} set;
int nobj, nstep, nstore, ncaption;

#define V_ACROSS 0			/* layers B, A, C */
#define V_DOWN	3
#define V_PAN	6
#define V_PHASE	7
#define NMOVE	8			/* those that move by themselves */
#define V_LAYERS 8
#define V_CELLS	9
#define V_LINES	10
#define V_FADE	11
static long value[NMOVE];
static int rate[NMOVE];
static int now[12];

/* The sprite table, in the order things are in front of each other: three
 * bands, the shadows and reflections, and one behind them. */
#define NBAND	5
#define B_SHADOW 3
#define NSPRITE	192
int b_first[NBAND + 1] = { 0, 32 * 8, 80 * 8, 128 * 8, 160 * 8, NSPRITE * 8 };
int b_at[NBAND];
static int was[NBAND];
unsigned char table[NSPRITE * 8];

/* The objects there are now: which, and where a straight one is, in 1/16 dot,
 * and what it moves by; or when one on a path would have begun it. */
int l_obj[NLIVE + 1], l_x[NLIVE + 1], l_y[NLIVE + 1], l_a[NLIVE + 1], l_b[NLIVE + 1];
int nlive, d_t, d_dt;
static int nextobj, nextstep, nextstore, shown;
static struct object nx;		/* the next to come */
static unsigned long objbank[NBANK];	/* all of them, 64K in each */
static unsigned char mark[(NLIVE + 1) * (sizeof nx / 2)], stamp;
static char music[64];			/* the MP3 it was made to, or none */
static int player;
static char mute[100];			/* why it is not heard */
static unsigned char sent[26];		/* where the layers were last put */
static int anew;			/* and that they are to be put again, or sprites */

int halfw[16] = { 8, 16, 24, 32, 8, 16, 24, 32, 8, 16, 24, 32, 8, 16, 24, 32 };
int halfh[16] = { 8, 8, 8, 8, 16, 16, 16, 16, 24, 24, 24, 24, 32, 32, 32, 32 };
int masks[5] = { 0, 1, 3, 7, 15 };	/* by a path's log */
int hues[8] = { 0x2300, 0x3300, 0x4300, 0x5300, 0x6300, 0x7300, 0x8300, 0x9300 };

/* x to a cell's column and the pixel across it; 256 y and y to its row. */
static unsigned char xcol[768], xpix[768];
static unsigned char yrow[284], ypix[284], hpix[128];
static int hrow[128];

static char name[80];
static int fd = -1;
static unsigned blob;			/* what is stored later, after the music */
static char *land;			/* the living layer as it begins, or none */
static long began;
static long polls;
static int lack;			/* it was memory that load() did not get */

int w_i, w_n, w_o;

/* n bytes, a multiple of 8, of table from o to the card's registers at index:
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
		    "@w_l", "LDA table,X", "STAL $E0C0BC", "LDA table+2,X", "STAL $E0C0BC",
		    "LDA table+4,X", "STAL $E0C0BC", "LDA table+6,X", "STAL $E0C0BC",
		    "TXA", "CLC", "ADC #8", "TAX", "CPX w_n", "BCC @w_l",
		    "SEP #$20", "LDA #0", "STAL $E0C0B7", "PLP", "MX %00");
		w_o = w_n;
		index += 64;
		n -= 64;
	}
}

/* The same from card_buf. */
static void
widebuf(index, n)
int index, n;
{
	w_o = 0;
	while (n > 0) {
		w_i = index | WIDE;
		w_n = w_o + (n > 64 ? 64 : n);
		__asm("PHP", "SEI", "SEP #$20", "MX %10",
		    "LDA w_i", "STAL $E0C0B7", "LDA w_i+1", "STAL $E0C0BC",
		    "REP #$20", "MX %00", "LDX w_o",
		    "@w_b", "LDA card_buf,X", "STAL $E0C0BC", "INX", "INX", "CPX w_n", "BCC @w_b",
		    "SEP #$20", "LDA #0", "STAL $E0C0B7", "PLP", "MX %00");
		w_o = w_n;
		index += 64;
		n -= 64;
	}
}

static int
clock()
{
	if (tune_on)
		return *(volatile int *)song;
	return (int)((ticks() - began) % set.ticks);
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

#define IS(a)	p = (char *)a; room = sizeof a; break
	switch (kind) {
	case 18: IS(anims);
	case 20: IS(points);
	case 21: IS(paths);
	case 22: IS(fades);
	case 23: IS(heads);
	case 24: ncaption = (int)(len / sizeof captions[0]); IS(captions);
	case 25: nstep = (int)(len / sizeof steps[0]); IS(steps);
	case 26: nstore = (int)(len / sizeof stores[0]); IS(stores);
	case 28: IS(frames);
	case 29: p = (char *)&set; room = sizeof set; break;
	case 31: IS(music);
	default: return (NULL);
	}
	return (len <= room ? p : NULL);
}

/*
 * The file comes in pieces as large as this, to a bank of its own while it loads: most of
 * it goes on to the card's memory, and an SD card that is asked for a little at a time, with
 * something else in between, takes its time for each.
 */
#define PIECE	31744			/* an int, and a multiple of 1,024 */
#define HALF	16384			/* four are a bank */
static unsigned long lbuf;

/* n bytes, a multiple of 16 or the last ones, from a bank's beginning to the card. */
int ld_n, ld_b;				/* not static, for the asm */

static void
stream(from, at, n)
unsigned long from;
long at;
int n;
{
	card_wr(3, (int)at & 0xFF);
	card_wr(4, (int)(at >> 8) & 0xFF);
	card_wr(6, (int)(at >> 16) & 0x0F);
	ld_n = n & ~15;
	ld_b = (int)(from >> 16);
	if (ld_n)
		__asm("PHB", "LDY ld_n", "SEP #$20", "MX %10", "LDA ld_b", "PHA", "PLB", "LDX #0",
		    "@l_l", "LDA |0,X", "STAL $E0C0B2", "LDA |1,X", "STAL $E0C0B2",
		    "LDA |2,X", "STAL $E0C0B2", "LDA |3,X", "STAL $E0C0B2",
		    "LDA |4,X", "STAL $E0C0B2", "LDA |5,X", "STAL $E0C0B2",
		    "LDA |6,X", "STAL $E0C0B2", "LDA |7,X", "STAL $E0C0B2",
		    "LDA |8,X", "STAL $E0C0B2", "LDA |9,X", "STAL $E0C0B2",
		    "LDA |10,X", "STAL $E0C0B2", "LDA |11,X", "STAL $E0C0B2",
		    "LDA |12,X", "STAL $E0C0B2", "LDA |13,X", "STAL $E0C0B2",
		    "LDA |14,X", "STAL $E0C0B2", "LDA |15,X", "STAL $E0C0B2",
		    "REP #$20", "MX %00", "TXA", "CLC", "ADC #16", "TAX", "TYA", "SEC", "SBC #16",
		    "TAY", "SEP #$20", "MX %10", "BEQ @l_z", "BRL @l_l", "@l_z", "PLB",
		    "REP #$20", "MX %00");
	for (; ld_n < n; ld_n++)
		card_wr(2, ((unsigned char *)from)[ld_n]);
}

static int
load()
{
	static unsigned char head[10];
	long at, len, got, togo;
	char *p;
	int kind, n, k;

	if (lbuf == 0 && (lbuf = (unsigned long)malloc(65536L)) == 0)
		return (lack = -1);
	togo = lseek(fd, 0L, 2);
	lseek(fd, 0L, 0);
	got = lack = 0;
	for (;;) {
		if (take(head, 10) < 0)
			return (-1);
		kind = head[0];
		at = *(long *)&head[2];
		len = *(long *)&head[6];
		if (kind == 0xFF) {
			free((char *)lbuf);
			lbuf = 0;
			card_bar(23, 0, 0, 0L, 0L);
			return (0);
		}
		if (kind >= 18 && kind != 19 && kind != 27 && kind != 30) {
			if ((p = place(kind, len)) == NULL || take(p, (int)len) < 0)
				return (-1);
			if (kind == 22) {	/* the first: something to look at */
				memcpy(card_buf, fades + 7 * 512, 512);
				card_palette(1);
				card_text(4, 42, 11, 0, CF_CLEAR, name);
				card_bar(23, 11, 1, got = 0, togo);
			}
			continue;
		}
		if (kind < 16)
			card_target(kind);
		if (kind == 30) {	/* it is kept, for each time round */
			if (len != LIVING)
				return (-1);
			if (land == NULL && (land = malloc(65536L)) == NULL)
				return (lack = -1);
			at = (long)land;
		}
		if (kind == 19) {
			if (len > NBANK * 65536L)
				return (-1);
			for (n = 0; len > n * 65536L; n++)
				if (objbank[n] == 0 && (objbank[n] = (unsigned long)malloc(65536L)) == 0)
					return (lack = -1);
			nobj = (int)(len >> 16) * PERBANK + (unsigned)(len & 0xFFFF) / sizeof nx;
			at = 0;
		}
		if (kind == 27)
			blob = TUNE_AT + at;
		if (kind == 17 || kind == 27)
			at += song + TUNE_AT;
		for (; len > 0; len -= n) {
			k = kind == 16 ? sizeof card_buf : kind < 16 ? PIECE : HALF;
			n = len > k ? k : (int)len;
			p = kind == 16 ? (char *)card_buf : kind < 16 ? (char *)lbuf :
			    kind == 19 ? (char *)(objbank[(int)(at >> 16)] + (at & 0xFFFF)) : (char *)at;
			if (take(p, n) < 0)
				return (-1);
			yield();		/* others have work too */
			if (kind < 16)
				stream(lbuf, at, n);
			else if (kind == 16 && snd_bank)
				tune_ram((unsigned)at, n);
			at += n;
			card_bar(23, 11, 1, got += n, togo);
		}
	}
}

/* The living layer from the beginning. */
static void
genesis()
{
	long at;
	int n;

	card_reg(CR_LIVE, 0);
	card_vblank();				/* its last frame is over */
	card_vblank();
	card_target(CT_LIVING);
	for (at = 0; at < LIVING; at += n) {
		n = LIVING - at > 4096 ? 4096 : (int)(LIVING - at);
		memcpy(card_buf, land + at, n);
		card_stream(at, n);
	}
	card_target(CT_PAGE);
}

/* --- the picture ---------------------------------------------------------- */

static void
begin()
{
	card_mode(CARD_640);
	card_reg(CR_LAYERS, 1);			/* the bitmap alone, and black */
	memset(card_buf, 0, 512);
	card_palette(1);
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

static void
caption(t)
int t;
{
	static char blank[64];
	int n;

	for (n = ncaption - 1; n > 0 && captions[n].t > t; n--)
		;
	if (n == shown)
		return;
	if (!blank[0])
		memset(blank, ' ', sizeof blank - 1);
	shown = n;
	card_text(4, 42, 11, 0, CF_CLEAR, blank);
	if (captions[n].s[0])
		card_text(4, 42, 15, 1, CF_PLAIN, captions[n].s);
}

/* What moves by itself goes on, and what is to change by t does.  Each is
 * written only when it is new. */
static void
moves(t, dt)
int t, dt;
{
	struct step *s;
	struct store *r;
	int n, v;

	while (dt-- > 0)
		for (n = 0; n < NMOVE; n++)
			if (rate[n])
				value[n] += rate[n];
	while (nextstep < nstep && steps[nextstep].t <= t) {
		s = &steps[nextstep++];
		n = s->what;
		if (n < NMOVE) {
			rate[n] = s->rate;
			value[n] = s->value + (long)s->rate * (t - (int)s->t);
			continue;
		}
		v = (int)(s->value >> 8);
		if (v == now[n])
			continue;
		now[n] = v;
		if (n == V_FADE) {
			memcpy(card_buf, fades + v * 512, 512);
			card_palette(1);
		} else if (n == V_LAYERS)
			card_reg(CR_LAYERS, v);
	}
	while (nextstore < nstore && stores[nextstore].t <= t) {
		r = &stores[nextstore++];
		memcpy(card_buf, (char *)(song + blob + r->from), r->n);
		widebuf(r->index, r->n);
		if (r->index >> 11 == CR_TABLE >> 11)
			anew |= 2;
	}
}

/* Where the layers are, if that is not where they were. */
static void
scroll()
{
	int n, x, h, lo;
	unsigned char *p;

	memset(card_buf, 0, 8);
	*(int *)&card_buf[2] = 640;
	*(int *)&card_buf[6] = 360;
	p = &card_buf[8];
	for (n = 0; n < 3; n++) {
		x = (int)(value[V_ACROSS + n] >> 8);
		while (x < 0)
			x += 768;
		while (x >= 768)
			x -= 768;
		*p++ = xpix[x];
		*p++ = xcol[x];
		x = (int)(value[V_DOWN + n] >> 8);
		h = x >> 8 & 127;
		lo = (x & 255) + hpix[h];
		x = hrow[h] + yrow[lo];
		*p++ = x;
		*p++ = x >> 8 | ypix[lo] << 3;
	}
	*p++ = now[V_CELLS];
	*(int *)p = (int)(value[V_PAN] >> 8);
	p[2] = (int)(value[V_PHASE] >> 8);
	p[3] = set.step;
	p[4] = now[V_LINES];
	if (!(anew & 1) && memcmp(card_buf, sent, sizeof sent) == 0)
		return;
	anew &= ~1;
	memcpy(sent, card_buf, sizeof sent);
	card_regs(CR_CELLS, 21);
	if (now[V_LINES]) {
		memcpy(card_buf, sent + 21, 5);
		card_regs(CR_LINEAT, 5);
	}
}

/* The next object, from its bank. */
static void
peek()
{
	if (nextobj < nobj)
		memcpy((char *)&nx, (char *)(objbank[nextobj / PERBANK] +
		    nextobj % PERBANK * sizeof nx), sizeof nx);
}

static void
arrive(t, dt)
int t, dt;
{
	struct object *o;
	int age, vx, vy, at, n;

	if (nextobj >= nobj || nx.t0 > t)
		return;
	if (++stamp == 0) {
		memset(mark, 0, sizeof mark);
		stamp = 1;
	}
	for (n = 0; n < nlive; n++)		/* the places that are taken */
		mark[l_obj[n] >> 1] = stamp;
	at = 0;
	for (; nextobj < nobj && nx.t0 <= t; nextobj++, peek()) {
		if (nlive == NLIVE || nx.end <= t)
			continue;
		while (mark[at >> 1] == stamp)
			at += sizeof nx;
		mark[at >> 1] = stamp;
		o = (struct object *)((char *)objs + at);
		memcpy((char *)o, (char *)&nx, sizeof nx);
		l_obj[nlive] = at;
		age = t - (int)o->t0;
		if (o->path)
			l_a[nlive] = (int)o->t0 - (int)o->v;
		else {				/* draw() will move it on by dt */
			vx = (o->v & 255 ^ 128) - 128;
			vy = (o->v >> 8 ^ 128) - 128;
			l_x[nlive] = (o->x << 4) + vx * (age - dt);
			l_y[nlive] = (o->y << 4) + vy * (age - dt);
			l_a[nlive] = vx;
			l_b[nlive] = vy;
		}
		nlive++;
	}
}

/* Every object there is into the sprite table.  Direct page $10-$3F, which the
 * runtime leaves alone (toolchain/lib/fcc_runtime.s):
 *   10 t  12 dt  14 the object read, 16 where it is kept, 18 the end
 *   1A its record  1C x  1E y  2A how old  2C its point  2E, 30, 32 its path
 *   34, 36, 38 scratch  3A its anim  3C bytes 6 and 7  3E bytes 4 and 5 */
static void
draw()
{
	__asm("LDA d_t", "STA $10", "LDA d_dt", "STA $12",
	    "LDX #8", "@db", "LDA b_first,X", "STA b_at,X", "DEX", "DEX", "BPL @db",
	    "STZ $14", "STZ $16", "LDA nlive", "ASL", "STA $18",
	    "@dnext", "LDY $14", "CPY $18", "BCC @dgo", "BRL @dfin",
	    "@dgo", "LDX l_obj,Y", "LDA $10", "CMP objs+2,X", "BCC @dlive",
	    "INC $14", "INC $14", "BRA @dnext",
	    /* it is kept, in the first place that is free */
	    "@dlive", "STX $1A", "CPY $16", "BEQ @dkept", "LDX $16",
	    "LDA l_obj,Y", "STA l_obj,X", "LDA l_x,Y", "STA l_x,X", "LDA l_y,Y", "STA l_y,X",
	    "LDA l_a,Y", "STA l_a,X", "LDA l_b,Y", "STA l_b,X", "TXY", "LDX $1A",
	    "@dkept", "LDA objs+12,X", "BNE @dpath",
	    /* straight on */
	    "LDA l_x,Y", "STA $1C", "LDA l_y,Y", "STA $1E", "LDX $12",
	    "@don", "LDA $1C", "CLC", "ADC l_a,Y", "STA $1C", "LDA $1E", "CLC", "ADC l_b,Y", "STA $1E",
	    "DEX", "BNE @don",
	    "LDA $1E", "STA l_y,Y",
	    "CMP #$8000", "ROR", "CMP #$8000", "ROR", "CMP #$8000", "ROR", "CMP #$8000", "ROR", "STA $1E",
	    "LDA $1C", "STA l_x,Y",
	    "CMP #$8000", "ROR", "CMP #$8000", "ROR", "CMP #$8000", "ROR", "CMP #$8000", "ROR", "STA $1C",
	    "LDX $1A", "BRL @dage",
	    /* on a path: its point, and what part of the way to the next */
	    "@dpath", "TAX", "LDA paths,X", "STA $2E", "LDA paths+2,X", "STA $30",
	    "LDA $10", "SEC", "SBC l_a,Y", "STA $2A", "LDX $30", "AND masks,X", "STA $32", "LDA $2A",
	    "@dsh", "LSR", "DEX", "DEX", "BNE @dsh",
	    "ASL", "ASL", "CLC", "ADC $2E", "TAX", "LSR", "LSR", "STA $2C",
	    "LDA points,X", "STA $1C", "LDA points+2,X", "STA $1E",
	    "LDA $32", "BEQ @dthere",
	    "LDA points+4,X", "SEC", "SBC $1C", "JSR @dpart", "CLC", "ADC $1C", "STA $1C",
	    "LDA points+6,X", "SEC", "SBC $1E", "JSR @dpart", "CLC", "ADC $1E", "STA $1E",
	    "@dthere", "LDX $1A", "LDA $1C", "CLC", "ADC objs+4,X", "STA $1C",
	    "LDA $1E", "CLC", "ADC objs+6,X", "STA $1E",
	    /* what has a reflection is not seen under the water */
	    "@dage", "LDA objs+16,X", "BIT #$0020", "BEQ @ddry", "LDA $1E", "BMI @ddry",
	    "ASL", "CMP set+6", "BCC @ddry", "BRL @ddone",
	    "@ddry", "LDA $10", "SEC", "SBC objs,X", "STA $2A",
	    /* which of its frames */
	    "LDA objs+10,X", "TAX", "STX $3A", "LDA anims+5,X",
	    "BIT #8", "BEQ @dmany", "LDA anims,X", "BRA @dframe",
	    "@dmany", "BIT #2", "BEQ @dtimed", "LDY $2C", "LDA heads,Y", "AND #$00FF", "BRA @dwhich",
	    "@dtimed", "STA $38", "LDA anims+3,X", "AND #$00FF", "STA $34",
	    "LDA anims+4,X", "AND #$00FF", "TAY", "BEQ @dold", "LDA $2A", "@dol", "LSR", "DEY", "BNE @dol", "BRA @doo",
	    "@dold", "LDA $2A", "@doo", "STA $36", "LDA $38", "BIT #4", "BEQ @dround",
	    "LDA $36", "CMP $34", "BCC @dwhich", "LDA $34", "BRA @dwhich",
	    "@dround", "LDA $36", "AND $34",
	    "@dwhich", "ASL", "CLC", "ADC anims,X",
	    "@dframe", "TAY", "LDA frames,Y", "LDX $1A", "ORA objs+14,X", "STA $3E",
	    /* from its middle to its corner */
	    "LDX $3A", "LDA anims+2,X", "AND #$00FF", "STA $34", "AND #$000F", "ASL", "TAY",
	    "LDA $1C", "SEC", "SBC halfw,Y", "STA $1C", "LDA halfh,Y", "STA $38",
	    "LDA $1E", "SEC", "SBC $38", "STA $1E",
	    "LDX $1A", "LDA objs+16,X", "STA $36", "BIT #$0080", "BNE @dhues",
	    "AND #$FF00", "BRA @dbytes",
	    "@dhues", "XBA", "AND #$00FF", "STA $3C", "LDA $10", "LSR", "LSR", "LSR", "CLC", "ADC $3C",
	    "AND #7", "ASL", "TAY", "LDA hues,Y",
	    "@dbytes", "ORA $34", "STA $3C",
	    "LDA $36", "AND #7", "ASL", "TAY", "LDA b_at,Y", "CMP b_first+2,Y", "BCS @dfull",
	    "TAX", "ADC #8", "STA b_at,Y",
	    "LDA $1C", "STA table,X", "LDA $1E", "STA table+2,X", "LDA $3E", "STA table+4,X",
	    "LDA $3C", "STA table+6,X",
	    "@dfull", "LDA $36", "BIT #$0030", "BEQ @ddone",
	    /* and its shadow, or itself in the water */
	    "LDA b_at+6", "CMP b_first+8", "BCS @ddone", "TAX", "ADC #8", "STA b_at+6",
	    "LDA $36", "BIT #$0010", "BEQ @dwater",
	    "LDA $1C", "CLC", "ADC set+2", "STA table,X", "LDA $1E", "CLC", "ADC set+4", "STA table+2,X",
	    "LDA $3E", "STA table+4,X", "LDA $34", "ORA #$0100", "STA table+6,X", "BRA @ddone",
	    "@dwater", "LDA $1C", "STA table,X", "LDA set+6", "SEC", "SBC $1E", "SEC", "SBC $38", "SEC", "SBC $38",
	    "STA table+2,X", "LDA $3E", "EOR #$2000", "STA table+4,X", "LDA $34", "ORA #$0200", "STA table+6,X",
	    "@ddone", "INC $14", "INC $14", "INC $16", "INC $16", "BRL @dnext",
	    /* A times $32 over 1 << a path's log; X stays */
	    "@dpart", "STA $34", "STZ $36", "LDA $32",
	    "@dp1", "LSR", "TAY", "BCC @dp2", "LDA $36", "CLC", "ADC $34", "STA $36",
	    "@dp2", "ASL $34", "TYA", "BNE @dp1",
	    "LDY $30", "LDA $36", "@dp3", "CMP #$8000", "ROR", "DEY", "DEY", "BNE @dp3", "RTS",
	    "@dfin", "LDA $16", "LSR", "STA nlive");
}

/* What is in the table, and nothing where something was. */
static void
send()
{
	int n, k, end;

	for (n = 0; n < NBAND; n++) {
		k = b_at[n];
		for (end = was[n]; end > k; ) {
			end -= 8;
			*(int *)&table[end + 4] = 0;
		}
		end = k > was[n] ? k : was[n];
		was[n] = k;
		if (end > b_first[n]) {
			wide(CR_TABLE + b_first[n], b_first[n], end - b_first[n]);
			anew |= 2;
		}
	}
	if (anew & 2)
		card_reg(CR_SPRITES, 0);
	anew &= ~2;
}

static void
blank()
{
	polls += card_blank();
}

/* An MP3 beside the show: mp3play(1), which first fills the card and sends a 1 for each
 * fortieth of that, and a zero when it is heard, or says why it will not be.  What it said is kept: nobody sees it under the picture. */
static void
play(file)
char *file;
{
	int p[2], k, n, bar;

	mute[0] = 0;
	player = 0;
	if (access(file, 4) < 0) {
		sprintf(mute, "%.40s: %s\n", file, strerror(errno));
		return;
	}
	if (pipe(p) < 0) {
		sprintf(mute, "pipe: %s\n", strerror(errno));
		return;
	}
	if ((player = vfork()) == 0) {
		close(p[0]);
		dup2(p[1], 2);
		close(p[1]);
		execl(MP3PLAY, "mp3play", "-s", "2", file, (char *)0);
		lack = errno;			/* the memory is ours */
		_exit(1);
	}
	close(p[1]);
	if (player < 0) {
		sprintf(mute, "vfork: %s\n", strerror(errno));
		close(p[0]);
		return;
	}
	for (n = bar = 0; n < sizeof mute - 1; ) {
		if ((k = read(p[0], mute + n, 1)) <= 0 || mute[n] == 0)
			break;
		if (mute[n] != 1)
			n++;
		else if (++bar == 1)
			card_bar(23, 11, 1, 0L, 40L * 64);
		else
			card_bar(23, 11, 1, bar * 64L, 40L * 64);
	}
	if (bar)
		card_bar(23, 0, 0, 0L, 0L);
	if (n == 0 && k <= 0)
		sprintf(mute, "%s: %s\n", MP3PLAY, lack ? strerror(lack) : "it ended");
	else
		mute[n] = 0;
	lack = 0;
	close(p[0]);
}

static void
unplay()
{
	int how;

	if (player > 0) {
		if (wait3(&how, WNOHANG, (struct rusage *)0) == player) {
			if (how && mute[0] == 0)	/* since it was heard */
				sprintf(mute, "%s: ended with %d\n", MP3PLAY, how);
		} else {
			kill(player, SIGTERM);
			wait((int *)0);
		}
	}
	player = 0;
}

static void
tables()
{
	int n, k;

	for (n = 0; n < 768; n++) {
		xcol[n] = n / 24;
		xpix[n] = n % 24;
	}
	for (n = 0; n < 284; n++) {
		yrow[n] = n / 28;
		ypix[n] = n % 28;
	}
	for (n = k = 0; n < 128; n++) {
		hrow[n] = (int)((long)n * 256 / 28);
		hpix[n] = (int)((long)n * 256 % 28);
	}
}

int
main(argc, argv)
int argc;
char **argv;
{
	int t, last, k, quiet, tell, n;
	long start, frames_, limit, whole;
	char file[96], *p, *mp3 = NULL;

	if ((p = strrchr(argv[0], '/')) != NULL)
		p++;
	else
		p = argv[0];
	strncpy(name, p, 60);
	sprintf(file, "/usr/fgx/lib/%s.dat", name);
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
		} else if (strcmp(argv[1], "-m") == 0 && argc > 2) {
			mp3 = argv[2];
			argc--;
			argv++;
		} else
			break;
		argc--;
		argv++;
	}
	if (argc > 1) {
		fprintf(stderr, "usage: %s [-qv] [-m mp3] [-t seconds]\n", name);
		return (1);
	}
	if ((fd = open(file, O_RDONLY)) < 0) {
		perror(file);
		return (1);
	}
	/* So much is a bank to itself, and goes with the process. */
	if ((song = (long)malloc(65536L)) == 0) {
		fprintf(stderr, "%s: not enough memory\n", name);
		return (1);
	}
	if (!quiet)
		snd_bank = (int)(song >> 16);
	if (card_open(name) < 0)
		return (1);
	if (!(card_get(0x0E) & 0x80) || !(card_get(0x11) & 0x80)) {
		card_close();
		fprintf(stderr, "%s: the card's firmware is too old for this\n", name);
		return (1);
	}
	tables();
	begin();
	if (snd_bank)
		tune_halt();
	blank();				/* what a whole one is */
	polls = 0;
	for (n = 0; n < 8; n++)
		blank();
	whole = polls / 8;
	if (load() < 0)
		goto bad;
	if ((card_get(0x12) & set.needs) != set.needs) {
		card_close();
		fprintf(stderr, "%s: the card's firmware is too old for this\n", name);
		return (1);
	}
	if (mp3 == NULL && music[0] && !quiet)
		mp3 = music;
	polls = 0;
again:
	card_target(CT_PAGE);
	unplay();
	if (mp3)
		play(mp3);
	start = began = ticks();
	tune_play(1, set.ticks);
	frames_ = 0;
	last = set.ticks;
	for (;;) {
		k = card_key();
		if (k == 'q' || k == 27)
			break;
		if (card_lost()) {		/* it is all to be done again */
			tune_play(0, 0);
			begin();
			if (load() < 0)
				goto bad;
			goto again;
		}
		t = clock();
		if (t == last) {		/* the same moment again */
			blank();
			continue;
		}
		if (t < last) {			/* from the beginning */
			if (player > 0 && frames_)
				goto again;	/* and the MP3 with it */
			nextobj = nextstep = nextstore = nlive = 0;
			peek();
			shown = -1;
			anew = 3;
			memset(rate, 0, sizeof rate);
			memset(now, 0xFF, sizeof now);
			last = t - 1;
			if (land)
				genesis();
		}
		d_t = t;
		d_dt = t - last;
		last = t;
		arrive(t, d_dt);
		draw();
		while (card_rd(14) & 0x04)	/* the last one is being taken */
			;
		send();
		moves(t, d_dt);
		scroll();
		caption(t);
		blank();
		frames_++;
		if (limit && ticks() - start >= limit)
			break;
	}
	start = ticks() - start;
	unplay();
	tune_play(0, 0);
	card_reg(0x016C, 0);
	card_close();
	if (mute[0])
		fprintf(stderr, "%s: no music: %s", name, mute);
	if (tell)
		printf("%s: %ld pictures in %ld ticks, %ld%% of the time to spare\n", name,
		    frames_, start, whole && frames_ > 100 ? polls / (whole * frames_ / 100) : 0L);
	return (0);
bad:
	card_close();
	if (lack)
		fprintf(stderr, "%s: not enough memory\n", name);
	else
		fprintf(stderr, "%s: %s is not what this program was made with\n", name, file);
	return (1);
}
