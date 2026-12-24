/* SPDX-License-Identifier: BSD-2-Clause
 * SPDX-FileCopyrightText: Copyright (c) 2026 flux and the FGX contributors
 *
 * FGX-Provenance: FGX-original
 *   ntpplay's screen, included by ntpplay.c: the song's details, a meter for
 *   every channel and a bar for every pitch.  Drawn with ANSI sequences and
 *   xterm's 256 colors, so it is the same on the A2FPGA card's 160x45 console,
 *   on the 80-column ones and over telnet; the size decides what fits.
 *
 *   Only what changed is sent: the music takes a third of the machine and
 *   more, and all of it is interrupts.
 */
#define UI_BG		"\033[0m\033[48;5;16m"
#define UI_NBAR		60		/* pitches: five octaves */
#define UI_MAXH		20
#define UI_VU		32

static int ui_on;			/* the screen is ours */
static int ui_cols, ui_rows, ui_big;
static int ui_song, ui_songs;		/* place in the jukebox's list, from 1 */
static char *ui_file;
static char *song_dir;			/* the selector's folder, when it is used */
static long ui_size, ui_strm;		/* bytes of samples; of those, streamed */
static char ui_names[MAX_INS * 23];	/* instrument names, 22 characters each */
static char ui_out[1024];
static int ui_nout;
static int ui_h, ui_vy, ui_vx, ui_bw;	/* the bars: height, bottom row, left, width */
static int ui_cy, ui_cn, ui_vuw;	/* channels: first row, count, meter width */
static int ui_iy, ui_ix, ui_in, ui_irows;	/* instruments */
static int ui_py;			/* progress row */
static int ui_barv[UI_NBAR];		/* a bar's height, as drawn */
static int ui_want[UI_NBAR];		/* and where it is going */
static int ui_vu[MAX_TRACKS], ui_vud[MAX_TRACKS];
static int ui_lit[MAX_INS];		/* frames an instrument's name stays lit */
static int ui_sec, ui_pos, ui_prog, ui_volume;

/* bottom to top */
static int ui_ramp[UI_MAXH] = {
	21, 27, 33, 39, 45, 51, 50, 49, 48, 47, 46, 82, 118, 154, 190,
	226, 220, 214, 208, 196
};

static void ui_flush(void)
{
	if (ui_nout > 0)
		write(1, ui_out, ui_nout);
	ui_nout = 0;
}

static void ui_put(char *s)
{
	while (*s) {
		if (ui_nout >= (int)sizeof(ui_out))
			ui_flush();
		ui_out[ui_nout++] = *s++;
	}
}

static void ui_num(int n)
{
	char b[8];

	sprintf(b, "%d", n);
	ui_put(b);
}

static void ui_at(int x, int y)
{
	ui_put("\033[");
	ui_num(y + 1);
	ui_put(";");
	ui_num(x + 1);
	ui_put("H");
}

static void ui_fg(int c)
{
	ui_put("\033[38;5;");
	ui_num(c);
	ui_put("m");
}

static void ui_bg(int c)
{
	ui_put("\033[48;5;");
	ui_num(c);
	ui_put("m");
}

static void ui_spaces(int n)
{
	while (n-- > 0)
		ui_put(" ");
}

/* s in exactly w cells; what is not printable is a space */
static void ui_text(char *s, int w)
{
	char b[2];

	b[1] = 0;
	while (w > 0 && *s) {
		b[0] = (*s >= ' ' && *s <= '~') ? *s : ' ';
		ui_put(b);
		s++;
		w--;
	}
	ui_spaces(w);
}

static void ui_label(int x, int y, char *l, char *s, int w)
{
	ui_at(x, y);
	ui_fg(244);
	ui_text(l, 9);
	ui_fg(255);
	ui_text(s, w);
}

static void ui_title(int x, int y, int w, char *s)
{
	ui_at(x, y);
	ui_fg(45);
	ui_put(s);
	ui_fg(238);
	ui_put(" \033(0");
	for (w -= strlen(s) + 1; w > 0; w--)
		ui_put("q");
	ui_put("\033(B");
}

static char *ui_base(char *p)
{
	char *q;

	for (q = p; *p; p++)
		if (*p == '/' && p[1])
			q = p + 1;
	return q;
}

static void ui_header(char *state)
{
	char b[40];

	ui_at(0, 0);
	ui_put("\033[0;1m");
	ui_bg(54);
	ui_fg(231);
	ui_put("  ");
	ui_text(namelen ? (char *)namebuf : ui_base(ui_file), ui_cols - 34);
	b[0] = 0;
	if (ui_songs > 1)
		sprintf(b, "song %d of %d", ui_song, ui_songs);
	ui_fg(219);
	ui_text(b, 18);
	ui_fg(226);
	ui_text(state, 14);
	ui_put(UI_BG);
}

/* The name of a note: 1 is the lowest C. */
static void ui_note(int n)
{
	char b[4];

	n--;
	b[0] = "CCDDEFFGGAAB"[n % 12];
	b[1] = "-#-#--#-#-#-"[n % 12];
	b[2] = '0' + n / 12;
	b[3] = 0;
	ui_put(b);
}

static void ui_insname(int k, int lit)
{
	ui_at(ui_ix + (k / ui_irows) * 27, ui_iy + k % ui_irows);
	if (lit) {
		ui_bg(24);
		ui_fg(229);
	} else
		ui_fg(ins_len_lo[k] || ins_len_hi[k] ? 250 : 242);
	ui_text(ui_names + k * 23, 25);
	if (lit)
		ui_bg(16);
}

static void ui_size_now(void)
{
	struct winsize ws;

	ui_cols = 80;
	ui_rows = 24;
	if (ioctl(1, TIOCGWINSZ, &ws) == 0 && ws.ws_col > 0 && ws.ws_row > 0) {
		ui_cols = ws.ws_col;
		ui_rows = ws.ws_row;
	}
}

static void ui_layout(void)
{
	ui_size_now();
	ui_big = ui_cols >= 132 && ui_rows >= 36;
	ui_cn = ntracks;
	ui_py = ui_rows - 3;
	ui_vy = ui_rows - 5;
	ui_bw = (ui_cols - 2) / UI_NBAR;
	ui_vx = (ui_cols - ui_bw * UI_NBAR) / 2;
	if (ui_big) {
		ui_cy = 9;
		ui_vuw = UI_VU;
		ui_ix = 78;
		ui_iy = 3;
		ui_irows = 21;
		ui_in = ((ui_cols - ui_ix) / 27) * ui_irows;
		if (ui_in > ninstr)
			ui_in = ninstr;
	} else {
		ui_cy = 3;
		ui_vuw = ui_cols - 50;
		if (ui_vuw > UI_VU)
			ui_vuw = UI_VU;
		ui_in = 0;
		if (ui_cn > ui_rows - 12)
			ui_cn = ui_rows - 12;
	}
	ui_h = ui_vy - ui_cy - ui_cn;
	if (ui_big && ui_h > ui_vy - 25)
		ui_h = ui_vy - 25;
	if (ui_h > UI_MAXH)
		ui_h = UI_MAXH;
}

/* The whole screen, but for what ui_frame draws. */
static void ui_draw(void)
{
	char b[80];
	int i;

	ui_layout();
	ui_put(UI_BG);
	ui_put("\033[?25l\033[2J");
	ui_header("playing");
	sprintf(b, "%d tracks, %d instruments, %d patterns, %d positions",
	    ntracks, ninstr, npat, norder);
	if (ui_big) {
		ui_title(2, 2, 72, "Song");
		ui_label(3, 3, "Title", (char *)namebuf, 60);
		ui_label(3, 4, "File", ui_file, 60);
		ui_label(3, 5, "Made of", b, 60);
		sprintf(b, "%ldK, %ldK of it streamed from memory",
		    (ui_size + 1023) / 1024, (ui_strm + 1023) / 1024);
		ui_label(3, 6, "Samples", b, 60);
		ui_title(2, 8, 72, "Channels");
		ui_title(ui_ix, 2, ui_cols - ui_ix - 2, "Instruments");
		for (i = 0; i < ui_in; i++)
			ui_insname(i, 0);
	} else {
		ui_at(1, 1);
		ui_fg(250);
		ui_text(b, ui_cols - 2);
	}
	for (i = 0; i < ui_cn; i++) {
		ui_at(3, ui_cy + i);
		ui_fg(244);
		sprintf(b, "%2d %c", i + 1, track_chan[i] & 0x10 ? 'R' : 'L');
		ui_put(b);
		ui_at(ui_cols > 100 ? 40 : 40, ui_cy + i);
		ui_bg(235);
		ui_spaces(ui_vuw);
		ui_bg(16);
		ui_vud[i] = 0;
	}
	ui_at(ui_vx, ui_vy + 1);
	ui_fg(240);
	for (i = 0; i < 5; i++) {
		sprintf(b, "C%d", i);
		ui_text(b, 12 * ui_bw);
	}
	ui_at(1, ui_rows - 1);
	ui_fg(244);
	ui_text(ui_songs > 1 ?
	    (song_dir ?
	    " space pause   n next   p previous   left/right volume   q the list" :
	    " space pause   n next   p previous   left/right volume   q quit") :
	    song_dir ? " space pause   left/right volume   q the list" :
	    " space pause   left/right volume   q quit", ui_cols - 3);
	for (i = 0; i < UI_NBAR; i++)
		ui_barv[i] = 0;
	ui_sec = ui_pos = ui_prog = ui_volume = -1;
	ui_flush();
}

/* While a song loads: its name, and nothing of the last one. */
static void ui_loading(void)
{
	ui_layout();
	ui_put(UI_BG);
	ui_put("\033[?25l\033[2J");
	namelen = 0;
	ui_header("loading...");
	ui_flush();
}

static void ui_bars(void)
{
	int b, y, x, on, was, cur, at;

	for (b = 0; b < UI_NBAR; b++) {		/* fall a step, or jump up */
		if (ui_want[b] > 0)
			ui_want[b]--;
	}
	for (y = 0; y < ui_h; y++) {
		cur = -1;
		at = -1;
		for (b = 0; b < UI_NBAR; b++) {
			on = ui_want[b] > y;
			was = ui_barv[b] > y;
			if (on == was)
				continue;
			x = ui_vx + b * ui_bw;
			if (at != x)
				ui_at(x, ui_vy - y);
			if (cur != on) {
				ui_bg(on ? ui_ramp[y * UI_MAXH / ui_h] : 16);
				cur = on;
			}
			ui_spaces(ui_bw);
			at = x + ui_bw;
		}
		if (cur == 1)
			ui_bg(16);
	}
	for (b = 0; b < UI_NBAR; b++)
		ui_barv[b] = ui_want[b];
}

static void ui_raise(int b, int h)
{
	if (b >= 0 && b < UI_NBAR && ui_want[b] < h)
		ui_want[b] = h;
}

static void ui_channel(int t)
{
	int n, v, i, h;

	n = vis_note[t];
	if (n) {
		vis_note[t] = 0;
		v = curr_vol[t] & 0xFF;
		if (v > 64)
			v = 64;
		h = v * ui_h / 64 + 1;
		ui_raise(n - 1, h);
		ui_raise(n - 2, h / 2);
		ui_raise(n, h / 2);
		ui_raise(n - 3, h / 4);
		ui_raise(n + 1, h / 4);
		ui_vu[t] = v * ui_vuw / 64;
		i = vis_ins[t];
		if (t < ui_cn && i >= 0 && i < MAX_INS) {
			ui_at(8, ui_cy + t);
			ui_fg(229);
			ui_note(n);
			ui_fg(117);
			ui_put("  ");
			ui_text(ui_names + i * 23, 26);
		}
		if (i < ui_in) {
			if (ui_lit[i] == 0)
				ui_insname(i, 1);
			ui_lit[i] = 4;
		}
	} else if (ui_vu[t] > 0)
		ui_vu[t] -= (ui_vu[t] + 7) / 8;
	if (t >= ui_cn || ui_vu[t] == ui_vud[t])
		return;
	if (ui_vu[t] > ui_vud[t]) {
		ui_at(40 + ui_vud[t], ui_cy + t);
		h = -1;
		for (i = ui_vud[t]; i < ui_vu[t]; i++) {
			v = i * 6 / ui_vuw;
			if (v != h) {
				ui_bg(v < 3 ? 40 : v < 4 ? 190 : v < 5 ? 214 : 196);
				h = v;
			}
			ui_put(" ");
		}
	} else {
		ui_at(40 + ui_vu[t], ui_cy + t);
		ui_bg(235);
		ui_spaces(ui_vud[t] - ui_vu[t]);
	}
	ui_bg(16);
	ui_vud[t] = ui_vu[t];
}

static void ui_status(void)
{
	char b[48];
	int sec, w, n, pos;

	pos = songpos;			/* the engine's is one past the end when */
	if (pos < 0 || pos >= norder)	/*   the last row is over */
		return;
	sec = (int)((irq_ticks & 0xFFFFL) / 50L);
	if (sec != ui_sec || pos != ui_pos) {
		ui_sec = sec;
		ui_at(2, ui_py);
		ui_fg(231);
		sprintf(b, "%2d:%02d", sec / 60, sec % 60);
		ui_put(b);
		ui_fg(244);
		sprintf(b, "  position %d/%d row %d  ", pos + 1, norder, row);
		ui_text(b, 30);
	}
	w = ui_cols - 64;
	n = (int)((long)(pos + 1) * w / norder);
	if (pos != ui_pos && n != ui_prog) {
		ui_at(38, ui_py);
		ui_bg(62);
		ui_spaces(n);
		ui_bg(236);
		ui_spaces(w - n);
		ui_bg(16);
		ui_prog = n;
	}
	ui_pos = pos;
	if (master_vol != ui_volume) {
		ui_volume = master_vol;
		ui_at(ui_cols - 24, ui_py);
		ui_fg(244);
		sprintf(b, "vol %2d ", ui_volume);
		ui_put(b);
		ui_bg(35);
		ui_spaces(ui_volume);
		ui_bg(236);
		ui_spaces(15 - ui_volume);
		ui_bg(16);
	}
}

/* The terminal has another size than what is drawn. */
static int ui_resized(void)
{
	struct winsize ws;

	return ioctl(1, TIOCGWINSZ, &ws) == 0 && ws.ws_col > 0 &&
	    (ws.ws_col != ui_cols || ws.ws_row != ui_rows);
}

/* One frame, ten a second. */
static void ui_frame(void)
{
	static int last;
	int i;

	if (irq_ticks / 5 == last)
		return;
	last = irq_ticks / 5;
	if (last % 10 == 0 && ui_resized())
		ui_draw();
	for (i = 0; i < ntracks; i++)
		ui_channel(i);
	for (i = 0; i < ui_in; i++)
		if (ui_lit[i] && --ui_lit[i] == 0)
			ui_insname(i, 0);
	ui_bars();
	ui_status();
	ui_flush();
}

static void ui_open(void)
{
	if (ui_on)
		return;
	ui_put("\033[?1049h");
	ui_on = 1;
}

static void ui_close(void)
{
	if (!ui_on)
		return;
	ui_put("\033(B\033[0m\033[?25h\033[?1049l");
	ui_flush();
	ui_on = 0;
}
