/* SPDX-License-Identifier: BSD-2-Clause
 * SPDX-FileCopyrightText: Copyright (c) 2026 flux and the FGX contributors
 *
 * FGX-Provenance: FGX-original
 *   ntpplay's file selector, included by ntpplay.c: the folders and songs of a
 *   folder, and what the song under the bar is.
 */
#define SEL_ALL		0		/* sel_kind: play them all */
#define SEL_UP		1		/* the folder above */
#define SEL_DIR		2
#define SEL_SONG	3
#define SEL_W		38		/* width of the list */
#define SEL_Y		4		/* its first row */

#define K_UP		256
#define K_DOWN		257
#define K_LEFT		258
#define K_RIGHT		259
#define K_PGUP		260
#define K_PGDN		261
#define K_ESC		262

static char sel_dir[256];		/* the folder shown */
static char *sel_name[MAX_SONGS + 2];
static char sel_kind[MAX_SONGS + 2];
static int sel_n, sel_cur, sel_top, sel_songs;
static int sel_more;			/* there were more than fit */

/* One key, arrows and page keys decoded; -1 when there is none.  An Esc with
 * nothing after it is the key itself. */
static int sel_key(void)
{
	int k, i;

	k = getkey();
	if (k != 27)
		return k;
	for (i = 0; i < 6 && (k = getkey()) < 0; i++)
		eng_wait_irq();
	if (k != '[' && k != 'O')
		return K_ESC;
	for (i = 0; i < 6 && (k = getkey()) < 0; i++)
		eng_wait_irq();
	switch (k) {
	case 'A':
		return K_UP;
	case 'B':
		return K_DOWN;
	case 'C':
		return K_RIGHT;
	case 'D':
		return K_LEFT;
	case '5':
	case '6':
		getkey();			/* the ~ */
		return k == '5' ? K_PGUP : K_PGDN;
	}
	return -1;
}

static void sel_add(int kind, char *name)
{
	char *p;

	if (sel_n >= MAX_SONGS + 2 || (p = malloc(strlen(name) + 1)) == NULL) {
		sel_more = 1;
		return;
	}
	strcpy(p, name);
	sel_name[sel_n] = p;
	sel_kind[sel_n++] = kind;
	if (kind == SEL_SONG)
		sel_songs++;
}

/* dir/name in p, which holds 256; 0 when that is too long */
static int sel_path(char *p, char *dir, char *name)
{
	int l;

	l = strlen(dir);
	if (l + strlen(name) + 2 > 256)
		return 0;
	strcpy(p, dir);
	if (l > 0 && p[l - 1] != '/')
		p[l++] = '/';
	strcpy(p + l, name);
	return 1;
}

/* Read the folder: 0 when it cannot be. */
static int sel_read(void)
{
	static char path[256];
	struct direct *e;
	struct stat sb;
	DIR *d;
	char *p;
	int i, j, k;

	if (stat(sel_dir, &sb) < 0 || (sb.st_mode & S_IFMT) != S_IFDIR ||
	    (d = opendir(sel_dir)) == NULL)
		return 0;
	while (sel_n > 0)
		free(sel_name[--sel_n]);
	sel_songs = sel_cur = sel_top = sel_more = 0;
	while ((e = readdir(d)) != NULL) {
		if (e->d_name[0] == '.')
			continue;
		if (is_ntp(e->d_name))
			sel_add(SEL_SONG, e->d_name);
		else if (sel_path(path, sel_dir, e->d_name) &&
		    stat(path, &sb) == 0 && (sb.st_mode & S_IFMT) == S_IFDIR)
			sel_add(SEL_DIR, e->d_name);
	}
	closedir(d);
	if (strcmp(sel_dir, "/") != 0)
		sel_add(SEL_UP, "..");
	if (sel_songs > 0)
		sel_add(SEL_ALL, "Play all");
	for (i = 1; i < sel_n; i++) {		/* by kind, then by name */
		p = sel_name[i];
		k = sel_kind[i];
		for (j = i; j > 0 && (sel_kind[j - 1] > k ||
		    (sel_kind[j - 1] == k && strcasecmp(sel_name[j - 1], p) > 0));
		    j--) {
			sel_name[j] = sel_name[j - 1];
			sel_kind[j] = sel_kind[j - 1];
		}
		sel_name[j] = p;
		sel_kind[j] = k;
	}
	return 1;
}

static int sel_page(void)
{
	return ui_rows - SEL_Y - 3;
}

static void sel_line(int i)
{
	int k;

	ui_at(2, SEL_Y + i - sel_top);
	if (i >= sel_n) {
		ui_spaces(SEL_W);
		return;
	}
	k = sel_kind[i];
	if (i == sel_cur)
		ui_bg(24);
	ui_fg(k == SEL_ALL ? 226 : k == SEL_SONG ? 252 : 117);
	ui_put(k == SEL_SONG ? "   " : k == SEL_ALL ? " > " : " + ");
	ui_text(sel_name[i], SEL_W - 3);
	if (i == sel_cur)
		ui_bg(16);
}

static void sel_list(void)
{
	int i;

	for (i = 0; i < sel_page(); i++)
		sel_line(sel_top + i);
}

static void sel_draw(void)
{
	char b[60];

	ui_size_now();
	ui_put(UI_BG);
	ui_put("\033[?25l\033[2J");
	ui_at(0, 0);
	ui_put("\033[0;1m");
	ui_bg(54);
	ui_fg(231);
	ui_put("  ntpplay");
	ui_spaces(ui_cols - 9);
	ui_put(UI_BG);
	ui_at(2, 2);
	ui_fg(45);
	ui_text(sel_dir, ui_cols - 26);
	ui_fg(244);
	sprintf(b, "%d song%s%s", sel_songs, sel_songs == 1 ? "" : "s",
	    sel_more ? ", and more" : "");
	ui_text(b, 22);
	sel_list();
	ui_at(1, ui_rows - 1);
	ui_fg(244);
	ui_text(" up/down   space, - page   Return open or play   left folder above   q quit",
	    ui_cols - 3);
	ui_flush();
}

/* The bar at i: two lines, or the list when it has to move. */
static void sel_go(int i)
{
	int was;

	if (i >= sel_n)
		i = sel_n - 1;
	if (i < 0)
		i = 0;
	was = sel_cur;
	sel_cur = i;
	if (i < sel_top || i >= sel_top + sel_page()) {
		sel_top = i < sel_top ? i : i - sel_page() + 1;
		if (was - i > 1 || i - was > 1)		/* a jump: mid-screen */
			sel_top = i - sel_page() / 2;
		if (sel_top > sel_n - sel_page())
			sel_top = sel_n - sel_page();
		if (sel_top < 0)
			sel_top = 0;
		sel_list();
	} else if (was != i) {
		sel_line(was);
		sel_line(i);
	}
	ui_flush();
}

static void sel_info(int show)
{
	static char path[256];
	static unsigned char h[266];
	struct stat sb;
	char b[48];
	FILE *f;
	int x, w, i, n;

	x = SEL_W + 4;
	w = ui_cols - x - 11;
	if (w > 60)
		w = 60;
	n = 0;
	if (show && sel_kind[sel_cur] == SEL_SONG &&
	    sel_path(path, sel_dir, sel_name[sel_cur]) &&
	    stat(path, &sb) == 0 && (f = fopen(path, "r")) != NULL) {
		n = fread(h, 1, 10, f);
		if (n == 10 && h[4] == 2)
			n += fread(h + 10, 1, h[9], f);
		fclose(f);
	}
	if (n < 10 || memcmp(h, "nfc!", 4) != 0 || h[4] != 2) {
		for (i = 0; i < 5; i++) {
			ui_at(x, SEL_Y + i);
			if (i == 0 && n > 0) {
				ui_fg(214);
				ui_text("not a song ntpplay can play", w + 9);
			} else
				ui_spaces(w + 9);
		}
		ui_flush();
		return;
	}
	h[n] = 0;
	ui_label(x, SEL_Y, "Title", (char *)h + 10, w);
	sprintf(b, "%d", h[5]);
	ui_label(x, SEL_Y + 1, "Tracks", b, w);
	sprintf(b, "%d", h[6]);
	ui_label(x, SEL_Y + 2, "Sounds", b, w);
	sprintf(b, "%d patterns, %d positions", h[7], h[8]);
	ui_label(x, SEL_Y + 3, "Length", b, w);
	sprintf(b, "%ldK", (long)(sb.st_size + 1023) / 1024);
	ui_label(x, SEL_Y + 4, "Size", b, w);
	ui_flush();
}

/* Into the folder below, or above; what cannot be read is not entered. */
static void sel_enter(char *name)
{
	static char was[256], from[64];
	char *p;
	int i;

	strcpy(was, sel_dir);
	from[0] = 0;
	if (name != NULL) {
		if (!sel_path(sel_dir, was, name))
			strcpy(sel_dir, was);
	} else {
		i = strlen(sel_dir);
		while (i > 1 && sel_dir[i - 1] == '/')
			sel_dir[--i] = 0;
		p = ui_base(sel_dir);
		strncpy(from, p, sizeof(from) - 1);
		if (p == sel_dir)		/* a name alone: relative */
			strcpy(sel_dir, *p == '/' ? "/" : ".");
		else if (p == sel_dir + 1)
			sel_dir[1] = 0;
		else
			p[-1] = 0;
	}
	if (!sel_read())
		strcpy(sel_dir, was);
	for (i = 0; i < sel_n; i++)
		if (from[0] && strcmp(sel_name[i], from) == 0)
			sel_cur = i;
	if (sel_cur >= sel_page())
		sel_top = sel_cur - sel_page() / 2;
	sel_draw();
}

/* The songs of the list, from the one under the bar. */
static void sel_play(void)
{
	int i, first;

	nsongs = 0;
	first = 0;
	for (i = 0; i < sel_n; i++)
		if (sel_kind[i] == SEL_SONG) {
			if (i == sel_cur)
				first = nsongs;
			songs[nsongs++] = sel_name[i];
		}
	song_dir = sel_dir;
	first = jukebox(first);
	for (i = 0; i < sel_n; i++)		/* the bar on the last one */
		if (sel_kind[i] == SEL_SONG && first-- == 0)
			sel_cur = i;
	ui_size_now();
	if (sel_cur < sel_top || sel_cur >= sel_top + sel_page())
		sel_top = sel_cur > sel_page() / 2 ? sel_cur - sel_page() / 2 : 0;
}

static void select_songs(void)
{
	int k, i, idle;

	ui_size_now();
	sel_draw();
	idle = 0;
	while (!g_quit) {
		if (g_stop) {
			suspend();
			sel_draw();
			idle = 0;
		}
		k = sel_key();
		if (k < 0) {
			if (idle < 100 && ++idle == 15)
				sel_info(1);
			if (idle == 100 && ui_resized())
				sel_draw();
			if (idle == 100)
				idle = 40;
			eng_wait_irq();
			continue;
		}
		if (idle >= 15)
			sel_info(0);
		idle = 0;
		switch (k) {
		case 'q':
		case 'Q':
		case K_ESC:
			return;
		case K_UP:
			sel_go(sel_cur - 1);
			break;
		case K_DOWN:
			sel_go(sel_cur + 1);
			break;
		case K_PGUP:
		case '-':
			sel_go(sel_cur - sel_page());
			break;
		case K_PGDN:
		case ' ':
			sel_go(sel_cur + sel_page());
			break;
		case K_LEFT:
		case 8:
		case 127:
			sel_enter(NULL);
			break;
		case K_RIGHT:
		case '\r':
		case '\n':
			if (sel_n == 0)
				break;
			i = sel_kind[sel_cur];
			if (i == SEL_UP)
				sel_enter(NULL);
			else if (i == SEL_DIR)
				sel_enter(sel_name[sel_cur]);
			else {
				sel_play();
				if (!g_quit)
					sel_draw();
			}
			break;
		default:			/* the next name with that letter */
			for (i = 1; i <= sel_n; i++) {
				idle = (sel_cur + i) % sel_n;
				if (sel_kind[idle] >= SEL_DIR &&
				    toupper(sel_name[idle][0]) == toupper(k)) {
					sel_go(idle);
					break;
				}
			}
			idle = 0;
		}
	}
}
