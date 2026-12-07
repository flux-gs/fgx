/* SPDX-License-Identifier: BSD-2-Clause
 * SPDX-FileCopyrightText: Copyright (c) 2026 flux and the FGX contributors
 */
/* ip_nat.c -- the hosts behind this one, seen from outside as this one.
 *
 * An interface with IFF_NAT set, ifconfig(8)'s `nat', is an outside interface.
 * A datagram ip_forward is about to send by it, which came in by another, goes
 * with this host's address on that interface as its source and a port chosen
 * here; the answer comes addressed to this host, is given the inside host's
 * address and port back, and is forwarded.  TCP, UDP and ICMP echo are
 * translated.  Anything else that would leave by an outside interface is
 * dropped, a fragment among them: it would show an inside address, and nothing
 * sent back to that address could be delivered.
 *
 * A flow is one inside address and port talking to one far address and port.
 * Each has an entry of nat_tab and a port of its own, and the entry's place is
 * in the port's low bits, so the answer finds it without a search.  The ports
 * given out are NATPORT and up; in_pcbbind's own stop at IPPORT_USERRESERVED,
 * so a socket of this host's does not have one unless it asked for it.
 *
 * The IP header's checksum is not touched: ip_output makes it again for
 * everything it sends.  The transport's is adjusted for what changed, RFC
 * 1624's way, and the data is not summed.
 *
 * Not done: a connection from outside to an inside host, there being no entry
 * to say whose it is; ICMP errors about a translated datagram, which reach
 * this host and no further; and protocols that put an address in their data.
 *
 * 2.11BSD has no translator.  The two calls to this file are in ip_input.c,
 * and ip_slowtimo runs the clock.  Everything here is at splnet, in netintr.
 */

#include "param.h"
#include "systm.h"
#include "mbuf.h"
#include "protosw.h"
#include "socket.h"
#include "errno.h"

#include "../net/if.h"
#include "../net/route.h"

#include "in.h"
#include "in_systm.h"
#include "in_var.h"
#include "ip.h"
#include "ip_var.h"
#include "ip_icmp.h"
#include "tcp.h"
#include "udp.h"

#define	NATSHIFT	5
#define	NNAT		(1 << NATSHIFT)		/* flows at one time */
#define	NATPORT		((u_short)0xC000)	/* the ports given out, and up */

/*
 * How long a flow is kept after its last datagram, in ip_slowtimo's ticks.
 * A TCP connection that has been answered and not closed gets RFC 5382's two
 * hours and four minutes; when the table is full the flow with least time left
 * is the one that goes, so a long one costs nothing until then.
 */
#define	NAT_T_ECHO	(10 * PR_SLOWHZ)
#define	NAT_T_UDP	(60 * PR_SLOWHZ)
#define	NAT_T_TCPHALF	(60 * PR_SLOWHZ)	/* unanswered, or closing */
#define	NAT_T_TCP	(7440 * PR_SLOWHZ)

/* Addresses and ports are as they lie in a datagram. */
struct nat {
	struct	in_addr n_in;		/* the inside host */
	struct	in_addr n_out;		/* this host's address, which it goes by */
	struct	in_addr n_far;		/* the host it is talking to */
	u_short	n_inport;		/* its port, or its echo id */
	u_short	n_outport;		/* the port or id it goes by */
	u_short	n_farport;		/* the far port; 0 for an echo */
	u_short	n_ttl;			/* ticks left; 0 is an entry not in use */
	u_char	n_p;			/* ip_p */
	u_char	n_flags;
};
#define	NF_ANSWERED	1		/* something has come back */
#define	NF_CLOSING	2		/* a FIN or a RST has gone by */

/* What a translation reads and writes past the IP header. */
struct nathdr {
	u_short	*h_port;		/* the port that changes */
	u_short	*h_sum;			/* the checksum it is under */
	u_short	h_far;			/* the port at the far end */
	int	h_tcp;			/* th_flags */
};

static	struct nat nat_tab[NNAT];
static	u_short nat_gen;		/* goes into each port given out */
static	int nat_live;			/* entries in use at the last tick */

extern	struct in_ifaddr *ifptoia();

/*
 * How much of ip's transport header a translation needs in one piece, or 0
 * for a protocol that is not translated.
 */
static int
nat_need(ip)
	struct ip *ip;
{

	switch (ip->ip_p) {

	case IPPROTO_TCP:
		return (sizeof (struct tcphdr));

	case IPPROTO_UDP:
		return (sizeof (struct udphdr));

	case IPPROTO_ICMP:
		return (ICMP_MINLEN);
	}
	return (0);
}

/*
 * Fill in h for the datagram at ip, whose transport header is in ip's mbuf.
 * `in' is 0 for a datagram going out, where the port that changes is the
 * source, and 1 for an answer, where it is the destination.  An echo's id is
 * its port at this end and it has none at the other.  Returns 0 for what is
 * not translated: another protocol, or an ICMP message that is not the echo,
 * or the reply, that goes this way.
 */
static int
nat_hdr(ip, in, h)
	struct ip *ip;
	int in;
	register struct nathdr *h;
{
	register caddr_t p = (caddr_t)ip + (ip->ip_hl << 2);

	h->h_tcp = 0;
	switch (ip->ip_p) {

	case IPPROTO_TCP:
		h->h_tcp = ((struct tcphdr *)p)->th_flags;
		h->h_sum = &((struct tcphdr *)p)->th_sum;
		break;

	case IPPROTO_UDP:
		h->h_sum = &((struct udphdr *)p)->uh_sum;
		break;

	case IPPROTO_ICMP:
		if (((struct icmp *)p)->icmp_type !=
		    (in ? ICMP_ECHOREPLY : ICMP_ECHO))
			return (0);
		h->h_port = &((struct icmp *)p)->icmp_id;
		h->h_sum = &((struct icmp *)p)->icmp_cksum;
		h->h_far = 0;
		return (1);

	default:
		return (0);
	}
	/* TCP and UDP both begin with the source port and the destination. */
	if (in) {
		h->h_port = (u_short *)p + 1;
		h->h_far = *(u_short *)p;
	} else {
		h->h_port = (u_short *)p;
		h->h_far = *((u_short *)p + 1);
	}
	return (1);
}

/*
 * Make the address at ap `a' and the port h names `port', and adjust the
 * checksum over them: the complement of the sum of its own complement, the
 * old words' complements and the new words.  The words are taken as they lie,
 * which is the order the sum was made in.  ICMP's sum has no address under it.
 * A UDP datagram sent without a sum stays without one, and one whose sum
 * comes to zero says all ones.
 */
static void
nat_rewrite(ip, h, ap, a, port)
	struct ip *ip;
	register struct nathdr *h;
	struct in_addr *ap;
	u_long a;
	u_short port;
{
	register u_long x;
	u_long oa;
	u_short w;

	oa = ap->s_addr;
	if (ip->ip_p == IPPROTO_UDP && *h->h_sum == 0)
		goto nosum;
	w = ~*h->h_sum;
	x = w;
	if (ip->ip_p != IPPROTO_ICMP) {
		w = ~(u_short)oa;
		x += w;
		w = ~(u_short)(oa >> 16);
		x += w;
		w = (u_short)a;
		x += w;
		w = (u_short)(a >> 16);
		x += w;
	}
	w = ~*h->h_port;
	x += w;
	x += port;
	x = (x >> 16) + (x & 0xffff);
	x = (x >> 16) + (x & 0xffff);
	w = ~(u_short)x;
	if (w == 0 && ip->ip_p == IPPROTO_UDP)
		w = 0xffff;
	*h->h_sum = w;
nosum:
	ap->s_addr = a;
	*h->h_port = port;
}

/*
 * A datagram of n's has gone by, `in' or out: start its time again.  A
 * connection is in its long state from the first answer until a FIN or a RST,
 * and a SYN going out on a closed one is the same ports used again.
 */
static void
nat_touch(n, h, in)
	register struct nat *n;
	struct nathdr *h;
	int in;
{

	if (n->n_p != IPPROTO_TCP) {
		n->n_ttl = n->n_p == IPPROTO_UDP ? NAT_T_UDP : NAT_T_ECHO;
		return;
	}
	if (h->h_tcp & (TH_FIN|TH_RST))
		n->n_flags |= NF_CLOSING;
	else if (in == 0 && (h->h_tcp & (TH_SYN|TH_ACK)) == TH_SYN)
		n->n_flags = 0;
	if (in)
		n->n_flags |= NF_ANSWERED;
	n->n_ttl = n->n_flags == NF_ANSWERED ? NAT_T_TCP : NAT_T_TCPHALF;
}

/*
 * The entry for the flow that ip, going out as `out', is of.  A new flow takes
 * an entry not in use, or failing that the one with least time left, and its
 * port is NATPORT with the entry's place in the low bits and a count above
 * them, so an entry used again does not give out the port it last had.
 */
static struct nat *
nat_flow(ip, h, out)
	register struct ip *ip;
	struct nathdr *h;
	u_long out;
{
	register struct nat *n;
	register int i;
	struct nat *least;
	u_short port;

	least = nat_tab;
	port = 0;
	for (i = 0, n = nat_tab; i < NNAT; i++, n++) {
		if (n->n_ttl < least->n_ttl) {
			least = n;
			port = i;
		}
		if (n->n_ttl && n->n_p == ip->ip_p &&
		    n->n_inport == *h->h_port && n->n_farport == h->h_far &&
		    n->n_in.s_addr == ip->ip_src.s_addr &&
		    n->n_far.s_addr == ip->ip_dst.s_addr &&
		    n->n_out.s_addr == out)
			return (n);
	}
	n = least;
	if (n->n_ttl == 0)
		nat_live++;
	n->n_in = ip->ip_src;
	n->n_out.s_addr = out;
	n->n_far = ip->ip_dst;
	n->n_inport = *h->h_port;
	n->n_farport = h->h_far;
	n->n_p = ip->ip_p;
	n->n_flags = 0;
	nat_gen++;
	port |= nat_gen << NATSHIFT;
	port = NATPORT | (port & ~NATPORT);
	n->n_outport = htons(port);
	return (n);
}

/*
 * ip_forward is about to send ip by ifp, an outside interface it did not come
 * in by.  ip_len and ip_off are in host order and ip_len counts the header.
 * Returns the datagram translated, in a new first mbuf if the transport header
 * had to be pulled up, or 0 with it freed: it was not one that is translated,
 * or ifp has no address to give it.
 */
struct ip *
ip_natout(ip, ifp)
	register struct ip *ip;
	struct ifnet *ifp;
{
	register struct mbuf *m = dtom(ip);
	register struct nat *n;
	struct in_ifaddr *ia;
	struct nathdr h;
	int need;

	need = nat_need(ip);
	if (need == 0 || (ip->ip_off &~ IP_DF))
		goto drop;
	need += ip->ip_hl << 2;
	if ((u_short)ip->ip_len < need || (ia = ifptoia(ifp)) == 0)
		goto drop;
	if (m->m_len < need) {
		if ((m = m_pullup(m, need)) == 0)
			return ((struct ip *)0);
		ip = mtod(m, struct ip *);
	}
	if (nat_hdr(ip, 0, &h) == 0)
		goto drop;
	n = nat_flow(ip, &h, IA_SIN(ia)->sin_addr.s_addr);
	nat_touch(n, &h, 0);
	nat_rewrite(ip, &h, &ip->ip_src, n->n_out.s_addr, n->n_outport);
	return (ip);
drop:
	m_freem(m);
	return ((struct ip *)0);
}

/*
 * m is a whole datagram addressed to this host that came in by ifp, an
 * outside interface; ip_len is in host order and does not count the header,
 * as ipintr has it for the protocols.  If it answers a flow in the table it is
 * the inside host's: it is translated and forwarded, and 0 is returned.  If
 * not it is this host's own and is returned, in a new first mbuf if the
 * transport header had to be pulled up to see; 0 then too if m_pullup lost it.
 */
struct mbuf *
ip_natin(m, ifp)
	register struct mbuf *m;
	struct ifnet *ifp;
{
	register struct ip *ip = mtod(m, struct ip *);
	register struct nat *n;
	struct nathdr h;
	int need;
	u_short port;

	need = nat_need(ip);
	if (need == 0 || (u_short)ip->ip_len < need)
		return (m);
	need += ip->ip_hl << 2;
	if (m->m_len < need) {
		if ((m = m_pullup(m, need)) == 0)
			return (m);
		ip = mtod(m, struct ip *);
	}
	if (nat_hdr(ip, 1, &h) == 0)
		return (m);
	port = ntohs(*h.h_port);
	if (port < NATPORT)
		return (m);
	n = &nat_tab[port & (NNAT - 1)];
	if (n->n_ttl == 0 || n->n_p != ip->ip_p ||
	    n->n_outport != *h.h_port || n->n_farport != h.h_far ||
	    n->n_far.s_addr != ip->ip_src.s_addr ||
	    n->n_out.s_addr != ip->ip_dst.s_addr)
		return (m);
	nat_touch(n, &h, 1);
	nat_rewrite(ip, &h, &ip->ip_dst, n->n_in.s_addr, n->n_inport);
	ip->ip_len += ip->ip_hl << 2;
	ip_forward(ip, ifp, 0);
	return ((struct mbuf *)0);
}

/* ip_slowtimo's tick: a flow whose time runs out gives its entry up. */
ip_nattimo()
{
	register struct nat *n;

	if (nat_live == 0)
		return;
	nat_live = 0;
	for (n = nat_tab; n < &nat_tab[NNAT]; n++)
		if (n->n_ttl && --n->n_ttl)
			nat_live++;
}
