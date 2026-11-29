/* SPDX-License-Identifier: BSD-2-Clause
 * SPDX-FileCopyrightText: Copyright (c) 2026 flux and the FGX contributors
 * FGX-Provenance: 2.11BSD vendor/2.11BSD/usr/lib/libc/stdio/fgets.c
 *   Original work: fgets.c 5.2 (Berkeley) 3/9/86,
 *	The Regents of the University of California.
 */
/* Upstream's contract, with the body of 4.4BSD's lib/libc/stdio/fgets.c:
 * what the buffer holds is searched for the newline with memchr and copied
 * as a block, where 2.11BSD calls getc for each character.  getc still makes
 * every refill, so an unbuffered stream is read as before.
 * The #include lines are the aggregate's (libc_c.c). */
char *
fgets(s, n, iop)
char *s;
register FILE *iop;
{
	register c;
	register char *cs;
	register int k;
	char *nl;
	int eof;

	cs = s;
	eof = 0;
	n--;				/* room for the NUL */
	while (n > 0) {
		k = iop->_cnt;
		if (k <= 0) {
			/* Nothing buffered: getc refills, or reports the end. */
			if ((c = getc(iop)) == EOF) {
				eof = 1;
				break;
			}
			*cs++ = c;
			n--;
			if (c == '\n')
				break;
			continue;
		}
		/* Take what is buffered up to the newline, as a block. */
		if (k > n)
			k = n;
		nl = memchr((char *)iop->_ptr, '\n', k);
		if (nl)
			k = nl - (char *)iop->_ptr + 1;
		bcopy((char *)iop->_ptr, cs, k);
		iop->_ptr += k;
		iop->_cnt -= k;
		cs += k;
		n -= k;
		if (nl)
			break;
	}
	if (eof && cs==s)
		return(NULL);
	*cs = '\0';
	return(s);
}
