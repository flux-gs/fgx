/* SPDX-License-Identifier: BSD-2-Clause
 * SPDX-FileCopyrightText: Copyright (c) 2026 flux and the FGX contributors
 * FGX-Origin: original
 */
/* sigintr -- does a caught signal interrupt a read, or is the read restarted?
 *
 * Each case arms a one-second alarm and reads one byte from the terminal.
 *
 *   SI1  handler installed by sigvec with SV_INTERRUPT: the read fails with
 *        EINTR, no key needed.
 *   SI2  by sigaction without SA_RESTART: the same.
 *   SI3  by signal(3): the handler runs and the read is still waiting, so it
 *        returns the key typed afterwards.
 *   SI4  by sigaction with SA_RESTART: as SI3.
 *
 *   SI5  SIGINT, by sigvec with SV_INTERRUPT, and the terminal's interrupt
 *        character typed: the read fails with EINTR.
 *
 * The harness types two keys late, one for each restarted read, and then ^C.
 * A kernel that restarts everything waits in SI1 and takes the first key
 * there.
 */
#include <stdio.h>
#include <errno.h>
#include <signal.h>
#include <sgtty.h>
#include <sys/signal.h>

int si_hits;

void
si_onalrm(sig)
int sig;
{
	si_hits++;
}

int
si_read(name, want_intr)
char *name;
int want_intr;
{
	char c;
	int n, e, ok;

	si_hits = 0;
	c = '-';
	errno = 0;
	alarm(1);
	n = read(0, &c, 1);
	e = errno;
	alarm(0);
	if (want_intr)
		ok = (n == -1 && e == EINTR && si_hits == 1);
	else
		ok = (n == 1 && si_hits == 1);
	printf("%s n=%d errno=%d hits=%d key=%c %s\r\n", name, n, n < 0 ? e : 0,
	    si_hits, c, ok ? "ok" : "FAIL");
	return ok;
}

int
main()
{
	struct sigvec sv;
	struct sigaction sa;
	struct sgttyb old, raw;

	ioctl(0, TIOCGETP, &old);
	raw = old;
	raw.sg_flags |= CBREAK;
	raw.sg_flags &= ~ECHO;
	ioctl(0, TIOCSETP, &raw);

	sv.sv_handler = si_onalrm;
	sv.sv_mask = 0;
	sv.sv_flags = SV_INTERRUPT;
	sigvec(SIGALRM, &sv, (struct sigvec *)0);
	si_read("SI1", 1);

	sa.sa_handler = si_onalrm;
	sa.sa_mask = 0L;
	sa.sa_flags = 0;
	sigaction(SIGALRM, &sa, (struct sigaction *)0);
	si_read("SI2", 1);

	signal(SIGALRM, si_onalrm);
	si_read("SI3", 0);

	sa.sa_flags = SA_RESTART;
	sigaction(SIGALRM, &sa, (struct sigaction *)0);
	si_read("SI4", 0);

	/* SI5: the terminal's interrupt character, under the same read. */
	{
		char c;
		int n, e;

		sv.sv_flags = SV_INTERRUPT;
		sigvec(SIGINT, &sv, (struct sigvec *)0);
		si_hits = 0;
		errno = 0;
		n = read(0, &c, 1);
		e = errno;
		printf("SI5 n=%d errno=%d hits=%d %s\r\n", n, n < 0 ? e : 0, si_hits,
		    (n == -1 && e == EINTR && si_hits == 1) ? "ok" : "FAIL");
	}

	ioctl(0, TIOCSETP, &old);
	printf("SIDONE\n");
	return 0;
}
