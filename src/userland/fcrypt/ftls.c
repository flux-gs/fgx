/* SPDX-License-Identifier: BSD-2-Clause
 * SPDX-FileCopyrightText: Copyright (c) 2026 flux and the FGX contributors
 * FGX-Provenance: none.  Original FGX code.
 *
 * ftls.c -- see ftls.h.  The session is on the card.  What is here carries bytes between
 * the connection and it, and looks up the roots it asks for: a2fpga/mcu/PROTOCOL.md, "TLS".
 */
#include <sys/types.h>
#include <sys/ioctl.h>
#include <sys/time.h>
#include <crypto/cryptodev.h>
#include <errno.h>
#include <fcntl.h>
#include <stdio.h>
#include <string.h>
#include <time.h>
#include <unistd.h>
#include "fcrypt.h"
#include "ftls.h"

#define MOST		2044		/* of a request, and of an answer */
#define HEAD		8		/* before a turn's bytes; in its answer, AHEAD */
#define AHEAD		12
#define SAY		1024		/* text in a turn */
#define NET		(MOST - HEAD - SAY)
#define PATIENCE	6		/* times 10 seconds without a word */
#define TURNS		6		/* times 2 seconds for a card that is busy */

/* The card's states. */
#define WORKING		0
#define WANTROOT	2
#define OPEN		3
#define ENDED		4
#define FAILED		5
#define BUSY		6
#define GONE		7

#define E_VERIFY	0x2700
#define E_BROKEN	0x7280

static int cfd = -1, net;
static u_char req[MOST], ans[MOST];
static u_int nin;			/* the network's bytes, from req + HEAD on */
static u_char *text;			/* the server's, in ans */
static u_int ntext;
static int state, closed, lost, moved;
static u_int reason, faults;
static char why[160];
static u_char roots[2 + 6 * 256];
static int nroots;

static int
fail(s)
char *s;
{
	strcpy(why, s);
	return -1;
}

static u_int
two(p)
u_char *p;
{
	return p[0] | (u_int)p[1] << 8;
}

/* n bytes of req to the card: how many there are in ans, or -1.  A request that a signal
 * kept from going, or whose answer was lost, goes again, and is done once. */
static int
ask(op, n)
int op;
u_int n;
{
	static struct card_op c;

	do {
		c.co_op = op;
		c.co_len = n;
		c.co_max = MOST;
		c.co_arg = (caddr_t)req;
		c.co_ans = (caddr_t)ans;
		if (ioctl(cfd, CIOCCARD, (char *)&c) == 0)
			return c.co_max;
	} while (errno == EINTR);
	lost = errno == ENXIO || errno == EIO;
	return fail(lost ? "the card does not answer" : "the card refuses it");
}

/* All of it to the server.  When it has closed the connection, what it said before
 * that is still to be read. */
static void
out(p, n)
u_char *p;
u_int n;
{
	int k;

	while (n > 0 && !closed) {
		k = write(net, (char *)p, n);
		if (k > 0) {
			p += k;
			n -= k;
		} else if (errno != EINTR)
			closed = 1;
	}
}

/* Bytes both ways, with n of text for the server: how many of those were taken, or -1. */
static int
turn(p, n)
char *p;
u_int n;
{
	u_int k;
	int len;

	if (n > SAY)
		n = SAY;
	req[4]++;
	req[5] = closed && nin == 0;
	req[6] = nin;
	req[7] = nin >> 8;
	memcpy((char *)req + HEAD + nin, p, n);
	if ((len = ask(CO_TLSTURN, HEAD + nin + n)) < 0)
		return -1;
	if (len < AHEAD)
		return fail("the card's answer is no answer");
	state = ans[1];
	reason = two(ans + 2);
	faults = two(ans + 4);
	k = two(ans + 6);
	n = two(ans + 8);
	moved = k > 0 || n > 0;
	if (k > nin)
		k = nin;
	nin -= k;
	memmove((char *)req + HEAD, (char *)req + HEAD + k, nin);
	k = two(ans + 10);
	if (k > len - AHEAD)
		return fail("the card's answer is no answer");
	out(ans + AHEAD, k);
	text = ans + AHEAD + k;
	ntext = len - AHEAD - k;
	if (k > 0 || ntext > 0)
		moved = 1;
	if (state == GONE) {
		lost = 1;
		return fail("the card has lost the session");
	}
	return n;
}

/* Something from the server, or a tenth of a minute without: 0, or -1. */
static int
listen_()
{
	static int silent;
	struct timeval tv;
	fd_set set;
	int k;

	if (closed || nin == NET)
		return 0;
	FD_ZERO(&set);
	FD_SET(net, &set);
	tv.tv_sec = 10;
	tv.tv_usec = 0;
	if (state == WORKING) {		/* a handshake: the card is busy for a second */
		tv.tv_sec = 0;
		tv.tv_usec = 50000L;
	}
	k = select(net + 1, &set, (fd_set *)0, (fd_set *)0, &tv);
	if (k < 0)
		return errno == EINTR ? 0 : fail("the connection is no good");
	if (k == 0) {
		if (state != WORKING && ++silent >= PATIENCE) {
			silent = 0;
			return fail("the server says nothing");
		}
		return 0;
	}
	silent = 0;
	k = read(net, (char *)req + HEAD + nin, NET - nin);
	if (k > 0)
		nin += k;
	else if (k == 0 || errno != EINTR)
		closed = 1;
	return 0;
}

/* mkroots.py's sum of a name. */
static u_int
key(p, n)
u_char *p;
u_int n;
{
	u_int k = 0;

	while (n-- > 0)
		k = k * 31 + *p++;
	return k & 0xFFFF;
}

/* The roots with the name the card has asked for: those from one that fits on, whose number
 * in the file is given back; nroots if there is none.  It is at its certificate then, and
 * *len is how long that is. */
static int
find(fd, i, name, n, len)
int fd, i;
u_char *name;
u_int n, *len;
{
	u_char *e, head[4], b[64];
	u_int k, sum, left;

	sum = key(name, n);
	for (; i < nroots; i++) {
		e = roots + 2 + 6 * i;
		if (two(e) != sum || lseek(fd, two(e + 2) | (long)two(e + 4) << 16, 0) < 0 ||
		    read(fd, (char *)head, 4) != 4 || two(head) != n)
			continue;
		for (left = n; left > 0; left -= k) {
			k = left < sizeof b ? left : sizeof b;
			if (read(fd, (char *)b, k) != k ||
			    memcmp((char *)b, (char *)name + (n - left), k) != 0)
				break;
		}
		if (left == 0 && (*len = two(head + 2)) <= MOST - 6)
			return i;
	}
	return nroots;
}

/* What the network has said meanwhile is in req, and has to wait elsewhere: but the card
 * asks for a root in the middle of what it has been given, and takes that first. */
static int
send_roots()
{
	static u_char name[512], held[NET];
	u_int n, len, next, nheld;
	int fd, i, k;

	n = ntext;
	ntext = 0;
	if (n > sizeof name)
		n = 0;
	memcpy((char *)name, (char *)text, n);
	nheld = nin;
	memcpy((char *)held, (char *)req + HEAD, nheld);
	nroots = 0;
	if ((fd = open(TLS_ROOTS, O_RDONLY, 0)) >= 0) {
		k = read(fd, (char *)roots, sizeof roots);
		if (k >= 2 && two(roots) <= 256 && k >= 2 + 6 * (int)two(roots))
			nroots = two(roots);
	}
	i = n > 0 ? find(fd, 0, name, n, &len) : nroots;
	do {
		k = 0;
		if (i < nroots) {
			if (read(fd, (char *)req + 6, len) == len)
				k = len;
			i = find(fd, i + 1, name, n, &next);
			len = next;
		}
		req[4]++;
		req[5] = i >= nroots;
		if (ask(CO_TLSROOT, 6 + k) < 0) {
			k = -1;
			break;
		}
		k = 0;
	} while (i < nroots);
	if (fd >= 0)
		close(fd);
	memcpy((char *)req + HEAD, (char *)held, nheld);
	nin = nheld;
	return k;
}

/* Why the state is FAILED. */
static int
failed()
{
	time_t t;

	if (reason == E_BROKEN)
		return fail("the connection broke off");
	if (reason != E_VERIFY) {
		sprintf(why, "TLS error $%04x", reason);
		return -1;
	}
	if (faults & 4)
		return fail("the certificate is for another name");
	if (faults & 8)
		return fail(nroots ? "the certificate is signed by nobody in /etc/ssl/roots" :
		    "there is no /etc/ssl/roots to check the certificate with");
	if (faults & (0x1 | 0x200)) {
		time(&t);
		sprintf(why, "the certificate is %s, if it is %.24s now",
		    faults & 1 ? "too old" : "not good yet", ctime(&t));
		return -1;
	}
	sprintf(why, "the certificate is no good ($%04x)", faults);
	return -1;
}

int
tls_open(fd, name, flags)
int fd, flags;
char *name;
{
	time_t t;
	int n, waits = 0;

	tls_close();
	net = fd;
	lost = closed = nin = ntext = 0;
	n = strlen(name);
	if (n == 0 || n > 255)
		return fail("no such name");
	if (cfd < 0) {
		if ((cfd = open("/dev/crypto", O_RDWR, 0)) < 0)
			return fail("https needs the A2FPGA card");
		fcntl(cfd, F_SETFD, 1);
	}
	if (fc_random(req, 4) < 0)
		return fail("no random numbers");
	time(&t);
	req[4] = t;
	req[5] = t >> 8;
	req[6] = t >> 16;
	req[7] = t >> 24;
	req[8] = flags;
	memcpy((char *)req + 9, name, n);
	/* The card takes a game to be over 10 seconds after it was last heard of. */
	do {
		if (waits > 0)
			sleep(2);
		if (ask(CO_TLS, 9 + n) < 0) {
			if (!lost)
				fail("the card's program has no TLS: it has to be 0.27 or later, cardflash(8)");
			lost = 0;
			return -1;
		}
		state = ans[0];
	} while (state == BUSY && waits++ < TURNS);
	if (state == BUSY) {
		state = GONE;
		return fail("the card is busy: another https, or a game");
	}
	req[4] = 0;
	for (;;) {
		if (turn("", 0) < 0)
			return -1;
		if (state == OPEN)
			return 0;
		if (state == FAILED)
			return failed();
		if (state == ENDED)
			return fail("the server wants no session");
		if (state == WANTROOT) {
			if (send_roots() < 0)
				return -1;
		} else if (nin == 0 && !moved && listen_() < 0)
			return -1;
	}
}

int
tls_read(p, n)
char *p;
u_int n;
{
	while (ntext == 0) {
		if (!moved) {			/* or the card may have more */
			if (state == ENDED)
				return 0;
			if (state == FAILED)
				return failed();
			if (nin == 0 && listen_() < 0)
				return -1;
		}
		if (turn("", 0) < 0)
			return -1;
	}
	if (n > ntext)
		n = ntext;
	memcpy(p, (char *)text, n);
	text += n;
	ntext -= n;
	return n;
}

int
tls_write(p, n)
char *p;
u_int n;
{
	u_int left = n;
	int k;

	while (left > 0) {
		if (ntext > 0)
			return fail("the server spoke first");
		if ((k = turn(p, left)) < 0)
			return -1;
		if (state == FAILED)
			return failed();
		if (state == ENDED)
			return fail("the server has ended the session");
		p += k;
		left -= k;
	}
	return n;
}

void
tls_close()
{
	if (cfd >= 0 && state != GONE)
		ask(CO_TLSEND, 4);
	state = GONE;
	ntext = 0;
}

char *
tls_why()
{
	return why;
}

int
tls_lost()
{
	return lost;
}
