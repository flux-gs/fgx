/* SPDX-License-Identifier: BSD-2-Clause
 * SPDX-FileCopyrightText: Copyright (c) 2026 flux and the FGX contributors
 *
 * FGX-Provenance: none.  Original FGX code.
 */
/* if_w5d.c -- SO_DIRECT: one connected UDP socket whose datagrams go straight
 * between the program and an Uthernet II.
 *
 * A datagram's way through sosend, udp_output, ip_output and w5output, or up
 * from w5rint through ipintr, udp_input and soreceive, is a dozen functions in
 * five banks, each run once.  On a machine with an accelerator that is mostly
 * cache misses, and then the misses of the program whose code it put out.  For
 * OpenTyrian's network game, which sends one datagram and takes one or two 35
 * times a second, it came to some 20,000 misses of a 32 KB cache each time, by a
 * model of the TransWarp GS's fitted to a real one: 16 ms of the 28 it has.
 *
 * What w5_dio (machine/w5_asm.s) does for send(2) and recv(2) instead is all in
 * one place and short.  A datagram to go gets the header made here, with its
 * lengths, its id and its checksums filled in.  One that comes is taken out of
 * the chip if the first frame there is from the peer; if it is anything else
 * the drain is asked for, and netintr takes that frame and what is behind it as
 * ever.  So the socket's own queue may hold datagrams that came before those in
 * the chip, and w5_dio leaves a socket with any there to soreceive.  It also
 * leaves it whatever is out of the ordinary: an error to report, flags, an odd
 * length to send, a run over the ring's end, a frame that waits to be sent, an
 * open /dev/bpf0.
 *
 * Meanwhile the card's receive interrupt stays off, or each of these datagrams
 * would have the drain in before recv(2) is.  The heartbeat still asks for one
 * eight times a second, and that leaves the card alone as long as recv(2) looks
 * in it and finds nobody else's frame there; so a program that has stopped
 * looking holds up the rest of the traffic for a quarter of a second.
 *
 * The header is what the route and the ARP table said when the option was set.
 * Binding, connecting, shutting down or closing the socket ends it, as does a
 * new address on the interface. */
#include "param.h"
#include "mbuf.h"
#include "domain.h"
#include "protosw.h"
#include "socket.h"
#include "socketvar.h"
#include "errno.h"
#include "../net/if.h"
#include "../net/route.h"
#include "../netinet/in.h"
#include "../netinet/in_systm.h"
#include "../netinet/in_pcb.h"
#include "../netinet/ip.h"
#include "../netinet/if_ether.h"
#include "../net/if_w5.h"

extern	int w5output(), arpknown(), in_broadcast();
extern	void w5_lock(), w5_unlock(), w5_arm(), w5_disarm(), w5_dhook();
extern	int ip_defttl;
extern	int w5_slot[];

struct	socket *w5_dso;		/* the socket, or 0 */
int	w5_dslot, w5_dcard;	/* its card: the slot, shifted, and the number */
unsigned w5_dcc;		/* where its so_rcv.sb_cc is, */
unsigned w5_derr;		/*   its so_error, */
unsigned w5_dsndq;		/*   and the interface's if_snd.ifq_len */
u_char	w5_dhdr[42];		/* Ethernet, IP and UDP */
unsigned w5_dipsum, w5_dusum;	/* sums of its fixed words, and the pseudo header's */
int	w5_dlen, w5_dflag;	/* the call's length and flags, */
int	w5_dn, w5_dw, w5_drd;	/*   and what w5_dio counts with */
u_char	w5_drx[44];		/* the frame's head, after its length in the ring */
int	w5_dlook;		/* recv(2) has looked in the card since the last drain, */
int	w5_dother;		/*   and what was first there was not its own */
int	w5_dout, w5_din;	/* datagrams since the interface's counts had them */

/* The Internet checksum's sum of n words, not yet complemented. */
static unsigned
w5_dsum(p, n)
	register u_short *p;
	register int n;
{
	u_long s = 0;

	while (--n >= 0)
		s += *p++;
	s = (s & 0xffffL) + (s >> 16);
	s = (s & 0xffffL) + (s >> 16);
	return ((unsigned)s);
}

/* What went by since the last time goes into the interface's counts: w5rint1
 * asks, eight times a second. */
void
w5_dcount()
{
	register struct ifnet *ifp = &w5_ac[w5_dcard].ac_if;

	ifp->if_opackets += w5_dout;
	ifp->if_ipackets += w5_din;
	w5_dout = w5_din = 0;
}

static void
w5_doff()
{
	w5_dhook(0);
	w5_dcount();
	w5_dso = 0;
	w5_lock(w5_slot[w5_dcard], w5_dcard);
	w5_arm();
	w5_unlock();
}

/* setsockopt(so, SOL_SOCKET, SO_DIRECT, &on).  EAGAIN until the peer's Ethernet
 * address is known, which a datagram sent finds out. */
int
w5_direct(so, on)
	register struct socket *so;
	int on;
{
	register struct inpcb *inp;
	register struct rtentry *rt;
	register u_short *w = (u_short *)w5_dhdr;
	struct ifnet *ifp;
	struct in_addr to;
	u_char ea[6];
	int unit;

	if (w5_dso == so)
		w5_doff();
	if (!on)
		return (0);
	if (so->so_type != SOCK_DGRAM ||
	    so->so_proto->pr_domain->dom_family != AF_INET)
		return (EOPNOTSUPP);
	if (w5_dso)
		return (EBUSY);
	inp = sotoinpcb(so);
	if (inp == 0 || inp->inp_faddr.s_addr == INADDR_ANY)
		return (ENOTCONN);
	rt = inp->inp_route.ro_rt;
	if (rt == 0 || (rt->rt_flags & RTF_UP) == 0)
		return (EAGAIN);
	ifp = rt->rt_ifp;
	if (ifp->if_output != w5output || (unit = W5_ROW(ifp)) >= NW5 ||
	    inp->inp_options || (so->so_options & SO_DONTROUTE))
		return (EOPNOTSUPP);
	to = inp->inp_faddr;
	if (rt->rt_flags & RTF_GATEWAY)
		to = ((struct sockaddr_in *)&rt->rt_gateway)->sin_addr;
	if (in_broadcast(to))
		return (EOPNOTSUPP);
	if (!arpknown(&to, ea))
		return (EAGAIN);

	bzero((caddr_t)w5_dhdr, sizeof(w5_dhdr));
	bcopy((caddr_t)ea, (caddr_t)w5_dhdr, 6);
	bcopy((caddr_t)w5_ac[unit].ac_enaddr, (caddr_t)w5_dhdr + 6, 6);
	w[6] = htons(ETHERTYPE_IP);
	w5_dhdr[14] = (IPVERSION << 4) | (sizeof(struct ip) >> 2);
	w5_dhdr[22] = ip_defttl;
	w5_dhdr[23] = IPPROTO_UDP;
	bcopy((caddr_t)&inp->inp_laddr, (caddr_t)w5_dhdr + 26, 4);
	bcopy((caddr_t)&inp->inp_faddr, (caddr_t)w5_dhdr + 30, 4);
	w[17] = inp->inp_lport;
	w[18] = inp->inp_fport;
	w5_dipsum = w5_dsum(&w[7], 10);
	w[19] = htons(IPPROTO_UDP);	/* where the length goes, for the sum */
	w5_dusum = w5_dsum(&w[13], 7);
	w[19] = 0;

	w5_dcc = (unsigned)(u_long)&so->so_rcv.sb_cc;
	w5_derr = (unsigned)(u_long)&so->so_error;
	w5_dsndq = (unsigned)(u_long)&ifp->if_snd.ifq_len;
	w5_dslot = w5_slot[unit];
	w5_dcard = unit;
	w5_dout = w5_din = w5_dlook = w5_dother = 0;
	w5_dso = so;
	w5_lock(w5_dslot, unit);
	w5_disarm();
	w5_unlock();
	w5_dhook((int)(u_long)so);
	return (0);
}
