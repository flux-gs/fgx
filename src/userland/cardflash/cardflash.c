/* SPDX-License-Identifier: BSD-2-Clause
 * SPDX-FileCopyrightText: Copyright (c) 2026 flux and the FGX contributors
 *
 * FGX-Provenance: none.  Original FGX code.  The requests are the card's,
 * a2fpga/mcu/PROTOCOL.md; how everything is stopped before the card goes is
 * 2.11BSD's reboot(8).
 *
 * cardflash -- new programs for the A2FPGA card.  See cardflash(8).
 *
 *     cardflash               what the card runs, and how the last update went
 *     cardflash [-y] file     send a program and have it installed
 *     cardflash [-y] -t       a rehearsal: the FPGA goes down and comes up again
 *     cardflash [-y] -b       the FPGA's program of before the last update
 *
 * WHILE THE FPGA IS WRITTEN THERE IS NO CARD: what is read at its addresses is
 * noise, and the console and crypto(4) are on it.  So everything else is stopped
 * first, the console is kept off it, and when it is back the machine restarts, which
 * sets it up as at any boot.  The microcontroller does the work by itself.
 * Nothing that goes wrong here stops it, and no answer is not a failure.
 */
#include <sys/types.h>
#include <sys/ioctl.h>
#include <sys/reboot.h>
#include <crypto/cryptodev.h>
#include <errno.h>
#include <fcntl.h>
#include <signal.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>
#include <fgx.h>
#include "../card/card.h"

#define PIECE	1024			/* of a PUT */
#define CHUNK	(15 * PIECE)		/* read at a time; hashed, so 128s */
#define AREA	917504L			/* the card's room for a program */
#define OWNMAX	524288L			/*   and for its microcontroller's */
#define LEAST	57344L

/* kinds of order */
#define TRY	0
#define FPGA	1
#define OURS	2
#define UNDO	3

/* the card's areas */
#define STAGE	0
#define KEPT	1

/* states */
#define NONE	0
#define DONE	4
#define FAILED	5
#define BACKING	6
#define BACK	7

static char *kinds[] = {
	"a rehearsal", "a new program for the FPGA",
	"a new program for the microcontroller", "the FPGA's earlier program"
};
static char *reasons[] = {
	"as asked",
	"the file is not a program for it, or was damaged",
	"the FPGA does not answer its microcontroller",
	"the FPGA's program could not be kept first",
	"there is no earlier program to go back to",
	"it did not read back as it was written",
	"the FPGA did not start with it",
	"nothing was heard from the FPGA for five minutes",
	"the power went before it began",
	"the microcontroller's program is not where it should be",
	"the power went meanwhile"
};
#define WHICH	10

static int crypto;			/* /dev/crypto */
static unsigned char buf[CHUNK], arg[PIECE + 4], ans[64];
static char name[64];			/* the microcontroller's program */
static int yes;

static void
fail(what)
char *what;
{
	fprintf(stderr, "cardflash: %s\n", what);
	exit(1);
}

/* A request to the microcontroller.  Bytes of answer, or -1. */
static int
ask(op, n)
int op, n;
{
	struct card_op c;

	c.co_op = op;
	c.co_len = n;
	c.co_max = sizeof ans;
	c.co_arg = (caddr_t)arg;
	c.co_ans = (caddr_t)ans;
	return ioctl(crypto, CIOCCARD, (char *)&c) < 0 ? -1 : c.co_max;
}

static void
put4(p, v)
unsigned char *p;
long v;
{
	int i;

	for (i = 0; i < 4; i++, v >>= 8)
		p[i] = (int)v & 0xFF;
}

static long
get4(p)
unsigned char *p;
{
	return p[0] | (long)p[1] << 8 | (long)p[2] << 16 | (long)p[3] << 24;
}

/* 907418 -> 907,418 */
static char *
commas(n)
long n;
{
	static char s[12];

	if (n < 1000)
		sprintf(s, "%ld", n);
	else
		sprintf(s, "%ld,%03ld", n / 1000, n % 1000);
	return s;
}

/* How the last order went; ans has it. */
static void
tell()
{
	char *kind = ans[0] <= UNDO ? kinds[ans[0]] : "?";
	char *why = ans[2] < sizeof reasons / sizeof reasons[0] ?
	    reasons[ans[2]] : "?";

	switch (ans[1]) {
	case NONE:
		printf("no update yet\n");
		break;
	case DONE:
		if (ans[2] == WHICH)
			printf("%s: the power went meanwhile, and the FPGA runs\n\
                 either the new one or the old; install it again\n", kind);
		else
			printf("%s: done\n", kind);
		break;
	case FAILED:
		printf("%s: failed, and nothing is changed: %s\n", kind, why);
		break;
	case BACK:
		printf("the FPGA has its earlier program back: %s\n", why);
		break;
	default:
		printf("%s: not finished\n", kind);
	}
}

static void
status()
{
	printf("microcontroller  %s\n", name);
	if (ask(CO_LOOK, 0) == 5)
		printf("FPGA             %s, %s\n", get4(ans) == 0x81BL ?
		    "GW2AR-18" : "unknown", ans[4] ? "running" : "not running");
	if (ask(CO_INFO, 0) == 40) {
		printf("last update      ");
		tell();
	}
}

/* Does the microcontroller's program say that it is one, and one that can do all
 * this again?  After an older one the card would have to come out.  The words may
 * be in two reads, so each begins a little before the last one's end. */
static int
ours(fd)
int fd;
{
	static char mark[] = "BL616 cardmcu ";
	char *v;
	int i, n;
	long at;

	for (at = 0; lseek(fd, at, 0) >= 0 &&
	    (n = read(fd, (char *)buf, CHUNK)) > 20; at += n - 20) {
		for (i = 0; i < n - 20; i++)
			if (buf[i] == 'B' &&
			    memcmp((char *)buf + i, mark, sizeof mark - 1) == 0) {
				v = (char *)buf + i + sizeof mark - 1;
				return v[0] > '0' || v[2] > '3' || v[3] != 0;
			}
		if (n < CHUNK)
			break;
	}
	return 0;
}

/* The SHA-256 of size bytes of one of the card's areas, into ans. */
static void
cardsum(area, size)
int area;
long size;
{
	long at, n;
	int got;

	for (at = 0; at < size; at += n) {
		n = size - at < 32768L ? size - at : 32768L;
		arg[0] = area;
		arg[1] = (at == 0 ? 1 : 0) | (at + n == size ? 2 : 0);
		put4(arg + 2, at);
		put4(arg + 6, n);
		memcpy((char *)arg + 10, (char *)ans, 40);
		got = ask(CO_SUM, at == 0 ? 10 : 50);
		if (got != (at + n == size ? 32 : 40))
			fail("the card stopped answering");
	}
}

/* Send the file, and make sure that the card has it.  Its kind; size and sum in
 * order, as UPGO wants them. */
static int
sendfile(file, order)
char *file;
unsigned char *order;
{
	struct crypt_op h;
	unsigned char sum[32];
	long size, at, n;
	int fd, kind, i, k, got;

	if ((fd = open(file, O_RDONLY, 0)) < 0) {
		perror(file);
		exit(1);
	}
	size = lseek(fd, 0L, 2);
	lseek(fd, 0L, 0);
	if ((got = read(fd, (char *)buf, 64)) != 64)
		fail("that is not a program for the card");
	for (i = 0; i < 54 && buf[i] == 0xFF; i++)
		;
	if (memcmp((char *)buf, "BFNP", 4) == 0)
		kind = OURS;
	else if (buf[i] == 0xA5 && buf[i + 1] == 0xC3) {
		kind = FPGA;
		if (buf[i + 6] || buf[i + 7] || buf[i + 8] != 8 || buf[i + 9] != 0x1B)
			fail("that is a program for another FPGA");
	} else if (memcmp((char *)buf, "//", 2) == 0)
		fail("that is a .fs file; a2fpga/tools/fs2bin.py makes a .bin of it");
	else
		fail("that is not a program for the card");
	if (size < LEAST || size > (kind == OURS ? OWNMAX : AREA))
		fail("it has not the size of one");
	if (kind == OURS && !ours(fd))
		fail("that is not this card's microcontroller program, 0.4 or later");
	printf("%s for the %s, %s bytes\n", file, kind == OURS ?
	    "microcontroller" : "FPGA", commas(size));

	bzero((char *)&h, sizeof h);
	h.macalg = CRYPTO_SHA2_256;
	h.src = (caddr_t)buf;
	h.mac = (caddr_t)order + 5;
	lseek(fd, 0L, 0);
	for (at = 0; at < size; at += got) {
		n = size - at < CHUNK ? size - at : CHUNK;
		if ((got = read(fd, (char *)buf, (int)n)) != n)
			fail("the file cannot be read");
		h.flags = (at == 0 ? COP_F_FIRST : 0) |
		    (at + got == size ? COP_F_LAST : 0);
		h.len = got;
		if (ioctl(crypto, CIOCCRYPT, (char *)&h) < 0)
			fail("the card stopped answering");
		for (i = 0; i < got; i += k) {
			k = got - i < PIECE ? got - i : PIECE;
			put4(arg, at + i);
			memcpy((char *)arg + 4, (char *)buf + i, k);
			if (ask(CO_PUT, k + 4) < 0)
				fail("the card did not take it");
		}
		printf("\rsending %s", commas(at + got));
		fflush(stdout);
	}
	close(fd);
	printf("\n");

	cardsum(STAGE, size);
	if (memcmp((char *)ans, (char *)order + 5, 32) != 0)
		fail("what the card has is not what was sent");
	printf("the card has it, and it is whole\n");
	if (kind == FPGA && ask(CO_INFO, 0) == 40 && ans[3]) {
		cardsum(KEPT, size);
		if (memcmp((char *)ans, (char *)order + 5, 32) == 0)
			printf("it is the one that the card has kept from before\n");
	}
	order[0] = kind;
	put4(order + 1, size);
	return kind;
}

static void
sure(what)
char *what;
{
	int c;

	printf("%s\nLeave the power on.  Go ahead? ", what);
	fflush(stdout);
	if (yes) {
		printf("y\n");
		return;
	}
	if ((c = getchar()) != 'y' && c != 'Y') {
		printf("nothing is changed\n");
		exit(1);
	}
}

/* A card that has just started keeps its registers shut, but says what it is.
 * The key goes out within 76 microseconds. */
static int
knock()
{
	int i;

	if (card_here() == 0)
		return 0;
	/* Locked signature only. Reject a bad A before reading the mailbox
	 * port, and check the repeat at each address before sending the key. */
	for (i = 0; i < 4; i++) {
		card_rd(i);
		if (card_rd(i) != "A2FG"[i])
			return -1;
	}
	__asm("PHP", "SEI", "SEP #$20",
	    "LDA #$00", "STAL $E0C0BE", "LDA #$A2", "STAL $E0C0BE",
	    "LDA #$5A", "STAL $E0C0BE", "LDA #$C3", "STAL $E0C0BE",
	    "PLP", "MX %00");
	return card_here();
}

/* The order.  No answer may mean that it has begun, for then nobody answers; but
 * if somebody does, and has no order to begin or at work, it was lost on the way.
 * 0 if the card has not taken it. */
static int
go(order)
unsigned char *order;
{
	int try;

	for (try = 0; try < 3; try++) {
		memcpy((char *)arg, (char *)order, 37);
		if (ask(CO_GO, 37) >= 0)
			return 1;
		if (errno == EINVAL)
			return 0;
		if (ask(CO_INFO, 0) != 40 || (ans[1] != NONE && ans[1] < DONE))
			return 1;
	}
	return 0;
}

/* Is it at an end?  ans has the state.  A card on trial with its new program is
 * told that it works: its answer has come through the FPGA. */
static int
over()
{
	if (ask(CO_INFO, 0) != 40)
		return 0;
	if (ans[1] == CO_TRIAL) {
		memcpy((char *)arg, (char *)ans, 8);
		ask(CO_GOOD, 8);
		if (ask(CO_INFO, 0) != 40)
			return 0;
	}
	return ans[1] >= DONE && ans[1] != BACKING;
}

int
main(argc, argv)
int argc;
char **argv;
{
	unsigned char order[37];
	char *file = 0;
	int kind = -1, i;
	long t;

	bzero((char *)order, sizeof order);
	for (i = 1; i < argc; i++)
		if (strcmp(argv[i], "-y") == 0)
			yes = 1;
		else if (strcmp(argv[i], "-t") == 0 && kind < 0 && !file)
			kind = TRY;
		else if (strcmp(argv[i], "-b") == 0 && kind < 0 && !file)
			kind = UNDO;
		else if (argv[i][0] != '-' && kind < 0 && !file)
			file = argv[i];
		else {
			fprintf(stderr,
			    "usage: cardflash\n       cardflash [-y] file | -t | -b\n");
			exit(1);
		}
	if (geteuid() != 0)
		fail("only for the super-user");
	if ((crypto = open("/dev/crypto", O_RDWR, 0)) < 0)
		fail("no A2FPGA card with a microcontroller here");
	if ((i = ask(CO_ABOUT, 0)) < 4)
		fail("the card's microcontroller does not answer");
	if (i > (int)sizeof ans - 1)
		i = sizeof ans - 1;
	ans[i] = 0;
	strcpy(name, (char *)ans + 3);
	if (!(ans[1] & 0x20)) {
		printf("microcontroller  %s\n", name);
		fail("it cannot write the card; version 0.4 and later can");
	}
	if (kind < 0 && !file) {
		status();
		exit(0);
	}
	if (file)
		kind = sendfile(file, order);
	else
		order[0] = kind;

	if (kind == OURS) {
		sure("The card's microcontroller puts this in the place of its own program.  That\ntakes some seconds, and crypto(4) waits for it.  If the power fails just then,\nthe card has to come out and be written by another computer.");
		signal(SIGINT, SIG_IGN);
		signal(SIGHUP, SIG_IGN);
		signal(SIGTSTP, SIG_IGN);
		if (!go(order))
			fail("the card did not take the order; nothing is changed");
		for (t = 0; t < 60; t++) {
			sleep(1);
			if (!over())
				continue;
			tell();
			if ((i = ask(CO_ABOUT, 0)) > 3) {
				ans[i < (int)sizeof ans ? i : (int)sizeof ans - 1] = 0;
				printf("it runs %s\n", ans + 3);
				if (ans[2] & 2)		/* off since then: cardusb -s */
					ask(CO_USB, 0);
			}
			exit(0);
		}
		fail("it does not answer any more");
	}

	if (kind == UNDO && ask(CO_INFO, 0) == 40 && !ans[3])
		fail(reasons[4]);
	if (kind == UNDO)
		printf("The FPGA gets the program back that it had before the last update.\n");
	sure(kind == TRY ?
	    "The card goes dark for half a minute and comes back as it was, and the machine\nrestarts.  Everything that is running is stopped." :
	    "The card goes dark for a minute or two, and then the machine restarts.\nEverything that is running is stopped.");
	fflush(stdout);
	for (i = 1; i < NSIG; i++)
		signal(i, SIG_IGN);
	signal(SIGCHLD, SIG_DFL);
	signal(SIGALRM, SIG_DFL);		/* sleep(3)'s */
	kill(1, SIGTSTP);			/* as reboot(8): no new logins */
	kill(-1, SIGTERM);
	sleep(3);
	sync();
	screen_ctl(1);				/* the console keeps off the card, */
	screen_ctl(6);				/* and no other one is shown */
	if (!go(order)) {
		screen_ctl(0);
		printf("cardflash: the card did not take the order; nothing is changed, and\nthe machine restarts\n");
		fflush(stdout);
		sleep(10);
		reboot(RB_AUTOBOOT);
	}
	/* Five minutes is how long the card waits to hear from a new program before
	 * it goes back by itself.  If it is not there after all that, the machine
	 * starts without it, on its own screen. */
	for (t = 0; t < 15 * 60; t++) {
		sleep(1);
		if (knock() == 0 && over())
			break;
	}
	sync();
	reboot(RB_AUTOBOOT);
	return 1;
}
