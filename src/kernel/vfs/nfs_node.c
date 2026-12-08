/* SPDX-License-Identifier: BSD-2-Clause
 * SPDX-FileCopyrightText: Copyright (c) 2026 flux and the FGX contributors
 * FGX-Provenance: 4.3BSD-Reno nfs/nfs_node.c
 *   nfs_nhinit, nfs_hash, nfs_nget, nfs_inactive, nfs_reclaim, nfs_lock,
 *   nfs_unlock and nfs_islocked, after nfs/nfs_node.c, 4.3BSD-Reno, in
 *   isofs_node.c's shape.  FGX deltas: the node is in a table in this module
 *   and the vnode's private area holds a pointer to it, a version 3 handle
 *   being too big for the area; and a full table is ENFILE.
 *   Original work:
 *   Copyright (c) 1989 The Regents of the University of California.
 *   All rights reserved.
 *   This code is derived from software contributed to Berkeley by
 *   Rick Macklem at The University of Guelph.
 */
/* nfs_node.c -- the in-core NFS node: its table, its hash by file handle and
 * its lock.  A node is found by its handle, as nfs_nget finds it.
 */

#include "fsparam.h"
#include "vnode.h"
#include "mount.h"
#include "nfs.h"

extern int             getnewvnode();
extern int             vget();
extern void            vrele();
extern void            kc_sleep();
extern void            kc_wakeup();
extern int             kc_curpid();
extern void            kc_panic();
extern struct vnodeops nfs_vnodeops;    /* nfs_vnops.c */

#define NFSHSZ  16

struct nfshead {
    struct nfsnode *nh_chain[2];
};

static struct nfshead nfs_hashtbl[NFSHSZ];
static struct nfsnode nfs_nodes[NFS_NNODE];


void
nfs_nhinit()
{
    int i;

    for (i = 0; i < NFSHSZ; i++) {
        nfs_hashtbl[i].nh_chain[0] = (struct nfsnode *)&nfs_hashtbl[i];
        nfs_hashtbl[i].nh_chain[1] = (struct nfsnode *)&nfs_hashtbl[i];
    }
    for (i = 0; i < NFS_NNODE; i++)
        nfs_nodes[i].n_vnode = (struct vnode *)0;
}


/* nfs_hash -- Reno's: the handle's bytes summed. */
static struct nfshead *
nfs_hash(fh, len)
char *fh;
int   len;
{
    register unsigned h;
    register int      i;

    h = 0;
    for (i = 0; i < len; i++)
        h += (unsigned char)fh[i];
    return (&nfs_hashtbl[h & (NFSHSZ - 1)]);
}


static int
nfs_fhsame(np, fh, len)
struct nfsnode *np;
char           *fh;
int             len;
{
    register int i;

    if (np->n_fhlen != len)
        return (0);
    for (i = 0; i < len; i++)
        if (np->n_fh[i] != fh[i])
            return (0);
    return (1);
}


int
nfs_lock(vp)
struct vnode *vp;
{
    struct nfsnode *np;

    np = VTONFS(vp);
    while (np->n_flag & NLOCKED) {
        if (np->n_lockholder == (short)kc_curpid())
            kc_panic("nfs_lock: locking against myself");
        np->n_flag |= NWANT;
        kc_sleep((char *)np);
    }
    np->n_flag |= NLOCKED;
    np->n_lockholder = (short)kc_curpid();
    return (0);
}

int
nfs_unlock(vp)
struct vnode *vp;
{
    struct nfsnode *np;

    np = VTONFS(vp);
    np->n_flag &= ~NLOCKED;
    np->n_lockholder = 0;
    if (np->n_flag & NWANT) {
        np->n_flag &= ~NWANT;
        kc_wakeup((char *)np);
    }
    return (0);
}

int
nfs_islocked(vp)
struct vnode *vp;
{
    return ((VTONFS(vp)->n_flag & NLOCKED) ? 1 : 0);
}


/* nfs_nget -- the node for handle `fh' on mount nmp, locked and referenced:
 * the one in core, or a new one.  ENFILE when the table is full. */
int
nfs_nget(nmp, fh, len, npp)
struct nfsmount *nmp;
char            *fh;
int              len;
struct nfsnode **npp;
{
    struct nfshead *nh;
    struct nfsnode *np, *next;
    struct vnode   *nvp;
    int             error, i;

    *npp = (struct nfsnode *)0;
    if (len <= 0 || len > NFS_FHMAX)
        return (EINVAL);
    nh = nfs_hash(fh, len);
loop:
    for (np = nh->nh_chain[0]; np != (struct nfsnode *)nh; np = np->n_chain[0]) {
        if (np->n_mnt != nmp || !nfs_fhsame(np, fh, len))
            continue;
        if (np->n_flag & NLOCKED) {
            if (np->n_lockholder == (short)kc_curpid())
                kc_panic("nfs_nget: locking against myself");
            np->n_flag |= NWANT;
            kc_sleep((char *)np);
            goto loop;
        }
        if (vget(NFSTOV(np)))
            goto loop;
        (void) nfs_lock(NFSTOV(np));
        *npp = np;
        return (0);
    }

    for (i = 0; i < NFS_NNODE; i++)
        if (nfs_nodes[i].n_vnode == (struct vnode *)0)
            break;
    if (i == NFS_NNODE)
        return (ENFILE);
    error = getnewvnode(VT_NFS, nmp->nm_mountp, &nfs_vnodeops, &nvp);
    if (error)
        return (error);
    np = &nfs_nodes[i];
    np->n_vnode = nvp;
    np->n_mnt = nmp;
    np->n_flag = 0;
    np->n_lockholder = 0;
    np->n_fhlen = len;
    for (i = 0; i < len; i++)
        np->n_fh[i] = fh[i];
    VTONFS(nvp) = np;

    next = nh->nh_chain[0];
    np->n_chain[0] = next;
    np->n_chain[1] = (struct nfsnode *)nh;
    next->n_chain[1] = np;
    nh->nh_chain[0] = np;

    (void) nfs_lock(nvp);
    if (nfs_fhsame(np, nmp->nm_fh, nmp->nm_fhlen)) {
        nvp->v_type = VDIR;
        nvp->v_flag |= VROOT;   /* in nget and not nfs_root, iget's reason */
    }
    *npp = np;
    return (0);
}


/* nfs_inactive -- the last reference went.  The node stays, so the next use
 * of the file needs no lookup. */
int
nfs_inactive(vp)
struct vnode *vp;
{
    if (VTONFS(vp))
        VTONFS(vp)->n_flag = 0;
    return (0);
}

/* nfs_reclaim -- the vnode is being given to someone else: the node leaves
 * the hash and its slot in the table is free. */
int
nfs_reclaim(vp)
struct vnode *vp;
{
    struct nfsnode *np;

    np = VTONFS(vp);
    if (np == (struct nfsnode *)0)
        return (0);
    np->n_chain[0]->n_chain[1] = np->n_chain[1];
    np->n_chain[1]->n_chain[0] = np->n_chain[0];
    np->n_vnode = (struct vnode *)0;
    np->n_flag = 0;
    VTONFS(vp) = (struct nfsnode *)0;
    return (0);
}
