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
 *
 * Every wrong answer prints ST ... FAIL with what was seen. */
#include <stdio.h>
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

int
main(argc, argv)
int argc;
char **argv;
{
    static char *args[3];
    int n;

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
