/* SPDX-License-Identifier: BSD-2-Clause
 * SPDX-FileCopyrightText: Copyright (c) 2026 flux and the FGX contributors
 *
 * FGX-Provenance: 2.11BSD mknod(8)
 *   vendor/2.11BSD/usr/sbin/mknod/mknod.c (4.2 (Berkeley) 8/28/85).
 *   Copyright (c) 1980 Regents of the University of California.
 *   All rights reserved.  UCB notice retained per the BSD license; the FGX header above is
 *   BSD-2-Clause (see LICENSE / docs/PROVENANCE.md).
 *
 * FGX delta: it exits 1 when it could not make the file, and after its usage.
 * Upstream exits 0.
 */
#ifndef lint
static char *sccsid = "@(#)mknod.c	4.2 (Berkeley) 8/28/85";
#endif

#include <stdio.h>

main(argc, argv)
	int argc;
	char **argv;
{
	int m, a, b;

	if(argc != 5) {
		printf("arg count\n");
		goto usage;
	}
	if(*argv[2] == 'b')
		m = 060666; else
	if(*argv[2] == 'c')
		m = 020666; else
		goto usage;
	a = number(argv[3]);
	if(a < 0)
		goto usage;
	b = number(argv[4]);
	if(b < 0)
		goto usage;
	if(mknod(argv[1], m, (a<<8)|b) < 0) {
		fprintf(stderr, "mknod: ");
		perror(argv[1]);
		exit(1);
	}
	exit(0);

usage:
	printf("usage: mknod name b/c major minor\n");
	exit(1);
}

number(s)
char *s;
{
	int n, c;

	n = 0;
	while(c = *s++) {
		if(c<'0' || c>'9')
			return(-1);
		n = n*10 + c-'0';
	}
	return(n);
}
