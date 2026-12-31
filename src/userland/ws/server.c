/* windowserver -- windows on the A2FPGA card, for the programs that ask.
 *
 * FGX-Provenance: none.  Original FGX code.
 *
 * Page 0 of the card is the screen.  Page 1 holds the letters, in its last 96
 * rows, and while a window is dragged the screen without that window in the
 * rest.  Everything is drawn through a list of boxes, the part of a window that
 * can be seen, so nothing is drawn where it does not belong.
 *
 * What a program draws goes to a picture of its window, which is in the card's
 * memory too, whole whether it can be seen or not, and from there to the screen.
 * So a window that comes out from behind another is copied, and its program knows
 * nothing of it.  One for whose picture there is no room, or with a card that has
 * no movable page, is drawn on the screen, and its program is asked again for what
 * was covered.
 */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <errno.h>
#include <fcntl.h>
#include <signal.h>
#include <unistd.h>
#include <sgtty.h>
#include <sys/types.h>
#include <sys/ioctl.h>
#include <sys/resource.h>
#include <sys/socket.h>
#include <sys/stat.h>
#include <sys/sysctl.h>
#include <sys/time.h>
#include <sys/un.h>
#include <machine/vuid_event.h>
#include <fgx.h>
#include "../card/card.h"
#define WS_SERVER
#include "ws.h"
#include "tint.h"

#define NWIN	24
#define NCL	12
#define NBOX	32
#define TITLE	22			/* the bar, inside its black edge */
#define FOOT	8			/* and the one to size it by */
#define FONTY	624			/* page 1: the letters from here down */
#define C_DESK	RGB(1,1,2)
#define INBUF	2048
#define T_SHADE	1			/* the shadows' tiles, 64 by 16 and by 64 */
#define NSHADE	96			/* the most sprites they take */

struct box { int l, t, r, b; };

struct win {
	int cl, id, flags;		/* cl < 0: the server's, a menu */
	int x, y, w, h;			/* its content */
	char title[32];
	struct box vis[NBOX], bak[NBOX];	/* seen; and were the dragged one away */
	int nvis, nbak;
	struct box clip;		/* WS_CLIP */
	struct box dmg;			/* to be drawn by its program */
	int dirty;
	int row, col;			/* where its picture is; row < 0: it has none */
	struct box fresh;		/* what of that the screen has not yet */
	int item, up;			/* a menu's: its first line, and the line lit */
	int glass;			/* a menu that what is under it shows through */
	struct win *twin;		/* a tile's window, and that window's tile */
	int slot;			/* a tile's place, from the left */
};

struct client {
	int fd;
	int n;				/* bytes at in */
	int more;			/* some of them are a request put off */
	char *in;
	char *menu;
};

struct win wins[NWIN], *order[NWIN], *focus, *drag, *grab, *pull;
int pw, ph;				/* the size it is pulled to */
int nord;
struct win *menus[4];			/* the program's, and those opened from it */
int nmenus;
struct client cls[NCL];
struct box screen = { 0, 0, 1280, 720 };

struct box *rg;				/* where drawing goes: boxes, */
int nrg, pg;				/*   the page, */
struct box cl;				/*   and within this */

struct box desk[NBOX * 2], deskbak[NBOX * 2];
int ndesk, ndeskbak;
int stale;				/* the lists are of before the drag's last step */

unsigned char width[2][95];
int startx[2][96];
int inks[2 * WS_NINK];			/* the logo's colors: an index and a color each */
int mouse = -1, mx = 640, my = 360, button, gx, gy;
long clicked;				/* when, and how many */
int clicks, cx, cy;
int leader = -1;			/* the first with a menu, or a window that takes keys:
					 * its end is ours */
int listener, quitting;
int hand = -1;				/* the program that plays the mouse */
int turn;				/* the one last heard in a drag, */
long served;				/*   and when */
long carried;				/* when the dragged window last moved */
char *scrap;				/* what was cut last: a WE_PASTE */
int soft;				/* round corners, shadows and glass */
int shaded;				/* the shadows are as the windows were */

#define max(a, b) ((a) > (b) ? (a) : (b))
#define min(a, b) ((a) < (b) ? (a) : (b))

/* ---- boxes ---- */

void setbox(struct box *b, int l, int t, int r, int bot)
{
	b->l = l;
	b->t = t;
	b->r = r;
	b->b = bot;
}

void shift(struct box *b, int dx, int dy)
{
	setbox(b, b->l + dx, b->t + dy, b->r + dx, b->b + dy);
}

/* What a and b share, in o; 0 if nothing. */
int meet(struct box *a, struct box *b, struct box *o)
{
	o->l = max(a->l, b->l);
	o->t = max(a->t, b->t);
	o->r = min(a->r, b->r);
	o->b = min(a->b, b->b);
	return o->l < o->r && o->t < o->b;
}

/* The n boxes at v less c; room for lim.  What does not fit is not drawn. */
int cut(struct box *v, int n, int lim, struct box *c)
{
	struct box a, m;
	int i;

	for (i = 0; i < n; i++) {
		if (!meet(&v[i], c, &m))
			continue;
		a = v[i];
		v[i--] = v[--n];
		if (a.t < m.t && n < lim)
			setbox(&v[n++], a.l, a.t, a.r, m.t);
		if (m.b < a.b && n < lim)
			setbox(&v[n++], a.l, m.b, a.r, a.b);
		if (a.l < m.l && n < lim)
			setbox(&v[n++], a.l, m.t, m.l, m.b);
		if (m.r < a.r && n < lim)
			setbox(&v[n++], m.r, m.t, a.r, m.b);
	}
	return n;
}

void frame(struct win *w, struct box *b)
{
	if (w->flags & WF_BARE)
		setbox(b, w->x, w->y, w->x + w->w, w->y + w->h);
	else
		setbox(b, w->x - 1, w->y - TITLE - 1, w->x + w->w + 1,
		    w->y + w->h + 1 + (w->flags & WF_SIZE ? FOOT : 0));
}

/* The parts of a window's frame: one, or with round corners four, each lower
 * and wider.  Returns 0 after the last.  One that is dragged moves whole: see
 * corners(). */
int shape(struct win *w, int n, struct box *b)
{
	static char in[4] = { 4, 2, 1, 0 }, from[5] = { 0, 1, 2, 4, 0 };
	int t;

	frame(w, b);
	if (!soft || w == drag || (w->flags & WF_BARE))
		return n == 0;
	if (n > 3)
		return 0;
	t = b->t;
	b->t = t + from[n];
	if (n < 3)
		b->b = t + from[n + 1];
	b->l += in[n];
	b->r -= in[n];
	return 1;
}

int cutwin(struct box *v, int n, int lim, struct win *w)
{
	struct box f;
	int k;

	/* The last part is most of it, and what it leaves is soon gone through. */
	for (k = soft && w != drag && !(w->flags & WF_BARE) ? 3 : 0; k >= 0 && n; k--) {
		shape(w, k, &f);
		n = cut(v, n, lim, &f);
	}
	return n;
}

/* ---- drawing, through rg and cl ---- */

void fill(int x, int y, int w, int h, int c)
{
	struct box a, o, p;
	int i;

	setbox(&a, x, y, x + w, y + h);
	if (!meet(&a, &cl, &p))
		return;
	for (i = 0; i < nrg; i++)
		if (meet(&p, &rg[i], &o))
			card_blit(pg ? CB_FILL | CB_TO1 : CB_FILL, o.l, o.t,
			    o.r - o.l, o.b - o.t, 0, 0, c);
}

/* What page 1 has at the same place: for glass, what was here, tinted. */
void under1(int x, int y, int w, int h)
{
	struct box a, o, p;
	int i;

	setbox(&a, x, y, x + w, y + h);
	if (meet(&a, &cl, &p))
		for (i = 0; i < nrg; i++)
			if (meet(&p, &rg[i], &o))
				card_blit(CB_COPY | CB_FROM1, o.l, o.t, o.r - o.l, o.b - o.t, o.l, o.t, 0);
}

/* The part in o of the terminal's letter c at x. */
void part(int op, int x, struct box *o, int c, int sy, int key)
{
	int l = max(x, o->l), r = min(x + 8, o->r);

	card_blit(op, l, o->t, r - l, o->b - o->t, (c << 3) + l - x, sy, key);
}

/* Letters from a strip of page 1, with the color `key' let through if there is
 * one.  Letter n is at sx[n], or for the terminal's at 8 * n. */
void glyphs(int x, int y, int font, int strip, int key, unsigned char *s, int n)
{
	struct box a, p, o;
	int i, k, c, w, at, dx, sx, l, r, *sp;
	unsigned char *wp;
	int op;

	op = (key ? CB_COPYKEY : CB_COPY) | CB_FROM1 | (pg ? CB_TO1 : 0);
	strip = FONTY + strip * 16;
	wp = width[F_ISBOLD(font)];
	sp = startx[F_ISBOLD(font)];
	setbox(&a, x, y, 1280, y + 16);
	if (!meet(&a, &cl, &p))
		return;
	for (i = 0; i < nrg; i++) {
		if (!meet(&p, &rg[i], &o))
			continue;
		at = x;
		if (font == F_TERM) {		/* those that are whole, as a line */
			k = o.l > x ? (o.l - x + 7) >> 3 : 0;
			l = min((o.r - x) >> 3, n);
			if (k < l)
				card_letters(op, x + k * 8, o.t, o.b - o.t, strip + o.t - y, key, s + k, l - k);
			else
				l = k;
			if (k > 0 && k <= n && x + k * 8 > o.l)
				part(op, x + k * 8 - 8, &o, s[k - 1], strip + o.t - y, key);
			if (l < n && x + l * 8 < o.r)
				part(op, x + l * 8, &o, s[l], strip + o.t - y, key);
			continue;
		}
		for (k = 0; k < n && at < o.r; k++, at += w) {
			c = s[k];
			if (c < ' ' || c > '~')
				c = ' ';
			w = wp[c - ' '];
			sx = F_X(font) + sp[c - ' '];
			if (at + w <= o.l)
				continue;
			l = max(at, o.l);
			r = min(at + w, o.r);
			card_blit(op, l, o.t, r - l, o.b - o.t, sx + l - at,
			    strip + o.t - y, key);
		}
	}
}

void text(int x, int y, int font, int color, unsigned char *s, int n)
{
	int fg, bg, i;

	if (font != F_TERM) {
		glyphs(x, y, font, F_STRIP(font), 0, s, n);
		return;
	}
	fg = color & 255;
	bg = (color >> 8) & 255;
	/* Blanks at the end are one fill. */
	for (i = n; i > 0 && s[i - 1] == ' '; i--)
		;
	if (n - i > 2) {
		fill(x + i * 8, y, (n - i) * 8, 16, bg);
		n = i;
	}
	if (n == 0)
		return;
	if (bg == C_WHITE && fg == C_BLACK)
		glyphs(x, y, F_TERM, 0, 0, s, n);
	else if (bg == C_BLACK && fg == C_WHITE)
		glyphs(x, y, F_TERM, 1, 0, s, n);
	else if (bg == C_WHITE) {	/* the color, through holes */
		fill(x, y, n * 8, 16, fg);
		glyphs(x, y, F_TERM, 2, 1, s, n);
	} else if (bg == C_BLACK) {
		fill(x, y, n * 8, 16, fg);
		glyphs(x, y, F_TERM, 1, C_WHITE, s, n);
	} else {
		fill(x, y, n * 8, 16, bg);
		if (fg == C_BLACK)
			glyphs(x, y, F_TERM, 0, C_WHITE, s, n);
		else
			glyphs(x, y, F_TERM, 1, C_BLACK, s, n);
	}
}

int textw(int font, char *s)
{
	int w = 0;

	for (; *s; s++)
		if (*s >= ' ' && *s <= '~')
			w += width[F_ISBOLD(font)][*s - ' '];
	return w;
}

void bevel(int x, int y, int w, int h, int down)
{
	fill(x, y, w, 1, down ? C_DARK : C_WHITE);
	fill(x, y, 1, h, down ? C_DARK : C_WHITE);
	fill(x, y + h - 1, w, 1, down ? C_WHITE : C_DARK);
	fill(x + w - 1, y, 1, h, down ? C_WHITE : C_DARK);
}

void drawpage(int p)
{
	card_wait();
	card_mode(CARD_1280 | (p ? CARD_DRAW1 : 0));
}

void bits(int x, int y, int w, int h, unsigned char *s)
{
	struct box a, o, p;
	int i, k, n;

	setbox(&a, x, y, x + w, y + h);
	if (!meet(&a, &cl, &p))
		return;
	drawpage(pg);
	if (y < 0)				/* a picture: CB_MOVABLE is in it */
		card_target(CT_MOVABLE);
	for (i = 0; i < nrg; i++)
		if (meet(&p, &rg[i], &o))
			for (k = o.t; k < o.b; k++) {
				n = o.r - o.l;
				memcpy((char *)card_buf, (char *)s + (k - y) * w + o.l - x, n);
				card_stream((long)(k & ~CB_MOVABLE) * 1280 + o.l, n);
			}
	if (y < 0) {
		card_wait();
		card_target(CT_PAGE);
	}
	if (pg)
		drawpage(0);
	else
		card_wait();
}

/* ---- which parts of what can be seen ---- */

int seen(struct win *w, struct box *v, int skip)
{
	struct box f;
	int i, n;

	for (i = n = 0; shape(w, i, &f); i++)
		n += meet(&f, &screen, &v[n]);
	for (i = 0; i < nord && order[i] != w && n; i++)
		if (!skip || order[i] != drag)
			n = cutwin(v, n, NBOX, order[i]);
	return n;
}

void restack(void)
{
	int i;

	shaded = 0;
	ndesk = 1;
	desk[0] = screen;
	for (i = 0; i < nord; i++) {
		order[i]->nvis = seen(order[i], order[i]->vis, 0);
		ndesk = cutwin(desk, ndesk, NBOX * 2, order[i]);
	}
	if (drag) {
		ndeskbak = 1;
		deskbak[0] = screen;
		for (i = 0; i < nord; i++) {
			if (order[i] == drag)
				continue;
			order[i]->nbak = seen(order[i], order[i]->bak, 1);
			ndeskbak = cutwin(deskbak, ndeskbak, NBOX * 2, order[i]);
		}
	}
	stale = 0;
}

/* ---- shadows ---- */

/* They are sprites, over the page, so nothing is drawn again where one was, and
 * none is cast on a window by one behind it: only the front window has one, and
 * the menus that are open, and no piece of it lies on what is always on top.
 *
 * A dot of a shadow is black or it is not, fewer of them the farther out.  The
 * tiles: 4 across for the lower edge, 4 down for the right one, and the corners
 * at the lower right, upper right and lower left. */
unsigned char shades[NSHADE * 8];
int nshade, lastshade;
int allshade;				/* no piece of them was left out */

void shadetiles(void)
{
	static char dots[4][4] = { { 0, 8, 2, 10 }, { 12, 4, 14, 6 }, { 3, 11, 1, 9 }, { 15, 7, 13, 5 } };
	int t, x, y, d, e;

	card_target(CT_TILES);
	for (t = 0; t < 11; t++) {
		for (y = 0; y < 16; y++)
			for (x = 0; x < 16; x++) {
				d = t < 4 ? y : x;		/* how far out */
				if (t == 8)
					d = min(x + y, 16);
				e = t == 9 ? 15 - y : t == 10 ? 15 - x : 0;
				d = 10 - d + (d >> 2) - (e >> 1) - (e >> 2);
				card_buf[y << 4 | x] = dots[y & 3][x & 3] < d ? C_BLACK : 0;
			}
		card_stream((long)(T_SHADE + t) << 8, 256);
	}
	card_target(CT_PAGE);
}

/* n bytes of shades to the sprite table: two to a store, through the card's wide
 * port, 64 with interrupts off. */
int sh_n, sh_x, sh_y, sh_o;

void shadeput(int n)
{
	if (card_off)
		return;
	while (card_rd(14) & 0x04)		/* the last ones are being taken */
		;
	sh_o = 0;
	while (n > 0) {
		sh_n = sh_o + (n > 64 ? 64 : n);
		sh_x = CR_TABLE + 0x4000 + sh_o;
		__asm("PHP", "SEI", "SEP #$20", "MX %10",
		    "LDA sh_x", "STAL $E0C0B7", "LDA sh_x+1", "STAL $E0C0BC",
		    "REP #$20", "MX %00", "LDX sh_o",
		    "@sp", "LDA shades,X", "STAL $E0C0BC", "LDA shades+2,X", "STAL $E0C0BC",
		    "LDA shades+4,X", "STAL $E0C0BC", "LDA shades+6,X", "STAL $E0C0BC",
		    "TXA", "CLC", "ADC #8", "TAX", "CPX sh_n", "BCC @sp",
		    "SEP #$20", "LDA #0", "STAL $E0C0B7", "PLP", "MX %00");
		sh_o = sh_n;
		n -= 64;
	}
	card_reg(CR_SPRITES, 0);
}

/* A piece of so many tiles by so many, unless it would lie on order[0] to n. */
void shade(int x, int y, int tile, int size, int n)
{
	struct box a, f, o;
	unsigned char *p;

	setbox(&a, x, y, x + ((size & 3) + 1) * 16, y + ((size >> 2) + 1) * 16);
	while (--n >= 0)
		if ((order[n]->flags & WF_TOP) && (frame(order[n], &f), meet(&a, &f, &o))) {
			allshade = 0;
			return;
		}
	if (nshade == NSHADE || a.t >= 720 || a.l >= 1280) {
		allshade = 0;
		return;
	}
	p = &shades[nshade++ * 8];
	((int *)p)[0] = x;
	((int *)p)[1] = y;
	p[4] = T_SHADE + tile;
	p[5] = 0x80;
	p[6] = size;
	p[7] = 0;
}

void shadows(void)
{
	struct box f;
	int i, x, y;

	shaded = allshade = 1;
	nshade = 0;
	for (i = 0; i < nord; i++) {
		if (order[i]->flags & WF_TOP) {
			if (nmenus < 2 || order[i] == menus[0] || order[i]->cl >= 0)
				continue;
		} else if (order[i]->flags & WF_BARE)
			continue;
		frame(order[i], &f);
		shade(f.r, f.t + 8, 9, 0, i);
		for (y = f.t + 24; y + 64 <= f.b; y += 64)
			shade(f.r, y, 4, 12, i);
		for (; y < f.b; y += 16)
			shade(f.r, min(y, f.b - 16), 4, 0, i);
		shade(f.r, f.b, 8, 0, i);
		/* A line shows 40 tiles of sprites: a wide window's ends early. */
		y = max(f.l + 24, f.r - 37 * 16);
		for (x = f.r - 64; x >= y; x -= 64)
			shade(x, f.b, 0, 3, i);
		for (x += 48; x >= y; x -= 16)
			shade(x, f.b, 0, 0, i);
		shade(x, f.b, 10, 0, i);
		if (!(order[i]->flags & WF_TOP))
			break;
	}
	x = max(nshade, lastshade) * 8;
	if (x == 0)
		return;
	memset((char *)shades + nshade * 8, 0, x - nshade * 8);
	lastshade = nshade;
	shadeput(x);
}

/* The dragged window's shadow goes along as it is, if nothing is to be left out
 * where it is now either. */
void shadego(struct win *w, int dx, int dy)
{
	struct box a, f, o;
	int i;

	frame(w, &a);
	a.r += 16;
	a.b += 16;
	for (i = 0; i < nord && allshade; i++)
		if ((order[i]->flags & WF_TOP) && (frame(order[i], &f), meet(&a, &f, &o)))
			allshade = 0;
	if (!allshade || a.b >= 720 || a.r >= 1280 || nmenus > 1) {
		shadows();
		return;
	}
	if (nshade == 0)
		return;
	sh_x = dx;
	sh_y = dy;
	sh_n = nshade * 8;
	__asm("LDX #0", "@sg", "LDA shades,X", "CLC", "ADC sh_x", "STA shades,X",
	    "LDA shades+2,X", "CLC", "ADC sh_y", "STA shades+2,X",
	    "TXA", "CLC", "ADC #8", "TAX", "CPX sh_n", "BCC @sg");
	shadeput(sh_n);
}

/* Each way that w is drawn: 0 the screen, 1 the page behind a drag. */
int way(struct win *w, int n)
{
	if (stale)
		restack();
	if (w->cl >= 0 && w->twin)		/* it is only a tile now */
		return 0;
	if (n == 0) {
		rg = w->vis;
		nrg = w->nvis;
		pg = 0;
		return 1;
	}
	if (n > 1 || !drag || w == drag)
		return 0;
	rg = w->bak;
	nrg = w->nbak;
	pg = 1;
	cl.b = min(cl.b, FONTY);		/* the letters are below */
	return 1;
}

/* ---- the windows' pictures ---- */

/* The room: three stretches of the card's memory that nothing at 1280x720 uses, in
 * rows of 1280.  They are numbered with gaps, so that a stretch begins at a multiple
 * of 128: that many rows are 5 times the 32K that a movable page can be moved by. */
struct room { int first, rows, unit; } rooms[] = {
	{ 0, 2969, 116 }, { 3072, 537, 235 }, { 3712, 486, 13 }
};
#define NROOM	3
int pictures;				/* the card has a movable page */
int placed = -1;			/* where it is */
struct win *news;			/* something of its picture is fresh */
int ox, oy;				/* where a program's (0, 0) is */
struct box whole;

/* The movable page to where w's picture is, which then is at (ox, oy). */
void picture(struct win *w)
{
	struct room *r = &rooms[NROOM - 1];
	int n;

	while (w->row < r->first)
		r--;
	n = r->unit + ((w->row - r->first) >> 7) * 5;
	if (n != placed) {			/* a blit that is under way has its own */
		placed = card_buf[0] = card_buf[1] = n;
		card_regs(CR_PLACES, 2);
	}
	ox = w->col;
	oy = CB_MOVABLE | w->row & 127;
}

/* Is there room for w's picture at this place? */
int fits(struct win *w, int row, int col)
{
	struct win *p;
	int i;

	for (i = NROOM - 1; row < rooms[i].first; i--)
		;
	if (col + w->w > 1280 || row + w->h > rooms[i].first + rooms[i].rows || (row & 127) + w->h > 819)
		return 0;
	for (p = wins; p < &wins[NWIN]; p++)
		if (p != w && p->w && p->row >= 0 && row < p->row + p->h && p->row < row + w->h &&
		    col < p->col + p->w && p->col < col + w->w)
			return 0;
	w->row = row;
	w->col = col;
	return 1;
}

/* w's program is to draw all of it, on its ground. */
void afresh(struct win *w)
{
	picture(w);
	card_blit(CB_FILL, ox, oy, w->w, w->h, 0, 0, w->flags & WF_GRAY ? C_LIGHT : C_WHITE);
	w->dirty = 1;
	setbox(&w->dmg, w->x, w->y, w->x + w->w, w->y + w->h);
}

/* A picture for w, of the size it has now: beside another, below one, or the first. */
void newpicture(struct win *w)
{
	struct win *p;
	int i;

	w->row = -1;
	if (!pictures || w->cl < 0)
		return;
	for (p = wins; p < &wins[NWIN]; p++)
		if (p != w && p->w && p->row >= 0 && (fits(w, p->row, p->col + p->w) || fits(w, p->row + p->h, p->col)))
			break;
	for (i = 0; w->row < 0 && i < NROOM; i++)
		fits(w, rooms[i].first, 0);
	if (w->row >= 0)
		afresh(w);
}

/* Each way that what w's program draws goes: to its picture, or if it has none to
 * where it can be seen.  (ox, oy) is its corner there. */
int into(struct win *w, int n)
{
	if (n && w->row >= 0)
		return 0;
	if (w->row >= 0) {
		picture(w);
		pg = 0;
		nrg = 1;
		rg = &whole;
	} else {
		ox = w->x;
		oy = w->y;
	}
	setbox(&whole, ox, oy, ox + w->w, oy + w->h);
	setbox(&cl, ox + w->clip.l, oy + w->clip.t, ox + w->clip.r, oy + w->clip.b);
	return meet(&cl, &whole, &cl) && (w->row >= 0 || way(w, n));
}

/* What of w's picture is in cl goes where rg says. */
void copyout(struct win *w)
{
	struct box o;
	int i;

	picture(w);
	for (i = 0; i < nrg; i++)
		if (meet(&cl, &rg[i], &o))
			card_blit(pg ? CB_COPY | CB_TO1 : CB_COPY, o.l, o.t, o.r - o.l, o.b - o.t,
			    ox + o.l - w->x, oy + o.t - w->y, 0);
}

/* What is new in a picture goes to the screen, and to the page behind a drag. */
void show(void)
{
	struct win *w = news;
	struct box b;
	int n;

	news = 0;
	if (w == 0)
		return;
	setbox(&b, 0, 0, w->w, w->h);
	if (!meet(&b, &w->fresh, &b))
		return;
	shift(&b, w->x, w->y);
	for (n = 0; cl = b, way(w, n); n++)
		copyout(w);
}

/* A piece of w's picture is new. */
void drawn(struct win *w, int x, int y, int wide, int high)
{
	if (w->row < 0)
		return;
	if (w != news) {
		show();
		news = w;
		setbox(&w->fresh, x, y, x + wide, y + high);
		return;
	}
	w->fresh.l = min(w->fresh.l, x);
	w->fresh.t = min(w->fresh.t, y);
	w->fresh.r = max(w->fresh.r, x + wide);
	w->fresh.b = max(w->fresh.b, y + high);
}

/* ---- menus ---- */

char *menutext(void)
{
	int c = focus ? focus->cl : leader;

	if (c < 0 || cls[c].menu == 0)
		c = leader;
	return c < 0 || cls[c].menu == 0 ? "" : cls[c].menu;
}

char *line(int n)
{
	char *s = menutext();

	while (n-- > 0 && *s)
		if ((s = strchr(s, '\n')) == 0)
			return "";
		else
			s++;
	return s;
}

/* A menu's k-th item: its line, or -1.  Its first line is `first'. */
int entry(int first, int k)
{
	int d = *line(first), n;

	for (n = first; *line(n) && *line(n) >= d; n++)
		if (*line(n) == d && k-- == 0)
			return n;
	return -1;
}

/* The label of a line, at most 39 letters. */
char *label(int n)
{
	static char s[40];
	char *p = line(n) + 2;
	int i;

	for (i = 0; i < 39 && p[i] && p[i] != '\n'; i++)
		s[i] = p[i];
	s[i] = 0;
	return s;
}

void drawmenu(struct win *w)
{
	int k, n, y, lit;
	char *s;

	for (k = 0; (n = entry(w->item, k)) >= 0; k++) {
		y = w->y + k * 20;
		lit = n == w->up;
		s = label(n);
		if (w->glass && !lit) {
			under1(w->x, y, w->w, 20);
			glyphs(w->x + 7, y + 2, F_UIG, F_STRIP(F_UIG), C_LIGHT, (unsigned char *)s, strlen(s));
			if (line(n)[1] == ' ')
				glyphs(w->x + w->w - 14, y + 2, F_UIG, F_STRIP(F_UIG), C_LIGHT, (unsigned char *)">", 1);
			continue;
		}
		fill(w->x, y, w->w, 20, lit ? C_WHITE : C_LIGHT);
		if (!w->glass)
			bevel(w->x, y, w->w, 20, 0);
		text(w->x + 7, y + 2, lit ? F_UI : F_UIG, 0, (unsigned char *)s, strlen(s));
		if (line(n)[1] == ' ')
			text(w->x + w->w - 14, y + 2, lit ? F_UI : F_UIG, 0, (unsigned char *)">", 1);
	}
}

/* ---- windows ---- */

/* A window put away: a small picture of one, and its title. */
void drawtile(struct win *w)
{
	int x = w->x, y = w->y, n;

	fill(x, y, 64, 64, C_LIGHT);
	fill(x + 14, y + 24, 36, 28, C_BLACK);
	fill(x + 15, y + 30, 34, 21, C_WHITE);
	fill(x + 1, y + 1, 62, 16, C_BLACK);
	n = textw(F_BOLDT, w->title);
	text(n < 58 ? x + (64 - n) / 2 : x + 3, y + 1, F_BOLDT, 0, (unsigned char *)w->title, strlen(w->title));
	bevel(x, y, 64, 64, 0);
}

void drawframe(struct win *w)
{
	int x, y, n, on, foot;

	if (w->flags & WF_BARE)
		return;
	on = w == focus || w->cl < 0;
	foot = w->flags & WF_SIZE ? FOOT : 0;
	x = w->x - 1;
	y = w->y - TITLE - 1;
	fill(x, y, w->w + 2, 1, C_BLACK);
	fill(x, y, 1, w->h + foot + TITLE + 2, C_BLACK);
	fill(x + w->w + 1, y, 1, w->h + foot + TITLE + 2, C_BLACK);
	fill(x, w->y + w->h + foot, w->w + 2, 1, C_BLACK);
	if (foot) {
		n = w->y + w->h;
		fill(x + 1, n, w->w, 1, C_BLACK);
		fill(x + 1, n + 1, w->w, foot - 1, C_LIGHT);
		bevel(x + 1, n + 1, w->w, foot - 1, 0);
		fill(x + w->w - 29, n + 1, 1, foot - 1, C_DARK);	/* the corner */
		fill(x + w->w - 28, n + 1, 1, foot - 1, C_WHITE);
	}
	x++;
	y++;
	fill(x, y, w->w, TITLE - 1, on ? C_BLACK : C_LIGHT);
	bevel(x, y, w->w, TITLE - 1, 0);
	fill(x, w->y - 1, w->w, 1, C_BLACK);
	if (soft) {				/* the edge, round the corners */
		fill(x + 1, y, 2, 1, C_BLACK);
		fill(x + w->w - 3, y, 2, 1, C_BLACK);
		fill(x, y + 1, 1, 2, C_BLACK);
		fill(x + w->w - 1, y + 1, 1, 2, C_BLACK);
	}
	n = w->cl < 0 ? 7 : (w->w - textw(F_BOLDT, w->title)) / 2;
	text(x + n, y + 3, on ? F_BOLDT : F_BOLDG, 0, (unsigned char *)w->title, strlen(w->title));
	if (w->cl >= 0) {			/* the buttons: to a tile, and close */
		y += 3;
		fill(x + 4, y, 15, 15, C_LIGHT);
		bevel(x + 4, y, 15, 15, 0);
		fill(x + 7, y + 3, 9, 9, C_BLACK);
		fill(x + 8, y + 6, 7, 5, C_LIGHT);
		x += w->w - 19;
		fill(x, y, 15, 15, C_LIGHT);
		bevel(x, y, 15, 15, 0);
		for (n = 4; n < 11; n++) {
			fill(x + n - 1, y + n, 2, 1, C_BLACK);
			fill(x + 13 - n, y + n, 2, 1, C_BLACK);
		}
	}
}

/* d needs drawing: frames and grounds at once, and the programs are asked for
 * the rest.  With `behind', only on the page behind a drag; with 2, it is the
 * screen where the dragged window has left it, by the lists of that page, which
 * no step of the drag changes. */
void paint(struct box *d, int behind)
{
	struct box c, o;
	struct win *w;
	int i, k, n;

	if (stale && behind < 2)
		restack();
	for (i = 0; i < nord; i++) {
		w = order[i];
		if (behind == 2) {
			if (w == drag)
				continue;
			rg = w->bak;
			nrg = w->nbak;
			pg = 0;
		}
		setbox(&c, w->x, w->y, w->x + w->w, w->y + w->h);
		for (n = behind; cl = *d, behind == 2 ? n == 2 : way(w, n); n++)
			for (k = 0; k < nrg; k++)
				if (meet(&rg[k], d, &o)) {
					drawframe(w);
					if (w->cl < 0 && w->twin)
						drawtile(w);
					else if (w->cl < 0)
						drawmenu(w);
					else if (w->row >= 0) {
						if (meet(&cl, &c, &o)) {
							cl = o;
							copyout(w);
						}
						break;
					} else
						fill(w->x, w->y, w->w, w->h,
						    w->flags & WF_GRAY ? C_LIGHT : C_WHITE);
					for (; k < nrg; k++)
						if (meet(&rg[k], d, &o) && meet(&o, &c, &o)) {
							if (!w->dirty)
								w->dmg = o;
							w->dirty = 1;
							w->dmg.l = min(w->dmg.l, o.l);
							w->dmg.t = min(w->dmg.t, o.t);
							w->dmg.r = max(w->dmg.r, o.r);
							w->dmg.b = max(w->dmg.b, o.b);
						}
					break;
				}
	}
	cl = *d;
	if (behind == 2) {
		rg = deskbak;
		nrg = ndeskbak;
		pg = 0;
		fill(0, 0, 1280, 720, C_DESK);
		return;
	}
	if (!behind) {
		rg = desk;
		nrg = ndesk;
		pg = 0;
		fill(0, 0, 1280, 720, C_DESK);
	}
	if (drag) {
		rg = deskbak;
		nrg = ndeskbak;
		pg = 1;
		fill(0, 0, 1280, FONTY, C_DESK);
	}
}

void event(struct win *w, int what, int n, int a, int b, int c, int d)
{
	int m[7];

	m[0] = WS_HEAD + n * 2;
	m[1] = what;
	m[2] = w->id;
	m[3] = a;
	m[4] = b;
	m[5] = c;
	m[6] = d;
	if (w->cl >= 0)
		write(cls[w->cl].fd, (char *)m, m[0]);
}

/* Those with something to draw are told of it. */
void ask(void)
{
	struct win *w;
	int i;

	for (i = 0; i < nord; i++) {
		w = order[i];
		if (w->dirty && w->cl >= 0)
			event(w, WE_EXPOSE, 4, w->dmg.l - w->x, w->dmg.t - w->y,
			    w->dmg.r - w->dmg.l, w->dmg.b - w->dmg.t);
		w->dirty = 0;
	}
}

void titles(struct win *w)
{
	int n;

	if (w == 0)
		return;
	frame(w, &cl);
	cl.b = w->y;
	for (n = 0; way(w, n); n++)
		drawframe(w);
}

void unmenu(int from);
void mainmenu(void);
void nextfocus(int c);

void setfocus(struct win *w)
{
	struct win *old = focus;

	if (w == old)
		return;
	if (old)
		event(old, WE_FOCUS, 1, 0, 0, 0, 0);
	focus = w;
	titles(old);
	titles(w);
	if (w)
		event(w, WE_FOCUS, 1, 1, 0, 0, 0);
	if ((old ? old->cl : leader) != (w ? w->cl : leader))
		mainmenu();
}

/* Into the list, in front of its own kind. */
void insert(struct win *w)
{
	int i, k;

	for (i = 0; i < nord; i++)
		if ((w->flags & WF_TOP) || !(order[i]->flags & WF_TOP))
			break;
	for (k = nord++; k > i; k--)
		order[k] = order[k - 1];
	order[i] = w;
}

void extract(struct win *w)
{
	int i;

	for (i = 0; i < nord && order[i] != w; i++)
		;
	if (i == nord)
		return;
	for (nord--; i < nord; i++)
		order[i] = order[i + 1];
}

/* To the front; what had been covered is drawn. */
void raise(struct win *w)
{
	struct box old[NBOX], v[NBOX];
	int nold, n, i;

	for (i = 0; i < nord && (order[i]->flags & WF_TOP); i++)
		;
	if (i < nord && order[i] == w)		/* it is there */
		return;
	nold = w->nvis;
	memcpy((char *)old, (char *)w->vis, sizeof old);
	extract(w);
	insert(w);
	restack();
	n = w->nvis;
	memcpy((char *)v, (char *)w->vis, sizeof v);
	for (i = 0; i < nold; i++)
		n = cut(v, n, NBOX, &old[i]);
	if (soft)
		shadows();
	for (i = 0; i < n; i++)
		paint(&v[i], 0);
}

int firstitem;				/* the next menu's, for newwin to draw it by */

struct win *newwin(int c, int id, int x, int y, int w, int h, int flags, char *title)
{
	struct win *p;
	struct box f;

	for (p = wins; p < &wins[NWIN] && p->w; p++)
		;
	if (p == &wins[NWIN] || w < 1 || h < 1 || w > 1280 || h > 720)
		return 0;
	memset((char *)p, 0, sizeof *p);
	p->cl = c;
	p->id = id;
	p->flags = flags;
	p->x = x;
	p->y = y;
	p->w = w;
	p->h = h;
	strncpy(p->title, title, 31);
	p->item = firstitem;
	p->up = -1;
	setbox(&p->clip, 0, 0, 1280, 720);
	newpicture(p);
	/* A menu that opens is glass: what it will cover goes to page 1, tinted. */
	if (soft && c < 0 && nmenus > 0 && !(flags & WF_BARE) && x + w <= 1280 && y + h <= FONTY) {
		p->glass = 1;
		card_blit(CB_TABLE | CB_TO1, x, y, w, h, x, y, 0);
	}
	insert(p);
	restack();
	if (c >= 0 && !(flags & WF_NOKEY))
		setfocus(p);
	if (soft)
		shadows();
	frame(p, &f);
	paint(&f, 0);
	return p;
}

void delwin(struct win *w)
{
	struct box f;

	if (w == drag)
		drag = 0;
	if (w == grab)
		grab = 0;
	if (w == pull)
		pull = 0;
	if (w == news)
		news = 0;
	if (w->twin && w->cl >= 0) {		/* its tile is all there is to see */
		w->twin->twin = 0;
		delwin(w->twin);
		w->w = 0;
		return;
	}
	frame(w, &f);
	extract(w);
	restack();
	w->w = 0;
	if (w == focus)
		nextfocus(w->cl);
	paint(&f, 0);
}

/* ---- putting a window away ---- */

void nextfocus(int c)
{
	int i;

	focus = 0;
	for (i = 0; i < nord; i++)
		if (order[i]->cl >= 0 && !(order[i]->flags & WF_NOKEY))
			break;
	if (i < nord)
		setfocus(order[i]);
	if (c != (focus ? focus->cl : leader))
		mainmenu();
}

void away(struct win *w)
{
	struct win *p;
	struct box f;
	int k;

	for (k = 0, p = wins; p < &wins[NWIN]; p++)
		if (p->w && p->cl < 0 && p->twin && p->slot == k) {
			k++;
			p = wins - 1;
		}
	if (k > 16 || (p = newwin(-1, 0, 4 + k * 68, 652, 64, 64, WF_BARE | WF_NOKEY, w->title)) == 0)
		return;
	p->slot = k;
	p->twin = w;
	frame(w, &f);
	extract(w);
	restack();
	w->twin = p;
	if (w->row < 0)
		w->dirty = 0;
	if (w == focus) {
		event(w, WE_FOCUS, 1, 0, 0, 0, 0);
		nextfocus(w->cl);
	}
	paint(&f, 0);
	frame(p, &f);
	paint(&f, 0);
}

void back(struct win *tile)
{
	struct win *w = tile->twin;
	struct box f;

	tile->twin = w->twin = 0;
	delwin(tile);
	insert(w);
	restack();
	setfocus(w);
	frame(w, &f);
	paint(&f, 0);
}

/* ---- menus, as windows ---- */

void unmenu(int from)
{
	while (nmenus > from)
		delwin(menus[--nmenus]);
}

void openmenu(int x, int y, int first, char *title)
{
	struct win *w;
	int k, n, wide;

	wide = textw(F_BOLDT, title) + 20;
	for (k = 0; (n = entry(first, k)) >= 0; k++)
		wide = max(wide, textw(F_UIG, label(n)) + 34);
	if (k == 0 || nmenus == 4)
		return;
	firstitem = first;
	if ((w = newwin(-1, 0, x, y, wide, k * 20, WF_TOP | WF_NOKEY, title)) != 0)
		menus[nmenus++] = w;
}

void light(struct win *w, int n);

/* The menu of the program that has the keyboard.  Its first line is the
 * program's name; the items follow. */
char *shown;				/* the text it is of */

void mainmenu(void)
{
	char name[32];

	if (nmenus && shown == menutext()) {
		unmenu(1);
		light(menus[0], -1);
		return;
	}
	shown = menutext();
	unmenu(0);
	if (*menutext() == 0)
		return;
	strncpy(name, label(0), 31);
	name[31] = 0;
	openmenu(1, TITLE + 1, 1, name);
}

void light(struct win *w, int n)
{
	if (w->up == n)
		return;
	w->up = n;
	frame(w, &cl);
	way(w, 0);
	drawmenu(w);
}

/* The button is down, or goes up, at (mx, my), and a menu has the mouse. */
int tracking;

void track(int up)
{
	struct win *w;
	int i, n, c, letter;
	char name[40];

	for (i = nmenus; --i >= 0; ) {
		w = menus[i];
		if (mx >= w->x && mx < w->x + w->w && my >= w->y && my < w->y + w->h)
			break;
	}
	if (i < 0) {
		if (up)
			unmenu(1);
		return;
	}
	n = entry(w->item, (my - w->y) / 20);
	if (n < 0)
		return;
	letter = line(n)[1];
	if (!up || letter == ' ') {
		if (w->up == n)
			return;
		unmenu(i + 1);
		light(w, n);
		if (letter == ' ') {
			strcpy(name, label(n));
			openmenu(w->x + w->w + 2, w->y, n + 1, name);
		}
		return;
	}
	c = focus ? focus->cl : leader;
	if (c < 0 || cls[c].menu == 0)
		c = leader;
	light(w, -1);
	if (i == 0)
		unmenu(1);
	else {
		unmenu(1);
		light(menus[0], -1);
	}
	if (c >= 0) {
		int m[4];

		m[0] = WS_HEAD + 2;
		m[1] = WE_MENU;
		m[2] = focus && focus->cl == c ? focus->id : 0;
		m[3] = letter;
		write(cls[c].fd, (char *)m, 8);
	}
}

/* ---- dragging ---- */

void startdrag(struct win *w)
{
	struct box f;
	int was = shaded;

	card_blit(CB_COPY | CB_TO1, 0, 0, 1280, FONTY, 0, 0, 0);
	drag = w;
	restack();
	shaded = was;				/* they are where they were */
	frame(w, &f);
	paint(&f, 1);
	gx = mx - w->x;
	gy = my - w->y;
	carried = served = ticks();
}

/* A window that has moved whole has brought along what was behind its round
 * corners; what is behind them here comes from page 1, when it rests. */
int askew;

void corners(struct win *w)
{
	static char at[3][3] = { { 0, 4, 1 }, { 1, 2, 1 }, { 2, 1, 2 } };	/* row, wide, high */
	struct box a, f, o;
	int n, i;

	askew = 0;
	if (!soft || (w->flags & WF_BARE))
		return;
	frame(w, &f);
	if (f.t + 4 > FONTY)
		return;
	for (n = 0; n < 6; n++) {
		a.t = f.t + at[n >> 1][0];
		a.b = a.t + at[n >> 1][2];
		a.l = n & 1 ? f.r - at[n >> 1][1] : f.l;
		a.r = a.l + at[n >> 1][1];
		for (i = 0; i < w->nvis; i++)
			if (meet(&a, &w->vis[i], &o))
				card_blit(CB_COPY | CB_FROM1, o.l, o.t, o.r - o.l, o.b - o.t, o.l, o.t, 0);
	}
}

/* One step: the window's dots are copied to where it is now, and what it has left
 * from the page behind. */
void carry(struct win *w, int x, int y)
{
	struct box old[NBOX], f, o, v[NBOX], piece[NBOX];
	int nold, np, dx, dy, i, k, n;

	dx = x - w->x;
	dy = y - w->y;
	if (dx == 0 && dy == 0)
		return;
	carried = ticks();
	/* w's own list is kept here; the others' wait for something to be drawn */
	nold = w->nvis;
	memcpy((char *)old, (char *)w->vis, sizeof old);
	w->x = x;
	w->y = y;
	shift(&w->dmg, dx, dy);			/* not asked for yet, maybe */
	w->nvis = seen(w, w->vis, 0);
	n = w->nvis;
	memcpy((char *)v, (char *)w->vis, sizeof v);
	/* What could be seen and still can is copied, a piece at a time.  A piece
	 * goes when no other's dots are where it will lie; one that never can is
	 * painted. */
	np = 0;
	if (soft)			/* first, so that both are seen at once */
		shadego(w, dx, dy);
	for (i = 0; i < nold; i++)
		for (k = 0; k < w->nvis && np < NBOX; k++) {
			setbox(&f, old[i].l + dx, old[i].t + dy, old[i].r + dx, old[i].b + dy);
			if (meet(&f, &w->vis[k], &o))
				piece[np++] = o;
		}
	while (np > 0) {
		for (i = 0; i < np; i++) {
			for (k = 0; k < np; k++) {
				setbox(&f, piece[k].l - dx, piece[k].t - dy, piece[k].r - dx, piece[k].b - dy);
				if (k != i && meet(&piece[i], &f, &o))
					break;
			}
			if (k == np)
				break;
		}
		if (i == np)
			break;
		o = piece[i];
		card_blit(CB_COPY, o.l, o.t, o.r - o.l, o.b - o.t, o.l - dx, o.t - dy, 0);
		n = cut(v, n, NBOX, &o);
		piece[i] = piece[--np];
	}
	stale = 1;
	for (i = 0; i < n; i++)
		paint(&v[i], 0);
	for (i = 0; i < w->nvis; i++)
		nold = cut(old, nold, NBOX, &w->vis[i]);
	setbox(&f, 0, 0, 1280, FONTY);
	for (i = 0; i < nold; i++) {
		if (meet(&old[i], &f, &o))
			card_blit(CB_COPY | CB_FROM1, o.l, o.t, o.r - o.l, o.b - o.t, o.l, o.t, 0);
		if (old[i].b > FONTY) {
			o = old[i];
			o.t = max(o.t, FONTY);
			paint(&o, 2);
		}
	}
	askew = 1;
}

/* ---- pulling a window to a size ---- */

/* The outline is drawn on the screen itself, and what was under it comes back
 * from page 1, which has the screen from the window's top down. */
void outline(int on)
{
	int x = pull->x, y = pull->y, n;
	struct box e[2];

	setbox(&e[0], x + pw, y, x + pw + 2, y + ph + 2);
	setbox(&e[1], x, y + ph, x + pw, y + ph + 2);
	for (n = 0; n < 2; n++)
		if (on)
			card_fill(e[n].l, e[n].t, e[n].r - e[n].l, e[n].b - e[n].t, C_BLACK);
		else
			card_blit(CB_COPY | CB_FROM1, e[n].l, e[n].t, e[n].r - e[n].l,
			    e[n].b - e[n].t, e[n].l, e[n].t - y, 0);
}

void startpull(struct win *w)
{
	pull = w;
	pw = w->w;
	ph = w->h;
	gx = mx - (w->x + w->w);
	gy = my - (w->y + w->h);
	card_blit(CB_COPY | CB_TO1, 0, 0, 1280, min(720 - w->y, FONTY), 0, w->y, 0);
	outline(1);
}

void pulled(void)
{
	int w, h;

	w = min(max(mx - gx - pull->x, 120), 1277 - pull->x);
	h = min(max(my - gy - pull->y, 40), min(710 - pull->y, FONTY - 2));
	if (w == pw && h == ph)
		return;
	outline(0);
	pw = w;
	ph = h;
	outline(1);
}

/* A program says how large its window is to be. */
void resize(struct win *w, int wide, int high)
{
	struct box f, g, v[NBOX];
	int n, i;

	frame(w, &f);
	w->w = min(max(wide, 60), 1278);
	w->h = min(max(high, 16), 700);
	w->x = max(min(w->x, 1279 - w->w), 1);
	w->y = max(min(w->y, 710 - w->h), TITLE + 1);
	setbox(&w->clip, 0, 0, 1280, 720);
	newpicture(w);
	if (w->twin)
		return;
	restack();
	frame(w, &g);
	v[0] = f;
	n = cut(v, 1, NBOX, &g);
	for (i = 0; i < n; i++)
		paint(&v[i], 0);
	paint(&g, 0);
}

/* ---- the mouse and the keyboard ---- */

struct win *under(int x, int y)
{
	struct box f;
	int i;

	for (i = 0; i < nord; i++) {
		frame(order[i], &f);
		if (x >= f.l && x < f.r && y >= f.t && y < f.b)
			return order[i];
	}
	return 0;
}

void press(void)
{
	struct win *w = under(mx, my);
	long now = ticks();

	button = 1;
	clicks = now - clicked < 30 && abs(mx - cx) < 5 && abs(my - cy) < 5 ? clicks + 1 : 1;
	clicked = now;
	cx = mx;
	cy = my;
	if (w && w->cl < 0 && w->twin) {
		back(w);
		return;
	}
	if (w && w->cl < 0) {
		tracking = 1;
		track(0);
		return;
	}
	if (nmenus > 1) {
		unmenu(1);
		light(menus[0], -1);
	}
	if (w == 0)
		return;
	if (!(w->flags & WF_NOKEY)) {
		raise(w);
		setfocus(w);
	}
	if ((w->flags & WF_SIZE) && my >= w->y + w->h) {
		startpull(w);
		return;
	}
	if (my >= w->y || (w->flags & WF_BARE)) {
		grab = w;
		event(w, WE_DOWN, 3, mx - w->x, my - w->y, clicks, 0);
	} else if (mx >= w->x + w->w - 20)
		event(w, WE_CLOSE, 0, 0, 0, 0, 0);
	else if (mx < w->x + 20)
		away(w);
	else
		startdrag(w);
}

void release(void)
{
	struct win *w = grab;
	int was;

	button = 0;
	if (tracking) {
		tracking = 0;
		track(1);
	}
	if (drag) {
		if (askew)
			corners(drag);
		drag = 0;
		was = shaded;
		restack();
		shaded = was;
	}
	if (pull) {
		outline(0);
		event(pull, WE_SIZE, 2, pw, ph, 0, 0);
		pull = 0;
	}
	grab = 0;
	if (w)
		event(w, WE_UP, 2, mx - w->x, my - w->y, 0, 0);
}

void moved(void)
{
	card_pointer(mx, my, 1);
	if (tracking)
		track(0);
	else if (pull)
		pulled();
	else if (drag)
		carry(drag, min(max(mx - gx, 1), 1279 - drag->w),
		    min(max(my - gy, TITLE + 1), 719 - drag->h - (drag->flags & WF_SIZE ? FOOT : 0)));
	else if (grab)
		event(grab, WE_DRAG, 2, mx - grab->x, my - grab->y, 0, 0);
}

void mice(void)
{
	static Firm_event ev[16];
	int n, i, v;
	long x = 0, y = 0;	/* many quick ones pass an int */

	while ((n = read(mouse, (char *)ev, sizeof ev)) > 0)
		for (i = 0; i < n / (int)sizeof ev[0]; i++) {
			v = ev[i].value;
			if (ev[i].id == MS_LEFT) {
				if (x || y) {
					mx = min(max(mx + x, 0), 1279);
					my = min(max(my + y, 0), 719);
					x = y = 0;
					moved();
				}
				if (v)
					press();
				else
					release();
				continue;
			}
			if (ev[i].id == LOC_X_DELTA)
				x += v;
			else if (ev[i].id == LOC_Y_DELTA)
				y -= v;
		}
	if (x || y) {
		mx = min(max(mx + x, 0), 1279);
		my = min(max(my + y, 0), 719);
		moved();
	}
}

void typed(char *s, int n)
{
	int m[40], k;

	if (focus == 0)
		return;
	for (; n > 0; n -= k, s += k) {
		k = min(n, (int)sizeof m - WS_HEAD);
		m[0] = WS_HEAD + k;
		m[1] = WE_KEY;
		m[2] = focus->id;
		memcpy((char *)(m + 3), s, k);
		write(cls[focus->cl].fd, (char *)m, m[0]);
	}
}

/* ---- the programs ---- */

struct win *find(int c, int id)
{
	struct win *w;

	for (w = wins; w < &wins[NWIN]; w++)
		if (w->w && w->cl == c && w->id == id)
			return w;
	return 0;
}

void gone(int c)
{
	struct win *w;

	close(cls[c].fd);
	if (c == hand)
		hand = -1;
	free(cls[c].in);
	if (cls[c].menu)
		free(cls[c].menu);
	if (cls[c].menu == shown)
		shown = 0;
	cls[c].in = cls[c].menu = 0;
	if (c == leader) {
		quitting = 1;
		return;
	}
	for (w = wins; w < &wins[NWIN]; w++)
		if (w->w && w->cl == c)
			delwin(w);
}

void scroll(struct win *w, int *a)
{
	struct box d, s, o;
	int n, all;

	if (w->row >= 0) {
		into(w, 0);
		setbox(&d, ox + a[0], oy + a[1], ox + a[0] + a[2], oy + a[1] + a[3]);
		setbox(&s, ox + a[4], oy + a[5], ox + a[4] + a[2], oy + a[5] + a[3]);
		if (meet(&d, &whole, &o) && memcmp(&o, &d, sizeof o) == 0 &&
		    meet(&s, &whole, &o) && memcmp(&o, &s, sizeof o) == 0) {
			card_blit(CB_COPY, d.l, d.t, a[2], a[3], s.l, s.t, 0);
			drawn(w, a[0], a[1], a[2], a[3]);
			return;
		}
		event(w, WE_EXPOSE, 4, a[0], a[1], a[2], a[3]);
		return;
	}
	setbox(&d, w->x + a[0], w->y + a[1], w->x + a[0] + a[2], w->y + a[1] + a[3]);
	setbox(&s, w->x + a[4], w->y + a[5], w->x + a[4] + a[2], w->y + a[5] + a[3]);
	all = 1;
	for (n = 0; way(w, n); n++)
		if (nrg != 1 || !meet(&d, rg, &o) || memcmp(&o, &d, sizeof o) ||
		    !meet(&s, rg, &o) || memcmp(&o, &s, sizeof o) ||
		    (pg && max(d.b, s.b) > FONTY))
			all = 0;
	if (all && !w->dirty) {
		for (n = 0; way(w, n); n++)
			card_blit(CB_COPY | (pg ? CB_TO1 | CB_FROM1 : 0), d.l, d.t,
			    a[2], a[3], s.l, s.t, 0);
		return;
	}
	event(w, WE_EXPOSE, 4, a[0], a[1], a[2], a[3]);
}

void request(int c, int *m)
{
	static int cascade;
	struct win *w;
	int *a = m + 3, n;

	n = m[0] - WS_HEAD;
	((char *)m)[m[0]] = 0;			/* a string's end, if it has none */
	if (leader < 0 && (m[1] == WS_MENU || (m[1] == WS_OPEN && n >= 11 && !(a[4] & WF_NOKEY))))
		leader = c;
	switch (m[1]) {
	case WS_OPEN:
		if (n < 11 || m[2] <= 0 || find(c, m[2]))
			return;
		if (a[0] < 0) {
			a[0] = 150 + cascade * 28;
			a[1] = 60 + cascade * 26;
			cascade = (cascade + 1) % 8;
		}
		newwin(c, m[2], a[0], a[1], a[2], a[3], a[4], (char *)(a + 5));
		return;
	case WS_MENU:
		if (cls[c].menu)
			free(cls[c].menu);
		shown = 0;
		if ((cls[c].menu = malloc(n + 1)) != 0)
			strcpy(cls[c].menu, (char *)a);
		if (focus == 0 || focus->cl == c)
			mainmenu();
		return;
	case WS_CUT:
		if (scrap)
			free(scrap);
		if ((scrap = malloc(m[0])) != 0) {
			memcpy(scrap, (char *)m, m[0]);
			((int *)scrap)[1] = WE_PASTE;
		}
		return;
	case WS_QUIT:
		if (c == leader)
			quitting = 1;
		return;
	case WS_FAKE:
		hand = c;
		if (a[0] == WE_KEY)
			typed((char *)(a + 1), n - 2);
		else {
			mx = min(max(a[1], 0), 1279);
			my = min(max(a[2], 0), 719);
			moved();
			if (a[0] == WE_DOWN)
				press();
			else if (a[0] == WE_UP)
				release();
		}
		return;
	}
	if ((w = find(c, m[2])) == 0)
		return;
	switch (m[1]) {
	case WS_CLOSE:
		delwin(w);
		break;
	case WS_PASTE:
		if (scrap) {
			((int *)scrap)[2] = w->id;
			write(cls[c].fd, scrap, *(int *)scrap);
		}
		break;
	case WS_RAISE:
		if (w->twin) {
			back(w->twin);
			break;
		}
		raise(w);
		setfocus(w);
		break;
	case WS_SIZE:
		resize(w, a[0], a[1]);
		break;
	case WS_TITLE:
		strncpy(w->title, (char *)a, 31);
		titles(w);
		break;
	case WS_CLIP:
		setbox(&w->clip, a[0], a[1], a[0] + a[2], a[1] + a[3]);
		break;
	case WS_COPY:
		scroll(w, a);
		break;
	case WS_FILL:
		for (n = 0; into(w, n); n++)
			fill(ox + a[0], oy + a[1], a[2], a[3], a[4]);
		drawn(w, a[0], a[1], a[2], a[3]);
		break;
	case WS_TEXT:
		n -= 8;
		{
			int k;

			for (k = 0; into(w, k); k++)
				text(ox + a[0], oy + a[1], a[2], a[3], (unsigned char *)(a + 4), n);
			drawn(w, a[0], a[1], a[2] == F_TERM ? n * 8 : w->w, 16);
		}
		break;
	case WS_BITS:
		if (a[2] < 1 || a[3] < 1 || a[2] > n || a[3] > (n - 8) / a[2])
			break;
		for (n = 0; into(w, n); n++)
			bits(ox + a[0], oy + a[1], a[2], a[3], (unsigned char *)(a + 4));
		drawn(w, a[0], a[1], a[2], a[3]);
		break;
	}
}

/* What c asks is done: all that is here, or in a drag a tick's worth, and the
 * rest is for the next time round. */
void hear(int c)
{
	struct client *p = &cls[c];
	int n, at, *m;
	long now = ticks();

	if (!p->more) {
		n = read(p->fd, p->in + p->n, INBUF - p->n);
		if (n <= 0) {
			if (n == 0 || errno != EWOULDBLOCK)
				gone(c);
			return;
		}
		p->n += n;
	}
	p->more = 0;
	for (at = 0; p->n - at >= WS_HEAD; at += m[0]) {
		char keep;

		m = (int *)(p->in + at);
		if (m[0] < WS_HEAD || m[0] > WS_MAX) {
			gone(c);
			return;
		}
		if (p->n - at < m[0])
			break;
		if (drag && c != hand && ticks() != now) {
			p->more = 1;
			break;
		}
		keep = p->in[at + m[0]];
		request(c, m);
		if (p->in == 0)
			return;
		p->in[at + m[0]] = keep;
	}
	show();
	p->n -= at;
	memmove(p->in, p->in + at, p->n);
}

void greet(void)
{
	int c, fd, on = 1;

	if ((fd = accept(listener, (struct sockaddr *)0, (int *)0)) < 0)
		return;
	for (c = 0; c < NCL && cls[c].in; c++)
		;
	if (c == NCL || (cls[c].in = malloc(INBUF + 2)) == 0) {
		close(fd);
		return;
	}
	ioctl(fd, FIONBIO, (char *)&on);
	fcntl(fd, F_SETFD, 1);
	cls[c].fd = fd;
	cls[c].n = cls[c].more = 0;
	cls[c].menu = 0;
}

/* ---- the start ---- */

char *arrow[] = {			/* NeXT's: black, with a white edge */
	"oo", "oXo", "oXXo", "oXXXo", "oXXXXo", "oXXXXXo", "oXXXXXXo", "oXXXXXXXo",
	"oXXXXXXXXo", "oXXXXXXXXXo", "oXXXXXXooooo", "oXXXoXXo", "oXXo oXXo",
	"oXo  oXXo", "oo    oXXo", "o     oXXo", "       oo", 0
};

int letters(void)
{
	int fd, n, i, k;
	long at;

	if ((fd = open(WS_ART, O_RDONLY, 0)) < 0)
		return -1;
	if (read(fd, (char *)card_buf, 4) != 4 || card_buf[0] != 'W')
		return -1;
	read(fd, (char *)width, sizeof width);
	for (i = 0; i < 2; i++)
		for (n = k = 0; k < 95; k++) {
			startx[i][k] = n;
			n += width[i][k];
		}
	drawpage(1);
	at = (long)FONTY * 1280;
	for (i = 0; i < 96 && (n = read(fd, (char *)card_buf, 1280)) == 1280; i++) {
		card_stream(at, n);
		at += 1280;
	}
	lseek(fd, WS_INKS, 0);
	read(fd, (char *)inks, sizeof inks);
	close(fd);
	drawpage(0);
	return 0;
}

void pointer(void)
{
	int y, x;
	char **s = arrow, *p;

	for (y = 0; y < 32; y++) {
		memset((char *)card_buf, 0, 32);
		if (*s)
			for (p = *s++, x = 0; p[x]; x++)
				card_buf[x] = p[x] == 'X' ? C_BLACK : p[x] == 'o' ? C_WHITE : 0;
		card_regs(CR_SHAPES + y * 32, 32);
	}
	card_pointer(mx, my, 1);
}

/* The screen goes black as the console's does, after as long: screenblank(1).
 * Only the colors do, so the programs draw on. */
static int dark;

static void blank(int on)
{
	int k;

	dark = on;
	if (on)
		memset((char *)card_buf, 0, 512);
	card_palette(on);
	if (on)
		return;
	/* The console's, and in place of the grays that it has twice the logo's. */
	for (k = 0; k < 2 * WS_NINK; k += 2)
		((int *)card_buf)[inks[k]] = inks[k + 1];
	card_palette(1);
}

void begin(void)
{
	struct box all;
	struct win *w;

	blank(1);			/* the card still holds another's picture */
	card_mode(CARD_1280);
	letters();
	placed = -1;
	for (w = wins; w < &wins[NWIN]; w++)	/* nothing reached them meanwhile */
		if (w->w && w->row >= 0)
			afresh(w);
	pointer();
	if (soft) {
		shadetiles();
		memset((char *)card_buf, 0, 2048);
		card_regs(CR_TABLE, 2048);
		memcpy((char *)card_buf, (char *)tint, 256);
		card_regs(CR_COLORS, 256);
		card_reg(CR_LAYERS, 9);		/* the page, and sprites */
	}
	restack();
	all = screen;
	paint(&all, 0);
	card_wait();
	blank(0);
}

static void bye(int sig)
{
	quitting = 1;
}

static void themouse(void)
{
	int on = 1;

	if ((mouse = open("/dev/mouse", O_RDONLY, 0)) >= 0)
		ioctl(mouse, FIONBIO, (char *)&on);
}

/* Another console is wanted, or this one is shown again (screen_ctl(2)).  While
 * it is not, the programs go on and so does all this, but nothing reaches the
 * card; the mouse is the console's. */
static int told;

static void ontold(int sig)
{
	told = 1;
}

static void leave(void)
{
	told = 0;
	card_wait();
	if ((card_off = screen_ctl(5)) == 0) {
		if (mouse < 0)
			themouse();
	} else if (mouse >= 0) {
		release();			/* that will not be heard here */
		close(mouse);
		mouse = -1;
	}
}

static int idle(long t)
{
	int mib[2], secs;
	unsigned len = sizeof secs;

	mib[0] = CTL_KERN;
	mib[1] = KERN_BLANKTIME;
	return sysctl(mib, 2, (char *)&secs, &len, (char *)0, 0) == 0 &&
	    secs != 0 && t >= (unsigned)secs * 60L;
}

int main(int argc, char **argv)
{
	struct sockaddr_un sa;
	struct sgttyb tty;
	struct timeval tv;
	fd_set fds;
	char keys[64];
	int n, i, still, on = 1;
	int alone = 0;			/* -p: only its user's programs are heard */
	long there = ticks();		/* when somebody last was */

	/* The pointer waits for nobody, and what is drawn here is all the windows',
	 * so to the scheduler this is a program that computes.  Only root may run
	 * before others: it is set-user-ID for this one line. */
	setpriority(PRIO_PROCESS, 0, -10);
	setgid(getgid());
	setuid(getuid());
	for (i = 1; i < argc; i++)
		if (strcmp(argv[i], "-s") == 0)
			soft = 1;
		else if (strcmp(argv[i], "-p") == 0)
			alone = 1, my = 620;	/* not on the panel */
	if (card_open("windowserver") < 0)	/* first: another's socket is not ours */
		return 1;
	if (soft && (card_get(0x12) & 0x18) != 0x18)
		soft = 0;		/* the card cannot */
	pictures = card_get(0x12) & 0x40;
	begin();			/* until then it is the IIgs's own screen */
	unlink(WS_SOCKET);
	memset((char *)&sa, 0, sizeof sa);
	sa.sun_family = AF_UNIX;
	strcpy(sa.sun_path, WS_SOCKET);
	if ((listener = socket(AF_UNIX, SOCK_STREAM, 0)) < 0 ||
	    bind(listener, (struct sockaddr *)&sa, sizeof sa) < 0) {
		card_close();
		return 1;
	}
	/* A password is typed to fdm(8)'s window, and whoever could open one over it
	 * would be given it.  Nobody is heard before listen(), so nobody gets in
	 * between the two. */
	if (alone)
		chmod(WS_SOCKET, 0600);
	signal(SIGPIPE, SIG_IGN);
	signal(SIGTERM, bye);		/* the colors have to go back */
	signal(SIGHUP, bye);
	ioctl(0, TIOCGETP, (char *)&tty);
	tty.sg_flags |= RAW;
	ioctl(0, TIOCSETN, (char *)&tty);
	themouse();
	signal(SIGUSR1, ontold);
	screen_ctl(4);
	listen(listener, 5);
	while (!quitting) {
		ask();
		if (soft && !shaded && !drag)
			shadows();
		FD_ZERO(&fds);
		FD_SET(0, &fds);
		FD_SET(listener, &fds);
		if (mouse >= 0)
			FD_SET(mouse, &fds);
		tv.tv_sec = 1;
		tv.tv_usec = 0;
		/* What a program draws in the middle of a drag costs the lists of
		 * what is seen, so they wait until the mouse rests, or a second. */
		still = drag && ticks() - carried < 6 && ticks() - served < 60;
		if (askew && drag && ticks() - carried > 2)
			corners(drag);
		if (still) {
			tv.tv_sec = 0;
			tv.tv_usec = 50000L;
		}
		for (i = 0; i < NCL; i++)
			if (cls[i].in && (!still || i == hand)) {
				FD_SET(cls[i].fd, &fds);
				if (cls[i].more)
					tv.tv_sec = 0;
			}
		n = select(32, &fds, (fd_set *)0, (fd_set *)0, &tv);
		if (told)
			leave();
		if (!card_off && card_lost()) {
			begin();
			there = ticks();
		}
		if (n < 0)
			continue;
		on = mouse >= 0 && FD_ISSET(mouse, &fds);
		if (on || FD_ISSET(0, &fds)) {
			there = ticks();
			if (dark) {		/* what it is does not matter */
				if (on)
					read(mouse, card_buf, sizeof card_buf);
				else
					read(0, keys, sizeof keys);
				blank(0);
				continue;
			}
		} else if (!dark && !card_off && ticks() - there > 600 && idle(ticks() - there))
			blank(1);
		if (on)
			mice();
		if (FD_ISSET(0, &fds) && (n = read(0, keys, sizeof keys)) > 0)
			typed(keys, n);
		/* While a window is dragged the mouse is first, and then the
		 * programs, one each time round. */
		if (drag) {
			if (hand >= 0 && FD_ISSET(cls[hand].fd, &fds))
				hear(hand);
			for (i = 0; i < NCL && !still; i++) {
				turn = (turn + 1) % NCL;
				if (turn != hand && cls[turn].in &&
				    (cls[turn].more || FD_ISSET(cls[turn].fd, &fds))) {
					hear(turn);
					served = ticks();
					break;
				}
			}
		} else
			for (i = 0; i < NCL; i++)
				if (cls[i].in && (cls[i].more || FD_ISSET(cls[i].fd, &fds)))
					hear(i);
		if (FD_ISSET(listener, &fds))
			greet();
	}
	unlink(WS_SOCKET);
	card_close();
	return 0;
}
