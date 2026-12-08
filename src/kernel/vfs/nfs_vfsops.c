/* SPDX-License-Identifier: BSD-2-Clause
 * SPDX-FileCopyrightText: Copyright (c) 2026 flux and the FGX contributors
 * FGX-Provenance: 4.3BSD-Reno nfs/nfs_vfsops.c
 *   nfs_mount, nfs_unmount, nfs_root, nfs_statfs, nfs_sync and nfs_init, after
 *   nfs/nfs_vfsops.c, 4.3BSD-Reno, in FGX's VFS terms (isofs_vfsops.c's shape).
 *   FGX delta: nfs_mount's data is a string, `[options ]a.b.c.d:/path', and
 *   not a struct nfs_args: mount(2) stages data as a string here.
 *   Original work:
 *   Copyright (c) 1989 The Regents of the University of California.
 *   All rights reserved.
 *   This code is derived from software contributed to Berkeley by
 *   Rick Macklem at The University of Guelph.
 */
/* nfs_vfsops.c -- mounting an NFS export.  The server is reached and answers
 * a call; nothing can be mounted yet.
 */

#include "fsparam.h"
#include "vnode.h"
#include "mount.h"
#include "namei.h"
#include "vfsops.h"
#include "nfs.h"
#include "nfsproto.h"

extern int           vfs_setvfsops();
extern int           nfs_start(), nfs_call();
extern void          nfs_end(), nfs_disconnect();
extern struct vfsops nfs_vfsops;

static struct nfsmount nfs_mpool[NFS_NMOUNT];


/* A decimal number at *pp, at most `max'; *pp is left after it.  -1 when
 * there is no digit or the number is larger. */
static long
nfs_num(pp, max)
char **pp;
long   max;
{
    register char *p;
    long           v;

    p = *pp;
    if (*p < '0' || *p > '9')
        return (-1L);
    for (v = 0L; *p >= '0' && *p <= '9'; p++)
        if ((v = v * 10L + (long)(*p - '0')) > max)
            return (-1L);
    *pp = p;
    return (v);
}


/* Does the string at p begin with `word'?  -> the length matched, or 0. */
static int
nfs_begins(p, word)
register char *p, *word;
{
    register int n;

    for (n = 0; word[n]; n++)
        if (p[n] != word[n])
            return (0);
    return (n);
}


/* nfs_parse -- mount(2)'s data, `[options ]a.b.c.d:/path', into nmp.  The
 * options are port=N and mountport=N, with commas between.  mount_nfs(8)
 * writes this string; anything else is EINVAL. */
static int
nfs_parse(nmp, data)
struct nfsmount *nmp;
char            *data;
{
    char *p;
    long  v;
    int   i, n;

    nmp->nm_port = nmp->nm_mport = 0;
    p = data;
    for (i = 0; p[i] && p[i] != ' '; i++)
        ;
    if (p[i] == ' ') {
        for (;;) {
            if ((n = nfs_begins(p, "port=")) != 0) {
                p = &p[n];
                if ((v = nfs_num(&p, 65535L)) <= 0L)
                    return (EINVAL);
                nmp->nm_port = (unsigned)v;
            } else if ((n = nfs_begins(p, "mountport=")) != 0) {
                p = &p[n];
                if ((v = nfs_num(&p, 65535L)) <= 0L)
                    return (EINVAL);
                nmp->nm_mport = (unsigned)v;
            } else
                return (EINVAL);
            if (*p == ' ')
                break;
            if (*p != ',')
                return (EINVAL);
            p = &p[1];
        }
        p = &p[1];
    }
    for (i = 0; i < 4; i++) {
        if ((v = nfs_num(&p, 255L)) < 0L || *p != (i < 3 ? '.' : ':'))
            return (EINVAL);
        nmp->nm_addr[i] = (char)v;
        p = &p[1];
    }
    if (*p != '/')
        return (EINVAL);
    for (i = 0; p[i]; i++) {
        if (i >= NFS_PATHMAX - 1)
            return (ENAMETOOLONG);
        nmp->nm_path[i] = p[i];
    }
    nmp->nm_path[i] = 0;
    return (0);
}


int
nfs_mount(mp, path, data, ndp)
struct mount     *mp;
char             *path;
char             *data;
struct nameidata *ndp;
{
    struct nfsmount *nmp;
    int              error;

    nmp = &nfs_mpool[0];
    nmp->nm_so = 0;
    if ((error = nfs_parse(nmp, data)) != 0)
        return (error);
    if ((error = nfs_start()) != 0)
        return (error);
    error = nfs_call(nmp, nmp->nm_port ? nmp->nm_port : NFS_PORT,
                     NFS_PROG, NFS_VER3, NFSPROC_NULL, 1);
    nfs_end();
    nfs_disconnect(nmp);
    return (error ? error : ENOTSUP);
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
