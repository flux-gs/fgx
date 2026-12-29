/*
 * cardmcu.c -- do one request from the card.  See cardmcu.h.
 * SPDX-License-Identifier: MIT
 */
#include <string.h>

#include "cardmcu.h"
#include "monocypher.h"
#include "monocypher-ed25519.h"
#include "seal.h"
#include "update.h"

void
cardmcu_init(struct cardmcu *c, const char *name, cardmcu_random_fn *random,
    void *ctx, uint32_t max_rounds)
{
        memset(c, 0, sizeof *c);
        c->name = name;
        c->random = random;
        c->ctx = ctx;
        c->max_rounds = max_rounds;
}

/*
 * X25519 (RFC 7748).  -1 if the result is all zeros (6.1 there), which only a
 * point of small order gives.
 */
static int
dh(uint8_t out[32], const uint8_t scalar[32], const uint8_t point[32])
{
        uint8_t any = 0;
        int i;

        crypto_x25519(out, scalar, point);
        for (i = 0; i < 32; i++)
                any |= out[i];
        return any == 0 ? -1 : 0;
}

/*
 * The arguments are p[0..n-1], the answer's data goes to out[0..max-1], and its
 * length to *len.  Returns the status.
 */
static int
run(struct cardmcu *c, int op, const uint8_t *p, size_t n, uint8_t *out,
    size_t max, size_t *len)
{
        struct sha s;
        size_t size, k;
        uint32_t rounds, blocks;

        switch (op) {
        case CARDMCU_PING:
                if (n > max)
                        return CARDMCU_EFAIL;
                memcpy(out, p, n);
                *len = n;
                return CARDMCU_OK;

        case CARDMCU_INFO:
                if (n != 0)
                        return CARDMCU_EARGS;
                k = strlen(c->name);
                if (k + 1 > max)
                        return CARDMCU_EFAIL;
                out[0] = CARDMCU_PROTOCOL;
                memcpy(out + 1, c->name, k);
                *len = k + 1;
                return CARDMCU_OK;

        case CARDMCU_RANDOM:                    /* count (2) */
                if (n != 2)
                        return CARDMCU_EARGS;
                k = p[0] | (size_t)p[1] << 8;
                if (k > CARDMCU_MAXPAYLOAD - 2)
                        return CARDMCU_EARGS;
                if (k > max || c->random == NULL ||
                    (k > 0 && c->random(c->ctx, out, k) != 0))
                        return CARDMCU_EFAIL;
                *len = k;
                return CARDMCU_OK;

        case CARDMCU_HASH_START:                /* slot, alg */
                if (n != 2)
                        return CARDMCU_EARGS;
                if (p[0] >= CARDMCU_SLOTS)
                        return CARDMCU_ESLOT;
                if (sha_size(p[1]) == 0)
                        return CARDMCU_EARGS;
                sha_init(&c->hash[p[0]], p[1]);
                return CARDMCU_OK;

        case CARDMCU_HASH_DATA:                 /* slot, bytes */
        case CARDMCU_HASH_END:                  /* slot */
                if (n < 1 || (op == CARDMCU_HASH_END && n != 1))
                        return CARDMCU_EARGS;
                if (p[0] >= CARDMCU_SLOTS || c->hash[p[0]].alg == 0)
                        return CARDMCU_ESLOT;
                if (op == CARDMCU_HASH_DATA) {
                        sha_update(&c->hash[p[0]], p + 1, n - 1);
                        return CARDMCU_OK;
                }
                size = sha_size(c->hash[p[0]].alg);
                if (size > max)
                        return CARDMCU_EFAIL;
                sha_final(&c->hash[p[0]], out);
                memset(&c->hash[p[0]], 0, sizeof c->hash[0]);
                *len = size;
                return CARDMCU_OK;

        case CARDMCU_HASH:                      /* alg, bytes */
                if (n < 1 || (size = sha_size(p[0])) == 0)
                        return CARDMCU_EARGS;
                if (size > max)
                        return CARDMCU_EFAIL;
                sha_init(&s, p[0]);
                sha_update(&s, p + 1, n - 1);
                sha_final(&s, out);
                *len = size;
                return CARDMCU_OK;

        case CARDMCU_HMAC:                      /* alg, keylen, key, bytes */
                if (n < 2 || (size = sha_size(p[0])) == 0 ||
                    n - 2 < (k = p[1]))
                        return CARDMCU_EARGS;
                if (size > max)
                        return CARDMCU_EFAIL;
                sha_hmac(p[0], p + 2, k, p + 2 + k, n - 2 - k, out);
                *len = size;
                return CARDMCU_OK;

        case CARDMCU_AES_KEY:                   /* slot, keylen, key */
                if (n < 2 || n - 2 != p[1])
                        return CARDMCU_EARGS;
                if (p[0] >= CARDMCU_SLOTS)
                        return CARDMCU_ESLOT;
                if (aes_key(&c->key[p[0]], p + 2, n - 2) != 0)
                        return CARDMCU_EARGS;
                return CARDMCU_OK;

        case CARDMCU_AES:                       /* slot, mode, iv (16), bytes */
                if (n < 18)
                        return CARDMCU_EARGS;
                if (p[0] >= CARDMCU_SLOTS || c->key[p[0]].rounds == 0)
                        return CARDMCU_ESLOT;
                if (n - 2 > max)
                        return CARDMCU_EFAIL;
                memcpy(out, p + 2, 16);
                if (aes_crypt(&c->key[p[0]], p[1], out, p + 18, out + 16,
                    n - 18) != 0)
                        return CARDMCU_EARGS;
                *len = n - 2;
                return CARDMCU_OK;

        case CARDMCU_PBKDF2:    /* alg, rounds (4), outlen, saltlen, salt, pass */
                if (n < 7 || (size = sha_size(p[0])) == 0 ||
                    n - 7 < (k = p[6]))
                        return CARDMCU_EARGS;
                rounds = p[1] | (uint32_t)p[2] << 8 | (uint32_t)p[3] << 16 |
                    (uint32_t)p[4] << 24;
                if (rounds == 0 || p[5] == 0)
                        return CARDMCU_EARGS;
                blocks = (uint32_t)((p[5] + size - 1) / size);
                if (p[0] == SHA_512)
                        blocks *= 3;
                if (p[5] > max ||
                    (c->max_rounds != 0 && rounds > c->max_rounds / blocks))
                        return CARDMCU_EFAIL;
                sha_pbkdf2(p[0], rounds, p + 7 + k, n - 7 - k, p + 7, k, out,
                    p[5]);
                *len = p[5];
                return CARDMCU_OK;

        case CARDMCU_X25519:                    /* scalar (32), point (32) */
                if (n != 64)
                        return CARDMCU_EARGS;
                if (max < 32 || dh(out, p, p + 32) != 0)
                        return CARDMCU_EFAIL;
                *len = 32;
                return CARDMCU_OK;
        }
        return CARDMCU_EOP;
}

/* Bit by bit: 2 KB is a third of a millisecond on the BL616. */
uint16_t
cardmcu_check(uint16_t crc, const uint8_t *p, size_t n)
{
        uint32_t c = crc;
        int i;

        while (n-- > 0) {
                c ^= *p++;
                for (i = 0; i < 8; i++)
                        c = c >> 1 ^ (0xa001 & (0 - (c & 1)));
        }
        return (uint16_t)c;
}

/* What run2() can do besides hashing and encrypting, a bit each. */
#define ABLE            0x001f  /* DH, EDPUB, EDSIGN, EDCHECK, STRETCH */
#define ABLE_UPDATE     0x0020  /* with c->up */
#define ABLE_PHYS       0x0040  /* with c->phys */
#define ABLE_MP3        0x0080  /* with c->mp3 */
#define ABLE2_RADIO     1       /* of the second byte */
#define ABLE2_USB       2       /* with c->usb */
#define ABLE2_TLS       4       /* with c->tls */

/* As run(), for protocol 2.  Nothing here may take a quarter of a second. */
static int
run2(struct cardmcu *c, int op, const uint8_t *p, size_t n, uint8_t *out,
    size_t max, size_t *len)
{
        uint8_t seed[32], key[64], pub[32];
        struct sha s;
        uint32_t rounds;
        size_t size, k;
        int flags;

        switch (op) {
        case CARDMCU_ECHO:
                if (n > max)
                        return CARDMCU_EFAIL;
                memcpy(out, p, n);
                *len = n;
                return CARDMCU_OK;

        case CARDMCU_ABOUT:
                if (n != 0)
                        return CARDMCU_EARGS;
                k = strlen(c->name);
                if (k + 3 > max)
                        return CARDMCU_EFAIL;
                out[0] = CARDMCU_PROTOCOL;
                out[1] = ABLE | (c->up != NULL ? ABLE_UPDATE : 0) |
                    (c->phys != NULL ? ABLE_PHYS : 0) |
                    (c->mp3 != NULL ? ABLE_MP3 : 0);
                out[2] = (c->radio != NULL ? ABLE2_RADIO : 0) |
                    (c->usb != NULL ? ABLE2_USB : 0) |
                    (c->tls != NULL ? ABLE2_TLS : 0);
                memcpy(out + 3, c->name, k);
                *len = k + 3;
                return CARDMCU_OK;

        case CARDMCU_RAND:                      /* count (2) */
                if (n != 2)
                        return CARDMCU_EARGS;
                k = p[0] | (size_t)p[1] << 8;
                if (k > CARDMCU_MAXRAND)
                        return CARDMCU_EARGS;
                if (k > max || c->random == NULL ||
                    (k > 0 && c->random(c->ctx, out, k) != 0))
                        return CARDMCU_EFAIL;
                *len = k;
                return CARDMCU_OK;

        case CARDMCU_DIGEST:            /* alg, flags, [state,] bytes */
                if (n < 2 || (size = sha_size(p[0])) == 0 ||
                    (flags = p[1]) & ~(CARDMCU_FIRST | CARDMCU_LAST))
                        return CARDMCU_EARGS;
                if (flags & CARDMCU_FIRST) {
                        sha_init(&s, p[0]);
                        k = 2;
                } else {
                        k = sha_load(&s, p[0], p + 2, n - 2);
                        if (k == 0 || s.len % 128 != 0)
                                return CARDMCU_EARGS;
                        k += 2;
                }
                if (!(flags & CARDMCU_LAST) && (n - k) % 128 != 0)
                        return CARDMCU_EARGS;
                if (size + (flags & CARDMCU_LAST ? 0 : 8) > max)
                        return CARDMCU_EFAIL;
                sha_update(&s, p + k, n - k);
                if (flags & CARDMCU_LAST) {
                        sha_final(&s, out);
                        *len = size;
                } else
                        *len = sha_save(&s, out);
                return CARDMCU_OK;

        case CARDMCU_SEAL:
        case CARDMCU_OPEN:
                return seal_run(op == CARDMCU_OPEN, p, n, out, max, len);

        case CARDMCU_STRETCH:   /* alg, flags, rounds (2), passlen, pass, ... */
                if (n < 5 || (p[0] != SHA_1 && p[0] != SHA_256) ||
                    p[1] > CARDMCU_FIRST || n - 5 < (k = p[4]))
                        return CARDMCU_EARGS;
                size = sha_size(p[0]);
                rounds = p[2] | (uint32_t)p[3] << 8;
                if (rounds == 0 || rounds > CARDMCU_ROUNDS)
                        return CARDMCU_EARGS;
                if (2 * size > max)
                        return CARDMCU_EFAIL;
                if (p[1] & CARDMCU_FIRST) {     /* index (4), salt */
                        if (n - 5 - k < 4)
                                return CARDMCU_EARGS;
                        sha_hmac_init(&s, p[0], p + 5, k);
                        sha_update(&s, p + 9 + k, n - 9 - k);
                        sha_update(&s, p + 5 + k, 4);
                        sha_hmac_final(&s, p + 5, k, out);
                        memcpy(out + size, out, size);
                        rounds--;
                } else {                        /* U, T */
                        if (n - 5 - k != 2 * size)
                                return CARDMCU_EARGS;
                        memcpy(out, p + 5 + k, 2 * size);
                }
                sha_stretch(p[0], rounds, p + 5, k, out, out + size);
                *len = 2 * size;
                return CARDMCU_OK;

        case CARDMCU_DH:                        /* scalar (32), point (32) */
                if (n != 64)
                        return CARDMCU_EARGS;
                if (max < 32 || dh(out, p, p + 32) != 0)
                        return CARDMCU_EFAIL;
                *len = 32;
                return CARDMCU_OK;

        case CARDMCU_EDPUB:                     /* seed (32) */
        case CARDMCU_EDSIGN:                    /* seed (32), message */
                if (n < 32 || (op == CARDMCU_EDPUB && n != 32) ||
                    n > 32 + CARDMCU_MAXSIGN)
                        return CARDMCU_EARGS;
                k = op == CARDMCU_EDPUB ? 32 : 64;
                if (k > max)
                        return CARDMCU_EFAIL;
                memcpy(seed, p, 32);            /* it is wiped */
                crypto_ed25519_key_pair(key, pub, seed);
                if (op == CARDMCU_EDPUB)
                        memcpy(out, pub, 32);
                else
                        crypto_ed25519_sign(out, key, p + 32, n - 32);
                *len = k;
                return CARDMCU_OK;

        case CARDMCU_EDCHECK:           /* key (32), signature (64), message */
                if (n < 96)
                        return CARDMCU_EARGS;
                return crypto_ed25519_check(p + 32, p, p + 96, n - 96) == 0 ?
                    CARDMCU_OK : CARDMCU_EMAC;
        }
        if (c->phys != NULL && op >= 0xa0 && op <= 0xaf)
                return c->phys(op, p, n, out, max, len);
        if (c->usb != NULL && op >= 0xba && op <= 0xbf)
                return c->usb(op, p, n, out, max, len);
        if (c->radio != NULL && op >= 0xb8 && op <= 0xbf)
                return c->radio(op, p, n, out, max, len);
        if (c->tls != NULL && op >= 0xb4 && op <= 0xb7)
                return c->tls(op, p, n, out, max, len);
        if (c->mp3 != NULL && op >= 0xb0 && op <= 0xbf)
                return c->mp3(op, p, n, out, max, len);
        if (c->up != NULL && op >= CARDMCU_UPINFO)
                return update_request(c->up, op, p, n, out, max, len);
        return CARDMCU_EOP;
}

/* A request with a check, and an answer with one that follows from it. */
static size_t
request2(struct cardmcu *c, const uint8_t *req, size_t reqlen, uint8_t *resp,
    size_t respmax)
{
        size_t len = 0;
        uint16_t check;

        if (reqlen < 4 || respmax < 4)
                return 0;
        check = cardmcu_check(0xffff, req, reqlen - 2);
        if (req[reqlen - 2] != (check & 0xff) || req[reqlen - 1] != check >> 8)
                return 0;
        resp[0] = req[0];
        resp[1] = (uint8_t)run2(c, req[1], req + 2, reqlen - 4, resp + 2,
            respmax - 4, &len);
        check = cardmcu_check(check, resp, len + 2);
        resp[len + 2] = (uint8_t)check;
        resp[len + 3] = (uint8_t)(check >> 8);
        return len + 4;
}

size_t
cardmcu_request(struct cardmcu *c, const uint8_t *req, size_t reqlen,
    uint8_t *resp, size_t respmax)
{
        size_t len = 0;
        int status = CARDMCU_EARGS;

        if (reqlen < 1 || respmax < 2)
                return 0;
        if (respmax > CARDMCU_MAXPAYLOAD)
                respmax = CARDMCU_MAXPAYLOAD;
        if (reqlen >= 2 && req[1] & 0x80)
                return request2(c, req, reqlen, resp, respmax);
        if (reqlen >= 2)
                status = run(c, req[1], req + 2, reqlen - 2, resp + 2,
                    respmax - 2, &len);
        resp[0] = req[0];
        resp[1] = (uint8_t)status;
        return len + 2;
}
