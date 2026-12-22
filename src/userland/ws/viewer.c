/* viewer -- the files here, in columns: a directory chosen in one is listed in
 * the next.  A double click opens a file: a program in a terminal, anything
 * else in vi.
 *
 * FGX-Provenance: none.  Original FGX code.
 */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <fcntl.h>
#include <signal.h>
#include <time.h>
#include <unistd.h>
#include <sys/types.h>
#include <sys/dir.h>
#include <sys/stat.h>
#include <sys/wait.h>
#include "ws.h"

#define COLS	4
#define WIDE	164			/* a column, with its edge */
#define TOP	40
#define LINE	17
#define MAXF	220			/* files listed of a directory */
#define W	(COLS * WIDE + 8)
#define H	(TOP + lines * LINE + 26 + 30)
#define ARROWS	(TOP + lines * LINE + 4)
#define TERM	"/usr/fgx/bin/term"

struct file {
	char dir;
	char name[27];
};

struct col {
	int n;				/* files; -1: no column */
	int top, sel;
	struct file *f;
} col[COLS];

char path[1024];				/* of the first column */
int win, lines = 18;

int order(a, b)
struct file *a, *b;
{
	return strcmp(a->name, b->name);
}

/* The path of column c, or with sel of what is chosen in it. */
char *where(c, sel)
int c, sel;
{
	static char s[400];
	int i;

	strcpy(s, path);
	for (i = 0; i < c + sel; i++) {
		if (strcmp(s, "/") != 0)
			strcat(s, "/");
		strcat(s, col[i].f[col[i].sel].name);
	}
	return s;
}

void list(c)
int c;
{
	struct col *p = &col[c];
	struct direct *d;
	struct stat st;
	char s[440], *dir;
	DIR *dp;
	int i;

	for (i = c; i < COLS; i++)
		col[i].n = -1;
	p->n = p->top = 0;
	p->sel = -1;
	dir = where(c, 0);
	if ((dp = opendir(dir)) == 0)
		return;
	while ((d = readdir(dp)) != 0 && p->n < MAXF) {
		if (d->d_name[0] == '.')
			continue;
		sprintf(s, "%s/%s", strcmp(dir, "/") ? dir : "", d->d_name);
		p->f[p->n].dir = stat(s, &st) == 0 && (st.st_mode & S_IFMT) == S_IFDIR;
		strncpy(p->f[p->n].name, d->d_name, 26);
		p->f[p->n].name[26] = 0;
		p->n++;
	}
	closedir(dp);
	qsort((char *)p->f, p->n, sizeof p->f[0], order);
}

void arrow(x, y, up)
int x, y, up;
{
	int i;

	ws_fill(win, x, y, WIDE / 2 - 4, 18, C_LIGHT);
	ws_bevel(win, x, y, WIDE / 2 - 4, 18, 0);
	for (i = 0; i < 5; i++)
		ws_fill(win, x + WIDE / 4 - 2 - i, y + (up ? 6 + i : 11 - i), 2 * i + 1, 1, C_BLACK);
}

void drawline(c, r)
int c, r;
{
	struct col *p = &col[c];
	struct file *f;
	int x = 6 + c * WIDE, y = TOP + r * LINE, n, i = p->top + r, on;

	on = p->n > i && i == p->sel;
	ws_fill(win, x, y, WIDE - 6, LINE, on ? C_LIGHT : C_WHITE);
	if (i >= p->n)
		return;
	f = &p->f[i];
	for (n = strlen(f->name); ws_textw(F_UI, f->name, n) > WIDE - 30; n--)
		;
	ws_text(win, x + 5, y + 1, on ? F_UIG : F_UI, 0, f->name, n);
	if (f->dir)
		ws_text(win, x + WIDE - 18, y + 1, on ? F_UIG : F_UI, 0, ">", 1);
}

void drawcol(c)
int c;
{
	int r;

	for (r = 0; r < lines; r++)
		drawline(c, r);
}

/* The path at the top, and at the foot what is known of the file chosen. */
void drawtext()
{
	struct stat st;
	struct tm *tm;
	char s[80], *p;
	int c, n;

	for (c = 0; c < COLS - 1 && col[c + 1].n >= 0; c++)
		;
	p = where(c, col[c].sel >= 0);
	ws_fill(win, 92, 8, W - 100, 22, C_LIGHT);
	n = strlen(p);
	while (ws_textw(F_BOLDG, p, n) > W - 110) {
		p++;
		n--;
	}
	ws_text(win, 94, 11, F_BOLDG, 0, p, n);
	ws_fill(win, 6, H - 24, W - 12, 20, C_LIGHT);
	if (col[c].sel < 0 || stat(where(c, 1), &st) < 0)
		sprintf(s, "%d %s", col[c].n, col[c].n == 1 ? "file" : "files");
	else {
		tm = localtime(&st.st_mtime);
		sprintf(s, "%ld bytes, changed %d/%d/%d", (long)st.st_size, tm->tm_mon + 1,
		    tm->tm_mday, tm->tm_year + 1900);
	}
	ws_text(win, 10, H - 23, F_UIG, 0, s, strlen(s));
}

void draw(e)
struct ws_event *e;
{
	int c;

	ws_clip(win, e->a[0], e->a[1], e->a[2], e->a[3]);
	ws_fill(win, 8, 8, 76, 22, C_LIGHT);
	ws_bevel(win, 8, 8, 76, 22, 0);
	ws_text(win, 24, 11, F_UIG, 0, "Parent", 6);
	for (c = 0; c < COLS; c++)
		if (e->a[0] < (c + 1) * WIDE + 8 && e->a[0] + e->a[2] > c * WIDE) {
			ws_bevel(win, 4 + c * WIDE, TOP - 2, WIDE - 2, lines * LINE + 4, 1);
			drawcol(c);
			arrow(5 + c * WIDE, ARROWS, 1);
			arrow(5 + c * WIDE + WIDE / 2 - 2, ARROWS, 0);
		}
	drawtext();
	ws_clip(win, 0, 0, W, H);
}

void run(title, a, b)
char *title, *a, *b;
{
	if (fork() == 0) {
		execl(TERM, "term", "-T", title, "-e", a, b, (char *)0);
		_exit(1);
	}
}

void open1(c)
int c;
{
	char *p = where(c, 1), *name = col[c].f[col[c].sel].name;
	struct stat st;

	/* not access(2): to root, any file is one to run */
	if (stat(p, &st) == 0 && (st.st_mode & 0111))
		run(name, p, (char *)0);
	else
		run(name, "vi", p);
}

void pick(c, r, clicks)
int c, r, clicks;
{
	struct col *p = &col[c], keep;
	int i = p->top + r, old = p->sel;

	if (i >= p->n)
		return;
	p->sel = i;
	if (clicks == 2 && !p->f[i].dir) {
		open1(c);
		return;
	}
	if (old >= p->top && old < p->top + lines)
		drawline(c, old - p->top);
	drawline(c, r);
	if (p->f[i].dir && c == COLS - 1) {	/* no room: all move left */
		strcpy(path, where(1, 0));
		keep = col[0];
		for (i = 0; i < COLS - 1; i++)
			col[i] = col[i + 1];
		col[c] = keep;
		c--;
		for (i = 0; i <= c; i++)
			drawcol(i);
		p = &col[c];
		i = p->sel;
	}
	ws_flush();
	if (p->f[p->sel].dir)
		list(c + 1);
	else
		for (i = c + 1; i < COLS; i++)
			col[i].n = -1;
	for (i = c + 1; i < COLS; i++)
		drawcol(i);
	drawtext();
}

/* The first column becomes the second; its directory's own goes before it. */
void parent()
{
	struct col keep;
	char *s = strrchr(path, '/'), name[40];
	int i;

	if (strcmp(path, "/") == 0)
		return;
	strncpy(name, s + 1, 39);
	name[39] = 0;
	if (s == path)
		s++;
	*s = 0;
	keep = col[COLS - 1];
	for (i = COLS - 1; i > 0; i--)
		col[i] = col[i - 1];
	col[0] = keep;
	{
		int n[COLS];

		for (i = 1; i < COLS; i++)
			n[i] = col[i].n;
		list(0);
		for (i = 1; i < COLS; i++)
			col[i].n = n[i];
	}
	for (i = 0; i < col[0].n; i++)
		if (strncmp(col[0].f[i].name, name, 26) == 0)
			col[0].sel = i;
	if (col[0].sel < 0)
		for (i = 1; i < COLS; i++)
			col[i].n = -1;
	else if (col[0].sel >= lines)
		col[0].top = col[0].sel - lines / 2;
	for (i = 0; i < COLS; i++)
		drawcol(i);
	drawtext();
}

void press(x, y, clicks)
int x, y, clicks;
{
	int c = (x - 4) / WIDE, r;
	struct col *p;

	if (y < TOP - 2) {
		if (x >= 8 && x < 84)
			parent();
		return;
	}
	if (x < 4 || c >= COLS || col[c].n < 0)
		return;
	p = &col[c];
	if (y >= TOP && y < TOP + lines * LINE)
		pick(c, (y - TOP) / LINE, clicks);
	else if (y >= ARROWS && y < ARROWS + 18) {
		r = p->top;
		if ((x - 4) % WIDE < WIDE / 2)
			r -= lines - 1;
		else
			r += lines - 1;
		if (r > p->n - lines)
			r = p->n - lines;
		if (r < 0)
			r = 0;
		if (r != p->top) {
			p->top = r;
			drawcol(c);
		}
	}
}

int main(argc, argv)
int argc;
char **argv;
{
	struct ws_event e;
	int i, st;

	if (argc > 1)
		strncpy(path, argv[1], 255);
	else if (getwd(path) == 0)
		strcpy(path, "/");
	if (ws_connect() < 0) {
		fprintf(stderr, "viewer: no window server; start workspace\n");
		return 1;
	}
	signal(SIGPIPE, SIG_IGN);
	for (i = 0; i < COLS; i++)
		if ((col[i].f = (struct file *)malloc(MAXF * sizeof(struct file))) == 0)
			return 1;
	list(0);
	ws_menu("0 Files\n0 Go\n1hHome\n1rRoot\n1uParent\n0oOpen\n0xClose\n");
	win = ws_open(-1, -1, W, H, WF_GRAY | WF_SIZE, "Files");
	while (ws_next(&e)) {
		while (waitpid(-1, &st, WNOHANG) > 0)
			;
		switch (e.what) {
		case WE_EXPOSE:
			draw(&e);
			break;
		case WE_DOWN:
			press(e.a[0], e.a[1], e.a[2]);
			break;
		case WE_SIZE:			/* so many lines; as wide as ever */
			lines = (e.a[1] - TOP - 56) / LINE;
			if (lines < 5)
				lines = 5;
			ws_req(WS_SIZE, win, 2, W, H, 0, 0, 0);
			for (i = 0; i < COLS; i++)
				if (col[i].n >= 0 && col[i].top > col[i].n - lines)
					col[i].top = col[i].n > lines ? col[i].n - lines : 0;
			break;
		case WE_CLOSE:
			return 0;
		case WE_MENU:
			switch (e.a[0]) {
			case 'x':
				return 0;
			case 'u':
				parent();
				break;
			case 'o':
				for (i = 0; i < COLS - 1 && col[i + 1].n >= 0; i++)
					;
				if (col[i].sel >= 0 && !col[i].f[col[i].sel].dir)
					open1(i);
				break;
			case 'h': case 'r':
				strcpy(path, e.a[0] == 'r' || getenv("HOME") == 0 ? "/" : getenv("HOME"));
				list(0);
				for (i = 0; i < COLS; i++)
					drawcol(i);
				drawtext();
				break;
			}
			break;
		}
	}
	return 0;
}
