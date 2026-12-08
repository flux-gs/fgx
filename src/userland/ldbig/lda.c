/* SPDX-License-Identifier: BSD-2-Clause
 * SPDX-FileCopyrightText: Copyright (c) 2026 flux and the FGX contributors
 *
 * FGX-Provenance: none.  Original FGX code.
 */
/* lda.c -- ldbig's functions in code segment 3. */
#include "ldchk.h"

F(la00, 0)
F(la01, 64)
F(la02, 128)
F(la03, 192)
F(la04, 256)
F(la05, 320)

struct ld_ent lda_tab[] = {
    { la00, 0 },
    { la01, 64 },
    { la02, 128 },
    { la03, 192 },
    { la04, 256 },
    { la05, 320 },
    { 0, 0 }
};
