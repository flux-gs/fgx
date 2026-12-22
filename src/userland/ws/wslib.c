/* wslib.c -- a program's side of the window system; see ws.h.
 *
 * FGX-Provenance: none.  Original FGX code.
 *
 * Requests gather in `out' and go when it is full, or when the program waits for
 * an event.
 */
#include <stdio.h>
#include <string.h>
#include <fcntl.h>
#include <unistd.h>
#include <sys/types.h>
#include <sys/socket.h>
#include <sys/un.h>
#include "ws.h"

#define OUT	2048

int ws_fd = -1;
unsigned char ws_width[2][95];

static char out[OUT];
static int nout;
static char in[WS_MAX + 2];
static int nin;				/* bytes there */
static int used;			/* of them, those of the last event */
static int lastwin;

int ws_connect(void)
{
	struct sockaddr_un sa;
	int fd;

	if ((fd = open(WS_ART, O_RDONLY, 0)) < 0)
		return -1;
	read(fd, out, 4);
	read(fd, (char *)ws_width, sizeof ws_width);
	close(fd);
	if ((ws_fd = socket(AF_UNIX, SOCK_STREAM, 0)) < 0)
		return -1;
	memset((char *)&sa, 0, sizeof sa);
	sa.sun_family = AF_UNIX;
	strcpy(sa.sun_path, WS_SOCKET);
	if (connect(ws_fd, (struct sockaddr *)&sa, sizeof sa) < 0) {
		close(ws_fd);
		ws_fd = -1;
		return -1;
	}
	fcntl(ws_fd, F_SETFD, 1);
	return 0;
}

void ws_flush(void)
{
	char *p = out;
	int n;

	while (nout > 0) {
		n = write(ws_fd, p, nout);
		if (n <= 0)
			break;
		p += n;
		nout -= n;
	}
	nout = 0;
}

/* Room for a message with n bytes of arguments, its head filled in. */
static int *begin(int op, int win, int n)
{
	int *m;

	if (nout + WS_HEAD + n > OUT)
		ws_flush();
	m = (int *)&out[nout];
	m[0] = WS_HEAD + n;
	m[1] = op;
	m[2] = win;
	nout += WS_HEAD + n;
	return m + 3;
}

void ws_req(int op, int win, int n, int a, int b, int c, int d, int e)
{
	int v[5];

	v[0] = a; v[1] = b; v[2] = c; v[3] = d; v[4] = e;
	memcpy((char *)begin(op, win, n * 2), (char *)v, n * 2);
}

static void named(int op, int win, char *s)
{
	int n = strlen(s) + 1;

	memcpy((char *)begin(op, win, n), s, n);
}

int ws_open(int x, int y, int w, int h, int flags, char *title)
{
	int *m, n;

	n = strlen(title) + 1;
	m = begin(WS_OPEN, ++lastwin, 10 + n);
	m[0] = x;
	m[1] = y;
	m[2] = w;
	m[3] = h;
	m[4] = flags;
	memcpy((char *)(m + 5), title, n);
	return lastwin;
}

void ws_close(int win)
{
	ws_req(WS_CLOSE, win, 0, 0, 0, 0, 0, 0);
}

void ws_title(int win, char *title)
{
	named(WS_TITLE, win, title);
}

void ws_menu(char *text)
{
	named(WS_MENU, 0, text);
}

void ws_cut(char *s, int n)
{
	memcpy((char *)begin(WS_CUT, 0, n), s, n);
}

void ws_fill(int win, int x, int y, int w, int h, int c)
{
	ws_req(WS_FILL, win, 5, x, y, w, h, c);
}

void ws_clip(int win, int x, int y, int w, int h)
{
	ws_req(WS_CLIP, win, 4, x, y, w, h, 0);
}

void ws_copy(int win, int x, int y, int w, int h, int sx, int sy)
{
	int *m = begin(WS_COPY, win, 12);

	m[0] = x;
	m[1] = y;
	m[2] = w;
	m[3] = h;
	m[4] = sx;
	m[5] = sy;
}

void ws_text(int win, int x, int y, int font, int color, char *s, int n)
{
	int *m;

	if (n <= 0)
		return;
	if (n > 250)
		n = 250;
	m = begin(WS_TEXT, win, 8 + n);
	m[0] = x;
	m[1] = y;
	m[2] = font;
	m[3] = color;
	memcpy((char *)(m + 4), s, n);
}

/* In bands that fit a message. */
void ws_bits(int win, int x, int y, int w, int h, unsigned char *p)
{
	int *m, k, n;

	while (h > 0) {
		k = 1300 / w;
		if (k > h)
			k = h;
		n = k * w;
		m = begin(WS_BITS, win, 8 + n);
		m[0] = x;
		m[1] = y;
		m[2] = w;
		m[3] = k;
		memcpy((char *)(m + 4), (char *)p, n);
		p += n;
		y += k;
		h -= k;
	}
}

/* NeXT's edge: light from the top left, or with `down' pressed in. */
void ws_bevel(int win, int x, int y, int w, int h, int down)
{
	ws_fill(win, x, y, w, 1, down ? C_BLACK : C_WHITE);
	ws_fill(win, x, y, 1, h, down ? C_BLACK : C_WHITE);
	ws_fill(win, x, y + h - 1, w, 1, down ? C_WHITE : C_BLACK);
	ws_fill(win, x + w - 1, y, 1, h, down ? C_WHITE : C_BLACK);
	if (!down) {
		ws_fill(win, x + 1, y + h - 2, w - 2, 1, C_DARK);
		ws_fill(win, x + w - 2, y + 1, 1, h - 2, C_DARK);
	}
}

int ws_textw(int font, char *s, int n)
{
	int w = 0;

	if (font == F_TERM)
		return n * 8;
	while (n-- > 0) {
		if (*s >= ' ' && *s < 127)
			w += ws_width[F_ISBOLD(font)][*s - ' '];
		s++;
	}
	return w;
}

/* A whole message at in[used]? */
int ws_pending(void)
{
	int left = nin - used;

	return left >= WS_HEAD && left >= *(int *)&in[used];
}

int ws_next(struct ws_event *e)
{
	int n, *m;

	if (!ws_pending())
		ws_flush();
	while (!ws_pending()) {
		if (used > 0) {
			nin -= used;
			memmove(in, &in[used], nin);
			used = 0;
		}
		n = read(ws_fd, &in[nin], WS_MAX - nin);
		if (n <= 0)
			return 0;
		nin += n;
	}
	m = (int *)&in[used];
	used += m[0];
	e->what = m[1];
	e->win = m[2];
	e->n = m[0] - WS_HEAD;
	e->s = (char *)(m + 3);
	memcpy((char *)e->a, e->s, e->n < 8 ? e->n : 8);
	return 1;
}
