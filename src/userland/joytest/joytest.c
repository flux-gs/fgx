/* joytest -- joytest(1): what a game controller does, as it does it, and a try of its
 * motors, lights and triggers.
 *
 * FGX-Provenance: none.  Original FGX code.
 */
#include <sys/types.h>
#include <sys/ioctl.h>
#include <sys/time.h>
#include <sys/joystick.h>
#include <curses.h>
#include <errno.h>
#include <fcntl.h>
#include <signal.h>
#include <string.h>
#include <unistd.h>

#define WIDE	21			/* a stick's field */
#define HIGH	9
#define BAR	20

static char *names[16] = {		/* from JP_UP on */
	"up", "down", "left", "right", "cross", "circle", "square", "triangle",
	"L1", "R1", "L2", "R2", "create", "options", "L3", "R3" };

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
	printf(" battery %d", p.jp_battery);
	for (k = 0; k < 16; k++)
		if (p.jp_buttons >> k & 1)
			printf(" %s", names[k]);
	for (k = 0; k < 16; k++)
		if (touched >> k & 1)
			printf(" +%s", names[k]);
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
			mvaddstr(20, 2, "cross, circle  the heavy motor and the light one, as hard as L2 is pulled");
			mvaddstr(21, 2, "square         the light bar's next color     triangle  the player's lights");
			mvaddstr(22, 2, "L1, R1         the next effect for L2, R2     options   all as it was");
			mvaddstr(23, 2, "q              the end");
		}
	}
	if (there) {
		move(1, 2);
		printw("Controller %d    battery %3d %% %-9s", unit + 1, p.jp_battery * 10,
		    p.jp_flags & JPF_FULL ? "full" : p.jp_flags & JPF_CHARGING ? "charging" : "");
		bar(2, "L2", p.jp_l2, effects[left].name);
		bar(40, "R2", p.jp_r2, effects[right].name);
		field(2, "left stick", p.jp_lx, p.jp_ly, p.jp_buttons & JP_L3);
		field(40, "right stick", p.jp_rx, p.jp_ry, p.jp_buttons & JP_R3);
		move(18, 2);
		for (k = 0; k < 16; k++) {
			if (k == 12)
				move(19, 2);
			button(names[k], p.jp_buttons >> k & 1);
		}
		button("PS", p.jp_flags & JPF_PS);
		button("mute", p.jp_flags & JPF_MUTE);
		button("touch pad", p.jp_flags & JPF_TOUCH);
		if (p.jp_tx >= 0)
			printw(" a finger at %4d %4d", p.jp_tx, p.jp_ty);
		clrtoeol();
	}
	move(0, 0);
	refresh();
}

int
main(argc, argv)
int argc;
char **argv;
{
	static char dev[] = "/dev/joy0";
	struct timeval tick;
	long until = 0;
	int c, byline = 0, unit = 0;
	char key;
	fd_set in;
	extern char *optarg;
	extern int optind;

	while ((c = getopt(argc, argv, "lt:")) != EOF)
		if (c == 'l')
			byline = 1;
		else if (c != 't' || (until = atol(optarg)) < 1)
			goto usage;
	if (optind < argc && (strcmp(argv[optind], "1") == 0 || strcmp(argv[optind], "2") == 0))
		unit = argv[optind++][0] - '1';
	if (optind != argc) {
usage:
		fprintf(stderr, "usage: joytest [-l] [-t seconds] [1 | 2]\n");
		return (1);
	}
	dev[8] += unit;
	if ((fd = open(dev, O_RDWR)) < 0) {
		fprintf(stderr, "joytest: ");
		perror(dev);
		return (1);
	}
	signal(SIGINT, stopped);
	signal(SIGTERM, stopped);
	signal(SIGHUP, stopped);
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
