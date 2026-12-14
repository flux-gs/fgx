/* SPDX-License-Identifier: BSD-2-Clause
 * SPDX-FileCopyrightText: Copyright (c) 2026 flux and the FGX contributors
 * FGX-Provenance: none.  Original FGX code.  The name, -d and the default of ten
 *   minutes are SunOS's screenblank(1); none of its source is here.
 *
 * screenblank [-d seconds] -- how long until an idle screen goes black.
 */
#include <stdio.h>
#include <stdlib.h>
#include <sys/types.h>
#include <sys/sysctl.h>

int
main(argc, argv)
int argc;
char **argv;
{
	int mib[2], new;
	unsigned len;
	long n;
	char *end;

	mib[0] = CTL_KERN;
	mib[1] = KERN_BLANKTIME;
	if (argc == 1) {
		len = sizeof new;
		if (sysctl(mib, 2, (char *)&new, &len, (char *)0, 0) < 0) {
			perror("screenblank");
			return (1);
		}
		printf("%u\n", (unsigned)new);
		return (0);
	}
	if (argc != 3 || strcmp(argv[1], "-d") != 0 || argv[2][0] == 0 ||
	    (n = strtol(argv[2], &end, 10)) < 0 || n > 65535L || *end != 0) {
		fprintf(stderr, "usage: screenblank [-d seconds]\n");
		return (1);
	}
	new = (int)n;
	if (sysctl(mib, 2, (char *)0, (unsigned *)0, (char *)&new, sizeof new) < 0) {
		perror("screenblank");
		return (1);
	}
	return (0);
}
