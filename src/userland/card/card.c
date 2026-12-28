/* card.c -- the A2FPGA card's picture, for programs.  See card.h.
 *
 * FGX-Provenance: none.  Original FGX code.
 *
 * Every access is 8 bits: a 16-bit one would touch the next register too.
 * An index and its data go out with interrupts off, since the Desk Manager's
 * interrupt can write to the card between them.
 */
#include <sys/types.h>
#include <sys/ioctl.h>
#include <sys/time.h>
#include <sgtty.h>
#include <signal.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <errno.h>
#include <fcntl.h>
#include <unistd.h>
#include <fgx.h>
#include "card.h"

unsigned char card_buf[4096];
int card_a, card_v, card_n, card_i, card_o;
int card_off;

#define LOCK	"/tmp/LCK..card"

static int mode, cursor, live, painted;
static struct sgttyb saved;
static int colors[256];			/* the program's own, for card_lost() */

int card_rd(int port)
{
	card_a = port;
	card_v = 0;
	__asm("LDX card_a", "SEP #$20", "LDAL $E0C0B0,X", "STA card_v",
	    "REP #$20");
	return card_v;
}

void card_wr(int port, int v)
{
	if (card_off)
		return;
	card_a = port;
	card_v = v;
	__asm("LDX card_a", "SEP #$20", "LDA card_v", "STAL $E0C0B0,X",
	    "REP #$20");
}

/* 32 bytes at a time with interrupts off, about 100 us. */
void card_regs(int index, int n)
{
	card_o = 0;
	card_i = index;
	while (n > 0 && !card_off) {
		card_n = card_o + (n > 32 ? 32 : n);
		__asm("PHP", "SEI", "SEP #$20",
		    "LDA card_i", "STAL $E0C0B7", "LDA card_i+1",
		    "STAL $E0C0BC", "LDX card_o",
		    "@card_r", "LDA card_buf,X", "STAL $E0C0BD", "INX",
		    "CPX card_n", "BCC @card_r", "PLP", "MX %00");
		card_o += 32;
		card_i += 32;
		n -= 32;
	}
}

void card_reg(int index, int v)
{
	card_buf[0] = v;
	card_regs(index, 1);
}

int card_get(int index)
{
	card_i = index;
	card_v = 0;
	/* As in a2fcon, discard the first reply on a register change.
	 * Each read advances the index. Re-select the same byte before
	 * sampling it, keeping both transactions inside the interrupt guard. */
	__asm("PHP", "SEI", "SEP #$20",
	    "LDA card_i", "STAL $E0C0B7", "LDA card_i+1", "STAL $E0C0BC",
	    "LDAL $E0C0BD",
	    "LDA card_i", "STAL $E0C0B7", "LDA card_i+1", "STAL $E0C0BC",
	    "LDAL $E0C0BD", "STA card_v", "PLP", "MX %00");
	return card_v;
}

void card_stream(long at, int n)
{
	if (card_off)
		return;
	card_wr(3, (int)at & 0xFF);
	card_wr(4, (int)(at >> 8) & 0xFF);
	card_wr(6, (int)(at >> 16) & 0x0F);
	card_n = n;
	__asm("SEP #$20", "LDX #0",
	    "@card_s", "LDA card_buf,X", "STAL $E0C0B2", "INX",
	    "CPX card_n", "BCC @card_s", "REP #$20");
}

/*
 * n bytes of a file, from where it is, to the stream's target.  The whole kilobytes of a
 * file on the card's own SD card go there without the IIgs, if they begin at a multiple of
 * 1,024 of the file (FIOCARD, mmc(4)).  The rest comes through a bank of ours, in pieces as
 * large as an int allows: an SD card that is asked for a little at a time, with something
 * else in between, takes its time for each.
 */
#define PIECE	31744			/* a multiple of 1,024 */
static unsigned long ld_bank;
static int ld_not;			/* there is no such way */
int ld_n, ld_b;				/* not static, for the asm */

static void pointer(long at)
{
	card_wr(3, (int)at & 0xFF);
	card_wr(4, (int)(at >> 8) & 0xFF);
	card_wr(6, (int)(at >> 16) & 0x0F);
}

/* The shows' files are on a disk of their own, which is not always there. */
int card_show(char *file)
{
	int fd;

	if ((fd = open(file, O_RDONLY, 0)) < 0) {
		perror(file);
		if (errno == ENOENT)
			fprintf(stderr, "The shows' pictures and music are on a disk of their own: see shows(5).\n");
	}
	return fd;
}

int card_load(int fd, long at, long n)
{
	struct fiocard fc;
	long here;
	int k, m;

	here = lseek(fd, 0L, 1);
	if (!ld_not && n >= 1024 && ((int)here & 1023) == 0 && ((int)at & 3) == 0) {
		fc.fc_off = here;
		fc.fc_len = n & ~1023L;
		pointer(at);
		if (ioctl(fd, FIOCARD, (char *)&fc) < 0 && errno != EIO)
			ld_not = 1;
		n -= fc.fc_off - here;
		at += fc.fc_off - here;
		if (lseek(fd, fc.fc_off, 0) < 0)
			return -1;
	}
	for (; n > 0; n -= k, at += k) {
		if (n <= sizeof card_buf || (ld_bank == 0 && (ld_bank = (unsigned long)malloc(65536L)) == 0)) {
			k = n > sizeof card_buf ? sizeof card_buf : (int)n;
			if ((k = read(fd, card_buf, k)) <= 0)
				return -1;
			card_stream(at, k);
			continue;
		}
		if ((k = read(fd, (char *)ld_bank, n > PIECE ? PIECE : (int)n)) <= 0)
			return -1;
		pointer(at);
		ld_n = k & ~15;
		ld_b = (int)(ld_bank >> 16);
		if (ld_n)
			__asm("PHB", "LDY ld_n", "SEP #$20", "MX %10", "LDA ld_b", "PHA", "PLB", "LDX #0",
			    "@l_l", "LDA |0,X", "STAL $E0C0B2", "LDA |1,X", "STAL $E0C0B2",
			    "LDA |2,X", "STAL $E0C0B2", "LDA |3,X", "STAL $E0C0B2",
			    "LDA |4,X", "STAL $E0C0B2", "LDA |5,X", "STAL $E0C0B2",
			    "LDA |6,X", "STAL $E0C0B2", "LDA |7,X", "STAL $E0C0B2",
			    "LDA |8,X", "STAL $E0C0B2", "LDA |9,X", "STAL $E0C0B2",
			    "LDA |10,X", "STAL $E0C0B2", "LDA |11,X", "STAL $E0C0B2",
			    "LDA |12,X", "STAL $E0C0B2", "LDA |13,X", "STAL $E0C0B2",
			    "LDA |14,X", "STAL $E0C0B2", "LDA |15,X", "STAL $E0C0B2",
			    "REP #$20", "MX %00", "TXA", "CLC", "ADC #16", "TAX", "TYA", "SEC", "SBC #16",
			    "TAY", "SEP #$20", "MX %10", "BEQ @l_z", "BRL @l_l", "@l_z", "PLB",
			    "REP #$20", "MX %00");
		for (m = ld_n; m < k; m++)
			card_wr(2, ((unsigned char *)ld_bank)[m]);
	}
	return 0;
}

void card_loaded(void)
{
	if (ld_bank)
		free((char *)ld_bank);
	ld_bank = 0;
}

/* On to the file's next multiple of 1,024. */
void card_even(int fd)
{
	lseek(fd, (lseek(fd, 0L, 1) + 1023) & ~1023L, 0);
}

void card_target(int t)
{
	card_reg(CR_TARGET, t);
}

/* The console's own (a2fcon.s, _A2_Setup): the sixteen system colors, the
 * 6x6x6 cube, and the grays 8 + 10n, 4 bits a channel. */
static int system16[16] = {
	0x000, 0xC00, 0x0C0, 0xCC0, 0x00E, 0xC0C, 0x0CC, 0xDDD,
	0x777, 0xF00, 0x0F0, 0xFF0, 0x55F, 0xF0F, 0x0FF, 0xFFF };
static char cube[6] = { 0, 6, 8, 10, 13, 15 };
static char gray[24] = {
	0, 1, 2, 2, 3, 3, 4, 5, 5, 6, 6, 7, 8, 8, 9, 9, 10, 10, 11, 12, 12,
	13, 13, 14 };

void card_palette(int own)
{
	int n, c, *p = (int *)card_buf;

	if (!own)
		for (n = 0; n < 256; n++) {
			if (n < 16)
				c = system16[n];
			else if (n < 232)
				c = cube[(n - 16) / 36] << 8 |
				    cube[(n - 16) / 6 % 6] << 4 | cube[(n - 16) % 6];
			else
				c = gray[n - 232] * 0x111;
			p[n] = c;
		}
	else
		memcpy((char *)colors, (char *)card_buf, 512);
	painted = own;
	card_regs(CR_PALETTE, 512);
}

void card_wait(void)
{
	while (card_rd(14) & 0x61)
		;
}

void card_vblank(void)
{
	while (card_rd(14) & 0x04)
		;
	while (!(card_rd(14) & 0x04))
		;
}

/* One of them can be there twice.  The index goes on by itself, 32 pairs at a time with
 * interrupts off. */
int card_hits(void)
{
	int n, k;

	n = card_get(CR_HITS);
	if (n > 128)
		n = 128;
	for (k = 0; k < n; k += 32) {
		card_o = k * 2;
		card_i = CR_PAIRS + card_o;
		card_n = (n - k > 32 ? k + 32 : n) * 2;
		__asm("PHP", "SEI", "SEP #$20",
		    "LDA card_i", "STAL $E0C0B7", "LDA card_i+1", "STAL $E0C0BC", "LDX card_o",
		    "@card_h", "LDAL $E0C0BD", "STA card_buf,X", "INX", "CPX card_n", "BCC @card_h",
		    "PLP", "MX %00");
	}
	return n;
}

/* The next blank has begun, for a program that has drawn its picture and has nothing
 * to do until then: whoever else is ready gets the processor first.  How often it
 * asked after that says how long there was. */
unsigned card_blank(void)
{
	while (card_rd(14) & 0x04)
		;
	yield();
	__asm("SEP #$20", "MX %10", "LDX #0",
	    "@cd_vb", "INX", "LDAL $E0C0BE", "AND #$04", "BEQ @cd_vb",
	    "STX card_n", "REP #$20", "MX %00");
	return card_n;
}

void card_blit(int op, int dx, int dy, int w, int h, int sx, int sy, int c)
{
	int *p = (int *)card_buf;

	if (card_off)
		return;
	while (card_rd(14) & 0x20)
		;
	p[0] = dx;
	p[1] = dy;
	p[2] = w;
	p[3] = h;
	p[4] = sx;
	p[5] = sy;
	card_buf[12] = c;
	card_wr(6, 0x80);
	__asm("SEP #$20", "LDX #0",
	    "@card_b", "LDA card_buf,X", "STAL $E0C0B2", "INX",
	    "CPX #13", "BCC @card_b", "REP #$20");
	card_wr(6, op);
}

/* A line of letters 8 wide, letter k from column 8 * k of the rows at sy: a
 * card_blit() of each, of which only the two columns change. */
int card_lx, card_ly, card_lh, card_ls, card_lc, card_lo;

void card_letters(int op, int x, int y, int h, int sy, int c, unsigned char *s, int n)
{
	if (n <= 0 || card_off)
		return;
	memcpy((char *)card_buf, (char *)s, n);
	card_lo = op;
	card_lx = x;
	card_ly = y;
	card_lh = h;
	card_ls = sy;
	card_lc = c;
	card_n = n;
	__asm("LDX #0", "SEP #$20", "MX %10",
	    "@card_t", "LDAL $E0C0BE", "AND #$20", "BNE @card_t",
	    "LDA #$80", "STAL $E0C0B6",
	    "LDA card_lx", "STAL $E0C0B2", "LDA card_lx+1", "STAL $E0C0B2",
	    "LDA card_ly", "STAL $E0C0B2", "LDA card_ly+1", "STAL $E0C0B2",
	    "LDA #8", "STAL $E0C0B2", "LDA #0", "STAL $E0C0B2",
	    "LDA card_lh", "STAL $E0C0B2", "LDA #0", "STAL $E0C0B2",
	    "LDA card_buf,X", "ASL", "ASL", "ASL", "STAL $E0C0B2",
	    "LDA card_buf,X", "LSR", "LSR", "LSR", "LSR", "LSR", "STAL $E0C0B2",
	    "LDA card_ls", "STAL $E0C0B2", "LDA card_ls+1", "STAL $E0C0B2",
	    "LDA card_lc", "STAL $E0C0B2",
	    "LDA card_lo", "STAL $E0C0B6",
	    "LDA card_lx", "CLC", "ADC #8", "STA card_lx", "BCC @card_u", "INC card_lx+1",
	    "@card_u", "INX", "CPX card_n", "BCS @card_z", "BRL @card_t", "@card_z",
	    "REP #$20", "MX %00");
}

void card_fill(int x, int y, int w, int h, int c)
{
	card_blit(CB_FILL, x, y, w, h, 0, 0, c);
}

void card_text(int col, int row, int fg, int bg, int flags, char *s)
{
	int n;

	while (card_rd(14) & 0x01)
		;
	while (*s) {
		card_buf[0] = col;
		card_buf[1] = row;
		card_regs(CR_CELL, 2);
		/* The index goes back to the first cell byte after the fourth. */
		for (n = 0; n < 32 && *s; n += 4) {
			card_buf[n] = *s++;
			card_buf[n + 1] = fg;
			card_buf[n + 2] = bg;
			card_buf[n + 3] = flags;
		}
		card_regs(CR_CELL + 2, n);
		col += n >> 2;
	}
}

/* How much of something slow is done: a bar in the middle of a row of the text,
 * from done 0 on, and taken away with a total of 0. */
void card_bar(int row, int fg, int bg, long done, long total)
{
	static int was;
	char s[41];
	int n;

	n = total ? (int)((done >> 6) * 40 / ((total >> 6) + 1)) : 0;
	if (n > 40)
		n = 40;
	memset(s, ' ', 40);
	s[40] = 0;
	if (done == 0 || total == 0)
		card_text(60, row, bg, bg, total ? CF_PLAIN : CF_CLEAR, s);
	else if (n > was) {
		s[n - was] = 0;
		card_text(60 + was, row, fg, fg, CF_PLAIN, s);
	}
	was = n;
}

void card_textover(void)
{
	card_reg(CR_TEXTOVER, 7);	/* shown; page 1 shown and drawn on */
	/* One clear cell, then the card repeats it over the rest. */
	card_text(0, 0, 7, 0, CF_CLEAR, " ");
	card_buf[0] = 7199 & 0xFF;
	card_buf[1] = 7199 >> 8;
	card_regs(CR_FILL, 2);
}

void card_pointer(int x, int y, int ctl)
{
	int *p = (int *)card_buf;

	p[0] = x;
	p[1] = y;
	card_buf[4] = ctl;
	card_regs(CR_POINTER, 5);
}

/* The console driver keeps the card's registers open with a picture on.
 * Nothing is written until that has been seen, and seen to hold still:
 * without the card these addresses are another's, or nobody's. */
static int probe_byte, probe_value;

int card_here(void)
{
	int n, v;

	probe_byte = -1;
	card_rd(0);			/* prime before the 16 control checks */
	for (n = 0; n < 16; n++)	/* or $48, with the screen blanked */
		if (((v = card_rd(0)) & 0x88) != 0x88 && v != 0x48) {
			probe_value = v;
			return -1;
		}
	for (n = 0; n < 4; n++) {
		v = card_get(n);
		if (v != "A2FG"[n]) {
			probe_byte = n;
			probe_value = v;
			return -1;
		}
	}
	return 0;
}

/* One program at a time: a file made with O_EXCL that holds its maker's
 * process id, as uucp's and tip's are.  One whose maker is gone is taken. */
int card_lock(char *name)
{
	int fd, pid, try;

	for (try = 0; try < 2; try++) {
		if ((fd = open(name, O_WRONLY | O_CREAT | O_EXCL, 0644)) >= 0) {
			pid = getpid();
			write(fd, (char *)&pid, sizeof(pid));
			close(fd);
			return 0;
		}
		if ((fd = open(name, O_RDONLY, 0)) < 0)
			return -1;
		pid = 0;
		if (read(fd, (char *)&pid, sizeof(pid)) != sizeof(pid))
			pid = 0;
		close(fd);
		if (pid == 0 || kill(pid, 0) == 0 || errno != ESRCH)
			return -1;
		unlink(name);
	}
	return -1;
}

void card_unlock(char *name)
{
	unlink(name);
}

static void onsig(int sig)
{
	card_close();
	_exit(1);
}

int card_open(char *name)
{
	struct sgttyb tty;
	struct winsize ws;

	if (ioctl(1, TIOCGWINSZ, &ws) < 0) {
		fprintf(stderr, "%s: cannot read console size\n", name);
		return -1;
	}
	if (ws.ws_col != 160) {
		fprintf(stderr, "%s: need 160 columns, got %d\n", name, (int)ws.ws_col);
		return -1;
	}
	if (card_here() < 0) {
		if (probe_byte < 0)
			fprintf(stderr, "%s: A2FPGA control $%02X unexpected\n", name, probe_value);
		else
			fprintf(stderr, "%s: A2FPGA ID byte %d read $%02X\n", name, probe_byte, probe_value);
		return -1;
	}
	if ((card_get(0x11) & 0x1F) != 0x1F) {
		fprintf(stderr, "%s: the card's firmware is too old\n", name);
		return -1;
	}
	if (ioctl(0, TIOCGETP, &saved) < 0) {
		fprintf(stderr, "%s: needs a terminal\n", name);
		return -1;
	}
	if (card_lock(LOCK) < 0) {
		fprintf(stderr, "%s: another program has the card (%s)\n", name, LOCK);
		return -1;
	}
	/* First, since it stops a background job, which must not be holding
	 * the screen then; nor may ^Z stop one that is. */
	tty = saved;
	tty.sg_flags &= ~(ECHO | RAW);
	tty.sg_flags |= CBREAK;
	ioctl(0, TIOCSETN, &tty);
	signal(SIGTSTP, SIG_IGN);
	cursor = card_get(CR_CURSORCTL);
	if (screen_ctl(1) != 0) {
		ioctl(0, TIOCSETN, &saved);
		card_unlock(LOCK);
		fprintf(stderr, "%s: cannot have the screen\n", name);
		return -1;
	}
	live = 1;
	signal(SIGINT, onsig);
	signal(SIGTERM, onsig);
	signal(SIGHUP, onsig);
	signal(SIGQUIT, onsig);
	card_reg(CR_CURSORCTL, 0);
	return 0;
}

/* The card takes mode 9, 1280x720, as the control register is written; 8,
 * the console's, goes back at once, since that is what the kernel's own
 * write to the register must find if this program dies. */
void card_mode(int m)
{
	mode = m;
	if ((m & 7) == 7)
		card_reg(0x010A, 9);
	card_wr(0, m);
	card_reg(0x010A, 8);
}

int card_lost(void)
{
	/* A first read of $C0B0 can carry stale bits on an AppleSqueezer.
	 * Confirm a mismatch before restoring the palette and redrawing.
	 * Unlike the indexed data port, reading control has no side effects. */
	if (card_rd(0) == mode || card_rd(0) == mode)
		return 0;
	card_reg(CR_CURSORCTL, 0);
	if (painted) {
		memcpy((char *)card_buf, (char *)colors, 512);
		card_regs(CR_PALETTE, 512);
	}
	return 1;
}

void card_close(void)
{
	long since;

	if (!live)
		return;
	live = 0;
	card_wait();
	card_reg(CR_CURSORCTL, cursor);
	screen_ctl(0);
	/* The console is back a little later, and until then the picture would have
	 * its colors. */
	for (since = ticks(); painted && card_rd(0) == mode && ticks() - since < 30;)
		yield();
	if (painted)
		card_palette(0);
	ioctl(0, TIOCSETN, &saved);
	card_unlock(LOCK);
}

int card_key(void)
{
	struct timeval tv;
	fd_set fds;
	char c;

	tv.tv_sec = 0;
	tv.tv_usec = 0;
	FD_ZERO(&fds);
	FD_SET(0, &fds);
	if (select(1, &fds, NULL, NULL, &tv) <= 0)
		return -1;
	if (read(0, &c, 1) != 1)
		return 'q';
	return c & 0177;
}
