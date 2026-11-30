/* SPDX-License-Identifier: BSD-2-Clause
 * SPDX-FileCopyrightText: Copyright (c) 2026 flux and the FGX contributors
 * FGX-Provenance: 4.3BSD-Reno vendor/4.3BSD-Reno/lib/libc/string/memchr.c
 *   Original work: memchr.c 5.5 (Berkeley) 5/15/90,
 *	Copyright (c) 1990 The Regents of the University of California.
 */
/* memchr(3), for _doprnt's %.Ns (doprnt.c).  Its own member, as strstr.c's
 * rule has it.  FGX deltas:
 * - n is an int, as <string.h>'s other mem functions take theirs.
 * - NULL is spelled 0: <string.h>'s is a char pointer, and this returns
 *   void *.
 * - Upstream's loop, `if (*p++ == c) return (p - 1); while (--n != 0)', is
 *   a byte scan through [dp],Y, as strlen's is: n bytes at most, counted as
 *   an unsigned 16-bit number, and the index of the match.
 */
void *
memchr(s, c, n)
	const void *s;
	register unsigned char c;
	register int n;
{
	if (n == 0)
		return (0);
	__asm_p0 = (char *)s;
	__asm_w0 = c;
	__asm_w1 = n;
	__asm(
	    "LDA __asm_p0",
	    "STA c_strcmp_a",
	    "LDY #0",
	    "SEP #$20",
	    "MX %10",
	    "LDA __asm_p0+2",
	    "STA c_strcmp_a+2",
	    "@lccmch_lp",
	    "LDA [c_strcmp_a],Y",
	    "CMP __asm_w0",
	    "BEQ @lccmch_hit",
	    "INY",
	    "CPY __asm_w1",
	    "BNE @lccmch_lp",
	    "REP #$20",
	    "MX %00",
	    "STZ __asm_w1",		/* no match: the count is spent */
	    "BRA @lccmch_done",
	    "@lccmch_hit",
	    "MX %10",
	    "REP #$20",
	    "MX %00",
	    "STY __asm_w0",		/* the match's index; __asm_w1 is not 0 */
	    "@lccmch_done"
	);
	if (__asm_w1 == 0)
		return (0);
	return ((void *)((char *)s + (unsigned)__asm_w0));
}
