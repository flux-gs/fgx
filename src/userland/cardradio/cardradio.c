/* cardradio -- cardradio(1): who is heard of Bluetooth LE by the A2FPGA card's
 * microcontroller, which has a radio.
 *
 * FGX-Provenance: none.  Original FGX code.
 *
 * The card listens and keeps the list (a2fpga/mcu/PROTOCOL.md, "The radio"); this
 * starts it, asks for the list once a second and shows it at the end.
 */
#include <sys/types.h>
#include <sys/ioctl.h>
#include <crypto/cryptodev.h>
#include <stdio.h>
#include <stdlib.h>
#include <signal.h>
#include <string.h>
#include <fcntl.h>
#include <unistd.h>

#define HEAD	16			/* the answer's, and each one's */
#define EACH	36
#define MOST	48
#define NAME	20

static unsigned char req[1], ans[2048], all[MOST * EACH];
static struct card_op op;
static int mcu, stop, verbose;

/* The numbers that the Bluetooth SIG gave the makers: a few of them. */
static struct maker {
	unsigned num;
	char *name;
} makers[] = {
	{ 0x0006, "Microsoft" }, { 0x004C, "Apple" }, { 0x0059, "Nordic" },
	{ 0x0075, "Samsung" }, { 0x0087, "Garmin" }, { 0x009E, "Bose" },
	{ 0x00E0, "Google" }, { 0x012D, "Sony" }, { 0x0171, "Amazon" },
	{ 0x02E5, "Espressif" }, { 0, NULL }
};

static int
ask(what, arg)
int what, arg;
{
	req[0] = arg;
	op.co_op = what;
	op.co_len = what == CO_ABOUT ? 0 : 1;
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

/* dBm, in a byte with a sign. */
static int
dbm(c)
int c;
{
	return (c > 127 ? c - 256 : c);
}

/* The strongest first. */
static int
nearer(a, b)
void *a, *b;
{
	return (dbm(((unsigned char *)b)[8]) - dbm(((unsigned char *)a)[8]));
}

/* All that have been heard, to all[]: how many, or -1. */
static int
heard()
{
	int n = 0, k;

	do {
		if (ask(CO_HEARD, n) < 0 || op.co_max < HEAD)
			return (-1);
		k = (op.co_max - HEAD) / EACH;
		if (k > MOST - n)
			k = MOST - n;
		memcpy((char *)all + n * EACH, (char *)ans + HEAD, k * EACH);
		n += k;
	} while (k > 0 && n < ans[3]);
	return (n);
}

/* An address says of itself what it is: Core Specification, vol. 6, part B, 1.3. */
static char *
kind(p)
unsigned char *p;
{
	if ((p[6] & 1) == 0)
		return ("public");
	switch (p[5] >> 6) {
	case 3:
		return ("fixed");
	case 1:
		return ("changing");
	}
	return ("random");
}

static void
show(p)
unsigned char *p;
{
	struct maker *m;
	unsigned who = *(unsigned *)&p[12];
	int k;

	for (k = 5; k >= 0; k--)
		printf("%02x%s", p[k], k ? ":" : "  ");
	printf("%-8s ", kind(p));
	if (dbm(p[8]) == -128)
		printf("   ? ");
	else
		printf("%4d ", dbm(p[8]));
	printf("%6u  ", *(unsigned *)&p[10]);
	for (m = makers; m->name && m->num != who; m++)
		;
	if (m->name)
		printf("%-10s", m->name);
	else if (who == 0xFFFF)
		printf("%-10s", "-");
	else
		printf("%04x      ", who);
	/* It is whatever somebody out there sent: nothing that a terminal would obey. */
	for (k = 0; k < NAME && p[16 + k]; k++)
		putchar(p[16 + k] >= ' ' && p[16 + k] < 127 ? p[16 + k] : '.');
	putchar('\n');
}

int
main(argc, argv)
int argc;
char **argv;
{
	int mode = 1, secs = 20, t, n = 0, k, e = 0;

	for (; argc > 1 && argv[1][0] == '-'; argc--, argv++)
		if (strcmp(argv[1], "-a") == 0)
			mode = 2;
		else if (strcmp(argv[1], "-v") == 0)
			verbose = 1;
		else if (strcmp(argv[1], "-t") == 0 && argc > 2) {
			secs = atoi(argv[2]);
			argc--;
			argv++;
		} else
			break;
	if (argc > 1 || secs < 1) {
		fprintf(stderr, "usage: cardradio [-av] [-t seconds]\n");
		return (1);
	}
	if ((mcu = open("/dev/crypto", O_RDWR)) < 0) {
		perror("/dev/crypto");
		return (1);
	}
	if (ask(CO_ABOUT, 0) < 0 || !(ans[2] & 1)) {
		fprintf(stderr, "cardradio: the card's microcontroller has no program for this\n");
		return (1);
	}
	signal(SIGINT, stopped);
	signal(SIGTERM, stopped);
	signal(SIGHUP, stopped);
	if (ask(CO_RADIO, mode) < 0) {
		perror("cardradio: the radio");
		return (1);
	}
	for (t = 0; t < secs && !stop; t++) {
		sleep(1);
		/* It has an answer again some seconds after the radio stopped it. */
		for (k = 0; (n = heard()) < 0 && k < 10; k++)
			sleep(1);
		if (n < 0) {
			perror("\ncardradio: the card's microcontroller");
			return (1);
		}
		if (ans[0] == 4) {
			fprintf(stderr, "\ncardradio: the radio stopped the microcontroller, which has started again: step %x, error %x, at %lx %lx %lx\n",
			    ans[1], ans[2], *(long *)&ans[4], *(long *)&ans[8], *(long *)&ans[12]);
			return (1);
		}
		if (ans[0] == 3) {
			fprintf(stderr, "\ncardradio: the radio did not start: step %x, error %x\n",
			    ans[1], ans[2]);
			e = 1;
			break;
		}
		if (isatty(1)) {
			printf("\r%s, %d of %d s: %ld heard, %ld spoiled, %d senders ",
			    ans[0] == 2 ? "listening" : "starting", t + 1, secs,
			    *(long *)&ans[4], *(long *)&ans[8], n);
			if (verbose)
				printf("(%u calls, swing %u)%c", *(unsigned *)&ans[12],
				    *(unsigned *)&ans[14], '\n');
			fflush(stdout);
		}
	}
	ask(CO_RADIO, 0);
	if (isatty(1))
		putchar('\n');
	if (n > 0) {
		qsort((char *)all, n, EACH, nearer);
		printf("ADDRESS            KIND      dBm  TIMES  MAKER     NAME\n");
		for (k = 0; k < n; k++)
			show(all + k * EACH);
	} else if (e == 0)
		printf("nobody was heard\n");
	return (e);
}
