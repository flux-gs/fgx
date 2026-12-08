/* SPDX-License-Identifier: BSD-2-Clause
 * SPDX-FileCopyrightText: Copyright (c) 2026 flux and the FGX contributors
 *
 * FGX-Provenance: none.  Original FGX code.
 */
/* ldchk.h -- the functions ldbig and ldsmall check themselves with.
 *
 * F(name, base) defines a function that runs 64 fixed 16-bit steps over its
 * argument, one per constant base..base+63.  It is long on purpose: the
 * functions are the bulk of the program file, spread over its code segments,
 * and a wrong byte in any of them changes the result.  ld_ref() in ldbig.c
 * computes the same chain in a loop. */
struct ld_ent {
    unsigned (*fn)();
    unsigned base;
};

#define S(a)    x += (a); x ^= (x << 3) + (a); x = (x << 1) | (x >> 15);
#define S4(a)   S(a) S((a)+1) S((a)+2) S((a)+3)
#define S16(a)  S4(a) S4((a)+4) S4((a)+8) S4((a)+12)
#define S64(a)  S16(a) S16((a)+16) S16((a)+32) S16((a)+48)
#define F(name, base) unsigned name(x) unsigned x; { S64(base) return (x); }
