/* SPDX-License-Identifier: BSD-2-Clause
 * SPDX-FileCopyrightText: Copyright (c) 2026 flux and the FGX contributors
 * FGX-Provenance: none.  Original FGX code.
 *
 * tommath.h -- what is left of libtommath where the only key exchange is X25519:
 * the shared secret is kept as a number, and nothing is computed with it.
 */
#ifndef FGX_TOMMATH_H
#define FGX_TOMMATH_H

typedef int	mp_err;
#define MP_OKAY	0
#define MP_MEM	(-2)

typedef struct {
	int used, alloc, sign;		/* bytes, no zero first; sign is 0 */
	unsigned char *dp;		/*   high byte first */
} mp_int;

mp_err mp_init(mp_int *a);
void mp_clear(mp_int *a);
void mp_zero(mp_int *a);
mp_err mp_from_ubin(mp_int *a, const unsigned char *b, size_t n);
mp_err mp_to_ubin(const mp_int *a, unsigned char *b, size_t max, size_t *n);
int mp_count_bits(const mp_int *a);
#define mp_isneg(a)	0
#define mp_iszero(a)	((a)->used == 0)

#endif
