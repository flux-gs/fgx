/* bootscreen -- a picture on the A2FPGA card while /etc/rc runs.
 *
 * FGX-Provenance: none.  Original FGX code.
 *
 * /etc/rc starts it in the background on a machine that has /etc/bootscreen, and
 * ends it with a SIGTERM when it has run to its end.  What rc and its programs
 * write goes to the console as it always does, under the picture; any key gives
 * the screen back to those lines.
 *
 * The picture is the window system's desk with FGX's logo in the middle, so that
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

#define LOGO	"/usr/fgx/lib/ws/boot"	/* made by tools/mkwsart.py, which has its form */
#define INKS	128			/* the most colors of its own */
#define DESK	RGB(1, 1, 2)		/* the window system's */
#define DIM	RGB(2, 2, 3)
#define WHITE	231
#define MIDDLE	296			/* of the logo, and of 720 */
#define ROW	26			/* of the 45, for the line under the logo */
#define DOTS	5			/* and under that, what shows it is alive */
#define DW	8
#define DGAP	16
#define DX	((1280 - DOTS * DW - (DOTS - 1) * DGAP) / 2)
#define DY	464

int over;				/* rc is done: SIGTERM */
int key;				/* an interrupt key counts as one */
int shown;				/* the picture has the screen */
int at;					/* the dot that is lit */
int head[4];				/* the logo's: what it is, w, h and how many colors */
int inks[2 * INKS];			/*   and those, an index and a color each */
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
	int fd, y, k;

	memset((char *)card_buf, 0, 512);
	card_palette(1);
	card_mode(CARD_1280);
	card_target(CT_PAGE);
	card_fill(0, 0, 1280, 720, DESK);
	if (head[3] && (fd = open(LOGO, O_RDONLY, 0)) >= 0) {
		lseek(fd, (long)sizeof head + 4 * head[3], 0);
		for (y = 0; y < head[2] && read(fd, (char *)card_buf, head[1]) == head[1]; y++)
			card_stream((long)(MIDDLE - head[2] / 2 + y) * 1280 + (1280 - head[1]) / 2, head[1]);
		close(fd);
	}
	card_textover();
	card_text((160 - strlen(line)) / 2, ROW, WHITE, DESK, CF_CLEAR, line);
	for (k = 0; k < DOTS; k++)
		dot(k, k == at ? WHITE : DIM);
	card_wait();
	card_palette(0);		/* the console's, with the logo's own in it */
	for (k = 0; k < 2 * head[3]; k += 2)
		((int *)card_buf)[inks[k] & 255] = inks[k + 1];
	card_palette(1);
}

void hide()
{
	if (shown)
		card_close();
	shown = 0;
}

/* What there is to know of the logo, and the line under it. */
void things()
{
	int fd, n;

	if ((fd = open(LOGO, O_RDONLY, 0)) >= 0) {
		if (read(fd, (char *)head, sizeof head) != sizeof head || head[0] != ('L' << 8 | 'B') ||
		    head[1] < 1 || head[1] > 1280 || head[2] < 1 || head[2] > 400 ||
		    head[3] < 1 || head[3] > INKS ||
		    read(fd, (char *)inks, 4 * head[3]) != 4 * head[3])
			head[3] = 0;		/* no logo */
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
