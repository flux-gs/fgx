/* SPDX-License-Identifier: BSD-2-Clause
 * SPDX-FileCopyrightText: Copyright (c) 2026 flux and the FGX contributors
 *
 * FGX-Provenance: none.  Original FGX code.  The name and -a are the ones the
 * command of this kind has on other systems.
 *
 * fdisk -- the PC partition table of an SD card.  See fdisk(8).
 *
 *     fdisk disk               print it
 *     fdisk -a n disk          start the system from partition n; 0, from none
 *     fdisk -i mb[,mb] disk    write a new table with partitions of these sizes
 */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <fcntl.h>

#define TABLE   446             /* in the first sector; 16 bytes an entry */
#define FGX     0x9F            /* the type of an FGX partition, BSD/OS's */
#define ALIGN   8192L           /* sectors, 4 MB: an SD card's large unit */

static unsigned char sec[1024]; /* a block of the disk is 1 KB */
static char *disk;

/* The table is little-endian, as this machine is. */
#define START(e)        (*(long *)&(e)[8])
#define SIZE(e)         (*(long *)&(e)[12])

static void
fail(what)
    char *what;
{
    fprintf(stderr, "fdisk: %s: ", disk);
    perror(what);
    exit(1);
}

static unsigned char *
entry(n)
    int n;                      /* from 1 */
{
    return (&sec[TABLE + 16 * (n - 1)]);
}

static int
valid()
{
    return (sec[510] == 0x55 && sec[511] == 0xAA);
}

static void
show()
{
    register int n;
    register unsigned char *e;

    if (!valid()) {
        printf("%s has no partition table\n", disk);
        return;
    }
    printf("%s       start        size\n", disk);
    for (n = 1; n <= 4; n++) {
        e = entry(n);
        if (e[4] == 0)
            continue;
        printf("%d %s%c %10ld  %10ld  %6ld MB  type %02X%s\n", n, disk,
            'a' + n - 1, START(e), SIZE(e), SIZE(e) / 2048, e[4],
            e[0] == 0x80 ? "  active" : "");
    }
}

static int
yes()
{
    char a[8];

    printf("What is on %s now will be gone.  Go ahead? ", disk);
    fflush(stdout);
    return (fgets(a, sizeof a, stdin) != NULL && (a[0] == 'y' || a[0] == 'Y'));
}

main(argc, argv)
    int argc;
    char **argv;
{
    int f, n, act = -1;
    char *sizes = NULL;
    long at, mb;
    unsigned char *e;

    if (argc == 4 && strcmp(argv[1], "-a") == 0) {
        act = atoi(argv[2]);
        if (act < 0 || act > 4 || strlen(argv[2]) != 1)
            argc = 0;
    } else if (argc == 4 && strcmp(argv[1], "-i") == 0)
        sizes = argv[2];
    else if (argc != 2 || argv[1][0] == '-')
        argc = 0;
    if (argc == 0) {
        fprintf(stderr, "usage: fdisk [-a partition | -i mb[,mb ...]] disk\n");
        exit(1);
    }
    disk = argv[argc - 1];
    if ((f = open(disk, argc == 2 ? O_RDONLY : O_RDWR)) < 0)
        fail("open");
    if (read(f, sec, sizeof sec) != sizeof sec)
        fail("read");
    if (argc == 2) {
        show();
        exit(0);
    }

    if (sizes != NULL) {
        memset(&sec[TABLE], 0, 64);
        sec[510] = 0x55;
        sec[511] = 0xAA;
        for (at = ALIGN, n = 1; n <= 4 && *sizes; n++) {
            if ((mb = atol(sizes)) < 2 || mb > 1048575L) {
                fprintf(stderr, "fdisk: %s MB is no size for a partition\n",
                    sizes);
                exit(1);
            }
            e = entry(n);
            e[1] = e[5] = 0xFE;         /* no cylinders: only the sectors count */
            e[2] = e[3] = e[6] = e[7] = 0xFF;
            e[4] = FGX;
            START(e) = at;
            SIZE(e) = mb * 2048;
            at += (mb * 2048 + ALIGN - 1) / ALIGN * ALIGN;
            while (*sizes >= '0' && *sizes <= '9')
                sizes++;
            if (*sizes == ',')
                sizes++;
            else if (*sizes) {
                fprintf(stderr, "fdisk: sizes are megabytes with commas\n");
                exit(1);
            }
        }
        show();
        if (!yes())
            exit(1);
    } else {
        if (!valid() || (act != 0 && entry(act)[4] == 0)) {
            fprintf(stderr, "fdisk: %s has no partition %d\n", disk, act);
            exit(1);
        }
        for (n = 1; n <= 4; n++)
            entry(n)[0] = n == act ? 0x80 : 0;
    }
    if (lseek(f, 0L, 0) != 0L || write(f, sec, sizeof sec) != sizeof sec)
        fail("write");
    if (close(f) < 0)
        fail("close");
    sync();
    if (sizes == NULL)
        show();
    exit(0);
}
