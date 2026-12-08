/* SPDX-License-Identifier: BSD-2-Clause
 * SPDX-FileCopyrightText: Copyright (c) 2026 flux and the FGX contributors
 *
 * FGX-Provenance: none.  Original FGX code.
 */
/* execleak -- execs that fail, each twice in one process, then one that works.
 *
 * A failed exec has to give back everything it took: the kernel's exec area,
 * the lock on the program file, the text-table entry it claimed.  The second
 * attempt at each case is what finds a leak -- the kernel halts on a task that
 * still holds an exec area, and a file left locked hangs the next open of it.
 *
 *   missing     no such file
 *   noexec      a file without the execute bit
 *   notext      an executable file that is not a program
 *   trunc       the first half of /testbin/ldbig: the load fails partway
 *
 * Each prints "EL <case> <n> errno <e>".  Then two processes exec the
 * truncated file at once (ldrace), and last this process execs
 * /testbin/ldsmall, which prints "LDOK small". */
#include <stdio.h>
#include <fcntl.h>
#include <errno.h>
#include <sys/wait.h>

int vfork();
int execv();
int wait();
int chmod();
void _exit();
void exit();

static char *av[4];
static char buf[512];

static void
try(name, path)
char *name, *path;
{
    int n;

    for (n = 1; n <= 2; n++) {
        av[0] = path;
        av[1] = (char *)0;
        errno = 0;
        execv(path, av);
        printf("EL %s %d errno %d\n", name, n, errno);
    }
}

static void
mkfile(path, mode, half)
char *path;
int mode, half;
{
    int in, out, n;
    long left;

    out = open(path, O_WRONLY | O_CREAT | O_TRUNC, 0644);
    if (out < 0) {
        printf("EL cannot make %s\n", path);
        exit(1);
    }
    if (half) {
        in = open("/testbin/ldbig", O_RDONLY);
        left = 60000L;
        while (left > 0 && (n = read(in, buf, sizeof buf)) > 0) {
            write(out, buf, n);
            left -= n;
        }
        close(in);
    } else
        write(out, "not a program\n", 14);
    close(out);
    chmod(path, mode);
}

int
main()
{
    int pid, st;

    try("missing", "/testbin/nosuchprog");
    mkfile("/tmp/ldnox", 0644, 0);
    try("noexec", "/tmp/ldnox");
    mkfile("/tmp/ldtext", 0755, 0);
    try("notext", "/tmp/ldtext");
    mkfile("/tmp/ldtrunc", 0755, 1);
    try("trunc", "/tmp/ldtrunc");

    pid = vfork();
    if (pid == 0) {
        av[0] = "ldrace";
        av[1] = "/tmp/ldtrunc";
        av[2] = "/tmp/ldtrunc";
        av[3] = (char *)0;
        execv("/testbin/ldrace", av);
        _exit(127);
    }
    while (wait(&st) != pid)
        ;
    printf("EL DONE\n");
    fflush(stdout);
    av[0] = "ldsmall";
    av[1] = (char *)0;
    execv("/testbin/ldsmall", av);
    printf("EL final exec failed errno %d\n", errno);
    exit(1);
}
