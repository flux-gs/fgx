/* needconsole -- says, in a window of the workspace, that a program is to be
 * started from a console login.  One that draws on the A2FPGA card by itself
 * cannot run beside the window server, which has the card, and has not the
 * memory that the workspace and its windows take.  card_open() runs this for a
 * program that was started in a window; one that takes the screen without the
 * card library may run it too.
 *
 * In a window: the workspace puts WORKSPACE in the environment of what it
 * starts.  Elsewhere nothing is shown, and the status is 1.
 *
 * FGX-Provenance: none.  Original FGX code.
 */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <fcntl.h>
#include <signal.h>
#include <ttyent.h>
#include <unistd.h>
#include "ws.h"

#define W	460
#define H	166
#define BW	84			/* the button */
#define BH	26
#define BX	(W - 24 - BW)
#define BY	(H - 20 - BH)

int win, held;
char what[64];
char *how[3] = {
	"It draws on the card by itself, and cannot run in a window",
	"or beside the workspace.  Log Out, and start it from the",
	"shell that the console has then."
};

void put(x, y, font, s)
int x, y, font;
char *s;
{
	ws_text(win, x, y, font, 0, s, strlen(s));
}

void drawbutton()
{
	ws_fill(win, BX, BY, BW, BH, held ? C_WHITE : C_LIGHT);
	ws_bevel(win, BX, BY, BW, BH, held);
	ws_text(win, BX + (BW - ws_textw(F_BOLDG, "OK", 2)) / 2, BY + 5, held ? F_BOLD : F_BOLDG, 0, "OK", 2);
}

void draw()
{
	int n;

	put(24, 22, F_BOLDG, what);
	for (n = 0; n < 3; n++)
		put(24, 46 + 18 * n, F_UIG, how[n]);
	drawbutton();
}

int onbutton(x, y)
int x, y;
{
	return x >= BX && x < BX + BW && y >= BY && y < BY + BH;
}

int main(argc, argv)
int argc;
char **argv;
{
	struct ws_event e;
	struct ttyent *ty;
	int fd, n;

	if (argc != 2) {
		fprintf(stderr, "usage: needconsole name\n");
		return 2;
	}
	if (getenv("WORKSPACE") == 0 || ws_connect() < 0)
		return 1;
	/* The program that ran this ends at once, and its terminal may go with it. */
	signal(SIGHUP, SIG_IGN);
	if ((fd = open("/dev/null", O_RDWR, 0)) >= 0) {
		for (n = 0; n < 3; n++)
			dup2(fd, n);
		if (fd > 2)
			close(fd);
	}
	sprintf(what, "%.32s needs a console login.", argv[1]);
	/* What Log Out leaves on the console: fdm(8)'s panel, or the shell that
	 * the workspace was started from. */
	if ((ty = getttynam("console")) != 0 && strstr(ty->ty_getty, "/fdm") != 0) {
		how[1] = "or beside the workspace.  Log Out, choose Console Login";
		how[2] = "at the panel, and start it from the shell there.";
	}
	win = ws_open((1280 - W) / 2, (720 - H) / 2 - 24, W, H, WF_GRAY, argv[1]);
	while (ws_next(&e))
		switch (e.what) {
		case WE_EXPOSE:
			ws_clip(win, e.a[0], e.a[1], e.a[2], e.a[3]);
			draw();
			ws_clip(win, 0, 0, W, H);
			break;
		case WE_KEY:
			for (n = 0; n < e.n; n++)
				if (e.s[n] == '\r' || e.s[n] == '\n')
					return 0;
			break;
		case WE_DOWN:
			if (onbutton(e.a[0], e.a[1])) {
				held = 1;
				drawbutton();
			}
			break;
		case WE_UP:
			if (held && onbutton(e.a[0], e.a[1]))
				return 0;
			held = 0;
			drawbutton();
			break;
		case WE_CLOSE:
			return 0;
		}
	return 0;				/* the session ended under it */
}
