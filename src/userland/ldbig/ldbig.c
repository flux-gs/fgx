/* SPDX-License-Identifier: BSD-2-Clause
 * SPDX-FileCopyrightText: Copyright (c) 2026 flux and the FGX contributors
 *
 * FGX-Provenance: none.  Original FGX code.
 */
/* ldbig, ldsmall -- programs that check their own image.
 *
 *   ldbig            prints "LDOK big" and exits 0 when every function, the
 *                    initialized data and the BSS are what the file says;
 *                    otherwise "LDBAD big fn N got X want Y", "LDBAD big data
 *                    N" or "LDBAD big bss N", and exits 1.
 *
 * The functions (ldchk.h) fill three code segments, reached through tables of
 * pointers the loader relocates, so a byte or a relocation that went to the
 * wrong place is reported by the program it damaged.  ldsmall is this source
 * with one short table (ldsmall.c).
 *
 * If /tmp/ldhold exists the program sleeps five seconds after its line, so a
 * test can look at it while it runs. */
#include <stdio.h>
#include <unistd.h>
#include "ldchk.h"

void exit();
unsigned sleep();

#ifdef LDCHK_SMALL
#define LD_NAME "small"
#else
#define LD_NAME "big"
#endif

extern struct ld_ent lda_tab[];
#ifndef LDCHK_SMALL
extern struct ld_ent ldb_tab[];
extern struct ld_ent ldc_tab[];
extern unsigned ld_dat[];
#endif

static char ld_bss[16384];

static unsigned
ld_ref(base, x)
unsigned base;
unsigned x;
{
    register unsigned a;
    register int i;

    for (i = 0; i < 64; i++) {
        a = base + i;
        x += a;
        x ^= (x << 3) + a;
        x = (x << 1) | (x >> 15);
    }
    return (x);
}

static int
ld_tab(tab, first)
struct ld_ent *tab;
int first;
{
    register int n;
    unsigned got, want;

    for (n = 0; tab[n].fn != 0; n++) {
        got = (*tab[n].fn)(0x1234 + n);
        want = ld_ref(tab[n].base, 0x1234 + n);
        if (got != want) {
            printf("LDBAD %s fn %d got %x want %x\n", LD_NAME, first + n,
                   got, want);
            exit(1);
        }
    }
    return (first + n);
}

int
main()
{
    register int i;
    int n;

    n = ld_tab(lda_tab, 0);
#ifndef LDCHK_SMALL
    n = ld_tab(ldb_tab, n);
    n = ld_tab(ldc_tab, n);
    for (i = 0; i < 2048; i++) {
        if (ld_dat[i] != (unsigned)(i * 40503 + 12345)) {
            printf("LDBAD %s data %d\n", LD_NAME, i);
            exit(1);
        }
    }
#endif
    for (i = 0; i < 16384; i++) {
        if (ld_bss[i] != 0) {
            printf("LDBAD %s bss %d\n", LD_NAME, i);
            exit(1);
        }
    }
    printf("LDOK %s\n", LD_NAME);
    fflush(stdout);
    if (access("/tmp/ldhold", 0) == 0)
        sleep(5);
    exit(0);
}
