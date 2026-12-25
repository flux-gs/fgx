/* SPDX-License-Identifier: BSD-2-Clause
 * SPDX-FileCopyrightText: Copyright (c) 2026 flux and the FGX contributors
 *
 * out.c -- output, without stdio.
 */
#include "fsh.h"

struct stat sb;
static char obuf[256];
static int no;

static void to(fd)
int fd;
{
	int i, k;

	for (i = 0; i < no; i += k)
		if ((k = write(fd, obuf + i, no - i)) <= 0) {
			if (k < 0 && errno == EINTR) {
				k = 0;
				continue;
			}
			break;
		}
	no = 0;
}

void flush()
{
	to(1);
}

void errflush()
{
	to(2);
}

void outc(c)
int c;
{
	if (no == sizeof obuf)
		to(1);
	obuf[no++] = c;
}

void outs(s)
char *s;
{
	while (*s)
		outc(*s++);
}

void outn(n)
long n;
{
	char b[12];
	int i;
	unsigned long u;

	i = 0;
	u = n;
	if (n < 0) {
		outc('-');
		u = -u;
	}
	do
		b[i++] = '0' + (int)(u % 10);
	while ((u /= 10) != 0);
	while (i > 0)
		outc(b[--i]);
}

/* fsh: a: b */
void complain(a, b)
char *a, *b;
{
	flush();
	outs("fsh: ");
	outs(a);
	if (b) {
		outs(": ");
		outs(b);
	}
	outc('\n');
	errflush();
}

void say(a)
char *a;
{
	complain(a, (char *)0);
}

/* The same, and the line is over. */
void stop1(a)
char *a;
{
	complain(a, (char *)0);
	xfail = 1;
}

/* As zsh, which begins them with a small letter. */
char *errname(e)
int e;
{
	static char b[48];

	strncpy(b, strerror(e), sizeof b - 1);
	if (b[0] >= 'A' && b[0] <= 'Z' && !(b[1] >= 'A' && b[1] <= 'Z'))
		b[0] += 32;
	return b;
}
