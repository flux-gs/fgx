/* SPDX-License-Identifier: BSD-2-Clause
 * SPDX-FileCopyrightText: Copyright (c) 2026 flux and the FGX contributors
 * FGX-Provenance: 4.4BSD-Lite2 sys/nfs/nfsproto.h, sys/nfs/rpcv2.h
 *   The numbers of NFS version 3 (RFC 1813), of the MOUNT protocol's version
 *   3 (RFC 1813, appendix I), of the port mapper and of RPC version 2
 *   (RFC 1831), under the names nfsproto.h and rpcv2.h, 4.4BSD-Lite2, give
 *   them.  Original work:
 *   Copyright (c) 1989, 1993 The Regents of the University of California.
 *   All rights reserved.
 *   This code is derived from software contributed to Berkeley by
 *   Rick Macklem at The University of Guelph.
 */
/* nfsproto.h -- what goes on the wire.
 *
 * THE PROCEDURES HERE ARE THE ONES THAT CHANGE NOTHING.  This header is the
 * read module's, nfs.mod's, and tools/check_nfs_readonly.py fails the build if
 * a procedure that writes is named anywhere in that module's sources: a
 * mount made by nfs.mod cannot change a file on a server.
 */
#ifndef _NFSPROTO_H_
#define _NFSPROTO_H_

#define NFS_PORT        2049
#define NFS_PROG        100003L
#define NFS_VER3        3L
#define NFS_MAXNAMLEN   255
#define NFSX_V3FHMAX    64      /* a file handle's most */
#define NFSX_V3FATTR    84      /* a fattr3 */
#define NFSX_V3COOKIEVERF 8

#define NFSPROC_NULL        0L
#define NFSPROC_GETATTR     1L
#define NFSPROC_LOOKUP      3L
#define NFSPROC_ACCESS      4L
#define NFSPROC_READLINK    5L
#define NFSPROC_READ        6L
#define NFSPROC_READDIR     16L
#define NFSPROC_FSSTAT      18L
#define NFSPROC_FSINFO      19L
#define NFSPROC_PATHCONF    20L

/* nfsstat3 (RFC 1813 2.6), as far as the client tells them apart. */
#define NFSERR_PERM         1L
#define NFSERR_NOENT        2L
#define NFSERR_IO           5L
#define NFSERR_ACCES        13L
#define NFSERR_NOTDIR       20L
#define NFSERR_ISDIR        21L
#define NFSERR_INVAL        22L
#define NFSERR_ROFS         30L
#define NFSERR_NAMETOL      63L
#define NFSERR_STALE        70L
#define NFSERR_BADHANDLE    10001L
#define NFSERR_BAD_COOKIE   10003L
#define NFSERR_JUKEBOX      10008L

#define NFSV3ACCESS_READ    0x01L
#define NFSV3ACCESS_LOOKUP  0x02L
#define NFSV3ACCESS_EXECUTE 0x20L

/* ftype3 */
#define NFREG   1L
#define NFDIR   2L
#define NFBLK   3L
#define NFCHR   4L
#define NFLNK   5L
#define NFSOCK  6L
#define NFFIFO  7L

/* RPC version 2 (rpcv2.h). */
#define RPC_CALL        0L
#define RPC_REPLY       1L
#define RPC_VER2        2L
#define RPC_MSGACCEPTED 0L
#define RPCAUTH_NULL    0L
#define RPCAUTH_UNIX    1L

/* The MOUNT protocol and the port mapper. */
#define RPCPROG_MNT     100005L
#define RPCMNT_VER3     3L
#define RPCMNT_MOUNT    1L
#define RPCMNT_UMOUNT   3L
#define PMAPPORT        111
#define PMAPPROG        100000L
#define PMAPVERS        2L
#define PMAPPROC_GETPORT 3L
#define IPPROTO_TCP_L   6L

#endif /* _NFSPROTO_H_ */
