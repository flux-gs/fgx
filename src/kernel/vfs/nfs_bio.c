/* SPDX-License-Identifier: BSD-2-Clause
 * SPDX-FileCopyrightText: Copyright (c) 2026 flux and the FGX contributors
 * FGX-Provenance: 4.3BSD-Reno nfs/nfs_bio.c, nfs/nfs_vnops.c
 *   nfs_bioread (nfs_bio.c), and nfs_strategy, nfs_doio and nfs_readrpc
 *   (nfs_vnops.c) as one call, after 4.3BSD-Reno, with NFS version 3's
 *   READ (RFC 1813 3.3.6).  FGX deltas: no biod and no read-ahead, so the
 *   strategy routine makes its call itself; the data is received straight
 *   into the buffer.  Original work:
 *   Copyright (c) 1989 The Regents of the University of California.
 *   All rights reserved.
 *   This code is derived from software contributed to Berkeley by
 *   Rick Macklem at The University of Guelph.
 */
/* nfs_bio.c -- a file's data, through the buffer cache.
 *
 * A file is read in FS_BLKSIZE blocks keyed by the vnode and the block's
 * number in the file, as any vnode's are (vfs_bio.c).  A block not in the
 * cache is one READ, made by the strategy routine, with the data received
 * at the buffer's own far address rather than through the call buffer.
 */

#include "fsparam.h"
#include "vnode.h"
#include "buf.h"
#include "namei.h"
#include "nfs.h"
#include "nfsproto.h"

extern int  bread(), uiomove(), vinvalbuf();
extern void brelse(), biodone();
extern int  nfs_start(), nfs_call(), nfs_errno(), nfs_nerr(), nfs_rx(), nfs_rxfar();
extern int  nfs_attr();
extern void nfs_end(), nfs_putopq(), nfs_put32(), nfs_disconnect();
extern void nfs_loadattrcache();
extern long nfs_get32();


/* nfs_read -- the VOP_READ slot: Reno's nfs_bioread for a regular file.
 * Attributes older than NFS_ATTRTIMEO are asked for first, and when the
 * file's modify time has moved since its blocks were read they are dropped,
 * so data is at most that many seconds out of date.  A read stops at the
 * cached size, and at the end of a block the server sent short. */
int
nfs_read(vp, uio, ioflag, cred)
struct vnode *vp;
struct uio   *uio;
int           ioflag;
char         *cred;
{
    struct nfsnode *np;
    struct buf     *bp;
    long            diff;
    int             on, n, error;

    if (vp->v_type != VREG)
        return (EPERM);
    if (uio->uio_resid == 0)
        return (0);
    if (uio->uio_offset < 0L)
        return (EINVAL);
    np = VTONFS(vp);
    if ((error = nfs_attr(np)) != 0)
        return (error);
    if (np->n_mtime != np->n_vattr.va_mtime) {
        vinvalbuf(vp, 0);
        np->n_mtime = np->n_vattr.va_mtime;
    }
    do {
        diff = np->n_vattr.va_size - uio->uio_offset;
        if (diff <= 0L)
            break;
        on = (int)(uio->uio_offset & (long)(FS_BLKSIZE - 1));
        n  = FS_BLKSIZE - on;
        if ((long)n > (long)uio->uio_resid)
            n = (int)uio->uio_resid;
        if ((long)n > diff)
            n = (int)diff;
        error = bread(vp, uio->uio_offset / (long)FS_BLKSIZE, &bp);
        if (error) {
            brelse(bp);
            break;
        }
        if (bp->b_resid) {
            diff = (long)(FS_BLKSIZE - (int)bp->b_resid - on);
            if (diff <= 0L)
                n = 0;
            else if ((long)n > diff)
                n = (int)diff;
        }
        if (n > 0)
            error = uiomove(bp->b_addr + on, n, uio);
        brelse(bp);
    } while (error == 0 && uio->uio_resid > 0 && n > 0);
    return (error);
}


/* nfs_strategy -- the VOP_STRATEGY slot: one READ of the buffer's block
 * (RFC 1813 3.3.6), its data received at b_addr.  A short reply -- "the
 * server may return fewer than count bytes" -- leaves the rest zero and
 * b_resid saying how much.  The reply's attributes refresh the node's.  The
 * connection is let go on anything that leaves the stream in the middle of a
 * record.  biodone before returning: the transfer is synchronous. */
int
nfs_strategy(bp)
struct buf *bp;
{
    struct nfsnode *np;
    long            st, len;
    int             i, error;

    np = VTONFS(bp->b_vp);
    if ((bp->b_flags & B_READ) == 0)
        error = EROFS;
    else if ((error = nfs_start(np->n_mnt)) == 0) {
        nfs_putopq(np->n_fh, np->n_fhlen);
        nfs_put32(0L);
        nfs_put32(bp->b_lblkno * (long)FS_BLKSIZE);
        nfs_put32((long)bp->b_bcount);
        error = nfs_call(NFS_P_NFS, (int)NFSPROC_READ, 0);
        if (error == 0)
            error = nfs_rx(4);          /* the status nfs_call received, and this */
        if (error == 0) {
            st = nfs_get32();
            if (nfs_get32() != 0L) {        /* post_op_attr */
                if ((error = nfs_rx(NFSX_FATTR)) == 0)
                    nfs_loadattrcache(np, &nfs_buf[nfs_pos]);
                nfs_pos += NFSX_FATTR;
            }
            if (error == 0 && st != 0L) {
                error = nfs_nerr(np, st);
                if (nfs_rem != 0L)
                    nfs_disconnect(nfs_nmp);
            }
        }
        if (error == 0 && st == 0L && (error = nfs_rx(12)) == 0) {
            (void) nfs_get32();             /* count */
            (void) nfs_get32();             /* eof */
            len = nfs_get32();
            if (len < 0L || len > (long)bp->b_bcount) {
                nfs_disconnect(nfs_nmp);
                error = EIO;
            } else if ((error = nfs_rxfar(bp->b_addr, (unsigned)len)) == 0) {
                if ((len & 3L) != 0L)
                    error = nfs_rx((unsigned)(4L - (len & 3L)));
                if (error == 0 && nfs_rem != 0L) {
                    nfs_disconnect(nfs_nmp);
                    error = EIO;
                }
                for (i = (int)len; i < (int)bp->b_bcount; i++)
                    bp->b_addr[i] = 0;
                bp->b_resid = bp->b_bcount - (unsigned)len;
            }
        }
        nfs_end();
    }
    if (error) {
        bp->b_flags |= B_ERROR;
        bp->b_error = (char)error;
    }
    biodone(bp);
    return (error);
}
