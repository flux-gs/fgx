/* SPDX-License-Identifier: BSD-2-Clause
 * SPDX-FileCopyrightText: Copyright (c) 2026 flux and the FGX contributors
 * FGX-Provenance: none.  Original FGX code.
 *
 * mousespeed [1-9] -- how far the pointer goes for the mouse.
 */
#include <stdio.h>
#include <sys/types.h>
#include <sys/sysctl.h>

int
main(argc, argv)
int argc;
char **argv;
{
	int mib[2], speed;
	unsigned len;

	mib[0] = CTL_KERN;
	mib[1] = KERN_MOUSESPEED;
	if (argc == 1) {
		len = sizeof speed;
		if (sysctl(mib, 2, (char *)&speed, &len, (char *)0, 0) < 0) {
			perror("mousespeed");
			return (1);
		}
		printf("%d\n", speed);
		return (0);
	}
	if (argc != 2 || argv[1][0] < '1' || argv[1][0] > '9' || argv[1][1] != 0) {
		fprintf(stderr, "usage: mousespeed [1-9]\n");
		return (1);
	}
	speed = argv[1][0] - '0';
	if (sysctl(mib, 2, (char *)0, (unsigned *)0, (char *)&speed, sizeof speed) < 0) {
		perror("mousespeed");
		return (1);
	}
	return (0);
}
