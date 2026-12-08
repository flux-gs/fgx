/* SPDX-License-Identifier: BSD-2-Clause
 * SPDX-FileCopyrightText: Copyright (c) 2026 flux and the FGX contributors
 * FGX-Provenance: 4.3BSD-Reno nfs/nfs_vfsops.c
 *   nfs_mount, nfs_unmount, nfs_root, nfs_statfs, nfs_sync and nfs_init, after
 *   nfs/nfs_vfsops.c, 4.3BSD-Reno, in FGX's VFS terms (isofs_vfsops.c's shape).
 *   Original work:
 *   Copyright (c) 1989 The Regents of the University of California.
 *   All rights reserved.
 *   This code is derived from software contributed to Berkeley by
 *   Rick Macklem at The University of Guelph.
 */
/* nfs_vfsops.c -- mounting an NFS export.  The type is registered and answers;
 * nothing can be mounted yet.
 */

#include "fsparam.h"
#include "vnode.h"
#include "mount.h"
#include "namei.h"
#include "vfsops.h"
#include "nfs.h"

extern int           vfs_setvfsops();
extern struct vfsops nfs_vfsops;


int
nfs_mount(mp, path, data, ndp)
struct mount     *mp;
char             *path;
char             *data;
struct nameidata *ndp;
{
    return (ENOTSUP);
}


int
nfs_unmount(mp, forcibly)
struct mount *mp;
int           forcibly;
{
    return (EINVAL);
}


int
nfs_root(mp, vpp)
struct mount  *mp;
struct vnode **vpp;
{
    return (ENOTSUP);
}


int
nfs_statfs(mp, sbp)
struct mount  *mp;
struct statfs *sbp;
{
    return (ENOTSUP);
}


int
nfs_sync(mp, waitfor)
struct mount *mp;
int           waitfor;
{
    return (0);                 /* nothing is ever written */
}


/* nfs_init -- once, at module load; mount(2) cannot find the type until its
 * last line has run. */
int
nfs_init()
{
    return (vfs_setvfsops(MOUNT_NFS, &nfs_vfsops));
}


struct vfsops nfs_vfsops = {
    nfs_mount,
    nfs_unmount,
    nfs_root,
    nfs_statfs,
    nfs_sync,
    nfs_init
};
