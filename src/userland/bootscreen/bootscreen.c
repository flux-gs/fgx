/* bootscreen -- a picture on the A2FPGA card while /etc/rc runs.
 *
 * FGX-Provenance: none.  Original FGX code.
 *
 * /etc/rc starts it in the background on a machine that has /etc/bootscreen, and
 * ends it with a SIGTERM when it has run to its end.  What rc and its programs
 * write goes to the console as it always does, under the picture; any key gives
 * the screen back to those lines.
 *
 * The picture is the window system's desk with its mark in the middle, so that
 * fdm(8)'s panel, if that is what comes next, comes up on the same field.
 *
 * It does not end by itself while rc is there, card or no card, key or no key:
 * rc ends it by its process id, and a number that has been given up is soon
 * another program's.
 */
#include <sys/types.h>
#include <sys/ioctl.h>
#include <sys/time.h>
#include <signal.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <fcntl.h>
#include <unistd.h>
#include <fgx.h>
#include "../card/card.h"

#define ART	"/usr/fgx/lib/ws/art"	/* the window system's letters and icons */
#define MARK	(4L + 190 + 6L * 20480)	/* its first icon */
#define ICON	48
#define BIG	4			/* each of its dots, this many */
#define DESK	RGB(1, 1, 2)		/* the window system's */
#define DIM	RGB(2, 2, 3)
#define WHITE	231
#define MX	((1280 - ICON * BIG) / 2)
#define MY	204
#define ROW	26			/* of the 45, for the line under the mark */
#define DOTS	5			/* and under that, what shows it is alive */
#define DW	8
#define DGAP	16
#define DX	((1280 - DOTS * DW - (DOTS - 1) * DGAP) / 2)
#define DY	464

int over;				/* rc is done: SIGTERM */
int key;				/* an interrupt key counts as one */
int shown;				/* the picture has the screen */
int at;					/* the dot that is lit */
unsigned char mark[ICON * ICON];
char line[64];

void onover(sig)
int sig;
{
	over = 1;
}

void onkey(sig)
int sig;
{
	key = 1;
}

void dot(n, c)
int n, c;
{
	card_fill(DX + n * (DW + DGAP), DY, DW, DW, c);
}

/* All of it, under black until it is whole. */
void picture()
{
	int x, y, k;
	unsigned char *p;

	memset((char *)card_buf, 0, 512);
	card_palette(1);
	card_mode(CARD_1280);
	card_target(CT_PAGE);
	card_fill(0, 0, 1280, 720, DESK);
	for (y = 0; y < ICON; y++) {
		p = card_buf;
		for (x = 0; x < ICON; x++)
			for (k = 0; k < BIG; k++)
				*p++ = mark[y * ICON + x];
		for (k = 0; k < BIG; k++)
			card_stream((long)(MY + y * BIG + k) * 1280 + MX, ICON * BIG);
	}
	card_textover();
	card_text((160 - strlen(line)) / 2, ROW, WHITE, DESK, CF_CLEAR, line);
	for (k = 0; k < DOTS; k++)
		dot(k, k == at ? WHITE : DIM);
	card_wait();
	card_palette(0);
}

/* The keys come one at a time and are not shown.  card_open() saw to that,
 * and it does not last: once another program has had the console open, the
 * line is as it was at boot, where a key waits for RETURN.  rc opens the
 * console for each line that it writes. */
void keys()
{
	struct sgttyb t;

	if (ioctl(0, TIOCGETP, (char *)&t) < 0 || (t.sg_flags & (CBREAK | ECHO)) == CBREAK)
		return;
	t.sg_flags = (t.sg_flags | CBREAK) & ~ECHO;
	ioctl(0, TIOCSETN, (char *)&t);
}

void hide()
{
	if (shown)
		card_close();
	shown = 0;
}

/* The mark, on the desk and not on the dock's gray, and the line under it. */
void things()
{
	int fd, n, i;

	memset((char *)mark, DESK, sizeof mark);
	if ((fd = open(ART, O_RDONLY, 0)) >= 0) {
		lseek(fd, MARK, 0);
		if (read(fd, (char *)mark, sizeof mark) == sizeof mark) {
			n = mark[0];
			for (i = 0; i < sizeof mark; i++)
				if (mark[i] == n)
					mark[i] = DESK;
		} else
			memset((char *)mark, DESK, sizeof mark);
		close(fd);
	}
	strcpy(line, "FGX ");
	if ((fd = open("/etc/version", O_RDONLY, 0)) >= 0) {
		n = read(fd, line + 4, sizeof line - 5);
		line[4 + (n > 0 ? n : 0)] = 0;
		line[strcspn(line, "\n")] = 0;
		close(fd);
	}
}

int main(argc, argv)
int argc;
char **argv;
{
	struct winsize ws;
	struct timeval tv;
	fd_set fds;
	char c[16];
	int once;				/* -k: a key ends it */

	once = argc == 2 && strcmp(argv[1], "-k") == 0;
	if (argc > 1 + once) {
		fprintf(stderr, "usage: bootscreen [-k]\n");
		return 1;
	}
	signal(SIGTERM, onover);
	signal(SIGHUP, onover);
	things();
	/* A machine without the card has nothing to say about that at each boot. */
	if (ioctl(1, TIOCGWINSZ, (char *)&ws) == 0 && ws.ws_col == 160 && card_here() == 0 &&
	    card_open("bootscreen") == 0) {
		signal(SIGTERM, onover);	/* card_open() has its own for these */
		signal(SIGHUP, onover);
		signal(SIGINT, onkey);
		signal(SIGQUIT, onkey);
		shown = 1;
		picture();
	}
	while (!over && (once ? shown : getppid() != 1)) {
		if (!shown) {
			sleep(1);
			continue;
		}
		if (card_lost())		/* another console was shown meanwhile */
			picture();
		dot(at, DIM);
		at = (at + 1) % DOTS;
		dot(at, WHITE);
		keys();
		FD_ZERO(&fds);
		FD_SET(0, &fds);
		tv.tv_sec = 0;
		tv.tv_usec = 250000L;
		if (select(1, &fds, (fd_set *)0, (fd_set *)0, &tv) > 0 && read(0, c, sizeof c) > 0)
			key = 1;
		if (key)
			hide();
	}
	hide();
	return 0;
}
