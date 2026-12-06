/* SPDX-License-Identifier: BSD-2-Clause
 * SPDX-FileCopyrightText: Copyright (c) 2026 flux and the FGX contributors
 *
 * FGX-Provenance: none.  Original FGX code.
 *
 * trapme [cop] -- run into a BRK, or with an argument a COP.  The process calls
 * two bytes in its own data bank, which is what a call through a null or stale
 * function pointer comes to.
 */
#include <stdio.h>

static char z[8];

int
main(argc, argv)
    int argc;
    char **argv;
{
    int (*f)();

    if (argc > 1)
        z[0] = 2;               /* COP */
    f = (int (*)())z;
    (*f)();
    printf("trapme: back\n");
    return 0;
}
