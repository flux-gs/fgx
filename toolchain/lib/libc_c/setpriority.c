/* SPDX-License-Identifier: BSD-2-Clause
 * SPDX-FileCopyrightText: Copyright (c) 2026 flux and the FGX contributors
 *
 * getpriority(2), setpriority(2).  The kernel knows one process at a time, as
 * the sysctl name kern.nice; the walk over a process group's or a user's, which
 * 2.11BSD's kernel makes over allproc (usr/sys/sys/kern_resource.c), is made
 * here over SYS_PROCS's records, which are procs()'s (libfgx).
 */
#include <errno.h>
#include <fgx.h>
#include <stdlib.h>
#include <unistd.h>
#include <sys/resource.h>
#include <sys/sysctl.h>

#define NICE_ASK     100             /* the kernel's */
#define NICE_PROCS  33              /* more than there can be, and the kernel's own */

/* One process's, set to n unless that is NICE_ASK.  Its old one, or NICE_ASK and errno. */
static int __prio1(int pid, int n)
{
    int mib[2], new[2], old;
    unsigned len;

    mib[0] = CTL_KERN;
    mib[1] = KERN_NICE;
    new[0] = pid;
    new[1] = n;
    len = sizeof old;
    if (sysctl(mib, 2, &old, &len, new, sizeof new) < 0)
        return NICE_ASK;
    return old;
}

/* Every process meant: set, if n is not NICE_ASK.  The lowest old one, or NICE_ASK. */
static int __prioall(int which, int who, int n)
{
    struct procinfo *p;
    int i, k, got, low, err;

    if (which == PRIO_PROCESS)
        return __prio1(who, n);
    if (which != PRIO_PGRP && which != PRIO_USER) {
        errno = EINVAL;
        return NICE_ASK;
    }
    if (who == 0)
        who = which == PRIO_PGRP ? getpgrp(0) : getuid();
    if ((p = (struct procinfo *)malloc(NICE_PROCS * sizeof *p)) == 0)
        return NICE_ASK;
    k = (int)__syscall_db(87, (unsigned)((unsigned long)p >> 16),
        (unsigned)(unsigned long)p, NICE_PROCS, 0);             /* SYS_PROCS */
    low = NICE_ASK;
    err = ESRCH;
    for (i = 0; i < k; i++) {
        if (p[i].pid == 0 || (which == PRIO_PGRP ? p[i].pgid : p[i].uid) != who)
            continue;
        errno = 0;
        got = __prio1(p[i].pid, n);
        if (got < low)
            low = got;
        if (errno)
            err = errno;
    }
    free((char *)p);
    if (low == NICE_ASK || (n != NICE_ASK && err != ESRCH)) {
        errno = err;
        return NICE_ASK;
    }
    return low;
}

/* A value of -1 is one a process can have: a caller clears errno first. */
int getpriority(int which, int who)
{
    int n;

    n = __prioall(which, who, NICE_ASK);
    return n == NICE_ASK ? -1 : n;
}

int setpriority(int which, int who, int prio)
{
    return __prioall(which, who, prio < PRIO_MIN ? PRIO_MIN :
        prio > PRIO_MAX ? PRIO_MAX : prio) == NICE_ASK ? -1 : 0;
}
