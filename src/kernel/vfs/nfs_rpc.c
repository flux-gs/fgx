/* SPDX-License-Identifier: BSD-2-Clause
 * SPDX-FileCopyrightText: Copyright (c) 2026 flux and the FGX contributors
 * FGX-Provenance: 4.3BSD-Reno nfs/nfs_socket.c
 *   nfs_connect, nfs_disconnect, nfs_send, nfs_receive and nfs_request, after
 *   nfs/nfs_socket.c, 4.3BSD-Reno, for a TCP connection alone.  FGX deltas:
 *   the socket is reached through the network modules' call block and not
 *   called directly; a request is a flat buffer and not an mbuf chain; and
 *   one call is out at a time, where Reno queues requests and matches each
 *   reply to its own by transaction ID.  Original work:
 *   Copyright (c) 1989 The Regents of the University of California.
 *   All rights reserved.
 *   This code is derived from software contributed to Berkeley by
 *   Rick Macklem at The University of Guelph.
 */
/* nfs_rpc.c -- one remote procedure call (RFC 1831) over TCP, and its reply.
 *
 * ONE CALL AT A TIME, FOR EVERY MOUNT.  There is one buffer, nfs_buf, and
 * nfs_start takes it: a caller builds its arguments from NFS_ARGOFF, nfs_call
 * writes the header in front and sends, the reply is read back into the same
 * buffer, the caller takes the results out, and nfs_end lets the next in.
 *
 * A REPLY IS A RECORD (RFC 1831 section 10): "A record fragment is a
 * four-byte header followed by 0 to (2**31) - 1 bytes of fragment data ...
 * the highest-order bit of the header" marks the last fragment.  A reply in
 * more than one fragment is refused.  nfs_rem counts what of the record has
 * not been received, and nothing is received past it.
 *
 * ANYTHING WRONG WITH A REPLY CLOSES THE CONNECTION, because the stream is
 * then at no known place in a record: a length that does not fit, a
 * transaction ID that is not the one sent, a call refused, an error or a
 * signal while receiving.
 */

#include "fsparam.h"
#include "nfs.h"
#include "nfsproto.h"

extern int  nfs_so();
extern void nfs_put32();
extern long nfs_get32();
extern void nfs_skip();
extern int  kc_sleepi();
extern void kc_wakeup();
extern int  kc_curuid(), kc_curgid();
extern long kc_time();

int         nfs_soval;          /* nfs_so's value (src/modules/nfs/nfs_sock.s) */
long        nfs_rem;            /* of the reply's record, not yet received */

static int  nfs_busy, nfs_want; /* the buffer is taken; somebody waits for it */
static long nfs_xid;
static char nfs_sa[16];         /* a sockaddr_in, for BIND and CONNECT */
static int  nfs_blk[4];         /* SEND and RECV: offset, length, flags, bank */

#define NFS_AF_INET     2
#define NFS_SOCK_STREAM 1
#define NFS_EADDRINUSE  48


/* nfs_start -- take the buffer, and begin a call's arguments.  EINTR if a
 * signal comes while another call has it. */
int
nfs_start()
{
    while (nfs_busy) {
        nfs_want = 1;
        if (kc_sleepi((char *)&nfs_busy))
            return (EINTR);
    }
    nfs_busy = 1;
    nfs_len = NFS_ARGOFF;
    nfs_err = 0;
    return (0);
}


void
nfs_end()
{
    nfs_busy = 0;
    if (nfs_want) {
        nfs_want = 0;
        kc_wakeup((char *)&nfs_busy);
    }
}


void
nfs_disconnect(nmp)
struct nfsmount *nmp;
{
    if (nmp->nm_so)
        (void) nfs_so(BNOP_CLOSE, nmp->nm_so, 0, 0, 0);
    nmp->nm_so = 0;
}


static void
nfs_sockaddr(nmp, port, any)
struct nfsmount *nmp;
unsigned         port;
int              any;
{
    register int i;

    for (i = 0; i < 16; i++)
        nfs_sa[i] = 0;
    nfs_sa[0] = NFS_AF_INET;
    nfs_sa[2] = (char)(port >> 8);
    nfs_sa[3] = (char)port;
    if (!any)
        for (i = 0; i < 4; i++)
            nfs_sa[4 + i] = nmp->nm_addr[i];
}


/* nfs_connect -- a TCP connection to the server's `port'.  Root's is from a
 * reserved port when one is free, as Reno's nfs_connect binds one: a server
 * may refuse any other. */
static int
nfs_connect(nmp, port)
struct nfsmount *nmp;
unsigned         port;
{
    unsigned p;
    int      error;

    error = nfs_so(BNOP_SOCKET, 0, NFS_AF_INET, NFS_SOCK_STREAM, 0);
    if (error)
        return (error);
    nmp->nm_so = nfs_soval;
    if (kc_curuid() == 0)
        for (p = 1023; p >= 1000; p--) {
            nfs_sockaddr(nmp, p, 1);
            if (nfs_so(BNOP_BIND, nmp->nm_so, (int)(long)nfs_sa, 0, 16)
                != NFS_EADDRINUSE)
                break;
        }
    nfs_sockaddr(nmp, port, 0);
    error = nfs_so(BNOP_CONNECT, nmp->nm_so, (int)(long)nfs_sa, 0, 16);
    if (error) {
        nfs_disconnect(nmp);
        return (error);
    }
    nmp->nm_soport = port;
    return (0);
}


/* Receive exactly n bytes at p, which may be in any bank. */
static int
nfs_recvn(nmp, p, n)
struct nfsmount *nmp;
char            *p;
unsigned         n;
{
    int error;

    while (n > 0) {
        nfs_blk[0] = (int)(long)p;
        nfs_blk[1] = n;
        nfs_blk[2] = 0;
        nfs_blk[3] = (int)((long)p >> 16);
        error = nfs_so(BNOP_RECV, nmp->nm_so, (int)(long)nfs_blk, 0, 0);
        if (error)
            return (error);
        if (nfs_soval == 0 || (unsigned)nfs_soval > n)
            return (EIO);               /* the server closed it */
        p = &p[nfs_soval];
        n -= nfs_soval;
    }
    return (0);
}


/* nfs_rx -- n more bytes of the reply's record, onto the end of nfs_buf. */
int
nfs_rx(nmp, n)
struct nfsmount *nmp;
unsigned         n;
{
    int error;

    if ((long)n > nfs_rem || n > NFS_BUFSZ || nfs_len + n > NFS_BUFSZ)
        error = EIO;
    else
        error = nfs_recvn(nmp, &nfs_buf[nfs_len], n);
    if (error) {
        nfs_disconnect(nmp);
        return (error);
    }
    nfs_len += n;
    nfs_rem -= (long)n;
    return (0);
}


/* nfs_rxfar -- n bytes of the record to p, wherever p is: a READ's data, to
 * the buffer cache's block. */
int
nfs_rxfar(nmp, p, n)
struct nfsmount *nmp;
char            *p;
unsigned         n;
{
    int error;

    error = (long)n > nfs_rem ? EIO : nfs_recvn(nmp, p, n);
    if (error) {
        nfs_disconnect(nmp);
        return (error);
    }
    nfs_rem -= (long)n;
    return (0);
}


/* nfs_call -- send the call whose arguments nfs_start began, to `prog' at
 * the server's `port', and receive its reply's header.  With `whole' the
 * rest of the record is received too, and must fit nfs_buf; without, the
 * caller receives the results itself, with nfs_rx and nfs_rxfar.
 * -> 0 with nfs_pos at the results, or an errno.
 *
 * The header is RFC 1831's call body -- "In version 2 of the RPC protocol
 * specification, rpcvers must be equal to two" -- then the program, its
 * version and the procedure, the credential and a null verifier.  The
 * credential is AUTH_UNIX's authsys_parms, with the calling process's
 * effective user and group and no other groups. */
int
nfs_call(nmp, port, prog, vers, proc, whole)
struct nfsmount *nmp;
unsigned         port;
long             prog, vers, proc;
int              whole;
{
    int  alen, error;
    long xid, v;

    if (nfs_err)
        return (nfs_err);
    alen = nfs_len;
    nfs_len = 0;
    nfs_put32(0x80000000L | (long)(alen - 4));  /* one fragment, the last */
    if (nfs_xid == 0L)
        nfs_xid = kc_time();
    xid = ++nfs_xid;
    nfs_put32(xid);
    nfs_put32(RPC_CALL);
    nfs_put32(RPC_VER2);
    nfs_put32(prog);
    nfs_put32(vers);
    nfs_put32(proc);
    nfs_put32(RPCAUTH_UNIX);
    nfs_put32(24L);
    nfs_put32(0L);                              /* stamp */
    nfs_put32(3L);                              /* machinename: "fgx" */
    nfs_buf[nfs_len++] = 'f';
    nfs_buf[nfs_len++] = 'g';
    nfs_buf[nfs_len++] = 'x';
    nfs_buf[nfs_len++] = 0;
    nfs_put32((long)(unsigned)kc_curuid());
    nfs_put32((long)(unsigned)kc_curgid());
    nfs_put32(0L);                              /* gids<> */
    nfs_put32(RPCAUTH_NULL);
    nfs_put32(0L);
    nfs_len = alen;

    if (nmp->nm_so && nmp->nm_soport != port)
        nfs_disconnect(nmp);
    if (nmp->nm_so == 0 && (error = nfs_connect(nmp, port)) != 0)
        return (error);

    nfs_blk[0] = (int)(long)nfs_buf;
    nfs_blk[1] = alen;
    nfs_blk[2] = 0;
    nfs_blk[3] = (int)((long)nfs_buf >> 16);
    error = nfs_so(BNOP_SEND, nmp->nm_so, (int)(long)nfs_blk, 0, 0);
    if (error) {
        nfs_disconnect(nmp);
        return (error);
    }

    /* The record mark, which is not part of the record. */
    nfs_len = nfs_pos = 0;
    nfs_rem = 4L;
    if ((error = nfs_rx(nmp, 4)) != 0)
        return (error);
    v = nfs_get32();
    nfs_len = nfs_pos = 0;
    nfs_rem = v & 0x7FFFFFFFL;
    if ((v & 0x80000000L) == 0L || (whole && nfs_rem > (long)NFS_BUFSZ)) {
        nfs_disconnect(nmp);
        return (EIO);
    }

    /* xid, REPLY, MSG_ACCEPTED, the verifier's flavor and length. */
    if ((error = nfs_rx(nmp, 20)) != 0)
        return (error);
    v = nfs_get32();
    if (v != xid || nfs_get32() != RPC_REPLY) {
        nfs_disconnect(nmp);
        return (EIO);
    }
    if (nfs_get32() != RPC_MSGACCEPTED) {
        nfs_disconnect(nmp);
        return (EACCES);                /* the credential was refused */
    }
    (void) nfs_get32();
    v = nfs_get32();
    if (v < 0L || v > 400L) {           /* RFC 1831 8.2: opaque body<400> */
        nfs_disconnect(nmp);
        return (EIO);
    }
    /* The verifier's body, and accept_stat. */
    if ((error = nfs_rx(nmp, (((unsigned)v + 3) & ~3) + 4)) != 0)
        return (error);
    nfs_skip((unsigned)v);
    if (nfs_get32() != 0L) {            /* not SUCCESS */
        nfs_disconnect(nmp);
        return (EIO);
    }
    if (whole && nfs_rem > 0L)
        return (nfs_rx(nmp, (unsigned)nfs_rem));
    return (0);
}
