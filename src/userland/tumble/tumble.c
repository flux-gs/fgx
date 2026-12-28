/* tumble -- tumble(1): things that fall, swing, roll and break, which the A2FPGA
 * card's microcontroller works out.
 *
 * FGX-Provenance: none.  Original FGX code.  The card's end of it is Chipmunk2D
 * (a2fpga/mcu/chipmunk, MIT license).
 *
 * This program knows nothing of weights and forces.  It sends the microcontroller
 * a description of a scene, and then, for each picture, what the keys ask for; and
 * it gets back where everything is and at what angle, the hardest blows, and
 * what broke (CIOCCARD of /dev/crypto; a2fpga/mcu/PROTOCOL.md, "A world of things").
 * Each thing is a sprite, its angle one of the pictures drawn for it; each blow a
 * sound.
 *
 * The file, /usr/fgx/lib/shows/tumble.dat, is made by tools/mktumble.py: chunks of a type
 * byte, a zero, an address (4 bytes), a length (4 bytes) and that many bytes.
 *
 *	1, 6	tiles, and those from 2,048
 *	16, 17	the Ensoniq's memory and the music (../cardplay/tune.c); 43 its ticks
 *	22	the palette
 *	40, 41	the pictures: struct pic, and their first tiles
 *	44	how many bytes are left to 0xFF, for the bar
 *	42	where a rod's knobs are, by its angle: 256 ints for each
 *	0xFF	the end of what is kept; then for each scene
 *	50 on	the scene (struct scene and what follows it), and 0 its backdrop
 */
#include <sys/types.h>
#include <sys/ioctl.h>
#include <crypto/cryptodev.h>
#include <errno.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <fcntl.h>
#include <unistd.h>
#include <fgx.h>
#include "../card/card.h"
#include "../card/pad.h"
#include "../cardplay/tune.h"

#define NPIC	64
#define NFRAME	720
#define NROD	10
#define NBODY	96
#define NSCENE	4
#define SCENE	7000
#define BACKDROP 230400L

struct pic {				/* the assembly in place() knows it */
	int half, high;			/* half its size, 1/16 dot */
	int frames;			/* the first in frame[], times 2 */
	int mask, round, log;		/* an angle to one of them */
	unsigned char size, mode;	/* the sprite's bytes 6 and 7 */
	int spare;
} pic[NPIC];
unsigned frame[NFRAME];
int rod[NROD][256];
unsigned char colors[512];
int nticks;

struct scene {
	int parts, ntold, nbody, njoint, nscript, nlines;
	int stop, least, most;		/* the body told of that goes only so far */
	int rods, nrod, rodpic;		/* the one that has rods, or -1 */
	int keylen[4], nadd;
} sc;
unsigned char kept[SCENE];
unsigned char *keys[4], *adds, *stuff, *script, *lines;
int *pics;				/* of each body told of */

/* What each body told of is drawn with: a copy of its struct pic. */
struct pic look[NBODY];
unsigned char req[1024], ans[2048], table[2048];
int nsprite, lastsprite;
int a_n;

static struct card_op op;
static char *name = "tumble";
static int fd = -1, mcu = -1;
static long scene_at[NSCENE], polls;
static long got, togo;			/* the bar's; no togo, no bar */
static int num, adding;
static u_short felt;			/* the last blow that was, in ticks */

/* ---- the microcontroller ---- */

static int
ask(what, arg, len)
int what;
unsigned char *arg;
int len;
{
	op.co_op = what;
	op.co_len = len;
	op.co_arg = (caddr_t)arg;
	op.co_ans = (caddr_t)ans;
	op.co_max = sizeof ans;
	return (ioctl(mcu, CIOCCARD, &op));
}

/* ---- the picture ---- */

/* The a_n bodies told of at ans + 2, 5 bytes each, into the sprite table: from its
 * middle in 1/16 dot to its corner, and its angle to a picture. */
static void
bodies()
{
	__asm("LDA a_n", "ASL", "ASL", "ASL", "ASL", "STA $10",
	    "LDX #0", "LDY #2", "STZ $12",
	    "@bo1", "CPX $10", "BCC @bo0", "BRL @bo9", "@bo0",
	    "LDA ans,Y", "SEC", "SBC look,X",
	    "CMP #$8000", "ROR", "CMP #$8000", "ROR", "CMP #$8000", "ROR", "CMP #$8000", "ROR", "STA $14",
	    "LDA ans+2,Y", "SEC", "SBC look+2,X",
	    "CMP #$8000", "ROR", "CMP #$8000", "ROR", "CMP #$8000", "ROR", "CMP #$8000", "ROR", "STA $16",
	    "LDA ans+4,Y", "AND #$00FF", "CLC", "ADC look+8,X", "STY $18", "LDY look+10,X", "BEQ @bo3",
	    "@bo2", "LSR", "DEY", "BNE @bo2",
	    "@bo3", "AND look+6,X", "ASL", "ADC look+4,X", "TAY", "LDA frame,Y", "STA $1A",
	    "LDA look+12,X", "STA $1C",
	    "LDY $12", "LDA $14", "STA table,Y", "LDA $16", "STA table+2,Y",
	    "LDA $1A", "STA table+4,Y", "LDA $1C", "STA table+6,Y",
	    "TYA", "CLC", "ADC #8", "STA $12", "TXA", "CLC", "ADC #16", "TAX",
	    "LDA $18", "CLC", "ADC #5", "TAY", "BRL @bo1",
	    "@bo9");
	nsprite = a_n;
}

int r_x, r_y, r_t, r_m, r_c, r_s, r_q;

/* A cross of rods about a body, a knob to each piece. */
static void
rods()
{
	unsigned char *p = &ans[2 + 5 * sc.rods];
	struct pic *k = &pic[sc.rodpic];
	int a, n;

	r_x = (*(int *)p >> 4) - 8;
	r_y = (*(int *)(p + 2) >> 4) - 8;
	r_t = frame[k->frames >> 1];
	r_m = k->mode << 8 | k->size;
	a = p[4] & 255;
	r_q = nsprite << 3;
	for (n = 0; n < sc.nrod; n++) {
		r_c = rod[n][a];
		r_s = rod[n][a - 64 & 255];
		__asm("LDX r_q",
		    "LDA r_x", "CLC", "ADC r_c", "STA table,X", "LDA r_y", "CLC", "ADC r_s", "STA table+2,X",
		    "LDA r_x", "SEC", "SBC r_s", "STA table+8,X", "LDA r_y", "CLC", "ADC r_c", "STA table+10,X",
		    "LDA r_x", "SEC", "SBC r_c", "STA table+16,X", "LDA r_y", "SEC", "SBC r_s", "STA table+18,X",
		    "LDA r_x", "CLC", "ADC r_s", "STA table+24,X", "LDA r_y", "SEC", "SBC r_c", "STA table+26,X",
		    "LDA r_t", "STA table+4,X", "STA table+12,X", "STA table+20,X", "STA table+28,X",
		    "LDA r_m", "STA table+6,X", "STA table+14,X", "STA table+22,X", "STA table+30,X",
		    "TXA", "CLC", "ADC #32", "STA r_q");
	}
	nsprite = r_q >> 3;
}

int w_i, w_n, w_o;

/* The table goes to the card, two bytes to a store, and is shown from the next
 * blank on. */
static void
send()
{
	int n = nsprite > lastsprite ? nsprite : lastsprite, k;

	for (k = nsprite; k < n; k++)
		((int *)&table[k << 3])[2] = 0;
	lastsprite = nsprite;
	n <<= 3;
	while (card_rd(14) & 0x04)		/* the last one is being taken */
		;
	for (w_o = 0; n > 0; n -= 64) {
		w_i = CR_TABLE + 0x4000 + w_o;
		w_n = w_o + (n > 64 ? 64 : n);
		__asm("PHP", "SEI", "SEP #$20", "MX %10",
		    "LDA w_i", "STAL $E0C0B7", "LDA w_i+1", "STAL $E0C0BC",
		    "REP #$20", "MX %00", "LDX w_o",
		    "@wt", "LDA table,X", "STAL $E0C0BC", "LDA table+2,X", "STAL $E0C0BC",
		    "LDA table+4,X", "STAL $E0C0BC", "LDA table+6,X", "STAL $E0C0BC",
		    "TXA", "CLC", "ADC #8", "TAX", "CPX w_n", "BCC @wt",
		    "SEP #$20", "LDA #0", "STAL $E0C0B7", "PLP", "MX %00");
		w_o = w_n;
	}
	card_reg(CR_SPRITES, 0);
}

static void
blank()
{
	polls += card_blank();
}

static void
say(s)
char *s;
{
	static int was;
	static char line_[114];
	int n, k = strlen(s) + 2;

	line_[0] = ' ';
	strcpy(line_ + 1, s);
	strcat(line_, " ");
	if (*s)
		card_text(3, 43, 0x4E, 0xF1, CF_PLAIN, line_);
	else
		k = 0;
	for (n = 0; n < was - k; n++)
		line_[n] = ' ';
	line_[n] = 0;
	if (n)
		card_text(3 + k, 43, 0, 0, CF_CLEAR, line_);
	was = k;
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
		else
			got += k;
	return (0);
}

static unsigned char head[10];

static int
header()
{
	if (take(head, 10) < 0)
		return (-1);
	if (head[1])
		card_even(fd);
	return (head[0]);
}

/* A chunk to the card, or the music to its bank. */
static int
pour()
{
	long at = *(long *)&head[2], len = *(long *)&head[6];
	int kind = head[0];
	long n, most = kind < 16 ? 32768L : 4096;

	if (kind < 16)
		card_target(kind);
	if (kind == 17)
		at = song + TUNE_AT;
	for (; len > 0; len -= n, at += n) {
		n = len > most ? most : len;
		if (kind >= 16) {
			if (take(card_buf, (int)n) < 0)
				return (-1);
			if (kind == 17)
				memcpy((char *)at, card_buf, (int)n);
			else if (snd_bank)
				tune_ram((unsigned)at, (int)n);
		} else if (card_load(fd, at, n) < 0)
			return (-1);
		else
			got += n;
		yield();		/* others have work too */
		if (togo)
			card_bar(23, 0x5E, 0x53, got, togo);
	}
	if (kind < 16) {
		card_wait();
		card_target(CT_PAGE);
	}
	return (0);
}

/* Where the scenes are, from the first on. */
static int
scenes()
{
	int k;

	for (k = 0; k < NSCENE; k++) {
		scene_at[k] = lseek(fd, 0L, 1);
		if (header() != 50 + k || lseek(fd, *(long *)&head[6], 1) < 0 ||
		    header() != 0 || lseek(fd, *(long *)&head[6], 1) < 0)
			return (-1);
	}
	return (0);
}

static int
load()
{
	long len;
	char *p;
	long room;
	int k;

#define IS(a)	p = (char *)a; room = sizeof a; break
	while ((k = header()) != 0xFF) {
		len = *(long *)&head[6];
		p = NULL;
		switch (k) {
		case -1: return (-1);
		case 22: IS(colors);
		case 40: IS(pic);
		case 41: IS(frame);
		case 42: IS(rod);
		case 43: p = (char *)&nticks; room = sizeof nticks; break;
		case 44: p = (char *)&togo; room = sizeof togo; break;
		}
		if (p ? len > room || take(p, (int)len) < 0 : pour() < 0)
			return (-1);
		if (k == 22) {
			memcpy((char *)card_buf, (char *)colors, 512);
			card_palette(1);
			card_text(74, 21, 0x5E, 0, CF_CLEAR, "T U M B L E");
		} else if (k == 44)
			card_bar(23, 0x5E, 0x53, got = 0, togo += BACKDROP);
	}
	card_loaded();
	return (scenes());
}

/* The world of the scene that is here, from its beginning. */
static int
world()
{
	unsigned char *p = adds;
	int *len = (int *)(kept + sizeof sc), k;

	if (ask(CO_WORLD, p, 8) < 0)
		return (-1);
	p += 8;
	for (k = 0; k < sc.nadd; k++) {
		if (ask(CO_ADD, p, len[k]) < 0)
			return (-1);
		p += len[k];
	}
	num = 0;
	return (0);
}

/* What scene n has but for its backdrop, which is the next to be read. */
static int
told(n)
int n;
{
	unsigned char *p;
	int k, *len;

	if (lseek(fd, scene_at[n], 0) < 0 || header() != 50 + n ||
	    *(long *)&head[6] > SCENE || take(kept, (int)*(long *)&head[6]) < 0)
		return (-1);
	memcpy((char *)&sc, (char *)kept, sizeof sc);
	len = (int *)(kept + sizeof sc);
	adds = p = kept + sizeof sc + 2 * sc.nadd;
	p += 8;
	for (k = 0; k < sc.nadd; k++)
		p += len[k];
	for (k = 0; k < 4; k++) {
		keys[k] = p;
		p += sc.keylen[k];
	}
	pics = (int *)p;
	p += 2 * sc.ntold;
	stuff = p;
	p += sc.nbody + 1 & ~1;
	script = p;
	p += 4 * sc.nscript;
	lines = p;
	for (k = 0; k < sc.ntold; k++)
		look[k] = pic[pics[k]];
	return (0);
}

/* Scene n: its backdrop on the page that is not shown, and its world. */
static int
scene(n)
int n;
{
	static int page;

	if (told(n) < 0)
		return (-1);
	page = !page;
	card_mode(CARD_640 | (page ? CARD_DRAW1 : CARD_PAGE1));
	if (header() != 0)
		return (-1);
	if (got >= togo)		/* the first is in load()'s bar */
		card_bar(23, 0x5E, 0x53, got = 0, togo = BACKDROP);
	if (pour() < 0)
		return (-1);
	if (world() < 0)
		return (-2);
	card_text(74, 21, 0, 0, CF_CLEAR, "           ");
	card_bar(23, 0, 0, 0L, 0L);
	card_mode(CARD_640 | (page ? CARD_PAGE1 | CARD_DRAW1 : 0));
	return (0);
}

/* The card's mode, with nothing in the picture. */
static void
empty()
{
	card_mode(CARD_640);
	card_fill(0, 0, 640, 360, 0);
	card_wait();
	memset((char *)card_buf, 0, 2048);
	card_regs(CR_TABLE, 2048);
	card_textover();
	card_reg(CR_LAYERS, 9);
}

/* ---- what goes on ---- */

/* What the script presses in the dt ticks from t on, or -1. */
static int
pressed(t, dt)
int t, dt;
{
	unsigned char *p;

	for (p = script + 4 * (sc.nscript - 1); p >= script; p -= 4)
		if (*(int *)p >= t && *(int *)p < t + dt)
			return (*(int *)(p + 2));
	return (-1);
}

static char *names[NSCENE] = { "yard", "bridge", "dolls", "drum" };

/* How long the microcontroller takes: 600 steps of each scene, a tick each, with
 * nothing drawn and each answer waited for.  An empty request is the way there
 * and back. */
static int
bench()
{
	long t0, was, now;
	int s, t, n, e, worst;

	while ((n = header()) != 0xFF)
		if (n < 0 || lseek(fd, *(long *)&head[6], 1) < 0)
			return (-1);
	if (scenes() < 0)
		return (-1);
	for (s = -1; s < NSCENE; s++) {
		if (s >= 0 && told(s) < 0)
			return (-1);
		if (s >= 0 && world() < 0)
			return (-2);
		worst = 0;
		was = t0 = ticks();
		for (t = 0; t < 600; t++) {
			e = 2;
			if (s >= 0) {
				req[0] = num++;
				req[1] = sc.parts;
				if ((n = pressed(t, 1)) >= 0) {
					memcpy(&req[2], keys[n], sc.keylen[n]);
					e += sc.keylen[n];
				}
			}
			if (ask(s < 0 ? CO_ABOUT : CO_STEP, req, s < 0 ? 0 : e) < 0)
				return (-2);
			now = ticks();
			if (now - was > worst)
				worst = now - was;
			was = now;
		}
		now = (was - t0) * 250 / 9;	/* 1/1000 ms a step */
		printf("%-7s %3ld.%ld ms, the longest %d ticks\n", s < 0 ? "empty" : names[s],
		    now / 1000, now % 1000 / 100, worst);
	}
	return (0);
}

/* The Ensoniq's waves: page, size, how fast at least, and how loud. */
static struct sound {
	int page, size, freq, vol;
} sounds[4] = {
	{ 0x90, 0x24, 420, 255 },	/* wood */
	{ 0xA0, 0x24, 380, 200 },	/* iron */
	{ 0xB0, 0x1B, 420, 255 },	/* a doll, a tire */
	{ 0xB8, 0x1B, 300, 255 }	/* stone */
};

/* The hardest two blows, the harder the louder, on the side where they are. */
static void
blows(p)
unsigned char *p;
{
	static int next;
	struct sound *s;
	int n, k, v, x, m;

	n = *p++;
	if (n > 0 && (v = *(int *)p) >= 100 && (u_short)((u_short)ticks() - felt) >= 8) {
		felt = (u_short)ticks();	/* in the hand too, but not every one */
		v = v > 1000 ? 255 : v / 4;
		pad_rumble(v, v / 2, 6 + v / 32);
	}
	for (k = 0; k < n && k < 2; k++, p += 8) {
		v = *(int *)p;
		if (v < 24)
			break;
		v = v > 1000 ? 255 : 50 + v / 5;
		x = *(int *)(p + 2);
		x = x < 0 ? 0 : x > 639 ? 639 : x;
		m = p[6] ? stuff[p[6] - 1] : p[7] ? stuff[p[7] - 1] : 0;
		if (p[6] && p[7] && stuff[p[7] - 1] == 1)
			m = 1;			/* iron is heard over all else */
		s = &sounds[m & 3];
		n = s->freq + (rand() >> 3 & 63);
		v = v * (s->vol >> 3) >> 5;
		x >>= 2;			/* 0 to 159 */
		tune_hit(24 + next, 0, s->page, s->size, n, v * (192 - x) / 192);
		tune_hit(25 + next, 1, s->page, s->size, n, v * (x + 32) / 192);
		next = (next + 2) % 6;
		n = 6;
	}
}

/* A game controller's buttons as the keys: it goes while the cross or the left stick is
 * held, and stops when it is let go. */
static int
button(at)
int at;
{
	static int went;
	int go;

	if (!pad_look())
		return (-1);
	go = pad.jp_pressed;
	if (go & (JP_LEFT | JP_RIGHT)) {
		went = 1;
		return (go & JP_LEFT ? 'h' : 'l');
	}
	if (went && !(pad.jp_buttons & (JP_LEFT | JP_RIGHT))) {
		went = 0;
		return ('j');
	}
	return (go & JP_DOWN ? 'j' : go & (JP_UP | JP_CROSS) ? 'k' : go & JP_TRIANGLE ? 'r' :
	    go & JP_R1 ? '1' + (at + 1) % NSCENE : go & JP_L1 ? '1' + (at + NSCENE - 1) % NSCENE :
	    go & JP_OPTIONS ? 'q' : -1);
}

int
main(argc, argv)
int argc;
char **argv;
{
	int k, n, demo, tell, quiet, at, dt, t, line, e, moving, time_;
	static long shown[NSCENE], spent[NSCENE], spare[NSCENE];
	long now, last, was, start, limit, whole;

	demo = tell = quiet = at = time_ = 0;
	limit = 0;
	while (argc > 1 && argv[1][0] == '-') {
		if (strcmp(argv[1], "-d") == 0)
			demo = 1;
		else if (strcmp(argv[1], "-b") == 0)
			time_ = 1;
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
	if (argc > 1 && argv[1][0] >= '1' && argv[1][0] <= '4' && !argv[1][1]) {
		at = argv[1][0] - '1';
		argc--;
	}
	if (argc > 1) {
		fprintf(stderr, "usage: tumble [-bdqv] [-t seconds] [1-4]\n");
		return (1);
	}
	if ((fd = card_show("/usr/fgx/lib/shows/tumble.dat")) < 0)
		return (1);
	if ((mcu = open("/dev/crypto", O_RDWR)) < 0) {
		perror("/dev/crypto");
		return (1);
	}
	if (ask(CO_ABOUT, req, 0) < 0 || !(ans[1] & 0x40)) {
		fprintf(stderr, "tumble: the card's microcontroller has no program for this\n");
		return (1);
	}
	if (time_) {
		if (bench() < 0) {
			perror("tumble -b");
			return (1);
		}
		return (0);
	}
	if ((song = (long)malloc(65536L)) == 0) {
		fprintf(stderr, "tumble: not enough memory\n");
		return (1);
	}
	if (!quiet)
		snd_bank = (int)(song >> 16);
	if (card_open(name) < 0)
		return (1);
	memset((char *)card_buf, 0, 512);
	card_palette(1);
	empty();
	if (snd_bank)
		tune_halt();
	blank();
	polls = 0;
	for (n = 0; n < 8; n++)
		blank();
	whole = polls / 8;
	e = load();
	if (e == 0)
		e = scene(at);
	if (e < 0)
		goto bad;
	pad_open();
	tune_play(1, nticks);
	polls = 0;
	start = last = ticks();
	t = line = moving = 0;
	for (;;) {
		if ((k = card_key()) < 0)
			k = button(at);
		if (k == 'q')
			break;
		if (k == 033)			/* an arrow, or it is over */
			if (card_key() != '[')
				break;
			else {
				k = card_key();
				k = k == 'A' ? 'k' : k == 'B' ? 'j' : k == 'C' ? 'l' : k == 'D' ? 'h' : 0;
			}
		n = k == 'h' ? 0 : k == 'l' ? 1 : k == 'j' ? 2 : k == 'k' ? 3 : -1;
		if (n >= 0)
			demo = 0;
		if (demo && t >= 860)
			k = '1' + (at + 1) % NSCENE;
		if (card_lost()) {		/* the scene again */
			empty();
			k = '1' + at;
		}
		if (k >= '1' && k <= '4' || k == 'r') {
			if (k != 'r')
				at = k - '1';
			nsprite = 0;
			send();
			say("");
			if ((e = k != 'r' ? scene(at) : world() < 0 ? -2 : 0) < 0)
				goto bad;
			t = line = moving = 0;
			last = ticks();
			continue;
		}
		now = ticks();
		dt = (int)(now - last);
		last = now;
		dt = dt < 1 ? 1 : dt > 4 ? 4 : dt;
		req[0] = num++;
		req[1] = sc.parts | dt - 1 << 4 | 0x80;	/* it works while this draws */
		e = 2;
		if (demo)
			n = pressed(t, dt);
		if (n >= 0) {
			memcpy(&req[e], keys[n], sc.keylen[n]);
			e += sc.keylen[n];
			moving = n == 0 ? -1 : n == 1 ? 1 : n == 2 ? 0 : moving;
		} else if (sc.stop >= 0 && moving && t) {	/* it is at its end */
			k = *(int *)&ans[2 + 5 * sc.stop] >> 4;
			if (moving < 0 ? k <= sc.least : k >= sc.most) {
				memcpy(&req[e], keys[2], sc.keylen[2]);
				e += sc.keylen[2];
				moving = 0;
			}
		}
		if ((e = ask(CO_STEP, req, e)) < 0) {
			e = -2;
			goto bad;
		}
		t += dt;
		a_n = ans[1];
		if (a_n != sc.ntold) {
			e = -2;
			goto bad;
		}
		bodies();
		if (sc.rods >= 0)
			rods();
		send();
		blows(&ans[2 + 5 * a_n]);
		if (line < sc.nlines + 1 && (line == 0 || t >= 170 && t >= *(int *)(lines + 112 * line))) {
			say((char *)lines + 112 * line + 2);
			line++;
		}
		polls = 0;
		blank();
		if (t > dt) {			/* not what came before the first */
			shown[at]++;
			spent[at] += now - was;
			spare[at] += polls;
		}
		was = now;
		if (limit && ticks() - start >= limit)
			break;
	}
	tune_play(0, 0);
	card_reg(CR_LAYERS, 1);
	card_close();
	for (n = 0; tell && n < NSCENE; n++)
		if (shown[n])
			printf("%-7s %ld pictures in %ld ticks, %ld%% of the time to spare\n",
			    names[n], shown[n], spent[n],
			    whole && shown[n] > 100 ? spare[n] / (whole * shown[n] / 100) : 0L);
	return (0);
bad:
	k = errno;
	tune_play(0, 0);
	card_close();
	errno = k;
	if (e == -2 && errno == EINVAL)
		fprintf(stderr, "tumble: the card has no room for a world: https, wget(1), has it\n");
	else if (e == -2)
		perror("tumble: the card's microcontroller");
	else
		fprintf(stderr, "tumble: tumble.dat is not what this program was made with\n");
	return (1);
}
