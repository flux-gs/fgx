/* SPDX-License-Identifier: BSD-2-Clause
 * SPDX-FileCopyrightText: Copyright (c) 2026 flux and the FGX contributors
 * FGX-Provenance: none.  Original FGX code.
 *
 * fcrypt.c -- see fcrypt.h.  The descriptors are closed on exec.  A child of
 * fork(2) goes on with its parent's, which is no harm: the device keeps nothing.
 */
#include <errno.h>
#include <fcntl.h>
#include <string.h>
#include <sys/ioctl.h>
#include <unistd.h>
#include "fcrypt.h"

static int cfd = -1, rfd = -1;
static struct crypt_op u;
static struct crypt_kop k;

/* A signal that comes first leaves a request undone, crypto(4): ask again. */
static int
ask(cmd, p)
int cmd;
char *p;
{
	int r;

	while ((r = ioctl(cfd, cmd, p)) < 0 && errno == EINTR)
		;
	return r;
}

int
fc_open()
{
	u_long can;

	if (cfd < 0) {
		if ((cfd = open("/dev/crypto", O_RDWR, 0)) < 0)
			return -1;
		fcntl(cfd, F_SETFD, 1);
		if (ask(CIOCASYMFEAT, (char *)&can) < 0) {
			close(cfd);
			cfd = -1;
		}
	}
	return cfd;
}

static int
run()
{
	return fc_open() < 0 ? -1 : ask(CIOCCRYPT, (char *)&u);
}

int
fc_hash_init(h, alg)
struct fc_hash *h;
int alg;
{
	h->alg = alg;
	h->begun = 0;
	h->held = 0;
	return 0;
}

static int
hash(h, p, n, last, digest)
struct fc_hash *h;
u_char *p, *digest;
u_int n;
int last;
{
	memset((char *)&u, 0, sizeof u);
	u.macalg = h->alg;
	u.flags = (h->begun ? 0 : COP_F_FIRST) | (last ? COP_F_LAST : 0);
	u.src = (caddr_t)p;
	u.len = n;
	u.mac = (caddr_t)digest;
	memcpy((char *)u.state, (char *)h->state, sizeof u.state);
	if (run() < 0)
		return -1;
	memcpy((char *)h->state, (char *)u.state, sizeof u.state);
	h->begun = 1;
	return 0;
}

int
fc_hash_update(h, p, n)
struct fc_hash *h;
u_char *p;
u_int n;
{
	u_int k;

	while (n > 0) {
		if (h->held == 0 && n > 128) {
			k = (n - 1) & ~127;	/* keep some for the last */
			if (hash(h, p, k, 0, (u_char *)0) < 0)
				return -1;
		} else {
			if (h->held == 128) {
				if (hash(h, h->buf, 128, 0, (u_char *)0) < 0)
					return -1;
				h->held = 0;
				continue;
			}
			k = 128 - h->held;
			if (k > n)
				k = n;
			memcpy((char *)h->buf + h->held, (char *)p, k);
			h->held += k;
		}
		p += k;
		n -= k;
	}
	return 0;
}

int
fc_hash_final(h, digest)
struct fc_hash *h;
u_char *digest;
{
	return hash(h, h->buf, h->held, 1, digest);
}

static u_char iv[16];

static void
packet(op, cipher, key, seq, in, out, n)
int op, cipher;
u_char *key, *in, *out;
u_long seq;
u_int n;
{
	memset((char *)&u, 0, sizeof u);
	memset((char *)iv, 0, sizeof iv);
	iv[4] = seq >> 24;
	iv[5] = seq >> 16;
	iv[6] = seq >> 8;
	iv[7] = seq;
	u.op = op;
	u.cipher = cipher;
	u.keylen = 64;
	u.key = (caddr_t)key;
	u.iv = (caddr_t)iv;
	u.src = (caddr_t)in;
	u.dst = (caddr_t)out;
	u.len = n;
}

int
fc_ssh_seal(key, seq, in, out, n, mac)
u_char *key, *in, *out, *mac;
u_long seq;
u_int n;
{
	packet(COP_ENCRYPT, CRYPTO_CHACHA20_POLY1305, key, seq, in, out, n);
	u.maclen = 16;
	u.mac = (caddr_t)mac;
	return run();
}

int
fc_ssh_open(key, seq, in, out, n, mac)
u_char *key, *in, *out, *mac;
u_long seq;
u_int n;
{
	packet(COP_DECRYPT, CRYPTO_CHACHA20_POLY1305, key, seq, in, out, n);
	u.maclen = 16;
	u.mac = (caddr_t)mac;
	return run();
}

int
fc_ssh_length(key, seq, in, out)
u_char *key, *in, *out;
u_long seq;
{
	packet(COP_DECRYPT, CRYPTO_CHACHA20_LENGTH, key, seq, in, out, 4);
	return run();
}

int
fc_ssh_packets(key, seq, p, n, used, need)
u_char *key, *p;
u_long seq, *need;
u_int n, *used;
{
	packet(COP_DECRYPT, CRYPTO_CHACHA20_PACKETS, key, seq, p, p, n);
	if (run() < 0)
		return -1;
	*used = *(u_int *)&iv[8];
	*need = *(u_long *)&iv[12];
	return 0;
}

static void
param(i, p, n)
int i;
u_char *p;
u_int n;
{
	k.crk_param[i].crp_p = (caddr_t)p;
	k.crk_param[i].crp_nbits = n * 8;
}

static int
key(op, in, out)
int op, in, out;
{
	k.crk_op = op;
	k.crk_iparams = in;
	k.crk_oparams = out;
	return fc_open() < 0 ? -1 : ask(CIOCKEY, (char *)&k);
}

int
fc_x25519(out, scalar, point)
u_char *out, *scalar, *point;
{
	param(0, scalar, 32);
	param(1, point, 32);
	param(2, out, 32);
	return key(CRK_X25519, 2, 1);
}

int
fc_ed25519_public(pub, seed)
u_char *pub, *seed;
{
	param(0, seed, 32);
	param(1, pub, 32);
	return key(CRK_ED25519_PUBLIC, 1, 1);
}

int
fc_ed25519_sign(sig, seed, msg, n)
u_char *sig, *seed, *msg;
u_int n;
{
	if (n > 1948) {			/* crypto(4)'s limit */
		errno = EINVAL;
		return -1;
	}
	param(0, seed, 32);
	param(1, msg, n);
	param(2, sig, 64);
	return key(CRK_ED25519_SIGN, 2, 1);
}

int
fc_ed25519_verify(pub, sig, msg, n)
u_char *pub, *sig, *msg;
u_int n;
{
	if (n > 1948) {			/* crypto(4)'s limit */
		errno = EINVAL;
		return -1;
	}
	param(0, pub, 32);
	param(1, sig, 64);
	param(2, msg, n);
	return key(CRK_ED25519_VERIFY, 3, 0);
}

int
fc_random(p, n)
u_char *p;
u_int n;
{
	if (rfd < 0) {
		if ((rfd = open("/dev/random", O_RDONLY, 0)) < 0)
			return -1;
		fcntl(rfd, F_SETFD, 1);
	}
	return read(rfd, (char *)p, n) == n ? 0 : -1;
}
