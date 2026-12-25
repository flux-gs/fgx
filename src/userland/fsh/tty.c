/* SPDX-License-Identifier: BSD-2-Clause
 * SPDX-FileCopyrightText: Copyright (c) 2026 flux and the FGX contributors
 *
 * tty.c -- the terminal: who has it, and its modes for programs and for the editor.
 */
#include "fsh.h"
#ifdef HOST
#include <termios.h>
struct modes {
	struct termios t;
};
#else
struct modes {
	struct sgttyb b;
	struct tchars c;
	struct ltchars l;
	int local;
};
#endif

int ttyfd = -1;
static struct modes cooked, jobmodes[NJOB];

static int get(m)
struct modes *m;
{
#ifdef HOST
	return tcgetattr(ttyfd, &m->t);
#else
	ioctl(ttyfd, TIOCGETC, (char *)&m->c);
	ioctl(ttyfd, TIOCGLTC, (char *)&m->l);
	ioctl(ttyfd, TIOCLGET, (char *)&m->local);
	return ioctl(ttyfd, TIOCGETP, (char *)&m->b);
#endif
}

static void set(m)
struct modes *m;
{
#ifdef HOST
	tcsetattr(ttyfd, TCSADRAIN, &m->t);
#else
	ioctl(ttyfd, TIOCSETN, (char *)&m->b);
	ioctl(ttyfd, TIOCSETC, (char *)&m->c);
	ioctl(ttyfd, TIOCSLTC, (char *)&m->l);
	ioctl(ttyfd, TIOCLSET, (char *)&m->local);
#endif
}

void ttypgrp(pgrp)
int pgrp;
{
	if (ttyfd >= 0)
		ioctl(ttyfd, TIOCSPGRP, (char *)&pgrp);
}

/* The interactive shell's start: the terminal in a descriptor out of the way. */
void ttyinit()
{
	if ((ttyfd = fcntl(0, F_DUPFD, 10)) < 0)
		return;
	fcntl(ttyfd, F_SETFD, FD_CLOEXEC);
	get(&cooked);
}

/* The editor's modes: each character at once, no echo, no signals. */
void ttysave()
{
	struct modes m;

	get(&cooked);
	m = cooked;
#ifdef HOST
	m.t.c_lflag &= ~(ICANON | ECHO | ISIG | IEXTEN);
	m.t.c_iflag &= ~(IXON | ICRNL);
	m.t.c_cc[VMIN] = 1;
	m.t.c_cc[VTIME] = 0;
#else
	m.b.sg_flags = m.b.sg_flags & ~ECHO | CBREAK;
	m.c.t_intrc = m.c.t_quitc = m.c.t_startc = m.c.t_stopc = m.c.t_eofc = -1;
	m.l.t_suspc = m.l.t_dsuspc = m.l.t_rprntc = m.l.t_flushc = m.l.t_werasc =
	    m.l.t_lnextc = -1;
#endif
	set(&m);
}

void ttyback()
{
	set(&cooked);
}

/* The terminal goes to the job (save < 0), or comes back from it: with its modes put
 * away if it stopped or was killed (save), and taken over if it ended well, so that
 * stty works. */
void ttyjob(job, save)
int job, save;
{
	if (ttyfd < 0)
		return;
	if (save < 0) {
		ttypgrp(jobs[job].pgrp);
		if (jobs[job].modes)
			set(&jobmodes[job]);
		return;
	}
	ttypgrp(shpid);
	if (save) {
		get(&jobmodes[job]);
		jobs[job].modes = 1;
		set(&cooked);
	} else
		get(&cooked);
}
