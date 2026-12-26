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
#define NAL	4

char src[NSRC], text[NTEXT];
struct step steps[NSTEP];
int nsrc, ntext, nsteps;
char *openkind;

/* What is open, cx the last: tables rather than one of structures, which costs half
 * the code.  A step's number is -1 while it is not there. */
static int cx;
static char ctype[NCTX];
static char csome[NCTX];		/* it has a command */
static char cloop[NCTX];		/* C_DO: a while's */
static int clist[NCTX], cpipe[NCTX], celem[NCTX];
static int candor[NCTX];		/* the && or || to be told where to go */
static int cred[NCTX];			/* S_RED of the block it is, in the one below */
static int ca[NCTX], cb[NCTX], cc[NCTX];

static int p;				/* the next character, a place in src[] */
static int tok0;			/* the token's first */
static int tok, tokn, tokr, quoted;	/* its kind, place in text[], a redirection's n */
static int unfinished;			/* T_BAD: more would make it good */
static int pending;			/* |& is 2>&1 and then | */
static char *bad;			/* a full table, or what fsh has not */
static int alrem[NAL];			/* aliases in use: what is left of src[] after them */
static char *alname[NAL];
static int nal;
static int alnext;			/* the last one ended in a space: src[] left there */

static char outer[64];
static char *kinds[] = { "", "if", "then", "else", "while", "for", "subsh", "cursh" };

/* Reserved words; the first letter of each is looked at first. */
#define W_IF	0
#define W_THEN	1
#define W_ELIF	2
#define W_ELSE	3
#define W_FI	4
#define W_DO	5
#define W_DONE	6
#define W_CLOSE	7			/* to here: they want a finished list before them */
#define W_WHILE	8
#define W_UNTIL	9
#define W_FOR	10
#define W_OPEN	11
#define W_NOT	12
#define W_CASE	13			/* from here: not in fsh */
static char *words[] = { "if", "then", "elif", "else", "fi", "do", "done", "}", "while",
	"until", "for", "{", "!", "case", "select", "function", "repeat", "foreach", "[[",
	"esac", 0 };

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
	for (n = 0; isname(*s); s++)
		n++;
	return n;
}

static void full(s)
char *s;
{
	if (bad == 0)
		bad = s;
}

/* The end of the word at place i of src[], past quotes and brackets; -1 if it is not
 * all there, and then openkind says what is open. */
static int skipword(i)
int i;
{
	static char open[NOPEN];
	int n, c, in;

	n = in = 0;				/* in = open[n], what was opened last */
	for (; (c = src[i]) != 0; i++) {
		if (in == '\'') {
			if (c == in)
				in = open[--n];
			continue;
		}
		if (c == '\\') {
			if (src[++i] == 0) {
				openkind = "";
				return -1;
			}
			continue;
		}
		if (c == in) {
			in = open[--n];
			continue;
		}
		if (c == '$') {
			c = src[i + 1];
			if (c == '\'' && in != '"') {	/* $'...', where \' is a ' */
				for (i += 2; (c = src[i]) != 0 && c != '\''; i++)
					if (c == '\\' && src[i + 1])
						i++;
				if (c == 0) {
					openkind = "quote";
					return -1;
				}
				continue;
			}
			if (c != '(' && c != '{')
				continue;
			i++;
			c = c == '(' ? ')' : '}';
		} else if (c != '`') {
			if (in == '"')
				continue;
			if (c == '\'') {
				if (in == '}' && open[n - 1] == '"')
					continue;
			} else if (c == '(' && in == ')')
				c = ')';
			else if (c != '"') {
				if (n == 0 && strchr(" \t\n;&|<>()", c))
					return i;
				continue;
			}
		}
		if (n == NOPEN - 1) {
			full("nested too deep");
			return -1;
		}
		open[++n] = in = c;
	}
	if (n == 0)
		return i;
	openkind = in == '\'' ? "quote" : in == '"' ? "dquote" : in == '`' ? "bquote" :
	    in == ')' ? "cmdsubst" : "braceparam";
	return -1;
}

/* src[] from i to e into text[]; its place there. */
static int keep(i, e)
int i, e;
{
	int at, n;

	at = ntext;
	n = e - i;
	if (ntext + n >= NTEXT) {
		full("line too long");
		return 0;
	}
	bcopy(src + i, text + ntext, n);
	ntext += n;
	text[ntext++] = 0;
	return at;
}

static void blanks()
{
	while (src[p] == ' ' || src[p] == '\t')
		p++;
}

/* If c is next, past it. */
static int take1(c)
int c;
{
	if (src[p] != c)
		return 0;
	p++;
	return 1;
}

static int next()
{
	int c, t, d, e;

	if (pending) {
		pending = 0;
		return tok = T_PIPE;
	}
	for (;;) {
		blanks();
		if (src[p] == '\\' && src[p + 1] == '\n') {
			p += 2;
			continue;
		}
		if (src[p] != '#')
			break;
		while (src[p] && src[p] != '\n')
			p++;
	}
	tok0 = p;
	c = src[p];
	if (c == 0)
		return tok = T_EOF;
	d = -1;
	if (c >= '0' && c <= '9' && (src[p + 1] == '<' || src[p + 1] == '>')) {
		d = c - '0';
		c = src[++p];
	}
	t = R_IN;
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
		if (take1('|'))
			return tok = T_OR;
		if (!take1('&'))
			return tok = T_PIPE;
		pending = 1;
		tokr = 2 + R_DUP * 16;
		tokn = ntext;
		if (ntext + 2 < NTEXT) {
			text[ntext++] = '1';
			text[ntext++] = 0;
		}
		return tok = T_REDIR;
	case '&':
		p++;
		if (take1('&'))
			return tok = T_AND;
		if (!take1('>'))
			return tok = T_AMP;
		t = take1('>') ? R_ALLAPP : R_ALL;
		d = 1;
		break;
	case '<':
		p++;
		if (src[p] == '<' || src[p] == '(') {
			full(src[p] == '(' ? "<( ) is not in fsh" : "<< is not in fsh");
			return tok = T_BAD;
		}
		if (d < 0)
			d = 0;
		if (take1('&'))
			t = R_DUP;
		break;
	case '>':
		p++;
		if (d < 0)
			d = 1;
		t = take1('>') ? R_APP : take1('&') ? R_DUP : R_OUT;
		take1('|');
		break;
	default:
		if ((e = skipword(p)) < 0) {
			unfinished = 1;
			return tok = T_BAD;
		}
		tokn = keep(p, e);
		quoted = 0;
		for (; p < e; p++) {
			c = src[p];
			if (c == '\'' || c == '"' || c == '\\' || c == '$' || c == '`')
				quoted = 1;
		}
		return tok = T_WORD;
	}
	blanks();
	if ((e = skipword(p)) < 0 || e == p) {
		unfinished = e < 0;
		tok0 = p;
		return tok = T_BAD;
	}
	tokr = d + t * 16;
	tokn = keep(p, e);
	p = e;
	return tok = T_REDIR;
}

static int emit(op, n, a)
int op, n, a;
{
	struct step *s;

	if (nsteps >= NSTEP - 1) {
		full("line too long");
		return nsteps;
	}
	s = &steps[nsteps];
	s->op = op;
	s->n = n;
	s->a = a;
	return nsteps++;
}

static int emit1(op)
int op;
{
	return emit(op, 0, 0);
}

/* Step i goes to the next one. */
static void here(i)
int i;
{
	steps[i].a = nsteps;
}

static void flag(i, n)
int i, n;
{
	steps[i].n |= n;
}

static void open1(type)
int type;
{
	if (type == C_TOP)
		cx = 0;
	else if (cx == NCTX - 1) {
		full("nested too deep");
		return;
	} else
		cx++;
	ctype[cx] = type;
	csome[cx] = cloop[cx] = 0;
	clist[cx] = cpipe[cx] = celem[cx] = candor[cx] = cb[cx] = -1;
}

/* A command begins: the steps it is in, if they are not there yet. */
static void begin()
{
	if (clist[cx] < 0)
		clist[cx] = emit1(S_LIST);
	if (cpipe[cx] < 0) {
		cpipe[cx] = emit(S_PIPE, cx ? PI_IN : 0, 0);
		emit(S_TEXT, 0, tok0);
	}
	if (celem[cx] < 0)
		celem[cx] = emit1(S_ELEM);
	csome[cx] = 1;
}

/* A block begins; its S_RED. */
static int block()
{
	begin();
	flag(cpipe[cx], PI_BLOCK);
	return emit1(S_RED);
}

static void endelem(n)
int n;
{
	here(celem[cx]);
	flag(celem[cx], n);
	celem[cx] = -1;
}

static void endpipe()
{
	int i, n, e;

	if ((i = cpipe[cx]) < 0)
		return;
	endelem(EL_LAST);
	for (e = tok0; src[e - 1] == ' ' || src[e - 1] == '\t'; e--)
		;
	n = e - steps[i + 1].a;
	flag(i + 1, n > 255 ? 255 : n);
	emit1(S_PEND);
	here(i);
	if (candor[cx] >= 0)
		here(candor[cx]);
	candor[cx] = cpipe[cx] = -1;
}

static void endlist(bg)
int bg;
{
	if (clist[cx] < 0)
		return;
	endpipe();
	flag(clist[cx], bg);
	here(clist[cx]);
	clist[cx] = -1;
}

/* An alias's text takes the word's place in src[].  One whose text the word is in is
 * not used again. */
static int alias()
{
	char *al;
	int i, n;

	if (quoted || nal == NAL || (al = getalias(text + tokn, ntext - tokn - 1)) == 0)
		return 0;
	n = strlen(src + p);
	while (nal > 0 && n < alrem[nal - 1])
		nal--;
	for (i = 0; i < nal; i++)
		if (alname[i] == al)
			return 0;
	i = strlen(al);
	if (tok0 + i + n + 1 >= NSRC) {
		full("line too long");
		return 0;
	}
	ntext = tokn;
	bcopy(src + p, src + tok0 + i, n + 1);
	bcopy(al, src + tok0, i);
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
	int n, d, i;

	i = p;
	for (n = 0; (d = src[p]) != 0; p++) {
		if (n == 0 && d == c)
			return keep(i, p++);
		if (d == '(')
			n++;
		else if (d == ')')
			n--;
	}
	openkind = "math";
	return -1;
}

/* What ended a `for' that is not all there. */
#define G_OK	0
#define G_MORE	1
#define G_SYNTAX 2

/* `do' comes, after newlines. */
static int wantdo()
{
	while (next() == T_NL)
		;
	if (tok == T_EOF || tok == T_BAD && unfinished) {
		if (tok == T_EOF)
			openkind = "for";
		return G_MORE;
	}
	return tok == T_WORD && !quoted && strcmp(text + tokn, "do") == 0 ? G_OK : G_SYNTAX;
}

/* for x in ...; do, or for ((a; b; c)); do. */
static int loop()
{
	int i, w, n;
	char *s;

	next();
	if (tok == T_EOF) {
		openkind = "for";
		return G_MORE;
	}
	if (tok == T_LP && src[p] == '(') {
		/* a; loop: go to b; c; b, out if not; the body, and back to c. */
		p++;
		if ((i = upto(';')) < 0)
			return G_MORE;
		if (text[i])
			emit(S_ARITH, 0, i);
		if ((w = upto(';')) < 0 || (n = upto(')')) < 0)
			return G_MORE;
		if (!take1(')'))
			return G_SYNTAX;
		emit(S_LOOP, 1, 0);
		i = emit(S_JMP, 0, nsteps + 2);
		emit(text[n] ? S_ARITH : S_NOP, 0, n);
		emit(text[w] ? S_ARITH : S_ZERO, 0, w);
		open1(C_DO);
		ca[cx] = i;
		cc[cx] = emit1(S_IFBAD);
		take1(';');
		return wantdo();
	}
	s = text + tokn;
	if (tok != T_WORD || quoted || *s == 0 || s[namelen(s)])
		return G_SYNTAX;
	emit(S_FOR, 0, tokn);
	while (next() == T_NL)
		;
	if (tok == T_WORD && strcmp(text + tokn, "in") == 0)
		while (next() == T_WORD && !bad)
			emit(S_WORD, 0, tokn);
	if (tok == T_EOF)
		openkind = "for";
	if (tok == T_EOF || tok == T_BAD && unfinished)
		return G_MORE;
	if (tok != T_SEMI && tok != T_NL)
		return G_SYNTAX;
	if ((n = wantdo()) != G_OK)
		return n;
	i = emit1(S_FORGO);
	open1(C_DO);
	ca[cx] = i;
	cc[cx] = emit1(S_NEXT);
	return G_OK;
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
	p = from;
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
			goto fail;
		if (tok == T_BAD) {
			if (unfinished)
				goto more;
			goto syntax;
		}
again:
		if (st == 1) {
			if (tok == T_WORD) {
				if (alnext >= 0 && strlen(src + tok0) <= alnext) {
					alnext = -1;
					if (alias())
						continue;
				}
				emit(S_WORD, 0, tokn);
				continue;
			}
			if (tok == T_REDIR) {
				emit(S_REDIR, tokr, tokn);
				continue;
			}
			if (tok == T_LP) {
				if (steps[nsteps - 1].op == S_WORD && src[p] == ')')
					full("functions are not in fsh");
				goto syntax;
			}
			emit1(S_CMD);
			flag(celem[cx], EL_PLAIN);
			plain = 0;
			st = 2;
			red = -1;
		}
		if (st == 2) {
			if (tok == T_REDIR && red >= 0) {
				if (jmp < 0) {
					jmp = emit1(S_JMP);
					flag(red, 1);
					here(red);
				}
				emit(S_REDIR, tokr, tokn);
				continue;
			}
			if (jmp >= 0) {
				emit1(S_RDONE);
				here(jmp);
				emit1(S_UNRED);
				jmp = -1;
			}
			st = 0;
			switch (tok) {
			case T_PIPE:
				flag(cpipe[cx], PI_MULTI);
				endelem(0);
				need = 1;
				continue;
			case T_AND:
			case T_OR:
				endpipe();
				candor[cx] = emit1(tok == T_AND ? S_IFBAD : S_IFOK);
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
		if (plain && tok != T_WORD && tok != T_REDIR) {
			st = 1;			/* only assignments and redirections */
			goto again;
		}
		switch (tok) {
		case T_NL:
			continue;
		case T_SEMI:
			if (need)
				goto syntax;
			continue;
		case T_EOF:
			if (need) {
				openkind = candor[cx] < 0 ? "pipe" :
				    steps[candor[cx]].op == S_IFBAD ? "cmdand" : "cmdor";
				goto more;
			}
			if (cx)
				goto more;
			emit1(S_END);
			if (bad)
				goto fail;
			return P_OK;
		case T_RP:
			if (ctype[cx] != C_SUB || need || !csome[cx])
				goto syntax;
			here(ca[cx]);
			goto close;
		case T_REDIR:
			begin();
			emit(S_REDIR, tokr, tokn);
			plain = 1;
			need = 0;
			continue;
		case T_LP:
			if (plain)
				goto syntax;
			red = block();
			need = 0;
			if (take1('(')) {		/* (( ... )) */
				if ((i = upto(')')) < 0)
					goto more;
				if (!take1(')'))
					goto syntax;
				emit(S_ARITH, 0, i);
				st = 2;
				continue;
			}
			i = emit1(S_SUB);
			open1(C_SUB);
			ca[cx] = i;
			cred[cx] = red;
			continue;
		case T_WORD:
			break;
		default:
			goto syntax;
		}

		s = text + tokn;
		w = W_CASE - 1;
		if (!quoted && !plain)
			for (i = 0; words[i]; i++)
				if (*s == *words[i] && strcmp(words[i], s) == 0) {
					w = i;
					break;
				}
		if (w == W_CASE - 1 && *s != '!') {
			if (alias())
				continue;
			w = -1;
		}
		if (w >= W_CASE) {
			complain(s, "not in fsh");
			goto fail1;
		}
		n = ctype[cx];
		if (w >= 0) {
			if (w == W_IF || w >= W_WHILE && w <= W_OPEN)
				red = block();
			else if (w <= W_CLOSE) {
				if (need || !csome[cx])
					goto syntax;
				endlist(0);
				csome[cx] = 0;
			}
			need = 0;
		}
		switch (w) {
		case W_IF:
			open1(C_IF);
			cred[cx] = red;
			continue;
		case W_THEN:
			if (n != C_IF)
				goto syntax;
			ca[cx] = emit1(S_IFBAD);
			ctype[cx] = C_THEN;
			continue;
		case W_ELIF:
		case W_ELSE:
		case W_FI:
			if (n == C_THEN) {
				cb[cx] = emit(S_JMP, 0, cb[cx]);
				here(ca[cx]);
				if (w == W_FI)
					emit1(S_ZERO);
			} else if (n != C_ELSE || w != W_FI)
				goto syntax;
			if (w == W_FI) {		/* all the S_JMPs come here */
				for (i = cb[cx]; i >= 0; i = n) {
					n = steps[i].a;
					here(i);
				}
				goto close;
			}
			ctype[cx] = w == W_ELIF ? C_IF : C_ELSE;
			continue;
		case W_WHILE:
		case W_UNTIL:
			i = emit1(S_LOOP);
			open1(C_WHILE);
			cred[cx] = red;
			ca[cx] = i;
			cc[cx] = w == W_WHILE ? S_IFBAD : S_IFOK;
			continue;
		case W_FOR:
			i = loop();
			if (bad)
				goto fail;
			if (i == G_MORE)
				goto more;
			if (i == G_SYNTAX)
				goto syntax;
			cred[cx] = red;
			continue;
		case W_DO:
			if (n != C_WHILE)
				goto syntax;
			cc[cx] = emit1(cc[cx]);
			ctype[cx] = C_DO;
			cloop[cx] = 1;
			continue;
		case W_DONE:
			if (n != C_DO)
				goto syntax;
			/* A for goes back to its S_NEXT, a while to its condition. */
			emit(S_DONE, 0, steps[cc[cx]].op == S_NEXT ? cc[cx] : ca[cx] + 1);
			here(cc[cx]);
			if (steps[ca[cx]].op == S_JMP)	/* for (( )): ca is after its S_LOOP */
				ca[cx]--;
			here(ca[cx]);
			emit1(S_LPOP);
			goto close;
		case W_OPEN:
			open1(C_BRACE);
			cred[cx] = red;
			continue;
		case W_CLOSE:
			if (n != C_BRACE)
				goto syntax;
			goto close;
		case W_NOT:
			begin();
			steps[cpipe[cx]].n ^= PI_NOT;
			need = 1;
			continue;
		}
		begin();
		need = 0;
		n = namelen(s);
		plain = n && s[n] == '=';
		emit(plain ? S_ASG : S_WORD, 0, tokn);
		st = !plain;
		continue;
close:
		red = cred[cx--];
		st = 2;
		need = 0;
	}
more:
	if (bad)
		goto fail;
	nsteps = np0;
	ntext = nt0;
	/* As zsh's prompt says it: all that is open, the outermost first. */
	outer[0] = 0;
	for (n = 1; n <= cx && strlen(outer) < sizeof outer - 20; n++) {
		strcat(outer, kinds[cloop[n] ? C_WHILE : ctype[n] & 7]);
		if (n < cx || *openkind)
			strcat(outer, " ");
	}
	strcat(outer, openkind);
	openkind = outer;
	return P_MORE;
syntax:
	if (bad)
		goto fail;
	flush();
	outs("fsh: parse error near `");
	i = tok0;
	if (tok == T_NL || tok == T_EOF || src[i] == 0 || src[i] == '\n')
		outs("\\n");
	else {
		if (tok == T_WORD)
			p = skipword(i);
		else if (p <= i)
			p = i + 1;
		while (i < p)
			outc(src[i++]);
	}
	outs("'\n");
	errflush();
	goto fail1;
fail:
	say(bad);
fail1:
	nsteps = np0;
	ntext = nt0;
	return P_ERR;
}
