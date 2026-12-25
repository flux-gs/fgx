/* SPDX-License-Identifier: BSD-2-Clause
 * SPDX-FileCopyrightText: Copyright (c) 2026 flux and the FGX contributors
 *
 * FGX-Provenance: 2.11BSD ps(1)
 *   The options, the choice and order of processes and the listings are those of
 *   vendor/2.11BSD/usr/bin/ps.c; the code is FGX's.
 *   Copyright (c) 1980 Regents of the University of California.
 *   All rights reserved.
 *   UCB notice retained per the BSD license; FGX changes are BSD-2-Clause
 *   (see LICENSE / docs/PROVENANCE.md).
 */
/*
 * ps - process status, 2.11BSD's options and listings (vendor/2.11BSD/usr/bin/
 * ps.c) over procs(2): which processes are shown, their order (by terminal, then
 * by number), the terminal's two letters and the heads are upstream's.
 *
 * Upstream reads the proc table, each u-area and each argument list through
 * /dev/kmem and /dev/mem.  procs() gives one record for each process, without
 * flags, address, wait channel and arguments, so `l' has no F, CPU, ADDR and WCHAN,
 * and the command is always the short name upstream shows with `c'.  k, n, r and U
 * are not there.
 *
 * `v' is FGX's memory listing, where 4.3BSD's shows paging:
 *   STK   pages of bank 0 reserved for the stack, guard page included
 *   HWM   bytes of them touched so far; `-' where that is not measured
 *   HEAP  bytes the C heap had left at its tightest; `-' without a data bank
 * and the stack arena's own count under it.
 */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>
#include <pwd.h>
#include <sys/types.h>
#include <sys/time.h>
#include <sys/sysctl.h>
#include <fgx.h>              /* struct procinfo, the kernel's PI_* layout */

struct procinfo plist[NPROCREC];        /* static: a stack is small here */
int order[NPROCREC];
int aflg, gflg, lflg, uflg, vflg, xflg;
int hz = 60;

/* The two letters ps has for a terminal: co, v1, p0; ? for none. */
static char *shorttty(char *s)
{
    static char t[3];

    if (strncmp(s, "tty", 3) == 0)
        s += 3;
    t[0] = s[0] ? s[0] : '?';
    t[1] = s[0] ? s[1] : 0;
    return t;
}

static char stchar(int s)
{
    if (s == 1 || s == 2) return 'R';   /* READY / RUNNING */
    if (s == 3) return 'S';             /* BLOCKED (sleeping) */
    if (s == 4) return 'Z';             /* ZOMBIE */
    if (s == 5) return 'T';             /* STOPPED */
    if (s == 6) return 'I';             /* IDL: being created */
    return '?';
}

/* Upstream's pscomp: by terminal, then by process number. */
static int before(struct procinfo *a, struct procinfo *b)
{
    int c;

    c = strncmp(a->ttyname, b->ttyname, PROC_TTY_MAX);
    return c ? c < 0 : a->pid < b->pid;
}

static char *username(int uid)
{
    static int last = -1;
    static char name[9];
    struct passwd *pw;

    if (uid != last) {
        if ((pw = getpwuid(uid)) != 0)
            strncpy(name, pw->pw_name, 8);
        else
            sprintf(name, "%u", uid);
        last = uid;
    }
    return name;
}

static void line(struct procinfo *p)
{
    long tm;
    int nice, kb;

    if (vflg) {
        printf("%5d %5d  %c ", p->pid, p->ppid, stchar(p->state));
        if (p->stksize == 0)
            printf("    -      -");
        else if (p->stkhwm == 0)
            printf("%5d      -", p->stksize >> 8);
        else
            printf("%5d %6d", p->stksize >> 8, p->stkhwm);
        if (p->heaphwm == 0)
            printf("      -");
        else                            /* $FFF8 is the heap's limit */
            printf(" %6u", 0xFFF8 - p->heaphwm);
    } else {
        nice = (p->pri - 4) * 5;        /* the kernel's kern_nice */
        kb = (int)(((long)p->heaphwm + p->stksize + 1023) >> 10);
        if (lflg)
            printf(" %c%6u%6u%6u%6u%4d%5d%4d", stchar(p->state), p->uid, p->pid,
                   p->ppid, p->pgid, p->pri, nice, kb);
        else if (uflg)
            printf("%-8.8s%6u%4d%4d %c", username(p->uid), p->pid, nice, kb,
                   stchar(p->state));
        else
            printf("%6u", p->pid);
        tm = (p->utime + p->stime + hz / 2) / hz;
        printf(" %-3s%3ld:%02ld", shorttty(p->ttyname), tm / 60, tm % 60);
    }
    printf(" %.*s\n", PROC_NAME_MAX, p->state == 4 ? "<defunct>" : p->name);
}

int main(int argc, char **argv)
{
    struct clockinfo ci;
    size_t size;
    int mib[2];
    char *s, *tty;
    int n, i, j, k, uid, euid, pid, some;
    struct procinfo *p;

    tty = 0;
    pid = -1;
    for (s = argc > 1 ? argv[1] : ""; *s; s++)
        switch (*s) {
        case '-': case 'c': case 'w':   /* c and w: the name is short as it is */
            break;
        case 'a': aflg++; break;
        case 'g': gflg++; break;
        case 'l': lflg++; break;
        case 'u': uflg++; break;
        case 'v': vflg++; break;
        case 'x': xflg++; break;
        case 't':
            tty = s + 1;
            if (strncmp(tty, "tty", 3) == 0)
                tty += 3;
            aflg++;
            gflg++;
            if (*tty == '?')
                xflg++;
            s += strlen(s) - 1;
            break;
        default:
            if (*s < '0' || *s > '9') {
                fprintf(stderr, "usage: ps [ -acgluvwx ] [ -t tty ] [ # ]\n");
                return 1;
            }
            pid = atoi(s);
            aflg++;
            xflg++;
            s += strlen(s) - 1;
        }
    if (tty && *tty == 0 && argc > 2) { /* `ps -t p0' as well as `ps -tp0' */
        tty = argv[2];
        if (strncmp(tty, "tty", 3) == 0)
            tty += 3;
        if (*tty == '?')
            xflg++;
    } else if (!tty && pid < 0 && argc > 2 && atoi(argv[2]) > 0) {
        pid = atoi(argv[2]);
        aflg++;
        xflg++;
    }
    mib[0] = CTL_KERN;
    mib[1] = KERN_CLOCKRATE;
    size = sizeof(ci);
    if (sysctl(mib, 2, (char *)&ci, &size, NULL, 0) >= 0 && ci.hz > 0)
        hz = ci.hz;

    n = procs((char *)plist, NPROCREC);
    uid = getuid();
    euid = geteuid();
    for (i = some = 0; i < n; i++) {
        p = &plist[i];
        if (pid >= 0 && p->pid != pid)
            continue;
        if (tty && strncmp(shorttty(p->ttyname), tty, 2) != 0)
            continue;
        if (p->ttyname[0] == 0 && !xflg)
            continue;
        if (!gflg && !xflg && p->ppid == 1)     /* init's own children */
            continue;
        if (p->uid != uid && p->uid != euid && !aflg)
            continue;
        for (j = some++; j > 0 && before(p, &plist[order[j - 1]]); j--)
            order[j] = order[j - 1];
        order[j] = i;
    }
    if (vflg)
        printf("  PID  PPID ST   STK    HWM   HEAP COMMAND\n");
    else
        printf("%s TTY  TIME COMMAND\n", lflg ?
               " S   UID   PID  PPID  PGRP PRI NICE  SZ" :
               uflg ? "USER       PID NICE SZ S" : "   PID");
    for (k = 0; k < some; k++)
        line(&plist[order[k]]);
    if (vflg)
        for (i = 0; i < n; i++)
            if (plist[i].pid == 0)
                printf("stack arena: %d/%d pages used\n", plist[i].arena_used,
                       plist[i].arena_used + plist[i].arena_free);
    return some == 0;
}
