/* SPDX-License-Identifier: BSD-2-Clause
 * SPDX-FileCopyrightText: Copyright (c) 2026 flux and the FGX contributors
 * FGX-Provenance: Dropbear 2026.95 vendor/dropbear-2026.95/src
 *   The functions are those of chachapoly.c, curve25519.c, dbrandom.c and
 *   bignum.c, and the calls of libtomcrypt and libtommath that the rest of
 *   Dropbear makes.  The work is crypto(4)'s.
 */
#include "includes.h"
#include "dbutil.h"
#include "algo.h"
#include "bignum.h"
#include "dbrandom.h"
#include "curve25519.h"
#include "ed25519.h"
#include "chachapoly.h"
#include "../fcrypt/fcrypt.h"

static void
gone(void)
{
	dropbear_exit("no answer from /dev/crypto: %s", strerror(errno));
}

/* ---- numbers, which are only carried ---- */

mp_err
mp_init(mp_int *a)
{
	a->used = a->alloc = a->sign = 0;
	a->dp = NULL;
	return MP_OKAY;
}

void
mp_clear(mp_int *a)
{
	if (a->dp != NULL) {
		m_burn(a->dp, a->alloc);
		m_free(a->dp);
	}
	a->used = a->alloc = 0;
}

void
mp_zero(mp_int *a)
{
	a->used = 0;
}

mp_err
mp_from_ubin(mp_int *a, const unsigned char *b, size_t n)
{
	mp_clear(a);
	while (n > 0 && *b == 0)
		b++, n--;
	if (n > 0) {
		a->dp = m_malloc(n);
		a->used = a->alloc = (int)n;
		memcpy(a->dp, b, n);
	}
	return MP_OKAY;
}

mp_err
mp_to_ubin(const mp_int *a, unsigned char *b, size_t max, size_t *n)
{
	if (max < (size_t)a->used)
		return MP_MEM;
	if (a->used > 0)
		memcpy(b, a->dp, a->used);
	*n = a->used;
	return MP_OKAY;
}

int
mp_count_bits(const mp_int *a)
{
	int bits, top;

	if (a->used == 0)
		return 0;
	bits = (a->used - 1) * 8;
	for (top = a->dp[0]; top != 0; top >>= 1)
		bits++;
	return bits;
}

void
m_mp_init(mp_int *mp)
{
	mp_init(mp);
}

/* Only ever called for one. */
void
m_mp_alloc_init_multi(mp_int **mp, ...)
{
	*mp = m_malloc(sizeof(mp_int));
	mp_init(*mp);
}

void
bytes_to_mp(mp_int *mp, const unsigned char *bytes, unsigned int len)
{
	mp_from_ubin(mp, bytes, len);
}

void
hash_process_mp(const struct ltc_hash_descriptor *hash_desc, hash_state *hs,
    const mp_int *mp)
{
	buffer *buf;

	buf = buf_new(64);
	buf_putmpint(buf, mp);
	hash_desc->process(hs, buf->data, buf->len);
	buf_burn_free(buf);
}

void
m_mp_burn(mp_int *mp)
{
	if (mp->dp != NULL)
		m_burn(mp->dp, mp->alloc);
	mp->used = 0;
}

/* ---- random numbers ---- */

void
seedrandom(void)
{
}

void
addrandom(const unsigned char *UNUSED(buf), unsigned int UNUSED(len))
{
}

void
genrandom(unsigned char *buf, unsigned int len)
{
	if (fc_random(buf, len) < 0)
		dropbear_exit("/dev/random: %s", strerror(errno));
}

/* ---- hashes ---- */

int
sha256_init(hash_state *md)
{
	fc_hash_init(md, FC_SHA256);
	return CRYPT_OK;
}

int
sha256_process(hash_state *md, const unsigned char *in, unsigned long n)
{
	if (fc_hash_update(md, in, (unsigned int)n) < 0)
		gone();
	return CRYPT_OK;
}

int
sha256_done(hash_state *md, unsigned char *out)
{
	if (fc_hash_final(md, out) < 0)
		gone();
	return CRYPT_OK;
}

const struct ltc_hash_descriptor sha256_desc = {
	"sha256", 0, 32, 64, sha256_init, sha256_process, sha256_done
};

/* ---- X25519 and Ed25519; an Ed25519 private key is its seed ---- */

void
dropbear_curve25519_scalarmult(unsigned char *q, const unsigned char *n,
    const unsigned char *p)
{
	if (fc_x25519(q, n, p) < 0) {
		/* all zeros, from a bad point: the caller looks for it */
		if (errno == EINVAL)
			memset(q, 0, CURVE25519_LEN);
		else
			gone();
	}
}

void
dropbear_ed25519_make_key(unsigned char *pk, unsigned char *sk)
{
	genrandom(sk, CURVE25519_LEN);
	if (fc_ed25519_public(pk, sk) < 0)
		gone();
}

void
dropbear_ed25519_sign(const unsigned char *m, unsigned long mlen,
    unsigned char *s, unsigned long *slen, const unsigned char *sk,
    const unsigned char *UNUSED(pk))
{
	if (fc_ed25519_sign(s, sk, m, (unsigned int)mlen) < 0)
		gone();
	*slen = 64;
}

int
dropbear_ed25519_verify(const unsigned char *m, unsigned long mlen,
    const unsigned char *s, unsigned long slen, const unsigned char *pk)
{
	if (slen != 64)
		return -1;
	if (fc_ed25519_verify(pk, s, m, (unsigned int)mlen) == 0)
		return 0;
	if (errno == ENXIO)
		gone();
	return -1;
}

/* ---- chacha20-poly1305@openssh.com ---- */

static const struct ltc_cipher_descriptor dummy = { NULL };

static const struct dropbear_hash chachapoly_mac = { NULL, 32, 16 };

const struct dropbear_cipher dropbear_chachapoly = { &dummy, 64, 8 };

static int
chachapoly_start(int UNUSED(cipher), const unsigned char *UNUSED(IV),
    const unsigned char *key, int keylen, int UNUSED(num_rounds), void *state)
{
	if (keylen != 64)
		return CRYPT_ERROR;
	memcpy(state, key, 64);
	return CRYPT_OK;
}

static int
chachapoly_crypt(uint32_t seq, const unsigned char *in, unsigned char *out,
    unsigned long len, unsigned long taglen, void *state, int direction)
{
	int r;

	if (len < 4 || taglen != 16)
		return CRYPT_ERROR;
	if (direction == LTC_ENCRYPT)
		r = fc_ssh_seal(state, seq, in, out, (unsigned int)len, out + len);
	else
		r = fc_ssh_open(state, seq, in, out, (unsigned int)len, in + len);
	if (r < 0 && errno != EBADMSG)
		gone();
	return r < 0 ? CRYPT_ERROR : CRYPT_OK;
}

static int
chachapoly_getlength(uint32_t seq, const unsigned char *in, uint32_t *outlen,
    unsigned long len, void *state)
{
	unsigned char buf[4];

	if (len < 4)
		return CRYPT_ERROR;
	if (fc_ssh_length(state, seq, in, buf) < 0)
		gone();
	LOAD32H(*outlen, buf);
	return CRYPT_OK;
}

/* Open the packets that the n bytes at p begin with, where they are: fcrypt.h.
 * CRYPT_INVALID_ARG from a card that has older firmware. */
int
chachapoly_packets(uint32_t seq, unsigned char *p, unsigned int n,
    unsigned int *used, uint32_t *need, void *state)
{
	if (fc_ssh_packets(state, seq, p, n, used, need) == 0)
		return CRYPT_OK;
	if (errno == EINVAL)
		return CRYPT_INVALID_ARG;
	if (errno != EBADMSG)
		gone();
	return CRYPT_ERROR;
}

const struct dropbear_cipher_mode dropbear_mode_chachapoly = {
	chachapoly_start, NULL, NULL, chachapoly_crypt, chachapoly_getlength,
	&chachapoly_mac
};

/* ---- no software ciphers to register, but the card has to be there ---- */

void
crypto_init(void)
{
	if (fc_open() < 0)
		dropbear_exit("ssh needs an A2FPGA card, crypto(4): %s",
		    strerror(errno));
}
