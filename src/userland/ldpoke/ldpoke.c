/* SPDX-License-Identifier: BSD-2-Clause
 * SPDX-FileCopyrightText: Copyright (c) 2026 flux and the FGX contributors
 *
 * FGX-Provenance: none.  Original FGX code.
 */
/* ldpoke -- overwrite 64 bytes three quarters of the way into a file with
 * zeros, then print "POKED".  The exec tests use it as the writer that
 * arrives while a program file is being loaded. */
#include <stdio.h>
#include <fcntl.h>
#include <sys/types.h>
#include <sys/stat.h>

long lseek();
void exit();

static char zeros[64];

int
main(argc, argv)
int argc;
char **argv;
{
    struct stat sb;
    int fd;

    if (argc < 2) {
        printf("usage: ldpoke file\n");
        exit(2);
    }
    fd = open(argv[1], O_RDWR);
    if (fd < 0 || fstat(fd, &sb) < 0) {
        printf("ldpoke: cannot open %s\n", argv[1]);
        exit(1);
    }
    lseek(fd, (long)sb.st_size / 4L * 3L, 0);
    if (write(fd, zeros, 64) != 64) {
        printf("ldpoke: write failed\n");
        exit(1);
    }
    close(fd);
    printf("POKED\n");
    exit(0);
}
