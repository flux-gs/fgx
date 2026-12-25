/* SPDX-License-Identifier: BSD-2-Clause
 * SPDX-FileCopyrightText: Copyright (c) 2026 flux and the FGX contributors
 *
 * parse.c -- src[] into steps.  One pass, no recursion: what is open (a loop, an
 * if, parentheses) is on the stack ctx[].
 */
#include "fsh.h"

#define T_EOF	0
#define T_WORD	1
#define T_NL	2
#define T_SEMI	3
#define T_AMP	4
#define T_PIPE	5
#define T_AND	6
#define T_OR	7
#define T_LP	8
#define T_RP	9
#define T_REDIR	10
#define T_ARITH	11
#define T_BAD	12

#define C_TOP	0
#define C_IF	1			/* if ... */
#define C_THEN	2
#define C_ELSE	3
#define C_WHILE	4			/* while ..., until ... */
#define C_DO	5			/* a loop's body */
#define C_SUB	6
#define C_BRACE	7

#define NCTX	9
#define NOPEN	24

struct ctx {
	char type;
	char some;			/* it has a command */
	int list, pipe, elem;		/* its open steps, or -1 */
	int andor;			/* the && or || to be told where to go */
	int red;			/* S_RED of the block it is, in the one below */
	int a, b, c;
	char loop;			/* C_DO: a while's */
};

char src[NSRC], text[NTEXT];
struct step steps[NSTEP];
int nsrc, ntext, nsteps;
char *openkind;

static struct ctx ctx[NCTX], *cx;
static char *p;				/* the next character */
static char *tok0;			/* the token's first */
static int tok, tokn, tokr, quoted;	/* its kind, place in text[], a redirection's n */
static int unfinished;			/* T_BAD: more would make it good */
static int pending;			/* |& is 2>&1 and then | */
static char *bad;			/* a full table */
static int alrem[4];			/* aliases in use: what is left of src[] after them */
static char *alname[4];
static int nal;
static int alnext;			/* the last one ended in a space: src[] left there */

static char outer[64];
static char *kinds[] = { "", "if", "then", "else", "while", "for", "subsh", "cursh" };
static char *words[] = { "if", "then", "elif", "else", "fi", "while", "until",
	"for", "do", "done", "{", "}", "!", "case", "select", "function", "repeat",
	"foreach", "[[", "esac", 0 };

int isname(c)
int c;
{
	return c >= 'a' && c <= 'z' || c >= 'A' && c <= 'Z' || c == '_' ||
	    c >= '0' && c <= '9';
}

/* The length of the name s begins with. */
int namelen(s)
char *s;
{
	int n;

	if (*s >= '0' && *s <= '9')
		return 0;
	for (n = 0; isname(s[n]); n++)
		;
	return n;
}

/* The end of the word at s, past quotes and brackets; 0 if it is not all there, and
 * then openkind says what is open. */
char *skipword(s)
char *s;
{
	char open[NOPEN];
	int n, c;

	n = 0;
	for (; (c = *s) != 0; s++) {
		if (n && open[n - 1] == '\'') {
			if (c == '\'')
				n--;
			continue;
		}
		if (c == '\\') {
			if (s[1] == 0) {
				openkind = "";
				return 0;
			}
			s++;
			continue;
		}
		if (n && c == open[n - 1]) {
			n--;
			continue;
		}
		if (n >= NOPEN - 1) {
			bad = "nested too deep";
			return 0;
		}
		if (c == '$' && s[1] == '\'' && !(n && open[n - 1] == '"')) {
			for (s += 2; *s && *s != '\''; s++)	/* $'...', where \' is a ' */
				if (*s == '\\' && s[1])
					s++;
			if (*s == 0) {
				openkind = "quote";
				return 0;
			}
			continue;
		}
		if (c == '`')
			open[n++] = '`';
		else if (c == '$' && s[1] == '(')
			open[n++] = ')', s++;
		else if (c == '$' && s[1] == '{')
			open[n++] = '}', s++;
		else if (n && open[n - 1] == '"')
			;
		else if (c == '"')
			open[n++] = c;
		else if (c == '\'' && !(n && open[n - 1] == '}' && n > 1 &&
		    open[n - 2] == '"'))
			open[n++] = c;
		else if (n && open[n - 1] == ')' && c == '(')
			open[n++] = ')';
		else if (n == 0 && (c == ' ' || c == '\t' || c == '\n' || c == ';' ||
		    c == '&' || c == '|' || c == '<' || c == '>' || c == '(' || c == ')'))
			break;
	}
	if (n == 0)
		return s;
	n = open[n - 1];
	openkind = n == '\'' ? "quote" : n == '"' ? "dquote" : n == '`' ? "bquote" :
	    n == ')' ? "cmdsubst" : "braceparam";
	return 0;
}

static int keep(s, n)
char *s;
int n;
{
	int at;

	at = ntext;
	if (ntext + n >= NTEXT) {
		bad = "line too long";
		return 0;
	}
	bcopy(s, text + ntext, n);
	text[ntext + n] = 0;
	ntext += n + 1;
	return at;
}

static int next()
{
	char *e;
	int c, t, d;

	if (pending) {
		pending = 0;
		return tok = T_PIPE;
	}
	for (;;) {
		while (*p == ' ' || *p == '\t')
			p++;
		if (*p == '\\' && p[1] == '\n') {
			p += 2;
			continue;
		}
		if (*p != '#')
			break;
		while (*p && *p != '\n')
			p++;
	}
	tok0 = p;
	c = *p;
	if (c == 0)
		return tok = T_EOF;
	d = -1;
	if (c >= '0' && c <= '9' && (p[1] == '<' || p[1] == '>')) {
		d = c - '0';
		c = *++p;
	}
	switch (c) {
	case '\n':
		p++;
		return tok = T_NL;
	case ';':
		p++;
		return tok = T_SEMI;
	case ')':
		p++;
		return tok = T_RP;
	case '(':
		p++;
		return tok = T_LP;
	case '|':
		p++;
		if (*p == '|') {
			p++;
			return tok = T_OR;
		}
		if (*p != '&')
			return tok = T_PIPE;
		p++;
		pending = 1;
		tokr = 2 + R_DUP * 16;
		tokn = keep("1", 1);
		return tok = T_REDIR;
	case '&':
		p++;
		if (*p == '&') {
			p++;
			return tok = T_AND;
		}
		if (*p != '>')
			return tok = T_AMP;
		p++;
		t = R_ALL;
		if (*p == '>') {
			p++;
			t = R_ALLAPP;
		}
		d = 1;
		break;
	case '<':
		p++;
		if (*p == '<' || *p == '(') {
			bad = *p == '(' ? "<( ) is not in fsh" : "<< is not in fsh";
			return tok = T_BAD;
		}
		if (d < 0)
			d = 0;
		t = R_IN;
		if (*p == '&') {
			p++;
			t = R_DUP;
		}
		break;
	case '>':
		p++;
		if (d < 0)
			d = 1;
		t = R_OUT;
		if (*p == '>') {
			p++;
			t = R_APP;
		} else if (*p == '|')
			p++;
		else if (*p == '&') {
			p++;
			t = R_DUP;
		}
		break;
	default:
		if ((e = skipword(p)) == 0) {
			unfinished = 1;
			return tok = T_BAD;
		}
		tokn = keep(p, (int)(e - p));
		quoted = 0;
		for (; p < e; p++)
			if (*p == '\'' || *p == '"' || *p == '\\' || *p == '$' || *p == '`')
				quoted = 1;
		return tok = T_WORD;
	}
	while (*p == ' ' || *p == '\t')
		p++;
	if ((e = skipword(p)) == 0 || e == p) {
		unfinished = e == 0;
		tok0 = p;
		return tok = T_BAD;
	}
	tokr = d + t * 16;
	tokn = keep(p, (int)(e - p));
	p = e;
	return tok = T_REDIR;
}

static int emit(op, n, a)
int op, n, a;
{
	if (nsteps >= NSTEP - 1) {
		bad = "line too long";
		return nsteps;
	}
	steps[nsteps].op = op;
	steps[nsteps].n = n;
	steps[nsteps].a = a;
	return nsteps++;
}

static void open1(type)
int type;
{
	if (type == C_TOP)
		cx = ctx;
	else if (cx == &ctx[NCTX - 1]) {
		bad = "nested too deep";
		return;
	} else
		cx++;
	cx->type = type;
	cx->some = cx->loop = 0;
	cx->list = cx->pipe = cx->elem = cx->andor = -1;
	cx->b = -1;
}

/* A command begins: the steps it is in, if they are not there yet. */
static void begin()
{
	if (cx->list < 0)
		cx->list = emit(S_LIST, 0, 0);
	if (cx->pipe < 0) {
		cx->pipe = emit(S_PIPE, cx == ctx ? 0 : PI_IN, 0);
		emit(S_TEXT, 0, (int)(tok0 - src));
	}
	if (cx->elem < 0)
		cx->elem = emit(S_ELEM, 0, 0);
	cx->some = 1;
}

static void endelem(last)
int last;
{
	steps[cx->elem].a = nsteps;
	if (last)
		steps[cx->elem].n |= EL_LAST;
	cx->elem = -1;
}

static void endpipe(e)
char *e;
{
	int at, n;

	if (cx->pipe < 0)
		return;
	endelem(1);
	at = steps[cx->pipe + 1].a;
	while (e > src + at && (e[-1] == ' ' || e[-1] == '\t'))
		e--;
	n = (int)(e - src) - at;
	steps[cx->pipe + 1].n = n > 255 ? 255 : n;
	emit(S_PEND, 0, 0);
	steps[cx->pipe].a = nsteps;
	if (cx->andor >= 0)
		steps[cx->andor].a = nsteps;
	cx->andor = cx->pipe = -1;
}

static void endlist(bg)
int bg;
{
	if (cx->list < 0)
		return;
	endpipe(tok0);
	steps[cx->list].n = bg;
	steps[cx->list].a = nsteps;
	cx->list = -1;
}

/* Every step of the chain that begins at i goes to here. */
static void chain(i)
int i;
{
	int j;

	for (; i >= 0; i = j) {
		j = steps[i].a;
		steps[i].a = nsteps;
	}
}

/* An alias's text takes the word's place in src[].  One whose text the word is in is
 * not used again. */
static int alias(s)
char *s;
{
	char *al;
	int i, n;

	if (nal == 4 || (al = getalias(s, strlen(s))) == 0)
		return 0;
	n = strlen(p);
	while (nal > 0 && n < alrem[nal - 1])
		nal--;
	for (i = 0; i < nal; i++)
		if (alname[i] == al)
			return 0;
	i = strlen(al);
	if ((int)(tok0 - src) + i + n + 1 >= NSRC) {
		bad = "line too long";
		return 0;
	}
	ntext = tokn;
	bcopy(p, tok0 + i, n + 1);
	bcopy(al, tok0, i);
	p = tok0;
	alrem[nal] = n;
	alname[nal++] = al;
	if (i && al[i - 1] == ' ')
		alnext = n;
	return 1;
}

/* The text from p to a c that is in no parentheses, kept; p is after it.  -1: there is
 * none. */
static int upto(c)
int c;
{
	char *s;
	int n, i;

	s = p;
	for (n = 0; *p && !(n == 0 && *p == c); p++)
		n += *p == '(' ? 1 : *p == ')' ? -1 : 0;
	if (*p == 0) {
		openkind = "math";
		return -1;
	}
	i = keep(s, (int)(p - s));
	p++;
	return i;
}

/* src[] from `from' into steps from nsteps on. */
int parse(from)
int from;
{
	int st;				/* 0 a command, 1 in one, 2 after a block */
	int need;			/* one has to come: | && || were there */
	int plain;			/* the command has steps already */
	int red, jmp, i, w, n, np0, nt0;
	char *s;

	np0 = nsteps;
	nt0 = ntext;
	p = src + from;
	bad = 0;
	nal = 0;
	pending = unfinished = 0;
	alnext = -1;
	openkind = "";
	open1(C_TOP);
	st = need = plain = 0;
	red = jmp = -1;
	for (;;) {
		next();
		if (bad)
			break;
		if (tok == T_BAD) {
			if (!unfinished)
				goto syntax;
			goto more;
		}
again:
		if (st == 1) {
			if (tok == T_WORD) {
				if (alnext >= 0 && strlen(tok0) <= alnext) {
					alnext = -1;
					if (!quoted && alias(text + tokn))
						continue;
					if (bad)
						break;
				}
				emit(S_WORD, 0, tokn);
				continue;
			}
			if (tok == T_REDIR) {
				emit(S_REDIR, tokr, tokn);
				continue;
			}
			if (tok == T_LP) {
				if (steps[nsteps - 1].op == S_WORD && p[0] == ')')
					bad = "functions are not in fsh";
				goto syntax;
			}
			emit(S_CMD, 0, 0);
			steps[cx->elem].n |= EL_PLAIN;
			plain = 0;
			st = 2;
			red = -1;
		}
		if (st == 2) {
			if (tok == T_REDIR && red >= 0) {
				if (jmp < 0) {
					jmp = emit(S_JMP, 0, 0);
					steps[red].n = 1;
					steps[red].a = nsteps;
				}
				emit(S_REDIR, tokr, tokn);
				continue;
			}
			if (jmp >= 0) {
				emit(S_RDONE, 0, 0);
				steps[jmp].a = nsteps;
				emit(S_UNRED, 0, 0);
				jmp = -1;
			}
			st = 0;
			switch (tok) {
			case T_PIPE:
				steps[cx->pipe].n |= PI_MULTI;
				endelem(0);
				need = 1;
				continue;
			case T_AND:
			case T_OR:
				endpipe(tok0);
				cx->andor = emit(tok == T_AND ? S_IFBAD : S_IFOK, 0, 0);
				need = 1;
				continue;
			case T_AMP:
			case T_SEMI:
			case T_NL:
				endlist(tok == T_AMP);
				continue;
			case T_RP:
			case T_EOF:
				endlist(0);
				break;
			default:
				goto syntax;
			}
		}

		/* A command, or what ends a block. */
		if (!plain && (tok == T_NL || tok == T_SEMI && !need))
			continue;
		if (plain && tok != T_WORD && tok != T_REDIR) {
			st = 1;			/* only assignments and redirections */
			goto again;
		}
		if (tok == T_EOF) {
			if (need || cx != ctx) {
				if (need)
					openkind = cx->andor < 0 ? "pipe" :
					    steps[cx->andor].op == S_IFBAD ? "cmdand" : "cmdor";
				goto more;
			}
			emit(S_END, 0, 0);
			if (bad)
				break;
			return P_OK;
		}
		if (tok == T_RP) {
			if (cx->type != C_SUB || need || !cx->some)
				goto syntax;
			endlist(0);
			steps[cx->a].a = nsteps;
			goto close;
		}
		if (tok == T_REDIR) {
			begin();
			emit(S_REDIR, tokr, tokn);
			plain = 1;
			need = 0;
			continue;
		}
		if (tok == T_LP) {
			if (plain)
				goto syntax;
			begin();
			need = 0;
			steps[cx->pipe].n |= PI_BLOCK;
			if (*p == '(') {	/* (( ... )) */
				p++;
				if ((i = upto(')')) < 0)
					goto more;
				if (*p != ')')
					goto syntax;
				p++;
				emit(S_ARITH, 0, i);
				red = emit(S_NOP, 0, 0);
				st = 2;
				continue;
			}
			red = emit(S_RED, 0, 0);
			i = emit(S_SUB, 0, 0);
			open1(C_SUB);
			cx->red = red;
			cx->a = i;
			continue;
		}
		if (tok != T_WORD)
			goto syntax;

		w = -1;
		s = text + tokn;
		if (!quoted && !plain)
			for (w = 0; words[w] && strcmp(words[w], s) != 0; w++)
				;
		if (w < 0 || words[w] == 0)
			w = -1;
		if (w < 0 && !quoted && alias(s))
			continue;
		if (bad)
			break;
		if (w >= 13) {
			bad = 0;
			complain(s, "not in fsh");
			goto fail;
		}
		if (w >= 0 && (w == 1 || w == 2 || w == 3 || w == 4 || w == 8 || w == 9 ||
		    w == 11)) {
			/* These want a finished list before them. */
			if (need || !cx->some)
				goto syntax;
			endlist(0);
		}
		if (w == 0 || w >= 5 && w <= 7 || w == 10) {
			begin();
			need = 0;
			steps[cx->pipe].n |= PI_BLOCK;
			red = emit(S_RED, 0, 0);
		}
		switch (w) {
		case 0:				/* if */
			open1(C_IF);
			cx->red = red;
			continue;
		case 1:				/* then */
			if (cx->type != C_IF)
				goto syntax;
			cx->a = emit(S_IFBAD, 0, 0);
			cx->type = C_THEN;
			cx->some = 0;
			continue;
		case 2:				/* elif */
		case 3:				/* else */
		case 4:				/* fi */
			if (cx->type == C_THEN) {
				cx->b = emit(S_JMP, 0, cx->b);
				steps[cx->a].a = nsteps;
				if (w == 4)
					emit(S_ZERO, 0, 0);
			} else if (cx->type != C_ELSE || w != 4)
				goto syntax;
			if (w == 4) {
				chain(cx->b);
				goto close;
			}
			cx->type = w == 2 ? C_IF : C_ELSE;
			cx->some = 0;
			continue;
		case 5:				/* while */
		case 6:				/* until */
			i = emit(S_LOOP, 0, 0);
			open1(C_WHILE);
			cx->red = red;
			cx->a = i;
			cx->c = w == 5 ? S_IFBAD : S_IFOK;
			continue;
		case 7:				/* for */
			next();
			s = text + tokn;
			if (bad)
				break;
			if (tok == T_EOF) {
				openkind = "for";
				goto more;
			}
			if (tok == T_LP && *p == '(') {
				/* for ((a; b; c)): a; loop: go to b; c; b, out if not;
				 * the body, and back to c. */
				p++;
				if ((i = upto(';')) < 0)
					goto more;
				if (text[i])
					emit(S_ARITH, 0, i);
				if ((w = upto(';')) < 0 || (n = upto(')')) < 0)
					goto more;
				if (*p != ')')
					goto syntax;
				p++;
				i = emit(S_LOOP, 1, 0);
				emit(S_JMP, 0, nsteps + 2);
				emit(text[n] ? S_ARITH : S_NOP, 0, n);
				emit(text[w] ? S_ARITH : S_ZERO, 0, w);
				open1(C_DO);
				cx->red = red;
				cx->a = i + 1;
				cx->c = emit(S_IFBAD, 0, 0);
				while (next() == T_NL || tok == T_SEMI)
					;
				if (tok == T_EOF) {
					openkind = "for";
					goto more;
				}
				if (tok != T_WORD || quoted || strcmp(text + tokn, "do") != 0)
					goto syntax;
				continue;
			}
			if (tok != T_WORD || quoted || *s == 0 || namelen(s) != strlen(s))
				goto syntax;
			emit(S_FOR, 0, tokn);
			while (next() == T_NL)
				;
			if (tok == T_WORD && strcmp(text + tokn, "in") == 0)
				while (next() == T_WORD && !bad)
					emit(S_WORD, 0, tokn);
			if (bad)
				break;
			if (tok == T_BAD && unfinished)
				goto more;
			if (tok == T_EOF) {
				openkind = "for";
				goto more;
			}
			if (tok != T_SEMI && tok != T_NL)
				goto syntax;
			while (next() == T_NL)
				;
			if (tok == T_EOF) {
				openkind = "for";
				goto more;
			}
			if (tok != T_WORD || quoted || strcmp(text + tokn, "do") != 0)
				goto syntax;
			i = emit(S_FORGO, 0, 0);
			open1(C_DO);
			cx->red = red;
			cx->a = i;
			cx->c = emit(S_NEXT, 0, 0);
			continue;
		case 8:				/* do */
			if (cx->type != C_WHILE)
				goto syntax;
			cx->c = emit(cx->c, 0, 0);
			cx->type = C_DO;
			cx->loop = 1;
			cx->some = 0;
			continue;
		case 9:				/* done */
			if (cx->type != C_DO)
				goto syntax;
			/* A for goes back to its S_NEXT, a while to its condition. */
			emit(S_DONE, 0, steps[cx->c].op == S_NEXT ? cx->c : cx->a + 1);
			steps[cx->c].a = nsteps;
			if (steps[cx->a].op == S_JMP)	/* for (( )): cx->a is after it */
				cx->a--;
			steps[cx->a].a = nsteps;
			emit(S_LPOP, 0, 0);
			goto close;
		case 10:			/* { */
			open1(C_BRACE);
			cx->red = red;
			continue;
		case 11:			/* } */
			if (cx->type != C_BRACE)
				goto syntax;
			goto close;
		case 12:			/* ! */
			begin();
			steps[cx->pipe].n ^= PI_NOT;
			need = 1;
			continue;
		}
		if (bad)
			break;
		begin();
		need = 0;
		n = namelen(s);
		if (n && s[n] == '=') {
			emit(S_ASG, 0, tokn);
			plain = 1;
		} else {
			emit(S_WORD, 0, tokn);
			plain = 0;
			st = 1;
		}
		continue;
close:
		red = cx->red;
		cx--;
		st = 2;
		need = 0;
	}
	if (bad) {
		complain(bad, (char *)0);
		goto fail;
	}
more:
	if (bad) {
		complain(bad, (char *)0);
		goto fail;
	}
	nsteps = np0;
	ntext = nt0;
	/* As zsh's prompt says it: all that is open, the outermost first. */
	outer[0] = 0;
	for (n = 1; &ctx[n] <= cx && strlen(outer) < sizeof outer - 20; n++) {
		strcat(outer, kinds[ctx[n].loop ? C_WHILE : ctx[n].type & 7]);
		if (&ctx[n] < cx || *openkind)
			strcat(outer, " ");
	}
	strcat(outer, openkind);
	openkind = outer;
	return P_MORE;
syntax:
	if (bad)
		complain(bad, (char *)0);
	else {
		flush();
		s = tok0;
		if (tok == T_NL || tok == T_EOF || *s == 0 || *s == '\n')
			complain("parse error near `\\n'", (char *)0);
		else {
			if (tok == T_WORD)
				p = skipword(s);
			else if (p <= s)
				p = s + 1;
			outs("fsh: parse error near `");
			while (s < p)
				outc(*s++);
			outs("'\n");
			errflush();
		}
	}
fail:
	nsteps = np0;
	ntext = nt0;
	return P_ERR;
}
