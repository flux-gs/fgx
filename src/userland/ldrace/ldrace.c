/* SPDX-License-Identifier: BSD-2-Clause
 * SPDX-FileCopyrightText: Copyright (c) 2026 flux and the FGX contributors
 *
 * FGX-Provenance: none.  Original FGX code.
 */
/* ldrace -- start two program loads a few ticks apart and report the outcome.
 *
 *   ldrace [-s] A B [BARG...]
 *   ldrace -k A
 *
 * Starts "execat T 0 A" and "execat -t T 3 B BARG...", T three seconds from
 * now, waits for both and prints
 *
 *     RACE FIRST A|B          which one exited first
 *     RACE DONE <a> <b>       their exit statuses (128 + signal if killed)
 *
 * B is due to begin its exec three ticks after A does, from a process of its
 * own.  Its execat prints "RACE ONTIME" if it got to, and "RACE LATE <ticks>"
 * if A's load held the machine past that time.  So ONTIME, with A a program
 * that takes a second to load, says B's exec began while A's load was still
 * in progress.  (Which one exits first says nothing: an exec ends by entering
 * the scheduler, so the other process runs next either way.)
 *
 * -s  both use spawn in place of exec (execat -s).
 * -k  no B: A's process is sent SIGKILL three ticks after T, and only
 *     "RACE DONE <a>" is printed. */
#include <stdio.h>
#include <signal.h>
#include <sys/time.h>
#include <sys/wait.h>

long time();
int vfork();
int execv();
void _exit();
void exit();

static char tbuf[16];
static char *ava[8];
static char *avb[20];

static int
launch(av)
char **av;
{
    int pid;

    pid = vfork();
    if (pid == 0) {
        execv("/testbin/execat", av);
        _exit(127);
    }
    return (pid);
}

static int
code(st)
int st;
{
    return (WIFEXITED(st) ? WEXITSTATUS(st) : 128 + WTERMSIG(st));
}

int
main(argc, argv)
int argc;
char **argv;
{
    struct timeval tv;
    long t;
    int spawn, killa, i, n, pa, pb, p, st, sa, sb, first;

    spawn = killa = 0;
    while (argc > 1 && argv[1][0] == '-') {
        if (argv[1][1] == 's')
            spawn = 1;
        else if (argv[1][1] == 'k')
            killa = 1;
        argc--;
        argv++;
    }
    if (argc < 2 || (!killa && argc < 3)) {
        printf("usage: ldrace [-s] A B [BARG...] | ldrace -k A\n");
        exit(2);
    }
    t = time((long *)0) + 3;
    sprintf(tbuf, "%ld", t);

    n = 0;
    ava[n++] = "execat";
    if (spawn)
        ava[n++] = "-s";
    ava[n++] = tbuf;
    ava[n++] = "0";
    ava[n++] = argv[1];
    ava[n] = (char *)0;
    pa = launch(ava);

    pb = -1;
    if (!killa) {
        n = 0;
        avb[n++] = "execat";
        if (spawn)
            avb[n++] = "-s";
        avb[n++] = "-t";
        avb[n++] = tbuf;
        avb[n++] = "3";
        for (i = 2; i < argc && n < 19; i++)
            avb[n++] = argv[i];
        avb[n] = (char *)0;
        pb = launch(avb);
    } else {
        for (;;) {
            gettimeofday(&tv, (struct timezone *)0);
            if (tv.tv_sec > t || (tv.tv_sec == t && tv.tv_usec >= 50000L))
                break;
        }
        kill(pa, SIGKILL);
    }

    sa = sb = -1;
    first = 0;
    for (n = killa ? 1 : 2; n > 0; ) {
        st = 0;
        p = wait(&st);
        if (p < 0)
            break;
        if (p == pa) {
            sa = code(st);
            if (first == 0)
                first = 'A';
            n--;
        } else if (p == pb) {
            sb = code(st);
            if (first == 0)
                first = 'B';
            n--;
        }
    }
    if (killa) {
        printf("RACE DONE %d\n", sa);
    } else {
        printf("RACE FIRST %c\n", first);
        printf("RACE DONE %d %d\n", sa, sb);
    }
    exit(0);
}
