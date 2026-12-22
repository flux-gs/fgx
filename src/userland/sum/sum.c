/* SPDX-License-Identifier: BSD-2-Clause
 * SPDX-FileCopyrightText: Copyright (c) 2026 flux and the FGX contributors
 *
 * FGX-Provenance: 2.11BSD sum(1)
 *   Ported from sum(1), 2.11BSD (4.1, Berkeley, 10/1/80).  Original work:
 *   the Regents of the University of California; the 2.11BSD file
 *   carries no copyright notice.
 *   FGX changes are BSD-2-Clause (see LICENSE / docs/PROVENANCE.md).
 *
 * vendor/2.11BSD/usr/usr.bin/sum.c below this comment.  One change: the
 * bytes are summed from the stream's buffer a block at a time, with getc()
 * at each refill, where upstream calls getc() for every byte.
 */
static char *sccsid = "@(#)sum.c	4.1 (Berkeley) 10/1/80";
/*
 * Sum bytes in file mod 2^16
 */

#include <stdio.h>

main(argc,argv)
char **argv;
{
	register unsigned sum;
	register i, c;
	register FILE *f;
	register long nbytes;
	register char *p;
	register int n;
	char one[1];
	int errflg = 0;

	i = 1;
	do {
		if(i < argc) {
			if ((f = fopen(argv[i], "r")) == NULL) {
				fprintf(stderr, "sum: Can't open %s\n", argv[i]);
				errflg += 10;
				continue;
			}
		} else
			f = stdin;
		sum = 0;
		nbytes = 0;
		for (;;) {
			n = f->_cnt;
			if (n <= 0) {
				if ((c = getc(f)) == EOF)
					break;
				one[0] = c;
				p = one;
				n = 1;
			} else {
				p = f->_ptr;
				f->_ptr += n;
				f->_cnt = 0;
			}
			nbytes += n;
			do {
				if (sum&01)
					sum = (sum>>1) + 0x8000;
				else
					sum = sum>>1;
				sum += *p++ & 0377;
				sum &= 0xFFFF;
			} while (--n);
		}
		if (ferror(f)) {
			errflg++;
			fprintf(stderr, "sum: read error on %s\n", argc>1?argv[i]:"-");
		}
		printf("%05u%6ld", sum, (nbytes+BUFSIZ-1)/BUFSIZ);
		if(argc > 2)
			printf(" %s", argv[i]);
		printf("\n");
		fclose(f);
	} while(++i < argc);
	exit(errflg);
}
