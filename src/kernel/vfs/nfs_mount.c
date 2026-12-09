/* SPDX-License-Identifier: BSD-2-Clause
 * SPDX-FileCopyrightText: Copyright (c) 2026 flux and the FGX contributors
 * FGX-Provenance: 4.4BSD-Lite2 sys/nfs/nfs_subs.c
 *   The port mapper's GETPORT and the MOUNT protocol's MNT and UMNT, as BSD's
 *   mount_nfs(8) and umount(8) make them (getport and the RPCMNT_MOUNT
 *   call), here in the kernel: mount(2)'s data is a string here and a version
 *   3 handle may be 64 bytes.  nfs_errno is nfs_subs.c's nfsrv_errmap read
 *   the other way.  Original work:
 *   Copyright (c) 1989, 1993 The Regents of the University of California.
 *   All rights reserved.
 *   This code is derived from software contributed to Berkeley by
 *   Rick Macklem at The University of Guelph.
 */
/* nfs_mount.c -- the calls a mount makes before it has a file: where mountd
 * and nfs are, and the export's root handle.
 */

#include "fsparam.h"
#include "vnode.h"
#include "nfs.h"
#include "nfsproto.h"

extern int  nfs_start(), nfs_call(), nfs_getopq();
extern void nfs_end(), nfs_put32(), nfs_putopq(), nfs_skip();
extern long nfs_get32();
int         nfs_strlen();


/* nfs_errno -- an nfsstat3 or mountstat3 as an errno.  RFC 1813 2.6 gives the
 * small ones the errno values they are named for; the rest are the protocol's
 * own. */
int
nfs_errno(st)
long st;
{
    if (st > 0L && st < 100L)
        return ((int)st);
    if (st == NFSERR_BADHANDLE)
        return ((int)NFSERR_STALE);
    if (st == 10004L)                   /* NFS3ERR_NOTSUPP */
        return (ENOTSUP);
    return (EIO);
}


/* nfs_skipattr -- past a post_op_attr: a boolean and, when it is true, a
 * fattr3. */
void
nfs_skipattr()
{
    if (nfs_get32())
        nfs_skip(NFSX_V3FATTR);
}


/* nfs_getport -- the port the server's port mapper gives program `prog'
 * version `vers' over TCP, in *portp.  PMAPPROC_GETPORT; 0 is "not
 * registered", which is ENXIO here. */
int
nfs_getport(nmp, prog, vers, portp)
struct nfsmount *nmp;
long             prog, vers;
unsigned        *portp;
{
    long port;
    int  error;

    if ((error = nfs_start(nmp)) != 0)
        return (error);
    nfs_put32(prog);
    nfs_put32(vers);
    nfs_put32(IPPROTO_TCP_L);
    nfs_put32(0L);
    error = nfs_call(NFS_P_PMAP, (int)PMAPPROC_GETPORT, 1);
    if (error == 0) {
        port = nfs_get32();
        if (nfs_err || port <= 0L || port > 65535L)
            error = nfs_err ? nfs_err : ENXIO;
        else
            *portp = (unsigned)port;
    }
    nfs_end();
    return (error);
}


/* nfs_mnt -- MOUNTPROC3_MNT: the export's root handle, into nm_fh.  RFC 1813
 * 5.2.1: "the server returns an NFS version 3 protocol file handle and a
 * vector of RPC authentication flavors"; this client sends AUTH_UNIX, so a
 * vector that names flavors and not that one is EACCES. */
int
nfs_mnt(nmp)
struct nfsmount *nmp;
{
    long st, n, flav;
    int  error, unix;

    if ((error = nfs_start(nmp)) != 0)
        return (error);
    nfs_putopq(nmp->nm_path, nfs_strlen(nmp->nm_path));
    error = nfs_call(NFS_P_MOUNT, (int)RPCMNT_MOUNT, 1);
    if (error == 0) {
        st = nfs_get32();
        if (st != 0L)
            error = nfs_errno(st);
        else {
            nmp->nm_fhlen = nfs_getopq(nmp->nm_fh, NFS_FHMAX);
            n = nfs_get32();
            for (unix = (n == 0L); !nfs_err && n > 0L; n--) {
                flav = nfs_get32();
                if (flav == RPCAUTH_UNIX || flav == RPCAUTH_NULL)
                    unix = 1;
            }
            if (nfs_err || nmp->nm_fhlen <= 0)
                error = EIO;
            else if (!unix)
                error = EACCES;
        }
    }
    nfs_end();
    return (error);
}


/* nfs_umnt -- MOUNTPROC3_UMNT: the server takes this client off its mount
 * list, and the connection is closed, both under the call buffer.  The
 * answer is void and not waited on.  -> 0, or EINTR if a signal came while
 * another call had the buffer; nothing is done then. */
int
nfs_umnt(nmp)
struct nfsmount *nmp;
{
    int error;

    if ((error = nfs_start(nmp)) != 0)
        return (error);
    nfs_putopq(nmp->nm_path, nfs_strlen(nmp->nm_path));
    (void) nfs_call(NFS_P_MOUNT, (int)RPCMNT_UMOUNT, 1);
    nfs_disconnect(nmp);
    nfs_end();
    return (0);
}


int
nfs_strlen(s)
char *s;
{
    register int n;

    for (n = 0; s[n]; n++)
        ;
    return (n);
}
