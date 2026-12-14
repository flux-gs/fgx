/* SPDX-License-Identifier: BSD-2-Clause
 * SPDX-FileCopyrightText: Copyright (c) 2026 flux and the FGX contributors
 * FGX-Provenance: 2.11BSD vendor/2.11BSD/usr/lib/libc/stdio/fputs.c
 *   Original work: fputs.c 5.2 (Berkeley) 3/9/86,
 *	Copyright (c) 1984
 *	Regents of the University of California.
 */
/* Upstream's body.  FGX deltas:
 * - The string goes into the buffer a block at a time, with bcopy, where
 *   upstream calls putc for each character.  putc still takes every byte
 *   that can flush: a newline on a line-buffered stream, and the byte for
 *   which the buffer has no room.
 * - `_bufsiz = 0', where upstream assigns NULL, which is a pointer here.
 * - An unbuffered stream borrows its buffer in a function of its own.  fcc
 *   reaches the variables of a function with more than 255 bytes of them by
 *   computing each address, and every other call paid for that.
 * The #include lines are the aggregate's (libc_c.c).
 */
static
fputsnbf(s, iop)
char *s;
register FILE *iop;
{
	register r;
	char localbuf[BUFSIZ];

	iop->_flag &= ~_IONBF;
	iop->_ptr = iop->_base = localbuf;
	iop->_bufsiz = BUFSIZ;
	r = fputs(s, iop);
	fflush(iop);
	iop->_flag |= _IONBF;
	iop->_base = NULL;
	iop->_bufsiz = 0;
	iop->_cnt = 0;
	return(r);
}

fputs(s, iop)
register char *s;
register FILE *iop;
{
	register r = 0;
	register c;
	register int n, k;
	char *nl;

	if (iop->_flag & _IONBF)
		return(fputsnbf(s, iop));

	n = strlen(s);
	while (n > 0) {
		/* How much of s can go into the buffer as a block.  A fully
		 * buffered stream has _cnt bytes of room.  A line-buffered
		 * one holds -_cnt bytes and takes what precedes the next
		 * newline while that leaves room for one byte more: the
		 * newline, and the byte that fills the buffer, go through
		 * putc, which is what flushes. */
		if (iop->_flag & _IOLBF) {
			nl = memchr(s, '\n', n);
			k = nl ? nl - s : n;
			if (k >= iop->_bufsiz + iop->_cnt)
				k = 0;
		} else {
			k = iop->_cnt;
			if (k > n)
				k = n;
		}
		if (k > 0) {
			bcopy(s, (char *)iop->_ptr, k);
			iop->_ptr += k;
			iop->_cnt -= k;
			s += k;
			n -= k;
			r = (unsigned char)s[-1];
		} else {
			c = *s++;
			n--;
			r = putc(c, iop);
		}
	}

	return(r);
}
