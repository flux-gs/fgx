/* SPDX-License-Identifier: BSD-2-Clause
 * SPDX-FileCopyrightText: Copyright (c) 2026 flux and the FGX contributors
 * FGX-Provenance: 4.3BSD-Reno nfs/nfsm_subs.h, nfs/xdr_subs.h
 *   What nfsm_build, nfsm_disect, nfsm_strtom and nfsm_mtouio do, after
 *   nfs/nfsm_subs.h and nfs/xdr_subs.h, 4.3BSD-Reno, on a flat buffer in
 *   place of an mbuf chain: the stack's mbufs are in the network modules'
 *   data bank, which a filesystem module's C cannot name.  Original work:
 *   Copyright (c) 1989 The Regents of the University of California.
 *   All rights reserved.
 *   This code is derived from software contributed to Berkeley by
 *   Rick Macklem at The University of Guelph.
 */
/* nfs_xdr.c -- XDR (RFC 1832) in the one buffer a call is built in and its
 * reply is read from.  Every quantity is four bytes, high byte first, or a
 * multiple of four.
 *
 * A PUT PAST THE BUFFER OR A GET PAST WHAT HAS BEEN RECEIVED SETS nfs_err and
 * does nothing else, so a caller builds or reads a whole message and asks
 * once.  Nothing here is trusted to be the size it says: a length is checked
 * against the bytes that are there before it is used.
 */

#include "fsparam.h"
#include "vnode.h"
#include "nfs.h"

char    nfs_buf[NFS_BUFSZ];
int     nfs_len;        /* bytes built, or bytes received */
int     nfs_pos;        /* where the next get reads */
int     nfs_err;        /* EIO once a put or a get has gone past the end */


void
nfs_put32(v)
long v;
{
    register char *p;

    if (nfs_len + 4 > NFS_BUFSZ) {
        nfs_err = EIO;
        return;
    }
    p = &nfs_buf[nfs_len];
    p[0] = (char)(v >> 24);
    p[1] = (char)(v >> 16);
    p[2] = (char)(v >> 8);
    p[3] = (char)v;
    nfs_len += 4;
}


/* An opaque or a string: its length, its bytes, and zeros to a multiple of
 * four (RFC 1832 3.9, "variable-length opaque data"). */
void
nfs_putopq(src, n)
char    *src;
unsigned n;
{
    register char    *p;
    register unsigned i;

    if (n > NFS_BUFSZ || nfs_len + 4 + ((n + 3) & ~3) > NFS_BUFSZ) {
        nfs_err = EIO;
        return;
    }
    nfs_put32((long)n);
    p = &nfs_buf[nfs_len];
    for (i = 0; i < n; i++)
        p[i] = src[i];
    for (; i & 3; i++)
        p[i] = 0;
    nfs_len += i;
}


long
nfs_get32()
{
    register unsigned char *p;

    if (nfs_pos + 4 > nfs_len) {
        nfs_err = EIO;
        return (0L);
    }
    p = (unsigned char *)&nfs_buf[nfs_pos];
    nfs_pos += 4;
    return (((long)p[0] << 24) | ((long)p[1] << 16) |
            ((long)p[2] << 8) | (long)p[3]);
}


/* A 64-bit quantity, as its two halves. */
void
nfs_get64(hi, lo)
long *hi, *lo;
{
    *hi = nfs_get32();
    *lo = nfs_get32();
}


void
nfs_skip(n)
unsigned n;
{
    n = (n + 3) & ~3;
    if (n > NFS_BUFSZ || nfs_pos + n > nfs_len) {
        nfs_err = EIO;
        return;
    }
    nfs_pos += n;
}


/* An opaque into dst, which holds max bytes.  -> its length, or -1 when it is
 * longer than that or than what was received. */
int
nfs_getopq(dst, max)
char    *dst;
unsigned max;
{
    register char    *p;
    register unsigned i;
    long              n;

    n = nfs_get32();
    if (nfs_err || n < 0L || n > (long)max) {
        nfs_err = EIO;
        return (-1);
    }
    p = &nfs_buf[nfs_pos];
    nfs_skip((unsigned)n);
    if (nfs_err)
        return (-1);
    for (i = 0; i < (unsigned)n; i++)
        dst[i] = p[i];
    return ((int)n);
}
