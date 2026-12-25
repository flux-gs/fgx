/* SPDX-License-Identifier: BSD-2-Clause
 * SPDX-FileCopyrightText: Copyright (c) 2026 flux and the FGX contributors
 *
 * expand.c -- a word as it was typed into the words it stands for, in arena[] and
 * av[]: braces, ~, $, `$( )', `$(( ))', quotes, and at the end patterns.
 *
 * As in zsh, what a variable has is neither split nor a pattern, and what a command
 * prints is split outside quotes.  While a word is made, a backslash stands before
 * each quoted character that means something in a pattern.
 */
#include "fsh.h"
#include <ctype.h>

#define NHOLD	8

/* What the word is inside of: ${x:-...}, ${x%...}, $((...)). */
struct hold {
	char type, q;
	int start;			/* its text in arena[] */
	int depth;
	char *value;
};

char arena[NARENA];
static char *avs[NAV + 2];
char **av = avs + 1;			/* av[-1] is /bin/sh's, launch() */
int an, ac, xfail;

static struct hold hold[NHOLD], *hp;
static char rbuf[NSRC / 2];
static int fs, some, pat;		/* the word so far: start, quotes, a pattern */

void put(c)
int c;
{
	if (an >= NARENA - 1) {
		if (!xfail)
			complain("argument list too long", (char *)0);
		xfail = 1;
		return;
	}
	arena[an++] = c;
}

static void putq(c)
int c;
{
	if (c == '*' || c == '?' || c == '[' || c == ']' || c == '\\' || c == '-' ||
	    c == '^' || c == '!')
		put('\\');
	put(c);
}

static void putsq(s)
char *s;
{
	while (*s)
		putq(*s++);
}

static void endword(mode)
int mode;
{
	int i;

	if (xfail)
		return;
	if (an == fs && !some && mode == X_WORDS)
		return;
	if (ac >= NAV) {
		complain("argument list too long", (char *)0);
		xfail = 1;
		return;
	}
	if (pat && mode == X_WORDS)
		globword(fs);
	else {
		put(0);
		unquote(arena + fs);
		i = fs + strlen(arena + fs) + 1;
		an = i;
		av[ac++] = arena + fs;
		av[ac] = 0;
	}
	fs = an;
	some = pat = 0;
}

static char *number(n)
long n;
{
	static char b[14];
	char *q;
	unsigned long u;

	q = b + sizeof b - 1;
	u = n < 0 ? -n : n;
	do
		*--q = '0' + (int)(u % 10);
	while ((u /= 10) != 0);
	if (n < 0)
		*--q = '-';
	return q;
}

static char *value(s, n)
char *s;
int n;
{
	switch (*s) {
	case '?': return number((long)status);
	case '$': return number((long)shpid);
	case '!': return number((long)lastbg);
	case '#': return "0";
	case '@':
	case '*': return "";
	case '0': return "fsh";
	}
	if (*s >= '1' && *s <= '9')
		return 0;
	return getvar(s, n);
}

/* The } that ends what is open at s. */
static char *closing(s)
char *s;
{
	int q, n;

	q = n = 0;
	for (; *s; s++) {
		if (q == '\'') {
			if (*s == q)
				q = 0;
		} else if (*s == '\\' && s[1])
			s++;
		else if (*s == '"')
			q = q ? 0 : '"';
		else if (*s == '\'' && !q)
			q = '\'';
		else if (*s == '$' && s[1] == '{')
			n++, s++;
		else if (*s == '}' && n-- == 0)
			break;
	}
	return s;
}

static void command(s, n, tick, q, mode)
char *s;
int n, tick, q, mode;
{
	static char b[128];
	int fd, pid, k, i, nl;

	if ((fd = runsub(s, n, tick, &pid)) < 0) {
		xfail = 1;
		return;
	}
	nl = 0;
	while ((k = read(fd, b, sizeof b)) != 0) {
		if (k < 0) {
			if (errno == EINTR && !intr)
				continue;
			break;
		}
		for (i = 0; i < k; i++) {
			if (b[i] == 0)
				continue;
			if (b[i] == '\n') {
				nl++;
				continue;
			}
			if (nl && !q && mode == X_WORDS)
				endword(mode);
			else
				for (; nl > 0; nl--)
					put('\n');
			nl = 0;
			if ((b[i] == ' ' || b[i] == '\t') && !q && mode == X_WORDS)
				endword(mode);
			else
				putq(b[i]);
		}
		if (xfail)
			break;
	}
	close(fd);
	k = waitpid1(pid);
	if (!intr)
		status = k;
}

/* ${x%...}, ${x%%...} (P), ${x#...}, ${x##...} (S): hp->value without what the pattern
 * at hp->start matches. */
static void trim(op)
int op;
{
	char *v;
	int n, i, k, c, hit;

	put(0);
	n = strlen(hp->value);
	if (an + 3 * n + 2 >= NARENA) {		/* putq makes two of some */
		complain("argument list too long", (char *)0);
		xfail = 1;
		return;
	}
	v = arena + NARENA - n - 1;		/* out of putq's way */
	bcopy(hp->value, v, n + 1);
	hit = -1;
	for (i = 0; i <= n && hit < 0; i++) {
		k = op == '#' || op == 'P' ? i : n - i;
		if (op == '%' || op == 'P') {
			if (match(v + k, arena + hp->start))
				hit = k;
		} else {
			c = v[k];
			v[k] = 0;
			if (match(v, arena + hp->start))
				hit = k;
			v[k] = c;
		}
	}
	an = hp->start;
	if (hit >= 0) {
		if (op == '%' || op == 'P')
			v[hit] = 0;
		else
			v += hit;
	}
	putsq(v);
}

static void badsub()
{
	complain("bad substitution", (char *)0);
	xfail = 1;
}

static struct hold *holds(type, q)
int type, q;
{
	if (hp == &hold[NHOLD - 1]) {
		badsub();
		return hp;
	}
	hp++;
	hp->type = type;
	hp->q = q;
	hp->start = an;
	hp->depth = 0;
	return hp;
}

/* One word without braces to make. */
static void one(s, mode)
char *s;
int mode;
{
	char *e, *v, *name;
	int c, q, n, colon, tick;
	struct passwd *pw;

	hp = hold;
	q = 0;
	fs = an;
	some = pat = 0;
	while (!xfail && (c = *s) != 0) {
		s++;
		if (hp->type == '(' && hp > hold) {
			if (c == '(')
				hp->depth++;
			else if (c == ')' && hp->depth-- == 0) {
				long x;

				put(0);
				unquote(arena + hp->start);
				x = arith(arena + hp->start);
				an = hp->start;
				putsq(number(x));
				q = hp->q;
				hp--;
				s++;		/* the second ) */
				continue;
			}
		}
		if (hp > hold && c == '}' && q == hp->q && hp->type != '(') {
			if (hp->type != '}')
				trim(hp->type);
			q = hp->q;
			hp--;
			continue;
		}
		switch (c) {
		case '\\':
			if (*s == 0)
				break;
			if (q) {
				if (*s != '$' && *s != '`' && *s != '"' && *s != '\\' &&
				    *s != '\n' && !(*s == '}' && hp > hold)) {
					putq('\\');
					continue;
				}
			} else
				some = 1;
			if (*s != '\n')
				putq(*s);
			s++;
			continue;
		case '\'':
			if (q)
				break;
			some = 1;
			while (*s && *s != '\'')
				putq(*s++);
			if (*s)
				s++;
			continue;
		case '"':
			if (q == '(')
				break;
			some = 1;
			q = q ? 0 : '"';
			continue;
		case '~':
			if (q || hp > hold || an != fs && !(mode == X_ONE && arena[an - 1] == ':') ||
			    some)
				break;
			for (e = s; *e && *e != '/' && *e != ':'; e++)
				;
			for (n = 0; s + n < e && (isname(s[n]) || s[n] == '-' || s[n] == '.'); n++)
				;
			if (s + n != e)
				break;
			if (n == 0) {
				if ((v = getvar("HOME", 4)) == 0)
					v = "";
			} else {
				c = *e;
				*e = 0;
				pw = getpwnam(s);
				if (pw == 0) {
					complain("no such user or named directory", s);
					xfail = 1;
				}
				*e = c;
				v = pw ? pw->pw_dir : "";
			}
			putsq(v);
			some = 1;
			s = e;
			continue;
		case '`':
			for (e = s; *e && *e != '`'; e++)
				if (*e == '\\' && e[1])
					e++;
			command(s, (int)(e - s), 1, q, mode);
			s = *e ? e + 1 : e;
			continue;
		case '*':
		case '?':
		case '[':
			if (q)
				break;
			if (hp == hold)
				pat = 1;
			put(c);
			continue;
		case ']':
		case '-':
		case '^':
		case '!':
			if (q)
				break;
			put(c);
			continue;
		case '$':
			if (*s == '\'' && !q) {
				some = 1;
				for (s++; *s && *s != '\''; s++) {
					c = *s;
					if (c == '\\' && s[1])
						switch (c = *++s) {
						case 'n': c = '\n'; break;
						case 't': c = '\t'; break;
						case 'e': c = 27; break;
						case 'a': c = 7; break;
						case 'r': c = '\r'; break;
						case 'x':
							n = s[1] & 255;
							for (c = 0; isxdigit(n); n = *++s ? s[1] & 255 : 0)
								c = c * 16 + (n <= '9' ? n - '0' : (n & 15) + 9);
							break;
						}
					putq(c);
				}
				if (*s)
					s++;
				continue;
			}
			if (*s == '(' && s[1] == '(') {
				s += 2;
				holds('(', q);
				q = '(';
				continue;
			}
			if (*s == '(') {
				s++;
				n = 0;
				e = s;
				tick = 0;
				for (; *e; e++) {	/* the ) that ends it */
					if (tick == '\'') {
						if (*e == '\'')
							tick = 0;
					} else if (*e == '\\' && e[1])
						e++;
					else if (*e == '"')
						tick = tick ? 0 : '"';
					else if (*e == '\'' && !tick)
						tick = '\'';
					else if (*e == '(' && (!tick || e[-1] == '$'))
						n++;
					else if (*e == ')' && (!tick || n > 0) && n-- == 0)
						break;
				}
				command(s, (int)(e - s), 0, q, mode);
				s = *e ? e + 1 : e;
				continue;
			}
			if (*s != '{') {
				n = namelen(s);
				if (n == 0 && *s && (strchr("?$!#@*", *s) || *s >= '0' && *s <= '9'))
					n = 1;
				if (n == 0)
					break;
				if ((v = value(s, n)) != 0)
					putsq(v);
				s += n;
				continue;
			}
			s++;
			if (*s == '#' && s[1] != '}') {
				n = namelen(s + 1);
				if (n == 0 || s[n + 1] != '}') {
					badsub();
					continue;
				}
				v = value(s + 1, n);
				putsq(number(v ? (long)strlen(v) : 0L));
				s += n + 2;
				continue;
			}
			name = s;
			n = namelen(s);
			if (n == 0 && *s && (strchr("?$!#@*", *s) || *s >= '0' && *s <= '9'))
				n = 1;
			if (n == 0) {
				badsub();
				continue;
			}
			v = value(s, n);
			s += n;
			colon = *s == ':';
			if (colon) {
				s++;
				if (v && *v == 0)
					v = 0;
			}
			c = *s;
			if (c == '}' && !colon) {
				if (v)
					putsq(v);
				s++;
				continue;
			}
			if (c == '-' || c == '+') {
				if ((c == '-') == (v == 0)) {
					s++;
					holds('}', q);
					continue;
				}
				if (c == '-')
					putsq(v);
				s = closing(s);
				if (*s)
					s++;
				continue;
			}
			if (c == '?') {
				s++;
				if (v) {
					putsq(v);
					s = closing(s) + 1;
					continue;
				}
				e = closing(s);
				*e = 0;
				name[n] = 0;
				complain(name, *s ? s : "parameter not set");
				xfail = 1;
				continue;
			}
			if ((c == '%' || c == '#') && !colon) {
				s++;
				n = *s == c;
				if (n)
					s++;
				hp = holds(c == '%' ? n ? 'P' : '%' : n ? 'S' : '#', q);
				hp->value = v ? v : "";
				continue;
			}
			badsub();
			continue;
		}
		if (q)
			putq(c);
		else
			put(c);
	}
	endword(mode);
}

/* ---- braces ---- */

#define NBRACE	4

struct brace {
	char *from, *to;		/* the { and the } */
	int n;
	int lo, hi, by, wide;		/* {lo..hi..by}, if by; else a list */
	char letters;
};
static struct brace br[NBRACE];

static char *skipq(s)
char *s;
{
	int c, n;

	if (*s == '\\')
		return s[1] ? s + 2 : s + 1;
	if (*s == '\'' || *s == '"' || *s == '`') {
		for (c = *s++; *s && *s != c; s++)
			if (*s == '\\' && c != '\'' && s[1])
				s++;
		return *s ? s + 1 : s;
	}
	if (*s == '$' && (s[1] == '(' || s[1] == '{')) {
		c = s[1];
		n = 0;
		for (s++; *s; s++) {
			if (*s == c)
				n++;
			else if (*s == (c == '(' ? ')' : '}') && --n == 0)
				return s + 1;
			else if (*s == '\\' && s[1])
				s++;
		}
		return s;
	}
	return s + 1;
}

/* Is it lo..hi or lo..hi..by? */
static int range(b)
struct brace *b;
{
	char *s, *e, *t;
	int c;

	s = b->from + 1;
	c = *b->to;
	*b->to = 0;
	b->letters = 0;
	b->by = 1;
	b->wide = 0;
	t = strchr(s, '.');
	if (t && t[1] == '.' && t > s) {
		b->lo = strtol(s, &e, 10);
		if (e == t) {
			if (*s == '0' && t - s > 1 || *s == '-' && s[1] == '0')
				b->wide = (int)(t - s);
			t += 2;
			b->hi = strtol(t, &e, 10);
			if (*t == '0' && e - t > 1 && e - t > b->wide)
				b->wide = (int)(e - t);
			if (e > t && *e == '.' && e[1] == '.' && e[2]) {
				b->by = strtol(e + 2, &e, 10);
				if (b->by < 0)
					b->by = -b->by;
			}
			if (e > t && *e == 0 && b->by) {
				*b->to = c;
				b->n = (b->hi > b->lo ? b->hi - b->lo : b->lo - b->hi) / b->by + 1;
				return 1;
			}
		} else if (t == s + 1 && t[2] && t[3] == 0) {
			b->letters = 1;
			b->lo = *s & 255;
			b->hi = t[2] & 255;
			*b->to = c;
			b->n = (b->hi > b->lo ? b->hi - b->lo : b->lo - b->hi) + 1;
			return 1;
		}
	}
	*b->to = c;
	b->by = 0;
	return 0;
}

/* The brace groups of the word; how many. */
static int braces(s)
char *s;
{
	int nb, commas;
	char *t;
	struct brace *b;

	nb = 0;
	while (*s) {
		if (*s != '{') {
			s = skipq(s);
			continue;
		}
		commas = 0;
		for (t = s + 1; *t && *t != '}' && *t != '{'; t = *t == ',' ? t + 1 : skipq(t))
			if (*t == ',')
				commas++;
		if (*t == '{' && commas) {
			char *u;

			for (u = t; *u && *u != '}'; u = skipq(u + (*u == '{')))
				;
			if (*u && strchr(u, '}') != strrchr(u, '}')) {
				complain("{ } in { } is not in fsh", (char *)0);
				xfail = 1;
				return 0;
			}
		}
		if (*t != '}') {
			s++;
			continue;
		}
		if (nb == NBRACE) {
			complain("more than 4 { } in a word are not in fsh", (char *)0);
			xfail = 1;
			return 0;
		}
		b = &br[nb];
		b->from = s;
		b->to = t;
		b->by = 0;
		if (commas)
			b->n = commas + 1;
		else if (!range(b)) {
			s = t + 1;
			continue;
		}
		nb++;
		s = t + 1;
	}
	return nb;
}

static char *copy(d, s, e)
char *d, *s, *e;
{
	while (s < e && d < rbuf + sizeof rbuf - 1)
		*d++ = *s++;
	return d;
}

void expand(raw, mode)
char *raw;
int mode;
{
	int nb, i, k, pick[NBRACE];
	char *s, *d, *t, *v;
	struct brace *b;

	nb = mode == X_WORDS && strchr(raw, '{') ? braces(raw) : 0;
	if (xfail)
		return;
	if (nb == 0) {
		one(raw, mode);
		return;
	}
	for (i = 0; i < nb; i++)
		pick[i] = 0;
	for (;;) {
		s = raw;
		d = rbuf;
		for (i = 0; i < nb; i++) {
			b = &br[i];
			d = copy(d, s, b->from);
			k = pick[i];
			if (b->by) {
				k = b->lo + (b->hi >= b->lo ? k : -k) * b->by;
				if (b->letters) {
					*d++ = '\\';
					*d++ = k;
				} else {
					v = number((long)k);
					if (*v == '-')
						*d++ = *v++;
					for (k = b->wide - (int)strlen(v); k > 0; k--)
						*d++ = '0';
					d = copy(d, v, v + strlen(v));
				}
			} else {
				for (t = b->from + 1; k > 0; k--, t++)
					while (*t != ',')
						t = skipq(t);
				for (v = t; v < b->to && *v != ','; v = skipq(v))
					;
				d = copy(d, t, v);
			}
			s = b->to + 1;
		}
		d = copy(d, s, s + strlen(s));
		*d = 0;
		if (d == rbuf + sizeof rbuf - 1) {
			complain("word too long", (char *)0);
			xfail = 1;
		} else
			one(rbuf, mode);
		if (xfail || intr)
			return;
		for (i = nb - 1; i >= 0 && ++pick[i] == br[i].n; i--)
			pick[i] = 0;
		if (i < 0)
			return;
	}
}

/* ---- arithmetic, as C has it, in longs ---- */

#define NNUM	16

/* The operators; those of two characters first.  prec is zsh's, where the bits bind
 * tighter than * and +; a comma 1, assignments 2, ?: 3, one operand 20. */
static struct aop {
	char s[4];
	char prec;
} ops[] = {
	{ "<<=", 2 }, { ">>=", 2 }, { "<<", 18 }, { ">>", 18 }, { "<=", 10 },
	{ ">=", 10 }, { "==", 9 }, { "!=", 9 }, { "&&", 5 }, { "||", 4 }, { "+=", 2 },
	{ "-=", 2 }, { "*=", 2 }, { "/=", 2 }, { "%=", 2 }, { "&=", 2 }, { "|=", 2 },
	{ "^=", 2 }, { "=", 2 }, { "<", 10 }, { ">", 10 }, { "+", 12 }, { "-", 12 },
	{ "*", 13 }, { "/", 13 }, { "%", 13 }, { "&", 17 }, { "^", 16 }, { "|", 15 },
	{ "?", 3 }, { ":", 3 }, { ",", 1 }, { "", 0 }
};

struct num {
	long v;
	char *name;			/* a variable's, or 0 */
	int len;
};
static struct num num[NNUM];
static struct { char op[3]; char prec; } opst[NNUM];
static int nn, nop;
static int mathbad;

static void bada(s)
char *s;
{
	if (!mathbad)
		complain(s, (char *)0);
	mathbad = xfail = 1;
}

static void assign(n)
struct num *n;
{
	if (n->name == 0) {
		bada("bad math expression: lvalue required");
		return;
	}
	setvar(n->name, n->len, number(n->v), 0);
}

/* The operator on top does its work. */
static void reduce()
{
	struct num *a, *b;
	long x, y;
	char *o;
	int asg;

	o = opst[--nop].op;
	if (opst[nop].prec == 20) {		/* one operand */
		if (nn < 1) {
			bada("bad math expression: operand expected at end of string");
			return;
		}
		a = &num[nn - 1];
		x = a->v;
		switch (*o) {
		case '-': a->v = -x; break;
		case '~': a->v = ~x; break;
		case '!': a->v = !x; break;
		case 'i': a->v = x + 1; assign(a); break;
		case 'd': a->v = x - 1; assign(a); break;
		}
		a->name = 0;
		return;
	}
	if (nn < 2) {
		bada("bad math expression: operand expected at end of string");
		return;
	}
	b = &num[--nn];
	a = &num[nn - 1];
	x = a->v;
	y = b->v;
	asg = opst[nop].prec == 2;
	switch (*o) {
	case ',': x = y; break;
	case '=':
		x = asg ? y : x == y;
		break;
	case '!': x = x != y; break;
	case '+': x += y; break;
	case '-': x -= y; break;
	case '*': x *= y; break;
	case '/':
	case '%':
		if (y == 0) {
			bada("division by zero");
			return;
		}
		x = *o == '/' ? x / y : x % y;
		break;
	case '&': x = o[1] == '&' ? x && y : x & y; break;
	case '|': x = o[1] == '|' ? x || y : x | y; break;
	case '^': x ^= y; break;
	case '<': x = o[1] == '<' ? x << (int)y : o[1] == '=' ? x <= y : x < y; break;
	case '>': x = o[1] == '>' ? x >> (int)y : o[1] == '=' ? x >= y : x > y; break;
	case ':':
		if (nn < 2 || nop < 1 || opst[nop - 1].op[0] != '?') {
			bada("bad math expression: ':' without '?'");
			return;
		}
		nop--;
		nn--;
		num[nn - 1].v = num[nn - 1].v ? x : y;
		num[nn - 1].name = 0;
		return;
	case '?':
		bada("bad math expression: ':' expected");
		return;
	}
	a->v = x;
	if (asg)
		assign(a);
	a->name = 0;
}

static void pushop(s, n, prec)
char *s;
int n, prec;
{
	if (nop == NNUM) {
		bada("bad math expression: too long");
		return;
	}
	opst[nop].op[0] = *s;
	opst[nop].op[1] = n > 1 ? s[1] : 0;
	opst[nop].op[2] = 0;
	opst[nop++].prec = prec;
}

long arith(s)
char *s;
{
	int want, n, i;			/* want: an operand comes */
	char *e, *v;
	struct aop *o;
	struct num *t;

	nn = nop = mathbad = 0;
	want = 1;
	while (!mathbad) {
		while (*s == ' ' || *s == '\t' || *s == '\n')
			s++;
		if (*s == 0)
			break;
		if (nn == NNUM) {
			bada("bad math expression: too long");
			break;
		}
		if (want) {
			t = &num[nn];
			t->name = 0;
			if (*s >= '0' && *s <= '9') {
				i = *s == '0' && (s[1] | 32) == 'x' ? 16 : 10;
				t->v = strtol(s, &e, i);
				nn++;
				s = e;
				want = 0;
			} else if ((n = namelen(s)) != 0) {
				v = getvar(s, n);
				t->v = v ? strtol(v, (char **)0, 10) : 0;
				t->name = s;
				t->len = n;
				nn++;
				s += n;
				want = 0;
			} else if (*s == '(') {
				pushop("(", 1, 0);
				s++;
			} else if ((*s == '+' || *s == '-') && s[1] == *s) {
				pushop(*s == '+' ? "i" : "d", 1, 20);
				s += 2;
			} else if (*s == '-' || *s == '~' || *s == '!') {
				pushop(s, 1, 20);
				s++;
			} else if (*s == '+')
				s++;
			else {
				flush();
				outs("fsh: bad math expression: operand expected at `");
				outs(s);
				outs("'\n");
				errflush();
				mathbad = xfail = 1;
			}
			continue;
		}
		t = &num[nn - 1];
		if ((*s == '+' || *s == '-') && s[1] == *s) {	/* x++ */
			t->v += *s == '+' ? 1 : -1;
			assign(t);
			t->v -= *s == '+' ? 1 : -1;
			t->name = 0;
			s += 2;
			continue;
		}
		if (*s == ')') {
			while (nop > 0 && opst[nop - 1].prec != 0 && !mathbad)
				reduce();
			if (nop == 0)
				bada("bad math expression: unexpected ')'");
			else
				nop--;
			s++;
			continue;
		}
		for (o = ops; o->prec && strncmp(o->s, s, strlen(o->s)) != 0; o++)
			;
		if (o->prec == 0) {
			bada("bad math expression: operator expected");
			break;
		}
		/* What binds as tight is done first, but = and ?: go from the right. */
		while (nop > 0 && !mathbad && (opst[nop - 1].prec > o->prec ||
		    opst[nop - 1].prec == o->prec && (o->prec > 3 || o->prec == 1) ||
		    *s == ':' && opst[nop - 1].op[0] == ':'))
			reduce();
		n = strlen(o->s);
		pushop(s, o->prec == 2 && n == 2 ? 1 : n, o->prec);
		s += n;
		want = 1;
	}
	while (nop > 0 && !mathbad) {
		if (opst[nop - 1].prec == 0)
			bada("bad math expression: ')' expected");
		else
			reduce();
	}
	if (!mathbad && nn == 0)
		return 0;
	return mathbad ? 0 : num[0].v;
}
