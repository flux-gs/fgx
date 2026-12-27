/* card.h -- the A2FPGA card's picture, for programs.
 *
 * FGX-Provenance: none.  Original FGX code; the registers are the card's
 * (a2fpga/boards/a2n20v2-GS/docs/GS_EXTENSIONS.md).
 *
 * card_open() takes the screen from the console and card_close() gives it
 * back, with the palette, xterm's 256 colors, if card_palette() changed it.
 * The kernel does not put the palette back for a program killed outright
 * (SIGKILL): one that needs no colors of its own should leave it alone.
 */
#define CARD_640	0x88		/* card_mode(): 640x360 */
#define CARD_1280	0x8F		/* 1280x720 */
#define CARD_PAGE1	0x20		/* with either: show page 1 */
#define CARD_DRAW1	0x10		/* draw on it */

/* Register file indexes. */
#define CR_CURSORCTL	0x0102
#define CR_CELL		0x0104
#define CR_PALETTE	0x0200
#define CR_FILL		0x010B
#define CR_TEXTOVER	0x010D
#define CR_POINTER	0x0120
#define CR_TARGET	0x0130
#define CR_PLACES	0x0131		/* where the movable page begins, in 32K: to read,
					 * and to write */
#define CR_PROBE	0x0134		/* across and down, of 1280x720: which sprite is there? */
#define CR_HITS		0x0138		/* how many pairs met; the sprite at the probe, its group */
#define CR_SCROLLS	0x0140
#define CR_LAYERS	0x0148
#define CR_SPRITES	0x0149
#define CR_COLORS	0x0600		/* CB_TABLE's 256 */
#define CR_SHAPES	0x0800
#define CR_TABLE	0x3000
#define CR_PAIRS	0x3800

#define CS_GROUP(n)	((n) << 5)	/* in a sprite's byte 6: 1 to 3, or 0 for none */

/* card_target(): what card_stream() writes. */
#define CT_PAGE		0
#define CT_TILES	1
#define CT_MAPA		2
#define CT_MAPB		3
#define CT_MOVABLE	8

#define CF_PLAIN	0x05		/* card_text(): on the background color */
#define CF_CLEAR	0x07		/* on the picture */

#define CB_FILL		0xC1		/* card_blit(), on page 0 */
#define CB_COPY		0xC2
#define CB_COPYKEY	0xC3		/* but for pixels of color c */
#define CB_TABLE	0xC4		/* by CR_COLORS: byte b becomes the b-th */
#define CB_FROM1	0x10		/* or with these: from page 1, */
#define CB_TO1		0x20		/* to page 1 */
#define CB_MOVABLE	0x8000		/* in a y: that row of the movable page, which has
					 * 819 (1,024 at 640x360); $0012 bit 6 says that
					 * the card has one */

#define RGB(r, g, b)	(16 + 36 * (r) + 6 * (g) + (b))	/* each 0 to 5 */
#define GRAY(n)		(232 + (n))			/* 0 to 23 */

extern unsigned char card_buf[4096];	/* what the calls below send */

int  card_rd(int port);			/* $C0B0 + port */
void card_wr(int port, int v);
void card_regs(int index, int n);	/* card_buf to register file */
void card_reg(int index, int v);
int  card_get(int index);
void card_stream(long at, int n);	/* card_buf to the stream's target */
int  card_load(int fd, long at, long n);	/* a file's bytes, ditto; 0 or -1 */
int  card_show(char *file);		/* a show's file opened to read, or -1 with the reason said */
void card_loaded(void);			/* its memory back */
void card_even(int fd);			/* the file to a multiple of 1,024 */
void card_target(int t);
void card_blit(int op, int dx, int dy, int w, int h, int sx, int sy, int c);
void card_letters(int op, int x, int y, int h, int sy, int c, unsigned char *s, int n);
void card_fill(int x, int y, int w, int h, int c);
void card_palette(int own);		/* card_buf's 256 GB, R; or xterm's */
void card_wait(void);			/* the blitter and the queue are done */
void card_vblank(void);			/* the next one has begun */
int  card_hits(void);			/* pairs of sprites of different groups that met in the
					 * frame before it, at most 128, in card_buf: the one
					 * in front, the one behind.  $0012 bit 7 */
unsigned card_blank(void);		/* so too, but others may run meanwhile */
void card_text(int col, int row, int fg, int bg, int flags, char *s);
void card_bar(int row, int fg, int bg, long done, long total);
void card_textover(void);		/* show the text page, all clear */
void card_pointer(int x, int y, int ctl);
int  card_here(void);			/* 0, or -1 with no card */
int  card_lock(char *name);		/* 0, -1 if another has it */
void card_unlock(char *name);
int  card_open(char *name);
void card_mode(int mode);
int  card_lost(void);			/* the Desk Manager or another console took the
					 * screen: all is to be drawn again */
extern int card_off;			/* nothing is written to the card */
void card_close(void);
int  card_key(void);			/* a key, or -1 */
