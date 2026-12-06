/* SPDX-License-Identifier: BSD-2-Clause
 * SPDX-FileCopyrightText: Copyright (c) 2026 flux and the FGX contributors
 *
 * FGX-Provenance: none.  Original FGX code.  It relies on 2.10BSD's text
 * cache as src/kernel/tty/text.s carries it ("All text under 2.10 is sticky
 * in an LRU cache", sys/vm_text.c xfree): a program's code stays loaded
 * after its last process is gone.
 *
 * preload [-v] file ... -- load each program into memory without running it,
 * so that its first real start does not wait for the disk.  For each file a
 * child calls execload(), after which its exec loads the image and exits
 * with status 0 where the image would have started.
 */
#include <stdio.h>
#include <string.h>
#include <errno.h>
#include <unistd.h>
#include <sys/types.h>
#include <sys/stat.h>
#include <sys/time.h>

static int xerr;                /* the child's errno: vfork shares it */

static int
preload(path, vflag)
    char *path;
    int vflag;
{
    struct stat sb;
    struct timeval t0, t1;
    char *av[2];
    long cs;
    int pid, w, st;

    if (stat(path, &sb) < 0) {
        fprintf(stderr, "preload: %s: %s\n", path, strerror(errno));
        return 1;
    }
    if (vflag) {                /* the name first: the load takes a while */
        printf("%s: ", path);
        fflush(stdout);
    }
    gettimeofday(&t0, (struct timezone *)0);
    av[0] = path;
    av[1] = 0;
    xerr = 0;
    pid = vfork();
    if (pid < 0) {
        if (vflag)
            printf("not loaded\n");
        fprintf(stderr, "preload: %s: %s\n", path, strerror(errno));
        return 1;
    }
    if (pid == 0) {
        /* Without the mark the exec would run the program. */
        if (execload() == 0)
            execv(path, av);
        xerr = errno;
        _exit(127);
    }
    while ((w = wait(&st)) != pid && w >= 0)
        ;
    if (st != 0) {
        if (vflag)
            printf("not loaded\n");
        fprintf(stderr, "preload: %s: %s\n", path,
            xerr ? strerror(xerr) : "not loaded");
        return 1;
    }
    if (vflag) {
        gettimeofday(&t1, (struct timezone *)0);
        cs = (t1.tv_sec - t0.tv_sec) * 100L +
            (t1.tv_usec - t0.tv_usec) / 10000L;
        printf("%ld bytes, loaded in %ld.%02ld seconds\n",
            (long)sb.st_size, cs / 100L, cs % 100L);
        fflush(stdout);
    }
    return 0;
}

int
main(argc, argv)
    int argc;
    char **argv;
{
    int vflag, rc;

    vflag = 0;
    if (argc > 1 && strcmp(argv[1], "-v") == 0) {
        vflag = 1;
        argc--;
        argv++;
    }
    if (argc < 2) {
        fprintf(stderr, "usage: preload [-v] file ...\n");
        return 2;
    }
    rc = 0;
    while (--argc > 0)
        rc |= preload(*++argv, vflag);
    return rc;
}
