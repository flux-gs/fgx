/* SPDX-License-Identifier: BSD-2-Clause
 * SPDX-FileCopyrightText: Copyright (c) 2026 flux and the FGX contributors
 *
 * FGX-Provenance: none.  Original FGX code.
 *
 * busrate -- what one access to the 1 MHz side of the machine costs.
 *
 * Two loops of the same three instructions, one reading fast RAM and one
 * reading an I/O location in bank $E0, timed in VBLs:
 *
 *     BR reps=64 ram=373 io=617 extra_ns=968
 *
 * extra_ns is the time one I/O read takes beyond a RAM read.  On a machine,
 * accelerated or not, the slow side runs at 1 MHz, so the figure should not
 * move with the CPU's speed.  An emulator that lets it shrink as the CPU
 * gets faster is running slot I/O and video too fast.
 *
 * $E0C019 is RDVBL: reading it changes nothing.
 *
 * A second line times the kernel's own paths, in microseconds a call:
 *
 *     SY n=2000 getpid_us=410 write1_us=900 read512_us=5200
 *
 * getpid is the bare cost of entering and leaving the kernel, write1 is one
 * byte to /dev/null through the file layer, and read512 is one block from
 * /dev/rsd0.  Set against ram= they say whether kernel code runs as fast as
 * a tight loop on the same machine.
 *
 * `busrate b' is a machine's bus profile: the ticks of a loop with no stores
 * (the machine's speed), what a byte written costs beyond a byte read, and
 * what each kind of 1 MHz access costs beyond a fast one, in ns:
 *
 *     BUS ram=231 wr=0 io_rd=416 io_wr=451 slow_rd=407 slow_wr=416 shadow_wr=416
 *
 * tools/busmodel.py turns two of them, a MAME run's and a machine's, and the
 * run's counts of each kind into the run's time on the machine.
 *
 * `busrate m' is what a byte written costs beyond a byte read, in ns, with
 * the stores back to back (b's wr) and with 0, 3 and 7 reads after each:
 *
 *     WS b2b=210 k0=87 k3=7 k7=-23
 *
 * An accelerator that buffers its writes to the machine's memory charges a
 * store only when the one before it has not finished.
 */
#include <stdio.h>
#include <stdlib.h>

long ticks();

static void
ramloop()
{
    __asm("SEP #$20", "LDX #0", "LDAL $000300", "DEX", "BNE *-5", "REP #$20");
}

static void
ioloop()
{
    __asm("SEP #$20", "LDX #0", "LDAL $E0C019", "DEX", "BNE *-5", "REP #$20");
}

static long
edge()
{
    long t;

    t = ticks();
    while (ticks() == t)
        ;
    return t + 1;
}

/* The cache probes: the same loop reading a region of 1 to 32 KB of this
 * process's own bank, and four reads a pass of one address against the same
 * offset in four banks.  On a machine whose accelerator caches memory the
 * time rises where the region outgrows the cache, or where banks collide. */
#define WALK(name, mask) static void name() { \
    __asm("LDY #0", "TYA", "AND #" mask, "TAX", "LDA $1000,X", "INY", "BNE *-9"); }
WALK(walk1, "$03FF")
WALK(walk4, "$0FFF")
WALK(walk8, "$1FFF")
WALK(walk16, "$3FFF")
WALK(walk32, "$7FFF")

static void
same4()
{
    __asm("LDY #0", "LDAL $020100", "LDAL $020100", "LDAL $020100",
        "LDAL $020100", "INY", "BNE *-17");
}

static void
cross4()
{
    __asm("LDY #0", "LDAL $020100", "LDAL $030100", "LDAL $040100",
        "LDAL $050100", "INY", "BNE *-17");
}

/* Reads against writes of one stack word: an accelerator that caches reads
 * still has to put every write through to the machine's own memory.  Under
 * timeit each makes 16 * 65,536 * 4 16-bit accesses, 8,388,608 bytes. */
static void
rd4()
{
    __asm("LDY #0", "PHA", "LDA 1,S", "LDA 1,S", "LDA 1,S", "LDA 1,S", "INY",
        "BNE *-9", "PLA");
}

static void
wr4()
{
    __asm("LDY #0", "PHA", "STA 1,S", "STA 1,S", "STA 1,S", "STA 1,S", "INY",
        "BNE *-9", "PLA");
}

/* One store a pass with k reads after it, against the same pass with the
 * store a read: whether a write costs less when it is not back to back with
 * the next one, as an accelerator with a write buffer would make it.  Under
 * timeit each stores 16 * 65,536 16-bit words, 2,097,152 bytes. */
static void
k0r()
{
    __asm("LDY #0", "PHA", "LDA 1,S", "INY", "BNE *-3", "PLA");
}

static void
k0w()
{
    __asm("LDY #0", "PHA", "STA 1,S", "INY", "BNE *-3", "PLA");
}

static void
k3r()
{
    __asm("LDY #0", "PHA", "LDA 1,S", "LDA 1,S", "LDA 1,S", "LDA 1,S", "INY",
        "BNE *-9", "PLA");
}

static void
k3w()
{
    __asm("LDY #0", "PHA", "STA 1,S", "LDA 1,S", "LDA 1,S", "LDA 1,S", "INY",
        "BNE *-9", "PLA");
}

static void
k7r()
{
    __asm("LDY #0", "PHA", "LDA 1,S", "LDA 1,S", "LDA 1,S", "LDA 1,S",
        "LDA 1,S", "LDA 1,S", "LDA 1,S", "LDA 1,S", "INY", "BNE *-17", "PLA");
}

static void
k7w()
{
    __asm("LDY #0", "PHA", "STA 1,S", "LDA 1,S", "LDA 1,S", "LDA 1,S",
        "LDA 1,S", "LDA 1,S", "LDA 1,S", "LDA 1,S", "INY", "BNE *-17", "PLA");
}

/* ns a byte written costs beyond a byte read, from a store loop's ticks and
 * its read loop's over 2,097,152 bytes stored. */
#define WSNS(w, r)	((timeit(w) - timeit(r)) * 16667L / 2097L)

/* The bus probe, `busrate b'.  One compiled loop runs through a pointer at a
 * static byte of this program's, which is fast RAM, and at each slow address,
 * so the difference in time is the bus and nothing else.  fcc loads a char as
 * a 16-bit read and masks it, so a read here is two bus accesses, of two bytes
 * in the same class; a store is one.  BN rounds of four accesses, BK times. */
#define BN	30000
#define BK	8

static int bus_sink;

static long
rdloop(p)
char *p;
{
    long t0;
    unsigned n;
    int k, x;

    x = 0;
    t0 = edge();
    for (k = 0; k < BK; k++)
        for (n = 0; n < BN; n++)
            x += *p + *p + *p + *p;
    bus_sink = x;
    return ticks() - t0;
}

/* Every store puts back the byte that was there. */
static long
wrloop(p)
char *p;
{
    long t0;
    unsigned n;
    int k;
    char v;

    v = *p;
    t0 = edge();
    for (k = 0; k < BK; k++)
        for (n = 0; n < BN; n++) {
            *p = v; *p = v; *p = v; *p = v;
        }
    return ticks() - t0;
}

/* ns per bus access of a loop that took t ticks against the fast loop's f.
 * A tick is 16,667 us; BK * BN * 4 is 960,000, so the product stays in a
 * long. */
static long
extra(t, f, per)
long t, f;
int per;
{
    return (t - f) * 16667L / ((long)BK * BN * 4L * per / 1000L);
}

static long
timeit(f)
void (*f)();
{
    long t0;
    int i;

    t0 = edge();
    for (i = 0; i < 16; i++)
        (*f)();
    return ticks() - t0;
}

main(argc, argv)
int argc;
char **argv;
{
    int i, reps;
    long t0, ram, io;

    if (argc > 1 && argv[1][0] == 'd') {
        /* busrate d: 40,000 rounds of four reads, then four writes, through a
         * pointer to a static (this program's data bank) and to a local (the
         * stack's bank), with the pointer's address printed. */
        static char sbuf[4];
        char lbuf[4];
        char *p;
        unsigned n;
        int k, x;
        long r, w;

        for (k = 0; k < 2; k++) {
            p = k ? lbuf : sbuf;
            x = 0;
            t0 = edge();
            for (n = 0; n < 40000; n++)
                x += *p + *p + *p + *p;
            r = ticks() - t0;
            t0 = edge();
            for (n = 0; n < 40000; n++) {
                *p = 1; *p = 2; *p = 3; *p = 4;
            }
            w = ticks() - t0;
            printf("DW %s %lx rd=%ld wr=%ld\n", k ? "stack" : "data", (long)p, r, w);
        }
        return x & 0;
    }
    if (argc > 1 && argv[1][0] == 'b') {
        /* busrate b: rd4's ticks, the machine's speed with no store in the
         * loop; wr4 against rd4, ns a byte written costs beyond a byte read;
         * then what each kind of slow-side access costs beyond a fast one --
         * a card register ($E0C019 read, $E0C022 written back), the Mega
         * II's own memory ($E12000), and a write to the super-hires buffer
         * the shadow copies to $E1 ($012000). */
        static char fast[2];
        long fr, fw, r4;

        r4 = timeit(rd4);
        printf("BUS ram=%ld wr=%ld", r4, (timeit(wr4) - r4) * 16667L / 8389L);
        fr = rdloop(fast);
        fw = wrloop(fast);
        printf(" io_rd=%ld", extra(rdloop((char *)0xE0C019L), fr, 2));
        printf(" io_wr=%ld", extra(wrloop((char *)0xE0C022L), fw, 1));
        printf(" slow_rd=%ld", extra(rdloop((char *)0xE12000L), fr, 2));
        printf(" slow_wr=%ld", extra(wrloop((char *)0xE12000L), fw, 1));
        printf(" shadow_wr=%ld\n", extra(wrloop((char *)0x012000L), fw, 1));
        return 0;
    }
    if (argc > 1 && argv[1][0] == 'm') {
        /* busrate m: what a byte written costs beyond a byte read, in ns, with
         * the stores back to back (b's wr) and with 0, 3 and 7 reads after
         * each one. */
        printf("WS b2b=%ld", (timeit(wr4) - timeit(rd4)) * 16667L / 8389L);
        printf(" k0=%ld", WSNS(k0w, k0r));
        printf(" k3=%ld", WSNS(k3w, k3r));
        printf(" k7=%ld\n", WSNS(k7w, k7r));
        return 0;
    }
    if (argc > 5 && argv[1][0] == 'c') {
        /* busrate c A B C D: read four 24-bit hex addresses in turn, 40,000
         * rounds, and print the ticks.  Maps which addresses share a cache
         * slot on an accelerated machine. */
        char *p0, *p1, *p2, *p3;
        unsigned n;
        int x;

        p0 = (char *)strtol(argv[2], (char **)0, 16);
        p1 = (char *)strtol(argv[3], (char **)0, 16);
        p2 = (char *)strtol(argv[4], (char **)0, 16);
        p3 = (char *)strtol(argv[5], (char **)0, 16);
        x = 0;
        t0 = edge();
        for (n = 0; n < 40000; n++)
            x += *p0 + *p1 + *p2 + *p3;
        printf("CC %s %s %s %s %ld\n", argv[2], argv[3], argv[4], argv[5],
            ticks() - t0);
        return x & 0;
    }
    if (argc > 2) {
        /* busrate w N / g N: only that call, N times, for a profiler. */
        int fd, n;
        static char b[2];
        static char stbuf[128];
        static char rbuf[512];
        int rfd;

        n = atoi(argv[2]);
        fd = open("/dev/null", 1);
        for (i = 0; i < n; i++)
            if (argv[1][0] == 'w')
                write(fd, b, 1);
            else if (argv[1][0] == 's')
                lstat(argv[3], stbuf);
            else if (argv[1][0] == 'o')
                close(open(argv[3], 0));
            else if (argv[1][0] == 'r') {
                if (i == 0)
                    rfd = open(argv[3], 0);
                lseek(rfd, 0L, 0);
                read(rfd, rbuf, 512);
            }
            else
                getpid();
        return 0;
    }
    reps = argc > 1 ? atoi(argv[1]) : 64;
    if (reps < 1)
        return 2;
    t0 = edge();
    for (i = 0; i < reps; i++)
        ramloop();
    ram = ticks() - t0;
    t0 = edge();
    for (i = 0; i < reps; i++)
        ioloop();
    io = ticks() - t0;
    /* One VBL over 65,536 reads is 254 ns a read. */
    printf("BR reps=%d ram=%ld io=%ld extra_ns=%ld\n", reps, ram, io,
        (io - ram) * 254L / reps);
    {
        int fd, rd, n;
        long g, w, r;
        static char blk[512];

        n = 2000;
        fd = open("/dev/null", 1);
        rd = open("/dev/rsd0", 0);
        t0 = edge();
        for (i = 0; i < n; i++)
            getpid();
        g = ticks() - t0;
        t0 = edge();
        for (i = 0; i < n; i++)
            write(fd, blk, 1);
        w = ticks() - t0;
        t0 = edge();
        for (i = 0; i < 200; i++)
            read(rd, blk, 512);
        r = ticks() - t0;
        /* One VBL is 16,667 us. */
        printf("SY n=%d getpid_us=%ld write1_us=%ld read512_us=%ld\n", n,
            g * 16667L / n, w * 16667L / n, rd < 0 ? -1L : r * 16667L / 200);
    }
    printf("CA k1=%ld k4=%ld k8=%ld k16=%ld k32=%ld same=%ld cross=%ld\n",
        timeit(walk1), timeit(walk4), timeit(walk8), timeit(walk16),
        timeit(walk32), timeit(same4), timeit(cross4));
    return 0;
}
