/* SPDX-License-Identifier: BSD-2-Clause
 * SPDX-FileCopyrightText: Copyright (c) 2026 flux and the FGX contributors
 *
 * FGX-Provenance: none.  Original FGX code.
 */
/* soundtick -- SYS_SOUND_TICK: the DOC's owner gets the 60 Hz tick.
 *
 *   soundtick        a routine that counts is called once a tick, is not when
 *                    it is turned off, and is gone after an exec with it on:
 *                        ST COUNT ok / ST OFF ok / ST EXEC ok
 *   soundtick after  (run by the above) the exec'd image: waits a second in
 *                    the banks the routine's image has left, turns one of its
 *                    own on, and exits with it on.
 *   soundtick owner  one is on, another task claims the DOC, and the routine's
 *                    task exits: the routine goes with it.  The claimer looks
 *                    at the count, in the banks that task has left:
 *                        ST OWNER ok
 *   soundtick claim BANK OFFSET   (run by the above) that claimer.
 *
 * Every wrong answer prints ST ... FAIL with what was seen. */
#include <stdio.h>
#include <stdlib.h>
#include <fgx.h>

int execv();

extern int __asm_w0, __asm_w1;
extern long __syscall();

int counted;                    /* the assembly names it */

/* The routine, and where it is: __asm_w0 its offset, __asm_w1 its bank.  It is
 * called with any data bank, so it has its own in its code. */
static int
where()
{
    __asm("BRL @in",
        "@tick", "PHB", "SEP #$20", "MX %10", "@bank", "LDA #0", "PHA", "PLB",
        "REP #$20", "MX %00", "INC counted", "PLB", "RTL",
        "@in", "PHB", "PHB", "SEP #$20", "MX %10", "PLA", "PHK", "PLB",
        "STA |@bank+1", "PLB", "PHK", "PLA", "STA __asm_w1", "STZ __asm_w1+1",
        "REP #$20", "MX %00", "LDA #@tick", "STA __asm_w0");
    return (0);
}

static int
tick(on)
int on;
{
    where();
    __syscall(137, __asm_w0, on ? __asm_w1 : 0, 0);     /* SYS_SOUND_TICK */
    return (0);
}

static int
pass(n)
int n;
{
    long t;

    t = ticks() + n;
    while (ticks() < t)
        ;
    return (0);
}

/* The DOC is claimed while the parent's routine is on, and the parent exits. */
static int
claim(p)
int *p;
{
    int n;

    __syscall(86, 0, 0, 0);                             /* SYS_SOUND_CLAIM */
    n = *p;
    pass(30);
    if (*p == n)
        printf("ST OWNER FAIL the routine did not run\n");
    pass(120);                  /* the parent has exited */
    n = *p;
    pass(30);
    if (*p != n)
        printf("ST OWNER FAIL %d calls after the exit\n", *p - n);
    else
        printf("ST OWNER ok\n");
    return (0);
}

static int
owner()
{
    static char bank[8], off[8];
    static char *args[5];
    long a;

    a = (long)&counted;
    sprintf(bank, "%d", (int)(a >> 16));
    sprintf(off, "%u", (unsigned)a);
    args[0] = "/testbin/soundtick";
    args[1] = "claim";
    args[2] = bank;
    args[3] = off;
    args[4] = 0;
    tick(1);
    if (vfork() == 0) {
        execv(args[0], args);
        _exit(1);
    }
    pass(90);
    return (0);                 /* with it on */
}

int
main(argc, argv)
int argc;
char **argv;
{
    static char *args[3];
    int n;

    if (argc > 3)
        return (claim((int *)(((long)atoi(argv[2]) << 16) |
            (unsigned long)(unsigned)atol(argv[3]))));
    if (argc > 1 && argv[1][0] == 'o')
        return (owner());
    if (argc > 1) {
        pass(60);
        printf("ST EXEC ok\n");
        tick(1);
        return (0);
    }
    pass(1);                    /* from the start of a tick */
    tick(1);
    pass(60);
    n = counted;
    if (n < 59 || n > 61)
        printf("ST COUNT FAIL %d in 60 ticks\n", n);
    else
        printf("ST COUNT ok\n");
    tick(0);
    n = counted;
    pass(30);
    if (counted != n)
        printf("ST OFF FAIL %d more\n", counted - n);
    else
        printf("ST OFF ok\n");
    tick(1);
    args[0] = "/testbin/soundtick";
    args[1] = "after";
    args[2] = 0;
    fflush(stdout);
    execv(args[0], args);
    printf("ST EXEC FAIL no exec\n");
    return (1);
}
