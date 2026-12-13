/* term -- a terminal in a window: a login shell, or with -e a command.
 *
 * FGX-Provenance: none.  Original FGX code.
 *
 * A VT100 with xterm's colors, 80x24 until it is pulled to another size.  What the shell writes goes into cells,
 * and the window is drawn when there is no more of it for the moment, so a
 * long listing is not drawn line by line.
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
} line[MAXR], *scr[MAXR];

int rows = 24, cols = 80;

unsigned char hist[HIST][MAXC];		/* a ring: the next goes at hp */
int hn, hp, back;			/* lines there; lines looked back by */
int holds, barred;			/* the scroller's knob is held; it is to be drawn */

int win, pty, child;
int cr, cc, wrap, color = PLAIN, fg = C_BLACK, bg = C_WHITE, inv, bold;
int top, bot = 23;		/* the scrolling region */
int hide, g0, g1, gl, appl;
int sr, sc, scolor = PLAIN;		/* saved cursor */
int up;					/* lines scrolled since the last drawing */
int dr = -1, dc;			/* the cursor, as drawn */
int focus = 1;
int state, par[8], npar, priv;
int from = -1, last, s0, s1;		/* chosen: cells s0 to s1; the mouse's first and last */

/* xterm's first sixteen, as ink on white. */
int ansi[16] = { C_BLACK, 160, 28, 136, 20, 127, 30, 250, 243, 196, 34, 178, 27, 201, 37, C_WHITE };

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

void blank(r, a, b)
int r, a, b;
{
	int i, col = C_BLACK | bg << 8;

	if (a >= b)
		return;
	memset((char *)&scr[r]->c[a], ' ', b - a);
	for (i = a; i < b; i++)
		scr[r]->col[i] = col;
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
		for (i = a; i < b; i++)
			scr[i] = scr[i + 1];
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
	color = inv ? b | f << 8 : f | b << 8;
}

void sgr()
{
	int i, n;

	if (npar == 0)
		npar = 1;
	for (i = 0; i < npar; i++) {
		n = par[i];
		if (n == 0) {
			fg = C_BLACK;
			bg = C_WHITE;
			inv = bold = 0;
		} else if (n == 1)
			bold = 1;
		else if (n == 22)
			bold = 0;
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
				fg = par[i + 2] & 255;
			else
				bg = par[i + 2] & 255;
			i += 2;
		}
	}
	paintcolor();
}

int lim(n, lo, hi)
int n, lo, hi;
{
	return n < lo ? lo : n > hi ? hi : n;
}

void answer(s)
char *s;
{
	write(pty, s, strlen(s));
}

void csi(c)
int c;
{
	int n, i, p1;
	char s[24];
	struct row *r = scr[cr];

	n = npar > 0 && par[0] > 0 ? par[0] : 1;
	p1 = npar > 1 && par[1] > 0 ? par[1] : 1;
	wrap = 0;
	switch (c) {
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
		if (n == 0) {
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
		for (i = cc; i < cols - n; i++) {
			r->c[i] = r->c[i + n];
			r->col[i] = r->col[i + n];
		}
		touch(cr, cc, cols);
		blank(cr, cols - n, cols);
		break;
	case '@':
		n = lim(n, 1, cols - cc);
		for (i = cols - 1; i >= cc + n; i--) {
			r->c[i] = r->c[i - n];
			r->col[i] = r->col[i - n];
		}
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
			else if (par[i] == 1049 || par[i] == 47) {
				for (n = 0; n < rows; n++)
					blank(n, 0, cols);
				if (c == 'h') {
					sr = cr;
					sc = cc;
				} else {
					cr = 0;
					cc = 0;
				}
			}
		break;
	case 'n':
		if (par[0] == 6) {
			sprintf(s, "\033[%d;%dR", cr + 1, cc + 1);
			answer(s);
		} else
			answer("\033[0n");
		break;
	case 'c': answer("\033[?1;2c"); break;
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
	if ((gl ? g1 : g0) && c >= 96 && c < 127)
		c -= 96;			/* line drawing */
	r = scr[cr];
	r->c[cc] = c;
	r->col[cc] = color;
	touch(cr, cc, cc + 1);
	if (cc == cols - 1)
		wrap = 1;
	else
		cc++;
}

void feed(s, n)
unsigned char *s;
int n;
{
	register unsigned char *to;
	register int *col;
	int c, k, room;

	while (n-- > 0) {
		c = *s++ & 127;
		/* A run of plain letters goes straight to its line. */
		if (state == 0 && c >= ' ' && c != 127 && !wrap && !(gl ? g1 : g0) &&
		    (room = cols - 1 - cc) > 0) {
			to = &scr[cr]->c[cc];
			col = &scr[cr]->col[cc];
			*to++ = c;
			*col++ = color;
			for (k = 1; k < room && n > 0 && *s >= ' ' && *s < 127; k++) {
				*to++ = *s++;
				*col++ = color;
				n--;
			}
			touch(cr, cc, cc + k);
			cc += k;
			continue;
		}
		if (state != 4 && c < ' ') {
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
				npar = priv = 0;
				memset((char *)par, 0, sizeof par);
				break;
			case ']': state = 4; break;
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
				if (npar <= 8)
					par[npar - 1] = par[npar - 1] * 10 + c - '0';
			} else if (c == ';') {
				npar = npar ? npar + 1 : 2;
				if (npar > 8)
					npar = 8;
			} else if (c >= '<' && c <= '?')
				priv = c;
			else if (c >= '@') {
				state = 0;
				csi(c);
			}
			break;
		case 4:				/* a title: to BEL or ESC \ */
			if (c == 7 || c == '\\')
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
		if ((pty = open(name, O_RDWR, 0)) >= 0)
			break;
	}
	if (i == 64)
		return -1;
	name[5] = 't';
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
	ws.ws_row = rows;
	ws.ws_col = cols;
	ws.ws_xpixel = ws.ws_ypixel = 0;
	ioctl(fd, TIOCSWINSZ, (char *)&ws);
	for (i = 0; i < 3; i++)
		dup2(fd, i);
	for (i = 3; i < 30; i++)
		close(i);
	setenv("TERM", "xterm", 1);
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
				write(pty, e.s, e.n);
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
