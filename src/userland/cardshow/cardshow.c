/* cardshow -- the A2FPGA card's pictures, with text and a pointer over them.
 *
 * FGX-Provenance: none.  Original FGX code.
 *
 * Two scenes.  The first is 640x360: a picture drawn by the card's blitter,
 * the console's text laid over it, and the pointer over both.  The second is
 * 1280x720: a desktop whose windows the blitter draws and moves, the page
 * that is not shown holding the desktop without the window that moves.
 *
 * The pointer wanders by itself until an arrow key or h, j, k or l takes it.
 */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <fgx.h>
#include "../card/card.h"

#define WHITE	RGB(5,5,5)
#define BLACK	16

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
int tx, ty, taken;			/* where it is going, or who has it */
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
				card_buf[x] = p[x] == 'X' ? BLACK : p[x] == 'o' ? WHITE : 0;
			s++;
		}
		card_regs(CR_SHAPES + n * 1024 + y * 32, 32);
	}
}

/* A disc, a row at a time. */
void disc(cx, cy, r, c, part)
int cx, cy, r, c, part;			/* part: every part'th row */
{
	int y, w;

	for (y = -r; y <= r; y += part) {
		for (w = r; (long)w * w + (long)y * y > (long)r * r; w--)
			;
		if (w > 0)
			card_fill(cx - w, cy + y, 2 * w, 1, c);
	}
}

/* One step of the pointer.  Returns the key, if any, that is not its own. */
int point()
{
	int k, d;

	k = card_key();
	if (k == 27) {				/* an arrow key, or ESC */
		k = card_key();
		if (k != '[')
			return 'q';
		k = card_key();
		k = k == 'A' ? 'k' : k == 'B' ? 'j' : k == 'C' ? 'l' : 'h';
	}
	if (k == 'h' || k == 'j' || k == 'k' || k == 'l') {
		taken = 1;
		d = k == 'h' || k == 'k' ? -16 : 16;
		if (k == 'h' || k == 'l')
			mx += d;
		else
			my += d;
		k = -1;
	} else if (!taken) {			/* an eighth of the way */
		mx += (tx - mx) / 8 + (tx > mx) - (tx < mx);
		my += (ty - my) / 8 + (ty > my) - (ty < my);
	}
	if (mx < 0)
		mx = 0;
	if (mx > 1272)
		mx = 1272;
	if (my < 0)
		my = 0;
	if (my > 712)
		my = 712;
	card_pointer(mx, my, ctl);
	if (card_lost())
		lost = 1;
	return k;
}

/* ---- the picture ---- */

void picture()
{
	int n, c, y, w;
	static int sky[12] = { RGB(0,0,1), RGB(0,0,2), RGB(1,0,2), RGB(1,0,3),
	    RGB(2,0,3), RGB(3,0,3), RGB(4,0,2), RGB(5,1,1), RGB(5,2,0),
	    RGB(5,3,0), RGB(5,4,1), RGB(5,5,2) };

	card_mode(CARD_640);
	card_fill(0, 0, 640, 360, BLACK);
	for (n = 0; n < 12; n++) {		/* bands, a comb between them */
		card_fill(0, n * 18, 640, 18, sky[n]);
		if (n > 0) {
			card_fill(0, n * 18 - 5, 640, 1, sky[n]);
			card_fill(0, n * 18 - 2, 640, 1, sky[n]);
			card_fill(0, n * 18 + 2, 640, 1, sky[n - 1]);
		}
	}
	for (n = 0; n < 90; n++)
		card_fill(rnd(640), rnd(80), 1 + (n & 1), 1, GRAY(12 + rnd(12)));
	disc(320, 190, 70, RGB(5,4,0), 1);
	disc(320, 190, 60, RGB(5,5,1), 1);
	disc(320, 190, 46, RGB(5,5,3), 1);
	for (n = 0; n < 18; n++) {		/* a town against it */
		w = 14 + rnd(24);
		y = 150 + rnd(50);
		c = n < 9 ? n * 30 + 4 : 370 + (n - 9) * 31;
		card_fill(c, y, w, 216 - y, RGB(1,0,1));
		for (y += 5; y < 208; y += 7)
			for (w = 3; w < 14; w += 5)
				if (rnd(3) == 0)
					card_fill(c + w, y, 2, 3, RGB(5,5,2));
	}
	card_fill(0, 216, 640, 144, RGB(0,0,1));	/* the sea: the sky again, */
	for (n = 0; n < 72; n++)			/* upside down and torn */
		card_blit(CB_COPY, n & 1 ? 3 : 0, 216 + n * 2, 637, 1,
		    n & 2 ? 3 : 0, 214 - n * 3 + (n & 3), 0);
	for (n = 0; n < 140; n++)
		card_fill(rnd(600), 218 + rnd(140), 8 + rnd(30), 1, RGB(0,0,2));
}

void words()
{
	int n;
	char line[40];
	static char *say[] = {
	    "  The console's text over a 640x360 picture.        ",
	    "  Each cell is opaque, like these, or see-through.  ",
	    "  The pointer is the card's too: moving it is five  ",
	    "  bytes, and nothing under it is drawn again.       " };

	card_textover();
	card_text(4, 2, WHITE, 0, CF_CLEAR, "FGX on the A2FPGA card");
	for (n = 0; n < 4; n++)
		card_text(54, 34 + n, RGB(5,5,3), RGB(0,0,2), CF_PLAIN, say[n]);
	for (n = 0; n < 16; n++) {
		sprintf(line, " %3d ", n * 14 + 21);
		card_text(40 + n * 5, 40, BLACK, n * 14 + 21, CF_PLAIN, line);
	}
	card_text(4, 43, WHITE, 0, CF_CLEAR, "arrows move the pointer   space next   q quit");
}

int scene1(until)
long until;
{
	int k, n;

	ctl = 1;
	picture();
	words();
	for (n = 0;; n++) {
		if (n % 60 == 0) {
			tx = 100 + rnd(1080);
			ty = 60 + rnd(600);
		}
		card_vblank();
		k = point();
		if (k == ' ' || k == 'q' || (until && ticks() > until))
			return k;
		if (lost)
			return 'r';
	}
}

/* ---- the desktop ---- */

#define WIN_W	480
#define WIN_H	272
#define BAR	24
int wx = 640, wy = 160;			/* the window that moves */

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
		card_blit(CB_COPY | CB_FROM1, x, y, wx - x, WIN_H, x, y, 0);
	if (x > wx)
		card_blit(CB_COPY | CB_FROM1, wx + WIN_W, y, x - wx, WIN_H, wx + WIN_W, y, 0);
	if (y < wy)
		card_blit(CB_COPY | CB_FROM1, x, y, WIN_W, wy - y, x, y, 0);
	if (y > wy)
		card_blit(CB_COPY | CB_FROM1, x, wy + WIN_H, WIN_W, y - wy, x, wy + WIN_H, 0);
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
	card_text(10, 20, RGB(4,0,0), 0, CF_CLEAR, "space next   q quit   arrows point");
	card_text(24, 30, WHITE, 0, CF_CLEAR, "Bars");
}

int scene2(until)
long until;
{
	int k, n, ox, oy, dx, dy, hold;

	ctl = 1;
	card_mode(CARD_1280 | CARD_PAGE1);	/* nothing half drawn is seen */
	wx = 640;
	wy = 160;
	desktop(0);
	window(wx, wy, WIN_W, WIN_H, 0, RGB(2,0,4));
	swatches(wx, wy);
	card_wait();
	card_mode(CARD_1280);
	desktop(CB_TO1);
	labels();
	dx = 6;
	dy = 3;
	hold = 0;
	for (n = 0;; n++) {
		if (!hold) {			/* go and take it by its bar */
			tx = wx + 200;
			ty = wy + 8;
			ctl = 1;
			if (!taken && abs(mx - tx) < 3 && abs(my - ty) < 3)
				hold = 1;
		} else if (hold++ < 200) {
			ctl = 3;
			ox = wx;
			oy = wy;
			wx += dx;
			wy += dy;
			if (wx < 600 || wx > 1280 - WIN_W - 8) {
				dx = -dx;
				wx = ox;
			}
			if (wy < 48 || wy > 660 - WIN_H) {
				dy = -dy;
				wy = oy;
			}
			/* The window as it is shown, moved; then what it left. */
			card_blit(CB_COPY, wx, wy, WIN_W, WIN_H, ox, oy, 0);
			uncover(ox, oy);
			mx = tx = wx + 200;
			my = ty = wy + 8;
		} else
			hold = 0;
		if (taken)
			hold = 0;
		card_wait();
		card_vblank();
		k = point();
		if (k == ' ' || k == 'q' || (until && ticks() > until))
			return k;
		if (lost)
			return 'r';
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
	if (argc > 2 || scene < 1 || scene > 2) {
		fprintf(stderr, "usage: cardshow [-t seconds] [1 | 2]\n");
		return 1;
	}
	if (card_open("cardshow") < 0)
		return 1;
	shape(0, arrow);
	shape(1, hand);
	for (;;) {
		lost = 0;
		k = scene == 1 ? scene1(each ? ticks() + each * 60L : 0L)
		    : scene2(each ? ticks() + each * 60L : 0L);
		if (k == 'q')
			break;
		if (k == 'r')
			continue;
		if (each && k != ' ' && scene == 2)
			break;			/* both shown */
		scene = 3 - scene;
	}
	card_close();
	return 0;
}
