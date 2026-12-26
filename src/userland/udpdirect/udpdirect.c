/* SPDX-License-Identifier: BSD-2-Clause
 * SPDX-FileCopyrightText: Copyright (c) 2026 flux and the FGX contributors
 *
 * FGX-Provenance: none.  Original FGX code.
 */
/* udpdirect HOST PORT -- SO_DIRECT (bsdnet net/if_w5d.c) against
 * tools/mame_test/udpecho.py, which gives back what begins with an E and before
 * every fifth sends a datagram from a port that is not the connection's.  What
 * is asked: who gets the option and who does not; that datagrams of 1 to 600
 * bytes come back whole, through recv(2), select(2) and a recv that waits; that the stack has
 * the socket again when the option is off or the socket closed; and that it is
 * the faster way.  Prints udpdirect: PASS, or a FAIL line per wrong answer. */
#include <sys/types.h>
#include <sys/socket.h>
#include <sys/time.h>
#include <netinet/in.h>
#include <arpa/inet.h>
#include <errno.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>

extern int errno;
long ticks();

static char out[700], in[700];
static struct sockaddr_in peer;
static int fails;

static void
fail(what, v)
	char *what;
	long v;
{
	printf("udpdirect: FAIL %s %ld\n", what, v);
	fails++;
}

/* The option on (or off): 0, or the errno. */
static int
direct(s, on)
	int s, on;
{
	return setsockopt(s, SOL_SOCKET, SO_DIRECT, (char *)&on, sizeof on) < 0 ? errno : 0;
}

static void
want(what, got, is)
	char *what;
	int got, is;
{
	if (got != is)
		fail(what, (long)got);
}

static int
readable(s, sec)
	int s, sec;
{
	fd_set r;
	struct timeval tv;

	FD_ZERO(&r);
	FD_SET(s, &r);
	tv.tv_sec = sec;
	tv.tv_usec = 0;
	return select(s + 1, &r, (fd_set *)0, (fd_set *)0, &tv);
}

/* How to wait for an echo. */
#define	POLL	0
#define	SELECT	1
#define	BLOCK	2

/* n echoes of 1 to 600 bytes.  A datagram may be lost on a real wire: up to one
 * in twenty is let pass, and counted. */
static int
echoes(what, s, n, how)
	char *what;
	int s, n, how;
{
	int i, k, r, len, lost = 0;
	long t;

	for (i = 0; i < n; i++) {
		len = i % 3 == 0 ? 28 : 1 + (unsigned)(i * 37) % 600;
		for (k = 0; k < len; k++)
			out[k] = i + k * 7;
		out[0] = 'E';
		if (send(s, out, len, MSG_DONTWAIT) != len) {
			fail(what, (long)errno);
			return lost;
		}
		r = -1;
		if (how == POLL) {
			t = ticks();
			while ((r = recv(s, in, sizeof in, MSG_DONTWAIT)) < 0 &&
			    errno == EWOULDBLOCK && ticks() - t < 60)
				;
		} else if (how == BLOCK || readable(s, 2) == 1)
			r = recv(s, in, sizeof in, 0);
		if (r < 0) {
			lost++;
			continue;
		}
		if (r != len || bcmp(in, out, len)) {
			fail(what, (long)i);
			while (recv(s, in, sizeof in, MSG_DONTWAIT) > 0)
				;
		}
	}
	if (lost > n / 20)
		fail(what, -(long)lost);
	return lost;
}

/* Ticks for n datagrams of 28 bytes, which the server does not answer. */
static long
sends(s, n)
	int s, n;
{
	long t = ticks();

	bzero(out, 28);
	while (n-- > 0)
		(void) send(s, out, 28, MSG_DONTWAIT);
	return ticks() - t;
}

static int
dial(type, addr)
	int type;
	u_long addr;
{
	int s = socket(AF_INET, type, 0);

	peer.sin_addr.s_addr = addr;
	if (type == SOCK_DGRAM && connect(s, (struct sockaddr *)&peer, sizeof peer) < 0)
		fail("connect", (long)errno);
	return s;
}

main(argc, argv)
	int argc;
	char **argv;
{
	u_long host;
	long slow, fast;
	int s, s2, e, i, lost;

	if (argc != 3) {
		printf("usage: udpdirect host port\n");
		return 1;
	}
	host = inet_addr(argv[1]);
	peer.sin_family = AF_INET;
	peer.sin_port = htons(atoi(argv[2]));

	s = socket(AF_INET, SOCK_DGRAM, 0);
	want("not connected", direct(s, 1), ENOTCONN);
	close(s);
	s = dial(SOCK_STREAM, host);
	want("a stream", direct(s, 1), EOPNOTSUPP);
	close(s);
	s = dial(SOCK_DGRAM, htonl(INADDR_LOOPBACK));
	want("by lo0", direct(s, 1), EOPNOTSUPP);
	close(s);

	s = dial(SOCK_DGRAM, host);
	lost = echoes("the stack's", s, 40, POLL);
	slow = sends(s, 300);
	for (i = 0; i < 20 && (e = direct(s, 1)) == EWOULDBLOCK; i++)
		sleep(1);			/* the address is asked for */
	want("on", e, 0);
	s2 = dial(SOCK_DGRAM, host);
	want("a second", direct(s2, 1), EBUSY);
	fast = sends(s, 300);
	lost += echoes("direct, polled", s, 300, POLL);
	lost += echoes("direct, select", s, 40, SELECT);
	lost += echoes("direct, waiting", s, 20, BLOCK);
	lost += echoes("the second's", s2, 20, POLL);
	want("off", direct(s, 0), 0);
	lost += echoes("the stack's again", s, 40, POLL);
	want("the second now", direct(s2, 1), 0);
	lost += echoes("the second's, direct", s2, 40, POLL);
	close(s2);				/* and with it the option */
	want("on again", direct(s, 1), 0);
	lost += echoes("direct again", s, 40, POLL);
	close(s);
	printf("udpdirect: 300 sends in %ld ticks, direct %ld; %d lost\n", slow, fast, lost);
	if (fast * 3 > slow)
		fail("no faster", fast);
	if (fails == 0)
		printf("udpdirect: PASS\n");
	return fails != 0;
}
