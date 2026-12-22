/* SPDX-License-Identifier: BSD-2-Clause
 * SPDX-FileCopyrightText: Copyright (c) 2026 flux and the FGX contributors
 * FGX-Provenance: none.  Original FGX code.
 *
 * fcrypt.h -- crypto(4)'s ioctls as functions, for programs to be compiled with.
 * All return 0, or -1 with errno; the first call opens /dev/crypto.
 */
#ifndef FCRYPT_H
#define FCRYPT_H

#include <sys/types.h>
#include <crypto/cryptodev.h>

#define FC_SHA1		CRYPTO_SHA1
#define FC_SHA256	CRYPTO_SHA2_256
#define FC_SHA512	CRYPTO_SHA2_512

/* A hash part way: plain data, that can be copied to go on from in two ways. */
struct fc_hash {
	int	alg, begun;
	u_int	held;			/* bytes in buf: 128 only until more come */
	u_char	buf[128];
	u_char	state[92];
};

int fc_open();			/* () the device, or -1: no card, or it is silent */
int fc_hash_init();		/* (h, alg) */
int fc_hash_update();		/* (h, p, n)  u_int n */
int fc_hash_final();		/* (h, digest) */
/* chacha20-poly1305@openssh.com: key is 64 bytes, n counts the length's 4, the
 * tag's 16 are at mac.  in and out may be the same. */
int fc_ssh_seal();		/* (key, seq, in, out, n, mac)  u_long seq; u_int n */
int fc_ssh_open();		/* the same; EBADMSG if it is not the right tag */
int fc_ssh_length();		/* (key, seq, in, out)  4 bytes */
/* Open, where they are, the whole packets that the n bytes at p begin with: each
 * keeps its 4 of length, now plain, and its 16 of tag.  *used is the bytes of them;
 * *need the size of the packet behind, or 0 if that cannot be told.  EBADMSG if the
 * first has the wrong tag; EINVAL from a card that does not know how. */
int fc_ssh_packets();		/* (key, seq, p, n, used, need)  u_int *, u_long * */
int fc_x25519();		/* (out, scalar, point) */
int fc_ed25519_public();	/* (pub, seed) */
int fc_ed25519_sign();		/* (sig, seed, msg, n) */
int fc_ed25519_verify();	/* (pub, sig, msg, n) */
int fc_random();		/* (p, n)  from /dev/random, with or without a card */

#endif
