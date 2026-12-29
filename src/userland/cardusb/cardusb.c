/* cardusb -- cardusb(1): what is plugged into the USB port of the A2FPGA card.
 *
 * FGX-Provenance: none.  Original FGX code.
 *
 * The card's microcontroller is the port's host (a2fpga/mcu/PROTOCOL.md, "The USB
 * port").  This starts it, tells it of /etc/joy.map, and shows what it has to say and, as they change, the
 * reports of keyboards, mice and pads.
 */
#include <sys/types.h>
#include <sys/ioctl.h>
#include <sys/time.h>
#include <crypto/cryptodev.h>
#include <stdio.h>
#include <stdlib.h>
#include <signal.h>
#include <string.h>
#include <fcntl.h>
#include <unistd.h>
#include "../card/joymap.h"

#define INPUTS	8
#define HEAD	12			/* of a report's answer */
#define REPORT	64

#define LARGEST	2048			/* of any answer: a longer one than there is room for is EINVAL */

static unsigned char req[4], ans[LARGEST], last[INPUTS][HEAD + REPORT];
static struct card_op op;
static int mcu, stop;

static int
ask(what, n)
int what, n;
{
	op.co_op = what;
	op.co_len = n;
	op.co_arg = (caddr_t)req;
	op.co_ans = (caddr_t)ans;
	op.co_max = sizeof ans;
	return (ioctl(mcu, CIOCCARD, &op));
}

static void
stopped()
{
	stop = 1;
}

static void
fail(what)
char *what;
{
	fprintf(stderr, "cardusb: ");
	perror(what);
	exit(1);
}

/* What the port has said since the last time. */
static void
said()
{
	static long from;
	int k;

	do {
		*(long *)req = from;
		if (ask(CO_USBSAID, 4) < 0 || op.co_max < 4)
			fail("the card's microcontroller");
		from = *(long *)ans;
		/* Some of it is the devices' own words. */
		for (k = 4; k < op.co_max; k++)
			putchar(ans[k] == '\n' || (ans[k] >= ' ' && ans[k] < 127) ? ans[k] : '.');
	} while (op.co_max > 4);
}

static void
reports()
{
	static char *kinds[] = { "", "keyboard", "mouse", "device", "controller" };
	int i, k;

	for (i = 0; i < INPUTS; i++) {
		req[0] = i;
		if (ask(CO_USBREPORT, 1) < 0 || op.co_max < HEAD)
			fail("the card's microcontroller");
		if (ans[0] == 0 || ans[0] > 4 || ans[6] > REPORT || *(long *)&ans[8] == 0 ||
		    (ans[6] == last[i][6] && memcmp(ans + HEAD, last[i] + HEAD, ans[6]) == 0))
			continue;
		memcpy(last[i], ans, HEAD + ans[6]);
		printf("%s %d:", kinds[ans[0]], i);
		for (k = 0; k < ans[6]; k++)
			printf(" %02x", ans[HEAD + k]);
		putchar('\n');
	}
}

int
main(argc, argv)
int argc;
char **argv;
{
	static struct timeval tick;
	int c, secs = 0, quiet = 0, maps = 0;
	time_t until;
	extern char *optarg;
	extern int optind;

	while ((c = getopt(argc, argv, "mst:")) != EOF)
		if (c == 's')
			quiet = 1;
		else if (c == 'm')
			maps = 1;
		else if (c != 't' || (secs = atoi(optarg)) < 1)
			goto usage;
	if (argc - optind > maps || (maps && (quiet || secs))) {
usage:
		fprintf(stderr, "usage: cardusb [-s] [-t seconds]\n       cardusb -m [file]\n");
		return (1);
	}
	if ((mcu = open("/dev/crypto", O_RDWR)) < 0)
		fail("/dev/crypto");
	if (ask(CO_ABOUT, 0) < 0)
		fail("the card's microcontroller");
	if (!(ans[2] & 2)) {
		fprintf(stderr, "cardusb: the card's microcontroller has no program for this\n");
		return (1);
	}
	signal(SIGINT, stopped);
	signal(SIGTERM, stopped);
	signal(SIGHUP, stopped);
	if (ask(CO_USB, 0) < 0)
		fail("the USB port");
	if (maps)
		return (joymap_file(mcu, optind < argc ? argv[optind] : JOYMAP, 1) < 0);
	if (joymap_file(mcu, JOYMAP, 0) < 0 && quiet)
		return (1);
	if (quiet)
		return (0);
	for (until = time((time_t *)0) + secs; !stop && (secs == 0 || time((time_t *)0) < until);) {
		said();
		reports();
		fflush(stdout);
		tick.tv_usec = 100000L;
		select(0, (fd_set *)0, (fd_set *)0, (fd_set *)0, &tick);
	}
	return (0);
}
