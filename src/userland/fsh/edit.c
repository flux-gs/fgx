/* SPDX-License-Identifier: BSD-2-Clause
 * SPDX-FileCopyrightText: Copyright (c) 2026 flux and the FGX contributors
 *
 * edit.c -- the line editor, with zsh's emacs keys, its history keys and its ^R.
 *
 * line[] is what is typed.  Rows and columns are counted from the prompt's first
 * column; the terminal needs no more than ESC [ A, B, C, J and K.
 */
#include "fsh.h"

#define K_UP	256
#define K_DOWN	257
#define K_LEFT	258
#define K_RIGHT	259
#define K_HOME	260
#define K_END	261
#define K_DEL	262
#define K_PASTE	263
#define K_WLEFT	264
#define K_WRIGHT 265
#define K_WDEL	266
#define K_LAST	267
#define K_NONE	268
#define K_EOF	269
#define K_BSW	270

#define NKILL	256
#define NFIND	40

char line[NLINE];
int len, cur;
int cols = 80, lines = 24;
char pbuf[NPROMPT];			/* the prompt's last row; its width */
int pwide;

static int row, col;			/* where the cursor is */
static int bottom;			/* the last row that has something */
static char killbuf[NKILL];
static int killed;			/* the last key killed: the next adds to it */
static char *below;			/* a row under the line: ^R's */
static volatile int winch;
static int quiet;			/* no time for jobs: a question is asked */
static int at;				/* the history entry line[] is from; -1: none */

/* ^R: what is looked for, and each step's place, to go back. */
static char find[NFIND], lastfind[NFIND];
static int nfind;
static struct {
	int at, off;			/* the entry in hist[], the place in it */
	char fail, more;		/* more: this step was a character */
} steps1[NFIND * 2];
static int nsteps1;

static void onwinch(n)
int n;
{
	winch = 1;
}

static void size()
{
	struct winsize ws;

	winch = 0;
	if (ioctl(ttyfd, TIOCGWINSZ, (char *)&ws) == 0 && ws.ws_col > 10) {
		cols = ws.ws_col;
		lines = ws.ws_row;
	}
}

static void heard();

static int byte()
{
	unsigned char c;
	int n;

	flush();
	for (;;) {
		if (chld && !quiet)
			heard();
		n = read(ttyfd, &c, 1);
		if (n == 1)
			return c;
		if (n < 0 && errno == EINTR && !winch)
			continue;
		return n < 0 && errno == EINTR ? K_NONE : K_EOF;
	}
}

static int key()
{
	int c, n, m;

	if ((c = byte()) != 27)
		return c;
	c = byte();
	if (c == '[' || c == 'O') {
		n = m = 0;
		while ((c = byte()) >= '0' && c <= '9' || c == ';')
			if (c == ';')
				m = n, n = 0;
			else
				n = n * 10 + c - '0';
		if (m && n >= 3 && (c == 'C' || c == 'D'))	/* with Option or Control */
			return c == 'C' ? K_WRIGHT : K_WLEFT;
		switch (c) {
		case 'A': return K_UP;
		case 'B': return K_DOWN;
		case 'C': return K_RIGHT;
		case 'D': return K_LEFT;
		case 'H': return K_HOME;
		case 'F': return K_END;
		case '~':
			return n == 200 ? K_PASTE : n == 3 ? K_DEL : n == 1 || n == 7 ? K_HOME :
			    n == 4 || n == 8 ? K_END : K_NONE;
		}
		return K_NONE;
	}
	switch (c) {
	case 'b': case 'B': return K_WLEFT;
	case 'f': case 'F': return K_WRIGHT;
	case 'd': case 'D': return K_WDEL;
	case '.': case '_': return K_LAST;
	case 127: case 8: return K_BSW;
	}
	return K_NONE;
}

/* ---- the screen ---- */

static void esc(n, c)
int n, c;
{
	outc(27);
	outc('[');
	if (n != 1)
		outn((long)n);
	outc(c);
}

static void go(r, c)
int r, c;
{
	if (r < row)
		esc(row - r, 'A');
	else if (r > row)
		esc(r - row, 'B');
	if (c == 0 && col != 0)
		outc('\r');
	else if (c < col && col - c < 4)
		for (; col > c; col--)
			outc('\b');
	else if (c < col) {
		outc('\r');
		esc(c, 'C');
	} else if (c > col)
		esc(c - col, 'C');
	row = r;
	col = c;
}

/* The columns c takes. */
static int wide(c)
int c;
{
	c &= 255;
	return c < 32 || c == 127 ? 2 : (c & 0xC0) == 0x80 ? 0 : 1;
}

/* Where line[i] is. */
static int prow, pcol;
static void place(i)
int i;
{
	int j, c;

	prow = pwide / cols;
	pcol = pwide % cols;
	for (j = 0; j < i; j++) {
		c = line[j];
		if (c == '\n') {
			prow++;
			pcol = 0;
			continue;
		}
		pcol += wide(c);
		if (pcol >= cols) {
			prow++;
			pcol -= cols;
		}
	}
}

/* c on the screen, the cursor after it.  Some terminals wait at the right edge with
 * the next row until something comes: a space and \r make it come. */
static void show1(c)
int c;
{
	int w;

	c &= 255;
	if (c == '\n') {
		esc(1, 'K');
		outc('\r');
		outc('\n');
		row++;
		col = 0;
		return;
	}
	w = wide(c);
	if (w == 2) {
		outc('^');
		outc(c ^ 64);
	} else
		outc(c);
	col += w;
	if (col >= cols) {
		outc(' ');
		outc('\r');
		row++;
		col = 0;
	}
}

/* line[] from i on, and what is under it; the cursor to where it belongs. */
static void draw(i)
int i;
{
	char *s;

	place(i);
	go(prow, pcol);
	for (; i < len; i++)
		show1(line[i]);
	if (below) {
		esc(1, 'K');
		outc('\r');
		outc('\n');
		row++;
		col = 0;
		for (s = below; *s; s++)
			show1(*s);
	}
	esc(1, row < bottom ? 'J' : 'K');
	bottom = row;
	place(cur);
	go(prow, pcol);
}

/* All of it anew, where the cursor's row is the prompt's. */
static void redraw()
{
	outs(pbuf);
	row = pwide / cols;
	col = pwide % cols;
	if (col == 0 && pwide)
		outs(" \r");
	draw(0);
}

/* A job has ended or stopped while someone types: that, and the line again. */
static void heard()
{
	if (!news())
		return;
	place(len);
	go(prow, pcol);
	esc(1, 'J');
	outs("\r\n");
	announce();
	row = col = bottom = 0;
	redraw();
	flush();
}

static void beep()
{
	outc(7);
}

/* ---- changing the line ---- */

static void insert(s, n)
char *s;
int n;
{
	int at;

	if (len + n >= NLINE) {
		beep();
		return;
	}
	bcopy(line + cur, line + cur + n, len - cur);
	bcopy(s, line + cur, n);
	at = cur;
	len += n;
	cur += n;
	if (cur == len && n == 1 && wide(*s) && *s != '\n' && !below) {
		show1(*s);
		if (row > bottom)
			bottom = row;
	} else
		draw(at);
}

/* The characters from a to b go, to the kill buffer if keep: after what is there (1)
 * or before it (-1). */
static void cut(a, b, keep)
int a, b, keep;
{
	int n, k;

	n = b - a;
	if (n <= 0)
		return;
	if (keep) {
		k = killed ? strlen(killbuf) : 0;
		if (k + n < NKILL) {
			if (keep < 0) {
				bcopy(killbuf, killbuf + n, k);
				bcopy(line + a, killbuf, n);
			} else
				bcopy(line + a, killbuf + k, n);
			killbuf[k + n] = 0;
		}
	}
	bcopy(line + b, line + a, len - b);
	len -= n;
	cur = a;
	draw(a);
}

static void setline(s)
char *s;
{
	len = strlen(s);
	if (len >= NLINE)
		len = NLINE - 1;
	bcopy(s, line, len);
	cur = len;
}

/* oh-my-zsh's words: letters and digits. */
static int inword(c)
int c;
{
	return isname(c) && c != '_';
}

static int wordleft()
{
	int i;

	for (i = cur; i > 0 && !inword(line[i - 1]); i--)
		;
	for (; i > 0 && inword(line[i - 1]); i--)
		;
	return i;
}

static int wordright(end)
int end;
{
	int i;

	i = cur;
	if (end) {				/* what Esc-d takes */
		for (; i < len && !inword(line[i]); i++)
			;
		for (; i < len && inword(line[i]); i++)
			;
		return i;
	}
	for (; i < len && inword(line[i]); i++)
		;
	for (; i < len && !inword(line[i]); i++)
		;
	return i;
}

/* In a line of several rows, to the row above or below.  0: there is none. */
static int vert(up)
int up;
{
	int i, from, c;

	for (from = cur; from > 0 && line[from - 1] != '\n'; from--)
		;
	c = cur - from;
	if (up) {
		if (from == 0)
			return 0;
		for (i = from - 1; i > 0 && line[i - 1] != '\n'; i--)
			;
	} else {
		for (i = cur; i < len && line[i] != '\n'; i++)
			;
		if (i++ == len)
			return 0;
	}
	for (; c > 0 && i < len && line[i] != '\n'; c--)
		i++;
	cur = i;
	place(cur);
	go(prow, pcol);
	return 1;
}

/* A paste, to its ESC [ 201 ~, all at once. */
static void paste()
{
	static char b[64];
	int c, n;

	n = 0;
	for (;;) {
		if ((c = byte()) == 27) {
			byte();
			while ((c = byte()) != '~' && c < 256)
				;
			break;
		}
		if (c > 255)
			break;
		b[n++] = c == '\r' ? '\n' : c;
		if (n == sizeof b) {
			insert(b, n);
			n = 0;
		}
	}
	if (n)
		insert(b, n);
}

/* ---- ^R ---- */

/* The last place at or before `from' in s that has find[]; -1. */
static int has(s, from)
char *s;
int from;
{
	int i, n, k, any, a, b;

	n = nfind;
	any = 1;				/* capitals or not */
	for (k = 0; k < n; k++)
		if (find[k] >= 'A' && find[k] <= 'Z')
			any = 0;
	k = find[0] == '^';
	i = strlen(s) - (n - k);
	if (from < i)
		i = from;
	if (k && i > 0)
		i = 0;
	for (; i >= 0; i--) {
		for (n = k; n < nfind; n++) {
			a = s[i + n - k];
			b = find[n];
			if (any && a >= 'A' && a <= 'Z')
				a += 32;
			if (a != b)
				break;
		}
		if (n == nfind)
			return i;
	}
	return -1;
}

/* A search step: from hist[] entry `at' (its place `off' or before) to older ones.
 * other: not the entry that is shown. */
static int look(at, off, other)
int at, off, other;
{
	int k;

	for (; at >= 0; at = hprev(at), off = NLINE) {
		if (other && strlen(hist + at) == len && strncmp(hist + at, line, len) == 0)
			continue;
		if ((k = has(hist + at, off)) < 0)
			continue;
		setline(hist + at);
		cur = k;
		steps1[nsteps1].at = at;
		steps1[nsteps1].off = k;
		steps1[nsteps1].fail = 0;
		return 1;
	}
	return 0;
}

/* The key that ended it, for the editor to do. */
static int search()
{
	static char was[NLINE], msg[NFIND + 26];
	int c, wlen, wcur, n;

	bcopy(line, was, len);
	wlen = len;
	wcur = cur;
	nfind = 0;
	nsteps1 = 0;
	steps1[0].at = -1;			/* the line itself */
	steps1[0].off = cur;
	steps1[0].fail = 0;
	for (;;) {
		n = steps1[nsteps1].fail;
		strcpy(msg, n ? "failing bck-i-search: " : "bck-i-search: ");
		find[nfind] = 0;
		strcat(msg, find);
		strcat(msg, "_");
		below = msg;
		draw(0);
		c = key();
		if (c == K_NONE) {
			if (winch)
				break;
			continue;
		}
		if (c == 18) {				/* again */
			if (nfind == 0) {
				if (lastfind[0] == 0)
					continue;
				strcpy(find, lastfind);
				nfind = strlen(find);
				c = 0;
			} else {
				if (nsteps1 == NFIND * 2 - 1 || n) {
					beep();
					continue;
				}
				nsteps1++;
				steps1[nsteps1] = steps1[nsteps1 - 1];
				steps1[nsteps1].more = 0;
				c = steps1[nsteps1].at;
				if (!look(c < 0 ? hlast() : hprev(c), NLINE, 1)) {
					steps1[nsteps1].fail = 1;
					beep();
				}
				continue;
			}
		} else if (c == 127 || c == 8) {
			if (nsteps1 == 0) {
				beep();
				continue;
			}
			if (steps1[nsteps1].more)
				nfind = steps1[nsteps1].more - 1;
			nsteps1--;
			n = steps1[nsteps1].at;
			if (n < 0) {
				bcopy(was, line, wlen);
				len = wlen;
			} else
				setline(hist + n);
			cur = steps1[nsteps1].off;
			continue;
		} else if (c == 7 || c == 3) {
			bcopy(was, line, wlen);
			len = wlen;
			cur = wcur;
			nfind = nsteps1 = 0;
			c = K_NONE;
			break;
		} else if (c < 32 || c > 255)
			break;
		if (c) {
			if (nfind == NFIND - 1 || nsteps1 == NFIND * 2 - 1) {
				beep();
				continue;
			}
			find[nfind++] = c;
		}
		n = steps1[nsteps1].at;
		c = steps1[nsteps1].fail;
		nsteps1++;
		steps1[nsteps1] = steps1[nsteps1 - 1];
		steps1[nsteps1].more = nfind;
		if (c)
			continue;
		if (n < 0) {				/* the line that is typed first */
			line[len] = 0;
			if (len && (c = has(line, steps1[nsteps1].off)) >= 0) {
				cur = steps1[nsteps1].off = c;
				continue;
			}
			n = hlast();
			c = NLINE;
		} else
			c = steps1[nsteps1].off;
		if (!look(n, c, 0)) {
			steps1[nsteps1].fail = 1;
			beep();
		}
	}
	find[nfind] = 0;
	if (nfind)
		strcpy(lastfind, find);
	if (steps1[nsteps1].at >= 0)
		at = steps1[nsteps1].at;
	below = 0;
	draw(0);
	return c;
}

/* ---- the editor ---- */

/* A line into line[], a NUL after it.  1; 0 at the end (^D), -1 after ^C. */
int edline()
{
	static char typed[NLINE];		/* what Up began with */
	int c, n, pre, up, ncut, last, updown;
	char ch;

	catch(SIGWINCH, onwinch);
	size();
	ttysave();
	if (bracket)
		outs("\033[?2004h");
	len = cur = 0;
	below = 0;
	bottom = row = col = 0;
	killed = 0;
	at = -1;
	pre = up = last = updown = 0;
	redraw();
	for (;;) {
		c = key();
again:
		if (winch) {
			go(0, 0);
			size();
			esc(1, 'J');
			redraw();
			if (c == K_NONE)
				continue;
		}
		if (c != K_UP && c != K_DOWN && c != 16 && c != 14)
			updown = 0;
		if (c != K_LAST)
			last = 0;
		ncut = 0;
		switch (c) {
		case '\r':
		case '\n':
			cur = len;
			draw(len);
			n = 1;
			goto out;
		case 3:					/* ^C */
			cur = len;
			draw(len);
			n = -1;
			goto out;
		case 7:
			n = -1;
			goto out;
		case K_EOF:
			n = 0;
			goto out;
		case 4:					/* ^D */
			if (len == 0) {
				n = 0;
				goto out;
			}
			if (cur == len) {
				complete(1);
				break;
			}
			/* that and Delete */
		case K_DEL:
			if (cur < len)
				cut(cur, cur + 1, 0);
			else
				beep();
			break;
		case 127:
		case 8:
			if (cur == 0) {
				beep();
				break;
			}
			for (n = cur - 1; n > 0 && wide(line[n]) == 0; n--)
				;
			cut(n, cur, 0);
			break;
		case 1:
		case K_HOME:
			cur = 0;
			draw(len);
			break;
		case 5:
		case K_END:
			cur = len;
			draw(len);
			break;
		case 2:
		case K_LEFT:
			if (cur == 0) {
				beep();
				break;
			}
			for (cur--; cur > 0 && wide(line[cur]) == 0; cur--)
				;
			place(cur);
			go(prow, pcol);
			break;
		case 6:
		case K_RIGHT:
			if (cur == len) {
				beep();
				break;
			}
			for (cur++; cur < len && wide(line[cur]) == 0; cur++)
				;
			place(cur);
			go(prow, pcol);
			break;
		case K_WLEFT:
			cur = wordleft();
			place(cur);
			go(prow, pcol);
			break;
		case K_WRIGHT:
			cur = wordright(0);
			place(cur);
			go(prow, pcol);
			break;
		case 11:				/* ^K */
			cut(cur, len, 1);
			ncut = 1;
			break;
		case 21:				/* ^U: all of it */
			cut(0, len, -1);
			ncut = 1;
			break;
		case 23:				/* ^W */
		case K_BSW:
			cut(wordleft(), cur, -1);
			ncut = 1;
			break;
		case K_WDEL:
			cut(cur, wordright(1), 1);
			ncut = 1;
			break;
		case 25:				/* ^Y */
			insert(killbuf, strlen(killbuf));
			break;
		case 20:				/* ^T */
			if (len < 2) {
				beep();
				break;
			}
			if (cur == 0)
				cur = 1;
			if (cur == len)
				cur--;
			ch = line[cur];
			line[cur] = line[cur - 1];
			line[cur - 1] = ch;
			cur++;
			draw(cur - 2);
			break;
		case 12:				/* ^L */
			outs("\033[H\033[J");
			row = col = bottom = 0;
			redraw();
			break;
		case 22:				/* ^V */
			if ((c = byte()) < 256) {
				ch = c;
				insert(&ch, 1);
			}
			break;
		case 9:
			complete(0);
			break;
		case K_UP:
		case 16:
		case K_DOWN:
		case 14:
			if (updown == 0 && (c == K_UP || c == K_DOWN) && vert(c == K_UP))
				break;
			/* Those that begin with what is before the cursor, from the
			 * place in the history where line[] is. */
			line[len] = 0;
			if (at < 0 && !updown)
				strcpy(typed, line);
			if (!updown)
				pre = c == 16 || c == 14 ? 0 : cur;
			updown = 1;
			n = at;
			for (;;) {
				if (c == K_UP || c == 16)
					n = n < 0 ? hlast() : hprev(n);
				else
					n = n < 0 ? -1 : hnext(n);
				if (n < 0 || strncmp(hist + n, line, pre) == 0 &&
				    strcmp(hist + n, line) != 0)
					break;
			}
			if (n >= 0)
				setline(hist + n);
			else if ((c == K_DOWN || c == 14) && at >= 0 &&
			    strncmp(typed, line, pre) == 0)
				setline(typed);
			else {
				beep();
				break;
			}
			at = n;
			if (c == K_UP || c == 16)	/* the next Up leaves it */
				for (cur = 0; cur < len && line[cur] != '\n'; cur++)
					;
			draw(0);
			break;
		case K_LAST:				/* Esc-. */
			n = last ? last : hlast() + 1;
			if (n <= 0) {
				beep();
				break;
			}
			if (last) {
				n = hprev(n - 1) + 1;
				if (n <= 0) {
					beep();
					break;
				}
				bcopy(line + cur, line + up, len - cur);
				len -= cur - up;
				cur = up;
			}
			last = n;
			up = cur;
			{
				char *s, *e;

				e = hist + n - 1;
				e += strlen(e);
				for (s = e; s > hist + n - 1 && s[-1] != ' '; s--)
					;
				insert(s, (int)(e - s));
				draw(up);
			}
			break;
		case 18:
			c = search();
			goto again;
		case K_PASTE:
			paste();
			break;
		case K_NONE:
			break;
		default:
			if (c < 32 || c > 255) {
				beep();
				break;
			}
			ch = c;
			insert(&ch, 1);
		}
		killed = ncut;
	}
out:
	if (n) {
		if (n < 0)
			killed = 0;
		place(len);
		go(prow, pcol);
		esc(1, 'J');
		outc('\r');
		outc('\n');
	}
	if (bracket)
		outs("\033[?2004l");
	flush();
	line[len] = 0;
	ttyback();
	return n;
}

/* Under the line: n names, in columns, as zsh lists them; the cursor comes back. */
void list(n)
int n;
{
	int w, k, i, r, rows, across, c;
	char *s;

	w = 0;
	for (i = 0; i < n; i++)
		if ((k = strlen(av[i])) > w)
			w = k;
	w += 2;
	across = (cols + 1) / w;
	if (across < 1)
		across = 1;
	rows = (n + across - 1) / across;
	place(len);
	go(prow, pcol);
	esc(1, 'J');
	outs("\r\n");
	row++;
	col = 0;
	if (rows + row >= lines) {
		outs("fsh: do you wish to see all ");
		outn((long)n);
		outs(" possibilities (");
		outn((long)rows);
		outs(" lines)? ");
		quiet = 1;
		c = byte();
		quiet = 0;
		outs("\r");
		esc(1, 'K');
		if (c != 'y' && c != 'Y' && c != '\t') {
			row--;
			outs("\033[A");
			place(cur);
			go(prow, pcol);
			return;
		}
	}
	for (r = 0; r < rows; r++) {
		for (i = r; i < n; i += rows) {
			for (s = av[i]; *s; s++)
				outc(*s);
			if (i + rows < n)
				for (k = strlen(av[i]); k < w; k++)
					outc(' ');
		}
		if (r < rows - 1)
			outs("\r\n");
	}
	if (rows + row > lines) {		/* it went off the top: a new prompt */
		outs("\r\n");
		row = col = bottom = 0;
		redraw();
		return;
	}
	row += rows - 1;
	outc('\r');
	col = 0;
	bottom = row;
	place(cur);
	go(prow, pcol);
}

/* For completion: from..cur becomes s. */
void replace(from, s)
int from;
char *s;
{
	bcopy(line + cur, line + from, len - cur);
	len -= cur - from;
	cur = from;
	insert(s, strlen(s));
	draw(from);
}

void ring()
{
	beep();
}
