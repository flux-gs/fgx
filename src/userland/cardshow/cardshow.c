/* cardshow -- the A2FPGA card's pictures, with text and a pointer over them.
 *
 * FGX-Provenance: none.  Original FGX code.
 *
 * Seven scenes, all 1280x720.  Four are pictures read from files, each with
 * up to 240 colors of its own, the console's text laid over them.  Two are desktops,
 * as a window system here might look: pictures too, but for the window that
 * is dragged, which the card's blitter moves.  The last the blitter draws
 * entirely.  With a window moving, the page that is not shown holds the
 * desktop without it.
 *
 * The pointer wanders by itself but for the five seconds after the mouse, an
 * arrow key or h, j, k or l has moved it.
 */
#include <stdio.h>
#include <stdlib.h>
#include <sys/types.h>
#include <sys/sysctl.h>
#include <sys/ioctl.h>
#include <machine/vuid_event.h>
#include <string.h>
#include <fcntl.h>
#include <unistd.h>
#include <fgx.h>
#include "../card/card.h"

#define WHITE	RGB(5,5,5)
#define BLACK	16			/* in the pictures' palettes too */

char *arrow[] = {
	"X", "XX", "XoX", "XooX", "XoooX", "XooooX", "XoooooX", "XooooooX",
	"XoooooooX", "XooooooooX", "XoooooooooX", "XooooooXXXXX", "XoooXooX",
	"XooX XooX", "XoX  XooX", "XX    XooX", "X     XooX", "       XooX",
	"       XooX", "        XX", 0
};
char *hand[] = {
	"    XX", "   XooX", "   XooX", "   XooX", "   XooXXX", "   XooXooXXX",
	"   XooXooXooXX", "   XooXooXooXoX", "XXXXooXooXooXoX", "XoooXoooooooooX",
	"XoooooooooooooX", " XooooooooooooX", "  XoooooooooooX", "  XooooooooooX",
	"   XoooooooooX", "    XooooooooX", "    XooooooooX", "    XXXXXXXXXX", 0
};

int mx = 600, my = 300, ctl = 1;	/* the pointer, and how it looks */
int fx = 600 * 16, fy = 300 * 16;	/* the same, in sixteenths of a dot */
int tx = 600, ty = 300;			/* where it is going */
long taken;				/* until when it is the user's, or 0 */
int mouse = -1, button;			/* /dev/mouse; its button is down */
int lost;				/* the scene must be drawn again */

static unsigned int seed = 4321;

int rnd(n)
int n;
{
	seed = seed * 25173 + 13849;
	return (seed >> 4) % n;
}

/* Each shape at twice its size, 32x32 at most. */
void shape(n, s)
int n;
char **s;
{
	int y, x;
	char *p;

	for (y = 0; y < 32; y++) {
		memset(card_buf, 0, 32);
		if (*s != 0) {
			p = *s;
			for (x = 0; p[x] && x < 32; x++)
				card_buf[x] = p[x] == 'X' ? BLACK : p[x] == 'o' ? 15 : 0;
			s++;
		}
		card_regs(CR_SHAPES + n * 1024 + y * 32, 32);
	}
}

/* The pointer is at (x, y). */
void at(x, y)
int x, y;
{
	mx = tx = x;
	my = ty = y;
	fx = x * 16;
	fy = y * 16;
}

/* The pointer is the user's, for the next five seconds. */
void take()
{
	if (!taken)
		at(mx, my);
	taken = ticks() + 300;
}

int clamp(n, lo, hi)
int n, lo, hi;
{
	return n < lo ? lo : n > hi ? hi : n;
}

/* The pointer goes where the mouse has gone. */
void follow()
{
	static Firm_event ev[16];
	int n, i, v;
	long x = 0, y = 0;	/* many quick ones pass an int */

	while (mouse >= 0 && (n = read(mouse, (char *)ev, sizeof ev)) > 0)
		for (i = 0; i < n / (int)sizeof ev[0]; i++) {
			v = ev[i].value;
			if (ev[i].id == MS_LEFT) {
				button = v;
				take();
				continue;
			}
			if (ev[i].id == LOC_X_DELTA)
				x += v;
			else if (ev[i].id == LOC_Y_DELTA)
				y -= v;
		}
	if (button)
		take();
	if (x || y) {
		take();
		x += mx;
		y += my;
		at(x < 0 ? 0 : x > 1272 ? 1272 : (int)x,
		    y < 0 ? 0 : y > 712 ? 712 : (int)y);
		card_pointer(mx, my, ctl);
	}
}

/* The pointer, nearer to where it is going by the time gone since the last
 * call: 14 dots a tick at most, and slower as it arrives.  Called often while
 * a picture is read and drawn, so that it does not stop for that. */
void glide()
{
	static long last;
	long now = ticks();
	int n, dx, dy, d, s;

	if (now == last)
		return;
	n = now - last > 4 ? 4 : (int)(now - last);
	last = now;
	follow();
	dx = tx * 16 - fx;
	dy = ty * 16 - fy;
	d = abs(dx) > abs(dy) ? abs(dx) : abs(dy);
	if (d == 0)
		return;
	s = d / 8 + 8;
	if (s > 14 * 16)
		s = 14 * 16;
	s *= n;
	if (s >= d) {
		fx = tx * 16;
		fy = ty * 16;
	} else {
		fx += (int)((long)dx * s / d);
		fy += (int)((long)dy * s / d);
	}
	mx = fx >> 4;
	my = fy >> 4;
	card_pointer(mx, my, ctl);
}

/* The keyboard and the pointer.  An arrow key sends the pointer on, and has it
 * for five seconds.  Returns the key, if any, that is not the pointer's. */
int point()
{
	int k;

	k = card_key();
	if (k == 27) {				/* an arrow key, or ESC */
		k = card_key();
		if (k != '[')
			return 'q';
		k = card_key();
		k = k == 'A' ? 'k' : k == 'B' ? 'j' : k == 'C' ? 'l' : 'h';
	}
	if (k == 'h' || k == 'j' || k == 'k' || k == 'l') {
		take();
		if (k == 'h' || k == 'l')
			tx = clamp(tx + (k == 'h' ? -24 : 24), 0, 1272);
		else
			ty = clamp(ty + (k == 'k' ? -24 : 24), 0, 712);
		k = -1;
	} else if (taken && ticks() > taken)
		taken = 0;
	glide();
	card_pointer(mx, my, ctl);
	if (card_lost())
		lost = 1;
	return k;
}

/* ---- the pictures ---- */

#define LIB	"/usr/fgx/lib/shows/cardshow/"

/* The files are kept in memory as they are read, since the disk is slow: a
 * bank to each UNIT bytes, which is what malloc(3) gives a request so large. */
#define UNIT	0xF000L			/* a multiple of PIECE */
#define PIECE	2048
#define BANKS	4
#define SPARE	300000L			/* bytes to leave others, when only hoarding */

struct file {
	char *name;
	int fd, all;			/* open; wholly read */
	long have;
	char *bank[BANKS];
} files[] = {
	{ "sunset", -1 }, { "cliffs", -1 }, { "spring", -1 }, { "wzo", -1 },
	{ "night", -1 }, { "nightwin", -1 }, { "day", -1 }, { "daywin", -1 }
};
#define NFILES	8

#define STRIDE	1280
unsigned char in[5440 + 2], out[4 * STRIDE];	/* a strip, and its dots */
unsigned char palette[512];
char caption[160];
char missing[80];			/* what went wrong */
struct file *cur;			/* the picture being drawn, or 0 */
long pos;				/* how far into it */
int pw, ph, px, py, page, row;		/* its size, place, page, rows done */
int shown;				/* the page that is */
int z_x, z_end, z_m, z_n, z_t, z_p[4];	/* the assembly's */
unsigned int wide[4 * 256];		/* for each pair of dots in 8, and each 8
					 * bits of a mask, the two as bytes */

void forget(f)
struct file *f;
{
	int n;

	for (n = 0; n < BANKS; n++) {
		if (f->bank[n])
			free(f->bank[n]);
		f->bank[n] = 0;
	}
	if (f->fd >= 0)
		close(f->fd);
	f->fd = -1;
	f->all = 0;
	f->have = 0;
}

/* Memory for the next of f: spare, or what another picture had.  0 if it is
 * only for later and there is none to spare. */
char *bank(f, need)
struct file *f;
int need;
{
	static int mib[2] = { CTL_HW, HW_USERMEM };
	size_t size = sizeof(long);
	long spare = 0;
	char *p;
	int n;

	if (!need && (sysctl(mib, 2, (char *)&spare, &size, NULL, 0) < 0 || spare < SPARE))
		return 0;
	p = malloc((unsigned)UNIT);
	for (n = NFILES - 1; need && p == 0 && n >= 0; n--)
		if (&files[n] != f && &files[n] != cur && files[n].have) {
			forget(&files[n]);
			p = malloc((unsigned)UNIT);
		}
	return p;
}

/* Read the next piece of a file.  Returns 1; 0 when there is no more of it,
 * or no memory to spare; or 'e'. */
int more(f, need)
struct file *f;
int need;
{
	int n, b;

	if (f->all)
		return 0;
	b = (int)(f->have / UNIT);
	if (f->fd < 0) {
		sprintf(missing, "cannot read %s%s.pic", LIB, f->name);
		if ((f->fd = open(missing + 12, O_RDONLY, 0)) < 0)
			return 'e';
	}
	if (b >= BANKS)
		return 'e';
	if (f->bank[b] == 0 && (f->bank[b] = bank(f, need)) == 0) {
		strcpy(missing, "not enough memory");
		return need ? 'e' : 0;
	}
	if ((n = read(f->fd, card_buf, PIECE)) < 0)
		return 'e';
	memcpy(f->bank[b] + f->have % UNIT, card_buf, n);
	f->have += n;
	if (n < PIECE) {
		f->all = 1;
		close(f->fd);
		f->fd = -1;
	}
	return 1;
}

/* The next n bytes of the picture being drawn.  0, or 'e'. */
int get(to, n)
unsigned char *to;
int n;
{
	int k;
	long left;

	while (cur->have < pos + n)
		if (more(cur, 1) != 1)
			return 'e';
	while (n > 0) {
		left = UNIT - pos % UNIT;
		k = left < n ? (int)left : n;
		memcpy(to, cur->bank[(int)(pos / UNIT)] + pos % UNIT, k);
		to += k;
		pos += k;
		n -= k;
	}
	return 0;
}

#define ROW0(x)	"STA out+" x ",Y"
#define ROW1(x)	"STA out+1280+" x ",Y"
#define ROW2(x)	"STA out+2560+" x ",Y"
#define ROW3(x)	"STA out+3840+" x ",Y"
#define DOUBLE	"AND #$00FF", "STA z_t", "XBA", "ORA z_t"
#define TWO(to)	"LDA z_m", "AND #6", "TAX", "LDA z_p,X", to, \
		"LDA z_m", "LSR", "LSR", "STA z_m"
#define BOTH(n, to)	"LDA wide+" n ",X", "AND z_m", "EOR z_p", to
#define RAW(n, to)	"LDA in+" n ",X", to
#define PAIRS(a, b)	"LDA in+" a ",X", "STA z_p+4", "XBA", "STA z_p+2", \
		"LDA in+" a ",X", DOUBLE, "STA z_p", \
		"LDA in+" b ",X", DOUBLE, "STA z_p+6"
#define QUARTER(a, b, to1, to2)	"LDX z_x", PAIRS(a, b), "LDA z_n", "ASL", \
		"STA z_m", TWO(to1), TWO(to2), \
		"LDA z_n", "LSR", "LSR", "LSR", "LSR", "STA z_n"

/* A strip, from `in' to `out': tools/mkcardpics.py has the form.  In a block
 * of two colors a dot is the first, and the bits the two differ in (z_m) where
 * the mask has it.  In a quarter, z_p holds the four pairs of dots its colors
 * make, and z_m the mask, a bit to the left so that two bits of it index them. */
void unpack()
{
	z_end = pw;
	__asm("LDX #0", "LDY #0",
	    "@v_block", "LDA in,X", "AND #$00FF", "CMP #16", "BCS @v_two",
	    "CMP #2", "BEQ @v_eight0", "BCC @v_one", "CMP #3", "BEQ @v_raw0",
	    "LDA in+2,X", "AND #$00FF", "STA z_n", "LDA in+1,X", "INX",
	    "BRA @v_solid",
	    "@v_one", "LDA #1", "STA z_n", "LDA in+1,X",
	    "@v_solid", "INX", "INX", DOUBLE,
	    "@v_fill", ROW0("0"), ROW0("2"), ROW1("0"), ROW1("2"),
	    ROW2("0"), ROW2("2"), ROW3("0"), ROW3("2"),
	    "INY", "INY", "INY", "INY", "DEC z_n", "BNE @v_fill", "BRA @v_next",
	    "@v_eight0", "BRL @v_eight",
	    "@v_raw0", "BRL @v_raw",
	    "@v_next", "CPY z_end", "BCC @v_block", "BRL @v_done");
	__asm("@v_two", "LDA in,X", "STA z_t", "XBA", "EOR z_t", "STA z_m",
	    "LDA in,X", DOUBLE, "STA z_p",
	    "LDA in+2,X", "STA z_n",
	    "INX", "INX", "INX", "INX", "STX z_x",
	    "AND #$00FF", "ASL", "TAX",
	    BOTH("0", ROW0("0")), BOTH("512", ROW0("2")),
	    BOTH("1024", ROW1("0")), BOTH("1536", ROW1("2")),
	    "LDA z_n", "XBA", "AND #$00FF", "ASL", "TAX",
	    BOTH("0", ROW2("0")), BOTH("512", ROW2("2")),
	    BOTH("1024", ROW3("0")), BOTH("1536", ROW3("2")),
	    "LDX z_x", "INY", "INY", "INY", "INY", "BRL @v_next");
	__asm("@v_eight", "STX z_x", "LDA in+9,X", "STA z_n",
	    QUARTER("1", "2", ROW0("0"), ROW1("0")),
	    QUARTER("3", "4", ROW0("2"), ROW1("2")));
	__asm(QUARTER("5", "6", ROW2("0"), ROW3("0")),
	    QUARTER("7", "8", ROW2("2"), ROW3("2")),
	    "LDA z_x", "CLC", "ADC #11", "TAX",
	    "INY", "INY", "INY", "INY", "BRL @v_next",
	    "@v_raw", RAW("1", ROW0("0")), RAW("3", ROW0("2")),
	    RAW("5", ROW1("0")), RAW("7", ROW1("2")), RAW("9", ROW2("0")),
	    RAW("11", ROW2("2")), RAW("13", ROW3("0")), RAW("15", ROW3("2")),
	    "TXA", "CLC", "ADC #17", "TAX",
	    "INY", "INY", "INY", "INY", "BRL @v_next",
	    "@v_done");
}

#define DOT(n)	"LDA out+" n ",X", "STAL $E0C0B2"

/* n dots, a multiple of 4, from out[at] to the card's stream, sixteen to a
 * turn while there are so many. */
void send(at, n)
int at, n;
{
	z_x = at;
	z_t = at + (n & ~15);
	z_end = at + n;
	__asm("LDX z_x", "CPX z_t", "BCS @s_rest",
	    "@s_turn", "SEP #$20",
	    DOT("0"), DOT("1"), DOT("2"), DOT("3"),
	    DOT("4"), DOT("5"), DOT("6"), DOT("7"),
	    DOT("8"), DOT("9"), DOT("10"), DOT("11"),
	    DOT("12"), DOT("13"), DOT("14"), DOT("15"),
	    "REP #$20", "TXA", "CLC", "ADC #16", "TAX", "CPX z_t", "BCC @s_turn",
	    "@s_rest", "CPX z_end", "BCS @s_done", "SEP #$20",
	    "@s_one", "LDA out,X", "STAL $E0C0B2", "INX", "CPX z_end", "BCC @s_one",
	    "REP #$20", "@s_done");
}

struct file *named(name)
char *name;
{
	struct file *f;

	for (f = files; strcmp(f->name, name) != 0; f++)
		;
	return f;
}

/* Begin a picture on page p: step() does the rest.  Returns 0, or 'e'. */
int start(name, p)
char *name;
int p;
{
	static int h[512];

	cur = named(name);
	pos = 0;
	if (get((unsigned char *)h, 1024) != 0)
		return 'e';
	pw = h[2];
	ph = h[3];
	px = h[4];
	py = h[5];
	if (memcmp(h, "FGXP", 4) != 0 || pw < 4 || pw > STRIDE || (pw & 3) ||
	    ph < 4 || ph > 720 || (ph & 3) || px < 0 || px > STRIDE - pw ||
	    py < 0 || py > 720 - ph) {
		sprintf(missing, "%s.pic is not a picture", name);
		return 'e';
	}
	strncpy(caption, (char *)h + 16, sizeof(caption) - 1);
	memcpy(palette, (char *)h + 512, 512);
	page = p;
	row = 0;
	return 0;
}

/* The next strip.  Returns 1; 0 when the picture is all there; or 'e'. */
int draw()
{
	int n, at;
	long to;

	if (get((unsigned char *)&n, 2) != 0 || n < 2 || n > sizeof(in) - 2 ||
	    get(in, n) != 0)
		return 'e';
	glide();
	unpack();
	glide();
	to = (long)(py + row) * STRIDE + px;
	for (at = 0; at < sizeof(out); at += n, to += STRIDE) {
		card_wr(3, (int)to & 0xFF);
		card_wr(4, (int)(to >> 8) & 0xFF);
		card_wr(6, (int)(to >> 16) & 0x0F);
		n = pw == STRIDE ? sizeof(out) : STRIDE;	/* whole rows run on */
		send(at, pw == STRIDE ? n : pw);
	}
	if ((row += 4) < ph)
		return 1;
	card_wait();
	cur = 0;
	return 0;
}

/* A few: as many as may be between two looks at the keyboard. */
int step()
{
	int n, going;

	going = cur != 0;
	for (n = 0; n < 4 && going == 1; n++)
		going = draw();
	return going;
}

void empty(p)
int p;
{
	card_blit(p ? CB_FILL | CB_TO1 : CB_FILL, 0, 0, 1280, 720, 0, 0, 0);
	card_wait();
}

/* Page s is shown and p is drawn on. */
void pages(s, p)
int s, p;
{
	shown = s;
	card_mode(CARD_1280 | (s ? CARD_PAGE1 : 0) | (p ? CARD_DRAW1 : 0));
}

/* A scene's end: a key that asks for it, or its time. */
int over(k, until)
int k;
long until;
{
	if (k == ' ' || k == 'q')
		return k;
	if (until && ticks() > until)
		return ' ';
	return lost ? 'r' : 0;
}

/* ---- the desktop ---- */

#define BAR	24
int wx, wy, ww, wh;			/* the window that moves */

void window(x, y, w, h, page, bar)
int x, y, w, h, page, bar;
{
	int op = CB_FILL | page;

	card_blit(op, x, y, w, h, 0, 0, BLACK);
	card_blit(op, x + 2, y + 2, w - 4, BAR - 2, 0, 0, bar);
	card_blit(op, x + 2, y + BAR + 2, w - 4, h - BAR - 4, 0, 0, WHITE);
	card_blit(op, x + 8, y + 7, 12, 12, 0, 0, WHITE);
	card_blit(op, x + 10, y + 9, 8, 8, 0, 0, bar);
}

/* What is in it: the 216 colors of the cube, in six squares. */
void swatches(x, y)
int x, y;
{
	int r, g, b;

	for (r = 0; r < 6; r++)
		for (g = 0; g < 6; g++)
			for (b = 0; b < 6; b++)
				card_fill(x + 20 + r % 3 * 148 + g * 24,
				    y + BAR + 16 + r / 3 * 112 + b * 17, 23, 16, RGB(r, g, b));
}

void desktop(page)
int page;
{
	int n, h, op = CB_FILL | page;

	for (n = 0; n < 45; n++)
		card_blit(op, 0, n * 16, 1280, 16, 0, 0,
		    RGB(0, 1 + n / 23, 2 + (n + 8) / 20));
	for (n = 0; n < 64; n++)		/* a faint weave */
		card_blit(op, n * 20, 0, 1, 720, 0, 0, RGB(0,1,2));
	card_blit(op, 0, 0, 1280, 17, 0, 0, GRAY(21));
	card_blit(op, 0, 17, 1280, 1, 0, 0, BLACK);
	window(64, 92, 520, 340, page, RGB(5,2,0));
	window(160, 476, 400, 180, page, RGB(0,3,1));
	for (n = 0; n < 32; n++)
	{
		h = 12 + rnd(116);
		card_blit(op, 184 + n * 11, 644 - h, 9, h, 0, 0, RGB(5 - n / 7, n / 7, 2 + (n & 3)));
	}
	for (n = 0; n < 6; n++)			/* a dock */
		card_blit(op, 420 + n * 76, 672, 48, 40, 0, 0, RGB(5 - n, n, (n * 2) % 6));
}

/* The desktop where the window was and is not now. */
void uncover(x, y)
int x, y;
{
	if (x < wx)
		card_blit(CB_COPY | CB_FROM1, x, y, wx - x, wh, x, y, 0);
	if (x > wx)
		card_blit(CB_COPY | CB_FROM1, wx + ww, y, x - wx, wh, wx + ww, y, 0);
	if (y < wy)
		card_blit(CB_COPY | CB_FROM1, x, y, ww, wy - y, x, y, 0);
	if (y > wy)
		card_blit(CB_COPY | CB_FROM1, x, wy + wh, ww, y - wy, x, wy + wh, 0);
}

void labels()
{
	card_textover();
	card_text(2, 0, BLACK, GRAY(21), CF_CLEAR, "FGX    File    Edit    View    Window");
	card_text(132, 0, BLACK, GRAY(21), CF_CLEAR, "1280 x 720, 256 colors");
	card_text(12, 6, WHITE, 0, CF_CLEAR, "Read me");
	card_text(10, 9, BLACK, 0, CF_CLEAR, "This is a 1280x720 page, a byte to a dot.");
	card_text(10, 11, BLACK, 0, CF_CLEAR, "The card's blitter drew the desktop and");
	card_text(10, 12, BLACK, 0, CF_CLEAR, "draws the window that moves.  What it");
	card_text(10, 13, BLACK, 0, CF_CLEAR, "uncovers is copied from the page behind.");
	card_text(10, 15, BLACK, 0, CF_CLEAR, "The words are the console's 160x45 cells,");
	card_text(10, 16, BLACK, 0, CF_CLEAR, "laid over it.");
	card_text(10, 20, RGB(4,0,0), 0, CF_CLEAR, "space next   q quit   mouse points");
	card_text(24, 30, WHITE, 0, CF_CLEAR, "Bars");
}

/* The window that moves, to (x, y): as it is shown, moved, and then what it
 * left, from the copy of the desktop on page 1. */
void carry(x, y)
int x, y;
{
	int ox = wx, oy = wy;

	if (x == ox && y == oy)
		return;
	wx = x;
	wy = y;
	card_blit(CB_COPY, wx, wy, ww, wh, ox, oy, 0);
	uncover(ox, oy);
}

/* It is taken by its bar and carried about, by the program or by the mouse.
 * It keeps right of left and below top. */
int drag(left, top, until)
int left, top;
long until;
{
	int k, dx, dy, hold, held, gx, gy;

	dx = 6;
	dy = 3;
	hold = held = 0;
	for (;;) {
		if (taken) {
			hold = 0;
			if (!button)
				held = 0;
			else if (!held) {		/* just pressed: where? */
				gx = mx - wx;
				gy = my - wy;
				held = gx >= 0 && gx < ww && gy >= 0 && gy < 24 ?
				    1 : -1;
			}
			ctl = held > 0 ? 3 : 1;
			if (held > 0)
				carry(clamp(mx - gx, left, 1280 - ww - 8),
				    clamp(my - gy, top, 660 - wh));
		} else if (!hold) {		/* go and take it */
			tx = wx + 200;
			ty = wy + 8;
			ctl = 1;
			if (mx == tx && my == ty)
				hold = 1;
		} else if (hold++ < 200) {
			ctl = 3;
			if (wx + dx < left || wx + dx > 1280 - ww - 8)
				dx = -dx;
			if (wy + dy < top || wy + dy > 660 - wh)
				dy = -dy;
			carry(wx + dx, wy + dy);
			at(wx + 200, wy + 8);
		} else
			hold = 0;
		card_wait();
		card_vblank();
		if ((k = over(point(), until)) != 0)
			return k;
	}
}

/* The desktop the blitter draws, in the console's colors. */
int drawn(each)
int each;
{
	ctl = 1;
	cur = 0;
	empty(1);
	pages(1, 0);				/* nothing half drawn is seen */
	card_textover();
	card_palette(0);
	wx = 640;
	wy = 160;
	ww = 480;
	wh = 272;
	desktop(0);
	window(wx, wy, ww, wh, 0, RGB(2,0,4));
	swatches(wx, wy);
	card_wait();
	pages(0, 0);
	desktop(CB_TO1);
	labels();
	return drag(600, 48, each ? ticks() + each * 60L : 0L);
}

/* ---- the scenes ---- */

/* The pointer, off to somewhere else now and then. */
int wander()
{
	static long next;

	if (!taken && ticks() > next) {
		next = ticks() + 90L;
		tx = 100 + rnd(1080);
		ty = 60 + rnd(600);
	}
	return point();
}

struct scene {
	char *name, *win;		/* a picture, and a window to drag */
} scenes[] = {
	{ "sunset", 0 }, { "cliffs", 0 }, { "spring", 0 }, { "wzo", 0 },
	{ "night", "nightwin" }, { "day", "daywin" }, { 0, 0 }
};
#define SCENES	7

int ahead = -1;				/* the scene on the page not shown */

/* Read a piece of some picture not yet in memory, if there is memory to spare.
 * Returns 0 when there is nothing to do. */
int hoard()
{
	int n;

	for (n = 0; n < NFILES; n++)
		if (!files[n].all)
			return more(&files[n], 0) == 1;
	return 0;
}

/* The rest of the picture begun, while the pointer goes about. */
int finish()
{
	int k, going;

	while ((going = step()) == 1)
		if ((k = over(wander(), 0L)) != 0)
			return k;
	return going;
}

/* Show a picture, at once if it is there already; then draw the next one on the
 * other page, and read the rest.  Or drag its window. */
int show(n, each)
int n, each;
{
	int k, going;
	long until;
	struct scene *s = &scenes[n];

	ctl = 1;
	if (ahead != n) {
		empty(!shown);
		if ((k = start(s->name, !shown)) != 0)
			return k;
	}
	ahead = -1;
	card_vblank();
	memcpy(card_buf, palette, 512);
	card_palette(1);
	pages(page, page);
	card_textover();
	if (!s->win) {
		card_text(0, 44, 15, BLACK, CF_PLAIN, caption);
		card_text(137, 44, 15, BLACK, CF_PLAIN, " space next   q quit ");
	}
	if ((k = finish()) != 0)
		return k;
	if (s->win) {
		card_blit(shown ? CB_COPY | CB_FROM1 : CB_COPY | CB_TO1,
		    0, 0, 1280, 720, 0, 0, 0);
		card_wait();
		pages(0, 0);
		if ((k = start(s->win, 0)) != 0 || (k = finish()) != 0)
			return k;
		wx = px;
		wy = py;
		ww = pw;
		wh = ph;
		return drag(300, 30, each ? ticks() + each * 60L : 0L);
	}
	going = 0;
	if (scenes[n + 1].name) {
		empty(!shown);
		if ((k = start(scenes[n + 1].name, !shown)) != 0)
			return k;
		ahead = n + 1;
		pages(shown, !shown);
		going = 1;
	}
	until = each ? ticks() + each * 60L : 0L;
	for (;;) {
		if (going && (going = step()) == 'e')
			return 'e';
		if (!going && !hoard())
			card_vblank();
		if ((k = over(wander(), until)) != 0)
			return k;
	}
}

int main(argc, argv)
int argc;
char **argv;
{
	int each, scene, k;

	each = 0;
	scene = 1;
	if (argc > 2 && strcmp(argv[1], "-t") == 0) {
		each = atoi(argv[2]);
		argc -= 2;
		argv += 2;
	}
	if (argc == 2)
		scene = atoi(argv[1]);
	if (argc > 2 || scene < 1 || scene > SCENES) {
		fprintf(stderr, "usage: cardshow [-t seconds] [1-%d]\n", SCENES);
		return 1;
	}
	if ((k = card_show(LIB "day.pic")) < 0)
		return 1;
	close(k);
	if (card_open("cardshow") < 0)
		return 1;
	for (k = 0; k < 4 * 256; k++)
		wide[k] = (k >> (k >> 8) * 2 & 1 ? 0xFF : 0) |
		    (k >> (k >> 8) * 2 & 2 ? 0xFF00 : 0);
	shape(0, arrow);
	shape(1, hand);
	if ((mouse = open("/dev/mouse", O_RDONLY)) >= 0) {
		k = 1;
		ioctl(mouse, FIONBIO, &k);
	}
	lost = 1;
	for (;;) {
		taken = 0;
		if (lost) {
			lost = 0;
			ahead = -1;
			pages(0, 0);
			card_textover();
			empty(0);
		}
		k = scene == SCENES ? drawn(each) : show(scene - 1, each);
		if (k == 'q' || k == 'e')
			break;
		if (k == 'r')
			continue;
		if (each && scene == SCENES)
			break;			/* all shown */
		scene = scene % SCENES + 1;
	}
	card_close();
	if (k == 'e') {
		fprintf(stderr, "cardshow: %s\n", missing);
		return 1;
	}
	return 0;
}
