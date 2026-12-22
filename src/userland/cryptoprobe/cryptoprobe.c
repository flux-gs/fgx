/* SPDX-License-Identifier: BSD-2-Clause
 * SPDX-FileCopyrightText: Copyright (c) 2026 flux and the FGX contributors
 *
 * FGX-Provenance: none.  Original FGX code.
 *
 * cryptoprobe -- /dev/crypto: a published vector of each kind, 35,000 bytes each
 * way, what a wrong MAC does, and how long a packet takes.  With "many", eight
 * processes at once, one of them killed in the middle of it.  Ends with
 * "CPDONE n failed".
 */
#include <sys/types.h>
#include <sys/ioctl.h>
#include <sys/wait.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <errno.h>
#include <fcntl.h>
#include <signal.h>
#include <unistd.h>
#include <fgx.h>
#include <crypto/cryptodev.h>

#define BIG	35000
#define SELF	"/testbin/cryptoprobe"

static int	fd, failed;
static struct crypt_op u;
static struct crypt_kop k;
static u_char	key[64], mkey[128], iv[16], tag[64], want[64], in[128];
static u_char	big[BIG];

static void
check(good, what)
int good;
char *what;
{
	if (!good) {
		failed++;
		printf("CP FAIL %s, errno %d\n", what, errno);
	}
}

static int
unhex(p, s)
u_char *p;
char *s;
{
	int n, i, v;

	for (n = 0; s[0]; s += 2, n++) {
		for (v = i = 0; i < 2; i++)
			v = v * 16 + (s[i] > '9' ? s[i] - 'a' + 10 : s[i] - '0');
		p[n] = v;
	}
	return n;
}

static int
is(p, s)
u_char *p;
char *s;
{
	return memcmp((char *)p, (char *)want, unhex(want, s)) == 0;
}

/* One call; keys, iv and tag are the arrays above. */
static int
go(op, cipher, keylen, macalg, mackeylen, maclen, src, dst, len)
int op, cipher, keylen, macalg, mackeylen, maclen;
u_char *src, *dst;
u_int len;
{
	u.op = op;
	u.cipher = cipher;
	u.keylen = keylen;
	u.macalg = macalg;
	u.mackeylen = mackeylen;
	u.maclen = maclen;
	u.prelen = 0;
	u.len = len;
	u.key = (caddr_t)key;
	u.mackey = (caddr_t)mkey;
	u.src = (caddr_t)src;
	u.dst = (caddr_t)dst;
	u.mac = (caddr_t)tag;
	u.iv = (caddr_t)iv;
	return ioctl(fd, CIOCCRYPT, (char *)&u);
}

static int
hash(alg, flags, src, len)
int alg, flags;
u_char *src;
u_int len;
{
	u.flags = flags;
	return go(0, 0, 0, alg, 0, 0, src, (u_char *)0, len);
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
kop(op, nin, nout)
int op, nin, nout;
{
	k.crk_op = op;
	k.crk_iparams = nin;
	k.crk_oparams = nout;
	return ioctl(fd, CIOCKEY, (char *)&k);
}

static void
vectors()
{
	static u_char pub[32], sig[64], out[64];
	long rounds;
	u_long can;
	int n;

	check(hash(CRYPTO_SHA1, COP_F_FIRST | COP_F_LAST, "abc", 3) == 0 &&
	    is(tag, "a9993e364706816aba3e25717850c26c9cd0d89d"), "SHA-1");
	check(hash(CRYPTO_SHA2_256, COP_F_FIRST | COP_F_LAST, "abc", 3) == 0 &&
	    is(tag, "ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad"), "SHA-256");
	check(hash(CRYPTO_SHA2_512, COP_F_FIRST | COP_F_LAST, "abc", 3) == 0 &&
	    is(tag, "ddaf35a193617abacc417349ae20413112e6fa4e89a97ea20a9eeee64b55d39a"
	    "2192992a274fc1a836ba3c23a3feebbd454d4423643ce80e2a9ac94fa54ca49f"), "SHA-512");
	/* RFC 4231, case 2 */
	unhex(mkey, "4a656665");
	n = unhex(in, "7768617420646f2079612077616e7420666f72206e6f7468696e673f");
	check(go(COP_ENCRYPT, 0, 0, CRYPTO_SHA2_256_HMAC, 4, 32, in, in, n) == 0 &&
	    is(tag, "5bdcc146bf60754e6a042426089575c75a003f089d2739839dec58b964ec3843"), "HMAC-SHA-256");
	check(go(COP_DECRYPT, 0, 0, CRYPTO_SHA2_256_HMAC, 4, 32, in, in, n) == 0,
	    "HMAC-SHA-256 compared");
	check(go(COP_ENCRYPT, 0, 0, CRYPTO_SHA2_512_HMAC, 4, 64, in, in, n) == 0 &&
	    is(tag, "164b7a7bfcf819e2e395fbe73b56e0a387bd64222e831fd610270cd7ea250554"
	    "9758bf75c05a994a6d034f65f8f0e6fdcaeab1a34d4a6b4b636e070a38bce737"), "HMAC-SHA-512");
	/* FIPS 197, C.3: its block as the counter, over zeros */
	unhex(key, "000102030405060708090a0b0c0d0e0f101112131415161718191a1b1c1d1e1f");
	unhex(iv, "00112233445566778899aabbccddeeff");
	memset((char *)in, 0, 16);
	check(go(COP_ENCRYPT, CRYPTO_AES_CTR, 32, 0, 0, 0, in, in, 16) == 0 &&
	    is(in, "8ea2b7ca516745bfeafc49904b496089"), "AES-256-CTR");
	check(is(iv, "00112233445566778899aabbccddef00"), "its counter");
	/* RFC 3962, B */
	unhex(key, "636869636b656e207465726979616b69");
	n = unhex(in, "4920776f756c64206c696b652074686520");
	memset((char *)iv, 0, 16);
	check(go(COP_ENCRYPT, CRYPTO_AES_CBC_CTS, 16, 0, 0, 0, in, in, n) == 0 &&
	    is(in, "c6353568f2bf8cb4d8a580362da7ff7f97") &&
	    is(iv, "c6353568f2bf8cb4d8a580362da7ff7f"), "AES-128-CTS");
	/* RFC 7748, 5.2 */
	unhex(in, "a546e36bf0527c9d3b16154b82465edd62144c0ac1fc5a18506a2244ba449ac4"
	    "e6db6867583030db3594c1a424b15f7c726624ec26b3353b10a903a6d0ab1c4c");
	param(0, in, 32);
	param(1, in + 32, 32);
	param(2, out, 32);
	check(kop(CRK_X25519, 2, 1) == 0 &&
	    is(out, "c3da55379de9c6908e94ea4df28d084f32eccf03491c71f754b4075577a28552"), "X25519");
	/* RFC 8032, 7.1, test 3 */
	unhex(in, "c5aa8df43f9f837bedb7442f31dcb7b166d38535076f094b85ce3a2e0b4458f7");
	param(0, in, 32);
	param(1, pub, 32);
	check(kop(CRK_ED25519_PUBLIC, 1, 1) == 0 &&
	    is(pub, "fc51cd8e6218a1a38da47ed00230f0580816ed13ba3303ac5deb911548908025"), "Ed25519 public");
	n = unhex(in + 32, "af82");
	param(1, in + 32, n);
	param(2, sig, 64);
	check(kop(CRK_ED25519_SIGN, 2, 1) == 0 &&
	    is(sig, "6291d657deec24024827e69c3abe01a30ce548a284743a445e3680d7db5ac3ac"
	    "18ff9b538d16f290ae67f760984dc6594a7c15e9716ed28dc027beceea1ec40a"), "Ed25519 sign");
	param(0, pub, 32);
	param(1, sig, 64);
	param(2, in + 32, n);
	check(kop(CRK_ED25519_VERIFY, 3, 0) == 0, "Ed25519 verify");
	sig[5] ^= 1;
	check(kop(CRK_ED25519_VERIFY, 3, 0) < 0 && errno == EBADMSG &&
	    k.crk_status == EBADMSG, "Ed25519 wrong");
	/* RFC 6070 */
	param(0, (u_char *)"password", 8);
	param(1, (u_char *)"salt", 4);
	rounds = 4096;
	param(2, (u_char *)&rounds, 4);
	param(3, out, 20);
	check(kop(CRK_PBKDF2_SHA1, 3, 1) == 0 &&
	    is(out, "4b007901b765489abead49d926f721d065a429c1"), "PBKDF2");
	can = 0;
	check(ioctl(fd, CIOCASYMFEAT, (char *)&can) == 0 && can == 0x3F0000L,
	    "CIOCASYMFEAT");
	check(ioctl(fd, 0x6666, (char *)&can) < 0 && errno == ENOTTY, "ENOTTY");
	check(read(fd, (char *)in, 1) < 0 && errno == EIO, "read");
}

static void
fill(n, salt)
u_int n;
int salt;
{
	u_int i;

	for (i = 0; i < n; i++)
		big[i] = i + (i >> 8) + salt;
}

static int
filled(n, salt)
u_int n;
int salt;
{
	u_int i;

	for (i = 0; i < n; i++)
		if (big[i] != ((i + (i >> 8) + salt) & 255))
			return 0;
	return 1;
}

/* n bytes there and back, in place. */
static int
both(cipher, keylen, macalg, mackeylen, maclen, n, salt)
int cipher, keylen, macalg, mackeylen, maclen;
u_int n;
int salt;
{
	u_char iv0[16];

	fill(n, salt);
	memset((char *)iv, 0, 16);
	iv[7] = salt;
	memcpy((char *)iv0, (char *)iv, 16);
	if (go(COP_ENCRYPT, cipher, keylen, macalg, mackeylen, maclen, big, big, n) < 0)
		return -1;
	if (filled(n, salt))
		return -2;
	memcpy((char *)iv, (char *)iv0, 16);
	if (go(COP_DECRYPT, cipher, keylen, macalg, mackeylen, maclen, big, big, n) < 0)
		return -3;
	return filled(n, salt) ? 0 : -4;
}

static void
large()
{
	u_char once[32];
	long t;
	u_int i;

	t = ticks();
	check(both(CRYPTO_CHACHA20_POLY1305, 64, 0, 0, 16, BIG, 3) == 0,
	    "35,000 bytes of ChaCha20-Poly1305");
	t = ticks() - t;
	printf("CP 35,000 bytes both ways: %ld ticks\n", t);
	check(both(CRYPTO_AES_CTR, 32, CRYPTO_SHA2_256_HMAC, 32, 32, BIG, 4) == 0,
	    "35,000 bytes of AES-CTR and HMAC");
	check(both(CRYPTO_AES_CBC_CTS, 32, CRYPTO_SHA1_HMAC, 32, 12, BIG, 5) == 0,
	    "35,000 bytes of AES-CTS and HMAC");

	check(hash(CRYPTO_SHA2_256, COP_F_FIRST | COP_F_LAST, big, BIG) == 0, "hash");
	memcpy((char *)once, (char *)tag, 32);
	memset((char *)tag, 0, 32);
	check(hash(CRYPTO_SHA2_256, COP_F_FIRST, big, 12800) == 0 &&
	    hash(CRYPTO_SHA2_256, 0, big + 12800, 128) == 0 &&
	    hash(CRYPTO_SHA2_256, COP_F_LAST, big + 12928, BIG - 12928) == 0 &&
	    memcmp((char *)once, (char *)tag, 32) == 0, "hash in three");

	/* A wrong tag: nothing is left of the data. */
	fill(5000, 6);
	memset((char *)iv, 0, 16);
	check(go(COP_ENCRYPT, CRYPTO_CHACHA20_POLY1305, 64, 0, 0, 16, big, big,
	    5000) == 0, "seal");
	tag[3] ^= 16;
	memset((char *)iv, 0, 16);
	check(go(COP_DECRYPT, CRYPTO_CHACHA20_POLY1305, 64, 0, 0, 16, big, big,
	    5000) < 0 && errno == EBADMSG, "a wrong MAC");
	for (i = 0; i < 5000 && big[i] == 0; i++)
		;
	check(i == 5000, "dst cleared");
}

static void
speed()
{
	static u_int sizes[] = { 64, 1024 };
	long t;
	int i, n;

	for (i = 0; i < 2; i++) {
		t = ticks();
		for (n = 0; n < 60; n++) {
			memset((char *)iv, 0, 16);
			if (go(COP_ENCRYPT, CRYPTO_CHACHA20_POLY1305, 64, 0, 0, 16, big,
			    big, sizes[i]) < 0)
				break;
		}
		t = ticks() - t;
		check(n == 60, "speed");
		printf("CP packets of %u: %ld ms each\n", sizes[i], t * 1000 / 3600);
	}
}

/* One of many: its own key, and 12 times 6,000 bytes. */
static int
one(salt)
int salt;
{
	int i, r;

	memset((char *)key, salt, 64);
	memset((char *)mkey, salt + 1, 32);
	for (i = 0; i < 12; i++) {
		r = i & 1 ? both(CRYPTO_AES_CTR, 32, CRYPTO_SHA1_HMAC, 20, 20, 6000, salt) :
		    both(CRYPTO_CHACHA20_POLY1305, 64, 0, 0, 16, 6000, salt);
		if (r != 0) {
			printf("CP FAIL process %d, turn %d: %d, errno %d\n", salt, i, r,
			    errno);
			return 1;
		}
	}
	return 0;
}

static void
many()
{
	int pid[8], i, p, status, killed, bad;
	char num[4];
	long t;

	t = ticks();
	for (i = 0; i < 8; i++) {
		sprintf(num, "%d", i + 1);
		if ((pid[i] = fork()) == 0) {
			execl(SELF, "cryptoprobe", "one", num, (char *)0);
			_exit(127);
		}
		check(pid[i] > 0, "fork");
	}
	sleep(1);
	kill(pid[3], SIGKILL);
	for (killed = bad = 0; (p = wait(&status)) > 0;)
		if (p == pid[3] && (status & 127) == SIGKILL)
			killed++;
		else if (status != 0)
			bad++;
	check(killed == 1, "one killed");
	check(bad == 0, "the others");
	printf("CP seven of eight in %ld ticks\n", ticks() - t);
}

int
main(argc, argv)
int argc;
char **argv;
{
	if ((fd = open("/dev/crypto", O_RDWR, 0)) < 0) {
		perror("CP FAIL /dev/crypto");
		return 1;
	}
	if (argc > 2)
		return one(atoi(argv[2]));
	if (argc > 1)
		many();
	else {
		vectors();
		large();
		speed();
	}
	printf("CPDONE %d failed\n", failed);
	return failed != 0;
}
