/* cardcrypt -- hashes, encryption and keys by the A2FPGA card's
 * microcontroller.
 *
 * FGX-Provenance: none.  Original FGX code.  The protocol is the card's,
 * a2fpga/mcu/core/cardmcu.h.
 *
 * A request and its answer pass through three registers of the card, which
 * sends them on to whatever is at the other end of its serial pins: the
 * microcontroller, or a computer at the card's USB port running cardmcud.
 *
 * An encrypted file is "FGXCRYPT", the rounds of PBKDF2 (4 bytes, low first),
 * 16 bytes of salt, 16 of counter, the data in AES-256-CTR, and an
 * HMAC-SHA-256 of all of that.  PBKDF2-HMAC-SHA-256 makes both keys from the
 * passphrase and the salt.
 */
#include <sys/types.h>
#include <stdio.h>
#include <errno.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>
#include <fcntl.h>
#include <signal.h>
#include <fgx.h>
#include "../card/card.h"

#define DATA	1			/* the mailbox: ports of $C0B0 */
#define STAT	5

#define OP_INFO		0x01
#define OP_RANDOM	0x02
#define OP_START	0x10
#define OP_DATA		0x11
#define OP_END		0x12
#define OP_HASH		0x13
#define OP_HMAC		0x20
#define OP_KEY		0x30
#define OP_AES		0x31
#define OP_PBKDF2	0x40
#define OP_X25519	0x50
#define SHA1	1
#define SHA256	2
#define SHA512	3
#define AES_ECB	0
#define AES_CTR	4

#define MAXDATA	2000			/* bytes of a file in a request */
#define HEAD	44			/* bytes before an encrypted file's data */
#define ROUNDS	10000L
#define MAXROUNDS 1000000L		/* more than this no file asks for */
#define LOCK	"/tmp/LCK..cardmcu"

unsigned char req[2048], ans[2050];
int req_n, ans_n;
int seq;
static char *algs[] = { "", "sha1", "sha256", "sha512" };


/* ---- the mailbox ---- */

/* Send req[2] to req[n - 1] as op's arguments.  The answer's data is at
 * ans[2]; its length is returned, or -1 with the trouble reported. */
int ask(op, n)
int op, n;
{
	int s;
	static char *why[] = { "", "unknown request", "bad request",
	    "nothing in that slot", "it failed" };

	seq = (seq + 1) & 0xFF;
	req[0] = seq;
	req[1] = op;
	req_n = n;
	card_wr(STAT, 2);
	__asm("SEP #$20", "LDX #0",
	    "@cc_out", "LDA req,X", "STAL $E0C0B1", "INX",
	    "CPX req_n", "BCC @cc_out", "REP #$20");
	card_wr(STAT, 1);
	while ((s = card_rd(STAT)) & 0x20)
		yield();
	if (s & 0x10) {
		fprintf(stderr, "cardcrypt: no good answer from the card\n");
		return -1;
	}
	__asm("SEP #$20", "LDX #0",
	    "@cc_in", "LDAL $E0C0B5", "BPL @cc_end",
	    "LDAL $E0C0B1", "STA ans,X", "INX", "CPX #2048", "BCC @cc_in",
	    "@cc_end", "REP #$20", "STX ans_n");
	if (ans_n < 2 || ans[0] != seq) {
		fprintf(stderr, "cardcrypt: an answer to something else\n");
		return -1;
	}
	if (ans[1] != 0) {
		fprintf(stderr, "cardcrypt: op %02x: %s\n", op,
		    ans[1] < 5 ? why[ans[1]] : "?");
		return -1;
	}
	return ans_n - 2;
}

char *made;				/* a file not finished */
int locked;

/* Every way out but a kill -9. */
void quit(status)
int status;
{
	if (made != 0)
		unlink(made);
	if (locked)
		card_unlock(LOCK);
	exit(status);
}

void onsig(sig)
int sig;
{
	if (made != 0)
		unlink(made);
	card_unlock(LOCK);
	_exit(1);
}

/* The far end keeps a key and a hash between one request and the next, so
 * the whole run has it alone. */
int ready()
{
	int n;

	if (card_here() < 0) {
		fprintf(stderr, "cardcrypt: no A2FPGA card console here\n");
		return -1;
	}
	if (!(card_get(0x11) & 0x20)) {
		fprintf(stderr, "cardcrypt: the card's firmware is too old\n");
		return -1;
	}
	card_rd(STAT);			/* prime the microcontroller presence bit */
	if (!(card_rd(STAT) & 0x40)) {
		fprintf(stderr, "cardcrypt: nothing answers on the card's serial pins\n");
		fprintf(stderr, "(run cardmcud on a computer at the card's USB port)\n");
		return -1;
	}
	for (n = 0; card_lock(LOCK) < 0; n++) {
		if (n == 0)
			fprintf(stderr, "cardcrypt: waiting for another to finish (%s)\n", LOCK);
		sleep(1);
	}
	locked = 1;
	signal(SIGINT, onsig);
	signal(SIGTERM, onsig);
	signal(SIGHUP, onsig);
	signal(SIGQUIT, onsig);
	return 0;
}

int hash_start(slot, alg)
int slot, alg;
{
	req[2] = slot;
	req[3] = alg;
	return ask(OP_START, 4);
}

int hash_data(slot, p, n)
int slot, n;
unsigned char *p;
{
	req[2] = slot;
	memcpy(req + 3, p, n);
	return ask(OP_DATA, n + 3);
}

int hash_end(slot)
int slot;
{
	req[2] = slot;
	return ask(OP_END, 3);
}

void hex(p, n)
unsigned char *p;
int n;
{
	while (n-- > 0)
		printf("%02x", *p++);
}

/* ---- files ---- */

unsigned char buf[MAXDATA];

int sum(alg, name)
int alg;
char *name;
{
	int fd, n;

	fd = 0;
	if (strcmp(name, "-") != 0 && (fd = open(name, O_RDONLY, 0)) < 0) {
		perror(name);
		return 1;
	}
	if (hash_start(0, alg) < 0)
		return 1;
	while ((n = read(fd, buf, MAXDATA)) > 0)
		if (hash_data(0, buf, n) < 0)
			return 1;
	if (n < 0) {
		perror(name);
		return 1;
	}
	close(fd);
	if ((n = hash_end(0)) < 0)
		return 1;
	hex(ans + 2, n);
	printf("  %s\n", name);
	return 0;
}

unsigned char key[64];			/* 32 bytes to encrypt, 32 to sign */

/* A passphrase from the terminal, into req at p; its length, or -1. */
int passphrase(prompt, p)
char *prompt;
unsigned char *p;
{
	char *line;
	int n;

	line = getpass(prompt);
	if ((n = strlen(line)) == 0) {
		fprintf(stderr, "cardcrypt: no passphrase\n");
		return -1;
	}
	memcpy(p, line, n);
	memset(line, 0, n);
	return n;
}

int makekeys(head, again)
unsigned char *head;			/* the file's: rounds at 8, salt at 12 */
int again;
{
	static unsigned char twice[130];
	int n;

	req[2] = SHA256;
	memcpy(req + 3, head + 8, 4);
	req[7] = 64;
	req[8] = 16;
	memcpy(req + 9, head + 12, 16);
	if ((n = passphrase("Passphrase: ", req + 25)) < 0)
		return -1;
	if (again && (passphrase("Again: ", twice) != n || memcmp(twice, req + 25, n) != 0)) {
		fprintf(stderr, "cardcrypt: they differ\n");
		return -1;
	}
	if (ask(OP_PBKDF2, 25 + n) != 64)
		return -1;
	memcpy(key, ans + 2, 64);
	memset(req + 25, 0, n);
	req[2] = 0;
	req[3] = 32;
	memcpy(req + 4, key, 32);
	return ask(OP_KEY, 36);
}

/* HMAC, whose message may be any length: slot 1 hashes the key and it. */
int mac_start()
{
	unsigned char pad[64];
	int n;

	for (n = 0; n < 64; n++)
		pad[n] = (n < 32 ? key[32 + n] : 0) ^ 0x36;
	if (hash_start(1, SHA256) < 0)
		return -1;
	return hash_data(1, pad, 64);
}

int mac_end(tag)
unsigned char *tag;
{
	int n;

	if (hash_end(1) != 32)
		return -1;
	req[2] = SHA256;
	for (n = 0; n < 64; n++)
		req[3 + n] = (n < 32 ? key[32 + n] : 0) ^ 0x5C;
	memcpy(req + 67, ans + 2, 32);
	if (ask(OP_HASH, 99) != 32)
		return -1;
	memcpy(tag, ans + 2, 32);
	return 0;
}

/* buf through AES-CTR, the counter carried on. */
int ctr(iv, n)
unsigned char *iv;
int n;
{
	req[2] = 0;
	req[3] = AES_CTR;
	memcpy(req + 4, iv, 16);
	memcpy(req + 20, buf, n);
	if (ask(OP_AES, 20 + n) != 16 + n)
		return -1;
	memcpy(iv, ans + 2, 16);
	memcpy(buf, ans + 18, n);
	return 0;
}

/* As much as there is, up to n: a pipe gives less at a time, and the counter
 * would pass over the rest of a block. */
int fill(fd, n)
int fd, n;
{
	int got, k;

	for (got = 0; got < n; got += k) {
		if ((k = read(fd, buf + got, n - got)) < 0)
			return -1;
		if (k == 0)
			break;
	}
	return got;
}

int fail(name)
char *name;
{
	perror(name);
	return 1;
}

int encrypt(in, out)
char *in, *out;
{
	unsigned char head[HEAD], iv[16], tag[32];
	int from, to, n;

	if ((from = open(in, O_RDONLY, 0)) < 0)
		return fail(in);
	memcpy(head, "FGXCRYPT", 8);
	*(long *)(head + 8) = ROUNDS;
	req[2] = 32;
	req[3] = 0;
	if (ask(OP_RANDOM, 4) != 32)
		return 1;
	memcpy(head + 12, ans + 2, 32);
	memcpy(iv, head + 28, 16);
	if (makekeys(head, 1) < 0)
		return 1;
	if ((to = open(out, O_WRONLY | O_CREAT | O_EXCL, 0600)) < 0)
		return fail(out);
	made = out;
	errno = ENOSPC;				/* for a write that stops short */
	if (write(to, head, HEAD) != HEAD)
		return fail(out);
	if (mac_start() < 0 || hash_data(1, head, HEAD) < 0)
		return 1;
	do {					/* a short one is the last */
		if ((n = fill(from, MAXDATA)) <= 0)
			break;
		if (ctr(iv, n) < 0 || hash_data(1, buf, n) < 0)
			return 1;
		errno = ENOSPC;
		if (write(to, buf, n) != n)
			return fail(out);
	} while (n == MAXDATA);
	if (n < 0)
		return fail(in);
	if (mac_end(tag) < 0)
		return 1;
	errno = ENOSPC;
	if (write(to, tag, 32) != 32 || close(to) < 0)
		return fail(out);
	made = 0;
	return 0;
}

int decrypt(in, out)
char *in, *out;
{
	unsigned char head[HEAD], tag[32], good[32];
	long size, left;
	int from, to, n, bad;

	if ((from = open(in, O_RDONLY, 0)) < 0)
		return fail(in);
	size = lseek(from, 0L, 2) - HEAD - 32;
	lseek(from, 0L, 0);
	if (size < 0 || read(from, head, HEAD) != HEAD || memcmp(head, "FGXCRYPT", 8) != 0) {
		fprintf(stderr, "cardcrypt: %s: not a cardcrypt file\n", in);
		return 1;
	}
	if (*(unsigned long *)(head + 8) > MAXROUNDS) {
		fprintf(stderr, "cardcrypt: %s: damaged\n", in);
		return 1;
	}
	if (makekeys(head, 0) < 0)
		return 1;
	/* The whole file is checked before a byte of it is believed. */
	if (mac_start() < 0 || hash_data(1, head, HEAD) < 0)
		return 1;
	for (left = size; left > 0; left -= n) {
		n = left > MAXDATA ? MAXDATA : (int)left;
		if (read(from, buf, n) != n)
			return fail(in);
		if (hash_data(1, buf, n) < 0)
			return 1;
	}
	if (read(from, tag, 32) != 32)
		return fail(in);
	if (mac_end(good) < 0)
		return 1;
	bad = 0;
	for (n = 0; n < 32; n++)
		bad |= tag[n] ^ good[n];
	if (bad) {
		fprintf(stderr, "cardcrypt: %s: wrong passphrase, or the file was changed\n", in);
		return 1;
	}
	if ((to = open(out, O_WRONLY | O_CREAT | O_EXCL, 0600)) < 0)
		return fail(out);
	made = out;
	lseek(from, (long)HEAD, 0);
	for (left = size; left > 0; left -= n) {
		n = left > MAXDATA ? MAXDATA : (int)left;
		if (read(from, buf, n) != n)
			return fail(in);
		if (ctr(head + 28, n) < 0)
			return 1;
		errno = ENOSPC;
		if (write(to, buf, n) != n)
			return fail(out);
	}
	if (close(to) < 0)
		return fail(out);
	made = 0;
	return 0;
}

/* ---- published vectors ---- */

/* The bytes a string of hex gives, at p; how many. */
int unhex(p, s)
unsigned char *p;
char *s;
{
	int n, c, v;

	v = 0;
	for (n = 0; (c = *s++) != 0; n++) {
		v = v << 4 | (c <= '9' ? c - '0' : c - 'a' + 10);
		if (n & 1)
			p[n >> 1] = v;
	}
	return n >> 1;
}

struct vector {
	char *what;
	int op;
	char *args;			/* hex, all of them */
	char *want;
} vectors[] = {
	{ "SHA-1 (FIPS 180-4)", OP_HASH, "01616263",
	  "a9993e364706816aba3e25717850c26c9cd0d89d" },
	{ "SHA-256 (FIPS 180-4)", OP_HASH, "02616263",
	  "ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad" },
	{ "SHA-512 (FIPS 180-4)", OP_HASH, "03616263",
	  "ddaf35a193617abacc417349ae20413112e6fa4e89a97ea20a9eeee64b55d39a2192992a274fc1a836ba3c23a3feebbd454d4423643ce80e2a9ac94fa54ca49f" },
	{ "HMAC-SHA-256 (RFC 4231)", OP_HMAC,
	  "02044a6566657768617420646f2079612077616e7420666f72206e6f7468696e673f",
	  "5bdcc146bf60754e6a042426089575c75a003f089d2739839dec58b964ec3843" },
	{ "PBKDF2, 4,096 rounds (RFC 6070)", OP_PBKDF2,
	  "0100100000140473616c7470617373776f7264",
	  "4b007901b765489abead49d926f721d065a429c1" },
	{ "X25519 (RFC 7748)", OP_X25519,
	  "a546e36bf0527c9d3b16154b82465edd62144c0ac1fc5a18506a2244ba449ac4e6db6867583030db3594c1a424b15f7c726624ec26b3353b10a903a6d0ab1c4c",
	  "c3da55379de9c6908e94ea4df28d084f32eccf03491c71f754b4075577a28552" },
	{ 0, 0, 0, 0 }
};

int verify(what, want, n)
char *what, *want;
int n;
{
	int ok;

	ok = n == unhex(buf, want) && memcmp(buf, ans + 2, n) == 0;
	printf("%-34s %s\n", what, ok ? "ok" : "WRONG");
	return !ok;
}

int test()
{
	struct vector *v;
	int bad, n;

	if ((n = ask(OP_INFO, 2)) < 1)
		return 1;
	ans[2 + n] = 0;
	printf("far end: %s, protocol %d\n", ans + 3, ans[2]);
	bad = 0;
	for (v = vectors; v->what != 0; v++)
		bad |= verify(v->what, v->want, ask(v->op, 2 + unhex(req + 2, v->args)));
	ask(OP_KEY, 2 + unhex(req + 2,
	    "0020000102030405060708090a0b0c0d0e0f101112131415161718191a1b1c1d1e1f"));
	n = ask(OP_AES, 2 + unhex(req + 2,
	    "00000000000000000000000000000000000000112233445566778899aabbccddeeff"));
	memcpy(ans + 2, ans + 18, 16);		/* after the IV */
	bad |= verify("AES-256 (FIPS 197)", "8ea2b7ca516745bfeafc49904b496089", n - 16);
	return bad;
}

/* ---- this machine's own SHA-256, to set beside it ---- */

unsigned long k[64] = {
	0x428a2f98L, 0x71374491L, 0xb5c0fbcfL, 0xe9b5dba5L, 0x3956c25bL, 0x59f111f1L, 0x923f82a4L, 0xab1c5ed5L,
	0xd807aa98L, 0x12835b01L, 0x243185beL, 0x550c7dc3L, 0x72be5d74L, 0x80deb1feL, 0x9bdc06a7L, 0xc19bf174L,
	0xe49b69c1L, 0xefbe4786L, 0x0fc19dc6L, 0x240ca1ccL, 0x2de92c6fL, 0x4a7484aaL, 0x5cb0a9dcL, 0x76f988daL,
	0x983e5152L, 0xa831c66dL, 0xb00327c8L, 0xbf597fc7L, 0xc6e00bf3L, 0xd5a79147L, 0x06ca6351L, 0x14292967L,
	0x27b70a85L, 0x2e1b2138L, 0x4d2c6dfcL, 0x53380d13L, 0x650a7354L, 0x766a0abbL, 0x81c2c92eL, 0x92722c85L,
	0xa2bfe8a1L, 0xa81a664bL, 0xc24b8b70L, 0xc76c51a3L, 0xd192e819L, 0xd6990624L, 0xf40e3585L, 0x106aa070L,
	0x19a4c116L, 0x1e376c08L, 0x2748774cL, 0x34b0bcb5L, 0x391c0cb3L, 0x4ed8aa4aL, 0x5b9cca4fL, 0x682e6ff3L,
	0x748f82eeL, 0x78a5636fL, 0x84c87814L, 0x8cc70208L, 0x90befffaL, 0xa4506cebL, 0xbef9a3f7L, 0xc67178f2L
};
unsigned long h[8], w[64];

#define ROR(x, n)	((x) >> (n) | (x) << (32 - (n)))

void block(p)
unsigned char *p;
{
	unsigned long a, b, c, d, e, f, g, i, t1, t2;
	int n;

	for (n = 0; n < 16; n++, p += 4)
		w[n] = (unsigned long)p[0] << 24 | (unsigned long)p[1] << 16 |
		    (unsigned)p[2] << 8 | p[3];
	for (; n < 64; n++) {
		t1 = w[n - 2];
		t2 = w[n - 15];
		w[n] = (ROR(t1, 17) ^ ROR(t1, 19) ^ t1 >> 10) + w[n - 7] +
		    (ROR(t2, 7) ^ ROR(t2, 18) ^ t2 >> 3) + w[n - 16];
	}
	a = h[0]; b = h[1]; c = h[2]; d = h[3];
	e = h[4]; f = h[5]; g = h[6]; i = h[7];
	for (n = 0; n < 64; n++) {
		t1 = i + (ROR(e, 6) ^ ROR(e, 11) ^ ROR(e, 25)) +
		    ((e & f) ^ (~e & g)) + k[n] + w[n];
		t2 = (ROR(a, 2) ^ ROR(a, 13) ^ ROR(a, 22)) +
		    ((a & b) ^ (a & c) ^ (b & c));
		i = g; g = f; f = e; e = d + t1;
		d = c; c = b; b = a; a = t1 + t2;
	}
	h[0] += a; h[1] += b; h[2] += c; h[3] += d;
	h[4] += e; h[5] += f; h[6] += g; h[7] += i;
}

/* Tenths of a KB a second. */
long rate(bytes, t)
long bytes, t;
{
	return bytes * 60 * 10 / 1024 / (t > 0 ? t : 1);
}

void row(what, r)
char *what;
long r;
{
	printf("%-34s %5ld.%ld KB/s\n", what, r / 10, r % 10);
}

int timing()
{
	static unsigned long first[8] = { 0x6a09e667L, 0xbb67ae85L, 0x3c6ef372L,
	    0xa54ff53aL, 0x510e527fL, 0x9b05688cL, 0x1f83d9abL, 0x5be0cd19L };
	long t, mine, card;
	int n, i;

	for (n = 0; n < MAXDATA; n++)
		buf[n] = n;
	/* 1,024 bytes here, the padding's block after them; the same there. */
	for (n = 0; n < 8; n++)
		h[n] = first[n];
	t = ticks();
	for (n = 0; n < 16; n++)
		block(buf + n * 64);
	mine = rate(1024L, ticks() - t);
	memset(buf + 1024, 0, 64);
	buf[1024] = 0x80;
	buf[1086] = 0x20;
	block(buf + 1024);
	req[2] = SHA256;
	for (n = 0; n < 1024; n++)
		req[3 + n] = n;
	if (ask(OP_HASH, 1027) != 32)
		return 1;
	for (n = 0; n < 8; n++)
		for (i = 0; i < 4; i++)
			if (ans[2 + n * 4 + i] != (unsigned char)(h[n] >> (24 - 8 * i))) {
				printf("the two digests differ\n");
				return 1;
			}
	row("SHA-256 here, in C", mine);
	for (n = 0; n < MAXDATA; n++)
		buf[n] = n;
	t = ticks();
	if (hash_start(0, SHA256) < 0)
		return 1;
	for (n = 0; n < 50; n++)
		if (hash_data(0, buf, MAXDATA) < 0)
			return 1;
	if (hash_end(0) < 0)
		return 1;
	card = rate(50L * MAXDATA, ticks() - t);
	row("SHA-256 on the card", card);
	printf("%-34s %5ld times\n", "", card / (mine > 0 ? mine : 1));
	memset(key, 1, 16);
	req[2] = 0;
	req[3] = 32;
	memset(req + 4, 7, 32);
	if (ask(OP_KEY, 36) < 0)
		return 1;
	t = ticks();
	for (n = 0; n < 50; n++)
		if (ctr(key, MAXDATA) < 0)
			return 1;
	row("AES-256-CTR on the card", rate(50L * MAXDATA, ticks() - t));
	t = ticks();
	for (n = 0; n < 10; n++)
		if (ask(OP_X25519, 2 + unhex(req + 2, vectors[5].args)) < 0)
			return 1;
	printf("%-34s %5ld ms\n", "X25519 on the card", (ticks() - t) * 10 / 6);
	return 0;
}

int main(argc, argv)
int argc;
char **argv;
{
	int n, r;

	if (argc == 1) {
		if (ready() < 0)
			return 1;
		quit(test());
	}
	for (n = SHA1; n <= SHA512; n++)
		if (strcmp(argv[1], algs[n]) == 0) {
			if (ready() < 0)
				return 1;
			if (argc == 2)
				quit(sum(n, "-"));
			r = 0;
			for (argv += 2; *argv != 0; argv++)
				r |= sum(n, *argv);
			quit(r);
		}
	if (argc == 4 && strcmp(argv[1], "encrypt") == 0)
		quit(ready() < 0 ? 1 : encrypt(argv[2], argv[3]));
	if (argc == 4 && strcmp(argv[1], "decrypt") == 0)
		quit(ready() < 0 ? 1 : decrypt(argv[2], argv[3]));
	if (argc == 2 && strcmp(argv[1], "time") == 0)
		quit(ready() < 0 ? 1 : timing());
	if (argc == 3 && strcmp(argv[1], "random") == 0 &&
	    (n = atoi(argv[2])) > 0 && n <= 2046) {
		req[2] = n;
		req[3] = n >> 8;
		if (ready() < 0)
			return 1;
		if (ask(OP_RANDOM, 4) != n)
			quit(1);
		hex(ans + 2, n);
		printf("\n");
		quit(0);
	}
	fprintf(stderr, "usage: cardcrypt\n"
	    "       cardcrypt sha1 | sha256 | sha512 [file ...]\n"
	    "       cardcrypt encrypt | decrypt in out\n"
	    "       cardcrypt random bytes\n"
	    "       cardcrypt time\n");
	return 1;
}
