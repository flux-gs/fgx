/* wsfake -- a hand on the mouse and the keys, for tests of the window system.
 *
 * FGX-Provenance: none.  Original FGX code.
 *
 *	wsfake time n | move x y | down x y | up x y | click x y | drag x y x2 y2 | key text
 *
 * `time' opens a window n times and says how long it was, in ticks, until the
 * server asked for it to be drawn.
 *
 * In text, ^ and a letter are a control character.  Any number, one after the other.
 */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>
#include <sys/resource.h>
#include <fgx.h>
#include "ws.h"

void hand(what, x, y)
int what, x, y;
{
	ws_req(WS_FAKE, 0, 3, what, x, y, 0, 0);
	ws_flush();
}

/* Back when the server has done all that was asked: it draws a window of one dot,
 * which nothing else waits for.  The next wsfake's requests then come after. */
void heard()
{
	struct ws_event e;

	ws_open(0, 719, 1, 1, WF_BARE | WF_NOKEY | WF_TOP, "");
	while (ws_next(&e) && e.what != WE_EXPOSE)
		;
}

int main(argc, argv)
int argc;
char **argv;
{
	int x, y, i, n, m[128];
	char *p, *q;

	if (ws_connect() < 0)
		return 1;
	setpriority(PRIO_PROCESS, 0, -10);	/* a mouse waits for nobody either */
	while (--argc > 0) {
		p = *++argv;
		if (strcmp(p, "time") == 0) {
			struct ws_event e;
			long t;

			for (n = atoi(*++argv); n > 0; n--) {
				t = ticks();
				x = ws_open(300, 300, 200, 100, 0, "Time");
				do
					if (!ws_next(&e))
						return 1;
				while (e.what != WE_EXPOSE || e.win != x);
				printf("%ld ", ticks() - t);
				ws_close(x);
			}
			printf("ticks\n");
			argc--;
			continue;
		}
		if (strcmp(p, "key") == 0) {
			q = (char *)(m + 1);
			for (p = *++argv; *p && q < (char *)(m + 127); p++)
				*q++ = *p == '^' ? *++p & 31 : *p;
			argc--;
			n = q - (char *)m;
			m[0] = n + WS_HEAD;
			{
				int h[3];

				h[0] = n + WS_HEAD;
				h[1] = WS_FAKE;
				h[2] = 0;
				m[0] = WE_KEY;
				write(ws_fd, (char *)h, 6);
				write(ws_fd, (char *)m, n);
			}
			continue;
		}
		x = atoi(*++argv);
		y = atoi(*++argv);
		argc -= 2;
		if (strcmp(p, "drag") == 0) {
			int x2 = atoi(argv[1]), y2 = atoi(argv[2]);

			argv += 2;
			argc -= 2;
			hand(WE_DOWN, x, y);
			for (i = 1; i <= 20; i++)
				hand(WE_MOVE, x + (int)((long)(x2 - x) * i / 20), y + (int)((long)(y2 - y) * i / 20));
			hand(WE_UP, x2, y2);
		} else if (strcmp(p, "click") == 0) {
			hand(WE_DOWN, x, y);
			hand(WE_UP, x, y);
		} else
			hand(*p == 'm' ? WE_MOVE : *p == 'd' ? WE_DOWN : WE_UP, x, y);
	}
	heard();
	return 0;
}
