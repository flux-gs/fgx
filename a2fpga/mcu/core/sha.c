/*
 * sha.c -- SHA-1, SHA-256, SHA-512, HMAC and PBKDF2.  See sha.h.
 * SPDX-License-Identifier: MIT
 */
#include <string.h>

#include "sha.h"

/*
 * SHA-512's constants.  SHA-256's are the top halves of the first 64 and 8:
 * both are the fractions of the same primes' cube and square roots.
 */
static const uint64_t K512[80] = {
        0x428a2f98d728ae22ULL, 0x7137449123ef65cdULL, 0xb5c0fbcfec4d3b2fULL,
        0xe9b5dba58189dbbcULL, 0x3956c25bf348b538ULL, 0x59f111f1b605d019ULL,
        0x923f82a4af194f9bULL, 0xab1c5ed5da6d8118ULL, 0xd807aa98a3030242ULL,
        0x12835b0145706fbeULL, 0x243185be4ee4b28cULL, 0x550c7dc3d5ffb4e2ULL,
        0x72be5d74f27b896fULL, 0x80deb1fe3b1696b1ULL, 0x9bdc06a725c71235ULL,
        0xc19bf174cf692694ULL, 0xe49b69c19ef14ad2ULL, 0xefbe4786384f25e3ULL,
        0x0fc19dc68b8cd5b5ULL, 0x240ca1cc77ac9c65ULL, 0x2de92c6f592b0275ULL,
        0x4a7484aa6ea6e483ULL, 0x5cb0a9dcbd41fbd4ULL, 0x76f988da831153b5ULL,
        0x983e5152ee66dfabULL, 0xa831c66d2db43210ULL, 0xb00327c898fb213fULL,
        0xbf597fc7beef0ee4ULL, 0xc6e00bf33da88fc2ULL, 0xd5a79147930aa725ULL,
        0x06ca6351e003826fULL, 0x142929670a0e6e70ULL, 0x27b70a8546d22ffcULL,
        0x2e1b21385c26c926ULL, 0x4d2c6dfc5ac42aedULL, 0x53380d139d95b3dfULL,
        0x650a73548baf63deULL, 0x766a0abb3c77b2a8ULL, 0x81c2c92e47edaee6ULL,
        0x92722c851482353bULL, 0xa2bfe8a14cf10364ULL, 0xa81a664bbc423001ULL,
        0xc24b8b70d0f89791ULL, 0xc76c51a30654be30ULL, 0xd192e819d6ef5218ULL,
        0xd69906245565a910ULL, 0xf40e35855771202aULL, 0x106aa07032bbd1b8ULL,
        0x19a4c116b8d2d0c8ULL, 0x1e376c085141ab53ULL, 0x2748774cdf8eeb99ULL,
        0x34b0bcb5e19b48a8ULL, 0x391c0cb3c5c95a63ULL, 0x4ed8aa4ae3418acbULL,
        0x5b9cca4f7763e373ULL, 0x682e6ff3d6b2b8a3ULL, 0x748f82ee5defb2fcULL,
        0x78a5636f43172f60ULL, 0x84c87814a1f0ab72ULL, 0x8cc702081a6439ecULL,
        0x90befffa23631e28ULL, 0xa4506cebde82bde9ULL, 0xbef9a3f7b2c67915ULL,
        0xc67178f2e372532bULL, 0xca273eceea26619cULL, 0xd186b8c721c0c207ULL,
        0xeada7dd6cde0eb1eULL, 0xf57d4f7fee6ed178ULL, 0x06f067aa72176fbaULL,
        0x0a637dc5a2c898a6ULL, 0x113f9804bef90daeULL, 0x1b710b35131c471bULL,
        0x28db77f523047d84ULL, 0x32caab7b40c72493ULL, 0x3c9ebe0a15c9bebcULL,
        0x431d67c49c100d4cULL, 0x4cc5d4becb3e42b6ULL, 0x597f299cfc657e2aULL,
        0x5fcb6fab3ad6faecULL, 0x6c44198c4a475817ULL,
};

static const uint64_t H[8] = {
        0x6a09e667f3bcc908ULL, 0xbb67ae8584caa73bULL, 0x3c6ef372fe94f82bULL,
        0xa54ff53a5f1d36f1ULL, 0x510e527fade682d1ULL, 0x9b05688c2b3e6c1fULL,
        0x1f83d9abfb41bd6bULL, 0x5be0cd19137e2179ULL,
};

static uint32_t
ror32(uint32_t x, int n)
{
        return x >> n | x << (32 - n);
}

static uint64_t
ror64(uint64_t x, int n)
{
        return x >> n | x << (64 - n);
}

static uint32_t
get32(const uint8_t *p)
{
        return (uint32_t)p[0] << 24 | (uint32_t)p[1] << 16 |
            (uint32_t)p[2] << 8 | p[3];
}

static void
put32(uint8_t *p, uint32_t x)
{
        p[0] = (uint8_t)(x >> 24);
        p[1] = (uint8_t)(x >> 16);
        p[2] = (uint8_t)(x >> 8);
        p[3] = (uint8_t)x;
}

static void
sha1_block(uint32_t *h, const uint8_t *p)
{
        uint32_t w[16], a = h[0], b = h[1], c = h[2], d = h[3], e = h[4];
        uint32_t f, k, t;
        int i;

        for (i = 0; i < 80; i++) {
                if (i < 16)
                        w[i] = get32(p + 4 * i);
                else
                        w[i & 15] = ror32(w[(i - 3) & 15] ^ w[(i - 8) & 15] ^
                            w[(i - 14) & 15] ^ w[i & 15], 31);
                if (i < 20) {
                        f = d ^ (b & (c ^ d));
                        k = 0x5a827999;
                } else if (i < 40) {
                        f = b ^ c ^ d;
                        k = 0x6ed9eba1;
                } else if (i < 60) {
                        f = (b & c) | (d & (b | c));
                        k = 0x8f1bbcdc;
                } else {
                        f = b ^ c ^ d;
                        k = 0xca62c1d6;
                }
                t = ror32(a, 27) + f + e + k + w[i & 15];
                e = d;
                d = c;
                c = ror32(b, 2);
                b = a;
                a = t;
        }
        h[0] += a;
        h[1] += b;
        h[2] += c;
        h[3] += d;
        h[4] += e;
}

static void
sha256_block(uint32_t *h, const uint8_t *p)
{
        uint32_t w[16], s[8], x, y, t;
        int i;

        memcpy(s, h, sizeof s);
        for (i = 0; i < 64; i++) {
                if (i < 16)
                        w[i] = get32(p + 4 * i);
                else {
                        x = w[(i - 15) & 15];
                        y = w[(i - 2) & 15];
                        w[i & 15] += w[(i - 7) & 15] +
                            (ror32(x, 7) ^ ror32(x, 18) ^ x >> 3) +
                            (ror32(y, 17) ^ ror32(y, 19) ^ y >> 10);
                }
                t = s[7] + (ror32(s[4], 6) ^ ror32(s[4], 11) ^ ror32(s[4], 25)) +
                    (s[6] ^ (s[4] & (s[5] ^ s[6]))) +
                    (uint32_t)(K512[i] >> 32) + w[i & 15];
                x = (ror32(s[0], 2) ^ ror32(s[0], 13) ^ ror32(s[0], 22)) +
                    ((s[0] & s[1]) | (s[2] & (s[0] | s[1])));
                s[7] = s[6];
                s[6] = s[5];
                s[5] = s[4];
                s[4] = s[3] + t;
                s[3] = s[2];
                s[2] = s[1];
                s[1] = s[0];
                s[0] = t + x;
        }
        for (i = 0; i < 8; i++)
                h[i] += s[i];
}

static void
sha512_block(uint64_t *h, const uint8_t *p)
{
        uint64_t w[16], s[8], x, y, t;
        int i;

        memcpy(s, h, sizeof s);
        for (i = 0; i < 80; i++) {
                if (i < 16)
                        w[i] = (uint64_t)get32(p + 8 * i) << 32 |
                            get32(p + 8 * i + 4);
                else {
                        x = w[(i - 15) & 15];
                        y = w[(i - 2) & 15];
                        w[i & 15] += w[(i - 7) & 15] +
                            (ror64(x, 1) ^ ror64(x, 8) ^ x >> 7) +
                            (ror64(y, 19) ^ ror64(y, 61) ^ y >> 6);
                }
                t = s[7] + (ror64(s[4], 14) ^ ror64(s[4], 18) ^ ror64(s[4], 41)) +
                    (s[6] ^ (s[4] & (s[5] ^ s[6]))) + K512[i] + w[i & 15];
                x = (ror64(s[0], 28) ^ ror64(s[0], 34) ^ ror64(s[0], 39)) +
                    ((s[0] & s[1]) | (s[2] & (s[0] | s[1])));
                s[7] = s[6];
                s[6] = s[5];
                s[5] = s[4];
                s[4] = s[3] + t;
                s[3] = s[2];
                s[2] = s[1];
                s[1] = s[0];
                s[0] = t + x;
        }
        for (i = 0; i < 8; i++)
                h[i] += s[i];
}

size_t
sha_size(int alg)
{
        return alg == SHA_1 ? 20 : alg == SHA_256 ? 32 : alg == SHA_512 ? 64 : 0;
}

size_t
sha_block(int alg)
{
        return alg == SHA_512 ? 128 : 64;
}

static void
compress(struct sha *s, const uint8_t *p)
{
        if (s->alg == SHA_1)
                sha1_block(s->h.w, p);
        else if (s->alg == SHA_256)
                sha256_block(s->h.w, p);
        else
                sha512_block(s->h.d, p);
}

void
sha_init(struct sha *s, int alg)
{
        static const uint32_t h1[5] = {
                0x67452301, 0xefcdab89, 0x98badcfe, 0x10325476, 0xc3d2e1f0
        };
        int i;

        memset(s, 0, sizeof *s);
        s->alg = alg;
        if (alg == SHA_1)
                memcpy(s->h.w, h1, sizeof h1);
        else if (alg == SHA_256)
                for (i = 0; i < 8; i++)
                        s->h.w[i] = (uint32_t)(H[i] >> 32);
        else
                memcpy(s->h.d, H, sizeof H);
}

void
sha_update(struct sha *s, const uint8_t *p, size_t n)
{
        size_t block = sha_block(s->alg);
        size_t fill = (size_t)(s->len & (block - 1));
        size_t k;

        s->len += n;
        while (n > 0) {
                if (fill == 0 && n >= block) {
                        compress(s, p);
                        p += block;
                        n -= block;
                        continue;
                }
                k = block - fill;
                if (k > n)
                        k = n;
                memcpy(s->buf + fill, p, k);
                fill += k;
                p += k;
                n -= k;
                if (fill == block) {
                        compress(s, s->buf);
                        fill = 0;
                }
        }
}

static void
put_words(const struct sha *s, uint8_t *p)
{
        size_t size = sha_size(s->alg), i;

        for (i = 0; i < size; i += 4)
                put32(p + i, s->alg != SHA_512 ? s->h.w[i / 4] :
                    (uint32_t)(s->h.d[i / 8] >> (i & 4 ? 0 : 32)));
}

size_t
sha_save(const struct sha *s, uint8_t *state)
{
        size_t size = sha_size(s->alg), i;
        size_t held = (size_t)(s->len & (sha_block(s->alg) - 1));

        put_words(s, state);
        for (i = 0; i < 8; i++)
                state[size + i] = (uint8_t)(s->len >> 8 * i);
        memcpy(state + size + 8, s->buf, held);
        return size + 8 + held;
}

size_t
sha_load(struct sha *s, int alg, const uint8_t *state, size_t n)
{
        size_t size = sha_size(alg), held, i;

        if (n < size + 8)
                return 0;
        memset(s, 0, sizeof *s);
        s->alg = alg;
        for (i = 0; i < size; i += 4) {
                if (alg != SHA_512)
                        s->h.w[i / 4] = get32(state + i);
                else
                        s->h.d[i / 8] = s->h.d[i / 8] << 32 | get32(state + i);
        }
        for (i = 0; i < 8; i++)
                s->len |= (uint64_t)state[size + i] << 8 * i;
        held = (size_t)(s->len & (sha_block(alg) - 1));
        if (n < size + 8 + held)
                return 0;
        memcpy(s->buf, state + size + 8, held);
        return size + 8 + held;
}

void
sha_final(struct sha *s, uint8_t *digest)
{
        size_t block = sha_block(s->alg);
        size_t fill = (size_t)(s->len & (block - 1));

        s->buf[fill++] = 0x80;
        if (fill > block - block / 8) {         /* no room for the length */
                memset(s->buf + fill, 0, block - fill);
                compress(s, s->buf);
                fill = 0;
        }
        memset(s->buf + fill, 0, block - fill);
        put32(s->buf + block - 8, (uint32_t)(s->len >> 29));
        put32(s->buf + block - 4, (uint32_t)(s->len << 3));
        compress(s, s->buf);
        put_words(s, digest);
}

/* Hash the two padded keys once; each MAC then starts from copies. */
static void
hmac_key(int alg, const uint8_t *key, size_t keylen, struct sha *in,
    struct sha *out)
{
        uint8_t pad[SHA_MAXBLOCK];
        size_t block = sha_block(alg), i;

        memset(pad, 0, sizeof pad);
        if (keylen > block) {
                sha_init(in, alg);
                sha_update(in, key, keylen);
                sha_final(in, pad);
        } else if (keylen > 0)
                memcpy(pad, key, keylen);
        for (i = 0; i < block; i++)
                pad[i] ^= 0x36;
        sha_init(in, alg);
        sha_update(in, pad, block);
        for (i = 0; i < block; i++)
                pad[i] ^= 0x36 ^ 0x5c;
        sha_init(out, alg);
        sha_update(out, pad, block);
}

/* Finish: in has taken the message, out is as hmac_key left it. */
static void
hmac_end(struct sha *in, const struct sha *out, uint8_t *tag)
{
        struct sha o = *out;

        sha_final(in, tag);
        sha_update(&o, tag, sha_size(o.alg));
        sha_final(&o, tag);
}

void
sha_hmac(int alg, const uint8_t *key, size_t keylen, const uint8_t *msg,
    size_t msglen, uint8_t *tag)
{
        struct sha in, out;

        hmac_key(alg, key, keylen, &in, &out);
        sha_update(&in, msg, msglen);
        hmac_end(&in, &out, tag);
}

void
sha_hmac_init(struct sha *in, int alg, const uint8_t *key, size_t keylen)
{
        struct sha out;

        hmac_key(alg, key, keylen, in, &out);
}

void
sha_hmac_final(struct sha *in, const uint8_t *key, size_t keylen, uint8_t *tag)
{
        struct sha unused, out;

        hmac_key(in->alg, key, keylen, &unused, &out);
        hmac_end(in, &out, tag);
}

void
sha_stretch(int alg, uint32_t rounds, const uint8_t *pass, size_t passlen,
    uint8_t *u, uint8_t *t)
{
        struct sha in, o, s;
        size_t size = sha_size(alg), i;

        hmac_key(alg, pass, passlen, &in, &o);
        while (rounds-- > 0) {
                s = in;
                sha_update(&s, u, size);
                hmac_end(&s, &o, u);
                for (i = 0; i < size; i++)
                        t[i] ^= u[i];
        }
}

void
sha_pbkdf2(int alg, uint32_t rounds, const uint8_t *pass, size_t passlen,
    const uint8_t *salt, size_t saltlen, uint8_t *out, size_t outlen)
{
        struct sha in, o, s;
        uint8_t u[SHA_MAXDIGEST], t[SHA_MAXDIGEST], be[4];
        size_t size = sha_size(alg), i, n;
        uint32_t block, r;

        hmac_key(alg, pass, passlen, &in, &o);
        for (block = 1; outlen > 0; block++) {
                s = in;
                sha_update(&s, salt, saltlen);
                put32(be, block);
                sha_update(&s, be, sizeof be);
                hmac_end(&s, &o, u);
                memcpy(t, u, size);
                for (r = 1; r < rounds; r++) {
                        s = in;
                        sha_update(&s, u, size);
                        hmac_end(&s, &o, u);
                        for (i = 0; i < size; i++)
                                t[i] ^= u[i];
                }
                n = outlen < size ? outlen : size;
                memcpy(out, t, n);
                out += n;
                outlen -= n;
        }
}
