/* mp3play -- mp3play(1): play an MP3, decoded by the A2FPGA card's microcontroller.
 *
 * FGX-Provenance: none.  Original FGX code.  The card's end of it is minimp3
 * (a2fpga/mcu/minimp3, CC0).
 *
 * The file goes to the card a piece at a time and comes back as samples (CIOCCARD of
 * /dev/crypto; a2fpga/mcu/PROTOCOL.md, "MP3"), which ensoniqplay(1) plays from a pipe.
 */
#include <sys/types.h>
#include <sys/ioctl.h>
#include <crypto/cryptodev.h>
#include <stdio.h>
#include <string.h>
#include <fcntl.h>
#include <unistd.h>
#include <fgx.h>

#define PIECE	1800
#define WANT	2036
#define PLAYER	"/usr/fgx/bin/ensoniqplay"

static unsigned char req[4 + PIECE], ans[2048];
static struct card_op op;
static int mcu;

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

/* The card as it is asked for. */
static int
begin(form)
int form;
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
	if (ask(CO_MP3, 1) < 0) {
		perror("mp3play: the card's microcontroller");
		return (-1);
	}
	return (0);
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

	if (argc > 1 && strcmp(argv[1], "-b") == 0) {
		time_ = 1;
		argc--;
		argv++;
	}
	if (argc < 2 || argv[1][0] == '-' && argv[1][1]) {
		fprintf(stderr, "usage: mp3play [-b] file ...\n");
		return (1);
	}
	while (--argc > 0) {
		fd = strcmp(*++argv, "-") ? open(*argv, O_RDONLY) : 0;
		if (fd < 0) {
			perror(*argv);
			e = 1;
			continue;
		}
		if (begin(4) < 0)		/* both channels in one, 8 bits, half */
			return (1);
		if (play(fd, *argv, time_))
			e = 1;
		close(mcu);
		close(fd);
	}
	return (e);
}
