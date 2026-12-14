/*
 * sha.h -- SHA-1, SHA-256, SHA-512, HMAC and PBKDF2.
 *
 * Written from FIPS 180-4, RFC 2104 and RFC 8018 for FGX's A2FPGA card.
 * SPDX-License-Identifier: MIT
 *
 * No branch or index depends on the data hashed or on a key, only on lengths
 * and round counts.  Working copies on the stack are not wiped.
 */
#ifndef CARDMCU_SHA_H
#define CARDMCU_SHA_H

#include <stddef.h>
#include <stdint.h>

#ifdef __cplusplus
extern "C" {
#endif

#define SHA_1           1       /* these are the link protocol's numbers */
#define SHA_256         2
#define SHA_512         3

#define SHA_MAXDIGEST   64
#define SHA_MAXBLOCK    128

struct sha {
        int alg;                /* 0: not started */
        uint64_t len;           /* bytes so far */
        union {
                uint32_t w[8];  /* SHA-1, SHA-256 */
                uint64_t d[8];  /* SHA-512 */
        } h;
        uint8_t buf[SHA_MAXBLOCK];
};

size_t sha_size(int alg);       /* digest bytes, or 0 if there is no such alg */
size_t sha_block(int alg);      /* block bytes; alg must be good */

/* alg must be good in all of these: test it with sha_size() first. */
void sha_init(struct sha *s, int alg);
void sha_update(struct sha *s, const uint8_t *p, size_t n);
void sha_final(struct sha *s, uint8_t *digest);

/*
 * A hash part way, as bytes: the words high byte first, the count of bytes low
 * byte first (8), and what is held of a block that is not full.  sha_save()
 * returns how many it wrote, SHA_MAXSTATE at most; sha_load() how many it used,
 * or 0 if there are too few.  No state is refused for what it says.
 */
#define SHA_MAXSTATE    (SHA_MAXDIGEST + 8 + SHA_MAXBLOCK - 1)
size_t sha_save(const struct sha *s, uint8_t *state);
size_t sha_load(struct sha *s, int alg, const uint8_t *state, size_t n);

void sha_hmac(int alg, const uint8_t *key, size_t keylen,
    const uint8_t *msg, size_t msglen, uint8_t *tag);

/* The same in pieces: start, sha_update() with the message, finish. */
void sha_hmac_init(struct sha *in, int alg, const uint8_t *key, size_t keylen);
void sha_hmac_final(struct sha *in, const uint8_t *key, size_t keylen,
    uint8_t *tag);

/* rounds more of one block of PBKDF2: u the last round's, t the sum so far. */
void sha_stretch(int alg, uint32_t rounds, const uint8_t *pass, size_t passlen,
    uint8_t *u, uint8_t *t);

void sha_pbkdf2(int alg, uint32_t rounds, const uint8_t *pass, size_t passlen,
    const uint8_t *salt, size_t saltlen, uint8_t *out, size_t outlen);

#ifdef __cplusplus
}
#endif
#endif
