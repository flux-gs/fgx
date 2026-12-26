/* SPDX-License-Identifier: BSD-2-Clause
 * SPDX-FileCopyrightText: Copyright (c) 2026 flux and the FGX contributors
 *
 * prompt.c -- a prompt string, with zsh's % sequences, onto the screen: all but its last
 * row at once, the last to pbuf[] for the editor, which may have to write it again.
 */
#include "fsh.h"

static int np, hidden;

static void add(c)
int c;
{
	if (np < NPROMPT - 1)
		pbuf[np++] = c;
	if (!hidden && c != 27 && (c & 0xC0) != 0x80)
		pwide++;
}

static void adds(s)
char *s;
{
	while (*s)
		add(*s++);
}

/* ESC [ s m, of no width. */
static void look(s)
char *s;
{
	hidden++;
	adds("\033[");
	adds(s);
	add('m');
	hidden--;
}

static void num(n)
int n;
{
	if (n >= 100)
		add('0' + n / 100);
	if (n >= 10)
		add('0' + n / 10 % 10);
	add('0' + n % 10);
}

static void two(n)
int n;
{
	add('0' + n / 10 % 10);
	add('0' + n % 10);
}

/* {name} or {number} at s, as color 38 or 48; what is after it. */
static char *color(s, what)
char *s;
int what;
{
	static char *names[] = { "black", "red", "green", "yellow", "blue", "magenta", "cyan",
		"white", 0 };
	int i, n;

	if (*s != '{')
		return s;
	s++;
	n = -1;
	if (*s >= '0' && *s <= '9')
		n = atoi(s);
	else
		for (i = 0; names[i]; i++)
			if (strncmp(s, names[i], strlen(names[i])) == 0)
				n = i;
	hidden++;
	if (n >= 0) {
		adds("\033[");
		if (n < 8)
			num(what - 8 + n);
		else {
			num(what);
			adds(";5;");
			num(n & 255);
		}
		add('m');
	}
	hidden--;
	while (*s && *s != '}')
		s++;
	return *s ? s + 1 : s;
}

/* The directory; tilde: ~ for the home; n > 0: its last n parts. */
static void where(tilde, n)
int tilde, n;
{
	char *d, *h, *s;
	int k;

	if ((d = getvar("PWD", 3)) == 0)
		d = "?";
	h = getvar("HOME", 4);
	k = h ? strlen(h) : 0;
	if (tilde && k > 1 && strncmp(d, h, k) == 0 && (d[k] == 0 || d[k] == '/'))
		d += k;
	else
		h = 0;
	if (n > 0) {
		for (s = d + strlen(d); s > d; s--)
			if (s[-1] == '/' && --n == 0)
				break;
		if (s > d || h == 0 && s == d && *s != '/') {
			adds(*s || h ? s : "/");
			return;
		}
	}
	if (tilde && h)
		add('~');
	adds(d);
}

void prompt(s)
char *s;
{
	static char host[32], user[16];
	struct tm *tm;
	struct passwd *pw;
	time_t now;
	int n, c, i;
	char *t;

	np = pwide = hidden = 0;
	for (; *s; s++) {
		if (*s == '\n') {
			pbuf[np] = 0;
			outs(pbuf);
			outs("\n");
			np = pwide = 0;
			continue;
		}
		if (*s != '%' || s[1] == 0) {
			add(*s);
			continue;
		}
		n = 0;
		for (s++; *s >= '0' && *s <= '9'; s++)
			n = n * 10 + *s - '0';
		tm = 0;
		if (*s == 'T' || *s == '*' || *s == 'D' || *s == 't') {
			time(&now);
			tm = localtime(&now);
		}
		switch (c = *s) {
		case 'n':
			if (user[0] == 0) {
				if ((t = getvar("USER", 4)) == 0 && (t = getvar("LOGNAME", 7)) == 0)
					t = (pw = getpwuid(getuid())) ? pw->pw_name : "?";
				strncpy(user, t, sizeof user - 1);
				setvar("USER", 4, user, 1);	/* not looked up again */
			}
			adds(user);
			break;
		case 'm':
		case 'M':
			if (host[0] == 0)
				gethostname(host, sizeof host - 1);
			for (t = host; *t && (c == 'M' || *t != '.'); t++)
				add(*t);
			break;
		case '~':
			where(1, n);
			break;
		case '/':
		case 'd':
			where(0, n);
			break;
		case 'c':
		case '.':
			where(1, n ? n : 1);
			break;
		case 'C':
			where(0, n ? n : 1);
			break;
		case '#':
			add(getuid() ? '%' : '#');
			break;
		case '?':
			num(status);
			break;
		case 'j':
			for (n = i = 0; i < NJOB; i++)
				n += jobs[i].state != J_FREE;
			num(n);
			break;
		case 'T':
			num(tm->tm_hour);
			add(':');
			two(tm->tm_min);
			break;
		case '*':
			num(tm->tm_hour);
			add(':');
			two(tm->tm_min);
			add(':');
			two(tm->tm_sec);
			break;
		case 't':
			num((tm->tm_hour + 11) % 12 + 1);
			add(':');
			two(tm->tm_min);
			adds(tm->tm_hour < 12 ? "AM" : "PM");
			break;
		case 'D':
			two(tm->tm_year % 100);
			add('-');
			two(tm->tm_mon + 1);
			add('-');
			two(tm->tm_mday);
			break;
		case 'F':
			s = color(s + 1, 38) - 1;
			break;
		case 'K':
			s = color(s + 1, 48) - 1;
			break;
		case 'f': look("39"); break;
		case 'k': look("49"); break;
		case 'B': look("1"); break;
		case 'b': look("22"); break;
		case 'U': look("4"); break;
		case 'u': look("24"); break;
		case 'S': look("7"); break;
		case 's': look("27"); break;
		case '{': hidden++; break;
		case '}': hidden--; break;
		case '%': add('%'); break;
		case ')': add(')'); break;
		default:
			add('%');
			add(c);
		}
	}
	pbuf[np] = 0;
}
