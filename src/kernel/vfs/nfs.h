/* SPDX-License-Identifier: BSD-2-Clause
 * SPDX-FileCopyrightText: Copyright (c) 2026 flux and the FGX contributors
 * FGX-Provenance: 4.3BSD-Reno nfs/nfsmount.h, nfs/nfs.h
 *   The mount structure and the client's limits, after nfsmount.h and nfs.h,
 *   4.3BSD-Reno, for NFS version 3 over TCP.  Original work:
 *   Copyright (c) 1989 The Regents of the University of California.
 *   All rights reserved.
 *   This code is derived from software contributed to Berkeley by
 *   Rick Macklem at The University of Guelph.
 */
/* nfs.h -- the NFS client, nfs.mod.  A read-only client of NFS version 3 over
 * TCP: this module holds no call that changes a file on a server.
 */
#ifndef _NFS_H_
#define _NFS_H_

#define NFS_NMOUNT      4       /* mounts at once */
#define NFS_BUFSZ       1280    /* the buffer a call and its reply are in */
#define NFS_PATHMAX     96      /* an export's path, with its NUL */

/* WHERE A CALL'S ARGUMENTS START in nfs_buf: after the record mark (4), the
 * call header (24), the AUTH_UNIX credential nfs_call writes (8 and a body of
 * 24) and the null verifier (8). */
#define NFS_ARGOFF      68

/* An NFS mount, as nfsmount.h's struct nfsmount: where the server is and the
 * connection to it.  nm_mountp is 0 in a free slot. */
struct nfsmount {
    struct mount *nm_mountp;
    char          nm_addr[4];   /* the server, in network order */
    unsigned      nm_port;      /* nfs's port; 0 = ask the port mapper */
    unsigned      nm_mport;     /* mountd's; 0 = ask */
    unsigned      nm_so;        /* the connection: a socket, or 0 */
    unsigned      nm_soport;    /*   and the port it is to */
    char          nm_path[NFS_PATHMAX];
};

/* The network stack's operations, as include/modules.s and
 * src/kernel/bsdnet/machine/bn_sys.c number them. */
#define BNOP_SOCKET     0
#define BNOP_BIND       1
#define BNOP_CONNECT    2
#define BNOP_SEND       5
#define BNOP_RECV       6
#define BNOP_CLOSE      15

extern char nfs_buf[];
extern int  nfs_len, nfs_pos, nfs_err;
extern long nfs_rem;

#endif /* _NFS_H_ */
