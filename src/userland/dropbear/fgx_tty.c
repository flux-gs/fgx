/* SPDX-License-Identifier: BSD-2-Clause
 * SPDX-FileCopyrightText: Copyright (c) 2026 flux and the FGX contributors
 * FGX-Provenance: none.  Original FGX code.
 *
 * fgx_tty.c -- what Dropbear's sshpty.c, termcodes.c and loginrec.c are for,
 * FGX's way: BSD's ptys by name, sgtty, and login(3)'s records.
 */
#include "includes.h"
#include "dbutil.h"
#include "sshpty.h"
#include "fgx_tty.h"
#include <utmp.h>

int
fgx_tty_get(int fd, struct fgx_tty *t)
{
	if (ioctl(fd, TIOCGETP, (char *)&t->b) < 0 ||
	    ioctl(fd, TIOCGETC, (char *)&t->t) < 0 ||
	    ioctl(fd, TIOCGLTC, (char *)&t->l) < 0)
		return -1;
	return 0;
}

int
fgx_tty_set(int fd, const struct fgx_tty *t)
{
	if (ioctl(fd, TIOCSETN, (char *)&t->b) < 0 ||
	    ioctl(fd, TIOCSETC, (char *)&t->t) < 0 ||
	    ioctl(fd, TIOCSLTC, (char *)&t->l) < 0)
		return -1;
	return 0;
}

void
fgx_tty_raw(struct fgx_tty *t)
{
	t->b.sg_flags |= RAW;
	t->b.sg_flags &= ~(ECHO | CBREAK | CRMOD | XTABS);
}

static char *
special(struct fgx_tty *t, int op)
{
	switch (op) {
	case 1:		return &t->t.t_intrc;
	case 2:		return &t->t.t_quitc;
	case 3:		return &t->b.sg_erase;
	case 4:		return &t->b.sg_kill;
	case 5:		return &t->t.t_eofc;
	case 6:		return &t->t.t_brkc;
	case 8:		return &t->t.t_startc;
	case 9:		return &t->t.t_stopc;
	case 10:	return &t->l.t_suspc;
	case 11:	return &t->l.t_dsuspc;
	case 12:	return &t->l.t_rprntc;
	case 13:	return &t->l.t_werasc;
	case 14:	return &t->l.t_lnextc;
	case 18:	return &t->l.t_flushc;
	}
	return (char *)0;
}

/* The modes that sgtty has: ICRNL, ISIG, ICANON, ECHO, ECHOE, ECHOK, ECHOCTL,
 * OPOST, ONLCR and the byte size. */
int
fgx_tty_op_get(const struct fgx_tty *t, int op, unsigned int *value)
{
	char *c;
	int f;

	if ((c = special((struct fgx_tty *)t, op)) != 0) {
		*value = *c & 255;
		return 1;
	}
	f = t->b.sg_flags;
	switch (op) {
	case 36:			/* ICRNL */
	case 72:			/* ONLCR */
		*value = (f & CRMOD) != 0;
		return 1;
	case 50:			/* ISIG */
	case 70:			/* OPOST */
		*value = (f & RAW) == 0;
		return 1;
	case 51:			/* ICANON */
		*value = (f & (RAW | CBREAK)) == 0;
		return 1;
	case 53:			/* ECHO */
	case 54:			/* ECHOE */
	case 55:			/* ECHOK */
	case 60:			/* ECHOCTL */
	case 62:			/* ECHOKE */
		*value = (f & ECHO) != 0;
		return 1;
	case 38:			/* IXON */
	case 91:			/* CS8 */
		*value = 1;
		return 1;
	}
	return 0;
}

void
fgx_tty_op_set(struct fgx_tty *t, int op, unsigned int value)
{
	char *c;
	int bit;

	if ((c = special(t, op)) != 0) {
		*c = value;		/* 255 is "none" in both worlds */
		return;
	}
	bit = 0;
	switch (op) {
	case 72:			/* ONLCR; ICRNL goes with it */
		bit = CRMOD;
		break;
	case 53:
		bit = ECHO;
		break;
	case 51:
		bit = CBREAK;
		value = !value;
		break;
	}
	if (value)
		t->b.sg_flags |= bit;
	else
		t->b.sg_flags &= ~bit;
}

static void
no_ctty(void)
{
	int fd;

	if ((fd = open("/dev/tty", O_RDWR, 0)) >= 0) {
		ioctl(fd, TIOCNOTTY, (char *)0);
		close(fd);
	}
}

/* telnetd(8)'s search for a pty, 4.3BSD's.  The server opens the terminal but
 * must not have it for its own, or it stops as a job in the background. */
int
pty_allocate(int *ptyfd, int *ttyfd, char *namebuf, int namebuflen)
{
	static char line[] = "/dev/ptyXX";
	struct stat stb;
	struct sgttyb b;
	int c, i;

	for (c = 'p'; c <= 's'; c++) {
		line[8] = c;
		line[9] = '0';
		if (stat(line, &stb) < 0)
			break;
		for (i = 0; i < 16; i++) {
			line[5] = 'p';
			line[9] = "0123456789abcdef"[i];
			if ((*ptyfd = open(line, O_RDWR, 0)) < 0)
				continue;
			line[5] = 't';
			if ((*ttyfd = open(line, O_RDWR, 0)) < 0) {
				close(*ptyfd);
				continue;
			}
			no_ctty();
			ioctl(*ttyfd, TIOCGETP, (char *)&b);
			b.sg_flags = CRMOD | XTABS | ANYP | ECHO;
			ioctl(*ttyfd, TIOCSETP, (char *)&b);
			strlcpy(namebuf, line, namebuflen);
			return 1;
		}
	}
	dropbear_log(LOG_WARNING, "no free pty");
	return 0;
}

void
pty_release(const char *tty_name)
{
	chown((char *)tty_name, 0, 0);
	chmod((char *)tty_name, 0666);
}

void
pty_make_controlling_tty(int *ttyfd, const char *tty_name)
{
	int fd, pid;

	no_ctty();
	/* A process in group 0 takes the first terminal it opens (tty(4)). */
	setpgrp(0, 0);
	if ((fd = open((char *)tty_name, O_RDWR, 0)) < 0) {
		dropbear_log(LOG_ERR, "%.100s: %.100s", tty_name, strerror(errno));
		return;
	}
	close(*ttyfd);
	*ttyfd = fd;
	/* That gave the process the terminal's group, the server's.  The
	 * terminal moves to a group of the child's own, then the child does. */
	pid = getpid();
	ioctl(fd, TIOCSPGRP, (char *)&pid);
	setpgrp(0, pid);
}

void
pty_change_window_size(int ptyfd, int row, int col, int xpixel, int ypixel)
{
	struct winsize w;

	w.ws_row = row;
	w.ws_col = col;
	w.ws_xpixel = xpixel;
	w.ws_ypixel = ypixel;
	ioctl(ptyfd, TIOCSWINSZ, (char *)&w);
}

void
pty_setowner(struct passwd *pw, const char *tty_name)
{
	chown((char *)tty_name, pw->pw_uid, pw->pw_gid);
	chmod((char *)tty_name, 0620);
}

/* login(3) and logout(3), as login(1) and telnetd(8) make their records. */
void
fgx_login(const char *user, const char *host, const char *tty_name)
{
	struct utmp ut;
	char *line;

	line = strrchr(tty_name, '/') + 1;
	memset((char *)&ut, 0, sizeof ut);
	strncpy(ut.ut_line, line, sizeof ut.ut_line);
	strncpy(ut.ut_name, user, sizeof ut.ut_name);
	if (host != NULL)
		strncpy(ut.ut_host, host, sizeof ut.ut_host);
	time(&ut.ut_time);
	login(&ut);
}

void
fgx_logout(const char *tty_name)
{
	char *line;

	line = strrchr(tty_name, '/') + 1;
	if (logout(line))
		logwtmp(line, "", "");
}
