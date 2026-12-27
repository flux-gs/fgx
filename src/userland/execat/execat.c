/* SPDX-License-Identifier: BSD-2-Clause
 * SPDX-FileCopyrightText: Copyright (c) 2026 flux and the FGX contributors
 *
 * FGX-Provenance: none.  Original FGX code.
 */
/* execat -- exec a program at an agreed time.
 *
 *   execat [-s] [-t] EPOCH TICKS PATH [ARG...]
 *
 * Waits until the clock reads EPOCH seconds plus TICKS sixtieths, then execs
 * PATH with the arguments given.  With -s it spawns PATH instead, waits for
 * it and exits with its status.
 *
 * -t reports how late the process was when it got to make the call: "RACE
 * ONTIME" if within EXECAT_SLACK ticks of the time asked for, else "RACE LATE
 * <ticks>".  A process is late when something else held the machine across
 * its start time -- another program's load, on a kernel whose exec does not
 * yield.
 *
 * Two of these started with the same EPOCH begin their execs a known number
 * of ticks apart, each from a process of its own, which is how the exec tests
 * get two program loads in progress at once.  The wait is a busy poll, so the
 * later one is runnable the whole time the earlier one loads. */
#include <stdio.h>
#include <sys/types.h>
#include <sys/time.h>
#include <sys/wait.h>
#include <fgx.h>

long atol();
int atoi();
int execv();
void exit();

#define EXECAT_SLACK 20     /* ticks: a third of a second */

static char *av[16];

int
main(argc, argv)
int argc;
char **argv;
{
    struct timeval tv;
    long sec, usec;
    long late;
    int spawn, tell, i, pid, st;

    spawn = tell = 0;
    while (argc > 1 && argv[1][0] == '-') {
        if (argv[1][1] == 's')
            spawn = 1;
        else if (argv[1][1] == 't')
            tell = 1;
        argc--;
        argv++;
    }
    if (argc < 4) {
        printf("usage: execat [-s] [-t] epoch ticks path [arg...]\n");
        exit(2);
    }
    sec = atol(argv[1]);
    usec = (long)atoi(argv[2]) * 16667L;
    sec += usec / 1000000L;
    usec %= 1000000L;
    for (;;) {
        gettimeofday(&tv, (struct timezone *)0);
        if (tv.tv_sec > sec || (tv.tv_sec == sec && tv.tv_usec >= usec))
            break;
        /* Asleep, not in a loop: two that wait here would share the processor,
         * and which has it when its time comes would be chance. */
        tv.tv_sec = sec - tv.tv_sec;
        tv.tv_usec = usec - tv.tv_usec;
        if (tv.tv_usec < 0) {
            tv.tv_usec += 1000000L;
            tv.tv_sec--;
        }
        select(0, (fd_set *)0, (fd_set *)0, (fd_set *)0, &tv);
    }
    if (tell) {
        late = (tv.tv_sec - sec) * 60L + (tv.tv_usec - usec) / 16667L;
        if (late <= EXECAT_SLACK)
            printf("RACE ONTIME\n");
        else
            printf("RACE LATE %ld\n", late);
        fflush(stdout);
    }
    for (i = 0; i < 15 && i + 3 < argc; i++)
        av[i] = argv[i + 3];
    av[i] = (char *)0;
    if (spawn) {
        pid = spawnv(argv[3], av);
        if (pid < 0) {
            printf("execat: spawn %s failed\n", argv[3]);
            exit(126);
        }
        st = 0;
        while (wait(&st) != pid)
            ;
        exit(WIFEXITED(st) ? WEXITSTATUS(st) : 128 + WTERMSIG(st));
    }
    execv(argv[3], av);
    printf("execat: exec %s failed\n", argv[3]);
    exit(126);
}
