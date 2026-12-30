/* ws.h -- the window system: what a program and its server say to each other,
 * and the calls that say it (wslib.c).
 *
 * FGX-Provenance: none.  Original FGX code.
 *
 * A message is an int of its length in bytes, an int of what it is, the window,
 * and its arguments.  Both ends are this machine, so they go as they are.
 */
#define WS_SOCKET	"/tmp/.ws"
#define WS_ART		"/usr/fgx/lib/ws/art"
#define WS_ICONS	(4L + 190 + 6L * 20480)	/* there: the icons, */
#define WS_LOGO		(WS_ICONS + 8L * 48 * 48)	/*   the logo, on light gray, */
#define WS_LOGOW	112
#define WS_LOGOH	48
#define WS_LARGE	(WS_LOGO + WS_LOGOW * WS_LOGOH)	/*   larger, */
#define WS_LARGEW	184
#define WS_LARGEH	76
#define WS_INKS		(WS_LARGE + (long)WS_LARGEW * WS_LARGEH)	/* and its colors: pairs of an */
#define WS_NINK		10			/*   index and what it is to be */
#define WS_MAX		1400		/* the longest message */
#define WS_HEAD		6		/* its length, op and win */

/* Requests.  Coordinates are the window's own. */
#define WS_OPEN		1	/* x y w h flags title; x < 0: the server's choice */
#define WS_CLOSE	2
#define WS_RAISE	3
#define WS_TITLE	4	/* title */
#define WS_FILL		5	/* x y w h color */
#define WS_TEXT		6	/* x y font color string */
#define WS_COPY		7	/* x y w h sx sy */
#define WS_BITS		8	/* x y w h pixels, a byte to each */
#define WS_CLIP		9	/* x y w h: draw only there */
#define WS_MENU		10	/* the program's menus; see ws_menu() */
#define WS_QUIT		11	/* end the session */
#define WS_FAKE		12	/* a hand for tests: what x y, or WE_KEY c */
#define WS_SIZE		13	/* w h: the answer to WE_SIZE, or a wish */
#define WS_CUT		14	/* characters: the server keeps the last */
#define WS_PASTE	15	/* WE_PASTE, please */

/* Events. */
#define WE_EXPOSE	1	/* x y w h: draw this */
#define WE_KEY		2	/* characters */
#define WE_DOWN		3	/* x y clicks */
#define WE_DRAG		4	/* x y */
#define WE_UP		5	/* x y */
#define WE_FOCUS	6	/* 1 or 0 */
#define WE_MENU		7	/* the item's letter */
#define WE_CLOSE	8	/* its close button */
#define WE_MOVE		9	/* WS_FAKE: the pointer alone */
#define WE_SIZE		10	/* w h: pulled to this; WS_SIZE makes it so */
#define WE_PASTE	11	/* what was cut last, in any window */

/* WS_OPEN's flags. */
#define WF_TOP		1	/* stays above the others */
#define WF_BARE		2	/* no frame */
#define WF_GRAY		4	/* light gray, not white */
#define WF_NOKEY	8	/* does not take the keyboard */
#define WF_SIZE		16	/* has a bar at its foot to pull it larger by */

/* Fonts.  All but the terminal's are drawn for one background. */
#define F_TERM		0	/* 8x16; color is the letters' + 256 * the ground's */
#define F_UI		1	/* on white */
#define F_BOLDG		2	/* bold, on gray */
#define F_UIG		3	/* on gray */
#define F_BOLDT		4	/* bold, white on black */
#define F_DIMG		5	/* gray on gray */
#define F_BOLD		6	/* bold, on white */
#define F_STRIP(f)	((f) == 0 ? 0 : 3 + ((f) - 1) / 2)
#define F_X(f)		((f) != 0 && !((f) & 1) ? 623 : 0)
#define F_ISBOLD(f)	(!((f) & 1))

/* Colors, of the console's palette. */
#define C_BLACK		16
#define C_WHITE		231
#define C_LIGHT		248		/* NeXT's light gray, 2/3 */
#define C_DARK		239		/* and dark gray, 1/3 */

#ifndef WS_SERVER
struct ws_event {
	int what, win;
	int a[4];
	int n;				/* WE_KEY, WE_PASTE: characters at s */
	char *s;
};

extern int ws_fd;			/* for a select of one's own */
extern unsigned char ws_width[2][95];	/* plain and bold, from ' ' */

int  ws_connect(void);			/* 0, or -1 with no server */
int  ws_open(int x, int y, int w, int h, int flags, char *title);
void ws_close(int win);
void ws_title(int win, char *title);
void ws_fill(int win, int x, int y, int w, int h, int c);
void ws_text(int win, int x, int y, int font, int color, char *s, int n);
void ws_copy(int win, int x, int y, int w, int h, int sx, int sy);
void ws_bits(int win, int x, int y, int w, int h, unsigned char *p);
void ws_clip(int win, int x, int y, int w, int h);
void ws_menu(char *text);		/* a line an item: depth, letter, label */
void ws_cut(char *s, int n);
void ws_bevel(int win, int x, int y, int w, int h, int down);
int  ws_textw(int font, char *s, int n);
void ws_req(int op, int win, int n, int a, int b, int c, int d, int e);
void ws_flush(void);
int  ws_pending(void);			/* an event is here already */
int  ws_next(struct ws_event *e);	/* waits: 1, or 0 when the server is gone */
#endif
