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
#define NFS_NNODE       64      /* nodes, in every mount together */
#define NFS_BUFSZ       1280    /* the buffer a call and its reply are in */
#define NFS_PATHMAX     96      /* an export's path, with its NUL */
#define NFS_FHMAX       64      /* a version 3 file handle's most */
#define NFS_RSIZE       1024    /* a READ's count: the buffer cache's block */
#define NFS_ATTRTIMEO   5       /* seconds a node's attributes are kept: Reno's */
#define NFSX_FATTR      84      /* a fattr3's bytes on the wire */
#define NFS_DIRCOUNT    1024    /* the reply size a READDIR asks for */

#define VT_NFS          5       /* the vnode tag; FGX-local, as VT_ISOFS is */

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
    unsigned      nm_pmport;    /* the port mapper's; 0 = 111 */
    unsigned      nm_so;        /* the connection: a socket, or 0 */
    unsigned      nm_soport;    /*   and the port it is to */
    unsigned      nm_rsize;     /* a READ's count */
    long          nm_fsid;      /* what stat and statfs give as the device */
    int           nm_fhlen;     /* the export's root: its handle */
    char          nm_fh[NFS_FHMAX];
    char          nm_path[NFS_PATHMAX];
};

#define VFSTONFS(mp)    ((struct nfsmount *)(mp)->mnt_data)

/* An NFS node, as nfsnode.h's struct nfsnode: the file's handle, which is
 * all the server knows it by.  A version 3 handle may be 64 bytes, which
 * with the rest does not fit the vnode's private area, so the nodes are a
 * table in this module and the private area holds a pointer to one.
 * n_vnode is 0 in a free node. */
struct nfsnode {
    struct nfsnode  *n_chain[2];    /* the hash chain: first */
    struct vnode    *n_vnode;
    struct nfsmount *n_mnt;
    short            n_flag;        /* NLOCKED, NWANT */
    short            n_lockholder;
    int              n_fhlen;
    char             n_fh[NFS_FHMAX];
    long             n_fileid[2];   /* the server's number for it, high word first */
    long             n_attrstamp;   /* kc_time() when n_vattr was read; 0 = never */
    long             n_mtime;       /* the modify time the cached blocks are of */
    struct vattr     n_vattr;
    /* A directory being read: the cookie and verifier READDIR continues
     * from, and the byte offset of the block they begin.  n_doff -1 is
     * none; n_deof says the directory ended at n_doff. */
    long             n_dcookie[2];
    long             n_dverf[2];
    long             n_doff;
    short            n_deof;
};

#define NLOCKED         0x0001
#define NWANT           0x0002

#define VTONFS(vp)      (*(struct nfsnode **)((vp)->v_data))
#define NFSTOV(np)      ((np)->n_vnode)

/* The network stack's operations, as include/modules.s and
 * src/kernel/bsdnet/machine/bn_sys.c number them. */
#define BNOP_SOCKET     0
#define BNOP_BIND       1
#define BNOP_CONNECT    2
#define BNOP_READ       11
#define BNOP_WRITE      12
#define BNOP_CLOSE      15

/* The network stack's struct uio and iovec (src/kernel/bsdnet/sys/uio.h),
 * which BNOP_READ and BNOP_WRITE take.  The stack's uiomove copies to and from
 * iov_base, a far pointer, and reads no segment flag. */
struct nfs_iov {
    char     *iov_base;
    unsigned  iov_len;
};
struct nfs_uio {
    struct nfs_iov *uio_iov;
    int             uio_iovcnt;
    long            uio_offset;
    unsigned        uio_resid;
    int             uio_segflg;
    int             uio_rw;     /* 0 read, 1 write */
};

/* nfs_call's programs: each with its version and the port it is at. */
#define NFS_P_NFS       0       /* NFS version 3, at nm_port or 2049 */
#define NFS_P_MOUNT     1       /* MOUNT version 3, at nm_mport */
#define NFS_P_PMAP      2       /* the port mapper, version 2, at nm_pmport or 111 */

/* The version 3 procedures the read module may call, one bit each: NULL 0,
 * GETATTR 1, LOOKUP 3, ACCESS 4, READLINK 5, READ 6, READDIR 16,
 * READDIRPLUS 17, FSSTAT 18, FSINFO 19, PATHCONF 20.  nfs_call refuses the
 * rest with EROFS. */
#define NFS_ROPROCS     0x001F007BL

/* The longest call this client makes: the RPC header, a 64-byte handle and a
 * 255-byte name with their lengths, and room to spare.  nfs_call keeps a copy
 * of it to send again. */
#define NFS_REQMAX      512

/* The kernel's lbolt, include/kernel.s WCHAN_LBOLT: woken once a second. */
#define NFS_LBOLT       ((char *)0xFF09)

extern char             nfs_buf[];
extern int              nfs_len, nfs_pos, nfs_err;
extern long             nfs_rem;
extern struct nfsmount *nfs_nmp;

#endif /* _NFS_H_ */
