/* SPDX-License-Identifier: BSD-2-Clause
 * SPDX-FileCopyrightText: Copyright (c) 2026 flux and the FGX contributors
 *
 * FGX-Provenance: none.  Original FGX code.
 */
/* fdact -- a spawn that sleeps inside its file actions, with other work going
 * on.
 *
 * A spawn applies its file actions to the CHILD's descriptors from inside the
 * parent's system call, and for that the kernel points descriptor work at the
 * child (_fdOwnerPid, _kCttyTarget).  An OPEN action can sleep: here it opens
 * /testbin/ldbig while another process is loading that file, which keeps it
 * locked for some tenths of a second.  Two things must hold while the spawner sleeps.
 *
 *   - Nobody else's descriptor calls land on the child.  A third process
 *     (fdact loop) closes descriptor 0 and reopens it on /etc/passwd as fast
 *     as it can; the child (fdact chk) then reports whether its own
 *     descriptor 0 is still the terminal it was given.
 *   - The child's argument frame is where its stack is.  The other process's
 *     exec may park the child's stack while the spawner sleeps; ldbig and the
 *     child both run afterwards, and ldbig checks its own image.
 *
 *   fdact            the whole test.  Prints "FDX P slept" if the spawn took as
 *                    long as a sleeping action makes it ("FDX P NOSLEEP <ms>"
 *                    if not: the run shows nothing), and "FDX DONE" at the end.
 *   fdact loop T     the third process: from time T, for three seconds.
 *                    "FDX T ok <rounds>", or "FDX T FAIL <call> errno <e>".
 *   fdact chk        the child.  "FDX C ok", or "FDX C FAIL mode <octal>".
 */
#include <stdio.h>
#include <fcntl.h>
#include <errno.h>
#include <sys/types.h>
#include <sys/stat.h>
#include <sys/time.h>
#include <sys/wait.h>
#include <fgx.h>

long time();
long atol();
int vfork();
int execv();
int wait();
void _exit();
void exit();

static char tbuf[16];
static char *av[8];
static char *sav[3];
static char path[] = "/testbin/ldbig";
static unsigned char fa[16];
static char buf[16];

static void
until(sec, usec)
long sec, usec;
{
    struct timeval tv;

    /* Asleep, not in a loop: a process that has computed comes after the two it
     * is to catch at work. */
    for (;;) {
        gettimeofday(&tv, (struct timezone *)0);
        if (tv.tv_sec > sec || (tv.tv_sec == sec && tv.tv_usec >= usec))
            return;
        tv.tv_sec = sec - tv.tv_sec;
        tv.tv_usec = usec - tv.tv_usec;
        if (tv.tv_usec < 0) {
            tv.tv_usec += 1000000L;
            tv.tv_sec--;
        }
        select(0, (fd_set *)0, (fd_set *)0, (fd_set *)0, &tv);
    }
}

static int
loop(t)
long t;
{
    struct timeval tv;
    long n;
    int fd;

    until(t, 0L);
    for (n = 0; ; n++) {
        gettimeofday(&tv, (struct timezone *)0);
        if (tv.tv_sec >= t + 3)
            break;
        close(0);
        fd = open("/etc/passwd", O_RDONLY);
        if (fd != 0) {
            printf("FDX T FAIL open %d errno %d\n", fd, errno);
            return (1);
        }
        if (read(0, buf, 16) != 16) {
            printf("FDX T FAIL read errno %d\n", errno);
            return (1);
        }
    }
    printf("FDX T ok %ld\n", n);
    return (0);
}

static int
chk()
{
    struct stat sb;

    if (fstat(0, &sb) < 0 || (sb.st_mode & S_IFMT) != S_IFCHR) {
        printf("FDX C FAIL mode %o\n", (unsigned)sb.st_mode);
        return (1);
    }
    printf("FDX C ok\n");
    return (0);
}

static void
launch()
{
    if (vfork() == 0) {
        execv("/testbin/execat", av);
        _exit(127);
    }
}

int
main(argc, argv)
int argc;
char **argv;
{
    struct timeval t0, t1;
    long t, ms;
    int n, st, pid;

    if (argc > 2)
        exit(loop(atol(argv[2])));
    if (argc > 1)
        exit(chk());

    t = time((long *)0) + 3;
    sprintf(tbuf, "%ld", t);

    /* The looping process is started FIRST, so its task slot is the next
     * one after this process's and the scheduler turns to it first when the
     * spawn below goes to sleep.  The loading process is in exec, and a task
     * in spawn or exec has its own copy of the two cells put back when it is
     * switched in; the loop is the one that would see the spawner's. */
    av[0] = "execat";
    av[1] = tbuf;
    av[2] = "0";
    av[3] = "/testbin/fdact";
    av[4] = "loop";
    av[5] = tbuf;
    av[6] = (char *)0;
    launch();

    av[3] = "/testbin/ldbig";
    av[4] = (char *)0;
    launch();

    /* OPEN /testbin/ldbig as the child's descriptor 5, then END. */
    fa[0] = 1;
    fa[1] = 5;
    fa[2] = (unsigned char)((unsigned)path & 0xFF);
    fa[3] = (unsigned char)((unsigned)path >> 8);
    fa[4] = O_RDONLY;
    fa[5] = 0;
    fa[6] = 0;

    /* Three ticks in, the load has the file locked and most of its work still
     * to do.  The spawn must then take that long, where one of a file that nobody
     * holds takes two ticks: if it does not, the action never slept and this run
     * shows nothing. */
    until(t, 50000L);
    sav[0] = "fdact";
    sav[1] = "chk";
    sav[2] = (char *)0;
    gettimeofday(&t0, (struct timezone *)0);
    pid = spawnx("/testbin/fdact", sav, fa);
    gettimeofday(&t1, (struct timezone *)0);
    if (pid < 0)
        printf("FDX spawnx failed errno %d\n", errno);
    ms = (t1.tv_sec - t0.tv_sec) * 1000L + (t1.tv_usec - t0.tv_usec) / 1000L;
    if (ms >= 100L)
        printf("FDX P slept\n");
    else
        printf("FDX P NOSLEEP %ld ms\n", ms);
    for (n = 0; n < 3; n++)
        if (wait(&st) < 0)
            break;
    printf("FDX DONE\n");
    exit(0);
}
