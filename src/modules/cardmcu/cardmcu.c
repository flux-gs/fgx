/* SPDX-License-Identifier: BSD-2-Clause
 * SPDX-FileCopyrightText: Copyright (c) 2026 flux and the FGX contributors
 * FGX-Provenance: NetBSD 4 vendor/netbsd-4/sys/opencrypto/cryptodev.c
 *   The ioctls of cryptof_ioctl, cryptodev_op and cryptodev_key, over another
 *   device.  Upstream: Copyright (c) 2001 Theo de Raadt; its notice is in
 *   toolchain/include/crypto/cryptodev.h.
 * FGX-Provenance: NetBSD 4 vendor/netbsd-4/sys/dev/ic/joy.c
 *   joyopen, joyclose, joyread and joyioctl, over another device.  Upstream:
 *   Copyright (c) 1995 Jean-Marc Zucconi; ported to NetBSD by Matthieu Herrb.
 */
/*
 * cardmcu.c -- /dev/crypto, and /dev/joy0 and joy1 at the end: what a program asks
 * for, put as requests to the A2FPGA card's microcontroller.  cardmcu.s has the registers and the entry;
 * mcu/PROTOCOL.md of the card's firmware has the requests.
 *
 * EVERY REQUEST IS WHOLE IN ITSELF, its keys in it, and the far end keeps nothing.
 * So one whose answer is lost goes again as it was, and nothing is left there by a
 * program that has died.  Nothing of a program's is kept here either: what one
 * piece of a long message hands to the next is in its own crypt_op.
 *
 * ONE REQUEST HAS THE CARD AT A TIME, cm_lock to cm_unlock, and everything static
 * belongs to who has it.  A long message lets go between its pieces.
 *
 * AN ERROR BEFORE THE FIRST PIECE IS COPIED OUT LEAVES THE CALLER'S MEMORY ALONE,
 * and the program may do the work itself.  After it the call cannot be done again,
 * src being perhaps under dst, so everything is cleared and the error is EIO.
 */
#include <sys/types.h>
#include <errno.h>
#include <sys/joystick.h>
#include <crypto/cryptodev.h>

/* The mailbox's status, $C0B5, and what is written there. */
#define CM_ANSWER	0x80		/* a byte of the answer is there */
#define CM_HERE		0x40		/* the far end says it is there */
#define CM_WORKING	0x20		/* a request is out */
#define CM_ERROR	0x10		/* and will not be answered */
#define CM_SEND		1
#define CM_DROP		2

/* Requests, and an answer's second byte. */
#define CMD_ABOUT	0x81
#define CMD_DIGEST	0x83
#define CMD_SEAL	0x84
#define CMD_OPEN	0x85
#define CMD_STRETCH	0x86
#define CMD_DH		0x87
#define CMD_EDPUB	0x88
#define CMD_EDSIGN	0x89
#define CMD_EDCHECK	0x8A
#define CMS_NOSUCH	1
#define CMS_BADMAC	5
#define CM_FIRST	1
#define CM_LAST		2

#define CM_MAX		2048		/* a payload */
#define CM_PIECE	1664		/* data that always fits a cipher's */
#define CM_HASHED	1920		/*   and a hash's */
#define CM_ROUNDS	2048		/* of PBKDF2 at a time */

#define CM_SMALL	256		/* worth looking out for, not a switch */
#define CM_LOOKS	200
#define CM_WIRE		800		/* some 10 ms: a whole request on the wire */
#define CM_TRIES	8
#define CM_WAIT		24		/* ticks: 0.3 s, the wire and a tick */
#define CM_QUIET	25		/* a late answer comes to nothing in this */
#define CM_GONE		600		/* how long a far end may be away */

#define LBOLT		((char *)0xFF09) /* WCHAN_LBOLT: woken once a second */

extern int	cm_stat();		/* cardmcu.s */
extern void	cm_cmd();
extern void	cm_out();
extern int	cm_in();
extern int	cm_getc();
extern void	cm_copy();
extern long	cm_now();
extern void	cm_yield();
extern int	jo_find();
extern void	jo_look();
extern int	jo_uiomove();
extern int	kc_curuid();		/* ../common/kc_sys.s */
extern int	kc_sleepi();
extern void	kc_sleepr();
extern void	kc_wakeup();
extern void	bzero();

u_char	cm_buf[CM_MAX + 2];		/* a request, then its answer */
u_int	cm_crc;				/* run over what went out or came in */

static int	cm_busy, cm_want;
static int	cm_deaf;		/* it is there and has not answered */
static int	cm_away;		/* it is not there */
static long	cm_since;		/*   since when */
static int	cm_n;			/* bytes of data at cm_buf + 2 */

/*
 * A request that was sent for later (CO_LATER) stays in cm_buf until its answer has come,
 * for it may have to go again.  Whoever locks the card next takes the answer in first.
 */
static int	cm_ln;			/* its length, or 0 */
static u_char	cm_late[36];		/* the last such answer: its number, status, data */
static int	cm_lan, cm_le;		/*   how much data, and the errno */

static u_char	cm_hdr[26];		/* a request's first bytes, its number first */
static int	cm_hn;
static caddr_t	cm_segp[6];		/* and the rest, wherever they are */
static u_int	cm_segn[6];
static int	cm_ns;

static void	cm_settle();

static int
cm_lock(quiet)
int quiet;
{
	while (cm_busy) {
		cm_want = 1;
		if (quiet)
			kc_sleepr((char *)&cm_busy);
		else if (kc_sleepi((char *)&cm_busy))
			return EINTR;
	}
	cm_busy = 1;
	cm_ns = 0;
	if (cm_ln)
		cm_settle();
	return 0;
}

/* Whoever waits has the next turn, however much more this one has to do. */
static void
cm_unlock()
{
	cm_busy = 0;
	if (cm_want) {
		cm_want = 0;
		kc_wakeup((char *)&cm_busy);
		cm_yield();
	}
}

static void
cm_seg(p, n)
caddr_t p;
u_int n;
{
	cm_segp[cm_ns] = p;
	cm_segn[cm_ns++] = n;
}

/* Send the n bytes in cm_buf with their check. */
static void
cm_send(n)
int n;
{
	cm_cmd(CM_DROP);
	cm_out(n);
	cm_cmd(CM_SEND);
}

/* 1 when there is an answer.  It is looked out for so many times before anybody else
 * has a turn. */
static int
cm_wait(looks)
int looks;
{
	long t;
	int s;

	while (looks-- > 0 && cm_stat() & CM_WORKING)
		;
	t = cm_now();
	while ((s = cm_stat()) & CM_WORKING) {
		if (cm_now() - t >= CM_WAIT)
			return 0;
		cm_yield();
	}
	return !(s & CM_ERROR);
}

/*
 * Wait until the far end is there: 0, ENXIO, or EINTR unless quiet.  One clock
 * for everybody runs while it is away, and at 10 seconds all who wait are told,
 * one behind the other.
 */
static int
cm_here(quiet)
int quiet;
{
	while (!(cm_stat() & CM_HERE)) {
		if (!cm_away) {
			cm_away = 1;
			cm_since = cm_now();
		}
		if (cm_now() - cm_since >= CM_GONE)
			return ENXIO;
		if (quiet)
			kc_sleepr(LBOLT);
		else if (kc_sleepi(LBOLT))
			return EINTR;
	}
	cm_away = 0;
	return 0;
}

/*
 * Ask, with the card ours: cm_hdr from its second byte on, then the segments.
 * 0 with cm_n bytes of answer at cm_buf + 2, or an errno.
 */
static int
cm_ask(quiet)
int quiet;
{
	int tries, n, i, e;
	long t;

	cm_hdr[0]++;
	for (tries = cm_deaf || cm_hdr[1] == CO_GO ? 1 : CM_TRIES;;) {
		if ((e = cm_here(quiet)) != 0)
			return e;
		cm_copy((caddr_t)cm_buf, (caddr_t)cm_hdr, cm_hn);
		n = cm_hn;
		for (i = 0; i < cm_ns; i++) {
			cm_copy((caddr_t)&cm_buf[n], cm_segp[i], cm_segn[i]);
			n += cm_segn[i];
		}
		cm_send(n);
		n = cm_wait(n < CM_SMALL ? CM_LOOKS : 0) ? cm_in() : 0;
		if (n >= 4 && cm_crc == 0 && cm_buf[0] == cm_hdr[0]) {
			cm_deaf = 0;
			cm_n = n - 4;
			if (cm_buf[1] == 0)
				return 0;
			return cm_buf[1] == CMS_BADMAC ? EBADMSG : EINVAL;
		}
		/* A far end of before protocol 2: no check. */
		if (n == 2 && cm_buf[0] == cm_hdr[0] && cm_buf[1] == CMS_NOSUCH)
			return ENXIO;
		if (--tries == 0) {
			cm_deaf = 1;
			return ENXIO;
		}
		t = cm_now();			/* cm_send drops it, if it comes */
		while (cm_now() - t < CM_QUIET)
			cm_yield();
	}
}

/* An answer to cm_late, if it is good, and not to cm_buf, where the request is.  They are
 * a dozen bytes, so the check goes a bit at a time. */
static int
cm_short()
{
	u_int crc;
	int n, i;

	crc = cm_crc;
	for (n = 0; n < sizeof cm_late && cm_stat() & CM_ANSWER; n++) {
		crc ^= cm_late[n] = cm_getc();
		for (i = 0; i < 8; i++)
			crc = crc & 1 ? crc >> 1 ^ 0xA001 : crc >> 1;
	}
	return n >= 4 && crc == 0 && cm_late[0] == cm_buf[0] ? n : 0;
}

/*
 * Take in the answer to what was sent for later, with the card ours; or send it again.
 * There is little left to wait for, and a turn that is given away then is a long one.
 */
static void
cm_settle()
{
	int n, tries;
	long t;

	n = cm_wait(CM_WIRE) ? cm_short() : 0;
	cm_lan = 0;
	for (tries = CM_TRIES; n == 0; ) {
		cm_le = ENXIO;
		if (--tries == 0)
			break;
		t = cm_now();
		while (cm_now() - t < CM_QUIET)
			cm_yield();
		if (cm_here(1) != 0)
			break;
		cm_send(cm_ln);
		n = cm_wait(0) ? cm_short() : 0;
	}
	if (n) {
		cm_le = cm_late[1] == 0 ? 0 : EINVAL;
		cm_lan = cm_le == 0 ? n - 4 : 0;
	}
	cm_ln = 0;
}

/* CIOCCRYPT: cryptodev_op. */
static int
cm_crypt(u)
struct crypt_op *u;
{
	u_int at, k, n, max;
	int e, cipher, mac, hash, first, end, last, sn;

	cipher = mac = hash = sn = 0;
	max = CM_PIECE;
	switch (u->cipher) {
	case 0:				break;
	case CRYPTO_AES_CTR:		cipher = 1; break;
	case CRYPTO_AES_CBC_CTS:	cipher = 2; break;
	case CRYPTO_CHACHA20_POLY1305:	cipher = 3; mac = 4; break;
	case CRYPTO_CHACHA20_LENGTH:	cipher = 4; break;
	case CRYPTO_CHACHA20_PACKETS:	cipher = 5; max = COP_MAXPACKETS; break;
	default:			return EINVAL;
	}
	switch (u->macalg) {
	case 0:				break;
	case CRYPTO_SHA1_HMAC:		mac += 1; break;
	case CRYPTO_SHA2_256_HMAC:	mac += 2; break;
	case CRYPTO_SHA2_512_HMAC:	mac += 3; break;
	case CRYPTO_SHA1:		hash = 1; n = 20; break;
	case CRYPTO_SHA2_256:		hash = 2; n = 32; break;
	case CRYPTO_SHA2_512:		hash = 3; n = 64; break;
	default:			return EINVAL;
	}
	if (hash) {
		if (cipher || (!(u->flags & COP_F_LAST) && u->len % 128 != 0))
			return EINVAL;
		sn = n + 8;
		max = CM_HASHED;
	} else if ((u->op != COP_ENCRYPT && u->op != COP_DECRYPT) ||
	    u->keylen > 64 || u->mackeylen > 128 || u->maclen > 64 ||
	    u->prelen > 20 || (cipher <= 2 && u->keylen > 32) ||
	    (cipher == 5 && u->len > max))
		return EINVAL;

	for (at = 0;; at += k) {
		first = at == 0;
		k = u->len - at;
		end = k <= (cipher == 2 ? max + 16 : max);
		if (!end)
			k = max;
		last = end;
		if ((e = cm_lock(!first)) != 0)
			break;
		if (hash) {
			first = first && u->flags & COP_F_FIRST;
			last = last && u->flags & COP_F_LAST;
			cm_hdr[1] = CMD_DIGEST;
			cm_hdr[2] = hash;
			cm_hdr[3] = (first ? CM_FIRST : 0) | (last ? CM_LAST : 0);
			cm_hn = 4;
			if (!first)
				cm_seg((caddr_t)u->state, sn);
		} else {
			cm_hdr[1] = u->op == COP_ENCRYPT ? CMD_SEAL : CMD_OPEN;
			cm_hdr[2] = cipher;
			cm_hdr[3] = mac;
			cm_hdr[4] = (first ? CM_FIRST : 0) | (last ? CM_LAST : 0);
			cm_hdr[5] = u->maclen;
			cm_hdr[6] = u->keylen;
			cm_hdr[7] = u->mackeylen;
			cm_hdr[8] = first ? u->prelen : 0;
			if (cipher)
				cm_copy((caddr_t)&cm_hdr[9], u->iv, 16);
			else
				bzero((caddr_t)&cm_hdr[9], 16);
			cm_hn = 25;
			cm_seg(u->key, u->keylen);
			cm_seg(u->mackey, u->mackeylen);
			if (first)
				cm_seg(u->pre, u->prelen);
			else
				cm_seg((caddr_t)u->state, sn);
			if (last && u->op == COP_DECRYPT)
				cm_seg(u->mac, u->maclen);
		}
		cm_seg(u->src + at, k);

		if ((e = cm_ask(at != 0)) == 0) {
			/* a MAC, a hash or a state; before it an iv, after it data */
			n = cm_n - (hash ? 0 : 16) - (cipher ? k : 0);
			if (!last ? n > sizeof u->state :
			    n != (hash ? sn - 8 : mac && u->op == COP_ENCRYPT ?
			    u->maclen : 0))
				e = ENXIO;
			else if (hash)
				cm_copy(last ? u->mac : (caddr_t)u->state,
				    (caddr_t)&cm_buf[2], n);
			else {
				if (!last)
					sn = n;
				cm_copy(last ? u->mac : (caddr_t)u->state,
				    (caddr_t)&cm_buf[18], n);
				if (cipher) {
					cm_copy(u->iv, (caddr_t)&cm_buf[2], 16);
					cm_copy(u->dst + at, (caddr_t)&cm_buf[18 + n], k);
				}
			}
		}
		cm_unlock();
		if (e)
			break;
		if (end)
			return 0;
	}
	if (at == 0 && e != EBADMSG)
		return e;
	if (cipher)
		bzero(u->dst, u->len);
	if (mac && u->op == COP_ENCRYPT)
		bzero(u->mac, u->maclen);
	bzero((caddr_t)u->state, sizeof u->state);
	return e == EBADMSG ? e : EIO;
}

#define BYTES(i)	(k->crk_param[i].crp_nbits >> 3)

/* PBKDF2 (RFC 8018, 5.2), a block and so many rounds at a time. */
static int
cm_pbkdf2(k, alg)
struct crypt_kop *k;
int alg;
{
	u_char ut[64], index[4];
	caddr_t out;
	long rounds, left;
	u_int size, want, n;
	int e;

	if (k->crk_iparams != 3 || k->crk_oparams != 1 || BYTES(0) > 255 ||
	    BYTES(1) > CM_MAX - 300 || BYTES(2) != 4)
		return EINVAL;
	rounds = *(long *)k->crk_param[2].crp_p;
	if (rounds <= 0)
		return EINVAL;
	size = alg == 1 ? 20 : 32;
	index[0] = index[1] = index[2] = index[3] = 0;
	out = k->crk_param[3].crp_p;
	for (want = BYTES(3); want > 0; want -= n, out += n) {
		if (++index[3] == 0)
			index[2]++;
		for (left = rounds; left > 0; left -= n) {
			n = left > CM_ROUNDS ? CM_ROUNDS : (u_int)left;
			if ((e = cm_lock(0)) != 0)
				return e;
			cm_hdr[1] = CMD_STRETCH;
			cm_hdr[2] = alg;
			cm_hdr[3] = left == rounds ? CM_FIRST : 0;
			cm_hdr[4] = n;
			cm_hdr[5] = n >> 8;
			cm_hdr[6] = BYTES(0);
			cm_hn = 7;
			cm_seg(k->crk_param[0].crp_p, BYTES(0));
			if (left == rounds) {
				cm_seg((caddr_t)index, 4);
				cm_seg(k->crk_param[1].crp_p, BYTES(1));
			} else
				cm_seg((caddr_t)ut, 2 * size);
			if ((e = cm_ask(0)) == 0 && cm_n != 2 * size)
				e = ENXIO;
			if (e == 0)
				cm_copy((caddr_t)ut, (caddr_t)&cm_buf[2], cm_n);
			cm_unlock();
			if (e)
				return e;
		}
		n = want < size ? want : size;
		cm_copy(out, (caddr_t)&ut[size], n);
	}
	return 0;
}

/* CIOCKEY: cryptodev_key.  Parameters in, one after another; one out. */
static int
cm_key(k)
struct crypt_kop *k;
{
	u_int n;
	int cmd, in, out, i, e;

	switch (k->crk_op) {
	case CRK_X25519:	 cmd = CMD_DH; in = 2; out = 32; break;
	case CRK_ED25519_PUBLIC: cmd = CMD_EDPUB; in = 1; out = 32; break;
	case CRK_ED25519_SIGN:	 cmd = CMD_EDSIGN; in = 2; out = 64; break;
	case CRK_ED25519_VERIFY: cmd = CMD_EDCHECK; in = 3; out = 0; break;
	case CRK_PBKDF2_SHA1:	 return cm_pbkdf2(k, 1);
	case CRK_PBKDF2_SHA256:	 return cm_pbkdf2(k, 2);
	default:		 return EINVAL;
	}
	if (k->crk_iparams != in || k->crk_oparams != (out > 0) ||
	    (out > 0 && BYTES(in) < out))
		return EINVAL;
	for (n = i = 0; i < in; i++) {
		if (BYTES(i) > CRK_MAXSIGN)
			return EINVAL;
		n += BYTES(i);
	}
	if (n > CM_MAX - 4)
		return EINVAL;
	if ((e = cm_lock(0)) != 0)
		return e;
	cm_hdr[1] = cmd;
	cm_hn = 2;
	for (i = 0; i < in; i++)
		cm_seg(k->crk_param[i].crp_p, BYTES(i));
	if ((e = cm_ask(0)) == 0 && cm_n != out)
		e = ENXIO;
	if (e == 0)
		cm_copy(k->crk_param[in].crp_p, (caddr_t)&cm_buf[2], cm_n);
	cm_unlock();
	return e;
}

/*
 * CIOCCARD.  The test is suser()'s, 2.11BSD usr/sys/sys/ufs_fio.c, less its note
 * that the privilege was used.
 */
static int
cm_card(c)
struct card_op *c;
{
	int e, op, n;

	op = c->co_op & ~CO_LATER;
	/* The world of things, MP3 and the radio ($A0 to $BF) harm nobody but who else uses
	 * them. */
	if (op != CO_ABOUT && (op & ~0x1F) != CO_WORLD && kc_curuid() != 0)
		return EPERM;
	if ((op != CO_ABOUT && (op & ~0x0F) != CO_INFO && (op & ~0x1F) != CO_WORLD) ||
	    (op != c->co_op && op != CO_MP3MORE) || c->co_len > CM_MAX - 4)
		return EINVAL;
	if ((e = cm_lock(0)) != 0)
		return e;
	e = cm_le;
	n = cm_lan;
	cm_le = cm_lan = 0;
	if (op != c->co_op) {			/* the last one's answer, and this one goes */
		if (e == 0 && n > c->co_max)
			e = EINVAL;
		if (e == 0)
			e = cm_here(0);
		if (e == 0) {
			cm_copy(c->co_ans, (caddr_t)&cm_late[2], n);
			c->co_max = n;
			cm_buf[0] = ++cm_hdr[0];
			cm_buf[1] = op;
			cm_copy((caddr_t)&cm_buf[2], c->co_arg, c->co_len);
			cm_ln = c->co_len + 2;
			cm_send(cm_ln);
		}
		cm_unlock();
		return e;
	}
	cm_hdr[1] = op;
	cm_hn = 2;
	cm_seg(c->co_arg, c->co_len);
	if ((e = cm_ask(0)) == 0 && cm_n > c->co_max)
		e = EINVAL;
	if (e == 0) {
		cm_copy(c->co_ans, (caddr_t)&cm_buf[2], cm_n);
		c->co_max = cm_n;
	}
	cm_unlock();
	return e;
}

/* cryptof_ioctl.  -> errno. */
int
cm_ioctl(cmd, data)
int cmd;
caddr_t data;
{
	int e;

	switch (cmd) {
	case CIOCCRYPT:
		return cm_crypt((struct crypt_op *)data);
	case CIOCKEY:
		e = cm_key((struct crypt_kop *)data);
		((struct crypt_kop *)data)->crk_status = e;
		return e;
	case CIOCCARD:
		return cm_card((struct card_op *)data);
	case CIOCASYMFEAT:
		if ((e = cm_lock(0)) != 0)
			return e;
		cm_hdr[1] = CMD_ABOUT;
		cm_hn = 2;
		if ((e = cm_ask(0)) == 0) {
			/* bits 0 to 3 as CRK_X25519 and on, 4 both of PBKDF2 */
			*(u_long *)data = (u_long)(cm_buf[3] & 15) << CRK_X25519;
			if (cm_buf[3] & 16)
				*(u_long *)data |= CRF_PBKDF2_SHA1 | CRF_PBKDF2_SHA256;
		}
		cm_unlock();
		return e;
	}
	return ENOTTY;
}

/*
 * At load: with no far end there is nobody to wait for.  With one, is the card on trial
 * with a new program of its own (cardflash(8))?  Then it wants to hear that it works,
 * with the first of what it has just said, or the old one goes back in five minutes.
 * cardflash says so itself; this is for a machine that was switched off meanwhile.
 */
void
cm_attach()
{
	u_char head[8];

	cm_away = 1;
	cm_since = cm_now() - CM_GONE;
	if (!(cm_stat() & CM_HERE))
		return;
	cm_deaf = 1;				/* one try */
	cm_ns = 0;
	cm_hdr[1] = CO_INFO;
	cm_hn = 2;
	if (cm_ask(0) != 0 || cm_n != 40 || cm_buf[3] != CO_TRIAL)
		return;
	cm_copy((caddr_t)head, (caddr_t)&cm_buf[2], sizeof head);
	cm_hdr[1] = CO_GOOD;
	cm_seg((caddr_t)head, sizeof head);
	cm_ask(0);
}

/*
 * /dev/joy0 and joy1: the game controllers on the card's USB port.  What they do comes
 * by itself, as events that mouse.mod takes out of the card and keeps (MSOPS_PADS);
 * jo_look copies it here.  So a read never waits, and there is no port to time.
 *
 * Upstream's timeout is kept for the programs that set it, and as upstream has it:
 * not 0 says that the device is open.
 */
#define JOY_TIMEOUT	2000
#define JO_FEEL		17		/* bytes of a struct joyfeel, which is rounded up */

static struct joy_softc {
	int	timeout;
	int	x_off, y_off;
	int	felt;			/* it was told something */
} jo_sc[2];

u_char jo_st[18];			/* two events and the presses, from jo_look */
#define jo_flags	jo_st[1]	/*   PROTOCOL.md, "Game controllers" */
#define jo_stick(i)	jo_signed(jo_st[4 + (i)])
#define jo_rest		(&jo_st[9])

static int
jo_signed(c)
int c;
{
	return c > 127 ? c - 256 : c;
}

/* jo_look, and is it there? */
static int
jo_there(unit)
int unit;
{
	jo_look(unit);
	return jo_st[0] != 0 && jo_flags & JPF_THERE;
}

/* The card is told what one is to do, from f, a struct joyfeel. */
static int
jo_feel(unit, f, quiet)
int unit;
caddr_t f;
int quiet;
{
	int e;

	if ((e = cm_lock(quiet)) != 0)
		return e;
	cm_hdr[1] = CO_PADFEEL;
	cm_hdr[2] = unit;
	cm_hn = 3;
	cm_seg(f, JO_FEEL);
	e = cm_ask(quiet);
	cm_unlock();
	return e;
}

int
joy_open(unit)
int unit;
{
	struct joy_softc *sc;

	sc = &jo_sc[unit];
	if (!jo_find())
		return ENXIO;
	if (sc->timeout)
		return EBUSY;
	sc->x_off = sc->y_off = 0;
	sc->timeout = JOY_TIMEOUT;
	sc->felt = 0;
	jo_look(unit);			/* what was pressed before is not for this one */
	return 0;
}

/* It is left as it was found: no trigger stays stiff after a program that died. */
int
joy_close(unit)
int unit;
{
	static struct joyfeel off;

	if (jo_sc[unit].felt && jo_there(unit)) {
		off.jf_what = JF_ALLOFF;
		jo_feel(unit, (caddr_t)&off, 1);
	}
	jo_sc[unit].timeout = 0;
	return 0;
}

int
joy_read(unit, uio)
int unit;
caddr_t uio;
{
	static struct joystick c;

	c.x = c.y = 0x8000;		/* upstream's "it did not answer" */
	c.b1 = c.b2 = 0;
	if (jo_there(unit)) {
		c.x = jo_sc[unit].x_off + 128 + jo_stick(0);
		c.y = jo_sc[unit].y_off + 128 + jo_stick(1);
		c.b1 = (jo_st[2] & JP_CROSS) != 0;
		c.b2 = (jo_st[2] & JP_CIRCLE) != 0;
	}
	return jo_uiomove((caddr_t)&c, sizeof c, uio);
}

/* Upstream's answer to a command that it does not know is ENXIO; this one's is ENOTTY,
 * 2.11BSD's ("Inappropriate ioctl for device", intro(2)). */
int
joy_ioctl(unit, cmd, data)
int unit, cmd;
caddr_t data;
{
	struct joy_softc *sc;
	struct joypad *p;
	int x;

	sc = &jo_sc[unit];
	switch (cmd) {
	case JOY_SETTIMEOUT:
		x = *(int *)data;
		if (x < 1 || x > 10000)	/* 10ms maximum! */
			return EINVAL;
		sc->timeout = x;
		return 0;
	case JOY_GETTIMEOUT:
		*(int *)data = sc->timeout;
		return 0;
	case JOY_SET_X_OFFSET:
		sc->x_off = *(int *)data;
		return 0;
	case JOY_SET_Y_OFFSET:
		sc->y_off = *(int *)data;
		return 0;
	case JOY_GET_X_OFFSET:
		*(int *)data = sc->x_off;
		return 0;
	case JOY_GET_Y_OFFSET:
		*(int *)data = sc->y_off;
		return 0;
	case JOY_GETPAD:
		p = (struct joypad *)data;
		bzero(data, sizeof(struct joypad));
		p->jp_tx = p->jp_ty = -1;
		if (!jo_there(unit))
			return 0;
		p->jp_flags = jo_flags & ~3;
		p->jp_buttons = *(u_short *)&jo_st[2];
		p->jp_pressed = *(u_short *)&jo_st[16];
		p->jp_lx = jo_stick(0);
		p->jp_ly = jo_stick(1);
		p->jp_rx = jo_stick(2);
		p->jp_ry = jo_stick(3);
		if (jo_st[8] == 0)
			return 0;		/* the rest has not come yet */
		p->jp_l2 = jo_rest[1];
		p->jp_r2 = jo_rest[2];
		if ((jo_rest[3] & jo_rest[4] & jo_rest[5]) != 0xFF) {
			p->jp_tx = jo_rest[3] | (jo_rest[4] & 15) << 8;
			p->jp_ty = jo_rest[4] >> 4 | jo_rest[5] << 4;
		}
		p->jp_battery = jo_rest[6] & 15;
		p->jp_flags |= (jo_rest[6] & 0xC0) << 8;
		return 0;
	case JOY_FEEL:
		if (!jo_there(unit))
			return ENXIO;
		sc->felt = 1;
		return jo_feel(unit, data, 0);
	}
	return ENOTTY;
}
