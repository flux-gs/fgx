/* schedtest -- what 2.11BSD's scheduler promises (sys/kern_synch.c, kern_clock.c):
 * who has waited runs before who computes, equals share, nice goes by degrees, and
 * no one at nice 0 is left out.
 *
 * FGX-Provenance: none.  Original FGX code.
 */
#include <stdio.h>
#include <stdlib.h>
#include <fcntl.h>
#include <signal.h>
#include <unistd.h>
#include <sys/types.h>
#include <sys/time.h>
#include <sys/resource.h>
#include <sys/wait.h>
#include <fgx.h>

#define SECS	5

int bad;

void check(what, ok, a, b)
char *what;
int ok;
long a, b;
{
	printf("sched %-7s %6ld %6ld %s\n", what, a, b, ok ? "ok" : "BAD");
	fflush(stdout);
	bad |= !ok;
}

/* This program again, as one of its parts: a fork without an exec shares its
 * parent's memory, and what that costs would be all there is to see. */
int part(a, b, c, d)
char *a, *b, *c, *d;
{
	int pid;

	if ((pid = vfork()) == 0) {
		execl("/testbin/schedtest", "schedtest", a, b, c, d, (char *)0);
		_exit(1);
	}
	return pid;
}

/* One that computes until tick `end', at nice n, and then says how far it got. */
int hog(n, end, fd)
int n, fd;
long end;
{
	static char a[8], b[16], c[8];

	sprintf(a, "%d", n);
	sprintf(b, "%ld", end);
	sprintf(c, "%d", fd);
	return part("hog", a, b, c);
}

/* One that hands back every byte, and it is sent `n' of them, or as many as there are
 * until tick `end'. */
long pair(n, end)
int n;
long end;
{
	int a[2], b[2], was0 = dup(0), was1 = dup(1);
	long t, k;
	char c = 'x';

	pipe(a);
	pipe(b);
	fcntl(a[1], F_SETFD, 1);
	fcntl(b[0], F_SETFD, 1);
	dup2(a[0], 0);
	dup2(b[1], 1);
	part("echo", (char *)0, (char *)0, (char *)0);
	dup2(was0, 0);
	dup2(was1, 1);
	close(was0);
	close(was1);
	close(a[0]);
	close(b[1]);
	write(a[1], &c, 1);		/* it is there */
	read(b[0], &c, 1);
	t = ticks();
	for (k = 0; k < n || ticks() < end; k++) {
		write(a[1], &c, 1);
		read(b[0], &c, 1);
	}
	t = ticks() - t;
	close(a[1]);
	close(b[0]);
	return n ? t : k;
}

int main(argc, argv)
int argc;
char **argv;
{
	int p[2], pid, i;
	long t, x, y;
	char c;

	if (argc > 1 && argv[1][0] == 'e') {
		while (read(0, &c, 1) == 1)
			write(1, &c, 1);
		return 0;
	}
	if (argc > 1) {
		setpriority(PRIO_PROCESS, 0, atoi(argv[2]));
		t = atol(argv[3]);
		for (x = 0; ticks() < t; x++)
			for (i = 0; i < 500; i++)
				;
		write(atoi(argv[4]), (char *)&x, sizeof x);
		return 0;
	}

	pipe(p);
	setpriority(PRIO_PROCESS, 0, 3);
	x = getpriority(PRIO_PROCESS, 0);
	check("value", x == 3, x, 3L);
	setpriority(PRIO_PROCESS, 0, 0);

	x = pair(40, 0L);				/* alone, */
	pid = hog(0, ticks() + 3000, p[1]);
	sleep(2);
	y = pair(40, 0L);				/*   and beside one that computes */
	check("woken", y <= x + 40, x, y);
	kill(pid, SIGKILL);
	while (wait((int *)0) > 0)
		;

	t = ticks() + 60 * SECS;			/* which one is which is not told */
	hog(0, t, p[1]);
	hog(0, t, p[1]);
	read(p[0], (char *)&x, sizeof x);
	read(p[0], (char *)&y, sizeof y);
	check("equals", x < 2 * y && y < 2 * x, x, y);
	while (wait((int *)0) > 0)
		;

	t = ticks() + 60 * SECS;
	hog(0, t, p[1]);
	hog(8, t + 6, p[1]);				/* so that it is the second to tell */
	read(p[0], (char *)&x, sizeof x);
	read(p[0], (char *)&y, sizeof y);
	check("nice", y > x / 50 && y < x / 2, x, y);
	while (wait((int *)0) > 0)
		;

	t = ticks() + 60 * SECS;
	hog(0, t, p[1]);
	y = pair(0, t);					/* two that wake each other all the time */
	read(p[0], (char *)&x, sizeof x);
	check("share", x > 100 && y > 50, x, y);
	while (wait((int *)0) > 0)
		;
	printf("schedtest %s\n", bad ? "FAILED" : "passed");
	return bad;
}
