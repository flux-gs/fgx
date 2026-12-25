/* SPDX-License-Identifier: BSD-2-Clause
 * SPDX-FileCopyrightText: Copyright (c) 2026 flux and the FGX contributors
 *
 * fsh.c -- the start, and where lines come from.
 */
#include "fsh.h"

extern char **environ;

void finish(st)
int st;
{
	flush();
	if (interactive)
		hangup();
	_exit(st & 255);
}

static void onint(n)
int n;
{
	intr = 1;
#ifndef HOST
	signal(SIGINT, onint);
#endif
}

static void onhup(n)
int n;
{
	hangup();
	_exit(129);
}

/* A line of the file fd to src[] at `at', which has room for it: 1, 0 at the end, -1
 * too long.  What was read past it goes back to a file; from a pipe it comes
 * character by character. */
static int fileline(fd, at)
int fd, at;
{
	int n, k, i, one;

	one = lseek(fd, 0L, 1) < 0;
	n = at;
	for (;;) {
		if (n >= NSRC - 1)
			return -1;
		k = one ? 1 : NSRC - 1 - n;
		if (k > 128)
			k = 128;
		k = read(fd, src + n, k);
		if (k < 0 && errno == EINTR)
			continue;
		if (k <= 0) {
			src[n] = 0;
			return n > at;
		}
		for (i = 0; i < k; i++)
			if (src[n + i] == '\n') {
				if (i + 1 < k)
					lseek(fd, (long)(i + 1 - k), 1);
				src[n + i + 1] = 0;
				return 1;
			}
		n += k;
	}
}

/* The next command of f's input into steps.  0: there is none. */
int getcmd(f)
struct frame *f;
{
	int k, r, at;

	if (f->type == F_SRC && f->a == -1) {	/* src[] has it already, whole */
		if (f->b)
			return 0;
		f->b = 1;
		if ((r = parse(0)) == P_MORE)
			complain("parse error near `\\n'", (char *)0);
		if (r != P_OK)
			finish(1);
		return 1;
	}
	at = f->ns;
	for (;;) {
		k = fileline(f->a, at);
		if (k < 0)
			complain("line too long", (char *)0);
		if (k <= 0) {
			if (at != f->ns)
				complain("parse error near `\\n'", (char *)0);
			return 0;
		}
		r = parse(f->ns);
		if (r == P_ERR) {
			status = 1;
			return 0;
		}
		nsrc = f->ns + strlen(src + f->ns) + 1;
		if (r == P_OK)
			return 1;
		at = f->ns + strlen(src + f->ns);
	}
}

/* src[] is run and that is all. */
static void whole()
{
	struct frame *f;

	nfr = 0;
	nsteps = ntext = nsrc = an = 0;
	xfail = intr = 0;
	f = push(F_SRC);
	f->a = -1;
	f->b = 0;
	f->np = f->nt = 0;
	f->ns = 0;
	nsrc = strlen(src) + 1;
	steps[0].op = S_END;
	pc = 0;
}

int main(argc, argv)
int argc;
char **argv;
{
	struct frame *f;
	static char d[MAXPATHLEN];

	shpid = getpid();
	envinit(environ);
	if (getvar("PATH", 4) == 0)
		setvar("PATH", 4, "/bin:/usr/bin:/sbin:/usr/sbin:/usr/fgx/bin", 1);
	if (getvar("PWD", 3) == 0 && getwd(d))
		setvar("PWD", 3, d, 1);
	if (argc > 1 && argv[1][0] == '-' && argv[1][1] == 'c') {
		if (argc < 3) {
			complain("string expected after -c", (char *)0);
			return 1;
		}
		if (strlen(argv[2]) >= NSRC) {
			complain("line too long", (char *)0);
			return 1;
		}
		strcpy(src, argv[2]);
		subsh = 1;			/* its last program can take its place */
		whole();
	} else if (argc > 1 && argv[1][0] != '-') {
		argv[0] = "sh";
		execve("/bin/sh", argv, environ);
		complain(errname(errno), "/bin/sh");
		return 127;
	} else {
		f = push(F_SRC);
		f->a = 0;
		f->np = f->nt = f->ns = 0;
		steps[0].op = S_END;
	}
	if (setjmp(top) == 2)			/* $( )'s child */
		whole();
	finish(run());
	return 0;
}
