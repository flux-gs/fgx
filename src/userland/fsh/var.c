/* SPDX-License-Identifier: BSD-2-Clause
 * SPDX-FileCopyrightText: Copyright (c) 2026 flux and the FGX contributors
 *
 * var.c -- variables and aliases, one after the other in a table each: "xNAME=value",
 * a NUL at the end, x is E for an exported variable.
 */
#include "fsh.h"

char vars[NVAR], aliases[NALIAS];
int nvars, naliases;

static char *find(t, n, s, len)
char *t, *s;
int n, len;
{
	char *e;

	for (e = t + n; t < e; t += strlen(t) + 1)
		if (t[len + 1] == '=' && strncmp(t + 1, s, len) == 0)
			return t;
	return 0;
}

static void drop(t, n, q)
char *t, *q;
int *n;
{
	int k;

	k = strlen(q) + 1;
	bcopy(q + k, q, (int)(t + *n - q) - k);
	*n -= k;
}

/* The value may be in the table itself (x=$x). */
static void put1(t, n, max, flag, s, len, value)
char *t, *s, *value;
int *n, max, flag, len;
{
	char *q;
	int k;

	k = strlen(value);
	if (*n + len + k + 3 > max) {
		complain(t == vars ? "no room for the variable" : "no room for the alias", (char *)0);
		xfail = 1;
		return;
	}
	q = t + *n;
	*q++ = flag;
	bcopy(s, q, len);
	q += len;
	*q++ = '=';
	bcopy(value, q, k + 1);
	*n += len + k + 3;
}

char *getvar(s, n)
char *s;
int n;
{
	char *q;

	q = find(vars, nvars, s, n);
	return q ? q + n + 2 : 0;
}

void setvar(s, n, value, export)
char *s, *value;
int n, export;
{
	char *q;
	int flag, old;

	q = find(vars, nvars, s, n);
	flag = export || q && *q == 'E' ? 'E' : ' ';
	old = nvars;
	put1(vars, &nvars, NVAR, flag, s, n, value);
	if (q && nvars != old)
		drop(vars, &nvars, q);
}

int unsetvar(s)
char *s;
{
	char *q;

	if ((q = find(vars, nvars, s, strlen(s))) == 0)
		return 0;
	drop(vars, &nvars, q);
	return 1;
}

void exportvar(s)
char *s;
{
	char *q;

	if ((q = find(vars, nvars, s, strlen(s))) != 0)
		*q = 'E';
	else
		setvar(s, strlen(s), "", 1);
}

char *getalias(s, n)
char *s;
int n;
{
	char *q;

	q = find(aliases, naliases, s, n);
	return q ? q + n + 2 : 0;
}

/* value 0: no alias any more. */
int setalias(s, n, value)
char *s, *value;
int n;
{
	char *q;
	int old;

	q = find(aliases, naliases, s, n);
	old = naliases;
	if (value)
		put1(aliases, &naliases, NALIAS, ' ', s, n, value);
	if (q && (value == 0 || naliases != old))
		drop(aliases, &naliases, q);
	return q != 0;
}

void envinit(e)
char **e;
{
	char *q;

	for (; e && *e; e++)
		if ((q = strchr(*e, '=')) != 0 && nvars + strlen(*e) + 2 <= NVAR - 512)
			setvar(*e, (int)(q - *e), q + 1, 1);
}

/* The environment of a command, with the n words "x=y" that stood before it. */
char **mkenv(more, n)
char **more;
int n;
{
	static char *env[80];
	char *q, *e;
	int k, i, len;

	k = 0;
	for (q = vars, e = vars + nvars; q < e; q += strlen(q) + 1) {
		if (*q != 'E' || k >= 70)
			continue;
		for (i = 0; i < n; i++) {
			len = namelen(more[i]) + 1;
			if (strncmp(more[i], q + 1, len) == 0)
				break;
		}
		if (i == n)
			env[k++] = q + 1;
	}
	for (i = 0; i < n && k < 79; i++)
		env[k++] = more[i];
	env[k] = 0;
	return env;
}
