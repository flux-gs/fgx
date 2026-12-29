/* SPDX-License-Identifier: BSD-2-Clause
 * SPDX-FileCopyrightText: Copyright (c) 1987, 1990, 1993
 *   The Regents of the University of California.  All rights reserved.
 *
 * FGX-Provenance: 2.11BSD update(8)
 *   Ported from update.c 8.1.1 (2.11BSD) 1999/10/24, vendored at
 *   vendor/2.11BSD/usr/usr.sbin/update/update.c.  UCB notice retained per the
 *   BSD license; FGX changes are BSD-2-Clause (see LICENSE /
 *   docs/PROVENANCE.md).
 *
 * update - write back what the system changed, a block at a time, forever.
 *
 * WHAT IT IS FOR.  A dirty buffer reaches the disk when something needs the
 * buffer back, and a superblock when its allocation batch fills.  Neither is a
 * clock, so a machine that is merely RUNNING never writes back what it changed:
 * the boot itself allocates one block for /etc/utmp, and a volume powered off
 * at the prompt records that block as free while an inode owns it.  This is the
 * clock.  update.8's whole specification is one sentence -- "executes the
 * sync(2) primitive every 30 seconds" -- and the interval is upstream's.
 *
 * UPSTREAM'S SHAPE: daemon(0, 0), a repeating setitimer(ITIMER_REAL) and
 * sigsuspend.  Upstream's handler is sync() on a 30-second timer.
 *
 * THE DELTA: the timer is one second, and each second the machine has been
 * mostly IDLE this writes what is dirty ONE BLOCK AT A TIME through
 * syncstep(2), sleeping a tick between blocks; the full sync(2) still runs
 * every thirtieth second, busy or not.  A disk transfer
 * here is synchronous and nothing else runs during one, so upstream's single
 * sync of thirty seconds' changes holds the whole machine for as long as the
 * writes take -- most of a second after a login.  A block at a time, another
 * process waits for one transfer at most, and a change is on the disk within a
 * second or two of being made rather than within thirty.
 *
 * A MACHINE THAT COMPUTES IS NOT ASKED EVERY SECOND whether it is idle.  Waking
 * this is not cheap there: a large program's stack is laid over sleepers' when
 * bank 0 has no free run for it (_Uimg_Overlap, src/kernel/task.s), and if this
 * is one of them, each waking copies that program's stack out and in again,
 * some 20 ms at 10 MHz, which a game shows.  So after a busy second it waits
 * two, then four, then BUSYSECS; an idle look sets it back to one.
 *
 * Upstream's 4.3BSD-Reno arm also opens the directories in pathnames.h's
 * `fillst' to hold them in the buffer cache.  2.11BSD's does not, and neither
 * does this.
 */
#if	!defined(lint) && defined(DOSCCS)
static char copyright[] =
"@(#) Copyright (c) 1987, 1990, 1993\n\
	The Regents of the University of California.  All rights reserved.\n";

static char sccsid[] = "@(#)update.c	8.1.1 (2.11BSD) 1999/10/24";
#endif

#include <sys/time.h>
#include <signal.h>
#include <stdio.h>
#include <unistd.h>
#include <sys/types.h>
#include <sys/sysctl.h>
#include <sys/dk.h>
#include <sys/vmparam.h>

#define	SYNCSECS	30	/* upstream's period, for the full sync */
#define	BUSYSECS	8	/* the longest between two looks at a busy machine */

void every();

main()
{
	sigset_t set;
	void tick();
	int n, secs, next;

	daemon(0, 0);

	(void)signal(SIGALRM, tick);

	every(secs = 1);
	(void)sigemptyset(&set);
	for (n = 0;;) {
		sigsuspend(&set);
		n += secs;
		if (idle()) {
			while (syncstep() > 0)
				(void)nanosleep(1);
			next = 1;
		} else if ((next = secs * 2) > BUSYSECS)
			next = BUSYSECS;
		if (n >= SYNCSECS) {
			n = 0;
			(void)sync();
		}
		if (next > SYNCSECS - n)	/* the full sync keeps its time */
			next = SYNCSECS - n;
		if (next != secs)
			every(secs = next);
	}
	/* NOTREACHED */
}

/* An alarm every `secs' seconds from now.  It repeats, so that one that comes
 * before the sigsuspend it was for costs a wait and not the daemon. */
void
every(secs)
	int secs;
{
	struct itimerval value;

	value.it_interval.tv_sec = secs;
	value.it_interval.tv_usec = 0;
	value.it_value = value.it_interval;
	if (setitimer(ITIMER_REAL, &value, NULL)) {
		perror("update: setitimer");
		exit(1);
	}
}

/* Was the machine idle for most of the time since the last call?  The kernel charges
 * every clock tick to one of cp_time's states (vm.cp_time, as vmstat reads it);
 * this compares the idle count with the last call's.  A machine that is busy
 * is left alone -- a block written now is a block a running program waits
 * for, and one it is still changing -- and gets the full sync on its period. */
int
idle()
{
	static long last[CPUSTATES];
	long now[CPUSTATES];
	int name[2], i;
	size_t len;
	long all, idl;

	name[0] = CTL_VM;
	name[1] = VM_CPTIME;
	len = sizeof now;
	if (sysctl(name, 2, (char *)now, &len, (char *)0, 0) < 0)
		return (1);
	all = 0;
	for (i = 0; i < CPUSTATES; i++) {
		all += now[i] - last[i];
		if (i == CP_IDLE)
			idl = now[i] - last[i];
		last[i] = now[i];
	}
	return (idl * 2 >= all);
}

/* The alarm has only to end the sigsuspend. */
void
tick()
{
}
