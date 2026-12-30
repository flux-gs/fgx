/* term -- a terminal in a window: a login shell, or with -e a command.
 *
 * FGX-Provenance: none.  Original FGX code.
 *
 * What xterm does, as far as its terminfo entry goes: VT100 and VT220, 256
 * colors, an editor's screen apart from the shell's, and UTF-8, of which the font
 * has the letters in `latin' and line drawing; others are drawn as the nearest.
 * It is 80x24 until it is pulled to another size.
 *
 * What the shell writes goes into cells, and the window is drawn when there is no
 * more of it for the moment, so a long listing is not drawn line by line.
 */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <fcntl.h>
#include <pwd.h>
#include <sgtty.h>
#include <signal.h>
#include <unistd.h>
#include <sys/types.h>
#include <sys/ioctl.h>
#include <sys/stat.h>
#include <sys/time.h>
#include "ws.h"

#define MAXR	43
#define MAXC	150
#define PLAIN	(C_BLACK | C_WHITE << 8)
#define HIST	100			/* lines kept once off the top */
#define OX	18			/* the scroller's width; the letters begin here */

struct row {
	unsigned char c[MAXC];
	int col[MAXC];
	int lo, hi;			/* lo < hi: to be drawn */
	int one;			/* every cell's color is col[0] */
} line[MAXR], *scr[MAXR];

int rows = 24, cols = 80;

unsigned char hist[HIST][MAXC];		/* a ring: the next goes at hp */
int hn, hp, back;			/* lines there; lines looked back by */
int holds, barred;			/* the scroller's knob is held; it is to be drawn */

int win, pty, child;
int cr, cc, wrap, color = PLAIN, fg = C_BLACK, bg = C_WHITE, inv, bold, under;
int top, bot = 23;		/* the scrolling region */
int hide, g0, g1, gl, appl, bracket;
int sr, sc, scolor = PLAIN;		/* saved cursor */
int up;					/* lines scrolled since the last drawing */
int dr = -1, dc;			/* the cursor, as drawn */
int focus = 1;
int state, par[16], npar, priv, mid;	/* mid: a character before the last one */
int lastc;				/* what `repeat it' repeats */
int nowrap;
unsigned long uni;			/* a character of many bytes, */
int more;				/*   and how many are to come */
struct row *kept;			/* the lines behind an editor's screen */
int from = -1, last, s0, s1;		/* chosen: cells s0 to s1; the mouse's first and last */

/* xterm's first sixteen, as ink on white. */
int ansi[16] = { C_BLACK, 160, 28, 136, 20, 127, 30, 250, 243, 196, 34, 178, 27, 201, 37, C_WHITE };

int lim(n, lo, hi)
int n, lo, hi;
{
	return n < lo ? lo : n > hi ? hi : n;
}

void touch(r, a, b)
int r, a, b;
{
	struct row *p = scr[r];

	if (p->lo >= p->hi) {
		p->lo = a;
		p->hi = b;
	} else {
		if (a < p->lo)
			p->lo = a;
		if (b > p->hi)
			p->hi = b;
	}
}

/* Cells a to b of p are of color c.  A line of the last two colors used is kept:
 * a block move is many times faster than a loop. */
void tint(p, a, b, c)
struct row *p;
int a, b, c;
{
	static int of[2][MAXC], is[2], full[2], turn;
	int k, i;

	if (p->one && p->col[0] == c)
		return;
	for (k = 0; k < 2; k++)
		if (full[k] && is[k] == c)
			break;
	if (k == 2) {
		k = turn = !turn;
		for (i = 0; i < MAXC; i++)
			of[k][i] = c;
		is[k] = c;
		full[k] = 1;
	}
	memcpy((char *)&p->col[a], (char *)of[k], (b - a) * 2);
	p->one = a == 0 && b >= cols;
}

void blank(r, a, b)
int r, a, b;
{
	if (a >= b)
		return;
	memset((char *)&scr[r]->c[a], ' ', b - a);
	tint(scr[r], a, b, C_BLACK | bg << 8);
	touch(r, a, b);
}

/* The lines from a to b go up n, or down with n < 0. */
void roll(a, b, n)
int a, b, n;
{
	struct row *p;
	int i, whole = a == 0 && b == rows - 1 && n > 0;

	for (; n > 0; n--) {
		p = scr[a];
		if (whole) {
			memcpy((char *)hist[hp], (char *)p->c, MAXC);
			hp = hp == HIST - 1 ? 0 : hp + 1;
			if (hn < HIST)
				hn++;
			barred = 1;
		}
		memmove((char *)&scr[a], (char *)&scr[a + 1], (b - a) * sizeof scr[0]);
		scr[b] = p;
		blank(b, 0, cols);
		if (whole)
			up++;
	}
	for (; n < 0; n++) {
		p = scr[b];
		for (i = b; i > a; i--)
			scr[i] = scr[i - 1];
		scr[a] = p;
		blank(a, 0, cols);
	}
	if (!whole)
		for (i = a; i <= b; i++)
			touch(i, 0, cols);
}

void down()
{
	if (cr == bot)
		roll(top, bot, 1);
	else if (cr < rows - 1)
		cr++;
}

void paintcolor()
{
	int f = fg, b = bg;

	if (bold && f == C_BLACK && b == C_WHITE)
		f = 18;				/* bold, as a dark blue */
	else if (under && f == C_BLACK && b == C_WHITE)
		f = 54;				/* underlined, as a purple */
	color = inv ? b | f << 8 : f | b << 8;
}

/* A channel of a color, 0 to 255, as the cube has it, 0 to 5. */
int sixth(n)
int n;
{
	return n < 48 ? 0 : n < 115 ? 1 : lim((n - 35) / 40, 2, 5);
}

/* One of the 256.  Ten of the grays are there twice, and the second is the logo's. */
int plain(n)
int n;
{
	n &= 255;
	return n == 232 ? C_BLACK : n == 235 || n == 237 || n == 240 || n == 242 || n == 245 ||
	    n == 247 || n == 249 || n == 252 || n == 254 ? n - 1 : n;
}

void sgr()
{
	int i, k, n;

	if (npar == 0)
		npar = 1;
	for (i = 0; i < npar; i++) {
		n = par[i];
		if (n == 0) {
			fg = C_BLACK;
			bg = C_WHITE;
			inv = bold = under = 0;
		} else if (n == 1)
			bold = 1;
		else if (n == 22)
			bold = 0;
		else if (n == 4)
			under = 1;
		else if (n == 24)
			under = 0;
		else if (n == 7)
			inv = 1;
		else if (n == 27)
			inv = 0;
		else if (n >= 30 && n < 38)
			fg = ansi[n - 30 + (bold ? 8 : 0)];
		else if (n == 39)
			fg = C_BLACK;
		else if (n >= 40 && n < 48)
			bg = ansi[n - 40];
		else if (n == 49)
			bg = C_WHITE;
		else if (n >= 90 && n < 98)
			fg = ansi[n - 82];
		else if (n >= 100 && n < 108)
			bg = ansi[n - 92];
		else if ((n == 38 || n == 48) && i + 2 < npar && par[i + 1] == 5) {
			if (n == 38)
				fg = plain(par[i + 2]);
			else
				bg = plain(par[i + 2]);
			i += 2;
		} else if ((n == 38 || n == 48) && i + 4 < npar && par[i + 1] == 2) {
			k = 16 + 36 * sixth(par[i + 2]) + 6 * sixth(par[i + 3]) + sixth(par[i + 4]);
			if (n == 38)
				fg = k;
			else
				bg = k;
			i += 4;
		}
	}
	paintcolor();
}

void answer(s)
char *s;
{
	write(pty, s, strlen(s));
}

/* An editor's screen, apart from the shell's, which comes back after it. */
void other(on)
int on;
{
	static int kr, kc, kcols, krows;
	int n;

	if (on) {
		if (kept)
			return;
		kr = cr;
		kc = cc;
		kcols = cols;
		krows = rows;
		if ((kept = (struct row *)malloc(rows * sizeof *kept)) != 0)
			for (n = 0; n < rows; n++)
				memcpy((char *)&kept[n], (char *)scr[n], sizeof *kept);
	}
	for (n = 0; n < rows; n++)
		blank(n, 0, cols);
	if (on)
		return;
	if (kept) {
		if (kcols == cols && krows == rows)
			for (n = 0; n < rows; n++) {
				memcpy((char *)scr[n], (char *)&kept[n], sizeof *kept);
				scr[n]->lo = 0;
				scr[n]->hi = cols;
			}
		free((char *)kept);
		kept = 0;
	}
	cr = lim(kr, 0, rows - 1);
	cc = lim(kc, 0, cols - 1);
}

void put();

void csi(c)
int c;
{
	int n, i, p1;
	char s[24];
	struct row *r = scr[cr];

	n = npar > 0 && par[0] > 0 ? par[0] : 1;
	p1 = npar > 1 && par[1] > 0 ? par[1] : 1;
	if (c == 'b') {				/* the last one again, n times */
		for (n = lim(n, 1, rows * cols); n > 0; n--)
			put(lastc);
		return;
	}
	if (mid || (priv && priv != '?' && c != 'c'))
		return;				/* keys' and cursors' shapes, not ours */
	wrap = 0;
	switch (c) {
	case 'Z': for (; n > 0 && cc > 0; n--) cc = (cc - 1) & ~7; break;
	case 'I': for (; n > 0; n--) cc = lim((cc | 7) + 1, 0, cols - 1); break;
	case 'A': cr = lim(cr - n, cr < top ? 0 : top, rows - 1); break;
	case 'B': case 'e': cr = lim(cr + n, 0, cr > bot ? rows - 1 : bot); break;
	case 'C': case 'a': cc = lim(cc + n, 0, cols - 1); break;
	case 'D': cc = lim(cc - n, 0, cols - 1); break;
	case 'E': cr = lim(cr + n, 0, bot); cc = 0; break;
	case 'F': cr = lim(cr - n, top, rows - 1); cc = 0; break;
	case 'G': case '`': cc = lim(n - 1, 0, cols - 1); break;
	case 'd': cr = lim(n - 1, 0, rows - 1); break;
	case 'H': case 'f':
		cr = lim(n - 1, 0, rows - 1);
		cc = lim(p1 - 1, 0, cols - 1);
		break;
	case 'J':
		n = npar ? par[0] : 0;
		if (n == 3) {			/* what has gone off the top */
			hn = 0;
			barred = 1;
		} else if (n == 0) {
			blank(cr, cc, cols);
			for (i = cr + 1; i < rows; i++)
				blank(i, 0, cols);
		} else {
			for (i = 0; i < (n == 1 ? cr : rows); i++)
				blank(i, 0, cols);
			if (n == 1)
				blank(cr, 0, cc + 1);
		}
		break;
	case 'K':
		n = npar ? par[0] : 0;
		blank(cr, n == 0 ? cc : 0, n == 1 ? cc + 1 : cols);
		break;
	case 'L':
		if (cr >= top && cr <= bot)
			roll(cr, bot, -lim(n, 1, bot - cr + 1));
		break;
	case 'M':
		if (cr >= top && cr <= bot) {
			n = lim(n, 1, bot - cr + 1);
			if (cr == 0 && bot == rows - 1) {	/* not a scroll of all */
				for (i = 0; i < rows; i++)
					touch(i, 0, cols);
				i = up;
				roll(cr, bot, n);
				up = i;
				for (i = 0; i < rows; i++)
					touch(i, 0, cols);
			} else
				roll(cr, bot, n);
		}
		break;
	case 'P':
		n = lim(n, 1, cols - cc);
		memmove((char *)&r->c[cc], (char *)&r->c[cc + n], cols - n - cc);
		memmove((char *)&r->col[cc], (char *)&r->col[cc + n], (cols - n - cc) * 2);
		touch(cr, cc, cols);
		blank(cr, cols - n, cols);
		break;
	case '@':
		n = lim(n, 1, cols - cc);
		memmove((char *)&r->c[cc + n], (char *)&r->c[cc], cols - n - cc);
		memmove((char *)&r->col[cc + n], (char *)&r->col[cc], (cols - n - cc) * 2);
		touch(cr, cc, cols);
		blank(cr, cc, cc + n);
		break;
	case 'X': blank(cr, cc, lim(cc + n, 0, cols)); break;
	case 'S': roll(top, bot, lim(n, 1, rows)); break;
	case 'T': roll(top, bot, -lim(n, 1, rows)); break;
	case 'r':
		top = lim(n - 1, 0, rows - 2);
		bot = lim(npar > 1 && par[1] ? par[1] - 1 : rows - 1, top + 1, rows - 1);
		cr = cc = 0;
		break;
	case 'm': sgr(); break;
	case 'h': case 'l':
		if (!priv)
			break;
		for (i = 0; i < npar; i++)
			if (par[i] == 25)
				hide = c == 'l';
			else if (par[i] == 1)
				appl = c == 'h';
			else if (par[i] == 7)
				nowrap = c == 'l';
			else if (par[i] == 2004)
				bracket = c == 'h';
			else if (par[i] == 1049 || par[i] == 1047 || par[i] == 47)
				other(c == 'h');
		break;
	case 'n':
		if (priv)
			break;
		if (par[0] == 6) {
			sprintf(s, "\033[%d;%dR", cr + 1, cc + 1);
			answer(s);
		} else
			answer("\033[0n");
		break;
	case 'c': answer(priv == '>' ? "\033[>0;95;0c" : "\033[?1;2c"); break;
	case 's': sr = cr; sc = cc; break;
	case 'u': cr = sr; cc = sc; break;
	}
}

void put(c)
int c;
{
	struct row *r;

	if (wrap) {
		cc = 0;
		down();
		wrap = 0;
	}
	lastc = c;
	if ((gl ? g1 : g0) && c >= 96 && c < 127)
		c -= 96;			/* line drawing */
	r = scr[cr];
	r->c[cc] = c;
	tint(r, cc, cc + 1, color);
	touch(cr, cc, cc + 1);
	if (cc == cols - 1)
		wrap = !nowrap;
	else
		cc++;
}

/* The font's letters past ASCII, from 128 on, and what is drawn for others. */
static unsigned latin[] = {
	0xE1, 0xE0, 0xE2, 0xE4, 0xE3, 0xE5, 0xE7, 0xE9, 0xE8, 0xEA, 0xEB, 0xED, 0xEF,
	0xEE, 0xF1, 0xF3, 0xF4, 0xF6, 0xF2, 0xF5, 0xF8, 0xFA, 0xF9, 0xFB, 0xFC, 0xDF,
	0xC9, 0xD6, 0xDC, 0xC4, 0x2588, 0x2022 };
static char like[] =			/* 0xA0 to 0xFF, with no accent */
	" !cL*Y|S\"ca<--r-'+23'uP.,1o>***?AAAAAAACEEEEIIIIDNOOOOOxOUUUUYPsaaaaaaaceeeeiiiidnooooo/ouuuuypy";
static char boxes[] =			/* 0x2500 to 0x257F, VT100's: less 96 */
	"qqxxqqxxqqxxllllkkkkmmmmjjjjttttttttuuuuuuuuwwwwwwwwvvvvvvvvnnnnnnnnnnnnnnnn"
	"qqxxqxlllkkkmmmjjjtttuuuwwwvvvnnnlkjm/\\xqxqxqxqxqxqx";

/* A character of many bytes.  One that is two cells wide is two, and one that
 * goes on the last one is nothing. */
void wide(u)
unsigned long u;
{
	int i, c = '?', n = 1;

	if (u >= 0x300 && u < 0x370 || u >= 0x200B && u <= 0x200F ||
	    u >= 0xFE00 && u <= 0xFE0F || u == 0xFEFF)
		return;
	for (i = 0; i < 32; i++)
		if (latin[i] == u)
			break;
	if (i < 32)
		c = 128 + i;
	else if (u >= 0xA0 && u < 0x100)
		c = u == 0xB0 ? 6 : u == 0xB1 ? 7 : u == 0xA3 ? 29 : u == 0xB7 ? 30 : like[(int)u - 0xA0];
	else if (u >= 0x2500 && u < 0x2580)
		c = (i = boxes[(int)u - 0x2500]) >= 96 ? i - 96 : i;
	else if (u >= 0x2580 && u < 0x25A0)
		c = u >= 0x2591 && u <= 0x2593 ? 1 : 158;
	else if (u >= 0x2010 && u <= 0x2015 || u == 0x2212)
		c = '-';
	else if (u >= 0x2018 && u <= 0x201B || u == 0x2032)
		c = '\'';
	else if (u >= 0x201C && u <= 0x201F || u == 0x2033)
		c = '"';
	else if (u == 0x2026)
		c = '.';
	else if (u == 0x2190 || u == 0x2039 || u == 0x25C0 || u == 0x276E)
		c = '<';
	else if (u == 0x2192 || u == 0x203A || u == 0x25B6 || u == 0x276F || u == 0x279C)
		c = '>';
	else if (u == 0x2191 || u == 0x25B2)
		c = '^';
	else if (u == 0x2193 || u == 0x25BC)
		c = 'v';
	else if (u == 0x2713 || u == 0x2714)
		c = '+';
	else if (u == 0x2717 || u == 0x2718 || u == 0x2715 || u == 0x2716)
		c = 'x';
	else if (u >= 0x25A0 && u < 0x2600)
		c = 159;
	else if (u == 0x2264 || u == 0x2265)
		c = u == 0x2264 ? 25 : 26;
	else if (u == 0x2260)
		c = 28;
	else if (u >= 0x1100 && u < 0x1160 || u >= 0x2E80 && u < 0xA4D0 ||
	    u >= 0xAC00 && u < 0xD7A4 || u >= 0xF900 && u < 0xFB00 ||
	    u >= 0xFF00 && u < 0xFF61 || u >= 0x1F300 && u < 0x1FB00)
		n = 2;
	while (n-- > 0)
		put(c);
}

/* How many of the `most' bytes at s are plain letters.  s is in this program's
 * own bank, as all that is read is. */
int run_at, run_n;

int run(s, most)
unsigned char *s;
int most;
{
	run_at = (int)(long)s;
	run_n = most;
	__asm("LDX run_at", "LDY run_n", "SEP #$20", "MX %10",
	    "@trun_l", "LDA |$0000,X", "CMP #$20", "BCC @trun_e", "CMP #$7F", "BCS @trun_e",
	    "INX", "DEY", "BNE @trun_l",
	    "@trun_e", "REP #$20", "MX %00", "STX run_n");
	return run_n - run_at;
}

void feed(s, n)
unsigned char *s;
int n;
{
	int c, k;

	while (n > 0) {
		/* A run of plain letters goes straight to its line. */
		if (state == 0 && !wrap && !more && !(gl ? g1 : g0) && cc < cols - 1 &&
		    (k = run(s, lim(cols - 1 - cc, 1, n))) > 0) {
			memcpy((char *)&scr[cr]->c[cc], (char *)s, k);
			tint(scr[cr], cc, cc + k, color);
			touch(cr, cc, cc + k);
			cc += k;
			s += k;
			n -= k;
			lastc = s[-1];
			continue;
		}
		n--;
		c = *s++;
		if (c >= 128 && state == 0) {
			if (c < 192) {
				if (more == 0)
					continue;
				uni = uni << 6 | (c & 63);
				if (--more == 0)
					wide(uni);
			} else {
				more = c < 224 ? 1 : c < 240 ? 2 : 3;
				uni = c & (63 >> more);
			}
			continue;
		}
		more = 0;
		if (c < ' ' && (state != 4 || c == 27 || c == 24)) {
			switch (c) {
			case 8: if (cc > 0) cc--; wrap = 0; break;
			case 9: cc = lim((cc | 7) + 1, 0, cols - 1); break;
			case 10: case 11: case 12: down(); wrap = 0; break;
			case 13: cc = 0; wrap = 0; break;
			case 14: gl = 1; break;
			case 15: gl = 0; break;
			case 27: state = 1; break;
			}
			continue;
		}
		switch (state) {
		case 0:
			if (c != 127)
				put(c);
			break;
		case 1:
			state = 0;
			switch (c) {
			case '[':
				state = 2;
				npar = priv = mid = 0;
				memset((char *)par, 0, sizeof par);
				break;
			case ']': case 'P': case 'X': case '^': case '_': state = 4; break;
			case '(': state = 5; break;
			case ')': state = 6; break;
			case '#': case '*': case '+': case '%': state = 7; break;
			case '7': sr = cr; sc = cc; scolor = color; break;
			case '8': cr = sr; cc = sc; color = scolor; wrap = 0; break;
			case 'D': down(); break;
			case 'E': down(); cc = 0; break;
			case 'M':
				if (cr == top)
					roll(top, bot, -1);
				else if (cr > 0)
					cr--;
				break;
			case 'c':
				top = 0;
				bot = rows - 1;
				npar = 0;
				nowrap = bracket = appl = hide = 0;
				sgr();
				for (cr = rows - 1; cr > 0; cr--)
					blank(cr, 0, cols);
				blank(0, 0, cols);
				cc = 0;
				break;
			}
			break;
		case 2:
			if (c >= '0' && c <= '9') {
				if (npar == 0)
					npar = 1;
				if (npar <= 16)
					par[npar - 1] = par[npar - 1] * 10 + c - '0';
			} else if (c == ';' || c == ':') {
				npar = npar ? npar + 1 : 2;
				if (npar > 16)
					npar = 16;
			} else if (c >= '<' && c <= '?')
				priv = c;
			else if (c < '0')
				mid = c;
			else if (c >= '@') {
				state = 0;
				csi(c);
			}
			break;
		case 4:				/* a title, or a question: to BEL or ESC \ */
			if (c == 7)
				state = 0;
			break;
		case 5: g0 = c == '0'; state = 0; break;
		case 6: g1 = c == '0'; state = 0; break;
		default: state = 0;
		}
	}
}

/* The choice is of cells a to b now; what that changes is to be drawn. */
void choose(a, b)
int a, b;
{
	int r;

	for (r = 0; r < rows; r++)
		if ((s0 < s1 && r >= s0 / cols && r <= (s1 - 1) / cols) ||
		    (a < b && r >= a / cols && r <= (b - 1) / cols))
			touch(r, 0, cols);
	s0 = a;
	s1 = b;
}

/* What is chosen goes to the server: lines without the blanks at their ends. */
void cut()
{
	static char s[1200];
	int r, a, b, n = 0;

	for (r = s0 / cols; r <= (s1 - 1) / cols; r++) {
		a = r == s0 / cols ? s0 % cols : 0;
		b = r == (s1 - 1) / cols ? (s1 - 1) % cols + 1 : cols;
		while (b > a && scr[r]->c[b - 1] == ' ')
			b--;
		if (n + b - a + 1 >= sizeof s)
			break;
		memcpy(&s[n], (char *)&scr[r]->c[a], b - a);
		n += b - a;
		if (r < (s1 - 1) / cols)
			s[n++] = '\r';
	}
	if (n)
		ws_cut(s, n);
}

/* The cell at (x, y) of the window, counted from the first. */
int cell(x, y)
int x, y;
{
	return lim(y < 0 ? 0 : y / 16, 0, rows - 1) * cols + lim(x < OX ? 0 : (x - OX) / 8, 0, cols - 1);
}

/* Cells a to b of a line, a piece of one color at a time. */
void drawrow(r, a, b)
int r, a, b;
{
	struct row *p;
	int n, col, end, at = r * cols;

	if (r < back) {				/* from before the top */
		n = hp - back + r;
		ws_text(win, OX + a * 8, r * 16, F_TERM, PLAIN, (char *)&hist[n < 0 ? n + HIST : n][a], b - a);
		return;
	}
	p = scr[r - back];

	while (a < b) {
		col = p->col[a];
		end = b;
		if (s0 < s1) {
			if (at + a < s0)
				end = s0 - at;
			else if (at + a < s1) {
				end = s1 - at;
				for (n = a; n < b && n < end; n++)
					;
				ws_text(win, OX + a * 8, r * 16, F_TERM, C_BLACK | C_LIGHT << 8, (char *)&p->c[a], n - a);
				a = n;
				continue;
			}
			if (end > b)
				end = b;
		}
		n = end;
		if (!p->one)
			for (n = a + 1; n < end && p->col[n] == col; n++)
				;
		ws_text(win, OX + a * 8, r * 16, F_TERM, col, (char *)&p->c[a], n - a);
		a = n;
	}
}

/* The scroller: a knob as long as the part that is seen, and two arrows. */
int knob(len)
int *len;
{
	int high = rows * 16 - 36;

	*len = (int)((long)high * rows / (rows + hn));
	if (*len < 14)
		*len = 14;
	return hn ? (int)((long)(high - *len) * (hn - back) / hn) : 0;
}

void drawbar()
{
	int y, len, i, foot = rows * 16 - 36;

	barred = 0;
	y = knob(&len);
	ws_fill(win, 0, 0, OX - 2, foot, C_DARK + 2);
	ws_fill(win, OX - 2, 0, 1, rows * 16, C_BLACK);
	ws_fill(win, OX - 1, 0, 1, rows * 16, C_WHITE);
	if (hn) {
		ws_fill(win, 0, y, OX - 2, len, C_LIGHT);
		ws_bevel(win, 0, y, OX - 2, len, 0);
	}
	for (i = 0; i < 2; i++) {
		y = foot + i * 18;
		ws_fill(win, 0, y, OX - 2, 18, C_LIGHT);
		ws_bevel(win, 0, y, OX - 2, 18, 0);
	}
	for (i = 0; i < 4; i++) {
		ws_fill(win, 7 - i, foot + 6 + i, 2 * i + 2, 1, C_BLACK);
		ws_fill(win, 7 - i, foot + 18 + 10 - i, 2 * i + 2, 1, C_BLACK);
	}
}

/* Look back by n lines. */
void look(n)
int n;
{
	int r;

	n = lim(n, 0, hn);
	if (n == back)
		return;
	back = n;
	s0 = s1 = 0;
	dr = -1;
	for (r = 0; r < rows; r++)
		drawrow(r, 0, cols);
	for (r = 0; r < rows; r++)
		scr[r]->lo = scr[r]->hi = 0;
	up = 0;
	drawbar();
}

/* The button is down in the scroller at y. */
void scroller(y)
int y;
{
	int len, at = knob(&len), foot = rows * 16 - 36;

	if (y >= foot)
		look(y < foot + 18 ? back + 1 : back - 1);
	else if (y < at)
		look(back + rows - 1);
	else if (y >= at + len)
		look(back - rows + 1);
	else
		holds = y - at + 1;
}

void draw()
{
	struct row *p;
	int r, col;

	if (dr >= 0) {				/* the cursor's cell, as it is */
		dr -= up;
		if (dr >= 0)
			touch(dr, dc, dc + 1);
		dr = -1;
	}
	if (up >= rows)
		for (r = 0; r < rows; r++)
			touch(r, 0, cols);
	else if (up > 0)
		ws_copy(win, OX, 0, cols * 8, (rows - up) * 16, OX, up * 16);
	up = 0;
	for (r = 0; r < rows; r++) {
		p = scr[r];
		if (p->lo < p->hi)
			drawrow(r, p->lo, p->hi);
		p->lo = p->hi = 0;
	}
	if (barred)
		drawbar();
	if (!hide && !back) {
		dr = cr;
		dc = cc;
		p = scr[cr];
		col = p->col[cc];
		if (focus)
			ws_text(win, OX + cc * 8, cr * 16, F_TERM, C_WHITE | C_BLACK << 8, (char *)&p->c[cc], 1);
		else
			ws_fill(win, OX + cc * 8, cr * 16 + 14, 8, 2, C_DARK);
	}
	ws_flush();
}

/* Another size: the last lines stay, and the program is told (SIGWINCH). */
void resize(w, h)
int w, h;
{
	struct winsize ws;
	struct row *p;
	int r, i, c = lim((w - OX) / 8, 20, MAXC), n = lim(h / 16, 3, MAXR);

	for (i = 0; i < MAXR; i++)		/* columns not filled yet count now */
		line[i].one = 0;
	while (cr >= n) {			/* the top goes, not the prompt */
		p = scr[0];
		for (i = 0; i < rows - 1; i++)
			scr[i] = scr[i + 1];
		scr[rows - 1] = p;
		cr--;
	}
	for (r = rows; r < n; r++) {
		scr[r] = 0;
		for (p = line; scr[r] == 0; p++) {
			for (i = 0; i < r && scr[i] != p; i++)
				;
			if (i == r)
				scr[r] = p;
		}
		blank(r, 0, MAXC);
	}
	for (r = 0; r < rows && r < n; r++)
		if (c > cols)
			blank(r, cols, c);
	rows = n;
	cols = c;
	for (r = 0; r < rows; r++)
		scr[r]->lo = scr[r]->hi = 0;
	top = up = wrap = 0;
	bot = rows - 1;
	cc = lim(cc, 0, cols - 1);
	dr = -1;
	s0 = s1 = 0;
	ws.ws_row = rows;
	ws.ws_col = cols;
	ws.ws_xpixel = ws.ws_ypixel = 0;
	ioctl(pty, TIOCSWINSZ, (char *)&ws);
	barred = 1;
	ws_req(WS_SIZE, win, 2, OX + cols * 8, rows * 16, 0, 0, 0);
}

/* A pty, and the shell on it. */
int begin(argv)
char **argv;
{
	static char name[] = "/dev/ptyXX";
	struct passwd *pw;
	struct winsize ws;
	struct sgttyb b;
	char *sh, *arg[4];
	int i, fd, pid;

	for (i = 0; i < 64; i++) {
		name[5] = 'p';
		name[8] = 'p' + (i >> 4);
		name[9] = "0123456789abcdef"[i & 15];
		if ((pty = open(name, O_RDWR, 0)) < 0)
			continue;
		/* The line may be another user's: a login that was cut off leaves it
		 * so.  2.11BSD's script(1) looks as well (getmaster). */
		name[5] = 't';
		if (access(name, R_OK|W_OK) == 0)
			break;
		close(pty);
	}
	if (i == 64)
		return -1;
	pw = getpwuid(getuid());
	if ((child = fork()) != 0)
		return child;
	signal(SIGPIPE, SIG_DFL);
	signal(SIGINT, SIG_DFL);
	signal(SIGQUIT, SIG_DFL);
	signal(SIGTSTP, SIG_DFL);
	if ((fd = open("/dev/tty", O_RDWR, 0)) >= 0) {
		ioctl(fd, TIOCNOTTY, (char *)0);
		close(fd);
	}
	setpgrp(0, 0);
	if ((fd = open(name, O_RDWR, 0)) < 0)
		_exit(1);
	pid = getpid();
	ioctl(fd, TIOCSPGRP, (char *)&pid);
	setpgrp(0, pid);
	ioctl(fd, TIOCGETP, (char *)&b);
	b.sg_flags = CRMOD | XTABS | ANYP | ECHO;
	ioctl(fd, TIOCSETP, (char *)&b);
	i = LPASS8;				/* UTF-8 is eight bits */
	ioctl(fd, TIOCLBIS, (char *)&i);
	ws.ws_row = rows;
	ws.ws_col = cols;
	ws.ws_xpixel = ws.ws_ypixel = 0;
	ioctl(fd, TIOCSWINSZ, (char *)&ws);
	for (i = 0; i < 3; i++)
		dup2(fd, i);
	for (i = 3; i < 30; i++)
		close(i);
	setenv("TERM", "xterm-256color", 1);
	if (pw)
		chdir(pw->pw_dir);
	if (argv) {
		execvp(argv[0], argv);
		perror(argv[0]);
		sleep(3);
		_exit(1);
	}
	sh = pw && pw->pw_shell[0] ? pw->pw_shell : "/bin/sh";
	arg[0] = strrchr(sh, '/') ? strrchr(sh, '/') + 1 : sh;
	arg[1] = 0;
	{
		static char login[24];

		login[0] = '-';
		strncpy(&login[1], arg[0], 22);
		arg[0] = login;
	}
	execv(sh, arg);
	_exit(1);
}

int main(argc, argv)
int argc;
char **argv;
{
	static unsigned char buf[1024];
	struct ws_event e;
	struct timeval tv;
	fd_set fds;
	int i, n, got, r;
	char *title = "Terminal";

	if (argc > 3 && strcmp(argv[1], "-T") == 0) {
		title = argv[2];
		argv += 2;
		argc -= 2;
	}
	argv = argc > 2 && strcmp(argv[1], "-e") == 0 ? argv + 2 : (char **)0;
	if (ws_connect() < 0) {
		fprintf(stderr, "term: no window server; start workspace\n");
		return 1;
	}
	signal(SIGPIPE, SIG_IGN);
	for (i = 0; i < rows; i++) {
		scr[i] = &line[i];
		blank(i, 0, cols);
	}
	ws_menu("0 Terminal\n0 Info\n1iTerminal\n0 Edit\n1aSelect All\n1vPaste\n0 Shell\n1nNew Window\n1cClear\n0xClose\n");
	win = ws_open(-1, -1, OX + cols * 8, rows * 16, WF_SIZE, title);
	ws_flush();
	if (begin(argv) < 0) {
		feed((unsigned char *)"term: there is no room for another program; close a window", 58);
		draw();
		while (ws_next(&e) && e.what != WE_CLOSE)
			if (e.what == WE_EXPOSE)
				for (r = 0; r < rows; r++)
					drawrow(r, 0, cols);
		return 1;
	}
	got = 0;
	for (;;) {
		FD_ZERO(&fds);
		FD_SET(ws_fd, &fds);
		FD_SET(pty, &fds);
		/* With something to draw, see first if there is more: at once after
		 * a few letters, two ticks on when they come in a stream. */
		tv.tv_sec = 0;
		tv.tv_usec = got > 60 ? 33000 : 0;
		n = select(32, &fds, (fd_set *)0, (fd_set *)0, got ? &tv : (struct timeval *)0);
		if (n == 0 || got > 4000) {
			draw();
			got = 0;
			if (n == 0)
				continue;
		}
		if (n < 0)
			continue;
		if (FD_ISSET(pty, &fds)) {
			n = read(pty, (char *)buf, sizeof buf);
			if (n <= 0)
				return 0;
			if (s0 < s1)
				choose(0, 0);
			look(0);
			feed(buf, n);
			got += n;
		}
		if (!FD_ISSET(ws_fd, &fds))
			continue;
		do {
			if (!ws_next(&e))
				return 0;
			switch (e.what) {
			case WE_EXPOSE:
				ws_clip(win, e.a[0], e.a[1], e.a[2], e.a[3]);
				i = e.a[0] < OX ? 0 : (e.a[0] - OX) >> 3;
				n = lim((e.a[0] + e.a[2] - OX + 7) >> 3, 0, cols);
				for (r = e.a[1] >> 4; r < rows && r * 16 < e.a[1] + e.a[3]; r++)
					drawrow(r, i, n);
				if (e.a[0] < OX)
					drawbar();
				ws_clip(win, 0, 0, OX + cols * 8, rows * 16);
				got++;
				break;
			case WE_KEY:
				if (appl && e.n >= 3)	/* arrows, as they were asked for */
					for (i = 0; i + 2 < e.n; i++)
						if (e.s[i] == 27 && e.s[i + 1] == '[' && e.s[i + 2] >= 'A' && e.s[i + 2] <= 'D')
							e.s[i + 1] = 'O';
				write(pty, e.s, e.n);
				break;
			case WE_DOWN:
				if (e.a[0] < OX) {
					scroller(e.a[1]);
					break;
				}
				if (back)
					break;
				from = last = cell(e.a[0], e.a[1]);
				choose(0, 0);
				if (e.a[2] > 1) {		/* a word; a line */
					i = n = from;
					while (i % cols > 0 && (e.a[2] > 2 || scr[i / cols]->c[(i - 1) % cols] != ' '))
						i--;
					while (n % cols < cols - 1 && (e.a[2] > 2 || scr[n / cols]->c[(n + 1) % cols] != ' '))
						n++;
					choose(i, n + 1);
				}
				got++;
				break;
			case WE_DRAG:
				if (holds) {
					i = knob(&n);
					i = e.a[1] - holds + 1;		/* where its top is to be */
					n = rows * 16 - 36 - n;
					if (n > 0)
						look(hn - (int)((long)lim(i, 0, n) * hn / n));
					break;
				}
				n = cell(e.a[0], e.a[1]);
				if (from >= 0 && n != last) {
					last = n;
					if (n < from)
						choose(n, from + 1);
					else
						choose(from, n + 1);
					got++;
				}
				break;
			case WE_UP:
				holds = 0;
				if (s0 < s1)
					cut();
				from = -1;
				break;
			case WE_PASTE:
				if (bracket)
					answer("\033[200~");
				write(pty, e.s, e.n);
				if (bracket)
					answer("\033[201~");
				break;
			case WE_FOCUS:
				focus = e.a[0];
				got++;
				break;
			case WE_SIZE:
				resize(e.a[0], e.a[1]);
				got++;
				break;
			case WE_CLOSE:
				return 0;
			case WE_MENU:
				if (e.a[0] == 'x')
					return 0;
				if (e.a[0] == 'n' && fork() == 0) {
					execl("/usr/fgx/bin/term", "term", (char *)0);
					_exit(1);
				}
				if (e.a[0] == 'v')
					ws_req(WS_PASTE, win, 0, 0, 0, 0, 0, 0);
				if (e.a[0] == 'a') {
					choose(0, rows * cols);
					cut();
					got++;
				}
				if (e.a[0] == 'c') {
					feed((unsigned char *)"\033[H\033[2J", 7);
					answer("\r");
					got++;
				}
				break;
			}
		} while (ws_pending());
		ws_flush();
	}
}
