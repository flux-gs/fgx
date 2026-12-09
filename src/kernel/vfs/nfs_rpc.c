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
 * nfs_start takes it for a mount: a caller builds its arguments from
 * NFS_ARGOFF, nfs_call writes the header in front and sends, the reply is read
 * back into the same buffer, the caller takes the results out, and nfs_end
 * lets the next in.  The mount the buffer was taken for is nfs_nmp, and
 * nothing below takes it as an argument.
 *
 * FEW FRAMES AND FEW ARGUMENTS, because a call is made from inside a file
 * operation and the network stack's send or receive runs on the same kernel
 * stack, under it: 1,024 bytes for the whole of a system call.  A program,
 * its version and its port are one small number, NFS_P_*.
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
#include "vnode.h"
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
extern long nfs_be32();


/* nfs_copy -- n bytes from src to dst. */
static void
nfs_copy(dst, src, n)
char *dst, *src;
int   n;
{
    while (n-- > 0)
        *dst++ = *src++;
}

int              nfs_soval;     /* nfs_so's value (src/modules/nfs/nfs_sock.s) */
long             nfs_rem;       /* of the reply's record, not yet received */
struct nfsmount *nfs_nmp;       /* the mount the buffer was taken for */

static int  nfs_busy, nfs_want; /* the buffer is taken; somebody waits for it */
static long nfs_xid;
static char nfs_sa[16];         /* a sockaddr_in, for BIND and CONNECT */
static struct nfs_iov nfs_iov;  /* READ and WRITE: the one buffer, */
static struct nfs_uio nfs_uio;  /*   and its uio */
static char nfs_req[NFS_REQMAX];/* the call as sent, to send again */
static int  nfs_again;          /* it has been sent again once */

#define NFS_AF_INET     2
#define NFS_SOCK_STREAM 1
#define NFS_EADDRINUSE  48


/* nfs_start -- take the buffer for a call on mount nmp, and begin the call's
 * arguments.  EINTR if a signal comes while another call has it. */
int
nfs_start(nmp)
struct nfsmount *nmp;
{
    while (nfs_busy) {
        nfs_want = 1;
        if (kc_sleepi((char *)&nfs_busy))
            return (EINTR);
    }
    nfs_busy = 1;
    nfs_nmp = nmp;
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
nfs_sockaddr(port, any)
unsigned port;
int      any;
{
    register int i;

    for (i = 0; i < 16; i++)
        nfs_sa[i] = 0;
    nfs_sa[0] = NFS_AF_INET;
    nfs_sa[2] = (char)(port >> 8);
    nfs_sa[3] = (char)port;
    if (!any)
        for (i = 0; i < 4; i++)
            nfs_sa[4 + i] = nfs_nmp->nm_addr[i];
}


/* nfs_connect -- a TCP connection to the server's `port'.  Root's is from a
 * reserved port when one is free, as Reno's nfs_connect binds one: a server
 * may refuse any other. */
static int
nfs_connect(port)
unsigned port;
{
    register struct nfsmount *nmp;
    unsigned p;
    int      error;

    nmp = nfs_nmp;
    error = nfs_so(BNOP_SOCKET, 0, NFS_AF_INET, NFS_SOCK_STREAM, 0);
    if (error)
        return (error);
    nmp->nm_so = nfs_soval;
    if (kc_curuid() == 0)
        for (p = 1023; p >= 1000; p--) {
            nfs_sockaddr(p, 1);
            if (nfs_so(BNOP_BIND, nmp->nm_so, (int)(long)nfs_sa, 0, 16)
                != NFS_EADDRINUSE)
                break;
        }
    nfs_sockaddr(port, 0);
    error = nfs_so(BNOP_CONNECT, nmp->nm_so, (int)(long)nfs_sa, 0, 16);
    if (error) {
        nfs_disconnect(nmp);
        return (error);
    }
    nmp->nm_soport = port;
    return (0);
}


/* nfs_io -- all n bytes at p, which may be in any bank, read from the
 * connection or written to it as read(2) and write(2) on a socket move them:
 * one uio, and the stack's uiomove moves its base and count along.  The
 * connection is closed on any error, and on a read that finds it closed. */
static int
nfs_io(op, p, n)
int      op;
char    *p;
unsigned n;
{
    int error;

    nfs_iov.iov_base = p;
    nfs_iov.iov_len = n;
    nfs_uio.uio_iov = &nfs_iov;
    nfs_uio.uio_iovcnt = 1;
    nfs_uio.uio_offset = 0L;
    nfs_uio.uio_resid = n;
    nfs_uio.uio_segflg = 0;
    nfs_uio.uio_rw = op == BNOP_READ ? 0 : 1;
    while (nfs_uio.uio_resid > 0) {
        error = nfs_so(op, nfs_nmp->nm_so, (int)(long)&nfs_uio, 0, 0);
        if (error == 0 && nfs_soval == 0)
            error = EIO;                /* the server closed it */
        if (error) {
            nfs_disconnect(nfs_nmp);
            return (error);
        }
    }
    return (0);
}


/* nfs_rx -- n more bytes of the reply's record, onto the end of nfs_buf. */
int
nfs_rx(n)
unsigned n;
{
    int error;

    if ((long)n > nfs_rem || n > NFS_BUFSZ || nfs_len + n > NFS_BUFSZ) {
        nfs_disconnect(nfs_nmp);
        return (EIO);
    }
    if ((error = nfs_io(BNOP_READ, &nfs_buf[nfs_len], n)) != 0)
        return (error);
    nfs_len += n;
    nfs_rem -= (long)n;
    return (0);
}


/* nfs_rxfar -- n bytes of the record to p, wherever p is: a READ's data, to
 * the buffer cache's block. */
int
nfs_rxfar(p, n)
char    *p;
unsigned n;
{
    int error;

    if ((long)n > nfs_rem) {
        nfs_disconnect(nfs_nmp);
        return (EIO);
    }
    if ((error = nfs_io(BNOP_READ, p, n)) != 0)
        return (error);
    nfs_rem -= (long)n;
    return (0);
}


/* nfs_hdr -- the record mark and RPC header of a call whose arguments end at
 * alen, in front of them in nfs_buf, with a new transaction ID.  -> the port
 * the mount names for the program.
 *
 * The header is RFC 1831's call body -- "In version 2 of the RPC protocol
 * specification, rpcvers must be equal to two" -- then the program, its
 * version and the procedure, the credential and a null verifier.  The
 * credential is AUTH_UNIX's authsys_parms, with the calling process's
 * effective user and group and no other groups. */
static unsigned
nfs_hdr(prog, proc, alen)
int prog, proc, alen;
{
    unsigned port;

    nfs_len = 0;
    nfs_put32(0x80000000L | (long)(alen - 4));  /* one fragment, the last */
    if (nfs_xid == 0L)
        nfs_xid = kc_time();
    nfs_put32(++nfs_xid);
    nfs_put32(RPC_CALL);
    nfs_put32(RPC_VER2);
    if (prog == NFS_P_NFS) {
        nfs_put32(NFS_PROG);
        nfs_put32(NFS_VER3);
        port = nfs_nmp->nm_port ? nfs_nmp->nm_port : NFS_PORT;
    } else if (prog == NFS_P_MOUNT) {
        nfs_put32(RPCPROG_MNT);
        nfs_put32(RPCMNT_VER3);
        port = nfs_nmp->nm_mport;
    } else {
        nfs_put32(PMAPPROG);
        nfs_put32(PMAPVERS);
        port = nfs_nmp->nm_pmport ? nfs_nmp->nm_pmport : PMAPPORT;
    }
    nfs_put32((long)proc);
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
    return (port);
}


/* nfs_call -- send the call whose arguments nfs_start began: procedure `proc'
 * of program `prog', NFS_P_NFS, NFS_P_MOUNT or NFS_P_PMAP, at the port the
 * mount names for it.  Receive the reply's header, and with `whole' the rest
 * of the record too, which must fit nfs_buf; without, the caller receives the
 * results itself, with nfs_rx and nfs_rxfar -- all but an NFS reply's
 * status, which is received here.
 * -> 0 with nfs_pos at the results, or an errno.
 *
 * A CONNECTION FOUND GONE IS MADE AGAIN AND THE CALL SENT AGAIN, ONCE, with
 * the same transaction ID: a server closes an idle connection (Reno's
 * nfs_socket.c nfs_reconnect, which resends what was outstanding).  Gone is
 * a send that fails or a first receive that finds no reply; EINTR is a
 * signal, and is answered rather than retried.
 *
 * NFS3ERR_JUKEBOX ("the server initiated the request, but was not able to
 * complete it in a timely fashion", RFC 1813 2.6) is waited out a second at a
 * time on lbolt and the call sent again with a new transaction ID, as
 * 4.4BSD-Lite2's nfs_request does for NFSERR_TRYLATER.  A signal ends the
 * wait with EINTR. */
int
nfs_call(prog, proc, whole)
int prog, proc, whole;
{
    unsigned port;
    int      alen, error;
    long     v;

    if (nfs_err)
        return (nfs_err);
    /* THE READ MODULE SENDS NO CALL THAT CHANGES A FILE.  Every vnode
     * operation that would is EROFS before it gets here; this is the one
     * place all calls pass, so it holds whatever a later change to those
     * does.  tools/check_nfs_readonly.py holds the sources to the same. */
    if (prog == NFS_P_NFS &&
        (proc < 0 || proc > 31 || ((NFS_ROPROCS >> proc) & 1L) == 0L))
        return (EROFS);
    alen = nfs_len;
    if (alen > NFS_REQMAX)
        return (EIO);
    port = nfs_hdr(prog, proc, alen);
    nfs_copy(nfs_req, nfs_buf, alen);
    nfs_again = 0;

again:
    if (nfs_nmp->nm_so && nfs_nmp->nm_soport != port)
        nfs_disconnect(nfs_nmp);
    if (nfs_nmp->nm_so == 0 && (error = nfs_connect(port)) != 0)
        return (error);
    error = nfs_io(BNOP_WRITE, nfs_buf, alen);
    if (error == 0) {
        /* The record mark, which is not part of the record. */
        nfs_len = nfs_pos = 0;
        nfs_rem = 4L;
        error = nfs_rx(4);
    }
    if (error) {
        if (error == EINTR || nfs_again)
            return (error);
        nfs_again = 1;
        nfs_copy(nfs_buf, nfs_req, alen);
        goto again;
    }
    v = nfs_get32();
    nfs_len = nfs_pos = 0;
    nfs_rem = v & 0x7FFFFFFFL;
    if ((v & 0x80000000L) == 0L || (whole && nfs_rem > (long)NFS_BUFSZ)) {
        nfs_disconnect(nfs_nmp);
        return (EIO);
    }

    /* xid, REPLY, MSG_ACCEPTED, the verifier's flavor and length. */
    if ((error = nfs_rx(20)) != 0)
        return (error);
    v = nfs_get32();
    if (v != nfs_xid || nfs_get32() != RPC_REPLY) {
        nfs_disconnect(nfs_nmp);
        return (EIO);
    }
    if (nfs_get32() != RPC_MSGACCEPTED) {
        nfs_disconnect(nfs_nmp);
        return (EACCES);                /* the credential was refused */
    }
    (void) nfs_get32();
    v = nfs_get32();
    if (v < 0L || v > 400L) {           /* RFC 1831 8.2: opaque body<400> */
        nfs_disconnect(nfs_nmp);
        return (EIO);
    }
    /* The verifier's body, and accept_stat. */
    if ((error = nfs_rx((((unsigned)v + 3) & ~3) + 4)) != 0)
        return (error);
    nfs_skip((unsigned)v);
    if (nfs_get32() != 0L) {            /* not SUCCESS */
        nfs_disconnect(nfs_nmp);
        return (EIO);
    }
    if (whole && nfs_rem > 0L && (error = nfs_rx((unsigned)nfs_rem)) != 0)
        return (error);
    if (prog != NFS_P_NFS)
        return (0);
    if (!whole && (error = nfs_rx(4)) != 0)
        return (error);
    if (nfs_be32(&nfs_buf[nfs_pos]) != NFSERR_JUKEBOX)
        return (0);
    nfs_disconnect(nfs_nmp);            /* the rest of the record is not wanted */
    v = kc_time();
    while (kc_time() <= v)
        if (kc_sleepi(NFS_LBOLT))
            return (EINTR);
    nfs_copy(nfs_buf, nfs_req, alen);
    port = nfs_hdr(prog, proc, alen);
    nfs_copy(nfs_req, nfs_buf, alen);
    nfs_again = 0;
    goto again;
}
