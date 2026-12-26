/* seltest -- select(2) passes over a descriptor that had nothing the last time and has
 * not said otherwise since.  Each case here is a way for that to be wrong, and the last
 * is what it is for: many quiet descriptors cost no more than one.
 *
 * FGX-Provenance: none.  Original FGX code.
 */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <fcntl.h>
#include <sgtty.h>
#include <signal.h>
#include <unistd.h>
#include <sys/types.h>
#include <sys/time.h>
#include <sys/ioctl.h>
#include <sys/socket.h>
#include <sys/un.h>
#include <sys/wait.h>
#include <fgx.h>

#define MANY	9

int bad;

void check(what, got, want)
char *what;
int got, want;
{
	if (got != want) {
		printf("sel BAD %s: %d for %d\n", what, got, want);
		bad = 1;
	}
}

/* Which of a and b can be read, 1 and 2, waiting for `ms' at most; b < 0 is none. */
int sel(a, b, ms)
int a, b, ms;
{
	fd_set r;
	struct timeval tv;

	FD_ZERO(&r);
	FD_SET(a, &r);
	if (b >= 0)
		FD_SET(b, &r);
	tv.tv_sec = ms / 1000;
	tv.tv_usec = (long)(ms % 1000) * 1000;
	if (select(32, &r, (fd_set *)0, (fd_set *)0, &tv) < 0)
		return -1;
	return (FD_ISSET(a, &r) ? 1 : 0) | (b >= 0 && FD_ISSET(b, &r) ? 2 : 0);
}

/* Two connected sockets: FGX has no socketpair(2). */
int pair(v)
int *v;
{
	static struct sockaddr_un sa;
	static int l = -1;

	if (l < 0) {
		sa.sun_family = AF_UNIX;
		strcpy(sa.sun_path, "/tmp/.seltest");
		unlink(sa.sun_path);
		l = fcntl(socket(AF_UNIX, SOCK_STREAM, 0), F_DUPFD, 29);
		if (bind(l, (struct sockaddr *)&sa, sizeof sa) < 0 || listen(l, 2) < 0)
			perror("seltest: a socket");
		for (v[0] = 3; v[0] < 29; v[0]++)	/* the first one's number */
			close(v[0]);
	}
	v[1] = socket(AF_UNIX, SOCK_STREAM, 0);
	if (connect(v[1], (struct sockaddr *)&sa, sizeof sa) < 0 ||
	    (v[0] = accept(l, (struct sockaddr *)0, (int *)0)) < 0)
		perror("seltest: a pair");
	return v[0];
}

int openpty(m, s)
int *m, *s;
{
	static char name[] = "/dev/ptypX";
	int i;

	for (i = 0; i < 16; i++) {
		name[5] = 'p';
		name[9] = "0123456789abcdef"[i];
		if ((*m = open(name, O_RDWR, 0)) >= 0) {
			name[5] = 't';
			return *s = open(name, O_RDWR, 0);
		}
	}
	return -1;
}

int main(argc, argv)
int argc;
char **argv;
{
	int p[2], q[2], z[MANY][2], m, s, i, k, pid;
	long t, one, all;
	struct sgttyb b;
	struct timeval tv;
	fd_set r, w;
	char c, buf[16];

	if (argc > 1) {				/* a child of case 5: it asks, and is done */
		sel(atoi(argv[1]), -1, 0);
		return 0;
	}
	pair(p);
	pair(q);

	/* 1: quiet twice, news, read, quiet again */
	check("none", sel(p[0], q[0], 0), 0);
	check("none again", sel(p[0], q[0], 0), 0);
	write(q[1], "a", 1);
	check("one", sel(p[0], q[0], 0), 2);
	check("still", sel(p[0], q[0], 0), 2);
	read(q[0], &c, 1);
	check("read", sel(p[0], q[0], 0), 0);

	/* 2: the other end goes away */
	check("before its end", sel(q[0], -1, 0), 0);
	close(q[1]);
	check("the end", sel(q[0], -1, 0), 1);
	close(q[0]);

	/* 3: another file by a quiet one's number */
	pair(q);
	check("new", sel(q[0], -1, 0), 0);
	k = q[0];
	close(q[0]);
	close(q[1]);
	pair(q);
	write(q[1], "b", 1);
	check("same number", q[0], k);
	check("its number again", sel(q[0], -1, 0), 1);

	/* 4: the same by dup2 */
	check("quiet", sel(p[0], -1, 0), 0);
	k = dup(p[0]);
	dup2(q[0], p[0]);
	check("dup2", sel(p[0], -1, 0), 1);
	dup2(k, p[0]);
	close(k);
	read(q[0], &c, 1);

	/* 5: another process asks for the same one in between, and takes the note */
	check("mine", sel(p[0], -1, 0), 0);
	sprintf(buf, "%d", p[0]);
	if ((pid = vfork()) == 0) {
		execl("/testbin/seltest", "seltest", buf, (char *)0);
		_exit(1);
	}
	wait((int *)0);
	write(p[1], "c", 1);
	check("after another", sel(p[0], -1, 0), 1);
	read(p[0], &c, 1);

	/* 6: two numbers for one file */
	k = dup(p[0]);
	check("both quiet", sel(p[0], k, 0), 0);
	check("both again", sel(p[0], k, 0), 0);
	write(p[1], "d", 1);
	check("both", sel(p[0], k, 0), 3);
	read(p[0], &c, 1);
	close(k);

	/* 7: asked to write as well */
	check("to read", sel(p[0], -1, 0), 0);
	FD_ZERO(&r);
	FD_ZERO(&w);
	FD_SET(p[0], &r);
	FD_SET(p[0], &w);
	tv.tv_sec = tv.tv_usec = 0;
	check("and write", select(32, &r, &w, (fd_set *)0, &tv), 1);
	check("which", (FD_ISSET(p[0], &r) != 0) | (FD_ISSET(p[0], &w) != 0) << 1, 2);
	write(p[1], "e", 1);
	check("then read", sel(p[0], -1, 0), 1);
	read(p[0], &c, 1);

	/* 8: a line that is not complete, and then need not be */
	if (openpty(&m, &s) < 0)
		check("a pty", 0, 1);
	else {
		gtty(s, &b);
		b.sg_flags &= ~(RAW | CBREAK | ECHO);
		stty(s, &b);
		write(m, "xy", 2);
		check("half a line", sel(s, -1, 0), 0);
		b.sg_flags |= CBREAK;
		ioctl(s, TIOCSETN, (char *)&b);		/* and what is typed stays */
		check("by the letter", sel(s, -1, 0), 1);
		read(s, buf, sizeof buf);
		check("taken", sel(s, m, 0), 0);
		write(s, "out", 3);
		check("the master", sel(s, m, 0), 2);
		read(m, buf, sizeof buf);
		check("the master read", sel(s, m, 0), 0);
		write(m, "k", 1);
		check("the slave", sel(s, m, 0), 1);
		read(s, buf, sizeof buf);
		check("both ends", sel(s, m, 0), 0);
		close(s);
		check("no slave", sel(m, -1, 0), 1);
		close(m);
	}

	/* 9: asleep, and woken by a quiet one */
	check("before sleep", sel(p[0], q[0], 0), 0);
	if ((pid = fork()) == 0) {
		sleep(1);
		write(q[1], "f", 1);
		_exit(0);
	}
	t = ticks();
	check("woken", sel(p[0], q[0], 5000), 2);
	t = ticks() - t;
	check("in time", t > 30 && t < 150, 1);
	read(q[0], &c, 1);
	wait((int *)0);

	/* 10: the time runs out */
	t = ticks();
	check("no news", sel(p[0], q[0], 500), 0);
	t = ticks() - t;
	check("half a second", t > 20 && t < 60, 1);

	/* What it is for. */
	for (i = 0; i < MANY; i++)
		pair(z[i]);
	FD_ZERO(&w);
	for (i = 0; i < MANY; i++)
		FD_SET(z[i][0], &w);
	tv.tv_sec = tv.tv_usec = 0;
	t = ticks();
	for (k = 0; k < 100; k++)
		sel(p[0], -1, 0);
	one = ticks() - t;
	t = ticks();
	for (k = 0; k < 100; k++) {
		r = w;
		select(32, &r, (fd_set *)0, (fd_set *)0, &tv);
	}
	all = ticks() - t;
	printf("sel 100 times: 1 descriptor %ld ticks, %d descriptors %ld\n", one, MANY, all);
	check("the cost", all < 2 * one + 10, 1);
	printf("seltest %s\n", bad ? "FAILED" : "passed");
	return bad;
}
