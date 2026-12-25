/* SPDX-License-Identifier: BSD-2-Clause
 * SPDX-FileCopyrightText: Copyright (c) 2026 flux and the FGX contributors
 *
 * glob.c -- patterns: *, ?, [...].  A backslash takes the meaning from the character
 * after it; expand.c puts one before each that was quoted.
 */
#include "fsh.h"

/* Is c in the set at p, just after the [?  *end is left after the ]. */
static int inset(c, p, end)
int c;
char *p, **end;
{
	int not, hit, lo, hi, first;

	not = *p == '!' || *p == '^';
	if (not)
		p++;
	hit = 0;
	for (first = 1; *p && (first || *p != ']'); first = 0) {
		if (*p == '\\' && p[1])
			p++;
		lo = hi = *p++ & 255;
		if (*p == '-' && p[1] && p[1] != ']') {
			p++;
			if (*p == '\\' && p[1])
				p++;
			hi = *p++ & 255;
		}
		if (c >= lo && c <= hi)
			hit = 1;
	}
	*end = *p ? p + 1 : 0;
	return hit != not;
}

int match(s, p)
char *s, *p;
{
	char *star, *from, *e;

	star = from = 0;
	for (;;) {
		if (*p == '*') {
			star = ++p;
			from = s;
			continue;
		}
		if (*s == 0 && *p == 0)
			return 1;
		if (*s) {
			if (*p == '?') {
				s++, p++;
				continue;
			}
			if (*p == '[') {
				if (inset(*s & 255, p + 1, &e) && e) {
					s++, p = e;
					continue;
				}
				if (e == 0 && *s == '[') {	/* no ]: itself */
					s++, p++;
					continue;
				}
			} else if (*p) {
				e = *p == '\\' && p[1] ? p + 1 : p;
				if (*e == *s) {
					s++, p = e + 1;
					continue;
				}
			}
		}
		if (star == 0 || *from == 0)
			return 0;
		p = star;
		s = ++from;
	}
}

void unquote(s)
char *s;
{
	char *d;

	for (d = s; *s; *d++ = *s++)
		if (*s == '\\' && s[1])
			s++;
	*d = 0;
}

static int haspat(s, n)
char *s;
int n;
{
	for (; n > 0; s++, n--)
		if (*s == '\\')
			s++, n--;
		else if (*s == '*' || *s == '?' || *s == '[')
			return 1;
	return 0;
}

static void puts1(s)
char *s;
{
	while (*s)
		put(*s++);
}

/* The word in arena[] from `from' to an has a pattern: the names that match are put
 * in its place and in av[], in order, or it stays as it is without its backslashes.
 *
 * Part by part, from the left: arena[] has the paths found so far, one after the
 * other, and the next part makes a new row of them behind. */
void globword(from)
int from;
{
	static char part[256];
	struct stat sb;
	struct direct *dp;
	DIR *dir;
	char *w, *q;
	int row, next, i, n, k, j, first, last, slash;

	put(0);
	row = an;
	put(0);					/* one path: nothing yet */
	n = 1;
	w = arena + from;
	last = 0;
	while (n > 0 && !last && !xfail) {
		for (k = 0; w[k] && w[k] != '/'; k++)
			if (w[k] == '\\' && w[k + 1])
				k++;
		if (k >= sizeof part - 1)
			break;
		bcopy(w, part, k);
		part[k] = 0;
		slash = 0;
		w += k;
		while (*w == '/')
			w++, slash++;
		last = *w == 0;
		next = an;
		j = 0;
		for (q = arena + row, i = 0; i < n && !xfail; i++, q += strlen(q) + 1) {
			if (!haspat(part, k)) {
				first = an;
				puts1(q);
				for (k = 0; part[k]; k++) {
					if (part[k] == '\\' && part[k + 1])
						k++;
					put(part[k]);
				}
				for (k = 0; k < slash; k++)
					put('/');
				put(0);
				k = strlen(part);
				if (last && lstat(arena + first, &sb) < 0)
					an = first;
				else
					j++;
				continue;
			}
			if ((dir = opendir(*q ? q : ".")) == 0)
				continue;
			while ((dp = readdir(dir)) != 0 && !xfail && !intr) {
				if (dp->d_name[0] == '.' && (part[0] != '.' ||
				    dp->d_name[1] == 0 ||
				    dp->d_name[1] == '.' && dp->d_name[2] == 0))
					continue;
				if (!match(dp->d_name, part))
					continue;
				first = an;
				puts1(q);
				puts1(dp->d_name);
				if (slash) {
					put(0);
					an--;
					if (stat(arena + first, &sb) < 0 ||
					    (sb.st_mode & S_IFMT) != S_IFDIR) {
						an = first;
						continue;
					}
					for (first = 0; first < slash; first++)
						put('/');
				}
				put(0);
				j++;
			}
			closedir(dir);
		}
		if (xfail)
			break;
		bcopy(arena + next, arena + row, an - next);
		an -= next - row;
		n = j;
	}
	if (xfail)
		return;
	if (n == 0 || !last) {
		an = row;
		unquote(arena + from);
		an = from + strlen(arena + from) + 1;
		if (ac < NAV)
			av[ac++] = arena + from;
		av[ac] = 0;
		return;
	}
	bcopy(arena + row, arena + from, an - row);
	an -= row - from;
	first = ac;
	for (q = arena + from, i = 0; i < n; i++, q += strlen(q) + 1) {
		if (ac >= NAV) {
			complain("argument list too long", (char *)0);
			xfail = 1;
			return;
		}
		for (k = ac++; k > first && strcmp(av[k - 1], q) > 0; k--)
			av[k] = av[k - 1];
		av[k] = q;
	}
	av[ac] = 0;
}
