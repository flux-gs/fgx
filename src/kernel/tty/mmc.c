/* SPDX-License-Identifier: BSD-2-Clause
 * SPDX-FileCopyrightText: Copyright (c) 2026 flux and the FGX contributors
 *
 * FGX-Provenance: none.  Original FGX code.  The registers are the A2FPGA
 * card's, a2fpga/hdl/sd/sd_card.sv; the commands and the order of the start
 * are the SD Physical Layer Simplified Specification's, SPI mode (chapter 7).
 */
/* mmc.c -- /dev/mmc0: the SD card in the A2FPGA card's slot.  mmc(4).
 *
 * The transfers are mmc_io.s.  This file is what happens before the first one:
 * the SD card is started, its size and its partition table are read.  It runs
 * at the first use and again after an error, so a card may be changed while
 * nothing on it is mounted, and a machine that never uses it pays nothing.
 *
 * THE UNIT IS A PARTITION.  Minor 0 is the whole card, 1 to 4 are the four
 * entries of the PC partition table in its first sector, /dev/mmc0a to mmc0d;
 * every other system that writes an SD card writes that table.
 *
 * WHY THIS BANK: it has the room (docs/history/plans/tty-kernel-bank.md,
 * "Tenants other than the tty layer").  Nothing here touches a tty.
 *
 * THIS BANK'S STATICS ARE NOT ZEROED AT LOAD, so each has an initializer.
 */

#define ENXIO   6               /* sys/errno.h */
#define EIO     5

/* The card's registers, by their index in its register file. */
#define R_FEAT2 0x0011          /* feature byte 2 */
#define F2_SD   0x40            /*   it has the SD slot */
#define R_CTL   0x0500          /* 1 select, 2-4 clock, 8 by bytes, 16 set up */

#define C_READ  1               /* mmcask's */

extern void mmcwr();            /* mmc_io.s */
extern int  mmcrd(), mmcraw(), mmcword(), mmcask(), mmcfinish();
extern void kc_log();

struct mmcpart {                /* mmc_io.s reads these */
    long p_start;               /* in sectors */
    long p_size;                /* 0: there is none */
} mmcpart[5] = { { 0L, 0L }, { 0L, 0L }, { 0L, 0L }, { 0L, 0L }, { 0L, 0L } };

int  mmcclk = 2;                /* 2: 27 MHz.  1, 13.5 MHz, after an error */
static unsigned char mmcbuf[66] = { 0 };
static char mmcmsg[48] = { 0 };
static long mmcsaid = 0L;       /* the size in the last line logged */

/* A command, and the first byte of its answer, or 255. */
static int
mmccmd(n, hi, lo)
int n;
unsigned hi, lo;
{
    unsigned char b[5];
    register int i, k, crc;

    b[0] = 0x40 | n;
    b[1] = hi >> 8;
    b[2] = hi;
    b[3] = lo >> 8;
    b[4] = lo;
    mmcraw(0xFF);
    crc = 0;
    for (i = 0; i < 5; i++) {
        for (k = 7; k >= 0; k--) {
            crc <<= 1;
            if (((crc >> 7) ^ (b[i] >> k)) & 1)
                crc ^= 9;
            crc &= 0x7F;
        }
        mmcraw(b[i]);
    }
    mmcraw(crc << 1 | 1);
    for (i = 0; i < 10; i++)
        if (((k = mmcraw(0xFF)) & 0x80) == 0)
            return (k);
    return (255);
}

/* CSD or CID: 16 bytes into mmcbuf. */
static int
mmcinfo(n)
int n;
{
    register int i, c;

    if (mmccmd(n, 0, 0) != 0)
        return (EIO);
    c = 0xFF;
    for (i = 0; i < 2000 && c == 0xFF; i++)
        c = mmcraw(0xFF);
    if (c != 0xFE)
        return (EIO);
    for (i = 0; i < 18; i++)            /* and its checksum */
        mmcbuf[i] = mmcraw(0xFF);
    return (0);
}

static char *
mmcnum(p, n)
char *p;
long n;
{
    char d[12];
    register int i;

    i = 0;
    do
        d[i++] = '0' + (int)(n % 10L);
    while ((n /= 10L) != 0L);
    while (i > 0)
        *p++ = d[--i];
    return (p);
}

static long
mmclong(b)                      /* the partition table is little-endian, as we are */
unsigned char *b;
{
    return (*(long *)b);
}

/* mmcerror -- say it: 2.11BSD's harderr().  reason is the card's, $0508. */
void
mmcerror(reason, cmd)
int reason, cmd;
{
    static char rmsg[] = "mmc0: read error 0";
    static char wmsg[] = "mmc0: write error 0";

    rmsg[17] = wmsg[18] = '0' + (reason & 7);
    kc_log(cmd == 2 ? wmsg : rmsg);
}

/* mmcattach -- start the SD card.  0, or an errno.  The registers are open. */
int
mmcattach()
{
    register int i, c;
    int v2, bytes;
    long n;
    char *p;

    for (i = 0; i < 5; i++)
        mmcpart[i].p_size = 0L;
    if ((mmcrd(R_FEAT2) & F2_SD) == 0)
        return (ENXIO);
    /* The card may be reading on from the last sector that was asked for, and
     * takes no bytes of ours before it has stopped. */
    if ((c = mmcfinish()) != 0)
        mmcerror(c, 2);
    mmcwr(R_CTL, 0);                    /* at least 74 clocks, not selected */
    for (i = 0; i < 12; i++)
        mmcraw(0xFF);
    mmcwr(R_CTL, 1);
    for (i = 0; i < 20; i++)
        if ((c = mmccmd(0, 0, 0)) == 1) /* GO_IDLE_STATE */
            break;
    if (c != 1)
        return (ENXIO);                 /* no card in the slot */
    v2 = 0;
    if (mmccmd(8, 0, 0x1AA) == 1) {     /* SEND_IF_COND: a card of version 2 */
        v2 = 0x4000;
        for (i = 0; i < 4; i++)
            c = mmcraw(0xFF);
        if (c != 0xAA)
            return (ENXIO);
    }
    (void)mmccmd(59, 0, 1);             /* it is to check what it is sent */
    /* SD_SEND_OP_COND until it is ready.  The specification allows it a
     * second; a turn here is about a millisecond. */
    for (i = 0; i < 3000; i++) {
        (void)mmccmd(55, 0, 0);
        if ((c = mmccmd(41, v2, 0)) == 0)
            break;
    }
    if (c != 0 || mmccmd(58, 0, 0) != 0)
        return (ENXIO);
    bytes = 8;                          /* SDSC: addressed by bytes */
    if (mmcraw(0xFF) & 0x40)
        bytes = 0;
    for (i = 0; i < 3; i++)
        mmcraw(0xFF);
    if (bytes)
        (void)mmccmd(16, 0, 512);

    p = mmcmsg;
    *p++ = 'm'; *p++ = 'm'; *p++ = 'c'; *p++ = '0';
    *p++ = ':'; *p++ = ' '; *p++ = '<';
    if (mmcinfo(10))                    /* CID: 3-7 are the product's name */
        return (EIO);
    for (i = 3; i < 8; i++)
        if (mmcbuf[i] > ' ' && mmcbuf[i] < 127)
            *p++ = mmcbuf[i];
    if (mmcinfo(9))                     /* CSD */
        return (EIO);
    if (mmcbuf[0] & 0x40) {
        n = (long)(mmcbuf[7] & 63) << 16 | (long)mmcbuf[8] << 8 | mmcbuf[9];
        n = (n + 1L) << 10;
    } else {
        n = (mmcbuf[6] & 3) << 10 | mmcbuf[7] << 2 | mmcbuf[8] >> 6;
        n = (n + 1L) << (((mmcbuf[9] & 3) << 1 | mmcbuf[10] >> 7) + 2
            + (mmcbuf[5] & 15) - 9);
    }
    mmcpart[0].p_size = n;

    mmcraw(0xFF);
    mmcwr(R_CTL, 0x10 | bytes | mmcclk << 1);

    /* The partition table: 64 bytes at 446 of the first sector, then 55 AA. */
    if (mmcask(0, 0, C_READ))
        return (EIO);
    for (i = 0; i < 223; i++)
        (void)mmcword();
    for (i = 0; i < 66; i += 2)
        *(int *)&mmcbuf[i] = mmcword();
    if (mmcbuf[64] == 0x55 && mmcbuf[65] == 0xAA)
        for (i = 0; i < 4; i++)
            if (mmcbuf[16 * i + 4] != 0) {      /* its type */
                mmcpart[i + 1].p_start = mmclong(&mmcbuf[16 * i + 8]);
                mmcpart[i + 1].p_size = mmclong(&mmcbuf[16 * i + 12]);
            }

    *p++ = '>'; *p++ = ' ';
    p = mmcnum(p, n);
    *p++ = ' '; *p++ = 'b'; *p++ = 'l'; *p++ = 'o'; *p++ = 'c'; *p++ = 'k';
    *p++ = 's'; *p++ = ' '; *p++ = '(';
    p = mmcnum(p, n >> 11);
    *p++ = 'M'; *p++ = 'B'; *p++ = ')'; *p = 0;
    if (n != mmcsaid)                   /* not at each start after an error */
        kc_log(mmcmsg);
    mmcsaid = n;
    return (0);
}
