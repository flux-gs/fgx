/* SPDX-License-Identifier: BSD-2-Clause
 * SPDX-FileCopyrightText: Copyright (c) 2026 flux and the FGX contributors
 * FGX-Provenance: 4.3BSD-Reno nfs/nfs_vnops.c
 *   nfs_lookup, nfs_access, nfs_getattr and the vnode operations vector,
 *   nfsv2_vnodeops, after nfs/nfs_vnops.c, 4.3BSD-Reno, in vnode.h's order,
 *   with NFS version 3's LOOKUP and GETATTR (RFC 1813 3.3.3, 3.3.1).  FGX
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
extern int  nfs_start(), nfs_call(), nfs_errno(), nfs_nget(), nfs_fhsame();
extern void nfs_end(), nfs_putopq(), nfs_skip(), nfs_loadattrcache();
extern long nfs_get32(), nfs_be32(), kc_time();
extern int  kc_curuid(), kc_curgid(), kc_curpid();
extern void vref(), vrele();


/* nfs_attr -- the node's attributes, from the server when they are older
 * than NFS_ATTRTIMEO seconds: Reno's nfs_getattrcache, then nfs_getattr's
 * GETATTR call.  One function, not two, because it is on the deepest kernel
 * stack path there is: stat, the call, and bsdnet's send under it. */
static int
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
            error = nfs_errno(st);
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
            error = nfs_errno(st);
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
    nfs_enotsup,    /* read */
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
    nfs_enotsup,    /* readdir */
    nfs_enotsup,    /* readlink */
    nfs_nullop,     /* abortop */
    nfs_inactive,
    nfs_reclaim,
    nfs_lock,
    nfs_unlock,
    nfs_enotsup,    /* bmap */
    nfs_enotsup,    /* strategy */
    nfs_nullop,     /* print */
    nfs_islocked
};
