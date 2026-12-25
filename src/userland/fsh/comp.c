/* SPDX-License-Identifier: BSD-2-Clause
 * SPDX-FileCopyrightText: Copyright (c) 2026 flux and the FGX contributors
 *
 * comp.c -- Tab: the word before the cursor is completed, as a command, a file or a
 * variable.  The names are kept in arena[] and av[], which are free at a prompt.
 */
#include "fsh.h"

static char word[NLINE / 4];		/* the word, without its quotes */
static int fold;			/* capitals or not */

static int same(a, b)
int a, b;
{
	if (fold) {
		if (a >= 'A' && a <= 'Z')
			a += 32;
		if (b >= 'A' && b <= 'Z')
			b += 32;
	}
	return a == b;
}

/* s, and `end' after it, is a name if it begins with p. */
static void name(s, p, end)
char *s, *p;
int end;
{
	int i, k;

	for (i = 0; p[i]; i++)
		if (!same(s[i], p[i]))
			return;
	k = strlen(s);
	if (ac >= NAV || an + k + 2 >= NARENA)
		return;
	av[ac] = arena + an;
	bcopy(s, arena + an, k);
	an += k;
	if (end)
		arena[an++] = end;
	arena[an++] = 0;
	for (i = 0; i < ac; i++)		/* two directories may have it */
		if (strcmp(av[i], av[ac]) == 0) {
			an = (int)(av[ac] - arena);
			return;
		}
	ac++;
}

/* The files in d that begin with p; run: only what can be run. */
static void files(d, p, run)
char *d, *p;
int run;
{
	static char path[MAXPATHLEN];
	struct stat sb;
	struct direct *dp;
	DIR *dir;
	int k, i, end;

	if ((dir = opendir(*d ? d : ".")) == 0)
		return;
	k = strlen(d);
	while ((dp = readdir(dir)) != 0) {
		if (dp->d_name[0] == '.' && (p[0] != '.' || dp->d_name[1] == 0 ||
		    dp->d_name[1] == '.' && dp->d_name[2] == 0))
			continue;
		for (i = 0; p[i] && same(dp->d_name[i], p[i]); i++)
			;
		if (p[i])
			continue;
		end = 0;
		if (k + strlen(dp->d_name) + 2 < sizeof path) {
			strcpy(path, d);
			if (k && path[k - 1] != '/')
				strcat(path, "/");
			strcat(path, dp->d_name);
			if (stat(path, &sb) == 0) {
				if ((sb.st_mode & S_IFMT) == S_IFDIR)
					end = '/';
				if (run && (end || !(sb.st_mode & 0111)))
					continue;
			}
		}
		name(dp->d_name, p, end);
	}
	closedir(dir);
}

/* The names of a table of var.c's. */
static void table(t, n, p)
char *t, *p;
int n;
{
	char *e, *q;

	for (e = t + n; t < e; t += strlen(t) + 1) {
		q = strchr(t, '=');
		*q = 0;
		name(t + 1, p, 0);
		*q = '=';
	}
}

static void commands(p)
char *p;
{
	static char d[MAXPATHLEN];
	char *s;
	int i, n;

	for (i = 0; (s = biname(i)) != 0; i++)
		name(s, p, 0);
	table(aliases, naliases, p);
	for (s = getvar("PATH", 4); s && *s; s += *s == ':') {
		for (n = 0; *s && *s != ':'; s++)
			if (n < sizeof d - 1)
				d[n++] = *s;
		d[n] = 0;
		files(d, p, 1);
	}
}

static int special(c)
int c;
{
	return c && strchr(" \t\n;&|<>()$`\\\"'*?[]{}#!~", c) != 0;
}

/* only: list, do not change the line (^D). */
void complete(only)
int only;
{
	static char out[NLINE / 4];
	int start, i, n, k, q, com, c;
	char *p, *s, *t;

	/* The word: back from the cursor to what ends one. */
	start = q = 0;
	com = 1;
	for (i = 0; i < cur; i++) {
		c = line[i];
		if (q) {
			if (c == q)
				q = 0;
			continue;
		}
		if (c == '\\')
			i++;
		else if (c == '\'' || c == '"')
			q = c;
		else if (c == ' ' || c == '\t') {
			if (i > start && com) {		/* a word was there */
				line[len] = 0;
				k = i - start;
				p = line + start;
				com = k == 2 && (strncmp(p, "do", 2) == 0 ||
				    strncmp(p, "if", 2) == 0) ||
				    k == 4 && (strncmp(p, "then", 4) == 0 ||
				    strncmp(p, "else", 4) == 0) ||
				    k == 5 && strncmp(p, "while", 5) == 0 || k == 1 && *p == '!';
			}
			start = i + 1;
		} else if (c == ';' || c == '&' || c == '|' || c == '(' || c == '\n' || c == '`') {
			com = 1;
			start = i + 1;
		} else if (c == '<' || c == '>') {
			com = 0;
			start = i + 1;
		} else if (c == '=' || c == ':') {	/* x=/bin/... */
			com = 0;
			start = i + 1;
		}
	}
	n = 0;
	q = 0;
	for (i = start; i < cur && n < sizeof word - 1; i++) {
		c = line[i];
		if (q ? c == q : c == '\'' || c == '"') {
			q = q ? 0 : c;
			continue;
		}
		if (c == '\\' && i + 1 < cur)
			c = line[++i];
		word[n++] = c;
	}
	word[n] = 0;
	q = q || start < cur && (line[start] == '\'' || line[start] == '"') ? line[start] : 0;

	an = ac = xfail = 0;
	p = word;
	for (fold = 0; fold < 2 && ac == 0; fold++) {
		if (word[0] == '$') {
			p = word + 1;
			table(vars, nvars, p);
			continue;
		}
		if ((s = strrchr(word, '/')) == 0) {
			if (com) {
				if (word[0])
					commands(word);
			} else
				files("", word, 0);
			continue;
		}
		p = s + 1;
		k = (int)(p - word);
		if (word[0] == '~') {			/* ~/x and ~user/x */
			struct passwd *pw;

			*(t = strchr(word, '/')) = 0;
			s = word[1] ? (pw = getpwnam(word + 1)) ? pw->pw_dir : "" :
			    getvar("HOME", 4);
			*t = '/';
			strcpy(out, s ? s : "");
			if (strlen(out) + strlen(t) >= sizeof out)
				return;
			strncat(out, t, (int)(p - t));
		} else {
			strncpy(out, word, k);
			out[k] = 0;
		}
		files(out, p, 0);
	}
	if (ac == 0) {
		ring();
		return;
	}
	for (i = 1; i < ac; i++) {			/* in order */
		t = av[i];
		for (k = i; k > 0 && strcmp(av[k - 1], t) > 0; k--)
			av[k] = av[k - 1];
		av[k] = t;
	}
	/* What they have in common. */
	n = strlen(av[0]);
	for (i = 1; i < ac; i++)
		for (k = 0; k < n; k++)
			if (!same(av[0][k], av[i][k]))
				n = k;
	if (only || ac > 1 && n <= strlen(p)) {
		if (!only)
			ring();
		list(ac);
		return;
	}
	/* The word as it was typed to its last /, then the name with what it needs. */
	k = 0;
	for (i = start; i < cur; i++)
		if (line[i] == '/' || line[i] == '$' && i == start || i == start && q)
			k = i + 1 - start;
	s = out;
	t = av[0];
	for (i = 0; i < n && s < out + sizeof out - 4; i++) {
		if (!q && special(t[i]))
			*s++ = '\\';
		*s++ = t[i];
	}
	if (ac == 1 && s[-1] != '/') {
		if (q)
			*s++ = q;
		*s++ = ' ';
	}
	*s = 0;
	replace(start + k, out);
	if (ac > 1)
		ring();
}
