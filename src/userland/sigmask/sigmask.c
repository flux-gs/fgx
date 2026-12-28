/* SPDX-License-Identifier: BSD-2-Clause
 * SPDX-FileCopyrightText: Copyright (c) 2026 flux and the FGX contributors
 * FGX-Origin: original
 */
/* sigmask -- is a signal that waited while it was blocked the last one ever?
 *
 *   SM1  SIGALRM comes while it is blocked, and sigprocmask(SIG_SETMASK) lets it
 *        in: its handler runs in that call, and the mask is empty afterwards.
 *   SM2  the same with SIG_UNBLOCK.
 *   SM3  two at once, SIGHUP and SIGALRM, each with both in its sa_mask, as
 *        syslogd has them; and then once more each.
 *   SM4  the same with sigsetmask.
 *   SM5  a blocked signal is pending: select waits its second, and does not say EINTR.
 *   SM6  an ignored one likewise.
 *   SM7  one that is caught ends a select.
 */
#include <stdio.h>
#include <errno.h>
#include <signal.h>
#include <sys/types.h>
#include <sys/time.h>
#include <unistd.h>

int hits, hups;

void
on_alrm(sig)
int sig;
{
	hits++;
}

void
on_hup(sig)
int sig;
{
	hups++;
}

sigset_t
masked()
{
	sigset_t m;

	sigprocmask(SIG_BLOCK, (sigset_t *)0, &m);
	return m;
}

void
say(name, ok)
char *name;
int ok;
{
	printf("%s hits=%d hups=%d mask=%lx %s\r\n", name, hits, hups, masked(), ok ? "ok" : "FAIL");
	sigsetmask(0L);			/* what is pending comes now */
	hits = hups = 0;
}

/* A second of select, with nothing to wait for: what it says, and errno. */
int
wait_one(e)
int *e;
{
	struct timeval tv;
	int n;

	tv.tv_sec = 1;
	tv.tv_usec = 0;
	errno = 0;
	n = select(0, (fd_set *)0, (fd_set *)0, (fd_set *)0, &tv);
	*e = n < 0 ? errno : 0;
	return n;
}

int
main()
{
	struct sigaction sa;
	sigset_t both, old, alrm;
	int n, e, first;

	sigemptyset(&alrm);
	sigaddset(&alrm, SIGALRM);
	both = alrm;
	sigaddset(&both, SIGHUP);
	signal(SIGALRM, on_alrm);

	sigprocmask(SIG_BLOCK, &alrm, &old);
	kill(getpid(), SIGALRM);
	first = hits;
	sigprocmask(SIG_SETMASK, &old, (sigset_t *)0);
	say("SM1", first == 0 && hits == 1 && masked() == 0);

	sigprocmask(SIG_BLOCK, &alrm, (sigset_t *)0);
	kill(getpid(), SIGALRM);
	sigprocmask(SIG_UNBLOCK, &alrm, (sigset_t *)0);
	say("SM2", hits == 1 && masked() == 0);

	sa.sa_mask = both;
	sa.sa_flags = 0;
	sa.sa_handler = on_alrm;
	sigaction(SIGALRM, &sa, (struct sigaction *)0);
	sa.sa_handler = on_hup;
	sigaction(SIGHUP, &sa, (struct sigaction *)0);
	for (n = 0; n < 2; n++) {
		sigprocmask(SIG_BLOCK, &both, &old);
		kill(getpid(), SIGHUP);
		kill(getpid(), SIGALRM);
		sigprocmask(SIG_SETMASK, &old, (sigset_t *)0);
	}
	say("SM3", hits == 2 && hups == 2 && masked() == 0);

	sigsetmask((long)both);
	kill(getpid(), SIGHUP);
	kill(getpid(), SIGALRM);
	sigsetmask(0L);
	say("SM4", hits == 1 && hups == 1 && masked() == 0);

	sigprocmask(SIG_BLOCK, &alrm, (sigset_t *)0);
	kill(getpid(), SIGALRM);
	n = wait_one(&e);
	printf("select=%d errno=%d ", n, e);
	say("SM5", n == 0 && hits == 0 && masked() == alrm);

	signal(SIGALRM, SIG_IGN);
	kill(getpid(), SIGALRM);
	n = wait_one(&e);
	printf("select=%d errno=%d ", n, e);
	say("SM6", n == 0 && hits == 0);

	signal(SIGALRM, on_alrm);
	alarm(1);
	{
		struct timeval tv;

		tv.tv_sec = 10;
		tv.tv_usec = 0;
		errno = 0;
		n = select(0, (fd_set *)0, (fd_set *)0, (fd_set *)0, &tv);
		e = n < 0 ? errno : 0;
	}
	printf("select=%d errno=%d ", n, e);
	say("SM7", n == -1 && e == EINTR && hits == 1);
	printf("SMDONE\r\n");
	return 0;
}
