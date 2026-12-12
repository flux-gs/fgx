/* fgxdash -- the system in panels, refreshed.
 *
 * FGX-Provenance: none.  Original FGX code.  Its command line is systat(1)'s
 *   (4.3BSD-Reno usr.bin/systat, `systat [refresh-interval]', 5 seconds by
 *   default, ^L to redraw, q to quit), and its process panel is systat's
 *   `pigs' display; the numbers come from the interfaces top(1) and
 *   fgxfetch(1) read -- procs(2), the vm and kern sysctls, getmntinfo(3),
 *   /etc/utmp -- since FGX publishes no kernel memory for systat's displays.
 *
 * The screen is a buffer of cells, each a character, a foreground, a
 * background and whether it is a line-drawing glyph, and a second buffer
 * holds what was last sent.  Every refresh draws the panels into the first
 * and sends, of each row, the span from its first changed cell to its last,
 * with a color change only where a color changes; a blank end of a row is
 * erased (EL) rather than sent.  The first paint starts from an erased
 * screen, so it sends no blank cell either.
 */
#include <sys/param.h>
#include <sys/types.h>
#include <sys/time.h>
#include <sys/ioctl.h>
#include <sys/sysctl.h>
#include <sys/resource.h>
#include <sys/vmparam.h>
#include <sys/vmmeter.h>
#include <sys/dk.h>
#include <sys/mount.h>
#include <sgtty.h>
#include <signal.h>
#include <stdio.h>
#include <string.h>
#include <stdlib.h>
#include <unistd.h>
#include <fcntl.h>
#include <time.h>
#include <pwd.h>
#include <utmp.h>
#include <fgx.h>

#define MAXC	160
#define MAXR	50
#define NPROCS	64
#define NHIST	160
#define LD	0x80		/* c_ch: a line-drawing glyph */
#define SKIP	4		/* unchanged cells worth a cursor move */

/* Colors, xterm-256. */
#define C_BG	16		/* black */
#define C_TEXT	252		/* light gray */
#define C_DIM	244		/* the frame */
#define C_TITLE	51		/* cyan */
#define C_VAL	231		/* white */
#define C_EMPTY	236		/* a bar's empty part */
#define C_HEAD	117		/* column headings */

unsigned char c_ch[MAXC * MAXR];
unsigned char c_fg[MAXC * MAXR];
unsigned char c_bg[MAXC * MAXR];
unsigned char *p_ch, *p_fg, *p_bg;	/* the cells as last sent: main()
					 * allocates them, cols * rows each,
					 * so a small screen takes less */
int cols, rows;
int interval = 5;
int live;
struct sgttyb saved;
char out[2048];
int nout;

/* ---- terminal ---- */

void flush()
{
	if (nout > 0)
		write(1, out, nout);
	nout = 0;
}

void put(s)
char *s;
{
	while (*s) {
		if (nout >= (int)sizeof(out) - 1)
			flush();
		out[nout++] = *s++;
	}
}

/* A number, 0 to 999. */
void putn(n)
int n;
{
	if (nout >= (int)sizeof(out) - 4)
		flush();
	if (n >= 100) {
		out[nout++] = '0' + n / 100;
		n %= 100;
		out[nout++] = '0' + n / 10;
	} else if (n >= 10)
		out[nout++] = '0' + n / 10;
	out[nout++] = '0' + n % 10;
}

void restore()
{
	if (!live)
		return;
	put("\033(B\033[0m\033[?25h\033[?1049l");
	flush();
	ioctl(0, TIOCSETN, &saved);
	live = 0;
}

void onsig(sig)
int sig;
{
	restore();
	_exit(1);
}

/* ---- the cell buffer ---- */

void wipe()
{
	memset(c_ch, ' ', cols * rows);
	memset(c_fg, C_TEXT, cols * rows);
	memset(c_bg, C_BG, cols * rows);
}

/* Erase the screen, and note it as sent: every cell a blank in C_TEXT on
 * C_BG. */
void clear()
{
	put("\033[0m\033[38;5;252;48;5;16m\033[2J");
	memset(p_ch, ' ', cols * rows);
	memset(p_fg, C_TEXT, cols * rows);
	memset(p_bg, C_BG, cols * rows);
}

/* Text at (x, y), at most w cells, in fg on bg. */
void text(x, y, w, s, fg, bg)
int x, y, w;
char *s;
int fg, bg;
{
	int o;

	if (y < 0 || y >= rows)
		return;
	o = y * cols + x;
	while (*s && w > 0 && x < cols) {
		c_ch[o] = (*s >= ' ' && *s <= '~') ? *s : '?';
		c_fg[o] = fg;
		c_bg[o] = bg;
		o++;
		x++;
		s++;
		w--;
	}
}

void glyph(x, y, g, fg)
int x, y, g, fg;
{
	int o;

	if (x < 0 || x >= cols || y < 0 || y >= rows)
		return;
	o = y * cols + x;
	c_ch[o] = g | LD;
	c_fg[o] = fg;
	c_bg[o] = C_BG;
}

void fill(x, y, w, bg)
int x, y, w, bg;
{
	int o;

	o = y * cols + x;
	while (w-- > 0 && x++ < cols) {
		c_ch[o] = ' ';
		c_bg[o] = bg;
		o++;
	}
}

/* A panel: its frame in the line-drawing set, its title in color. */
void box(x, y, w, h, title)
int x, y, w, h;
char *title;
{
	int i;

	glyph(x, y, 'l', C_DIM);
	glyph(x + w - 1, y, 'k', C_DIM);
	glyph(x, y + h - 1, 'm', C_DIM);
	glyph(x + w - 1, y + h - 1, 'j', C_DIM);
	for (i = 1; i < w - 1; i++) {
		glyph(x + i, y, 'q', C_DIM);
		glyph(x + i, y + h - 1, 'q', C_DIM);
	}
	for (i = 1; i < h - 1; i++) {
		glyph(x, y + i, 'x', C_DIM);
		glyph(x + w - 1, y + i, 'x', C_DIM);
	}
	text(x + 2, y, w - 4, " ", C_TITLE, C_BG);
	text(x + 3, y, w - 5, title, C_TITLE, C_BG);
	text(x + 3 + strlen(title), y, 1, " ", C_TITLE, C_BG);
}

/* Green to yellow to red in six steps. */
unsigned char step[6] = { 46, 118, 190, 226, 214, 196 };

/* The color of a bar's cell i of w; i < w <= MAXC, so int holds i * 6. */
int ramp(i, w)
int i, w;
{
	return step[i * 6 / w];
}

/* A bar of w cells, per mille full, colored as ramp() colors it. */
void bar(x, y, w, pm)
int x, y, w, pm;
{
	int i, n, o, k, e;

	if (pm < 0) pm = 0;
	if (pm > 1000) pm = 1000;
	if (x + w > cols) w = cols - x;
	n = (int)(((long)pm * w + 500) / 1000);
	o = y * cols + x;
	k = e = 0;
	for (i = 0; i < w; i++, o++) {
		c_ch[o] = ' ';
		c_bg[o] = i < n ? step[k] : C_EMPTY;
		for (e += 6; e >= w && k < 5; e -= w)
			k++;
	}
}

/* Of each row, the cells from the first to the last that differ from what was
 * last sent, moving the cursor over a run of SKIP or more that do not (a
 * cell costs more to send than that move); a blank end of the row in the
 * background color is erased. */
void paint()
{
	int y, x, o, r, fg, bg, ld, c, n, x0, x1, xb;

	for (y = 0; y < rows; y++) {
		r = y * cols;
		if (memcmp(c_ch + r, p_ch + r, cols) == 0 &&
		    memcmp(c_fg + r, p_fg + r, cols) == 0 &&
		    memcmp(c_bg + r, p_bg + r, cols) == 0)
			continue;
		for (x0 = 0, o = r; c_ch[o] == p_ch[o] && c_fg[o] == p_fg[o] &&
		    c_bg[o] == p_bg[o]; x0++, o++)
			;
		for (x1 = cols - 1, o = r + x1; c_ch[o] == p_ch[o] &&
		    c_fg[o] == p_fg[o] && c_bg[o] == p_bg[o]; x1--, o--)
			;
		for (xb = cols, o = r + cols - 1; xb > x0 && c_ch[o] == ' ' &&
		    c_bg[o] == C_BG; xb--, o--)
			;
		put("\033[");
		putn(y + 1);
		put(";");
		putn(x0 + 1);
		put("H\033(B");
		fg = bg = -1;
		ld = 0;
		for (x = x0, o = r + x0; x <= x1 && x < xb; x++, o++) {
			/* a run of cells as last sent: move over it */
			for (n = 0; x + n < xb && c_ch[o + n] == p_ch[o + n] &&
			    c_fg[o + n] == p_fg[o + n] &&
			    c_bg[o + n] == p_bg[o + n]; n++)
				;
			if (n >= SKIP) {
				put("\033[");
				putn(n);
				put("C");
				x += n - 1;
				o += n - 1;
				continue;
			}
			c = c_ch[o];
			if ((c & LD) != ld) {
				ld = c & LD;
				put(ld ? "\033(0" : "\033(B");
			}
			if (c_fg[o] != fg || c_bg[o] != bg) {
				put("\033[");
				if (c_fg[o] != fg) {
					fg = c_fg[o];
					put("38;5;");
					putn(fg);
					if (c_bg[o] != bg)
						put(";");
				}
				if (c_bg[o] != bg) {
					bg = c_bg[o];
					put("48;5;");
					putn(bg);
				}
				put("m");
			}
			out[nout++] = c & 0x7F;
			if (nout >= (int)sizeof(out) - 32)
				flush();
		}
		if (x1 >= xb)
			put("\033[38;5;252;48;5;16m\033[K");
		memcpy(p_ch + r, c_ch + r, cols);
		memcpy(p_fg + r, c_fg + r, cols);
		memcpy(p_bg + r, c_bg + r, cols);
	}
	put("\033(B\033[0m");
	flush();
}

/* ---- the numbers ---- */

int getval(group, item, buf, size)
int group, item;
char *buf;
int size;
{
	int mib[2];
	size_t got;

	mib[0] = group;
	mib[1] = item;
	got = size;
	return sysctl(mib, 2, buf, &got, NULL, 0) >= 0 && (int)got == size;
}

char host[64], release[32];
int speed;
struct timeval boot;
long cp_old[CPUSTATES];
int primed;			/* cp_old holds a sample */
int cpu[CPUSTATES];		/* per mille of the last interval */
unsigned char hist[NHIST];	/* busy per mille / 4, oldest first */
int nhist;
long physmem, freemem, resident;
struct loadavg lavg;
int haveload;

struct procinfo pi[NPROCS];
int npi;
struct pig {
	int pid, uid, pm;
	char state;
	char name[PROC_NAME_MAX + 1];
} pigs[NPROCS];
int npigs;
long pticks[NPROCS];		/* last sample's ticks, by slot */
int ppid[NPROCS];

struct statfs *mnt;
int nmnt;

struct utmp ut[16];
int nut;

void sample()
{
	long t[CPUSTATES], d[CPUSTATES], sum, ticks;
	struct vmtotal vt;
	struct procinfo *p;
	struct pig *g, tmp;
	int i, j, fd;

	if (!getval(CTL_VM, VM_CPTIME, (char *)t, sizeof(t)))
		sum = 1;
	else if (!primed) {		/* the baseline: since boot */
		for (i = 0; i < CPUSTATES; i++)	/*   is no interval's share */
			cp_old[i] = t[i];
		primed = 1;
		sum = 1;
	} else {
		sum = 0;
		for (i = 0; i < CPUSTATES; i++) {
			d[i] = t[i] - cp_old[i];
			cp_old[i] = t[i];
			sum += d[i];
		}
		if (sum > 0) {		/* no tick: the last ratios stand, */
			for (i = 0; i < CPUSTATES; i++)	/*   as top's do */
				cpu[i] = (int)((d[i] * 1000L) / sum);
			if (nhist == NHIST) {
				for (i = 1; i < NHIST; i++)
					hist[i - 1] = hist[i];
				nhist--;
			}
			hist[nhist++] = (1000 - cpu[CP_IDLE]) / 4;
		} else
			sum = 1;
	}
	haveload = getval(CTL_VM, VM_LOADAVG, (char *)&lavg, sizeof(lavg))
	    && lavg.fscale > 0;
	if (!getval(CTL_HW, HW_PHYSMEM, (char *)&physmem, sizeof(physmem)))
		physmem = 0;
	if (!getval(CTL_HW, HW_USERMEM, (char *)&freemem, sizeof(freemem)))
		freemem = 0;
	resident = getval(CTL_VM, VM_METER, (char *)&vt, sizeof(vt))
	    ? (long)vt.t_rm * 256L : 0;

	/* The processes, by their share of the interval's ticks. */
	npi = procs((char *)pi, NPROCS);
	if (npi < 0)
		npi = 0;
	npigs = 0;
	for (i = 0; i < npi; i++) {
		p = &pi[i];
		g = &pigs[npigs++];
		g->pid = p->pid;
		g->uid = p->uid;
		ticks = p->utime + p->stime;
		g->pm = 0;
		if (p->pid >= 0 && p->pid < NPROCS) {
			if (ppid[p->pid] == p->pid + 1 && ticks >= pticks[p->pid])
				g->pm = (int)(((ticks - pticks[p->pid]) * 1000L) / sum);
			pticks[p->pid] = ticks;
			ppid[p->pid] = p->pid + 1;
		}
		switch (p->state) {
		case 1: case 2: g->state = 'R'; break;
		case 4: g->state = 'Z'; break;
		case 5: g->state = 'T'; break;
		default: g->state = 'S'; break;
		}
		if (p->pid == 0)
			strcpy(g->name, "[kernel]");
		else {
			strncpy(g->name, p->name, PROC_NAME_MAX);
			g->name[PROC_NAME_MAX] = 0;
		}
	}
	for (i = 1; i < npigs; i++)		/* busiest first, then by pid */
		for (j = i; j > 0 && (pigs[j].pm > pigs[j - 1].pm
		    || (pigs[j].pm == pigs[j - 1].pm
		    && pigs[j].pid < pigs[j - 1].pid)); j--) {
			tmp = pigs[j];
			pigs[j] = pigs[j - 1];
			pigs[j - 1] = tmp;
		}

	nmnt = getmntinfo(&mnt, MNT_NOWAIT);
	if (nmnt < 0)
		nmnt = 0;

	nut = 0;
	fd = open(_PATH_UTMP, O_RDONLY, 0);
	if (fd >= 0) {
		while (nut < 16 && read(fd, (char *)&ut[nut], sizeof(ut[0]))
		    == sizeof(ut[0]))
			if (ut[nut].ut_name[0])
				nut++;
		close(fd);
	}
}

/* ---- the panels ---- */

char line[MAXC + 1];

void kb(s, bytes)
char *s;
long bytes;
{
	sprintf(s, "%ld KB", bytes / 1024L);
}

char *uidname(uid)
int uid;
{
	static int cuid[8];
	static char cname[8][9];
	static int nc;
	struct passwd *pw;
	int i;

	for (i = 0; i < nc; i++)
		if (cuid[i] == uid)
			return cname[i];
	i = nc < 8 ? nc++ : 7;
	cuid[i] = uid;
	pw = getpwuid(uid);
	if (pw)
		strncpy(cname[i], pw->pw_name, 8);
	else
		sprintf(cname[i], "%d", uid);
	cname[i][8] = 0;
	return cname[i];
}

void p_system(x, y, w)
int x, y, w;
{
	long now, up;
	struct tm *tm;
	int i;
	char la[32];

	box(x, y, w, 5, "SYSTEM");
	sprintf(line, "%s", host);
	text(x + 2, y + 1, w - 4, line, C_VAL, C_BG);
	sprintf(line, "FGX %s   65C816 at %d.%d MHz", release, speed / 10,
	    speed % 10);
	text(x + 3 + strlen(host), y + 1, w - 5 - strlen(host), line, C_TEXT,
	    C_BG);
	now = time((long *)0);
	up = now - boot.tv_sec;
	if (up < 0)
		up = 0;
	la[0] = 0;
	if (haveload)
		for (i = 0; i < 3; i++)
			sprintf(la + strlen(la), " %ld.%02ld",
			    (long)lavg.ldavg[i] / lavg.fscale,
			    ((long)lavg.ldavg[i] * 100L / lavg.fscale) % 100L);
	sprintf(line, "up %ldd %02ld:%02ld   load%s", up / 86400L,
	    (up / 3600L) % 24L, (up / 60L) % 60L, haveload ? la : " -");
	text(x + 2, y + 2, w - 4, line, C_TEXT, C_BG);
	tm = localtime(&now);
	sprintf(line, "%02d:%02d:%02d   %d user%s   %d processes", tm->tm_hour,
	    tm->tm_min, tm->tm_sec, nut, nut == 1 ? "" : "s", npi);
	text(x + 2, y + 3, w - 4, line, C_TEXT, C_BG);
}

void p_cpu(x, y, w, h)
int x, y, w, h;
{
	static char *names[3] = { "user", "system", "idle" };
	static int which[3] = { CP_USER, CP_SYS, CP_IDLE };
	int i, j, k, n, gh, bw, top;

	box(x, y, w, h, "CPU");
	bw = w - 20;
	for (i = 0; i < 3; i++) {
		text(x + 2, y + 1 + i, 7, names[i], C_TEXT, C_BG);
		bar(x + 10, y + 1 + i, bw, cpu[which[i]]);
		sprintf(line, "%3d.%d%%", cpu[which[i]] / 10, cpu[which[i]] % 10);
		text(x + 11 + bw, y + 1 + i, 7, line, C_VAL, C_BG);
	}
	gh = h - 6;			/* the history graph's rows */
	if (gh < 1)
		return;
	text(x + 2, y + 4, w - 4, "busy, one column a sample:", C_HEAD, C_BG);
	n = w - 4;
	if (n > nhist)
		n = nhist;
	for (j = 0; j < n; j++) {
		k = hist[nhist - n + j] * 4;	/* per mille */
		for (i = 0; i < gh; i++) {
			top = (int)((long)(gh - i) * 1000 / gh);	/* this row's floor */
			if (k >= top - 1000 / gh / 2)
				fill(x + 2 + (w - 4 - n) + j, y + 5 + i, 1,
				    ramp(gh - 1 - i, gh));
		}
	}
}

void p_memory(x, y, w)
int x, y, w;
{
	int bw;
	char v[24];

	box(x, y, w, 6, "MEMORY");
	bw = w - 34;
	kb(v, physmem);
	sprintf(line, "physical   %s", v);
	text(x + 2, y + 1, w - 4, line, C_TEXT, C_BG);
	kb(v, physmem - freemem);
	text(x + 2, y + 2, 9, "in use", C_TEXT, C_BG);
	bar(x + 13, y + 2, bw, physmem ? (int)((physmem - freemem) / (physmem / 1000L)) : 0);
	text(x + 14 + bw, y + 2, 18, v, C_VAL, C_BG);
	kb(v, resident);
	text(x + 2, y + 3, 9, "resident", C_TEXT, C_BG);
	bar(x + 13, y + 3, bw, physmem ? (int)(resident / (physmem / 1000L)) : 0);
	text(x + 14 + bw, y + 3, 18, v, C_VAL, C_BG);
	kb(v, freemem);
	text(x + 2, y + 4, 9, "free", C_TEXT, C_BG);
	bar(x + 13, y + 4, bw, physmem ? (int)(freemem / (physmem / 1000L)) : 0);
	text(x + 14 + bw, y + 4, 18, v, C_VAL, C_BG);
}

void p_procs(x, y, w, h)
int x, y, w, h;
{
	int i, n, bw;
	struct pig *g;

	box(x, y, w, h, "PROCESSES");
	bw = w - 46;
	sprintf(line, "%5s %-8s %c %6s", "PID", "USER", 'S', "CPU");
	text(x + 2, y + 1, w - 4, line, C_HEAD, C_BG);
	text(x + 26 + bw, y + 1, 12, "COMMAND", C_HEAD, C_BG);
	n = h - 3;
	if (n > npigs)
		n = npigs;
	for (i = 0; i < n; i++) {
		g = &pigs[i];
		sprintf(line, "%5d %-8s %c %3d.%d%%", g->pid, uidname(g->uid),
		    g->state, g->pm / 10, g->pm % 10);
		text(x + 2, y + 2 + i, 23, line, g->pm ? C_VAL : C_TEXT, C_BG);
		bar(x + 25, y + 2 + i, bw, g->pm);
		text(x + 26 + bw, y + 2 + i, w - 28 - bw, g->name,
		    g->state == 'R' ? 118 : C_TEXT, C_BG);
	}
}

void p_mounts(x, y, w, h)
int x, y, w, h;
{
	static char *types[] = INITMOUNTNAMES;
	struct statfs *f;
	long total, used, k;
	int i, n, bw, pm;

	box(x, y, w, h, "FILESYSTEMS");
	bw = w - 52;
	sprintf(line, "%-16s %-7s %10s", "MOUNTED ON", "TYPE", "SIZE");
	text(x + 2, y + 1, w - 4, line, C_HEAD, C_BG);
	text(x + 38 + bw, y + 1, 6, "USED", C_HEAD, C_BG);
	n = h - 3;
	if (n > nmnt)
		n = nmnt;
	for (i = 0; i < n; i++) {
		f = &mnt[i];
		k = f->f_fsize >= 1024 ? f->f_fsize / 1024L : 1;
		total = f->f_fsize >= 1024 ? f->f_blocks * k
		    : f->f_blocks / (1024L / (f->f_fsize > 0 ? f->f_fsize : 1024L));
		used = f->f_blocks - f->f_bfree;
		if (f->f_blocks >= 1000L)	/* per mille, inside 32 bits */
			pm = (int)(used / (f->f_blocks / 1000L));
		else
			pm = f->f_blocks > 0 ? (int)(used * 1000L / f->f_blocks) : 0;
		if (pm > 1000)
			pm = 1000;
		sprintf(line, "%-16.16s %-7.7s %7ld KB", f->f_mntonname,
		    f->f_type >= 0 && f->f_type <= MOUNT_MAXTYPE && types[f->f_type]
		    ? types[f->f_type] : "?", total);
		text(x + 2, y + 2 + i, 35, line, C_TEXT, C_BG);
		bar(x + 37, y + 2 + i, bw, pm);
		sprintf(line, "%3d%%", pm / 10);
		text(x + 38 + bw, y + 2 + i, 6, line,
		    pm >= 900 ? 196 : pm >= 700 ? 226 : C_VAL, C_BG);
	}
}

void p_users(x, y, w, h)
int x, y, w, h;
{
	struct tm *tm;
	long t;
	int i, n;
	char name[UT_NAMESIZE + 1], tty[UT_LINESIZE + 1], from[UT_HOSTSIZE + 1];

	box(x, y, w, h, "USERS");
	sprintf(line, "%-8s %-8s %-5s %s", "USER", "TTY", "LOGIN", "FROM");
	text(x + 2, y + 1, w - 4, line, C_HEAD, C_BG);
	n = h - 3;
	if (n > nut)
		n = nut;
	if (nut == 0)
		text(x + 2, y + 2, w - 4, "nobody logged in", C_DIM, C_BG);
	for (i = 0; i < n; i++) {
		strncpy(name, ut[i].ut_name, UT_NAMESIZE);
		name[UT_NAMESIZE] = 0;
		strncpy(tty, ut[i].ut_line, UT_LINESIZE);
		tty[UT_LINESIZE] = 0;
		strncpy(from, ut[i].ut_host, UT_HOSTSIZE);
		from[UT_HOSTSIZE] = 0;
		t = ut[i].ut_time;
		tm = localtime(&t);
		sprintf(line, "%-8s %-8s %02d:%02d %s", name, tty, tm->tm_hour,
		    tm->tm_min, from);
		text(x + 2, y + 2 + i, w - 4, line, C_VAL, C_BG);
	}
}

/* The panels for the terminal's size: two columns of them from 160 columns
 * and 40 rows, else one column of the four that matter most. */
void draw()
{
	int h, w, ph;
	char st[MAXC];

	wipe();
	if (cols >= 160 && rows >= 40) {
		w = 80;
		p_system(0, 0, w);
		p_cpu(0, 5, w, 18);
		p_memory(0, 23, w);
		p_mounts(0, 29, w, rows - 30);
		ph = rows - 1 - 12;
		p_procs(80, 0, w, ph);
		p_users(80, ph, w, 12);
	} else {
		w = cols > 80 ? 80 : cols;
		p_system(0, 0, w);
		h = rows - 1 - 5 - 6;
		p_cpu(0, 5, w, h > 18 ? 9 : 5);
		h = h > 18 ? 9 : 5;
		p_memory(0, 5 + h, w);
		p_procs(0, 11 + h, w, rows - 1 - 11 - h);
	}
	sprintf(st, " fgxdash   every %d s   q quit   + - interval   ^L redraw",
	    interval);
	fill(0, rows - 1, cols, 24);
	text(0, rows - 1, cols, st, C_VAL, 24);
}

int key(usec)
long usec;
{
	struct timeval tv;
	fd_set fds;
	char c;

	tv.tv_sec = usec / 1000000L;
	tv.tv_usec = usec % 1000000L;
	FD_ZERO(&fds);
	FD_SET(0, &fds);
	if (select(1, &fds, NULL, NULL, &tv) <= 0)
		return -1;
	if (read(0, &c, 1) != 1)
		return 'q';
	return c & 0177;
}

int main(argc, argv)
int argc;
char **argv;
{
	struct winsize ws;
	struct sgttyb tty;
	FILE *fp;
	struct timeval due, now;
	long left;
	int k;

	if (argc > 2 || (argc == 2 && (interval = atoi(argv[1])) <= 0)) {
		fprintf(stderr, "usage: fgxdash [refresh-interval]\n");
		return 2;
	}
	cols = 80;
	rows = 24;
	if (ioctl(1, TIOCGWINSZ, &ws) >= 0 && ws.ws_col && ws.ws_row) {
		cols = ws.ws_col > MAXC ? MAXC : ws.ws_col;
		rows = ws.ws_row > MAXR ? MAXR : ws.ws_row;
	}
	if (cols < 60 || rows < 20) {
		fprintf(stderr, "fgxdash: the terminal is too small\n");
		return 1;
	}
	p_ch = (unsigned char *)malloc(cols * rows * 3);
	if (p_ch == NULL) {
		fprintf(stderr, "fgxdash: out of memory\n");
		return 1;
	}
	p_fg = p_ch + cols * rows;
	p_bg = p_fg + cols * rows;
	if (ioctl(0, TIOCGETP, &saved) < 0) {
		fprintf(stderr, "fgxdash: needs a terminal\n");
		return 1;
	}
	tty = saved;
	tty.sg_flags &= ~(ECHO | RAW);
	tty.sg_flags |= CBREAK;
	ioctl(0, TIOCSETN, &tty);
	live = 1;
	signal(SIGINT, onsig);
	signal(SIGTERM, onsig);
	signal(SIGHUP, onsig);

	gethostname(host, sizeof(host));
	host[sizeof(host) - 1] = 0;
	release[0] = 0;			/* as fgxfetch(1) reads it */
	if ((fp = fopen("/etc/version", "r")) != NULL) {
		if (fgets(release, sizeof(release), fp))
			release[strcspn(release, "\n")] = 0;
		fclose(fp);
	}
	if (!getval(CTL_HW, HW_CPUSPEED, (char *)&speed, sizeof(speed)))
		speed = 0;
	getval(CTL_KERN, KERN_BOOTTIME, (char *)&boot, sizeof(boot));
	put("\033[?1049h\033[?25l");
	clear();
	flush();
	for (;;) {
		sample();		/* the first is only the baseline */
		draw();
		paint();
		/* systat's alarm: the interval runs from the end of the display,
		 * and a key does not move it. */
		gettimeofday(&due, (struct timezone *)0);
		due.tv_sec += interval;
		for (;;) {
			gettimeofday(&now, (struct timezone *)0);
			left = (due.tv_sec - now.tv_sec) * 1000000L
			    + (due.tv_usec - now.tv_usec);
			if ((k = key(left > 0 ? left : 0L)) == -1)
				break;
			if (k == 'q' || k == 'Q') {
				restore();
				return 0;
			}
			if ((k == '+' && interval < 60) || (k == '-' && interval > 1)) {
				interval += k == '+' ? 1 : -1;
				break;		/* systat: a new interval, at once */
			}
			if (k == 12)		/* ^L */
				clear();
			draw();
			paint();
		}
	}
}
