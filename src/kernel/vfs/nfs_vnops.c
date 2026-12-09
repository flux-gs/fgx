/* SPDX-License-Identifier: BSD-2-Clause
 * SPDX-FileCopyrightText: Copyright (c) 2026 flux and the FGX contributors
 * FGX-Provenance: 4.3BSD-Reno nfs/nfs_vnops.c
 *   nfs_lookup, nfs_access, nfs_getattr, nfs_readdir (with
 *   nfs_readdirrpc), nfs_readlink (with nfs_readlinkrpc) and the vnode
 *   operations vector, nfsv2_vnodeops, after nfs/nfs_vnops.c, 4.3BSD-Reno,
 *   in vnode.h's order, with NFS version 3's LOOKUP, GETATTR, READDIR and
 *   READLINK (RFC 1813 3.3.3, 3.3.1, 3.3.16, 3.3.5).  Directory blocks are
 *   2.11BSD struct direct in isofs_vnops.c iso_readdir's form.  FGX
 *   deltas: every operation that would change a file is EROFS without a
 *   call to the server, nfs.mod being the read-only client; and a lookup
 *   lets go of the call buffer before it waits for a node.  Original work:
 *   Copyright (c) 1989 The Regents of the University of California.
 *   All rights reserved.
 *   This code is derived from software contributed to Berkeley by
 *   Rick Macklem at The University of Guelph.
 */
/* nfs_vnops.c -- what a vnode of an NFS mount does.
 *
 * A NODE'S LOCK IS NEVER WAITED FOR WITH THE CALL BUFFER TAKEN.  A process
 * holding a node can wait for the buffer (nfs_getattr), so one holding the
 * buffer must not wait for a node, or the two wait for each other.  A lookup
 * takes what it needs out of the reply and lets the buffer go before it
 * finds the node.
 */

#include "fsparam.h"
#include "vnode.h"
#include "namei.h"
#include "nfs.h"
#include "nfsproto.h"

extern int  nfs_lock(), nfs_unlock(), nfs_islocked();
extern int  nfs_inactive(), nfs_reclaim();
extern int  nfs_start(), nfs_call(), nfs_errno(), nfs_nerr(), nfs_nget(), nfs_fhsame();
extern void nfs_end(), nfs_putopq(), nfs_skip(), nfs_loadattrcache();
extern long nfs_get32(), nfs_be32(), kc_time();
extern int  kc_curuid(), kc_curgid(), kc_curpid();
extern void vref(), vrele();
extern void nfs_put32(), nfs_skipattr();
extern unsigned nfs_ino16();
extern int  uiomove();
extern int  nfs_read(), nfs_strategy();


/* nfs_attr -- the node's attributes, from the server when they are older
 * than NFS_ATTRTIMEO seconds: Reno's nfs_getattrcache, then nfs_getattr's
 * GETATTR call.  One function, not two, because it is on the deepest kernel
 * stack path there is: stat, the call, and bsdnet's send under it. */
int
nfs_attr(np)
struct nfsnode *np;
{
    long st;
    int  error;

    st = kc_time() - np->n_attrstamp;
    if (np->n_attrstamp != 0L && st >= 0L && st < (long)NFS_ATTRTIMEO)
        return (0);
    if ((error = nfs_start(np->n_mnt)) != 0)
        return (error);
    nfs_putopq(np->n_fh, np->n_fhlen);
    error = nfs_call(NFS_P_NFS, (int)NFSPROC_GETATTR, 1);
    if (error == 0) {
        st = nfs_get32();
        if (st != 0L)
            error = nfs_nerr(np, st);
        else if (nfs_err || nfs_pos + NFSX_FATTR > nfs_len)
            error = EIO;
        else
            nfs_loadattrcache(np, &nfs_buf[nfs_pos]);
    }
    nfs_end();
    return (error);
}


int
nfs_getattr(vp, vap, cred)
struct vnode *vp;
struct vattr *vap;
char         *cred;
{
    struct nfsnode *np;
    int             error;

    np = VTONFS(vp);
    if ((error = nfs_attr(np)) != 0)
        return (error);
    *vap = np->n_vattr;
    return (0);
}


/* nfs_access -- Reno's: the mode bits of the cached attributes, as
 * ufs_access checks them, and root passes.  Writing is EROFS. */
int
nfs_access(vp, mode, cred)
struct vnode *vp;
int           mode;
char         *cred;
{
    struct nfsnode *np;
    struct vattr   *vap;
    int             error;

    if (mode & VWRITE)
        return (EROFS);
    if (kc_curuid() == 0)
        return (0);
    np = VTONFS(vp);
    if ((error = nfs_attr(np)) != 0)
        return (error);
    vap = &np->n_vattr;
    if (kc_curuid() != (int)vap->va_uid) {
        mode >>= 3;
        if (kc_curgid() != (int)vap->va_gid)
            mode >>= 3;
    }
    if ((vap->va_mode & mode) != 0)
        return (0);
    return (EACCES);
}


/* The offsets in the call buffer of the handle and attributes a LOOKUP
 * found (nfs_lafh -1 when the server sent none).  They are the buffer's,
 * read by nfs_lookupnode before it lets the buffer go, and kept here rather
 * than passed: the lookup's RPC is on the deepest kernel stack path. */
static int nfs_lfh, nfs_lafh;


/* nfs_lookuprpc -- LOOKUP of ndp's name in directory dnp.  -> 0 with the
 * call buffer STILL TAKEN and nfs_lfh and nfs_lafh set, or an errno with
 * the buffer let go. */
static int
nfs_lookuprpc(dnp, ndp)
struct nfsnode   *dnp;
struct nameidata *ndp;
{
    long st, len;
    int  error;

    if ((error = nfs_start(dnp->n_mnt)) != 0)
        return (error);
    nfs_putopq(dnp->n_fh, dnp->n_fhlen);
    nfs_putopq(ndp->ni_ptr, (unsigned)ndp->ni_namelen);
    error = nfs_call(NFS_P_NFS, (int)NFSPROC_LOOKUP, 1);
    if (error == 0) {
        st = nfs_get32();
        if (st != 0L)
            error = nfs_nerr(dnp, st);
        else {
            nfs_lfh = nfs_pos;
            len = nfs_get32();
            if (len <= 0L || len > (long)NFS_FHMAX)
                error = EIO;
            else {
                nfs_skip((unsigned)len);
                nfs_lafh = -1;
                if (nfs_get32()) {
                    nfs_lafh = nfs_pos;
                    nfs_skip(NFSX_FATTR);
                }
                if (nfs_err)
                    error = EIO;
            }
        }
    }
    if (error)
        nfs_end();
    return (error);
}


/* nfs_lookupnode -- the second half of a lookup: the handle and attributes
 * out of the reply, the buffer let go, and the node found or made.  Its
 * frame holds them, so it is entered only once the call is over.  -> 0, or
 * an errno; *needattr is 1 when the node has no attributes yet. */
static int
nfs_lookupnode(dvp, ndp, needattr)
struct vnode     *dvp;
struct nameidata *ndp;
int              *needattr;
{
    char            fh[NFS_FHMAX];
    char            fa[NFSX_FATTR];
    struct nfsnode *dnp, *np;
    char           *nm;
    int             len, i, error, dotdot, haveattr;

    len = (int)nfs_be32(&nfs_buf[nfs_lfh]);
    for (i = 0; i < len; i++)
        fh[i] = nfs_buf[nfs_lfh + 4 + i];
    haveattr = nfs_lafh >= 0;
    if (haveattr)
        for (i = 0; i < NFSX_FATTR; i++)
            fa[i] = nfs_buf[nfs_lafh + i];
    nfs_end();

    *needattr = 0;
    dnp = VTONFS(dvp);
    nm = ndp->ni_ptr;
    dotdot = ndp->ni_namelen == 2 && nm[0] == '.' && nm[1] == '.';

    /* THE DIRECTORY ITSELF -- `..' at the export's root.  Locking it again
     * would be nfs_lock's panic. */
    if (nfs_fhsame(dnp, fh, len)) {
        vref(dvp);
        ndp->ni_vp = dvp;
        return (0);
    }

    /* UPWARD, THE PARENT GOES FIRST: holding a directory while locking its
     * parent is the directory deadlock, ufs_lookup's ".." arm. */
    if (dotdot) {
        nfs_unlock(dvp);
        error = nfs_nget(dnp->n_mnt, fh, len, &np);
        if (error) {
            nfs_lock(dvp);
            return (error);
        }
        if ((ndp->ni_nameiop & LOCKPARENT) && *ndp->ni_next == '\0')
            nfs_lock(dvp);
    } else {
        error = nfs_nget(dnp->n_mnt, fh, len, &np);
        if (error)
            return (error);
        if ((ndp->ni_nameiop & LOCKPARENT) == 0 || *ndp->ni_next != '\0')
            nfs_unlock(dvp);
    }
    if (haveattr)
        nfs_loadattrcache(np, fa);
    else if (np->n_attrstamp == 0L)
        *needattr = 1;
    ndp->ni_vp = NFSTOV(np);
    return (0);
}


/* nfs_lookup -- Reno's: the directory searched, here by asking the server,
 * and the node for what it names returned locked.  "." is the directory. */
int
nfs_lookup(dvp, ndp)
struct vnode     *dvp;
struct nameidata *ndp;
{
    int error, needattr;

    ndp->ni_dvp = dvp;
    ndp->ni_vp = (struct vnode *)0;
    if (dvp->v_type != VDIR)
        return (ENOTDIR);
    if ((error = nfs_access(dvp, VEXEC, (char *)0)) != 0)
        return (error);
    if (ndp->ni_namelen == 1 && ndp->ni_ptr[0] == '.') {
        vref(dvp);
        ndp->ni_vp = dvp;
        return (0);
    }
    error = nfs_lookuprpc(VTONFS(dvp), ndp);
    if (error)
        return (error);
    error = nfs_lookupnode(dvp, ndp, &needattr);
    if (error || !needattr)
        return (error);
    /* A server that sent no attributes is asked for them.  If that fails,
     * the lookup fails as namei expects one to: nothing found, and the
     * directory still locked by this process. */
    error = nfs_attr(VTONFS(ndp->ni_vp));
    if (error) {
        nfs_unlock(ndp->ni_vp);
        vrele(ndp->ni_vp);
        ndp->ni_vp = (struct vnode *)0;
        if ((VTONFS(dvp)->n_flag & NLOCKED) == 0 ||
            VTONFS(dvp)->n_lockholder != (short)kc_curpid())
            nfs_lock(dvp);
    }
    return (error);
}


/* A directory block is built here, under the call buffer. */
static char nfs_dirbuf[DIRBLKSIZ];

#define NFS_BADCOOKIE   (-1)    /* nfs_dirblk: the server refused the cookie */

/* nfs_dirblk -- the directory's next DIRBLKSIZ block: one READDIR from the
 * node's cookie (RFC 1813 3.3.16: "The cookieverf must match that returned
 * by the READDIR in which the cookie was acquired"), its entries rendered as
 * 2.11BSD struct direct and moved out through uio -- or dropped, when uio is
 * null, for a block on the way to the one asked for.  An entry that does not
 * fit is left for the next call, as Reno's nfs_readdirrpc trims the record
 * that overflows; a name over MAXNAMLEN is left out.  The last entry's
 * d_reclen runs to the block's end, dir.h's invariant.  The node's cookie,
 * verifier and offset move past what was taken.  -> 0, an errno, or
 * NFS_BADCOOKIE. */
static int
nfs_dirblk(np, uio)
struct nfsnode *np;
struct uio     *uio;
{
    struct direct *d;
    long           hi, lo, n;
    int            error, dout, last, took, at, eof, i;

    if ((error = nfs_start(np->n_mnt)) != 0)
        return (error);
    nfs_putopq(np->n_fh, np->n_fhlen);
    nfs_put32(np->n_dcookie[0]);
    nfs_put32(np->n_dcookie[1]);
    nfs_put32(np->n_dverf[0]);
    nfs_put32(np->n_dverf[1]);
    nfs_put32((long)NFS_DIRCOUNT);
    error = nfs_call(NFS_P_NFS, (int)NFSPROC_READDIR, 1);
    if (error == 0) {
        n = nfs_get32();
        if (n == NFSERR_BAD_COOKIE)
            error = NFS_BADCOOKIE;
        else if (n != 0L)
            error = nfs_nerr(np, n);
    }
    if (error) {
        nfs_end();
        return (error);
    }
    nfs_skipattr();
    np->n_dverf[0] = nfs_get32();
    np->n_dverf[1] = nfs_get32();
    for (i = 0; i < DIRBLKSIZ; i++)
        nfs_dirbuf[i] = 0;
    dout = last = took = eof = 0;
    for (;;) {
        if (nfs_get32() == 0L) {        /* the reply's last entry */
            eof = nfs_get32() != 0L;
            break;
        }
        hi = nfs_get32();
        lo = nfs_get32();
        n  = nfs_get32();
        if (nfs_err || n <= 0L || n > (long)NFS_MAXNAMLEN) {
            error = EIO;
            break;
        }
        if (n <= (long)MAXNAMLEN && dout + DIRSIZ((int)n) > DIRBLKSIZ)
            break;                      /* the next block's first */
        at = nfs_pos;
        nfs_skip((unsigned)n);
        np->n_dcookie[0] = nfs_get32();
        np->n_dcookie[1] = nfs_get32();
        if (nfs_err) {
            error = EIO;
            break;
        }
        took++;
        if (n > (long)MAXNAMLEN)
            continue;
        d = (struct direct *)&nfs_dirbuf[dout];
        d->d_ino    = (ino_t)nfs_ino16(hi, lo);
        d->d_namlen = (unsigned short)n;
        d->d_reclen = (unsigned short)DIRSIZ((int)n);
        for (i = 0; i < (int)n; i++)
            d->d_name[i] = nfs_buf[at + i];
        last = dout;
        dout += DIRSIZ((int)n);
    }
    if (error == 0 && (nfs_err || (took == 0 && !eof)))
        error = EIO;                    /* a reply that moves nothing along */
    if (error == 0 && dout == 0 && eof) {
        np->n_deof = 1;                 /* ended where the last block did */
        nfs_end();
        return (0);
    }
    if (error == 0) {
        ((struct direct *)&nfs_dirbuf[last])->d_reclen =
            (unsigned short)(DIRBLKSIZ - last);
        if (uio)
            error = uiomove(nfs_dirbuf, DIRBLKSIZ, uio);
    }
    nfs_end();
    if (error) {
        np->n_doff = -1L;               /* the cookie is past what was shown */
        return (error);
    }
    np->n_doff += (long)DIRBLKSIZ;
    np->n_deof = eof;
    return (0);
}


/* nfs_readdir -- the VOP_READDIR slot, in ufs_readdir's interface as
 * iso_readdir keeps it: offsets are multiples of DIRBLKSIZ, a request is
 * rounded down to them and one smaller than a block is EINVAL.  A read at the
 * offset the node's cookie belongs to continues from it; any other starts the
 * directory over and passes the blocks before it.  NFS3ERR_BAD_COOKIE starts
 * it over once. */
int
nfs_readdir(vp, uio, cred, eofflagp)
struct vnode *vp;
struct uio   *uio;
char         *cred;
int          *eofflagp;
{
    struct nfsnode *np;
    int             lost, again, error;

    if (vp->v_type != VDIR)
        return (ENOTDIR);
    if (uio->uio_resid < DIRBLKSIZ ||
        (uio->uio_offset & (off_t)(DIRBLKSIZ - 1)) != 0L)
        return (EINVAL);
    lost = (int)(uio->uio_resid & (DIRBLKSIZ - 1));
    uio->uio_resid        -= (unsigned short)lost;
    uio->uio_iov->iov_len  = uio->uio_resid;

    np = VTONFS(vp);
    *eofflagp = 0;
    error = again = 0;
    while (uio->uio_resid >= DIRBLKSIZ) {
        if (np->n_doff < 0L || np->n_doff > uio->uio_offset) {
            np->n_dcookie[0] = np->n_dcookie[1] = 0L;
            np->n_dverf[0] = np->n_dverf[1] = 0L;
            np->n_doff = 0L;
            np->n_deof = 0;
        }
        if (np->n_deof) {
            *eofflagp = 1;
            break;
        }
        error = nfs_dirblk(np, np->n_doff == uio->uio_offset ?
                               uio : (struct uio *)0);
        if (error == NFS_BADCOOKIE && !again) {
            again = 1;
            np->n_doff = -1L;
            error = 0;
            continue;
        }
        if (error)
            break;
    }
    if (error == NFS_BADCOOKIE)
        error = EIO;
    uio->uio_resid += (unsigned short)lost;
    return (error);
}


/* nfs_readlink -- READLINK (RFC 1813 3.3.5): the link's target, moved out
 * through uio.  Reno's nfs_readlinkrpc, called directly: there is no buffer
 * cache under it here.  A target over MAXPATHLEN is ENAMETOOLONG. */
int
nfs_readlink(vp, uio, cred)
struct vnode *vp;
struct uio   *uio;
char         *cred;
{
    struct nfsnode *np;
    long            st, n;
    int             at, error;

    if (vp->v_type != VLNK)
        return (EINVAL);
    np = VTONFS(vp);
    if ((error = nfs_start(np->n_mnt)) != 0)
        return (error);
    nfs_putopq(np->n_fh, np->n_fhlen);
    error = nfs_call(NFS_P_NFS, (int)NFSPROC_READLINK, 1);
    if (error == 0) {
        st = nfs_get32();
        nfs_skipattr();
        n = nfs_get32();
        at = nfs_pos;
        if (st != 0L)
            error = nfs_nerr(np, st);
        else if (n > (long)MAXPATHLEN)
            error = ENAMETOOLONG;
        else {
            nfs_skip((unsigned)n);
            if (n < 0L || nfs_err)
                error = EIO;
            else
                error = uiomove(&nfs_buf[at], (int)n, uio);
        }
    }
    nfs_end();
    return (error);
}


int
nfs_erofs()
{
    return (EROFS);
}

int
nfs_enotsup()
{
    return (ENOTSUP);
}

int
nfs_nullop()
{
    return (0);
}

/* A file on a server never blocks a select. */
int
nfs_select(vp, which, fflags, cred)
struct vnode *vp;
int           which;
int           fflags;
char         *cred;
{
    return (1);
}


struct vnodeops nfs_vnodeops = {
    nfs_lookup,
    nfs_erofs,      /* create */
    nfs_erofs,      /* mknod */
    nfs_nullop,     /* open */
    nfs_nullop,     /* close */
    nfs_access,
    nfs_getattr,
    nfs_erofs,      /* setattr */
    nfs_read,
    nfs_erofs,      /* write */
    nfs_enotsup,    /* ioctl */
    nfs_select,
    nfs_enotsup,    /* mmap */
    nfs_nullop,     /* fsync */
    nfs_nullop,     /* seek */
    nfs_erofs,      /* remove */
    nfs_erofs,      /* link */
    nfs_erofs,      /* rename */
    nfs_erofs,      /* mkdir */
    nfs_erofs,      /* rmdir */
    nfs_erofs,      /* symlink */
    nfs_readdir,
    nfs_readlink,
    nfs_nullop,     /* abortop */
    nfs_inactive,
    nfs_reclaim,
    nfs_lock,
    nfs_unlock,
    nfs_enotsup,    /* bmap */
    nfs_strategy,
    nfs_nullop,     /* print */
    nfs_islocked
};
