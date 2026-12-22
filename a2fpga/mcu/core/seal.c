/*
 * seal.c -- a cipher and a MAC over one piece of a message.  See seal.h.
 * SPDX-License-Identifier: MIT
 */
#include <string.h>

#include "aes.h"
#include "cardmcu.h"
#include "monocypher.h"
#include "seal.h"
#include "sha.h"

/* 0 if they are the same, found out in the same time either way. */
static int
differ(const uint8_t *a, const uint8_t *b, size_t n)
{
        uint8_t x = 0;

        while (n-- > 0)
                x |= *a++ ^ *b++;
        return x != 0;
}

/*
 * What Poly1305 has so far is the h in Monocypher's context, which is no part of
 * its promised interface: look again here before changing its version.
 */
#define POLY_STATE      20

/* ChaCha20 from byte pos of block 1 on. */
static void
stream(const uint8_t *key, const uint8_t *nonce, uint64_t pos, const uint8_t *in,
    uint8_t *out, size_t n)
{
        uint8_t block[64];
        size_t skip = (size_t)(pos % 64), i;

        pos = 1 + pos / 64;
        if (skip > 0) {
                crypto_chacha20_djb(block, NULL, 64, key, nonce, pos++);
                for (i = 0; n > 0 && skip + i < 64; i++, n--)
                        *out++ = *in++ ^ block[skip + i];
        }
        crypto_chacha20_djb(out, in, n, key, nonce, pos);
}

/*
 * chacha20-poly1305@openssh.com.  key is the packet's (32) and its length's
 * (32); iv the sequence number, high byte first (8), and how far into the
 * packet this piece is, low byte first (8).  The MAC is over the packet as it
 * travels, length and all.  p is [state,] [tag,] data, as in seal_run().
 */
static int
chacha(int open, int length, int first, int last, const uint8_t *iv,
    const uint8_t *key, const uint8_t *p, size_t n, uint8_t *out, size_t max,
    size_t *len)
{
        crypto_poly1305_ctx poly;
        const uint8_t *state = p, *tag;
        uint8_t once[32], made[16];
        uint64_t at = 0;
        size_t extra, i;

        for (i = 0; i < 8; i++)
                at |= (uint64_t)iv[8 + i] << 8 * i;
        if (at % 128 != 0 || (at == 0) != first)
                return CARDMCU_EARGS;
        if (length) {
                if (!first || !last || n != 4)
                        return CARDMCU_EARGS;
                if (max < 20)
                        return CARDMCU_EFAIL;
                memcpy(out, iv, 16);
                crypto_chacha20_djb(out + 16, p, 4, key + 32, iv, 0);
                *len = 20;
                return CARDMCU_OK;
        }
        if (!first) {
                if (n < POLY_STATE)
                        return CARDMCU_EARGS;
                p += POLY_STATE, n -= POLY_STATE;
        }
        tag = p;
        if (open && last) {
                if (n < 16)
                        return CARDMCU_EARGS;
                p += 16, n -= 16;
        }
        if ((first && last && n < 4) || (!last && (n == 0 || n % 128 != 0)))
                return CARDMCU_EARGS;
        extra = !last ? POLY_STATE : open ? 0 : 16;
        if (16 + extra + n > max)
                return CARDMCU_EFAIL;

        crypto_chacha20_djb(once, NULL, 32, key, iv, 0);
        crypto_poly1305_init(&poly, once);
        for (i = 0; !first && i < POLY_STATE; i++)
                poly.h[i / 4] = poly.h[i / 4] >> 8 | (uint32_t)state[i] << 24;

        memcpy(out, iv, 8);
        for (i = 0; i < 8; i++)
                out[8 + i] = (uint8_t)((at + n) >> 8 * i);
        out += 16;
        if (open)
                crypto_poly1305_update(&poly, p, n);
        if (first) {
                crypto_chacha20_djb(out + extra, p, 4, key + 32, iv, 0);
                stream(key, iv, 0, p + 4, out + extra + 4, n - 4);
        } else
                stream(key, iv, at - 4, p, out + extra, n);
        if (!open)
                crypto_poly1305_update(&poly, out + extra, n);
        if (!last) {
                for (i = 0; i < POLY_STATE; i++)
                        out[i] = (uint8_t)(poly.h[i / 4] >> 8 * (i % 4));
        } else {
                crypto_poly1305_final(&poly, made);
                if (!open)
                        memcpy(out, made, 16);
                else if (differ(made, tag, 16))
                        return CARDMCU_EMAC;
        }
        *len = 16 + extra + n;
        return CARDMCU_OK;
}

/*
 * As many whole packets of that cipher as p[0..n-1] begins with, opened where they
 * are: each keeps its length, now plain, and its tag.  What is behind them comes
 * back as it was.  iv is the first one's sequence number (8) and 0 (8); the one in
 * the answer, the next one's (8), the bytes opened (2), 0 (2), and the size of the
 * packet behind them (4), both low byte first: 0 if its length is not all here or
 * it has a wrong tag.  That size was got with this key, so it means nothing if the
 * packets opened have changed the key.  A wrong tag on the first is an error.
 */
static int
packets(const uint8_t *iv, const uint8_t *key, const uint8_t *p, size_t n,
    uint8_t *out, size_t max, size_t *len)
{
        crypto_poly1305_ctx poly;
        uint8_t nonce[8], once[32], made[16], head[4];
        uint32_t seq, size, need = 0;
        size_t at, i;

        for (i = 8; i < 16; i++)
                if (iv[i] != 0)
                        return CARDMCU_EARGS;
        if (n < 4)
                return CARDMCU_EARGS;
        if (16 + n > max)
                return CARDMCU_EFAIL;
        memcpy(nonce, iv, 8);
        memcpy(out + 16, p, n);
        for (at = 0; n - at >= 4; at += 4 + size + 16) {
                crypto_chacha20_djb(head, p + at, 4, key + 32, nonce, 0);
                size = (uint32_t)head[0] << 24 | (uint32_t)head[1] << 16 |
                    (uint32_t)head[2] << 8 | head[3];
                if (n - at < 20 || size > n - at - 20) {
                        need = size > 0xffffffff - 20 ? 0xffffffff : size + 20;
                        break;
                }
                crypto_chacha20_djb(once, NULL, 32, key, nonce, 0);
                crypto_poly1305_init(&poly, once);
                crypto_poly1305_update(&poly, p + at, 4 + size);
                crypto_poly1305_final(&poly, made);
                if (differ(made, p + at + 4 + size, 16)) {
                        if (at == 0)
                                return CARDMCU_EMAC;
                        break;
                }
                memcpy(out + 16 + at, head, 4);
                stream(key, nonce, 0, p + at + 4, out + 16 + at + 4, size);
                seq = ((uint32_t)nonce[4] << 24 | (uint32_t)nonce[5] << 16 |
                    (uint32_t)nonce[6] << 8 | nonce[7]) + 1;
                for (i = 0; i < 4; i++)
                        nonce[4 + i] = (uint8_t)(seq >> (24 - 8 * i));
        }
        memcpy(out, nonce, 8);
        out[8] = (uint8_t)at;
        out[9] = (uint8_t)(at >> 8);
        out[10] = out[11] = 0;
        for (i = 0; i < 4; i++)
                out[12 + i] = (uint8_t)(need >> 8 * i);
        *len = 16 + n;
        return CARDMCU_OK;
}

/*
 * cipher, mac, flags, taglen, ckeylen, mkeylen, prelen; iv (16), cipher key, MAC
 * key, pre, [MAC state,] [tag,] data.  The answer: iv, [MAC state or tag,] data.
 */
int
seal_run(int open, const uint8_t *p, size_t n, uint8_t *out, size_t max,
    size_t *len)
{
        const uint8_t *ckey, *mkey, *pre, *tag = NULL, *plain;
        uint8_t made[SHA_MAXDIGEST];
        struct aes a;
        struct sha s;
        size_t ckeylen, mkeylen, prelen, taglen, extra = 0, k;
        int cipher, mac, first, last;

        if (n < 7 + 16)
                return CARDMCU_EARGS;
        cipher = p[0], mac = p[1];
        first = p[2] & CARDMCU_FIRST, last = p[2] & CARDMCU_LAST;
        taglen = p[3], ckeylen = p[4], mkeylen = p[5], prelen = p[6];

        if (cipher == SEAL_CHACHA_PACKETS) {
                if (!open || p[2] != (CARDMCU_FIRST | CARDMCU_LAST) ||
                    ckeylen != 64 || mac + taglen + mkeylen + prelen != 0 ||
                    n < 23 + 64)
                        return CARDMCU_EARGS;
                return packets(p + 7, p + 23, p + 87, n - 87, out, max, len);
        }
        if (cipher == SEAL_CHACHA || cipher == SEAL_CHACHA_LENGTH) {
                if (p[2] & ~(CARDMCU_FIRST | CARDMCU_LAST) || ckeylen != 64 ||
                    mkeylen + prelen != 0 || n < 23 + 64 ||
                    mac != (cipher == SEAL_CHACHA ? SEAL_POLY1305 : 0) ||
                    taglen != (cipher == SEAL_CHACHA ? 16 : 0))
                        return CARDMCU_EARGS;
                return chacha(open, cipher == SEAL_CHACHA_LENGTH, first != 0,
                    last != 0, p + 7, p + 23, p + 87, n - 87, out, max, len);
        }
        if (p[2] & ~(CARDMCU_FIRST | CARDMCU_LAST) || cipher > SEAL_AES_CTS ||
            mac > SHA_512 || mkeylen > SEAL_MAXMACKEY || prelen > SEAL_MAXPRE ||
            (prelen > 0 && !first))
                return CARDMCU_EARGS;
        if (mac == 0 ? cipher == 0 || taglen + mkeylen + prelen != 0 :
            taglen == 0 || taglen > sha_size(mac))
                return CARDMCU_EARGS;
        if (cipher == 0 ? ckeylen != 0 :
            ckeylen != 16 && ckeylen != 24 && ckeylen != 32)
                return CARDMCU_EARGS;
        if (n - 23 < ckeylen + mkeylen + prelen)
                return CARDMCU_EARGS;
        if (max < 16)
                return CARDMCU_EFAIL;
        memcpy(out, p + 7, 16);
        ckey = p + 23;
        mkey = ckey + ckeylen;
        pre = mkey + mkeylen;
        n -= 23 + ckeylen + mkeylen + prelen;
        p = pre + prelen;

        if (mac != 0 && first) {
                sha_hmac_init(&s, mac, mkey, mkeylen);
                sha_update(&s, pre, prelen);
        } else if (mac != 0) {
                if ((k = sha_load(&s, mac, p, n)) == 0)
                        return CARDMCU_EARGS;
                p += k, n -= k;
        }
        if (mac != 0 && open && last) {
                if (n < taglen)
                        return CARDMCU_EARGS;
                tag = p;
                p += taglen, n -= taglen;
        }
        if (!last && n % 128 != 0)
                return CARDMCU_EARGS;
        if (cipher == SEAL_AES_CTS && last && n < (first ? 16 : 17))
                return CARDMCU_EARGS;

        /* Where the data goes, behind a state or a tag, and whether it can. */
        if (mac != 0 && !last)
                extra = sha_size(mac) + 8 +
                    (size_t)((s.len + n) & (sha_block(mac) - 1));
        else if (mac != 0 && !open)
                extra = taglen;
        if (16 + extra + (cipher != 0 ? n : 0) > max)
                return CARDMCU_EFAIL;
        *len = 16 + extra;

        plain = p;
        if (cipher != 0) {
                aes_key(&a, ckey, ckeylen);
                if (cipher == SEAL_AES_CTR)
                        aes_crypt(&a, AES_CTR, out, p, out + *len, n);
                else if (last)
                        aes_cts(&a, open, out, p, out + *len, n);
                else
                        aes_crypt(&a, open ? AES_CBC_DEC : AES_CBC_ENC, out, p,
                            out + *len, n);
                if (open)
                        plain = out + *len;
                *len += n;
        }
        if (mac == 0)
                return CARDMCU_OK;
        sha_update(&s, plain, n);
        if (!last) {
                sha_save(&s, out + 16);
                return CARDMCU_OK;
        }
        sha_hmac_final(&s, mkey, mkeylen, made);
        if (!open)
                memcpy(out + 16, made, taglen);
        else if (differ(made, tag, taglen)) {
                *len = 0;
                return CARDMCU_EMAC;
        }
        return CARDMCU_OK;
}
