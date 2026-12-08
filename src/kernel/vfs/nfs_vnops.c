/* SPDX-License-Identifier: BSD-2-Clause
 * SPDX-FileCopyrightText: Copyright (c) 2026 flux and the FGX contributors
 * FGX-Provenance: 4.3BSD-Reno nfs/nfs_vnops.c
 *   The vnode operations vector, nfsv2_vnodeops, after nfs/nfs_vnops.c,
 *   4.3BSD-Reno, in vnode.h's order.  FGX delta: every operation that would
 *   change a file is EROFS without a call to the server, nfs.mod being the
 *   read-only client.  Original work:
 *   Copyright (c) 1989 The Regents of the University of California.
 *   All rights reserved.
 *   This code is derived from software contributed to Berkeley by
 *   Rick Macklem at The University of Guelph.
 */
/* nfs_vnops.c -- what a vnode of an NFS mount does.  The root is reached and
 * nothing below it yet.
 */

#include "fsparam.h"
#include "vnode.h"
#include "nfs.h"

extern int nfs_lock(), nfs_unlock(), nfs_islocked();
extern int nfs_inactive(), nfs_reclaim();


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
    nfs_enotsup,    /* lookup */
    nfs_erofs,      /* create */
    nfs_erofs,      /* mknod */
    nfs_nullop,     /* open */
    nfs_nullop,     /* close */
    nfs_enotsup,    /* access */
    nfs_enotsup,    /* getattr */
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
