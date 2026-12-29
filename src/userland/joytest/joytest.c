/* joytest -- joytest(1): what a game controller does, as it does it, a try of its motors,
 * lights and triggers, and with -m a map for one that FGX has none of.
 *
 * FGX-Provenance: none.  Original FGX code.
 */
#include <sys/types.h>
#include <sys/ioctl.h>
#include <sys/time.h>
#include <sys/joystick.h>
#include <crypto/cryptodev.h>
#include <curses.h>
#include <errno.h>
#include <fcntl.h>
#include <signal.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>
#include "../card/joymap.h"

#define WIDE	21			/* a stick's field */
#define HIGH	9
#define BAR	20

static char *names[16] = {		/* from JP_UP on */
	"up", "down", "left", "right", "cross", "circle", "square", "triangle",
	"L1", "R1", "L2", "R2", "create", "options", "L3", "R3" };
static char *letters[16] = {		/* and on all but a PlayStation's */
	"up", "down", "left", "right", "A", "B", "X", "Y",
	"LB", "RB", "LT", "RT", "view", "menu", "L", "R" };
#define NAMES	(p.jp_flags & (JPF_XBOX | JPF_OTHER) ? letters : names)
#define KIND	(p.jp_flags & JPF_XBOX ? "Xbox" : p.jp_flags & JPF_OTHER ? "other" : "PlayStation")

static struct effect {
	char	*name;
	u_char	what[4];
} effects[] = {
	{ "free",	{ JT_FREE, 0, 0, 0 } },
	{ "resists",	{ JT_RESIST, 3, 6, 0 } },
	{ "snaps",	{ JT_SNAP, 3, 6, 8 } },
	{ "buzzes",	{ JT_BUZZ, 3, 6, 25 } }
};
#define NEFFECT	(sizeof effects / sizeof effects[0])

static u_char colors[][3] = {
	{ 255, 0, 0 }, { 255, 96, 0 }, { 0, 255, 0 }, { 0, 128, 255 }, { 160, 0, 255 },
	{ 255, 255, 255 }, { 0, 0, 0 } };
#define NCOLOR	(sizeof colors / sizeof colors[0])

static struct joypad p;
static int fd, stop, left, right, color, lights;

static void
stopped()
{
	stop = 1;
}

/* The buttons that went down have something done. */
static void
act()
{
	static struct joyfeel f;
	int go = p.jp_pressed;

	memset(&f, 0, sizeof f);
	if (go & (JP_CROSS | JP_CIRCLE)) {
		f.jf_what |= JF_RUMBLE;
		if (go & JP_CROSS)
			f.jf_strong = p.jp_l2 ? p.jp_l2 : 255;
		if (go & JP_CIRCLE)
			f.jf_weak = p.jp_l2 ? p.jp_l2 : 255;
		f.jf_ticks = 30;
	}
	if (go & JP_SQUARE) {
		f.jf_what |= JF_LIGHT;
		memcpy(&f.jf_red, colors[color], 3);
		color = (color + 1) % NCOLOR;
	}
	if (go & JP_TRIANGLE) {
		f.jf_what |= JF_PLAYER;
		f.jf_player = lights = lights + 1 & 31;
	}
	if (go & JP_L1) {
		f.jf_what |= JF_LEFT;
		left = (left + 1) % NEFFECT;
		memcpy(f.jf_left, effects[left].what, 4);
	}
	if (go & JP_R1) {
		f.jf_what |= JF_RIGHT;
		right = (right + 1) % NEFFECT;
		memcpy(f.jf_right, effects[right].what, 4);
	}
	if (go & JP_OPTIONS) {
		f.jf_what = JF_ALLOFF;
		left = right = color = lights = 0;
	}
	if (f.jf_what && ioctl(fd, JOY_FEEL, &f) < 0 && errno != ENXIO)
		stop = errno + 1;
}

/* ---- a line for each change ---- */

static void
lines(unit)
int unit;
{
	static struct joypad was;
	static int any;
	int k, touched;

	touched = p.jp_pressed;
	p.jp_pressed = 0;
	if (any && !touched && memcmp(&p, &was, sizeof p) == 0)
		return;
	any = 1;
	was = p;
	printf("joy%d:", unit);
	if (!(p.jp_flags & JPF_THERE)) {
		printf(" not there\n");
		return;
	}
	printf(" L %d %d R %d %d L2 %d R2 %d", p.jp_lx, p.jp_ly, p.jp_rx, p.jp_ry, p.jp_l2, p.jp_r2);
	if (p.jp_tx >= 0)
		printf(" touch %d %d", p.jp_tx, p.jp_ty);
	if (p.jp_flags & (JPF_XBOX | JPF_OTHER))
		printf(" %s", KIND);
	else
		printf(" battery %d", p.jp_battery);
	for (k = 0; k < 16; k++)
		if (p.jp_buttons >> k & 1)
			printf(" %s", NAMES[k]);
	for (k = 0; k < 16; k++)
		if (touched >> k & 1)
			printf(" +%s", NAMES[k]);
	if (p.jp_flags & JPF_PS)
		printf(" PS");
	if (p.jp_flags & JPF_TOUCH)
		printf(" pad");
	if (p.jp_flags & JPF_MUTE)
		printf(" mute");
	printf("\n");
}

/* ---- the screen ---- */

static void
field(x, name, across, down, in)
int x, across, down, in;
char *name;
{
	int k, n;

	for (k = 0; k <= HIGH + 1; k++) {
		move(5 + k, x);
		for (n = 0; n <= WIDE + 1; n++)
			addch(k % (HIGH + 1) == 0 ? '-' : n % (WIDE + 1) == 0 ? '|' : ' ');
	}
	mvaddch(5 + 1 + (down + 127) * HIGH / 255, x + 1 + (across + 127) / 12, in ? '@' : 'o');
	move(5 + HIGH + 2, x);
	printw("%s %4d %4d  ", name, across, down);
}

static void
bar(x, name, v, does)
int x, v;
char *name, *does;
{
	int k;

	move(3, x);
	printw("%s ", name);
	for (k = 0; k < BAR; k++)
		addch(k < (v + 6) / 13 ? '#' : '.');
	printw(" %3d %-8s", v, does);
}

static void
button(name, held)
char *name;
int held;
{
	if (held)
		standout();
	addstr(name);
	if (held)
		standend();
	addch(' ');
}

static void
screen(unit)
int unit;
{
	static int there = -1;
	int k;

	k = (p.jp_flags & JPF_THERE) != 0;
	if (k != there) {
		erase();
		there = k;
		if (!there) {
			mvprintw(1, 2, "Controller %d is not plugged in.  q ends this.", unit + 1);
			left = right = 0;
		} else {
			mvprintw(20, 2, "%-14s the heavy motor and the light one, as hard as %s is pulled",
			    NAMES == names ? "cross, circle" : "A, B", NAMES[10]);
			if (NAMES == names) {
				mvaddstr(21, 2, "square         the light bar's next color     triangle  the player's lights");
				mvaddstr(22, 2, "L1, R1         the next effect for L2, R2     options   all as it was");
			}
			mvaddstr(23, 2, "q              the end");
		}
	}
	if (there) {
		move(1, 2);
		printw("Controller %d    ", unit + 1);
		if (NAMES == names)
			printw("battery %3d %% %-9s", p.jp_battery * 10,
			    p.jp_flags & JPF_FULL ? "full" : p.jp_flags & JPF_CHARGING ? "charging" : "");
		else
			printw("%-24s", p.jp_flags & JPF_XBOX ? "Xbox" : "neither Sony's nor an Xbox's");
		bar(2, NAMES[10], p.jp_l2, NAMES == names ? effects[left].name : "");
		bar(40, NAMES[11], p.jp_r2, NAMES == names ? effects[right].name : "");
		field(2, "left stick", p.jp_lx, p.jp_ly, p.jp_buttons & JP_L3);
		field(40, "right stick", p.jp_rx, p.jp_ry, p.jp_buttons & JP_R3);
		move(18, 2);
		for (k = 0; k < 16; k++) {
			if (k == 12)
				move(19, 2);
			button(NAMES[k], p.jp_buttons >> k & 1);
		}
		button(NAMES == names ? "PS" : "home", p.jp_flags & JPF_PS);
		button(NAMES == names ? "mute" : "share", p.jp_flags & JPF_MUTE);
		button("touch pad", p.jp_flags & JPF_TOUCH);
		if (p.jp_tx >= 0)
			printw(" a finger at %4d %4d", p.jp_tx, p.jp_ty);
		clrtoeol();
	}
	move(0, 0);
	refresh();
}

/* ---- a map ---- */

/* The card's PADRAW: what a controller has before its map, by the numbers of joy.map(5). */
static struct raw {
	u_char	r_vendor[2], r_product[2];
	u_char	r_is;			/* 0 a DualSense, 1 and 2 Xbox, 3 another */
	u_char	r_from;			/* its map: 0 a guess, 1 the card's own, 2 sent */
	u_char	r_buttons, r_axes;
	u_char	r_button[8], r_hat[2];
	short	r_axis[10];
} rest, raw;

#define FAR	16000			/* half of the way */

static struct step {
	char	*what, *name;
	int	kind;			/* 1 a button, 2 a stick, 3 a trigger */
} steps[] = {
	{ "the cross up",			"dpup", 1 },
	{ "the cross down",			"dpdown", 1 },
	{ "the cross to the left",		"dpleft", 1 },
	{ "the cross to the right",		"dpright", 1 },
	{ "the lower of the four buttons (A, cross)",	"a", 1 },
	{ "the right one (B, circle)",			"b", 1 },
	{ "the left one (X, square)",			"x", 1 },
	{ "the upper one (Y, triangle)",			"y", 1 },
	{ "the left button in front (LB, L1)",	"leftshoulder", 1 },
	{ "the right button in front (RB, R1)",	"rightshoulder", 1 },
	{ "the left trigger (LT, L2)",		"lefttrigger", 3 },
	{ "the right trigger (RT, R2)",		"righttrigger", 3 },
	{ "the small button on the left (back)", "back", 1 },
	{ "the small button on the right (start)", "start", 1 },
	{ "the button in the middle (home)",	"guide", 1 },
	{ "the left stick, pushed in",		"leftstick", 1 },
	{ "the right stick, pushed in",		"rightstick", 1 },
	{ "the left stick, all the way right",	"leftx", 2 },
	{ "the left stick, all the way down",		"lefty", 2 },
	{ "the right stick, all the way right",	"rightx", 2 },
	{ "the right stick, all the way down",		"righty", 2 }
};
#define NSTEP	(sizeof steps / sizeof steps[0])

static struct sgttyb cooked;
static int mcu;

/* 0, or -1: there is no controller, or no program that says. */
static int
look(unit, r)
int unit;
struct raw *r;
{
	static struct card_op op;
	static char ans[64];
	char which = unit;

	op.co_op = CO_PADRAW;
	op.co_len = 1;
	op.co_arg = (caddr_t)&which;
	op.co_ans = (caddr_t)ans;
	op.co_max = sizeof ans;
	if (ioctl(mcu, CIOCCARD, &op) < 0)
		return (-1);
	memcpy((char *)r, ans, sizeof *r);
	return (0);
}

static void
nap()
{
	struct timeval tick;

	tick.tv_sec = 0;
	tick.tv_usec = 30000L;
	select(0, (fd_set *)0, (fd_set *)0, (fd_set *)0, &tick);
}

/* What is not as it was at rest, as a map has it: 0 nothing.  A stick has only axes. */
static int
moved(kind, s)
int kind;
char *s;
{
	long far, most = FAR;
	int k, way, found = 0;

	if (kind != 2) {
		for (k = 0; k < 60; k++)
			if (raw.r_button[k >> 3] & ~rest.r_button[k >> 3] & 1 << (k & 7)) {
				sprintf(s, "b%d", k);
				found = 1;
				break;
			}
		for (k = 0; k < 2; k++)
			if ((way = raw.r_hat[k] & ~rest.r_hat[k]) != 0) {
				sprintf(s, "h%d.%d", k, way & -way);
				found = 1;
			}
		if (found && kind == 1)
			return (1);
	}
	for (k = 0; k < raw.r_axes && k < 10; k++) {
		far = (long)raw.r_axis[k] - rest.r_axis[k];
		if ((far < 0 ? -far : far) <= most)
			continue;
		most = far < 0 ? -far : far;
		found = 1;
		/* A trigger rests at one end and all of the axis is its; a cross made of axes, or a
		 * trigger that has half of one, rests in the middle. */
		if (kind == 2 || rest.r_axis[k] < -FAR || rest.r_axis[k] > FAR)
			sprintf(s, far < 0 ? "a%d~" : "a%d", k);
		else
			sprintf(s, far < 0 ? "-a%d" : "+a%d", k);
	}
	return (found);
}

static int
typed()
{
	char c;
	long n = 0;

	if (ioctl(0, FIONREAD, &n) < 0 || n == 0 || read(0, &c, 1) != 1)
		return (0);
	return (c);
}

static char got[NSTEP][8];		/* what each is; "" nothing */

static void
bykey(on)
int on;
{
	struct sgttyb t;

	t = cooked;
	if (on)
		t.sg_flags = t.sg_flags & ~ECHO | CBREAK;
	ioctl(0, TIOCSETN, &t);
}

/* One of them, pressed and let go: 1 it is known, or there is none; 0 back to the one before;
 * -1 no more of this. */
static int
one(unit, k)
int unit, k;
{
	char other[8];
	int c, same = 0, told = 0;

	printf("%-44s", steps[k].what);
	fflush(stdout);
	for (;; nap()) {
		c = typed();
		if (stop || c == 'q')
			return (-1);
		if (c == 0177 || c == '\b') {
			printf("back\n");
			return (0);
		}
		if (c == '\n' || c == '\r') {
			got[k][0] = 0;
			printf("-\n");
			return (1);
		}
		if (look(unit, &raw) < 0) {
			printf("it is gone\n");
			return (-1);
		}
		/* A tap is short, so a button counts at once.  The others a few times the
		 * same: a trigger may be a button too, and that comes before it has gone
		 * half of its way. */
		if (moved(steps[k].kind, got[k]) && same++ >=
		    (steps[k].kind == 1 ? 0 : steps[k].kind == 3 && got[k][0] == 'b' ? 20 : 3))
			break;
		if (steps[k].kind == 2 && !told && moved(1, other) &&
		    (other[0] == 'b' || other[0] == 'h')) {
			told = 1;
			printf("(a stick, not a button) ");
			fflush(stdout);
		}
	}
	printf("%s\n", got[k]);
	/* It is let go when nothing moves for a moment: contacts bounce. */
	for (same = 0; same < 3 && !stop && look(unit, &raw) == 0; nap())
		same = moved(1, other) || moved(2, other) ? 0 : same + 1;
	return (1);
}

/* All of them, and what is wrong is done again.  0: it is right now. */
static int
review(unit)
int unit;
{
	char s[20];
	int k, n, r;

	for (;;) {
		printf("\n");
		for (k = 0; k < NSTEP; k++) {
			printf("%2d  %-44s%-6s", k + 1, steps[k].what, got[k][0] ? got[k] : "-");
			for (n = 0; n < NSTEP; n++)
				if (n != k && got[k][0] && strcmp(got[n], got[k]) == 0) {
					printf("the same as %d", n + 1);
					break;
				}
			printf("\n");
		}
		printf("The number of one that is wrong, or RETURN if all are right: ");
		fflush(stdout);
		if (stop || fgets(s, sizeof s, stdin) == 0 || *s == 'q')
			return (-1);
		if (*s == '\n')
			return (0);
		k = atoi(s) - 1;
		if (k < 0 || k >= NSTEP)
			continue;
		strcpy(s, got[k]);
		bykey(1);
		r = one(unit, k);
		bykey(0);
		if (r < 0)
			return (-1);
		if (r == 0)			/* DELETE: it was right after all */
			strcpy(got[k], s);
	}
}

static int
makemap(unit)
int unit;
{
	static char line[400], copy[400];
	unsigned char map[JM_SIZE];
	FILE *f;
	int k, c, r;

	if (!isatty(0)) {
		fprintf(stderr, "joytest: -m wants a terminal\n");
		return (1);
	}
	if ((mcu = open("/dev/crypto", O_RDWR)) < 0) {
		fprintf(stderr, "joytest: ");
		perror("/dev/crypto");
		return (1);
	}
	if (look(unit, &rest) < 0) {
		/* The driver says EINVAL to all that the card refuses. */
		fprintf(stderr, "joytest: %s\n", errno == EINVAL ?
		    "that controller is not plugged in, or the card's program is older than 0.28" :
		    "the card's microcontroller does not answer");
		return (1);
	}
	printf("This controller is %02x%02x:%02x%02x, and FGX has %s for it.\n", rest.r_vendor[1],
	    rest.r_vendor[0], rest.r_product[1], rest.r_product[0],
	    rest.r_from == 0 ? "no map" : rest.r_from == 1 ? "a map of its own" : "a map from joy.map(5)");
	printf("Do as asked, and let go.  RETURN: it has no such thing.  DELETE: back to the one before.\n");
	printf("At the end all of them can be seen, and any one done again.  q ends this.\n");
	printf("First touch it, and let go of everything.  Then RETURN.\n");
	ioctl(0, TIOCGETP, &cooked);
	bykey(1);
	while (!stop && (c = typed()) != '\n' && c != '\r')
		if (c == 'q')
			stop = 1;
		else
			nap();
	r = stop || look(unit, &rest) < 0 ? -1 : 1;
	for (k = 0; k < NSTEP && r >= 0;)
		if ((r = one(unit, k)) > 0)
			k++;
		else if (k > 0)
			k--;
	bykey(0);
	if (r < 0 || review(unit) < 0)
		return (1);
	sprintf(line, "%02x%02x:%02x%02x,Controller,", rest.r_vendor[1], rest.r_vendor[0],
	    rest.r_product[1], rest.r_product[0]);
	for (k = 0; k < NSTEP; k++)
		if (got[k][0])
			sprintf(line + strlen(line), "%s:%s,", steps[k].name, got[k]);
	printf("\n%s\n\n", line);
	strcpy(copy, line);
	if (joymap_line(copy, map) != 1) {
		printf("That is no map.\n");
		return (1);
	}
	if (joymap_send(mcu, map) < 0) {
		fprintf(stderr, "joytest: ");
		perror("the map");
		return (1);
	}
	printf("It counts from now on, until the machine starts again.\n");
	if (getuid() != 0) {
		printf("With this line in %s it always does.\n", JOYMAP);
		return (0);
	}
	printf("Shall it be put into %s, for good? [y] ", JOYMAP);
	fflush(stdout);
	if ((c = getchar()) != '\n' && c != 'y')
		return (0);
	if ((f = fopen(JOYMAP, "a")) == 0 || fprintf(f, "%s\n", line) < 0 || fclose(f) != 0) {
		fprintf(stderr, "joytest: ");
		perror(JOYMAP);
		return (1);
	}
	return (0);
}

int
main(argc, argv)
int argc;
char **argv;
{
	static char dev[] = "/dev/joy0";
	static struct sigaction sa;
	struct timeval tick;
	long until = 0;
	int c, byline = 0, unit = 0, map = 0;
	char key;
	fd_set in;
	extern char *optarg;
	extern int optind;

	while ((c = getopt(argc, argv, "lmt:")) != EOF)
		if (c == 'l')
			byline = 1;
		else if (c == 'm')
			map = 1;
		else if (c != 't' || (until = atol(optarg)) < 1)
			goto usage;
	if (optind < argc && (strcmp(argv[optind], "1") == 0 || strcmp(argv[optind], "2") == 0))
		unit = argv[optind++][0] - '1';
	if (optind != argc) {
usage:
		fprintf(stderr, "usage: joytest [-l] [-t seconds] [1 | 2]\n       joytest -m [1 | 2]\n");
		return (1);
	}
	sa.sa_handler = stopped;		/* and no SA_RESTART: ^C ends a question too */
	sigaction(SIGINT, &sa, (struct sigaction *)0);
	sigaction(SIGTERM, &sa, (struct sigaction *)0);
	sigaction(SIGHUP, &sa, (struct sigaction *)0);
	if (map)
		return (makemap(unit));
	dev[8] += unit;
	if ((fd = open(dev, O_RDWR)) < 0) {
		fprintf(stderr, "joytest: ");
		perror(dev);
		return (1);
	}
	if (!byline) {
		initscr();
		crmode();
		noecho();
	}
	if (until)
		until += time((long *)0);
	while (!stop && (until == 0 || time((long *)0) < until)) {
		if (ioctl(fd, JOY_GETPAD, &p) < 0) {
			stop = errno + 1;
			break;
		}
		act();
		if (byline) {
			lines(unit);
			fflush(stdout);
		} else
			screen(unit);
		tick.tv_sec = 0;
		tick.tv_usec = 30000L;
		FD_ZERO(&in);
		if (!byline)
			FD_SET(0, &in);
		if (select(1, &in, (fd_set *)0, (fd_set *)0, &tick) > 0 && !byline &&
		    (read(0, &key, 1) != 1 || key == 'q'))
			break;
	}
	if (!byline) {
		mvcur(0, COLS - 1, LINES - 1, 0);
		endwin();
	}
	if (stop > 1) {
		errno = stop - 1;
		fprintf(stderr, "joytest: ");
		perror(dev);
		return (1);
	}
	return (0);
}
