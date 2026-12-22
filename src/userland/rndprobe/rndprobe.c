/* SPDX-License-Identifier: BSD-2-Clause
 * SPDX-FileCopyrightText: Copyright (c) 2026 flux and the FGX contributors
 *
 * FGX-Provenance: none.  Original FGX code.
 *
 * rndprobe -- /dev/random: reads of several sizes are whole, two are never the
 * same, the bytes are spread as random ones are, a write is taken, select(2) says
 * ready, and /dev/urandom is the same device.  Ends with "RPDONE n failed".
 */
#include <sys/types.h>
#include <sys/stat.h>
#include <sys/time.h>
#include <stdio.h>
#include <string.h>
#include <fcntl.h>
#include <unistd.h>
#include <fgx.h>

#define N	4096
static unsigned char a[N], b[N];
static int count[256];
static int failed;

static void
check(good, what)
int good;
char *what;
{
	if (!good) {
		failed++;
		printf("RP FAIL %s\n", what);
	}
}

/* How many of the 256 values p has, and the most that one of them has. */
static int
spread(p, most)
unsigned char *p;
int *most;
{
	int i, n;

	memset((char *)count, 0, sizeof count);
	for (i = 0; i < N; i++)
		count[p[i]]++;
	for (i = n = *most = 0; i < 256; i++) {
		if (count[i])
			n++;
		if (count[i] > *most)
			*most = count[i];
	}
	return n;
}

int
main()
{
	struct stat s, t;
	struct timeval now;
	long set, t0;
	int fd, n, most, run;

	if ((fd = open("/dev/random", O_RDWR, 0)) < 0) {
		perror("RP FAIL /dev/random");
		return 1;
	}
	t0 = ticks();
	check(read(fd, (char *)a, N) == N, "read");
	t0 = ticks() - t0;
	check(read(fd, (char *)b, N) == N, "read again");
	check(memcmp((char *)a, (char *)b, N) != 0, "the same twice");
	for (run = 0; run < 2; run++) {
		n = spread(run ? b : a, &most);
		printf("RP run %d: %d values, at most %d of one\n", run, n, most);
		/* 16 of each on average: 40 of one has odds of 1 in 10^5 */
		check(n == 256 && most < 40, "spread");
	}
	printf("RP %d bytes in %ld ticks\n", N, t0);
	check(read(fd, (char *)a, 1) == 1, "one byte");
	check(write(fd, "stir", 4) == 4, "write");
	set = 1L << fd;
	now.tv_sec = now.tv_usec = 0;
	check(select(fd + 1, (fd_set *)&set, (fd_set *)0, (fd_set *)0, &now) == 1,
	    "select");
	close(fd);
	check(stat("/dev/random", &s) == 0 && stat("/dev/urandom", &t) == 0 &&
	    s.st_rdev == t.st_rdev && (s.st_mode & 0777) == 0666, "/dev/urandom");
	printf("RPDONE %d failed\n", failed);
	return failed != 0;
}
