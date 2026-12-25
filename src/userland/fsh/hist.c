/* SPDX-License-Identifier: BSD-2-Clause
 * SPDX-FileCopyrightText: Copyright (c) 2026 flux and the FGX contributors
 *
 * hist.c -- the history: commands one after the other in hist[], a NUL after each, the
 * oldest first; and the file, where each is added when it is entered.
 */
#include "fsh.h"

#define BIGFILE	32768L			/* then the file is written anew, short */

char hist[NHIST];
static int nhist, base;			/* bytes; how many have been dropped */
static int fresh;			/* the last one is the command that runs */

int hlast()
{
	return hprev(nhist);
}

int hprev(at)
int at;
{
	if (at <= 0)
		return -1;
	for (at--; at > 0 && hist[at - 1]; at--)
		;
	return at;
}

int hnext(at)
int at;
{
	at += strlen(hist + at) + 1;
	return at < nhist ? at : -1;
}

static void keep(s, n)
char *s;
int n;
{
	int k;

	if (n + 1 > NHIST / 2)
		return;
	for (k = 0; nhist - k + n + 1 > NHIST; base++)
		k += strlen(hist + k) + 1;
	if (k) {
		bcopy(hist + k, hist, nhist - k);
		nhist -= k;
	}
	bcopy(s, hist + nhist, n);
	nhist += n;
	hist[nhist++] = 0;
}

static int file(mode)
int mode;
{
	static char name[MAXPATHLEN];
	char *s;
	int fd;

	if ((s = getvar("HISTFILE", 8)) == 0) {
		if ((s = getvar("HOME", 4)) == 0 || strlen(s) + 14 > sizeof name)
			return -1;
		strcpy(name, s);
		strcat(name, "/.fsh_history");
		s = name;
	}
	fd = open(s, mode, 0600);
	if (fd >= 0)
		fcntl(fd, F_SETFD, FD_CLOEXEC);
	return fd;
}

/* One command to the file; a newline in it has a backslash before it. */
static void put1(s)
char *s;
{
	for (; *s; s++) {
		if (*s == '\n')
			outc('\\');
		outc(*s);
	}
	outc('\n');
}

/* outc() writes to 1: fd stands in for it a moment. */
static void tofile(fd, at)
int fd, at;
{
	int was;

	flush();
	was = fcntl(1, F_DUPFD, 10);
	dup2(fd, 1);
	close(fd);
	for (; at >= 0; at = hnext(at))
		put1(hist + at);
	flush();
	dup2(was, 1);
	close(was);
}

/* The end of the file into hist[]. */
void hload()
{
	long size;
	int fd, n, i, from;

	if ((fd = file(O_RDONLY)) < 0)
		return;
	size = lseek(fd, 0L, 2);
	if (size > NHIST - 1)
		lseek(fd, size - (NHIST - 1), 0);
	else
		lseek(fd, 0L, 0);
	n = read(fd, hist, NHIST - 1);
	close(fd);
	if (n <= 0)
		return;
	from = 0;
	if (size > NHIST - 1) {			/* not from the middle of one */
		while (from < n && hist[from] != '\n')
			from++;
		from++;
	}
	for (i = from; i < n; i++) {
		if (hist[i] == '\\' && i + 1 < n && hist[i + 1] == '\n')
			i++;
		else if (hist[i] == '\n')
			hist[i] = 0;
		hist[nhist++] = hist[i];
	}
	if (nhist && hist[nhist - 1])
		hist[nhist++] = 0;
	if (size > BIGFILE && (fd = file(O_WRONLY | O_TRUNC)) >= 0)
		tofile(fd, nhist ? 0 : -1);
}

void hadd(s)
char *s;
{
	int n, at, fd;

	fresh = 0;
	n = strlen(s);
	while (n > 0 && s[n - 1] == '\n')
		n--;
	if (n == 0 || *s == ' ')
		return;
	at = hlast();
	if (at >= 0 && strlen(hist + at) == n && strncmp(hist + at, s, n) == 0)
		return;
	keep(s, n);
	fresh = 1;
	if ((fd = file(O_WRONLY | O_CREAT | O_APPEND)) >= 0)
		tofile(fd, hlast());
}

int b_history(a)
char **a;
{
	int at, n, all, i;

	for (all = 0, at = nhist ? 0 : -1; at >= 0; at = hnext(at))
		all++;
	all -= fresh;
	n = a[1] ? atoi(a[1]) : all;
	if (n < 0)
		n = -n;
	for (i = 1, at = 0; i <= all; at = hnext(at), i++) {
		if (i <= all - n)
			continue;
		if (base + i < 1000)
			outc(' ');
		if (base + i < 100)
			outc(' ');
		if (base + i < 10)
			outc(' ');
		outc(' ');
		outn((long)base + i);
		outs("  ");
		outs(hist + at);
		outc('\n');
	}
	return 0;
}
