/* SPDX-License-Identifier: BSD-2-Clause
 * SPDX-FileCopyrightText: Copyright (c) 2026 flux and the FGX contributors
 * FGX-Provenance: NetBSD 4 vendor/netbsd-4/sys/opencrypto/cryptodev.h
 *
 * The interface of /dev/crypto, crypto(4): encryption, hashes and keys by the
 * A2FPGA card's microcontroller.  Upstream's notice follows, and its names and
 * numbers; what FGX changed is said where it is.
 */
/*	$NetBSD: cryptodev.h,v 1.7 2005/11/25 16:16:46 thorpej Exp $ */
/*	$FreeBSD: src/sys/opencrypto/cryptodev.h,v 1.2.2.6 2003/07/02 17:04:50 sam Exp $	*/
/*	$OpenBSD: cryptodev.h,v 1.33 2002/07/17 23:52:39 art Exp $	*/

/*
 * The author of this code is Angelos D. Keromytis (angelos@cis.upenn.edu)
 *
 * This code was written by Angelos D. Keromytis in Athens, Greece, in
 * February 2000. Network Security Technologies Inc. (NSTI) kindly
 * supported the development of this code.
 *
 * Copyright (c) 2000 Angelos D. Keromytis
 *
 * Permission to use, copy, and modify this software with or without fee
 * is hereby granted, provided that this entire notice is included in
 * all source code copies of any software which is or includes a copy or
 * modification of this software.
 *
 * THIS SOFTWARE IS BEING PROVIDED "AS IS", WITHOUT ANY EXPRESS OR
 * IMPLIED WARRANTY. IN PARTICULAR, NONE OF THE AUTHORS MAKES ANY
 * REPRESENTATION OR WARRANTY OF ANY KIND CONCERNING THE
 * MERCHANTABILITY OF THIS SOFTWARE OR ITS FITNESS FOR ANY PARTICULAR
 * PURPOSE.
 *
 * Copyright (c) 2001 Theo de Raadt
 *
 * Redistribution and use in source and binary forms, with or without
 * modification, are permitted provided that the following conditions
 * are met:
 *
 * 1. Redistributions of source code must retain the above copyright
 *   notice, this list of conditions and the following disclaimer.
 * 2. Redistributions in binary form must reproduce the above copyright
 *   notice, this list of conditions and the following disclaimer in the
 *   documentation and/or other materials provided with the distribution.
 * 3. The name of the author may not be used to endorse or promote products
 *   derived from this software without specific prior written permission.
 *
 * THIS SOFTWARE IS PROVIDED BY THE AUTHOR ``AS IS'' AND ANY EXPRESS OR
 * IMPLIED WARRANTIES, INCLUDING, BUT NOT LIMITED TO, THE IMPLIED WARRANTIES
 * OF MERCHANTABILITY AND FITNESS FOR A PARTICULAR PURPOSE ARE DISCLAIMED.
 * IN NO EVENT SHALL THE AUTHOR BE LIABLE FOR ANY DIRECT, INDIRECT,
 * INCIDENTAL, SPECIAL, EXEMPLARY, OR CONSEQUENTIAL DAMAGES (INCLUDING, BUT
 * NOT LIMITED TO, PROCUREMENT OF SUBSTITUTE GOODS OR SERVICES; LOSS OF USE,
 * DATA, OR PROFITS; OR BUSINESS INTERRUPTION) HOWEVER CAUSED AND ON ANY
 * THEORY OF LIABILITY, WHETHER IN CONTRACT, STRICT LIABILITY, OR TORT
 * (INCLUDING NEGLIGENCE OR OTHERWISE) ARISING IN ANY WAY OUT OF THE USE OF
 * THIS SOFTWARE, EVEN IF ADVISED OF THE POSSIBILITY OF SUCH DAMAGE.
 *
 * Effort sponsored in part by the Defense Advanced Research Projects
 * Agency (DARPA) and Air Force Research Laboratory, Air Force
 * Materiel Command, USAF, under agreement number F30602-01-2-0537.
 *
 */

#ifndef _CRYPTO_CRYPTO_H_
#define _CRYPTO_CRYPTO_H_

#include <sys/types.h>

/* Algorithms.  To 33 NetBSD's numbers; from 64 FGX's own. */
#define CRYPTO_SHA1_HMAC	7
#define CRYPTO_SHA1		14
#define CRYPTO_SHA2_256_HMAC	15
#define CRYPTO_SHA2_512_HMAC	25
#define CRYPTO_AES_CTR		27
#define CRYPTO_SHA2_256		64
#define CRYPTO_SHA2_512		65
#define CRYPTO_AES_CBC_CTS	66	/* RFC 3962, Kerberos's */
#define CRYPTO_CHACHA20_POLY1305 67	/* chacha20-poly1305@openssh.com */
#define CRYPTO_CHACHA20_LENGTH	68	/* that one's 4-byte length alone */
#define CRYPTO_CHACHA20_PACKETS	69	/* every whole packet of it in src */

/*
 * FGX: there are no sessions.  What upstream's session_op holds is here in each
 * call, so the kernel has nothing to keep for a program or to clean up after
 * one.
 *
 * A cipher, a MAC or both: the MAC is of pre and the plaintext, as ssh and
 * Kerberos have it.  COP_DECRYPT compares mac and fails with EBADMSG.  A hash
 * alone can come in several calls: COP_F_FIRST on the first, COP_F_LAST on the
 * last, and before that len a multiple of 128.
 *
 * CRYPTO_CHACHA20_POLY1305 takes 64 bytes of key, no macalg and maclen 16; src
 * is the packet with its length; iv is the sequence number, 8 bytes, high first,
 * and 8 zeros.  CRYPTO_CHACHA20_PACKETS, COP_DECRYPT only, is for what a connection
 * had to give, 4 to COP_MAXPACKETS bytes that begin where a packet does; crypto(4)
 * has what it leaves in dst and iv.
 */
#define COP_MAXPACKETS	1920
struct crypt_op {
	u_short	op;
#define COP_ENCRYPT	1
#define COP_DECRYPT	2
	u_short	flags;
#define COP_F_FIRST	0x0001		/* FGX */
#define COP_F_LAST	0x0002		/* FGX */
	u_short	cipher;			/* CRYPTO_..., or 0 */
	u_short	macalg;			/* CRYPTO_..., or 0 */
	u_short	keylen;
	u_short	mackeylen;		/* to 128 */
	u_short	maclen;			/* bytes of the MAC to make or compare */
	u_short	prelen;			/* to 20 */
	u_int	len;
	caddr_t	key;
	caddr_t	mackey;
	caddr_t	pre;			/* in the MAC, and not in src or dst */
	caddr_t	src, dst;		/* may be the same */
	caddr_t	mac;			/* the MAC, or the hash */
	caddr_t	iv;			/* 16 bytes; left for the next call */
	u_char	state[92];		/* a hash between calls; the kernel's */
};

/* bignum parameter, in packed bytes, ... */
struct crparam {
	caddr_t	crp_p;
	u_int	crp_nbits;
};

#define CRK_MAXPARAM	8

struct crypt_kop {
	u_int	crk_op;			/* CRK_... */
	u_int	crk_status;		/* return status */
	u_short	crk_iparams;		/* # of input parameters */
	u_short	crk_oparams;		/* # of output parameters */
	u_int	crk_pad1;
	struct crparam	crk_param[CRK_MAXPARAM];
};

/* FGX's own, after NetBSD's.		   in			      out   */
#define CRK_X25519		16	/* scalar, point	    | 32    */
#define CRK_ED25519_PUBLIC	17	/* seed			    | 32    */
#define CRK_ED25519_SIGN	18	/* seed, message	    | 64    */
#define CRK_ED25519_VERIFY	19	/* key, signature, message  | none  */
#define CRK_PBKDF2_SHA1		20	/* password, salt, rounds (a long) | */
#define CRK_PBKDF2_SHA256	21	/*   as many bytes as wanted	    */

#define CRF_X25519		(1L << CRK_X25519)
#define CRF_ED25519_PUBLIC	(1L << CRK_ED25519_PUBLIC)
#define CRF_ED25519_SIGN	(1L << CRK_ED25519_SIGN)
#define CRF_ED25519_VERIFY	(1L << CRK_ED25519_VERIFY)
#define CRF_PBKDF2_SHA1		(1L << CRK_PBKDF2_SHA1)
#define CRF_PBKDF2_SHA256	(1L << CRK_PBKDF2_SHA256)

#define CRK_MAXSIGN		1948	/* bytes of message */

/*
 * FGX: a request to the card's microcontroller as it is.  a2fpga/mcu/PROTOCOL.md
 * has them.  CO_ABOUT and $A0 to $BF, the world of things, MP3, TLS, the radio and USB, pass for
 * anybody, $90 to $9F for the super-user (cardflash(8)), and no others.
 */
struct card_op {
	u_short	co_op;
	u_short	co_len;			/* bytes at co_arg, to 2,044 */
	u_short	co_max;			/* room at co_ans; on return, bytes there */
	caddr_t	co_arg, co_ans;
};
#define CO_ABOUT	0x81
#define CO_INFO		0x90
#define CO_LOOK		0x91
#define CO_PUT		0x92
#define CO_SUM		0x93
#define CO_GO		0x94		/* sent once, for it may be at work */
#define CO_GOOD		0x95
#define CO_WORLD	0xA0		/* a new world of things; add to it; a step */
#define CO_ADD		0xA1
#define CO_STEP		0xA2
#define CO_MP3		0xB0		/* MP3 made into samples; more of both */
#define CO_MP3MORE	0xB1
#define CO_TLS		0xB4		/* a TLS session; a root; a turn; its end */
#define CO_TLSROOT	0xB5
#define CO_TLSTURN	0xB6
#define CO_TLSEND	0xB7
#define CO_RADIO	0xB8		/* the radio; whom it has heard */
#define CO_HEARD	0xB9
#define CO_USB		0xBC		/* the USB port; what it says; a report */
#define CO_USBSAID	0xBD
#define CO_USBREPORT	0xBE
#define CO_PADRAW	0xBA		/* a game controller before its map: */
#define CO_PADMAP	0xBB		/*   joy.map(5) */
#define CO_PADFEEL	0xBF		/* what a game controller is to do: joy(4) */
#define CO_LATER	0x100		/* with CO_MP3MORE: it is sent, and the answer that is
					 * given is that of the last one sent so, or none */
#define CO_TRIAL	3		/* CO_INFO's second byte: say CO_GOOD */

/* The low 16 bits of upstream's _IOWR and _IOR. */
#define CIOCCRYPT	0x6367		/* _IOWR('c', 103, struct crypt_op) */
#define CIOCKEY		0x6368		/* _IOWR('c', 104, struct crypt_kop) */
#define CIOCASYMFEAT	0x6369		/* _IOR('c', 105, u_long) */
#define CIOCCARD	0x636A		/* _IOWR('c', 106, struct card_op) */

#endif /* _CRYPTO_CRYPTO_H_ */
