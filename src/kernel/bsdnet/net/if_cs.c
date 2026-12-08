/* SPDX-License-Identifier: BSD-2-Clause
 * SPDX-FileCopyrightText: Copyright (c) 2026 flux and the FGX contributors
 * FGX-Provenance: 2.11BSD usr/sys/pdpif/if_de.c
 *   Written for FGX after destart, deread and deget in usr/sys/pdpif/if_de.c,
 *   2.11BSD.  Original work:
 *   Copyright (c) 1982, 1986 Regents of the University of California.
 *   All rights reserved.
 */
/* if_cs.c -- the Uthernet's CS8900A as an Ethernet interface.  The chip is a
 * MAC and a 10BASE-T transceiver with 4 KB of memory for the frames it holds,
 * and no more: whole Ethernet frames go in and come out, which is all if_w5.c
 * asks of a W5100 too.
 *
 * THE CARD HAS NO INTERRUPT.  The chip raises none on an 8-bit bus, so it is
 * asked: csrint, from netintr, reads RxEvent.  netintr is entered when the
 * kernel's drain is asked for, which the clock does every 133 ms, and that is
 * too seldom for a chip that holds two or three full frames and a conversation
 * that waits on each.  So for CS_BUSYTICKS after a frame has come for a card
 * here or gone out by one, csrint asks for the drain again each time it is
 * entered, and the drain then runs at every system call's return and every
 * time the idle loop wakes, which the clock sees to 60 times a second.
 *
 * That costs every system call on the machine an entry to netintr, which is
 * why it stops: a card nothing is talking through is asked by the clock alone,
 * and the first frame after a silence waits up to those 133 ms.
 *
 * Every card found is an interface, cs0 the one in the lowest slot.  The scan
 * is here and not the kernel's (csattach).  The interfaces are rows of
 * if_w5.c's table, and everything that is not the chip's is done there. */
#include "param.h"
#include "mbuf.h"
#include "domain.h"
#include "protosw.h"
#include "ioctl.h"
#include "socket.h"
#include "errno.h"
#include "../net/if.h"
#include "../net/netisr.h"
#include "../net/route.h"
#include "../netinet/in.h"
#include "../netinet/in_systm.h"
#include "../netinet/in_var.h"
#include "../netinet/ip.h"
#include "../netinet/if_ether.h"
#include "../net/if_w5.h"

/* PacketPage registers, and the bits of them used, in the byte they are in. */
#define	PP_RXCFG	0x0102
#define	PP_RXCTL	0x0104
#define	PP_LINECTL	0x0112
#define	PP_SELFCTL	0x0114
#define	PP_RXEVENT	0x0124
#define	PP_SELFST	0x0136
#define	PP_BUSST	0x0138
#define	PP_IA		0x0158	/* the station's address, six bytes */

#define	RXCFG_SKIP1	0x40	/* low: let go of the frame being read */
#define	RXCTL_OURS	0x0D05	/* take good frames to this station or to all */
#define	LINECTL_ON	0x00D3	/* receive and send, by 10BASE-T */
#define	SELFCTL_RESET	0x40	/* low: reset; it clears itself */
#define	SELFST_INITD	0x80	/* low: the chip has finished starting */
#define	RXEVENT_OK	0x01	/* high: a good frame is held */
#define	BUSST_RDY	0x01	/* high: the frame bid for may be written now */

#define	CS_MINFRAME	60	/* an Ethernet minimum, without the FCS */
#define	CS_MAXFRAME	(sizeof(struct ether_header) + ETHERMTU)
#define	CS_MAXBURST	8	/* frames a pass takes before netintr goes on */

/* Reads of a register a reset may take before it is given up: the data sheet
 * allows the chip 10 ms, and a read is no shorter than 3 us on any machine. */
#define	CS_RESETPOLLS	20000

/* Ticks after a frame that the cards are asked at every chance: two seconds,
 * which keeps a conversation that answers once a second in step. */
#define	CS_BUSYTICKS	120

/* Reads of BusST a frame waits for the one before it to leave the chip.
 * A read is some 50 us at 2.8 MHz, so 60 is 3 ms, over the 1.2 ms a full frame
 * takes on the wire; past it the frame waits for the next entry. */
#define	CS_TXPOLLS	60

extern	int cs_skip(), cs_probe(), cs_rppl(), cs_rpph(), cs_rxlen();
extern	void cs_sel(), cs_wpp(), cs_wppl(), cs_txbid(), cs_rxcopy(), cs_txcopy();
extern	void kc_printstr(), w5input();
extern	int w5output(), w5ioctl(), w5_unwanted(), if_attach(), setsoftnet();
extern	int kc_ticks();

int	cs_slotx;		/* cs_asm.s: the card cs_sel was last given, as its */
int	cs_px;			/*   slot, shifted; where the data port's next byte */
unsigned cs_end;		/*   is; and where a copy stops */

static	int cs_slot[NCS];	/* the card's slot, and 0 past the last card */
static	int cs_up[NCS];
static	int cs_work;		/* a frame came for a card or went, since csrint looked */
static	long cs_busy;		/* the tick it last found that so */
#define	CS_AC(unit)	(&w5_ac[NW5 + (unit)])
#define	CS_SEL(unit)	cs_sel(cs_slot[unit] << 4, 1 << cs_slot[unit])

/* A line about card `unit', whose interface's name it begins with: cs0. */
static void
cs_say(unit, msg)
	int unit;
	char *msg;
{
	msg[2] = '0' + unit;
	kc_printstr(msg);
}

static void
cs_logmac(unit)
	int unit;
{
	static char msg[] = "cs0: attached, 00:00:00:00:00:00, slot 0";
	static char hex[] = "0123456789abcdef";
	register int i;
	register char *p = msg + 15;
	register u_char *ea = CS_AC(unit)->ac_enaddr;

	for (i = 0; i < 6; i++, p += 3) {
		p[0] = hex[(ea[i] >> 4) & 15];
		p[1] = hex[ea[i] & 15];
	}
	msg[sizeof(msg) - 2] = '0' + cs_slot[unit];
	cs_say(unit, msg);
}

/* Reset card `unit', give it its address and what to receive, and turn it on.
 * 0 if the chip does not come back from the reset or does not keep what it was
 * told, which is also what a chip not yet done with its reset does. */
static int
cs_init(unit)
	int unit;
{
	register u_char *ea = CS_AC(unit)->ac_enaddr;
	register unsigned i;

	CS_SEL(unit);
	cs_wppl(PP_SELFCTL, SELFCTL_RESET);
	for (i = 0; (cs_rppl(PP_SELFCTL) & SELFCTL_RESET) ||
	    (cs_rppl(PP_SELFST) & SELFST_INITD) == 0; i++)
		if (i >= CS_RESETPOLLS)
			return (0);
	cs_wpp(PP_RXCTL, RXCTL_OURS);
	for (i = 0; i < 6; i += 2)
		cs_wpp(PP_IA + i, ea[i] | ((unsigned)ea[i + 1] << 8));
	cs_wpp(PP_LINECTL, LINECTL_ON);
	return ((cs_rpph(PP_RXCTL) & (RXCTL_OURS >> 8)) == (RXCTL_OURS >> 8) &&
	    (cs_rppl(PP_LINECTL) & 0xC0) == (LINECTL_ON & 0xC0));
}

/* Name card `unit''s interface and bring its chip up.  0 and no interface if
 * the chip will not start.
 *
 * The address is the slot's, 00:08:DC:F6:00:<slot>, as the kernel derives a
 * W5100's (src/kernel/hwaddr.s): no two cards in a machine share a slot.  The
 * kernel applies /etc/hwaddr.conf as it brings up the cards it lists, and it
 * does not list this one, so the file does not reach it. */
static int
csattach1(unit)
	int unit;
{
	register struct arpcom *ac = CS_AC(unit);
	register struct ifnet *ifp = &ac->ac_if;
	static u_char oui[5] = { 0x00, 0x08, 0xDC, 0xF6, 0x00 };
	static char dead[] = "cs0: will not start";
	register int tries;

	bcopy((caddr_t)oui, (caddr_t)ac->ac_enaddr, sizeof(oui));
	ac->ac_enaddr[5] = cs_slot[unit];
	for (tries = 0; !cs_init(unit); tries++)
		if (tries >= 2) {
			cs_say(unit, dead);
			return (0);
		}
	cs_logmac(unit);
	ifp->if_name = "cs";
	ifp->if_unit = unit;
	ifp->if_mtu = ETHERMTU;
	ifp->if_flags = IFF_BROADCAST | IFF_NOTRAILERS;
	ifp->if_ioctl = w5ioctl;
	ifp->if_output = w5output;
	if_attach(ifp);
	cs_up[unit] = 1;
	return (1);
}

/* An interface for every CS8900A in the machine, in slot order.  The number of
 * cards found.
 *
 * The kernel's boot scan knows the W5100 and not this chip, so the slots are
 * asked here: each but one the scan found a W5100 or a disk controller in.
 * cs_probe writes to the slot, and says what (machine/cs_asm.s). */
int
csattach()
{
	register int slot, unit;

	unit = 0;
	for (slot = 1; slot <= 7 && unit < NCS; slot++) {
		if (cs_skip(slot) || !cs_probe(slot << 4, 1 << slot))
			continue;
		cs_slot[unit] = slot;
		(void) csattach1(unit);
		unit++;
	}
	return (unit);
}

/* Let go of the frame being read. */
static void
cs_skip1()
{
	cs_wppl(PP_RXCFG, cs_rppl(PP_RXCFG) | RXCFG_SKIP1);
}

/* Send card `unit''s queued frames.  A frame is bid for, and written when BusST
 * says the chip has room for it; the chip sends it when the last byte is in.
 *
 * A frame is taken from the queue only when it can be written, so one the chip
 * has no room for waits its turn there.  The chip has no room while it is
 * sending the frame before, and that is waited out, CS_TXPOLLS reads long.  It
 * has none either while its memory holds what it received, or while a frame
 * cannot leave it for want of a link, and those are not waited for: the first
 * frame of a pass asks once, and csrint is back within a tick. */
void
csstart(unit)
	int unit;
{
	register struct mbuf *m, *n;
	register int len;
	register struct ifnet *ifp = &CS_AC(unit)->ac_if;
	static char zeros[CS_MINFRAME];
	int s, polls, sent;

	sent = 0;
	while (cs_up[unit] && (m = ifp->if_snd.ifq_head) != 0) {
		len = 0;
		for (n = m; n; n = n->m_next)
			len += n->m_len;
		if (len > CS_MAXFRAME) {	/* the chip would refuse the bid */
			s = splimp();
			IF_DEQUEUE(&ifp->if_snd, m);
			splx(s);
			m_freem(m);
			ifp->if_oerrors++;
			continue;
		}
		CS_SEL(unit);
		cs_txbid(len < CS_MINFRAME ? CS_MINFRAME : len);
		for (polls = 0; (cs_rpph(PP_BUSST) & BUSST_RDY) == 0; polls++)
			if (!sent || polls >= CS_TXPOLLS)
				goto out;
		s = splimp();
		IF_DEQUEUE(&ifp->if_snd, m);
		splx(s);
		for (n = m; n; n = n->m_next)
			cs_txcopy(mtod(n, char *), n->m_len);
		if (len < CS_MINFRAME) {
			cs_txcopy(zeros, CS_MINFRAME - len);
			len = CS_MINFRAME;
		}
		if (len & 1)			/* the chip is given whole words */
			cs_txcopy(zeros, 1);
		ifp->if_opackets++;
		m_freem(m);
		sent = 1;
	}
out:
	/* What was sent will be answered, and what is still queued has yet to
	 * go: csrint is to be back before the clock's turn, also when this was
	 * entered from a socket call. */
	if (sent || ifp->if_snd.ifq_head) {
		cs_work = 1;
		setsoftnet();
	}
}

/* The rest of the frame being read, as deget: the interface pointer ipintr
 * expects goes first, and is the card's that received it. */
static struct mbuf *
csget(ifp, totlen)
	struct ifnet *ifp;
	register int totlen;
{
	struct mbuf *top, *m;
	register struct mbuf **mp;
	register int len;

	top = 0;
	mp = &top;
	while (totlen > 0) {
		MGET(m, M_DONTWAIT, MT_DATA);
		if (m == 0)
			goto bad;
		*mp = m;	/* m_freem at bad gets it, cluster or not */
		m->m_off = MMINOFF;
		len = MLEN;
		if (ifp) {
			m->m_off += sizeof(ifp);
			len -= sizeof(ifp);
		}
		if (totlen > len) {
			MCLGET(m);
			if (m->m_len == MCLBYTES) {
				len = MCLBYTES;
				if (ifp) {
					m->m_off += sizeof(ifp);
					len -= sizeof(ifp);
				}
			}
		}
		if (len > totlen)
			len = totlen;
		m->m_len = len;
		cs_rxcopy(mtod(m, char *), len);
		totlen -= len;
		if (ifp) {
			m->m_off -= sizeof(ifp);
			m->m_len += sizeof(ifp);
			*(mtod(m, struct ifnet **)) = ifp;
			ifp = (struct ifnet *)0;
		}
		mp = &m->m_next;
	}
	return (top);
bad:
	m_freem(top);
	return ((struct mbuf *)0);
}

/* Take what card `unit' has received, at most CS_MAXBURST frames a pass, and
 * then send.  Reading RxEvent is what asks: it says whether a frame is held,
 * and lets go of the one before if that was not read to its end. */
static void
csrint1(unit)
	int unit;
{
	static struct ether_header eh;
	static char odd;
	register struct ifnet *ifp = &CS_AC(unit)->ac_if;
	register int frames;
	unsigned len;
	struct mbuf *m;

	for (frames = 0; frames < CS_MAXBURST; frames++) {
		CS_SEL(unit);
		if ((cs_rpph(PP_RXEVENT) & RXEVENT_OK) == 0)
			break;
		len = cs_rxlen();
		if (len <= sizeof(eh) || len > CS_MAXFRAME + 4) {
			cs_skip1();
			ifp->if_ierrors++;
			continue;
		}
		cs_rxcopy((char *)&eh, sizeof(eh));
		/* The chip passes no group address but broadcast; a frame of a
		 * type the stack has no use for is let go unread. */
		if (w5_unwanted(&eh)) {
			cs_skip1();
			continue;
		}
		m = csget(ifp, (int)len - (int)sizeof(eh));
		if (m == 0) {
			cs_skip1();
			w5_iqdrops++;
			ifp->if_ierrors++;
			continue;
		}
		if (len & 1)			/* whole words are read, too */
			cs_rxcopy(&odd, 1);
		ifp->if_ipackets++;
		if ((eh.ether_dhost[0] & 1) == 0)	/* to this card, not to all */
			cs_work = 1;
		w5input(CS_AC(unit), &eh, m);
	}
	csstart(unit);
}

/* Every running card, in turn, and the drain asked for again while frames are
 * coming and going: see the top of this file. */
void
csrint()
{
	static long now;
	register int unit, any;

	any = 0;
	for (unit = 0; unit < NCS && cs_slot[unit]; unit++)
		if (cs_up[unit] && (CS_AC(unit)->ac_if.if_flags & IFF_RUNNING)) {
			csrint1(unit);
			any = 1;
		}
	if (!any)
		return;
	kc_ticks(&now);
	if (cs_work) {
		cs_work = 0;
		cs_busy = now;
	}
	if (now - cs_busy < CS_BUSYTICKS)
		setsoftnet();
}
