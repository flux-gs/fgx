/* SPDX-License-Identifier: BSD-2-Clause
 * SPDX-FileCopyrightText: Copyright (c) 2026 flux and the FGX contributors
 * FGX-Provenance: 4.3BSD-Reno nfs/nfs_vfsops.c
 *   nfs_mount, mountnfs, nfs_unmount, nfs_root, nfs_statfs, nfs_sync and
 *   nfs_init, after nfs/nfs_vfsops.c, 4.3BSD-Reno, in FGX's VFS terms
 *   (isofs_vfsops.c's shape).  FGX deltas: nfs_mount's data is a string,
 *   `[options ]a.b.c.d:/path', and not a struct nfs_args, mount(2) staging a
 *   string here; the mount asks the port mapper and mountd itself, which
 *   BSD's mount_nfs does before calling mount(2); and a mount is read-only
 *   whatever it asks for.  Original work:
 *   Copyright (c) 1989 The Regents of the University of California.
 *   All rights reserved.
 *   This code is derived from software contributed to Berkeley by
 *   Rick Macklem at The University of Guelph.
 */
/* nfs_vfsops.c -- mounting an NFS export, read-only.
 */

#include "fsparam.h"
#include "vnode.h"
#include "mount.h"
#include "namei.h"
#include "vfsops.h"
#include "nfs.h"
#include "nfsproto.h"

extern int           vfs_setvfsops(), vflush();
extern int           nfs_start(), nfs_call(), nfs_getport(), nfs_mnt();
extern int           nfs_nget(), nfs_errno(), nfs_strlen();
extern void          nfs_end(), nfs_disconnect(), nfs_nhinit();
extern int           nfs_umnt();
extern void          nfs_putopq(), nfs_skipattr();
extern long          nfs_get32();
extern struct vfsops nfs_vfsops;
int                  nfs_statfs();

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
 * options are port=N, mountport=N and pmapport=N, with commas between.
 * A newline may follow, and the name the mount was asked for by: Reno's
 * nfs_args.hostname, what df and mount(8) show.  mount_nfs(8) writes this
 * string; anything else is EINVAL.  -> the offset of the address in data,
 * or -1 with *errp set. */
static int
nfs_parse(nmp, data, errp)
struct nfsmount *nmp;
char            *data;
int             *errp;
{
    char     *p;
    long      v;
    int       i, n;
    unsigned *to;

    *errp = EINVAL;
    nmp->nm_port = nmp->nm_mport = nmp->nm_pmport = 0;
    p = data;
    for (i = 0; p[i] && p[i] != ' '; i++)
        ;
    if (p[i] == ' ') {
        for (;;) {
            if ((n = nfs_begins(p, "port=")) != 0)
                to = &nmp->nm_port;
            else if ((n = nfs_begins(p, "mountport=")) != 0)
                to = &nmp->nm_mport;
            else if ((n = nfs_begins(p, "pmapport=")) != 0)
                to = &nmp->nm_pmport;
            else
                return (-1);
            p = &p[n];
            if ((v = nfs_num(&p, 65535L)) <= 0L)
                return (-1);
            *to = (unsigned)v;
            if (*p == ' ')
                break;
            if (*p != ',')
                return (-1);
            p = &p[1];
        }
        p = &p[1];
    }
    n = (int)(p - data);
    for (i = 0; i < 4; i++) {
        if ((v = nfs_num(&p, 255L)) < 0L || *p != (i < 3 ? '.' : ':'))
            return (-1);
        nmp->nm_addr[i] = (char)v;
        p = &p[1];
    }
    if (*p != '/')
        return (-1);
    for (i = 0; p[i] && p[i] != '\n'; i++) {
        if (i >= NFS_PATHMAX - 1) {
            *errp = ENAMETOOLONG;
            return (-1);
        }
        nmp->nm_path[i] = p[i];
    }
    nmp->nm_path[i] = 0;
    return (n);
}


/* nfs_fsinfo -- FSINFO on the root: the server answers, the handle is good,
 * and a READ may ask for nm_rsize bytes.  RFC 1813 3.3.19: rtmax is "the
 * maximum size in bytes of a READ request supported by the server". */
static int
nfs_fsinfo(nmp)
struct nfsmount *nmp;
{
    long st, rtmax;
    int  error;

    if ((error = nfs_start(nmp)) != 0)
        return (error);
    nfs_putopq(nmp->nm_fh, nmp->nm_fhlen);
    error = nfs_call(NFS_P_NFS, (int)NFSPROC_FSINFO, 1);
    if (error == 0) {
        st = nfs_get32();
        if (st != 0L)
            error = nfs_errno(st);
        else {
            nfs_skipattr();
            rtmax = nfs_get32();
            if (nfs_err)
                error = EIO;
            else if (rtmax < (long)NFS_RSIZE)
                nmp->nm_rsize = rtmax < 512L ? 512 : (unsigned)rtmax;
        }
    }
    nfs_end();
    return (error);
}


/* nfs_mount -- mountnfs: find the server's mountd and nfs, ask mountd for the
 * export's root, and FSINFO it.  The connection is left open, to nfs. */
int
nfs_mount(mp, path, data, ndp)
struct mount     *mp;
char             *path;
char             *data;
struct nameidata *ndp;
{
    struct nfsmount *nmp;
    int              error, i, from;

    if (mp->mnt_flag & MNT_UPDATE)
        return (0);
    if (data == (char *)0)
        return (EINVAL);
    nmp = (struct nfsmount *)0;
    for (i = 0; i < NFS_NMOUNT; i++)
        if (nfs_mpool[i].nm_mountp == (struct mount *)0) {
            nmp = &nfs_mpool[i];
            break;
        }
    if (nmp == (struct nfsmount *)0)
        return (EMFILE);
    /* TAKEN NOW: the calls below sleep, and a second mount_nfs meanwhile
     * would otherwise find this record free too. */
    nmp->nm_mountp = mp;

    nmp->nm_so = 0;
    nmp->nm_rsize = NFS_RSIZE;
    /* THE DEVICE A STAT REPORTS: Reno's makedev(nblkdev, nfs_mntid), a major
     * no block device has and a minor that is never 0.  It is unique without
     * Reno's search of the mount list because each pool slot is one mount.
     * st_dev is 16 bits, and getwd tells a mount point from the directory
     * under it by it. */
    nmp->nm_fsid = (long)(unsigned)makedev(NBLKDEV, (int)(nmp - nfs_mpool) + 1);
    if ((from = nfs_parse(nmp, data, &error)) < 0) {
        nmp->nm_mountp = (struct mount *)0;
        return (error);
    }
    /* THE NAMES ARE TAKEN NOW, BEFORE THE FIRST CALL TO THE SERVER, as
     * Reno's nfs_mount copies its strings in before mountnfs.  `path' and
     * `data' are mount(2)'s staging buffers, shared by every system call,
     * and each call below sleeps: another process's exec restores its own
     * path into them meanwhile (far/exarea.s), and df then printed that. */
    for (i = 0; i < MNAMELEN; i++) {
        mp->mnt_stat.f_mntonname[i] = 0;
        mp->mnt_stat.f_mntfromname[i] = 0;
    }
    for (i = 0; i < MNAMELEN - 1 && path[i]; i++)
        mp->mnt_stat.f_mntonname[i] = path[i];
    for (i = from; data[i] && data[i] != '\n'; i++)
        ;
    if (data[i] == '\n')
        from = i + 1;                   /* the name as asked for */
    for (i = 0; i < MNAMELEN - 1 && data[from + i] && data[from + i] != '\n';
         i++)
        mp->mnt_stat.f_mntfromname[i] = data[from + i];
    if (nmp->nm_mport == 0 &&
        (error = nfs_getport(nmp, RPCPROG_MNT, RPCMNT_VER3, &nmp->nm_mport)) != 0)
        goto bad;
    if (nmp->nm_port == 0 &&
        (error = nfs_getport(nmp, NFS_PROG, NFS_VER3, &nmp->nm_port)) != 0)
        goto bad;
    if ((error = nfs_mnt(nmp)) != 0)
        goto bad;
    if ((error = nfs_fsinfo(nmp)) != 0) {
        (void) nfs_umnt(nmp);
        goto bad;
    }

    mp->mnt_data = (char *)nmp;
    mp->mnt_op = &nfs_vfsops;
    mp->mnt_flag |= MNT_RDONLY;
    error = nfs_statfs(mp, &mp->mnt_stat);
    if (error == 0)
        return (0);
    mp->mnt_data = (char *)0;
    (void) nfs_umnt(nmp);
bad:
    nfs_disconnect(nmp);
    nmp->nm_mountp = (struct mount *)0;
    return (error);
}


/* nfs_unmount -- the mount's vnodes go, then the server is told and the
 * connection closed, under the call buffer: a call another process is
 * making on this mount holds it, and its connection is not closed under it.
 * A signal while waiting for the buffer fails the unmount with EINTR and
 * leaves the mount.  Not forcibly: isofs_unmount's answer. */
int
nfs_unmount(mp, forcibly)
struct mount *mp;
int           forcibly;
{
    struct nfsmount *nmp;
    int              error;

    if (forcibly)
        return (EINVAL);
    nmp = VFSTONFS(mp);
    if (nmp == (struct nfsmount *)0)
        return (EINVAL);
    error = vflush(mp, (struct vnode *)0, 0);
    if (error)
        return (error);
    if ((error = nfs_umnt(nmp)) != 0)
        return (error);
    mp->mnt_data = (char *)0;
    mp->mnt_op = (struct vfsops *)0;
    nmp->nm_mountp = (struct mount *)0;
    return (0);
}


/* nfs_root -- the export's root, locked and referenced, by its handle. */
int
nfs_root(mp, vpp)
struct mount  *mp;
struct vnode **vpp;
{
    struct nfsmount *nmp;
    struct nfsnode  *np;
    int              error;

    *vpp = (struct vnode *)0;
    nmp = VFSTONFS(mp);
    error = nfs_nget(nmp, nmp->nm_fh, nmp->nm_fhlen, &np);
    if (error)
        return (error);
    *vpp = NFSTOV(np);
    return (0);
}


/* A size3, bytes, as kilobytes in a long: 2 TB and more is the most a long
 * holds. */
static long
nfs_kb()
{
    long hi, lo;

    hi = nfs_get32();
    lo = nfs_get32();
    if (hi < 0L || hi >= 0x200L)
        return (0x7FFFFFFFL);
    return ((hi << 22) | ((lo >> 10) & 0x3FFFFFL));
}

static long
nfs_count()
{
    long hi, lo;

    hi = nfs_get32();
    lo = nfs_get32();
    if (hi != 0L || lo < 0L)
        return (0x7FFFFFFFL);
    return (lo);
}


/* nfs_statfs -- FSSTAT, in 1 KB blocks. */
int
nfs_statfs(mp, sbp)
struct mount  *mp;
struct statfs *sbp;
{
    struct nfsmount *nmp;
    long             st;
    int              error, i;

    nmp = VFSTONFS(mp);
    if ((error = nfs_start(nmp)) != 0)
        return (error);
    nfs_putopq(nmp->nm_fh, nmp->nm_fhlen);
    error = nfs_call(NFS_P_NFS, (int)NFSPROC_FSSTAT, 1);
    if (error == 0) {
        st = nfs_get32();
        if (st != 0L)
            error = nfs_errno(st);
        else {
            nfs_skipattr();
            sbp->f_type   = MOUNT_NFS;
            sbp->f_flags  = (short)(mp->mnt_flag & MNT_VISFLAGMASK);
            sbp->f_fsize  = 1024L;
            sbp->f_bsize  = (long)nmp->nm_rsize;
            sbp->f_blocks = nfs_kb();
            sbp->f_bfree  = nfs_kb();
            sbp->f_bavail = nfs_kb();
            sbp->f_files  = nfs_count();
            sbp->f_ffree  = nfs_count();
            sbp->f_fsid   = nmp->nm_fsid;
            if (nfs_err)
                error = EIO;
        }
    }
    nfs_end();
    if (error == 0 && sbp != &mp->mnt_stat)
        for (i = 0; i < MNAMELEN; i++) {
            sbp->f_mntonname[i]   = mp->mnt_stat.f_mntonname[i];
            sbp->f_mntfromname[i] = mp->mnt_stat.f_mntfromname[i];
        }
    return (error);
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
    int i;

    for (i = 0; i < NFS_NMOUNT; i++)
        nfs_mpool[i].nm_mountp = (struct mount *)0;
    nfs_nhinit();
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
