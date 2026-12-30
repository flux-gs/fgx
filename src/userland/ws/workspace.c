/* workspace -- the window system, from the console: the server, then the dock and
 * the menu that start everything else.  Log Out gives the console back.
 *
 * FGX-Provenance: none.  Original FGX code.
 */
#include <errno.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <fcntl.h>
#include <signal.h>
#include <time.h>
#include <unistd.h>
#include <sys/types.h>
#include <sys/time.h>
#include <sys/wait.h>
#include "ws.h"

#define TILE	64
#define ICON	48
#define SERVER	"/usr/libexec/windowserver"
#define TERM	"/usr/fgx/bin/term"

#define I_FGX	0
#define I_FILES	1
#define I_TERM	2
#define I_EDIT	3
#define I_NET	4
#define I_TOOL	5
#define I_CLOCK	6
#define I_OUT	7

struct tile {
	int icon;
	int act;			/* as the menu's letters */
} tiles[] = {
	{ I_FGX, 'i' }, { I_CLOCK, 0 }, { I_FILES, 'f' }, { I_TERM, 't' },
	{ I_EDIT, 'e' }, { I_NET, 's' }, { I_TOOL, 'p' }, { I_OUT, 'q' }
};
#define TILES	8

unsigned char *icons;
unsigned char logo[WS_LOGOW * WS_LOGOH];
int dock, info, full, server, lit = -1;

void run(a, b, c, d, e, f, g)
char *a, *b, *c, *d, *e, *f, *g;
{
	int pid;

	if ((pid = fork()) < 0 && !full)
		full = ws_open(440, 300, 400, 60, WF_GRAY, "Workspace");
	if (pid == 0) {
		signal(SIGINT, SIG_DFL);
		execl(a, b, c, d, e, f, g, (char *)0);
		_exit(1);
	}
}

void act(c)
int c;
{
	switch (c) {
	case 'i':
		if (!info)
			info = ws_open(440, 200, 400, 180, WF_GRAY, "Info");
		break;
	case 't': run(TERM, "term", (char *)0); break;
	case 'f': run("/usr/fgx/bin/viewer", "viewer", (char *)0); break;
	case 'e': run(TERM, "term", "-T", "Edit", "-e", "vi", (char *)0); break;
	case 's': run(TERM, "term", "-T", "Secure Shell", "-e", "/bin/sh", "/usr/fgx/lib/ws/remote"); break;
	case 'p': run(TERM, "term", "-T", "Processes", "-e", "top", (char *)0); break;
	case 'q':
		ws_req(WS_QUIT, 0, 0, 0, 0, 0, 0, 0);
		ws_flush();
		break;
	}
}

void center(w, x, y, wide, font, s)
int w, x, y, wide, font;
char *s;
{
	int n = strlen(s);

	ws_text(w, x + (wide - ws_textw(font, s, n)) / 2, y, font, 0, s, n);
}

void drawtile(n)
int n;
{
	static char *day[] = { "SUN", "MON", "TUE", "WED", "THU", "FRI", "SAT" };
	static char *month[] = { "JAN", "FEB", "MAR", "APR", "MAY", "JUN", "JUL",
	    "AUG", "SEP", "OCT", "NOV", "DEC" };
	struct tm *tm;
	time_t now;
	char s[16];
	int y = n * TILE;

	ws_fill(dock, 0, y, TILE, TILE, n == lit ? C_WHITE : C_LIGHT);
	ws_bevel(dock, 0, y, TILE, TILE, 0);
	if (tiles[n].icon != I_CLOCK) {
		ws_bits(dock, 8, y + 8, ICON, ICON, icons + tiles[n].icon * (ICON * ICON));
		return;
	}
	time(&now);
	tm = localtime(&now);
	ws_fill(dock, 6, y + 5, 52, 20, C_BLACK);
	sprintf(s, "%d:%02d", tm->tm_hour, tm->tm_min);
	center(dock, 6, y + 7, 52, F_BOLDT, s);
	ws_fill(dock, 6, y + 25, 52, 33, C_WHITE);
	center(dock, 6, y + 25, 52, F_UI, day[tm->tm_wday]);
	sprintf(s, "%d %s", tm->tm_mday, month[tm->tm_mon]);
	center(dock, 6, y + 41, 52, F_BOLD, s);
}

void drawinfo()
{
	char s[60];
	int fd, n;

	strcpy(s, "FGX");
	if ((fd = open("/etc/version", O_RDONLY, 0)) >= 0) {
		n = read(fd, s, sizeof s - 1);
		s[n > 0 ? n : 0] = 0;
		s[strcspn(s, "\n")] = 0;
		close(fd);
	}
	ws_bits(info, 24, 24, WS_LOGOW, WS_LOGOH, logo);
	ws_text(info, 152, 24, F_BOLDG, 0, "FGX Workspace", 13);
	ws_text(info, 152, 46, F_UIG, 0, s, strlen(s));
	ws_text(info, 152, 64, F_UIG, 0, "on an Apple IIgs, with an A2FPGA card", 37);
	ws_fill(info, 24, 96, 352, 1, C_DARK);
	ws_fill(info, 24, 97, 352, 1, C_WHITE);
	ws_text(info, 24, 108, F_UIG, 0, "Click a window to type in it.  Drag it by its title.", 52);
	ws_text(info, 24, 126, F_UIG, 0, "The dock starts a program with one click.", 41);
	ws_text(info, 24, 144, F_UIG, 0, "Log Out gives the console back.", 31);
}

int main(argc, argv)
int argc;
char **argv;
{
	struct ws_event e;
	struct timeval tv;
	fd_set fds;
	time_t now;
	char self[12];
	int fd, n, st;
	int minute = -1, soft;

	soft = argc > 1 && strcmp(argv[1], "-s") == 0;
	if (argc > 1 + soft) {
		fprintf(stderr, "usage: workspace [-s]\n");
		return 1;
	}

	signal(SIGINT, SIG_IGN);
	signal(SIGQUIT, SIG_IGN);
	signal(SIGTSTP, SIG_IGN);
	signal(SIGPIPE, SIG_IGN);
	if (ws_connect() == 0) {
		fprintf(stderr, "workspace: it is running already\n");
		return 1;
	}
	sprintf(self, "%d", getpid());		/* what runs in a window can tell that it does */
	setenv("WORKSPACE", self, 1);
	unlink(WS_SOCKET);
	if ((server = fork()) == 0) {
		execl(SERVER, "windowserver", soft ? "-s" : (char *)0, (char *)0);
		perror(SERVER);
		_exit(1);
	}
	for (n = 0; ws_connect() < 0; n++) {
		if (n == 30 || waitpid(server, &st, WNOHANG) == server)
			return 1;			/* it has said why */
		sleep(1);
	}
	if ((icons = malloc(8 * ICON * ICON)) == 0 || (fd = open(WS_ART, O_RDONLY, 0)) < 0)
		return 1;
	lseek(fd, WS_ICONS, 0);
	read(fd, (char *)icons, 8 * ICON * ICON);
	read(fd, (char *)logo, sizeof logo);
	close(fd);
	ws_menu("0 Workspace\n0 Info\n1iInfo Panel\n0 Programs\n1tTerminal\n1fFiles\n1eEdit\n1sSecure Shell\n1pProcesses\n0qLog Out\n");
	dock = ws_open(1280 - TILE - 2, 2, TILE, TILES * TILE, WF_TOP | WF_BARE | WF_NOKEY | WF_GRAY, "Dock");
	ws_flush();
	for (;;) {
		while (waitpid(-1, &st, WNOHANG) > 0)
			;
		time(&now);
		if ((int)(now / 60 % 60) != minute) {
			minute = now / 60 % 60;
			drawtile(1);
		}
		if (!ws_pending()) {
			ws_flush();
			FD_ZERO(&fds);
			FD_SET(ws_fd, &fds);
			tv.tv_sec = 5;
			tv.tv_usec = 0;
			if (select(ws_fd + 1, &fds, (fd_set *)0, (fd_set *)0, &tv) <= 0)
				continue;
		}
		if (!ws_next(&e))
			break;
		switch (e.what) {
		case WE_EXPOSE:
			ws_clip(e.win, e.a[0], e.a[1], e.a[2], e.a[3]);
			if (e.win == dock) {
				for (n = e.a[1] / TILE; n < TILES && n * TILE < e.a[1] + e.a[3]; n++)
					drawtile(n);
				ws_clip(dock, 0, 0, TILE, TILES * TILE);
			} else if (e.win == info) {
				drawinfo();
				ws_clip(info, 0, 0, 400, 180);
			} else if (e.win == full) {
				center(full, 0, 12, 400, F_UIG, "There is no room for another program.");
				center(full, 0, 30, 400, F_UIG, "Close a window first.");
				ws_clip(full, 0, 0, 400, 60);
			}
			break;
		case WE_DOWN:
			if (e.win == dock && (n = e.a[1] / TILE) < TILES && tiles[n].act) {
				lit = n;
				drawtile(n);
			}
			break;
		case WE_UP:
			if (lit < 0)
				break;
			n = lit;
			lit = -1;
			drawtile(n);
			ws_flush();
			if (e.a[0] >= 0 && e.a[0] < TILE && e.a[1] / TILE == n && e.a[1] >= 0)
				act(tiles[n].act);
			break;
		case WE_CLOSE:
			if (e.win == info) {
				ws_close(info);
				info = 0;
			} else if (e.win == full) {
				ws_close(full);
				full = 0;
			}
			break;
		case WE_MENU:
			act(e.a[0]);
			break;
		}
	}
	while (waitpid(server, &st, 0) < 0 && errno == EINTR)
		;			/* ECHILD: the loop above has had it */
	return 0;
}
