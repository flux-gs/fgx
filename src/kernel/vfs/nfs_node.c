/* SPDX-License-Identifier: BSD-2-Clause
 * SPDX-FileCopyrightText: Copyright (c) 2026 flux and the FGX contributors
 * FGX-Provenance: 4.3BSD-Reno nfs/nfs_node.c
 *   nfs_nhinit, nfs_hash, nfs_nget, nfs_inactive, nfs_reclaim, nfs_lock,
 *   nfs_unlock and nfs_islocked, after nfs/nfs_node.c, 4.3BSD-Reno, in
 *   isofs_node.c's shape, and nfs_loadattrcache after nfs/nfs_subs.c.  FGX
 *   deltas: the node is in a table in this module and the vnode's private
 *   area holds a pointer to it, a version 3 handle being too big for the
 *   area; a full table is ENFILE; and the server's 64-bit file number is
 *   kept whole and folded to the 16 bits stat and readdir carry.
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
#include "nfsproto.h"

extern int             getnewvnode();
extern int             vget();
extern void            vrele();
extern void            kc_sleep();
extern void            kc_wakeup();
extern int             kc_curpid();
extern long            kc_time();
extern void            kc_panic();
extern int             nfs_errno();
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


int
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
    /* TAKEN BEFORE getnewvnode, which can sleep recycling a vnode: a
     * second nget meanwhile would otherwise find this slot free too. */
    np = &nfs_nodes[i];
    np->n_vnode = (struct vnode *)np;
    error = getnewvnode(VT_NFS, nmp->nm_mountp, &nfs_vnodeops, &nvp);
    if (error) {
        np->n_vnode = (struct vnode *)0;
        return (error);
    }
    np->n_vnode = nvp;
    np->n_mnt = nmp;
    np->n_flag = 0;
    np->n_lockholder = 0;
    np->n_attrstamp = 0L;
    np->n_doff = -1L;
    np->n_mtime = 0L;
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


/* nfs_ino16 -- the server's 64-bit file number as the 16-bit ino_t stat and
 * readdir carry, never 0.  All 64 bits go in, by a multiply: XORing the
 * halves together collided on the first directory of a real server tried.
 * Two files can still share a number, one pair in 65,536. */
/* nfs_nerr -- the errno for status st of a call on node np.  A stale
 * handle drops the node's cached attributes, as 4.4BSD-Lite2's
 * nfs_socket.c nfs_request purges the name cache "if the File Handle was
 * stale": what is asked of the node next is asked of the server. */
int
nfs_nerr(np, st)
struct nfsnode *np;
long            st;
{
    if (st == NFSERR_STALE)
        np->n_attrstamp = 0L;
    return (nfs_errno(st));
}


unsigned
nfs_ino16(hi, lo)
long hi, lo;
{
    unsigned long x;
    unsigned      n;

    x = (unsigned long)lo ^ ((unsigned long)hi * 0x85EBCA6BL);
    x *= 0x9E3779B1L;
    n = (unsigned)(x >> 16);
    return (n == 0 ? 1 : n);
}


/* Four bytes at p, high byte first. */
long
nfs_be32(p)
char *p;
{
    register unsigned char *q;

    q = (unsigned char *)p;
    return (((long)q[0] << 24) | ((long)q[1] << 16) |
            ((long)q[2] << 8) | (long)q[3]);
}


/* nfs_loadattrcache -- the fattr3 at p (RFC 1813 2.5) into the node, which
 * keeps it NFS_ATTRTIMEO seconds.  What does not fit a field here is made to:
 * a size past 2 GB is 2 GB less a byte, a user or group past 65535 is 65534,
 * nobody's.  The device is the mount's, as Reno makes it. */
void
nfs_loadattrcache(np, p)
struct nfsnode *np;
char           *p;
{
    register struct vattr *vap;
    long                   t;

    vap = &np->n_vattr;
    t = nfs_be32(p);
    vap->va_type = (t >= (long)VREG && t <= (long)VFIFO) ? (int)t : VBAD;
    vap->va_mode = (unsigned short)(nfs_be32(&p[4]) & 07777L);
    t = nfs_be32(&p[8]);
    vap->va_nlink = (t < 0L || t > 32767L) ? 32767 : (short)t;
    t = nfs_be32(&p[12]);
    vap->va_uid = (t < 0L || t > 65535L) ? (uid_t)65534 : (uid_t)t;
    t = nfs_be32(&p[16]);
    vap->va_gid = (t < 0L || t > 65535L) ? (gid_t)65534 : (gid_t)t;
    t = nfs_be32(&p[24]);
    vap->va_size = (nfs_be32(&p[20]) != 0L || t < 0L) ? 0x7FFFFFFFL : t;
    np->n_fileid[0] = nfs_be32(&p[52]);
    np->n_fileid[1] = nfs_be32(&p[56]);
    vap->va_fileid = (long)nfs_ino16(np->n_fileid[0], np->n_fileid[1]);
    vap->va_atime = nfs_be32(&p[60]);
    vap->va_mtime = nfs_be32(&p[68]);
    vap->va_ctime = nfs_be32(&p[76]);
    vap->va_fsid = np->n_mnt->nm_fsid;
    vap->va_blocksize = (long)np->n_mnt->nm_rsize;
    vap->va_flags = 0;
    vap->va_rdev = (dev_t)NODEV;
    if (vap->va_type != VBAD)
        NFSTOV(np)->v_type = vap->va_type;
    np->n_attrstamp = kc_time();
}
