/* mp3play -- mp3play(1): play an MP3, decoded by the A2FPGA card's microcontroller.
 *
 * FGX-Provenance: none.  Original FGX code.  The card's end of it is minimp3
 * (a2fpga/mcu/minimp3, CC0).
 *
 * The file goes to the card a piece at a time (CIOCCARD of /dev/crypto;
 * a2fpga/mcu/PROTOCOL.md, "MP3").  The card puts the sound into the HDMI picture's
 * by itself; or it comes back as samples, which ensoniqplay(1) plays from a pipe.
 */
#include <sys/types.h>
#include <sys/ioctl.h>
#include <sys/time.h>
#include <crypto/cryptodev.h>
#include <stdio.h>
#include <stdlib.h>
#include <signal.h>
#include <string.h>
#include <errno.h>
#include <fcntl.h>
#include <unistd.h>
#include <fgx.h>

#define PIECE	1800
#define WANT	2036
#define BURST	8			/* pieces */
#define HOLD	2			/* with a piece: not to begin yet */
#define WIDE	40			/* the bar */
#define HDMI	16			/* begin()'s form */
#define PLAYER	"/usr/fgx/bin/ensoniqplay"

static unsigned char req[4 + PIECE], ans[2048];
static struct card_op op;
static int mcu, loud = 60, form = HDMI;
static int stop, tell = -1;		/* whom to tell how full it is, and when it is heard */
static int store;			/* KB that the card holds, if it says so */

static int
ask(what, len)
int what, len;
{
	op.co_op = what;
	op.co_len = len;
	op.co_arg = (caddr_t)req;
	op.co_ans = (caddr_t)ans;
	op.co_max = sizeof ans;
	return (ioctl(mcu, CIOCCARD, &op));
}

/* n bytes, or as many as there are before the end; -1 if it cannot be read. */
static int
take(fd, to, n)
int fd;
unsigned char *to;
int n;
{
	int k, got = 0;

	while (got < n && (k = read(fd, (char *)to + got, n - got)) != 0) {
		if (k < 0)
			return (-1);
		got += k;
	}
	return (got);
}

static void
stopped()
{
	stop = 1;
}

/* The card as it is asked for. */
static int
begin()
{
	if ((mcu = open("/dev/crypto", O_RDWR)) < 0) {
		perror("/dev/crypto");
		return (-1);
	}
	if (ask(CO_ABOUT, 0) < 0 || !(ans[1] & 0x80)) {
		fprintf(stderr, "mp3play: the card's microcontroller has no program for this\n");
		return (-1);
	}
	req[0] = form;
	req[1] = (unsigned)loud * 255 / 100;
	if (ask(CO_MP3, form == HDMI ? 2 : 1) < 0) {
		perror("mp3play: the card's microcontroller");
		return (-1);
	}
	store = op.co_max >= 2 ? *(int *)ans : 0;
	return (0);
}

/*
 * The card is filled before the sound begins, and this says how far that is, of WIDE; WIDE
 * is the end.  A program that runs this gets a byte of 1 for each.  A terminal has a bar,
 * but from the background a line alone, for others write there.
 */
static void
filling(name, n)
char *name;
int n;
{
	static int was = -1, bar;
	int pg;

	if (tell >= 0) {
		for (; was < n; was++)
			if (was >= 0)
				write(tell, "\1", 1);
		return;
	}
	if (was < 0)
		bar = isatty(2) ? ioctl(2, TIOCGPGRP, &pg) == 0 && pg == getpgrp() ? 2 : 1 : 0;
	if (bar == 1 && was < 0)
		fprintf(stderr, "mp3play: %s: filling the card's store first\n", name);
	if (bar == 2) {
		if (n < WIDE)
			fprintf(stderr, "\rfilling the card [%.*s%.*s]", n,
			    "########################################", WIDE - n,
			    "                                        ");
		else
			fprintf(stderr, "\r%*s\r", WIDE + 19, "");
	}
	was = n < WIDE ? n : -1;
}

/* A tag before the music (ID3v2) can hold a picture: past it. */
static int
start(fd)
int fd;
{
	long n;
	int k;

	if ((k = take(fd, &req[4], 10)) < 10 || memcmp((char *)&req[4], "ID3", 3) != 0)
		return (k);
	n = (long)(req[10] & 127) << 21 | (long)(req[11] & 127) << 14 |
	    (unsigned)(req[12] & 127) << 7 | req[13] & 127;
	for (; n > 0; n -= k)
		if ((k = take(fd, &req[4], n > PIECE ? PIECE : (int)n)) <= 0)
			return (k);
	return (0);
}

/*
 * The card has it all, but for what is in the file.  It holds some seconds of it, and
 * they are for when others have the processor: pieces go one after the other until it
 * is full, and then again when there is room for BURST of them.  Beside a show they go
 * one at a time, for a burst is a jerk in the picture.
 *
 * A piece is on its way for 9 ms.  The driver has each go while the next is read
 * (CO_LATER), so an answer is that of the piece before: the room that it tells
 * has not got the last one in it.
 */
static int
hdmi(fd, name)
int fd;
char *name;
{
	static int num;
	struct timeval tv;
	int k, had, last = 0, later = CO_LATER, room = 0, all = 0, full = 0;
	int hold = store ? HOLD : 0, burst = BURST, bar = -1, n;
	long sent = 0, nap = 100000L;

	if (tell >= 0) {			/* a show */
		burst = 1;
		nap = 50000L;
	}
	had = start(fd);
	while (!stop) {
		if (had >= 0 && !last && had < PIECE) {
			if ((k = take(fd, &req[4 + had], PIECE - had)) < 0)
				had = -1;
			else {
				last = k < PIECE - had;
				had += k;
			}
		}
		if (had < 0) {
			perror(name);
			break;
		}
		k = room >= had ? had : 0;
		req[0] = ++num;
		req[1] = last && k == had;
		if (req[1])
			hold = 0;
		req[1] |= hold;
		*(int *)&req[2] = 0;
		/* The last ones, and those without a piece, are to know how it stands. */
		if (ask(CO_MP3MORE | (k && !last ? later : 0), 4 + k) < 0) {
			if (errno == EINTR)
				continue;
			if (k && !last && later && (errno == EINVAL || errno == EPERM)) {
				later = 0;		/* a driver that has none such */
				continue;
			}
			perror("mp3play: the card's microcontroller");
			break;
		}
		if (k)
			had = 0;
		sent += k;
		if (hold && (n = (int)(sent * WIDE / (store * 1024L))) != bar && n < WIDE)
			filling(name, bar = n);
		if (op.co_max >= 8) {
			room = *(int *)&ans[4];
			if (ans[1] == 1 && tell >= 0) {
				write(tell, "", 1);
				close(tell);
				tell = -1;
			}
			if (ans[1] == 2) {
				fprintf(stderr, "mp3play: the card's FPGA has no program for this; try -e\n");
				break;
			}
			if (k && !last && later)
				room -= k;
			else if (room > all)
				all = room;		/* what there is when it is empty */
		} else
			room -= k;
		if (last && had == 0 && *(int *)&ans[6] == 0 && room >= all) {
			if (*(int *)&ans[2] == 0) {
				fprintf(stderr, "mp3play: %s: no MP3 in it\n", name);
				return (1);
			}
			return (0);
		}
		if (k == 0 && !last)
			full = room < (full ? burst * PIECE : PIECE);
		if (full)
			hold = 0;
		if (!hold && bar >= 0) {
			filling(name, WIDE);
			bar = -1;
		}
		if (last || full) {
			tv.tv_sec = 0;
			tv.tv_usec = last ? 30000L : nap;
			select(0, (void *)0, (void *)0, (void *)0, &tv);
			if (!last)
				room = 0;		/* ask */
		}
	}
	begin();				/* silence */
	return (1);
}

static int
play(fd, name, time_)
int fd;
char *name;
int time_;
{
	static int num;
	char cmd[64];
	FILE *out = NULL;
	long t0 = ticks(), t, was, worst = 0, n = 0;
	int k, had, got, hz = 0, last = 0, e = 0, room = PIECE;

	had = start(fd);
	for (;;) {
		k = room < PIECE ? room : PIECE;
		if (had >= 0 && !last && k > had) {
			if ((got = take(fd, &req[4 + had], k - had)) < 0)
				had = -1;
			else {
				last = got < k - had;
				had += got;
			}
		}
		if (had < 0) {
			perror(name);
			e = 1;
			break;
		}
		req[0] = ++num;
		req[1] = last;
		*(int *)&req[2] = WANT;
		was = ticks();
		if (ask(CO_MP3MORE, 4 + had) < 0) {
			perror("mp3play: the card's microcontroller");
			e = 1;
			break;
		}
		if ((t = ticks() - was) > worst)
			worst = t;
		had = 0;
		k = op.co_max - 8;
		room = *(int *)&ans[4];
		if (k == 0) {
			if (last)
				break;
			continue;
		}
		if (hz == 0) {
			hz = *(int *)&ans[2];
			if (!time_) {
				sprintf(cmd, "%s -r %d -", PLAYER, hz);
				if ((out = popen(cmd, "w")) == NULL) {
					perror(PLAYER);
					return (1);
				}
			}
		}
		n += k;
		if (out && fwrite((char *)&ans[8], 1, k, out) != k) {
			e = 1;			/* the player has gone */
			break;
		}
	}
	if (out)
		pclose(out);
	if (e == 0 && n == 0) {
		fprintf(stderr, "mp3play: %s: no MP3 in it\n", name);
		return (1);
	}
	if (time_ && e == 0) {
		t = ticks() - t0;
		printf("%s: %ld seconds of music in %ld.%ld, the longest answer %ld ticks\n",
		    name, n / hz, t / 60, t % 60 / 6, worst);
	}
	return (e);
}

int
main(argc, argv)
int argc;
char **argv;
{
	int fd, e = 0, time_ = 0;

	/* -b and -e: both channels in one, 8 bits, half as many */
	for (; argc > 1 && argv[1][0] == '-' && argv[1][1]; argc--, argv++)
		if (strcmp(argv[1], "-b") == 0) {
			time_ = 1;
			form = 4;
		} else if (strcmp(argv[1], "-e") == 0)
			form = 4;
		else if (strcmp(argv[1], "-s") == 0 && argc > 2) {
			tell = atoi(argv[2]);
			argc--;
			argv++;
		} else if (strcmp(argv[1], "-l") == 0 && argc > 2) {
			loud = atoi(argv[2]);
			if (loud < 0 || loud > 100)
				loud = 100;
			argc--;
			argv++;
		} else
			argc = 0;
	if (argc < 2) {
		fprintf(stderr, "usage: mp3play [-be] [-l loudness] file ...\n");
		return (1);
	}
	if (form == HDMI) {
		signal(SIGINT, stopped);
		signal(SIGTERM, stopped);
		signal(SIGHUP, stopped);
	}
	while (--argc > 0 && !stop) {
		fd = strcmp(*++argv, "-") ? open(*argv, O_RDONLY) : 0;
		if (fd < 0) {
			perror(*argv);
			e = 1;
			continue;
		}
		if (begin() < 0)
			return (1);
		if (form == HDMI ? hdmi(fd, *argv) : play(fd, *argv, time_))
			e = 1;
		close(mcu);
		close(fd);
	}
	return (e);
}
