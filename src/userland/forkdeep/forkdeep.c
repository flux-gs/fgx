/* SPDX-License-Identifier: BSD-2-Clause
 * SPDX-FileCopyrightText: Copyright (c) 2026 flux and the FGX contributors
 * FGX-Origin: original
 */
/* forkdeep [-s] depth -- a shell's nested command substitution, reduced.
 *
 * Each level makes a pipe and forks; the child goes one level deeper with
 * the pipe as its standard output and exits, without an exec; the parent
 * copies the pipe to its own output until end of file and then collects the
 * child.  The innermost level writes one line.  So `forkdeep 3' keeps four
 * processes of one image alive at once, each waiting on the next.
 *
 * Without -s the child is collected with wait(2).  With -s it is collected
 * as a job-control shell does: SIGCHLD is caught, the handler reaps with
 * wait3(WNOHANG), and the parent sleeps in sigpause(2) until the handler has
 * seen its child.
 */
#include <stdio.h>
#include <signal.h>
#include <sys/wait.h>
#include <sys/time.h>
#include <sys/resource.h>
#include <unistd.h>
#include <stdlib.h>

int usesig;
int reaped;                     /* the pid the handler last collected */
int nsig;

void
onchld(sig)
int sig;
{
	int st, pid;

	nsig++;
	while ((pid = wait3(&st, WNOHANG, (struct rusage *)0)) > 0)
		reaped = pid;
}

int
level(d)
int d;
{
	int p[2], pid, n, st;
	char buf[64];
	long omask;

	if (d == 0) {
		write(1, "leaf\n", 5);
		return (0);
	}
	if (pipe(p) < 0) {
		write(2, "pipe failed\n", 12);
		return (1);
	}
	reaped = 0;
	if (usesig)
		omask = sigblock(sigmask(SIGCHLD));
	pid = fork();
	if (pid < 0) {
		write(2, "fork failed\n", 12);
		return (1);
	}
	if (pid == 0) {
		if (usesig)
			sigsetmask(omask);
		close(p[0]);
		dup2(p[1], 1);
		close(p[1]);
		_exit(level(d - 1));
	}
	close(p[1]);
	if (usesig)
		sigsetmask(omask);
	while ((n = read(p[0], buf, sizeof buf)) != 0) {
		if (n < 0)
			continue;       /* EINTR: the handler ran */
		write(1, buf, n);
	}
	close(p[0]);
	if (usesig) {
		omask = sigblock(sigmask(SIGCHLD));
		while (reaped != pid)
			sigpause(omask);
		sigsetmask(omask);
	} else {
		while (wait(&st) != pid)
			;
	}
	return (0);
}

int
main(argc, argv)
int argc;
char **argv;
{
	int d, r;

	if (argc > 1 && argv[1][0] == '-' && argv[1][1] == 's') {
		usesig = 1;
		argc--;
		argv++;
		signal(SIGCHLD, onchld);
	}
	d = argc > 1 ? atoi(argv[1]) : 3;
	r = level(d);
	printf("FORKDEEP %s depth=%d %s\n", usesig ? "sig" : "wait", d,
	    r ? "FAILED" : "DONE");
	return (r);
}
