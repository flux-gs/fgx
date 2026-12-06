/* SPDX-License-Identifier: BSD-2-Clause
 * SPDX-FileCopyrightText: Copyright (c) 2026 flux and the FGX contributors
 * FGX-Origin: original
 */
/* marena -- malloc past the end of the break.
 *
 * 1. Allocates 512-byte blocks until malloc refuses, each stamped with its
 *    number.  The heap must outgrow one bank (so some block lies outside the
 *    data bank), must stop (the arenas are counted), and every stamp must
 *    still read back.
 * 2. Frees every other block, then all of them, and takes one block of
 *    40000 bytes: only an arena whose blocks have joined again can hold it.
 * 3. Grows a block in an arena with realloc and checks what it carried.
 * 4. Forks.  The child, without an exec, overwrites a block in the data bank
 *    and one in an arena, allocates more, and exits; the parent's two blocks
 *    must be as it left them.
 * 5. The same one level down: the fork child forks in turn, and it is the
 *    first child's blocks that must survive its own child.
 */
#include <stdio.h>
#include <stdlib.h>
#include <sys/wait.h>

#define BLK   512
#define MAXN  1024

char *ma_p[MAXN];

int
main()
{
	int n, i, far, bad, st, pid;
	char *big, *r, *lo, *hi;
	unsigned long home;

	home = (unsigned long)(char *)ma_p >> 16;
	far = 0;
	for (n = 0; n < MAXN; n++) {
		ma_p[n] = (char *)malloc((unsigned long)BLK);
		if (ma_p[n] == (char *)0)
			break;
		ma_p[n][0] = (char)n;
		ma_p[n][BLK - 1] = (char)(n >> 8);
		if (((unsigned long)ma_p[n] >> 16) != home)
			far++;
	}
	bad = 0;
	for (i = 0; i < n; i++)
		if (ma_p[i][0] != (char)i || ma_p[i][BLK - 1] != (char)(i >> 8))
			bad++;
	printf("MA1 n=%d far=%d bad=%d %s\n", n, far, bad,
	    (n < MAXN && far > 100 && bad == 0) ? "ok" : "FAIL");

	for (i = 0; i < n; i += 2)
		free(ma_p[i]);
	for (i = 1; i < n; i += 2)
		free(ma_p[i]);
	big = (char *)malloc(40000L);
	printf("MA2 %s\n", big != (char *)0 &&
	    ((unsigned long)big >> 16) != home ? "ok" : "FAIL");
	if (big)
		free(big);

	lo = (char *)malloc(200L);
	for (i = 0; i < 40; i++)		/* walk into an arena */
		ma_p[i] = (char *)malloc(1024L);
	hi = (char *)malloc(200L);
	for (i = 0; i < 200; i++)
		hi[i] = (char)(i + 3);
	r = (char *)realloc(hi, 3000L);
	bad = (r == (char *)0);
	for (i = 0; !bad && i < 200; i++)
		if (r[i] != (char)(i + 3))
			bad = 1;
	printf("MA3 %s\n", bad ? "FAIL" : "ok");
	hi = r;

	lo[0] = 'L';
	hi[0] = 'H';
	pid = fork();
	if (pid == 0) {
		lo[0] = 'x';
		hi[0] = 'y';
		for (i = 0; i < 20; i++)
			if (malloc(2048L) == (void *)0)
				_exit(3);
		_exit(lo[0] == 'x' && hi[0] == 'y' ? 7 : 4);
	}
	st = 0;
	while (wait(&st) != pid)
		;
	printf("MA4 child=%d lo=%c hi=%c far=%d %s\n", (st >> 8) & 255, lo[0],
	    hi[0], ((unsigned long)hi >> 16) != home,
	    (pid > 0 && ((st >> 8) & 255) == 7 && lo[0] == 'L' && hi[0] == 'H' &&
	     ((unsigned long)hi >> 16) != home) ? "ok" : "FAIL");
	/* 5. The same one level down: a fork child forks, and its child writes
	 * the two blocks and exits; the first child's copies must be as it
	 * had them. */
	pid = fork();
	if (pid == 0) {
		int p2, st2;

		lo[0] = 'c';
		hi[0] = 'd';
		p2 = fork();
		if (p2 == 0) {
			lo[0] = 'x';
			hi[0] = 'y';
			for (i = 0; i < 20; i++)
				free(malloc(1024L));
			_exit(0);
		}
		st2 = 0;
		while (wait(&st2) != p2)
			;
		_exit(lo[0] == 'c' && hi[0] == 'd' ? 9 : 5);
	}
	st = 0;
	while (wait(&st) != pid)
		;
	printf("MA5 child=%d lo=%c hi=%c %s\n", (st >> 8) & 255, lo[0], hi[0],
	    (((st >> 8) & 255) == 9 && lo[0] == 'L' && hi[0] == 'H') ? "ok" : "FAIL");
	printf("MADONE\n");
	return 0;
}
