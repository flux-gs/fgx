/* wait3(2): the BSD reap-with-usage, added for the tcsh port (sh.proc's job
 * control calls it, and it was the one unresolved symbol in the tcsh link).
 *
 * Two things are pinned here, and the first is the one that has bitten twice:
 *
 * 1. STATUS INTO A STACK LOCAL.  tcsh does `wait3(&w, ...)` with a stack-local
 *    `union wait w`, so &w is a bank-0 hardware-stack address.  Handing that
 *    pointer to the kernel DROPS its bank and the status lands at that offset
 *    in the caller's DATA bank instead -- which is exactly how every bsh `$?`
 *    read 0 (fixed 6343b62f), and it is invisible if the fixture uses a global.
 *    So `st` below is deliberately a LOCAL, not a global.
 *
 * 2. RUSAGE IS FILLED, NOT LEFT ALONE.  The kernel keeps a reaped child's
 *    user and system time and nothing else of a struct rusage, so ru_utime and
 *    ru_stime come back as well-formed timevals (loading /bin/true is charged
 *    as system time, so they are not zero) and every other member is zero.
 *    `ru` is poisoned with $5A first, so "left untouched" and "filled" are
 *    distinguishable: a poisoned tv_usec is far above 999999, and a poisoned
 *    member is not zero.
 *
 * The argv table and its strings MUST live in the data bank (the kernel reads
 * them through the caller's DBR), hence globals -- same as spawnops.
 *
 * FGX-only (MAME oracle).  8+8+8+8+10 = 42.
 */
#include <sys/resource.h>

char nm[] = "/bin/true";
int  argv_tab[2];

int main(void)
{
    struct rusage ru;               /* LOCAL on purpose (bank case) */
    int   st;                       /* LOCAL on purpose (bank case) */
    int   pid, r = 0, i, poisoned = 0, filled = 1;
    char *p;

    argv_tab[0] = (int)(unsigned long)nm;
    argv_tab[1] = 0;

    p = (char *)&ru;
    for (i = 0; i < (int)sizeof(struct rusage); i++)
        p[i] = 0x5A;
    for (i = 0; i < (int)sizeof(struct rusage); i++)
        if (p[i] == 0x5A) poisoned = 1;
    if (poisoned) r += 8;           /* the poison really took */

    st  = 0x1234;                   /* must be OVERWRITTEN, not just 0 */
    pid = spawnv(nm, argv_tab);
    if (pid > 0) r += 8;

    if (wait3(&st, 0, &ru) == pid) r += 8;   /* reaps, and returns the pid */
    if (st == 0)                   r += 8;   /* /bin/true exits 0, into a LOCAL */

    if (ru.ru_utime.tv_sec < 0 || ru.ru_utime.tv_usec < 0
        || ru.ru_utime.tv_usec >= 1000000L) filled = 0;
    if (ru.ru_stime.tv_sec < 0 || ru.ru_stime.tv_usec < 0
        || ru.ru_stime.tv_usec >= 1000000L) filled = 0;
    for (i = (int)(2 * sizeof(struct timeval));
         i < (int)sizeof(struct rusage); i++)
        if (p[i] != 0) filled = 0;
    if (filled) r += 10;            /* the times, and zero for the rest */

    return r;
}
