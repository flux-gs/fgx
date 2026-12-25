/* SPDX-License-Identifier: BSD-2-Clause
 * SPDX-FileCopyrightText: Copyright (c) 2026 flux and the FGX contributors
 *
 * FGX-Provenance: 2.11BSD csh(1)
 *   begin(), how an interactive shell takes the terminal and gives it back, follows
 *   main() of vendor/2.11BSD/usr/bin/csh/sh.c; the rest is FGX's.
 *   Copyright (c) 1980 Regents of the University of California.
 *   All rights reserved.
 *   UCB notice retained per the BSD license; FGX changes are BSD-2-Clause
 *   (see LICENSE / docs/PROVENANCE.md).
 *
 * fsh.c -- the start, and where lines come from.
 */
#include "fsh.h"

extern char **environ;

int bracket;				/* the terminal marks a paste */
static char raw[NSRC];			/* a command as it came: parse() changes src[] */
static int waspgrp;

void finish(st)
int st;
{
	flush();
	if (interactive) {
		hangup();
		if (mon) {			/* the terminal, to whom it was */
			setpgrp(0, waspgrp);
			ttypgrp(waspgrp);
		}
	}
	_exit(st & 255);
}

/* f for sig, which then interrupts a read. */
void catch(sig, f)
int sig;
void (*f)();
{
	struct sigaction a;

	bzero((char *)&a, sizeof a);
	a.sa_handler = f;
	sigaction(sig, &a, (struct sigaction *)0);
}

static void onint(n)
int n;
{
	intr = 1;
}

static void onhup(n)
int n;
{
	hangup();
	_exit(129);
}

/* A line of the file fd to raw[] at `at', which has room for it: 1, 0 at the end, -1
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
		k = read(fd, raw + n, k);
		if (k < 0 && errno == EINTR)
			continue;
		if (k <= 0) {
			raw[n] = 0;
			return n > at;
		}
		for (i = 0; i < k; i++)
			if (raw[n + i] == '\n') {
				if (i + 1 < k)
					lseek(fd, (long)(i + 1 - k), 1);
				raw[n + i + 1] = 0;
				return 1;
			}
		n += k;
	}
}

/* raw[] to f's place in src[], and into steps. */
static int take(f)
struct frame *f;
{
	int n;

	n = strlen(raw) + 1;
	if (f->ns + n > NSRC) {
		complain("line too long", (char *)0);
		return P_ERR;
	}
	bcopy(raw, src + f->ns, n);
	n = parse(f->ns);
	nsrc = f->ns + strlen(src + f->ns) + 1;
	return n;
}

/* The same from someone who types: with prompts, a history, and jobs that are heard
 * of. */
static int typed(f)
struct frame *f;
{
	static char more[70];
	int at, r;
	char *s;

	at = 0;
	for (;;) {
		if (at == 0) {
			announce();
			if (leaving > 0)
				leaving--;
			prompt((s = getvar("PROMPT", 6)) ? s : "%n@%m:%~%# ");
		} else {
			strcpy(more, openkind);
			strcat(more, "> ");
			prompt(more);
		}
		r = edline();
		if (r == 0 && at == 0) {
			if (stopped() && !leaving) {
				outs("\n");
				complain("you have suspended jobs.", (char *)0);
				leaving = 3;
				continue;
			}
			outs("\n");
			return 0;
		}
		if (r <= 0) {
			at = 0;
			status = r ? 128 + SIGINT : 1;
			continue;
		}
		if (at + len + 2 > NSRC) {
			complain("line too long", (char *)0);
			at = 0;
			continue;
		}
		bcopy(line, raw + at, len);
		strcpy(raw + at + len, "\n");
		r = take(f);
		if (r == P_MORE) {
			at = strlen(raw);
			continue;
		}
		hadd(raw);
		if (r == P_OK)
			return 1;
		at = 0;
		status = 1;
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
	if (f->c)
		return typed(f);
	for (at = 0; ; at = strlen(raw)) {
		k = fileline(f->a, at);
		if (k < 0)
			complain("line too long", (char *)0);
		if (k <= 0) {
			if (at)
				complain("parse error near `\\n'", (char *)0);
			return 0;
		}
		r = take(f);
		if (r == P_ERR) {
			status = 1;
			return 0;
		}
		if (r == P_OK)
			return 1;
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

/* Someone types: job control, after csh's main() (vendor/2.11BSD/usr/bin/csh/sh.c), the
 * history and ~/.fshrc. */
static void begin(f)
struct frame *f;
{
	static char rc[MAXPATHLEN];
	int pgrp;
	char *s;

	interactive = f->c = 1;
	ttyinit();
	catch(SIGINT, onint);
	catch(SIGHUP, onhup);
	catch(SIGCHLD, onchld);
	signal(SIGQUIT, SIG_IGN);
	signal(SIGTERM, SIG_IGN);
	waspgrp = getpgrp(0);
	while (ioctl(ttyfd, TIOCGPGRP, (char *)&pgrp) == 0 && pgrp != -1) {
		if (pgrp == waspgrp) {
			mon = 1;
			break;
		}
		signal(SIGTTIN, SIG_DFL);	/* not in front: until it is */
		kill(0, SIGTTIN);
	}
	signal(SIGTSTP, SIG_IGN);
	signal(SIGTTIN, SIG_IGN);
	signal(SIGTTOU, SIG_IGN);
	if (mon) {
		ttypgrp(shpid);
		setpgrp(0, shpid);
	} else
		complain("no job control in this shell.", (char *)0);
	s = getvar("TERM", 4);
	bracket = s && strncmp(s, "xterm", 5) == 0;
	hload();
	if ((s = getvar("HOME", 4)) == 0 || strlen(s) + 8 > sizeof rc)
		return;
	strcpy(rc, s);
	strcat(rc, "/.fshrc");
	if (access(rc, 0) == 0) {
		static char *a[] = { ".", rc, 0 };

		b_source(a);
	}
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
		if (isatty(0))
			begin(f);
	}
	if (setjmp(top) == 2)			/* $( )'s child */
		whole();
	finish(run());
	return 0;
}
