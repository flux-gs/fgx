/* fdm -- the display manager: a name and a password are asked in a window on the
 * A2FPGA card, and whoever gave them gets a workspace.  init(8) runs it on a line
 * of /etc/ttys in getty's place, and again when that workspace has ended.
 *
 * FGX-Provenance: none.  Original FGX code.  What is done with a name and a
 * password is what login(1) does with them, in its order
 * (src/userland/login/login.c).
 *
 * It is a program of the window system like any other, with a server of its own
 * that hears nobody else (windowserver -p), and neither dock nor menu: nothing is
 * started from here.  That server ends before the workspace begins, which starts
 * one as the user.
 *
 * The workspace takes this program's place, as a shell takes login's, so init
 * waits for one process from the panel to Log Out.
 *
 * Without the card, or with a server that does not come up, the line gets
 * getty(8): a machine is not to be left with no way in.
 *
 * While the panel is up the line does not show what is typed on it: between two
 * servers nobody reads the keys, and they may be a password.  Whatever comes
 * after the panel, the workspace or getty or another command that init starts on
 * a SIGHUP, finds the line as getty leaves one.
 *
 * Three words at the panel's foot are for what needs no name.  Console Login is
 * getty(8) in this program's place, so init has the panel back when that login
 * has ended; Restart and Shut Down are reboot(8) and halt(8), and are to be
 * clicked twice.  Whoever sits at this line has the machine's switch too.
 */
#include <errno.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <fcntl.h>
#include <grp.h>
#include <pwd.h>
#include <sgtty.h>
#include <signal.h>
#include <time.h>
#include <ttyent.h>
#include <unistd.h>
#include <utmp.h>
#include <sys/types.h>
#include <sys/ioctl.h>
#include <sys/stat.h>
#include <sys/time.h>
#include <sys/wait.h>
#include "ws.h"

#define SERVER	"/usr/libexec/windowserver"
#define SESSION	"/usr/fgx/bin/workspace"
#define GETTY	"/bin/getty"
#define REBOOT	"/sbin/reboot"
#define HALT	"/sbin/halt"

#define W	480			/* the panel */
#define H	246
#define FOOT	30			/* of that, the words under a line */
#define WORDY	(H - FOOT - 2)
#define ICON	48
#define LOGO	(2 * ICON)		/* the dock's first icon, each dot four */
#define TX	144			/* what is beside it begins here */
#define FX	222			/* a field: its left, how wide and how high */
#define FW	234
#define FH	22
#define NOTEY	138
#define BW	84			/* the button */
#define BH	26
#define BX	(W - 24 - BW)
#define BY	(H - FOOT - 24 - BH)
#define DOTS	((FW - 12) / 8)		/* of a password, those that fit */

extern char **environ;

struct field {
	int y;
	int secret;			/* dots, not letters */
	int most;
	int n;
	char s[64];
} fields[2];

int win, server;
int at;					/* the field that is typed in */
int lit, cx;				/* its caret is on; where that is */
int held;				/* 1: the button is down; 2 and up: a word at the foot is */
int armed;				/* the word clicked once that wants two, or 0 */
int want;				/* the word that was chosen, from 1; 0 a login */
int esc;				/* in the middle of an arrow key */
int hup;				/* init has another use for the line */
int minute = -1;
char note[48];				/* why not */
char *words[3] = { "Console Login", "Restart", "Shut Down" };
int wordx[3];
char host[32], version[48];
unsigned char small[ICON * ICON], logo[LOGO * LOGO];

int secure = 1;				/* root may log in on this line */
char term[20] = "vt100";
char dev[24], line[UT_LINESIZE + 1];
struct utmp ut;
char *envinit[1];

/* ---- the panel ---- */

void center(x, y, wide, font, s)
int x, y, wide, font;
char *s;
{
	int n = strlen(s);

	ws_text(win, x + (wide - ws_textw(font, s, n)) / 2, y, font, 0, s, n);
}

void drawfield(k)
int k;
{
	struct field *f = &fields[k];
	int x = FX + 5, i, n;

	ws_fill(win, FX + 1, f->y + 1, FW - 2, FH - 2, C_WHITE);
	if (f->secret) {
		n = f->n > DOTS ? DOTS : f->n;
		for (i = 0; i < n; i++, x += 8) {
			ws_fill(win, x + 1, f->y + 8, 4, 6, C_BLACK);
			ws_fill(win, x, f->y + 9, 6, 4, C_BLACK);
		}
	} else {
		/* of a name too long for the field, its end */
		for (i = 0; ws_textw(F_UI, f->s + i, f->n - i) > FW - 12; i++)
			;
		ws_text(win, x, f->y + 3, F_UI, 0, f->s + i, f->n - i);
		x += ws_textw(F_UI, f->s + i, f->n - i);
	}
	if (k != at)
		return;
	cx = x;
	if (lit)
		ws_fill(win, cx, f->y + 3, 1, 16, C_BLACK);
}

void drawnote()
{
	ws_fill(win, TX, NOTEY, W - TX - 24, 16, C_LIGHT);
	ws_text(win, TX, NOTEY, F_UIG, 0, note, strlen(note));
}

void drawbutton()
{
	ws_fill(win, BX, BY, BW, BH, held ? C_WHITE : C_LIGHT);
	ws_bevel(win, BX, BY, BW, BH, held);
	center(BX, BY + 5, BW, held ? F_BOLD : F_BOLDG, "Log In");
}

void drawword(k)
int k;
{
	int n = strlen(words[k]);

	ws_fill(win, wordx[k], WORDY, ws_textw(F_UIG, words[k], n), 16, C_LIGHT);
	ws_text(win, wordx[k], WORDY, held == 2 + k ? F_UIG : F_DIMG, 0, words[k], n);
}

/* The word at (x, y), or -1. */
int word(x, y)
int x, y;
{
	int k;

	for (k = 0; k < 3; k++)
		if (x >= wordx[k] - 6 && x < wordx[k] + ws_textw(F_UIG, words[k], strlen(words[k])) + 6 &&
		    y >= WORDY - 4 && y < WORDY + 20)
			return k;
	return -1;
}

/* Nothing is half asked for any more. */
void disarm()
{
	if (!armed)
		return;
	armed = 0;
	note[0] = 0;
	drawnote();
}

void drawclock()
{
	static char *day[] = { "Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat" };
	static char *month[] = { "Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul",
	    "Aug", "Sep", "Oct", "Nov", "Dec" };
	struct tm *tm;
	time_t now;
	char s[32];

	time(&now);
	tm = localtime(&now);
	sprintf(s, "%s %d %s  %d:%02d", day[tm->tm_wday], tm->tm_mday,
	    month[tm->tm_mon], tm->tm_hour, tm->tm_min);
	ws_fill(win, 24, BY + 5, BX - 48, 16, C_LIGHT);
	ws_text(win, 24, BY + 5, F_DIMG, 0, s, strlen(s));
}

void label(s, y)
char *s;
int y;
{
	int n = strlen(s);

	ws_text(win, FX - 8 - ws_textw(F_UIG, s, n), y + 3, F_UIG, 0, s, n);
}

void draw()
{
	int k;

	ws_bevel(win, 0, 0, W, H, 0);
	ws_bits(win, 24, 24, LOGO, LOGO, logo);
	ws_text(win, TX, 26, F_BOLDG, 0, host, strlen(host));
	ws_text(win, TX, 46, F_UIG, 0, version, strlen(version));
	label("Name", fields[0].y);
	label("Password", fields[1].y);
	for (k = 0; k < 2; k++) {
		ws_bevel(win, FX, fields[k].y, FW, FH, 1);
		drawfield(k);
	}
	drawnote();
	drawbutton();
	drawclock();
	ws_fill(win, 24, H - FOOT - 12, W - 48, 1, C_DARK);
	ws_fill(win, 24, H - FOOT - 11, W - 48, 1, C_WHITE);
	for (k = 0; k < 3; k++)
		drawword(k);
}

/* The caret goes to field k. */
void go(k)
int k;
{
	int was = at;

	at = k;
	lit = 1;
	if (was != k)
		drawfield(was);
	drawfield(k);
}

/* ---- who it is ---- */

/* The one named, if the password is that one's; otherwise why not is on the
 * panel.  login(1) asks for a password even of a name nobody has, and says the
 * same of both, so that a name cannot be found by trying. */
struct passwd *whois()
{
	struct passwd *pw;
	char *want;

	fields[0].s[fields[0].n] = 0;
	fields[1].s[fields[1].n] = 0;
	pw = getpwnam(fields[0].s);
	if (pw != 0 && pw->pw_uid == 0 && !secure) {
		sprintf(note, "%.8s login refused on this terminal.", pw->pw_name);
		pw = 0;
	} else {
		want = pw != 0 ? pw->pw_passwd : "*";
		if (pw == 0 || want[0] == 0 || strcmp(want, crypt(fields[1].s, want)) != 0) {
			strcpy(note, "Login incorrect");
			pw = 0;
		}
	}
	memset(fields[1].s, 0, sizeof fields[1].s);
	fields[1].n = 0;
	if (pw == 0) {
		drawnote();
		go(1);
	}
	return pw;
}

/* A key.  1: both fields are filled in. */
int key(c)
int c;
{
	struct field *f = &fields[at];

	if (esc) {			/* ESC [ and the rest, to its letter */
		if (esc == 1)
			esc = c == '[' || c == 'O' ? 2 : 0;
		else if (c >= '@')
			esc = 0;
		return 0;
	}
	armed = 0;
	if (note[0]) {
		note[0] = 0;
		drawnote();
	}
	if (c == 033)
		esc = 1;
	else if (c == '\r' || c == '\n') {
		if (at == 1 && fields[0].n > 0)
			return 1;
		if (fields[0].n > 0)
			go(1);
		else
			go(0);
		return 0;
	} else if (c == '\t') {
		go(!at);
		return 0;
	} else if (c == 0177 || c == '\b') {
		if (f->n > 0)
			f->n--;
	} else if (c == 025)		/* ^U */
		f->n = 0;
	else if (c >= ' ' && c < 0177 && f->n < f->most)
		f->s[f->n++] = c;
	lit = 1;
	drawfield(at);
	return 0;
}

struct passwd *greet()
{
	struct ws_event e;
	struct passwd *pw;
	struct timeval tv;
	fd_set fds;
	time_t now;
	int i, k, in, sent;

	for (k = 0, i = 24; k < 3; k++) {
		wordx[k] = i;
		i += ws_textw(F_UIG, words[k], strlen(words[k])) + 22;
	}
	/* the foot hangs under what was the whole panel, which stays where it was */
	win = ws_open((1280 - W) / 2, (720 - H + FOOT) / 2 - 24, W, H, WF_BARE | WF_GRAY, "Login");
	while (!hup) {
		time(&now);
		if ((int)(now / 60 % 60) != minute) {
			minute = now / 60 % 60;
			drawclock();
		}
		if (!ws_pending()) {
			ws_flush();
			FD_ZERO(&fds);
			FD_SET(ws_fd, &fds);
			tv.tv_sec = 0;
			tv.tv_usec = 500000L;
			if (select(ws_fd + 1, &fds, (fd_set *)0, (fd_set *)0, &tv) <= 0) {
				lit = !lit;		/* the caret blinks */
				ws_fill(win, cx, fields[at].y + 3, 1, 16, lit ? C_BLACK : C_WHITE);
				continue;
			}
		}
		if (!ws_next(&e))
			return 0;
		sent = 0;
		switch (e.what) {
		case WE_EXPOSE:
			ws_clip(win, e.a[0], e.a[1], e.a[2], e.a[3]);
			draw();
			ws_clip(win, 0, 0, W, H);
			break;
		case WE_KEY:
			for (i = 0; i < e.n && !sent; i++)
				sent = key(e.s[i] & 0377);
			break;
		case WE_DOWN:
			in = e.a[0] >= FX && e.a[0] < FX + FW;
			if (in && e.a[1] >= fields[0].y && e.a[1] < fields[0].y + FH)
				go(0);
			else if (in && e.a[1] >= fields[1].y && e.a[1] < fields[1].y + FH)
				go(1);
			else if (e.a[0] >= BX && e.a[0] < BX + BW && e.a[1] >= BY && e.a[1] < BY + BH) {
				held = 1;
				drawbutton();
			} else if ((k = word(e.a[0], e.a[1])) >= 0) {
				held = 2 + k;
				drawword(k);
				break;
			}
			disarm();
			break;
		case WE_UP:
			if (!held)
				break;
			k = held - 2;
			held = 0;
			if (k < 0) {
				drawbutton();
				sent = e.a[0] >= BX && e.a[0] < BX + BW && e.a[1] >= BY &&
				    e.a[1] < BY + BH && fields[0].n > 0;
				break;
			}
			drawword(k);
			if (word(e.a[0], e.a[1]) != k)
				break;
			if (k == 0 || armed == k) {
				want = 1 + k;
				return 0;
			}
			armed = k;
			sprintf(note, "Click %s again to %s the machine.", words[k],
			    k == 1 ? "restart" : "stop");
			drawnote();
			break;
		}
		if (sent && (pw = whois()) != 0)
			return pw;
	}
	return 0;
}

/* ---- before and after ---- */

char *lastpart(p)
char *p;
{
	char *s = strrchr(p, '/');

	return s != 0 ? s + 1 : p;
}

/* The line's modes: getty(8)'s, with or without what is typed being shown.  No
 * key waiting to be read is lost. */
void modes(shown)
int shown;
{
	struct sgttyb t;

	if (ioctl(0, TIOCGETP, (char *)&t) < 0)
		return;
	t.sg_flags = (t.sg_flags | CRMOD) & ~(ECHO | CBREAK | RAW);
	if (shown)
		t.sg_flags |= ECHO;
	ioctl(0, TIOCSETN, (char *)&t);
}

/* The line is root's again, whoever had the last workspace. */
void theline()
{
	struct ttyent *ty;
	char *tn;

	if ((tn = ttyname(0)) != 0) {
		strncpy(dev, tn, sizeof dev - 1);
		strncpy(line, lastpart(tn), UT_LINESIZE);
		chown(dev, 0, 0);
		chmod(dev, 0600);
		if ((ty = getttynam(line)) != 0) {
			secure = (ty->ty_status & TTY_SECURE) != 0;
			if (ty->ty_type[0])
				strncpy(term, ty->ty_type, sizeof term - 1);
		}
	}
	modes(0);
}

/* The server, and this program its first.  -1: there is none to be had. */
int serve()
{
	struct timeval tv;
	int n, st;

	if (ws_connect() == 0) {		/* somebody's workspace has the card */
		close(ws_fd);
		return -1;
	}
	unlink(WS_SOCKET);
	if ((server = fork()) < 0)
		return -1;
	if (server == 0) {
		execl(SERVER, "windowserver", "-p", (char *)0);
		perror(SERVER);
		_exit(1);
	}
	for (n = 0; ws_connect() < 0; n++) {
		if (waitpid(server, &st, WNOHANG) == server)
			return -1;			/* it has said why */
		if (n == 150 || hup) {			/* half a minute */
			kill(server, SIGTERM);
			while (waitpid(server, &st, 0) < 0 && errno == EINTR)
				;
			return -1;
		}
		tv.tv_sec = 0;
		tv.tv_usec = 200000L;
		select(0, (fd_set *)0, (fd_set *)0, (fd_set *)0, &tv);
	}
	return 0;
}

void onhup(sig)
int sig;
{
	hup = 1;
}

/* What comes next has the line as getty(8) leaves one, and its own signals. */
void defaults()
{
	modes(1);
	signal(SIGINT, SIG_DFL);
	signal(SIGQUIT, SIG_DFL);
	signal(SIGPIPE, SIG_DFL);
	signal(SIGHUP, SIG_DFL);
	signal(SIGTERM, SIG_DFL);
}

/* The login that needs no card.  A line that init has hung up is for whatever
 * it starts there next, and gets nothing. */
void text()
{
	defaults();
	if (hup)
		exit(0);
	signal(SIGTSTP, SIG_DFL);
	execl(GETTY, "getty", (char *)0);
	perror(GETTY);
	exit(1);
}

/* The machine restarts, or stops, as reboot(8) does it.  Should that not begin,
 * the line is getty's. */
void power(stop)
int stop;
{
	defaults();
	execl(stop ? HALT : REBOOT, stop ? "halt" : "reboot", (char *)0);
	perror(stop ? HALT : REBOOT);
	text();
}

void titles()
{
	int fd, n, x, y;

	strcpy(host, "FGX");
	gethostname(host, sizeof host - 1);
	strcpy(version, "FGX ");
	if ((fd = open("/etc/version", O_RDONLY, 0)) >= 0) {
		n = read(fd, version + 4, sizeof version - 5);
		version[4 + (n > 0 ? n : 0)] = 0;
		version[strcspn(version, "\n")] = 0;
		close(fd);
	}
	memset((char *)logo, C_LIGHT, sizeof logo);
	if ((fd = open(WS_ART, O_RDONLY, 0)) < 0)
		return;
	lseek(fd, 4L + 190 + 6L * 20480, 0);
	if (read(fd, (char *)small, sizeof small) == sizeof small)
		for (y = 0; y < LOGO; y++)
			for (x = 0; x < LOGO; x++)
				logo[y * LOGO + x] = small[(y >> 1) * ICON + (x >> 1)];
	close(fd);
}

/* The workspace of the one who logged in, in this program's place.  The record,
 * the line and the login name go first, while this is still root. */
void session(pw)
struct passwd *pw;
{
	struct group *gr;
	char *shell;

	if (dev[0]) {
		memset((char *)&ut, 0, sizeof ut);
		ut.ut_time = time((time_t *)0);
		strncpy(ut.ut_name, pw->pw_name, UT_NAMESIZE);
		strncpy(ut.ut_line, line, UT_LINESIZE);
		login(&ut);
		chown(dev, pw->pw_uid, (gr = getgrnam("tty")) != 0 ? gr->gr_gid : pw->pw_gid);
		chmod(dev, 0620);
	}
	if (setlogin(pw->pw_name) < 0)
		perror("fdm: setlogin");
	setgid(pw->pw_gid);
	setuid(pw->pw_uid);
	if (pw->pw_dir != 0 && pw->pw_dir[0])
		chdir(pw->pw_dir);			/* or it stays where it is */
	shell = pw->pw_shell != 0 && pw->pw_shell[0] ? pw->pw_shell : "/bin/sh";
	environ = envinit;
	setenv("HOME", pw->pw_dir, 1);
	setenv("SHELL", shell, 1);
	setenv("TERM", term, 1);
	setenv("USER", pw->pw_name, 1);
	setenv("PATH", ":/bin:/usr/bin:/sbin:/usr/fgx/bin", 1);
	defaults();
	if (hup)				/* a hangup now would be the workspace's own */
		exit(0);
	execl(SESSION, "workspace", (char *)0);
	perror(SESSION);
	exit(1);
}

int main(argc, argv)
int argc;
char **argv;
{
	struct passwd *pw;
	struct winsize ws;
	int st;

	if (argc > 1) {
		fprintf(stderr, "usage: fdm\n");
		return 1;
	}
	if (getuid() != 0) {
		fprintf(stderr, "fdm: init(8) starts it, as root\n");
		return 1;
	}
	signal(SIGINT, SIG_IGN);
	signal(SIGQUIT, SIG_IGN);
	signal(SIGTSTP, SIG_IGN);		/* for good: login(1) does so */
	signal(SIGPIPE, SIG_IGN);
	signal(SIGHUP, onhup);
	signal(SIGTERM, onhup);
	theline();
	/* The card's console is seen until the server has the screen, and again
	 * between that server and the workspace's: its 160 columns go empty.  The
	 * other console, which a machine without the card has, keeps its lines for
	 * getty(8). */
	if (ioctl(1, TIOCGWINSZ, (char *)&ws) == 0 && ws.ws_col == 160)
		write(1, "\033[H\033[2J", 7);
	if (serve() < 0)
		text();
	fields[0].y = 76;
	fields[0].most = 31;
	fields[1].y = 106;
	fields[1].most = 63;
	fields[1].secret = 1;
	titles();
	if ((pw = greet()) == 0 && !hup && !want) {	/* the server is gone */
		waitpid(server, &st, WNOHANG);
		text();
	}
	ws_req(WS_QUIT, 0, 0, 0, 0, 0, 0, 0);
	ws_flush();
	while (waitpid(server, &st, 0) < 0 && errno == EINTR)
		;
	close(ws_fd);
	if (want > 1 && !hup)
		power(want == 3);
	if (pw == 0 || hup)			/* the line is wanted, by init or for a login in text */
		text();
	session(pw);
	return 1;
}
