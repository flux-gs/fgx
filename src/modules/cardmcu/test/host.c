/* SPDX-License-Identifier: BSD-2-Clause
 * SPDX-FileCopyrightText: Copyright (c) 2026 flux and the FGX contributors
 */
/*
 * host.c -- cardmcu.c on a Mac or PC, against the far end's own code.
 *
 *	make -C src/modules/cardmcu/test MCU=.../mcu
 *
 * What cardmcu.s does is here in C, with a clock that moves only when the driver
 * lets go of the processor, and a far end that goes deaf, goes away, and loses,
 * cuts, changes and delays its answers.
 */
#include <sys/types.h>
#include <errno.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <crypto/cryptodev.h>
#include <sys/joystick.h>

#include "aes.h"
#include "cardmcu.h"
#include "monocypher.h"
#include "monocypher-ed25519.h"
#include "pad.h"
#include "sha.h"
#include "update.h"
#include "usb.h"

extern int	cm_ioctl(int, caddr_t);
extern void	cm_attach(void);
extern int	joy_open(int), joy_close(int), joy_read(int, caddr_t);
extern int	joy_ioctl(int, int, caddr_t);
extern u_char	jo_st[18];
extern u_char	cm_buf[];
extern u_int	cm_crc;

#define CMD_DIGEST	0x83

static int	checks, bad;
#define CHECK(x) (checks++, (x) ? 0 : (bad++, \
	printf("line %d: FAILED: %s\n", __LINE__, #x)))

/* The far end and the wire. */
static struct cardmcu mcu;
static long	now;
static int	there = 1, old, deaf;
static int	extra;			/* bytes too many in a good answer */
static int	spoil;			/* one answer in so many, and never 8 running */
static int	requests, spoiled, stray;
static int	stopat;			/* gone after so many requests ... */
static long	backat;			/*   until then */
static int	signaled;

static u_char	wire[CARDMCU_MAXPAYLOAD + 64];	/* a request */
static int	wiren;
static struct {			/* answers on their way, until when */
	u_char	b[CARDMCU_MAXPAYLOAD];
	int	n;
	long	when;
} way[4];
static u_char	box[CARDMCU_MAXPAYLOAD];	/* and arrived */
static int	boxn;
static int	out;			/* a request is */

static unsigned
rnd(void)
{
	static uint32_t x = 2463534242u;

	x ^= x << 13;
	x ^= x >> 17;
	return x ^= x << 5;
}

static void
arrive(void)
{
	int i;

	if (backat && now >= backat)
		there = 1, backat = 0;
	for (i = 0; i < 4; i++)
		if (way[i].when && now >= way[i].when) {
			way[i].when = 0;
			if (out)		/* whichever it is the answer to */
				memcpy(box, way[i].b, boxn = way[i].n), out = 0;
			else
				stray++;
		}
}

int
cm_stat(void)
{
	arrive();
	return 1 | (there ? 0x40 : 0) | (out ? 0x20 : 0) | (boxn ? 0x80 : 0);
}

void
cm_cmd(int v)
{
	static int running;
	u_char *ans;
	long when;
	int i, n;

	arrive();
	if (v & 2)
		out = boxn = wiren = 0;
	if (!(v & 1))
		return;
	out = 1;
	requests++;
	if (stopat && requests > stopat)
		there = stopat = 0;
	if (!there || deaf)
		return;
	for (i = 0; way[i].when; i++)
		;
	ans = way[i].b;
	if (old)
		ans[0] = wire[0], ans[1] = CARDMCU_EOP, n = 2;
	else
		n = cardmcu_request(&mcu, wire, wiren, ans, sizeof way[0].b);
	if (n == 0)
		return;
	if (extra && n >= 4 && ans[1] == 0) {
		unsigned c = wire[wiren - 2] | wire[wiren - 1] << 8;

		memset(ans + n - 2, 0xee, extra);
		n += extra;
		c = cardmcu_check(c, ans, n - 2);
		ans[n - 2] = c, ans[n - 1] = c >> 8;
	}
	when = now + 1 + rnd() % 15;
	if (!spoil || rnd() % spoil != 0 || ++running == 8)
		running = 0;
	else {
		spoiled++;
		switch (rnd() % 4) {
		case 0:	when = 0; break;
		case 1:	n = rnd() % n; break;
		case 2:	ans[rnd() % n] ^= 1 << rnd() % 8; break;
		case 3:	when = now + 20 + rnd() % 28; break;
		}
	}
	way[i].n = n, way[i].when = when;
}

void
cm_out(int n)
{
	CHECK(n <= CARDMCU_MAXPAYLOAD - 2);
	memcpy(wire, cm_buf, n);
	cm_crc = cardmcu_check(0xffff, wire, n);
	wire[n++] = cm_crc;
	wire[n++] = cm_crc >> 8;
	wiren = n;
}

int
cm_in(void)
{
	int n = boxn;

	memcpy(cm_buf, box, n);
	cm_crc = cardmcu_check(cm_crc, cm_buf, n);
	boxn = 0;
	return n;
}

int
cm_getc(void)
{
	int c = boxn ? box[0] : 0;

	if (boxn)
		memmove(box, box + 1, --boxn);
	return c;
}

void	cm_copy(caddr_t to, caddr_t from, u_int n) { if (n) memcpy(to, from, n); }
long	cm_now(void) { return now; }
void	cm_yield(void) { now++; }
void	kc_sleepr(char *chan) { (void)chan; now += 60; }
static int uid;
int	kc_curuid(void) { return uid; }
int	kc_sleepi(char *chan) { (void)chan; now += 60; return signaled; }
void	kc_wakeup(char *chan) { (void)chan; CHECK(!"nobody waits"); }

/* What is asked, put together. */
static u_char	key[64], mkey[128], iv[16], tag[64];
static struct crypt_op u;

static int
go(int op, int cipher, int keylen, int mac, int mackeylen, int maclen,
    void *pre, int prelen, void *src, void *dst, u_int len)
{
	memset(&u, 0, sizeof u);
	u.op = op, u.cipher = cipher, u.keylen = keylen, u.key = (caddr_t)key;
	u.macalg = mac, u.mackeylen = mackeylen, u.mackey = (caddr_t)mkey;
	u.maclen = maclen, u.mac = (caddr_t)tag, u.iv = (caddr_t)iv;
	u.pre = pre, u.prelen = prelen, u.src = src, u.dst = dst, u.len = len;
	return cm_ioctl(CIOCCRYPT, (caddr_t)&u);
}

/* chacha20-poly1305@openssh.com, whole. */
static void
chacha(u_char *d, const u_char *s, size_t n, const u_char *seq, u_char *t)
{
	u_char pk[32];

	crypto_chacha20_djb(d, s, 4, key + 32, seq, 0);
	crypto_chacha20_djb(pk, NULL, 32, key, seq, 0);
	crypto_chacha20_djb(d + 4, s + 4, n - 4, key, seq, 1);
	crypto_poly1305(t, d, n, pk);
}

#define BIG	35000
static u_char	msg[20 + BIG], want[BIG], got[BIG], wtag[64], wiv[16], iv0[16];
static const int hmacs[] = { 0, CRYPTO_SHA1_HMAC, CRYPTO_SHA2_256_HMAC,
	CRYPTO_SHA2_512_HMAC };

static void
test_crypt(void)
{
	static const u_int lens[] = { 16, 17, 1663, 1664, 1665, 1680, 1681, 3328,
		3329, 3344, 3345, 5000, BIG };
	struct aes a;
	u_char *d = msg + 20;
	u_int i, n;
	int c, m, ks, ml, pl, r;

	for (i = 0; i < sizeof lens / sizeof lens[0]; i++)
	for (c = CRYPTO_AES_CTR; c <= CRYPTO_AES_CBC_CTS; c += CRYPTO_AES_CBC_CTS - CRYPTO_AES_CTR)
	for (ks = 16; ks <= 32; ks += 16)
	for (m = 0; m <= 3; m++) {
		n = lens[i];
		pl = m ? m * 4 + (m == 3) * 8 : 0;
		ml = m ? i % 2 ? 12 : (int)sha_size(m) : 0;
		memcpy(wiv, iv0, 16);
		aes_key(&a, key, ks);
		if (c == CRYPTO_AES_CTR)
			aes_crypt(&a, AES_CTR, wiv, d, want, n);
		else
			aes_cts(&a, 0, wiv, d, want, n);
		if (m)
			sha_hmac(m, mkey, 20 * m, d - pl, pl + n, wtag);

		memcpy(iv, iv0, 16), memset(tag, 0, 64), memset(got, 0, n);
		r = go(COP_ENCRYPT, c, ks, hmacs[m], m * 20, ml, d - pl, pl, d, got, n);
		CHECK(r == 0 && !memcmp(got, want, n) && !memcmp(iv, wiv, 16) &&
		    !memcmp(tag, wtag, ml));
		/* back, in place */
		memcpy(iv, iv0, 16);
		r = go(COP_DECRYPT, c, ks, hmacs[m], m * 20, ml, d - pl, pl, got, got, n);
		CHECK(r == 0 && !memcmp(got, d, n) && !memcmp(iv, wiv, 16));
		if (m == 0)
			continue;
		tag[rnd() % ml] ^= 1 << rnd() % 8;
		memcpy(got, want, n), memcpy(iv, iv0, 16);
		r = go(COP_DECRYPT, c, ks, hmacs[m], m * 20, ml, d - pl, pl, got, got, n);
		CHECK(r == EBADMSG && got[0] == 0 && !memcmp(got, got + 1, n - 1));
	}
	for (i = 0; i < sizeof lens / sizeof lens[0]; i++)	/* a MAC alone */
	for (m = 1; m <= 3; m++) {
		n = lens[i];
		sha_hmac(m, mkey, 20 * m, d, n, wtag);
		memset(tag, 0, 64);
		r = go(COP_ENCRYPT, 0, 0, hmacs[m], m * 20, 20, NULL, 0, d, NULL, n);
		CHECK(r == 0 && !memcmp(tag, wtag, 20));
		CHECK(go(COP_DECRYPT, 0, 0, hmacs[m], m * 20, 20, NULL, 0, d, NULL, n) == 0);
		tag[19] ^= 1;
		CHECK(go(COP_DECRYPT, 0, 0, hmacs[m], m * 20, 20, NULL, 0, d, NULL, n) ==
		    EBADMSG);
	}
	for (i = 0; i < sizeof lens / sizeof lens[0]; i++) {	/* ssh's other */
		n = lens[i];
		memset(iv, 0, 16), iv[7] = i, memcpy(wiv, iv, 16);
		chacha(want, d, n, wiv, wtag);
		r = go(COP_ENCRYPT, CRYPTO_CHACHA20_POLY1305, 64, 0, 0, 16, NULL, 0,
		    d, got, n);
		CHECK(r == 0 && !memcmp(got, want, n) && !memcmp(tag, wtag, 16));
		memcpy(iv, wiv, 16);
		r = go(COP_DECRYPT, CRYPTO_CHACHA20_LENGTH, 64, 0, 0, 0, NULL, 0,
		    want, got, 4);
		CHECK(r == 0 && !memcmp(got, d, 4));
		memcpy(iv, wiv, 16);
		r = go(COP_DECRYPT, CRYPTO_CHACHA20_POLY1305, 64, 0, 0, 16, NULL, 0,
		    want, want, n);
		CHECK(r == 0 && !memcmp(want, d, n));
	}
	/* Three packets at once, with and without all of the third. */
	for (i = 0, n = 0; i < 3; i++) {
		u_int len = 8 + 200 * i;

		memcpy(d + n, "\0\0", 2), d[n + 2] = len >> 8, d[n + 3] = len;
		memset(wiv, 0, 16), wiv[7] = 5 + i;
		chacha(want + n, d + n, 4 + len, wiv, want + n + 4 + len);
		n += 4 + len + 16;
	}
	for (i = 0; i < 2; i++) {
		memset(iv, 0, 16), iv[7] = 5;
		r = go(COP_DECRYPT, CRYPTO_CHACHA20_PACKETS, 64, 0, 0, 0, NULL, 0,
		    want, got, n - i);
		CHECK(r == 0 && !memcmp(got, d, 12) && !memcmp(got + 28, d + 28, 212));
		CHECK(iv[7] == 8 - i && (iv[8] | iv[9] << 8) == (i ? 28 + 228 : n));
		CHECK((iv[12] | iv[13] << 8) == (i ? 428 : 0) && iv[14] == 0);
		CHECK(!memcmp(got + 256, i ? want + 256 : d + 256, 400));
	}
	want[7] ^= 1, memset(iv, 0, 16), iv[7] = 5;
	CHECK(go(COP_DECRYPT, CRYPTO_CHACHA20_PACKETS, 64, 0, 0, 0, NULL, 0,
	    want, got, n) == EBADMSG);
}

static int
hash(int alg, int flags, u_char *src, u_int n)
{
	u.op = 0, u.cipher = 0, u.macalg = alg, u.flags = flags;
	u.src = (caddr_t)src, u.len = n, u.mac = (caddr_t)tag;
	return cm_ioctl(CIOCCRYPT, (caddr_t)&u);
}

static void
test_hash(void)
{
	static const int algs[] = { 0, CRYPTO_SHA1, CRYPTO_SHA2_256, CRYPTO_SHA2_512 };
	static const u_int lens[] = { 0, 1, 1919, 1920, 1921, 5000, BIG };
	struct sha s;
	u_int i, at, k, n;
	int m, r;

	for (m = 1; m <= 3; m++)
	for (i = 0; i < sizeof lens / sizeof lens[0]; i++) {
		n = lens[i];
		sha_init(&s, m), sha_update(&s, msg, n), sha_final(&s, wtag);
		memset(tag, 0, 64);
		CHECK(hash(algs[m], COP_F_FIRST | COP_F_LAST, msg, n) == 0);
		CHECK(!memcmp(tag, wtag, sha_size(m)));
		memset(tag, 0, 64);		/* in several calls */
		for (r = at = 0; r == 0 && n - at > 4096; at += k) {
			k = 128 * (rnd() % 32);
			r = hash(algs[m], at ? 0 : COP_F_FIRST, msg + at, k);
			if (at == 0 && k == 0)
				break;
		}
		CHECK(r == 0);
		CHECK(hash(algs[m], COP_F_LAST | (at ? 0 : COP_F_FIRST), msg + at,
		    n - at) == 0);
		CHECK(!memcmp(tag, wtag, sha_size(m)));
	}
	CHECK(hash(CRYPTO_SHA1, COP_F_FIRST, msg, 100) == EINVAL);
}

static struct crypt_kop k;

static void
param(int i, void *p, u_int bytes)
{
	k.crk_param[i].crp_p = p, k.crk_param[i].crp_nbits = bytes * 8;
}

static int
kop(int op, int in, int out)
{
	k.crk_op = op, k.crk_iparams = in, k.crk_oparams = out;
	return cm_ioctl(CIOCKEY, (caddr_t)&k);
}

static void
test_key(void)
{
	u_char secret[64], pub[32], sig[64], seed[32], a[32], b[32];
	long rounds;
	u_long can = 0;
	int i;

	for (i = 0; i < 10; i++) {
		crypto_x25519_public_key(pub, msg + 32);
		crypto_x25519(b, msg + i, pub);
		param(0, msg + i, 32), param(1, pub, 32), param(2, a, 32);
		CHECK(kop(CRK_X25519, 2, 1) == 0 && !memcmp(a, b, 32));

		memcpy(seed, msg + i, 32);
		crypto_ed25519_key_pair(secret, pub, seed);
		param(0, msg + i, 32), param(1, a, 32);
		CHECK(kop(CRK_ED25519_PUBLIC, 1, 1) == 0 && !memcmp(a, pub, 32));
		crypto_ed25519_sign(sig, secret, msg, i * 216);
		param(0, msg + i, 32), param(1, msg, i * 216), param(2, got, 64);
		CHECK(kop(CRK_ED25519_SIGN, 2, 1) == 0 && !memcmp(got, sig, 64));
		param(0, pub, 32), param(1, sig, 64), param(2, msg, i * 216);
		CHECK(kop(CRK_ED25519_VERIFY, 3, 0) == 0 && k.crk_status == 0);
		sig[i] ^= 1;
		CHECK(kop(CRK_ED25519_VERIFY, 3, 0) == EBADMSG && k.crk_status == EBADMSG);
	}
	for (i = 1; i <= 2; i++)
		for (rounds = 1; rounds < 10000; rounds = rounds * 16 - 1 + (rounds == 1)) {
			sha_pbkdf2(i, rounds, msg, 70, msg + 99, 33, want, 77);
			param(0, msg, 70), param(1, msg + 99, 33);
			param(2, &rounds, 4), param(3, got, 77);
			memset(got, 0, 80);
			CHECK(kop(i == 1 ? CRK_PBKDF2_SHA1 : CRK_PBKDF2_SHA256, 3, 1) == 0);
			CHECK(!memcmp(got, want, 77) && got[77] == 0);
		}
	CHECK(cm_ioctl(CIOCASYMFEAT, (caddr_t)&can) == 0);
	CHECK(can == (CRF_X25519 | CRF_ED25519_PUBLIC | CRF_ED25519_SIGN |
	    CRF_ED25519_VERIFY | CRF_PBKDF2_SHA1 | CRF_PBKDF2_SHA256));
}

/* Refused, whatever the far end might say, and with nothing written. */
static void
test_refused(void)
{
	int n = requests;

	param(0, msg, 32), param(1, msg, 32), param(2, got, 31);
	CHECK(kop(CRK_X25519, 2, 1) == EINVAL);		/* no room */
	param(2, got, 32);
	CHECK(kop(CRK_X25519, 1, 1) == EINVAL && kop(CRK_X25519, 2, 0) == EINVAL);
	CHECK(kop(99, 2, 1) == EINVAL);
	param(1, msg, 1949), param(2, got, 64);
	CHECK(kop(CRK_ED25519_SIGN, 2, 1) == EINVAL);
	param(1, msg, 8191);
	CHECK(kop(CRK_ED25519_SIGN, 2, 1) == EINVAL);
	CHECK(go(COP_ENCRYPT, 99, 16, 0, 0, 0, NULL, 0, msg, got, 99) == EINVAL);
	CHECK(go(COP_ENCRYPT, CRYPTO_AES_CTR, 65, 0, 0, 0, NULL, 0, msg, got, 99) ==
	    EINVAL);
	CHECK(go(COP_ENCRYPT, CRYPTO_AES_CTR, 16, CRYPTO_SHA1_HMAC, 129, 20, NULL, 0,
	    msg, got, 99) == EINVAL);
	CHECK(go(COP_ENCRYPT, CRYPTO_AES_CBC_CTS, 33, 0, 0, 0, NULL, 0, msg, got, 99) ==
	    EINVAL);
	CHECK(go(COP_DECRYPT, CRYPTO_CHACHA20_PACKETS, 64, 0, 0, 0, NULL, 0, msg, got,
	    COP_MAXPACKETS + 1) == EINVAL);
	CHECK(go(3, CRYPTO_AES_CTR, 16, 0, 0, 0, NULL, 0, msg, got, 99) == EINVAL);
	CHECK(cm_ioctl(0x6666, (caddr_t)got) == ENOTTY);
	CHECK(requests == n);
	memset(got, 7, 100), memset(iv, 7, 16);
	CHECK(go(COP_ENCRYPT, CRYPTO_AES_CTR, 17, 0, 0, 0, NULL, 0, msg, got, 99) ==
	    EINVAL);				/* and by the far end */
	CHECK(requests == n + 1 && got[0] == 7 && iv[0] == 7);
}

#define SIX	6000
#define SEAL6	go(COP_ENCRYPT, CRYPTO_AES_CTR, 16, CRYPTO_SHA1_HMAC, 20, 20, \
	NULL, 0, got, got, SIX)

static int
same(u_char *p, int c, int n)
{
	while (n-- > 0)
		if (*p++ != c)
			return 0;
	return 1;
}

static void
test_failures(void)
{
	long t;
	int n;

	/* Gone after the first piece: what was in place is past saving. */
	memset(got, 7, SIX), memset(tag, 7, 64), memset(iv, 7, 16);
	stopat = requests + 1;
	CHECK(SEAL6 == EIO && same(got, 0, SIX) && same(tag, 0, 20));
	CHECK(same(u.state, 0, 92));
	/* Still gone: at once, and nothing touched. */
	memset(got, 7, SIX), memset(tag, 7, 64), memset(iv, 7, 16);
	t = now;
	CHECK(SEAL6 == ENXIO && now - t < 2);
	CHECK(same(got, 7, SIX) && same(tag, 7, 64) && same(iv, 7, 16));
	there = 1;
	CHECK(SEAL6 == 0);

	/* Gone before the first: 10 seconds of waiting. */
	memset(got, 7, SIX), memset(tag, 7, 64), memset(iv, 7, 16);
	stopat = requests, t = now;
	CHECK(SEAL6 == ENXIO && now - t >= 600 && now - t < 800);
	CHECK(same(got, 7, SIX) && same(tag, 7, 64) && same(iv, 7, 16));
	there = 1;
	CHECK(SEAL6 == 0);

	/* A signal in that: */
	memset(got, 7, SIX), memset(tag, 7, 64), memset(iv, 7, 16);
	there = 0, signaled = 1, t = now;
	CHECK(SEAL6 == EINTR && now - t <= 60);
	CHECK(same(got, 7, SIX) && same(tag, 7, 64) && same(iv, 7, 16));
	there = 1;
	CHECK(SEAL6 == 0);
	/* but not once there is something to lose */
	memcpy(got, msg, SIX), memcpy(iv, iv0, 16);
	stopat = requests + 2, backat = now + 400;
	CHECK(SEAL6 == 0);
	signaled = 0;
	sha_hmac(1, mkey, 20, msg, SIX, wtag);
	CHECK(!memcmp(tag, wtag, 20));
	memcpy(iv, iv0, 16);
	CHECK(go(COP_DECRYPT, CRYPTO_AES_CTR, 16, CRYPTO_SHA1_HMAC, 20, 20, NULL, 0,
	    got, got, SIX) == 0 && !memcmp(got, msg, SIX));

	/* There and deaf: 8 tries, and then 1 until it hears. */
	deaf = 1, n = requests;
	CHECK(SEAL6 == ENXIO && requests == n + 8);
	CHECK(SEAL6 == ENXIO && requests == n + 9);
	deaf = 0;
	CHECK(SEAL6 == 0);
	deaf = 1, n = requests;
	CHECK(SEAL6 == ENXIO && requests == n + 8);
	deaf = 0;
	CHECK(SEAL6 == 0);

	/* From before protocol 2: at once. */
	old = 1, n = requests;
	CHECK(SEAL6 == ENXIO && requests == n + 1);
	old = 0;
	CHECK(SEAL6 == 0);
}

/* Good answers of the wrong length: none is believed. */
static void
test_length(void)
{
	long rounds = 5;

	extra = 40;
	memset(got, 7, 200), memset(tag, 7, 64), memset(iv, 7, 16);
	CHECK(go(COP_ENCRYPT, CRYPTO_AES_CTR, 16, CRYPTO_SHA1_HMAC, 20, 20, NULL, 0,
	    msg, got, 100) == ENXIO);
	CHECK(same(got, 7, 200) && same(tag, 7, 64) && same(iv, 7, 16));
	CHECK(hash(CRYPTO_SHA1, COP_F_FIRST | COP_F_LAST, msg, 99) == ENXIO);
	CHECK(same(tag, 7, 64));
	param(0, msg, 32), param(1, msg + 32, 32), param(2, got, 32);
	CHECK(kop(CRK_X25519, 2, 1) == ENXIO && same(got, 7, 200));
	param(2, &rounds, 4), param(3, got, 20);
	CHECK(kop(CRK_PBKDF2_SHA256, 3, 1) == ENXIO && same(got, 7, 200));
	extra = 0;
}

static int
no_flash(void *ctx, uint32_t at, uint8_t *p, size_t n)
{
	(void)ctx, (void)at, (void)p, (void)n;
	return -1;
}

static int
no_write(void *ctx, uint32_t at, const uint8_t *p, size_t n)
{
	(void)ctx, (void)at, (void)p, (void)n;
	return 0;
}

/* CIOCCARD, with one that has an update.c and one that has not. */
static void
test_card(void)
{
	static struct update up;
	static const struct update_io io = { .read = no_flash, .write = no_write };
	u_char q[64], a[64];
	struct card_op c;
	int was;

	memset(&c, 0, sizeof c);
	c.co_op = CO_ABOUT;
	c.co_ans = (caddr_t)a;
	c.co_max = sizeof a;
	uid = 100;				/* no program of the card's for them */
	was = requests;
	for (c.co_op = 0; c.co_op < 0x100; c.co_op++)
		if (c.co_op != CO_ABOUT && (c.co_op & ~0x1F) != CO_WORLD)
			CHECK(cm_ioctl(CIOCCARD, (caddr_t)&c) == EPERM);
	CHECK(requests == was);
	c.co_op = CO_STEP;			/* asked, but this one has no world */
	CHECK(cm_ioctl(CIOCCARD, (caddr_t)&c) == EINVAL && requests == was + 1);
	c.co_op = CO_ABOUT;
	CHECK(cm_ioctl(CIOCCARD, (caddr_t)&c) == 0);
	c.co_max = sizeof a;
	uid = 0;
	CHECK(cm_ioctl(CIOCCARD, (caddr_t)&c) == 0 && c.co_max > 3 && a[0] == 2 &&
	    a[1] == 0x1f);
	c.co_max = 2;				/* no room: nothing is written */
	a[0] = 99;
	CHECK(cm_ioctl(CIOCCARD, (caddr_t)&c) == EINVAL && a[0] == 99);
	c.co_op = CMD_DIGEST;			/* that is CIOCCRYPT's */
	CHECK(cm_ioctl(CIOCCARD, (caddr_t)&c) == EINVAL);
	c.co_op = CO_INFO;
	c.co_max = sizeof a;
	CHECK(cm_ioctl(CIOCCARD, (caddr_t)&c) == EINVAL);

	up.io = &io;				/* INFO and GO touch nothing */
	mcu.up = &up;
	CHECK(cm_ioctl(CIOCCARD, (caddr_t)&c) == 0 && c.co_max == 40 && a[1] == 0);
	c.co_len = CARDMCU_MAXPAYLOAD - 3;
	CHECK(cm_ioctl(CIOCCARD, (caddr_t)&c) == EINVAL);
	memset(q, 0, sizeof q);
	c.co_op = CO_GO;
	c.co_arg = (caddr_t)q;
	c.co_len = 37;
	c.co_max = 0;
	CHECK(cm_ioctl(CIOCCARD, (caddr_t)&c) == 0 && c.co_max == 0 && up.waiting);
	was = requests;				/* unanswered, it goes once */
	deaf = 1;
	CHECK(cm_ioctl(CIOCCARD, (caddr_t)&c) == ENXIO && requests == was + 1);
	deaf = 0;
	up.waiting = 0;				/* a new program on trial, at boot */
	up.now.kind = 1;
	up.now.state = UPDATE_TRIAL;
	up.now.size = 70000;
	was = requests;
	cm_attach();
	CHECK(up.now.state == UPDATE_DONE && requests == was + 2);
	was = requests;
	cm_attach();
	CHECK(requests == was + 1);
	mcu.up = NULL;
	c.co_op = CO_ABOUT;
	c.co_len = 0;
	c.co_max = sizeof a;
	CHECK(cm_ioctl(CIOCCARD, (caddr_t)&c) == 0);
}

/* An MP3's pieces, as the card takes them: one with the number of the last is the same. */
static u_char	song[40000], heard[40000];
static u_int	nheard;
static int	lastnum;

static int
mp3(int op, const uint8_t *p, size_t n, uint8_t *o, size_t max, size_t *len)
{
	(void)max;
	if (op != CO_MP3MORE || n < 1 || p[0] == 255)
		return CARDMCU_EARGS;
	if (p[0] != lastnum && nheard + n - 1 <= sizeof heard) {
		memcpy(heard + nheard, p + 1, n - 1);
		nheard += n - 1;
		lastnum = p[0];
	}
	memset(o, 0, 8);
	o[0] = p[0];
	*len = 8;
	return CARDMCU_OK;
}

static void
test_later(void)
{
	static u_char q[2000], a[64];
	struct card_op c;
	u_int at, n, i;
	int num = 0, was, prev = -1, r;

	memset(&c, 0, sizeof c);
	c.co_arg = (caddr_t)q, c.co_ans = (caddr_t)a;
	for (i = 0; i < sizeof song; i++)
		song[i] = rnd();
	mcu.mp3 = mp3;
	nheard = 0, lastnum = -1;
	for (at = 0; at < sizeof song; at += n) {
		n = rnd() % 1800;
		if (n > sizeof song - at)
			n = sizeof song - at;
		q[0] = num = (num + 1) % 250;
		memcpy(q + 1, song + at, n);
		c.co_op = CO_MP3MORE | CO_LATER, c.co_len = n + 1, c.co_max = sizeof a;
		r = cm_ioctl(CIOCCARD, (caddr_t)&c);
		memset(q, 0xee, sizeof q);	/* it is theirs again, whatever becomes of it */
		CHECK(r == 0);
		CHECK(prev < 0 ? c.co_max == 0 : c.co_max == 8 && a[0] == prev);
		prev = num;
		if (rnd() % 3 == 0) {		/* somebody else in between */
			struct sha s;

			sha_init(&s, 2), sha_update(&s, msg, 500), sha_final(&s, wtag);
			CHECK(hash(CRYPTO_SHA2_256, COP_F_FIRST | COP_F_LAST, msg, 500) == 0 &&
			    !memcmp(tag, wtag, 32));
		}
	}
	q[0] = 251;				/* and one that is waited for */
	c.co_op = CO_MP3MORE, c.co_len = 1, c.co_max = sizeof a;
	CHECK(cm_ioctl(CIOCCARD, (caddr_t)&c) == 0 && a[0] == 251);
	CHECK(nheard == sizeof song && !memcmp(heard, song, sizeof song));

	q[0] = 255;				/* what is wrong with it is told the next time */
	c.co_op = CO_MP3MORE | CO_LATER, c.co_max = sizeof a;
	CHECK(cm_ioctl(CIOCCARD, (caddr_t)&c) == 0 && c.co_max == 0);
	q[0] = 1, c.co_max = sizeof a, was = requests;
	CHECK(cm_ioctl(CIOCCARD, (caddr_t)&c) == EINVAL && (spoil || requests == was));
	CHECK(cm_ioctl(CIOCCARD, (caddr_t)&c) == 0 && c.co_max == 0);
	c.co_op = CO_ABOUT | CO_LATER;		/* not for this one */
	CHECK(cm_ioctl(CIOCCARD, (caddr_t)&c) == EINVAL);
	if (spoil == 0) {
		deaf = 1;
		c.co_op = CO_MP3MORE | CO_LATER, c.co_max = sizeof a;
		CHECK(cm_ioctl(CIOCCARD, (caddr_t)&c) == 0 && c.co_max == 8);
		c.co_max = sizeof a;
		CHECK(cm_ioctl(CIOCCARD, (caddr_t)&c) == ENXIO);
		deaf = 0;
	}
	c.co_op = CO_ABOUT, c.co_len = 0, c.co_max = sizeof a;
	CHECK(cm_ioctl(CIOCCARD, (caddr_t)&c) == 0);
	mcu.mp3 = NULL;
}

/* ---- the game controllers ---- */

/* mouse.mod's part, mouse.s: the last event of each kind and what went down. */
static struct { u_char ev[2][8], pressed[2]; } kept[2];
static int	nomouse;

int	jo_find(void) { return !nomouse; }

void
jo_look(int unit)
{
	memcpy(jo_st, &kept[unit], 18);
	memset(kept[unit].pressed, 0, 2);
}

int
jo_uiomove(caddr_t from, int n, caddr_t to)
{
	memcpy(to, from, n);
	return 0;
}

/* So long goes by, in ms, and what the far end has to say of it is taken in. */
static uint32_t	ms = 1000;

static void
pass(int len)
{
	u_char e[8];
	int k;

	for (; len > 0; len -= 5) {
		ms += 5;
		if ((e[0] = usb_event(e + 1, ms)) < PAD_EV_STICKS)
			continue;
		k = e[1] & 1;
		if (e[0] == PAD_EV_STICKS) {
			kept[k].pressed[0] |= e[2] & ~kept[k].ev[0][2];
			kept[k].pressed[1] |= e[3] & ~kept[k].ev[0][3];
		}
		memcpy(kept[k].ev[e[0] - PAD_EV_STICKS], e, 8);
	}
}

static int	nothing(void) { return 0; }

static void
test_joy(void)
{
	u_char r[64] = { 1, 128, 128, 128, 128 };
	u_char out[PAD_OUT];
	struct joystick j;
	struct joypad p;
	struct joyfeel f;
	int n;

	r[8] = 8, r[33] = 0x80, r[53] = 0x25;
	memset(kept, 0, sizeof kept);
	usb_init(nothing);
	mcu.usb = usb_request;
	nomouse = 1;
	CHECK(joy_open(0) == ENXIO);
	nomouse = 0;
	CHECK(joy_open(0) == 0 && joy_open(0) == EBUSY && joy_open(1) == 0);
	CHECK(joy_ioctl(0, JOY_GETPAD, (caddr_t)&p) == 0 && p.jp_flags == 0);
	CHECK(joy_read(0, (caddr_t)&j) == 0 && j.x == 0x8000 && j.y == 0x8000);
	memset(&f, 0, sizeof f);
	CHECK(joy_ioctl(0, JOY_FEEL, (caddr_t)&f) == ENXIO);

	CHECK(pad_plug(2, 0x0446) == 0);
	while (pad_output(2, out, ms))
		;
	usb_report(2, r, 64);
	pass(200);
	CHECK(joy_ioctl(0, JOY_GETPAD, (caddr_t)&p) == 0 && p.jp_flags == (JPF_THERE | JPF_FULL) &&
	    p.jp_buttons == 0 && p.jp_lx == 0 && p.jp_ry == 0 && p.jp_battery == 5 && p.jp_tx == -1);
	CHECK(joy_ioctl(1, JOY_GETPAD, (caddr_t)&p) == 0 && p.jp_flags == 0);
	r[1] = 0, r[2] = 255, r[3] = 255, r[4] = 0, r[5] = 9, r[6] = 250;
	r[8] = 0x20 | 5, r[9] = 0x81, r[10] = 5;	/* down and left, cross, L1, R3, PS, mute */
	r[33] = 1, r[34] = 0x7f, r[35] = 0x77, r[36] = 0x43;	/* 1919, 1079 */
	usb_report(2, r, 64);
	pass(40);
	CHECK(joy_ioctl(0, JOY_GETPAD, (caddr_t)&p) == 0);
	n = JP_DOWN | JP_LEFT | JP_CROSS | JP_L1 | JP_R3;
	CHECK(p.jp_buttons == n && p.jp_pressed == n);
	CHECK(p.jp_flags == (JPF_THERE | JPF_FULL | JPF_PS | JPF_MUTE));
	CHECK(p.jp_lx == -127 && p.jp_ly == 127 && p.jp_rx == 127 && p.jp_ry == -127);
	CHECK(p.jp_l2 == 9 && p.jp_r2 == 250 && p.jp_tx == 1919 && p.jp_ty == 1079);
	CHECK(joy_ioctl(0, JOY_GETPAD, (caddr_t)&p) == 0 && p.jp_buttons == n && p.jp_pressed == 0);
	CHECK(joy_read(0, (caddr_t)&j) == 0 && j.x == 1 && j.y == 255 && j.b1 == 1 && j.b2 == 0);

	f.jf_what = JF_RUMBLE | JF_LIGHT | JF_PLAYER | JF_RIGHT | JF_MUTE;
	f.jf_strong = 200, f.jf_weak = 100, f.jf_ticks = 30;
	f.jf_red = 1, f.jf_green = 2, f.jf_blue = 3, f.jf_player = 0x15, f.jf_mute = 1;
	f.jf_right[0] = JT_SNAP, f.jf_right[1] = 3, f.jf_right[2] = 6, f.jf_right[3] = 8;
	CHECK(joy_ioctl(0, JOY_FEEL, (caddr_t)&f) == 0);
	CHECK(pad_output(2, out, ms) && out[4] == 200 && out[3] == 100 && out[44] == 0x15 &&
	    out[45] == 1 && out[46] == 2 && out[47] == 3 && out[9] == 1 && out[11] == 0x25 &&
	    out[12] == 0x48 && out[14] == 7 && !(out[1] & 8));
	CHECK(!pad_output(2, out, ms + 400));
	CHECK(pad_output(2, out, ms + 501) && out[4] == 0 && out[3] == 0);
	f.jf_right[2] = 3;
	CHECK(joy_ioctl(0, JOY_FEEL, (caddr_t)&f) == EINVAL && !pad_output(2, out, ms));

	n = 0;
	CHECK(joy_ioctl(0, JOY_SETTIMEOUT, (caddr_t)&n) == EINVAL);
	n = 10001;
	CHECK(joy_ioctl(0, JOY_SETTIMEOUT, (caddr_t)&n) == EINVAL);
	n = 10000;
	CHECK(joy_ioctl(0, JOY_SETTIMEOUT, (caddr_t)&n) == 0);
	CHECK(joy_ioctl(0, JOY_GETTIMEOUT, (caddr_t)&n) == 0 && n == 10000);
	CHECK(joy_ioctl(0, 0x4a20, (caddr_t)&n) == ENOTTY);

	CHECK(joy_close(0) == 0 && pad_output(2, out, ms) && out[11] == 5 && out[22] == 5 &&
	    out[47] == 64 && out[44] == 4);
	CHECK(joy_open(0) == 0 && joy_close(0) == 0 && !pad_output(2, out, ms));	/* it said nothing */
	CHECK(joy_open(0) == 0);
	f.jf_what = JF_LIGHT;
	CHECK(joy_ioctl(0, JOY_FEEL, (caddr_t)&f) == 0);
	there = 0, signaled = 1;		/* a close ends, and is not interrupted */
	CHECK(joy_close(0) == 0 && joy_open(0) == 0);
	there = 1, signaled = 0;
	usb_gone(2);
	pass(300);
	CHECK(joy_ioctl(0, JOY_GETPAD, (caddr_t)&p) == 0 && p.jp_flags == 0 && p.jp_buttons == 0);
	CHECK(joy_close(0) == 0 && joy_close(1) == 0);
}

int
main(void)
{
	int i;

	cardmcu_init(&mcu, "test", NULL, NULL, 0);
	for (i = 0; i < (int)sizeof msg; i++)
		msg[i] = rnd();
	memcpy(key, msg + 99, 64), memcpy(mkey, msg + 200, 128);
	memset(iv0, 255, 16), iv0[15] = 0x80;

	there = 0;				/* no far end at boot: at once */
	cm_attach();
	CHECK(SEAL6 == ENXIO && now < 2 && requests == 0);
	there = 1;
	cm_attach();				/* and with one it is asked */
	CHECK(requests == 1);
	test_card();
	test_failures();
	test_refused();
	test_length();
	for (spoil = 0; spoil <= 4; spoil += 4) {
		test_crypt();
		test_hash();
		test_key();
		test_later();
		test_joy();
	}
	CHECK(stray == 0);			/* CM_QUIET is long enough */
	printf("%s: %d checks, %d requests, %d answers spoiled, %d too late\n",
	    bad ? "FAILED" : "ok", checks, requests, spoiled, stray);
	return bad != 0;
}
