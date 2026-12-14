/*
 * test_two.c -- the requests of protocol 2: published vectors, the same work cut
 * up in different ways, bad requests, and random ones.
 * SPDX-License-Identifier: MIT
 */
#include "helpers.h"
#include "aes.h"
#include "seal.h"
#include "sha.h"
#include "vectors.h"

/* Good requests as they went out, to spoil later. */
#define KEPT    256
static struct { uint8_t b[CARDMCU_MAXPAYLOAD]; size_t n; } kept[KEPT];
static int nkept;

/* Put the check on req. */
static void
sign_off(void)
{
        uint16_t c = cardmcu_check(0xffff, req, reqlen);

        byte(c & 0xff), byte(c >> 8);
}

/*
 * Send req with its check, twice: the answers must be the same, but for random
 * numbers, and their checks must follow from the request's.  The answer's is
 * taken off.  Returns the status.
 */
static int
two(void)
{
        static uint8_t first[CARDMCU_MAXPAYLOAD];
        size_t n, plain = reqlen;
        uint16_t c;
        int status;

        sign_off();
        c = cardmcu_check(0xffff, req, plain);
        status = send();
        n = resplen;
        memcpy(first, resp, n);
        CHECK(cardmcu_check(c, resp, n) == 0);
        CHECK(cardmcu_check((uint16_t)(c ^ 1), resp, n) != 0);
        CHECK(send() == status && resplen == n);
        CHECK(req[1] == CARDMCU_RAND || memcmp(first, resp, n) == 0);
        if (status == 0) {
                if (nkept < KEPT || rnd() % 16 == 0) {
                        int k = nkept < KEPT ? nkept++ : (int)(rnd() % KEPT);

                        memcpy(kept[k].b, req, reqlen);
                        kept[k].n = plain;
                }
        }
        reqlen = plain;
        resplen -= 2;
        return status;
}

/* Once, when there are too many to ask twice. */
static int
one(void)
{
        size_t plain = reqlen;
        int status;

        sign_off();
        status = send();
        reqlen = plain;
        resplen -= 2;
        return status;
}

#define IS(want) CHECK(two() == 0 && answer(want))
#define BAD(code, status, args) do { op(code); hex(args); \
        CHECK(two() == (status)); } while (0)

static void
test_envelope(void)
{
        uint8_t *out = (uint8_t *)malloc(CARDMCU_MAXPAYLOAD);
        size_t i, n;

        CHECK(cardmcu_check(0xffff, (const uint8_t *)"123456789", 9) == 0x4b37);
        op(CARDMCU_ECHO), bytes("hello", 5);
        IS("68656c6c6f");
        op(CARDMCU_ECHO);
        IS("");
        op(CARDMCU_ECHO);
        while (reqlen < CARDMCU_MAXPAYLOAD - 2)
                byte((int)(rnd() & 255));
        CHECK(two() == 0 && resplen == CARDMCU_MAXPAYLOAD - 2 &&
            !memcmp(resp + 2, req + 2, resplen - 2));
        op(CARDMCU_ABOUT);
        IS("02 1f00 74657374");
        op(CARDMCU_INFO);                       /* for good, and with no check */
        CHECK(send() == 0 && answer("02 74657374"));
        op(CARDMCU_RAND), hex("0001");
        CHECK(two() == 0 && resplen == 2 + 256);
        op(CARDMCU_RAND), hex("0000");
        CHECK(two() == 0 && resplen == 2);
        mcu.random = broken_random;
        BAD(CARDMCU_RAND, CARDMCU_EFAIL, "0800");
        mcu.random = NULL;
        BAD(CARDMCU_RAND, CARDMCU_EFAIL, "0800");
        mcu.random = counter_random;
        BAD(CARDMCU_RAND, CARDMCU_EARGS, "0101");
        BAD(CARDMCU_RAND, CARDMCU_EARGS, "01");
        BAD(CARDMCU_RAND, CARDMCU_EARGS, "010000");
        BAD(CARDMCU_ABOUT, CARDMCU_EARGS, "00");
        BAD(0xff, CARDMCU_EOP, "");
        BAD(0x8f, CARDMCU_EOP, "00");

        /* One bit wrong anywhere: no answer.  But with the op's top bit off it
         * is an old request, and those have no check. */
        op(CARDMCU_ECHO), bytes("hello", 5), sign_off();
        n = reqlen;
        for (i = 0; i < 8 * n; i++) {
                if (i == 15)
                        continue;
                req[i / 8] ^= (uint8_t)(1 << i % 8);
                CHECK(cardmcu_request(&mcu, req, n, out, CARDMCU_MAXPAYLOAD) == 0);
                req[i / 8] ^= (uint8_t)(1 << i % 8);
        }
        CHECK(cardmcu_request(&mcu, req, n, out, CARDMCU_MAXPAYLOAD) == n);
        for (i = 0; i < n; i++)                 /* cut short */
                CHECK(i == 1 ||
                    cardmcu_request(&mcu, req, i, out, CARDMCU_MAXPAYLOAD) == 0);
        /* Room for less than the answer: a failure, and it is checked too. */
        for (i = 0; i < n; i++) {
                size_t k = cardmcu_request(&mcu, req, n, out, i);

                CHECK(i < 4 ? k == 0 : k == 4 && out[1] == CARDMCU_EFAIL);
        }
        free(out);
}

static void
test_curves(void)
{
        size_t i, j, n;

        op(CARDMCU_DH);                         /* RFC 7748, 6.1 */
        hex("77076d0a7318a57d3c16c17251b26645df4c2f87ebc0992ab177fba51db92c2a");
        hex("de9edb7d7b7dc1b4d35b61c2ece435373f8343c85b78674dadfc7e146f882b4f");
        IS("4a5d9d5ba4ce2de1728e3bf480350f25e07e21c947d19e3376f09b3c1e161742");
        op(CARDMCU_DH);
        hex("5dab087e624a8a4b79e17f8b83800ee66f3bb1292618b6fd1c2f8b27ff88e0eb");
        hex("8520f0098930a754748b7ddcb43ef75a0dbf3a0d26381af4eba4a98eaa9b4e6a");
        IS("4a5d9d5ba4ce2de1728e3bf480350f25e07e21c947d19e3376f09b3c1e161742");
        op(CARDMCU_DH);
        for (i = 0; i < 64; i++)
                byte(i < 32);                   /* to the point 0 */
        CHECK(two() == CARDMCU_EFAIL);
        BAD(CARDMCU_DH, CARDMCU_EARGS, "00");

        for (i = 0; i < sizeof ed25519_v / sizeof ed25519_v[0]; i++) {
                op(CARDMCU_EDPUB), hex(ed25519_v[i].seed);
                IS(ed25519_v[i].pub);
                op(CARDMCU_EDSIGN), hex(ed25519_v[i].seed), hex(ed25519_v[i].msg);
                IS(ed25519_v[i].sig);
                op(CARDMCU_EDCHECK), hex(ed25519_v[i].pub);
                hex(ed25519_v[i].sig), n = hex(ed25519_v[i].msg);
                IS("");
                for (j = 2; j < 98 + n; j += 1 + n / 8) {       /* key, sig, msg */
                        req[j] ^= 4;
                        CHECK(two() == CARDMCU_EMAC);
                        req[j] ^= 4;
                }
        }
        op(CARDMCU_EDPUB), hex("00");
        CHECK(two() == CARDMCU_EARGS);
        op(CARDMCU_EDPUB), hex(ed25519_v[0].seed), byte(0);
        CHECK(two() == CARDMCU_EARGS);
        op(CARDMCU_EDSIGN), reqlen += 31;
        CHECK(two() == CARDMCU_EARGS);
        op(CARDMCU_EDCHECK), reqlen += 95;
        CHECK(two() == CARDMCU_EARGS);
        /* The longest message that can be signed is the longest to check. */
        op(CARDMCU_EDSIGN), reqlen += 32 + 1948;
        CHECK(two() == 0 && resplen == 66);
        op(CARDMCU_EDSIGN), reqlen += 32 + 1949;
        CHECK(two() == CARDMCU_EARGS);
}

/* n bytes hashed by DIGEST, piece bytes at a time; the last may be shorter. */
static int
digest(int alg, const uint8_t *msg, size_t n, size_t piece, uint8_t *out)
{
        uint8_t state[72];
        size_t size = sha_size(alg), at = 0, k;
        int last;

        do {
                last = n - at <= piece;
                k = last ? n - at : piece;
                op(CARDMCU_DIGEST), byte(alg);
                byte((at == 0 ? CARDMCU_FIRST : 0) | (last ? CARDMCU_LAST : 0));
                if (at > 0)
                        bytes(state, size + 8);
                bytes(msg + at, k);
                if (two() != 0 || resplen != 2 + size + (last ? 0 : 8))
                        return -1;
                memcpy(last ? out : state, resp + 2, resplen - 2);
                at += k;
        } while (!last);
        return 0;
}

static void
test_digest(void)
{
        static const size_t lens[] = { 0, 1, 127, 128, 129, 1920, 5000 };
        static uint8_t msg[5000];
        uint8_t want[SHA_MAXDIGEST], got[SHA_MAXDIGEST];
        struct sha s;
        size_t i, j;
        int alg;

        for (i = 0; i < sizeof msg; i++)
                msg[i] = (uint8_t)rnd();
        op(CARDMCU_DIGEST), hex("02 03 616263");                /* FIPS 180-4 */
        IS("ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad");
        for (alg = 1; alg <= 3; alg++)
                for (i = 0; i < sizeof lens / sizeof lens[0]; i++) {
                        sha_init(&s, alg);
                        sha_update(&s, msg, lens[i]);
                        sha_final(&s, want);
                        for (j = 128; j <= 1920; j += 1792 / 2) {
                                memset(got, 0, sizeof got);
                                CHECK(digest(alg, msg, lens[i], j, got) == 0);
                                CHECK(!memcmp(got, want, sha_size(alg)));
                        }
                }
        BAD(CARDMCU_DIGEST, CARDMCU_EARGS, "");
        BAD(CARDMCU_DIGEST, CARDMCU_EARGS, "01");
        BAD(CARDMCU_DIGEST, CARDMCU_EARGS, "00 03");
        BAD(CARDMCU_DIGEST, CARDMCU_EARGS, "04 03");
        BAD(CARDMCU_DIGEST, CARDMCU_EARGS, "01 04");
        BAD(CARDMCU_DIGEST, CARDMCU_EARGS, "01 07");
        op(CARDMCU_DIGEST), hex("01 01"), bytes(msg, 100);      /* not 128 */
        CHECK(two() == CARDMCU_EARGS);
        op(CARDMCU_DIGEST), hex("01 02"), bytes(msg, 20), hex("80 00000000000000");
        CHECK(two() == 0 && resplen == 22);     /* any state will do ... */
        reqlen--;
        CHECK(two() == CARDMCU_EARGS);          /* ... that is whole ... */
        op(CARDMCU_DIGEST), hex("01 02"), bytes(msg, 20), hex("40 00000000000000");
        CHECK(two() == CARDMCU_EARGS);          /* ... at a multiple of 128 */
        bytes(msg, 128);
        CHECK(two() == CARDMCU_EARGS);
}

/* PBKDF2 by STRETCH, at most cut rounds at a time. */
static int
pbkdf2(int alg, unsigned long rounds, const uint8_t *pass, size_t passlen,
    const uint8_t *salt, size_t saltlen, uint8_t *out, size_t outlen,
    unsigned long cut)
{
        uint8_t ut[2 * SHA_MAXDIGEST];
        size_t size = sha_size(alg), k;
        unsigned long left, n;
        int block, first;

        for (block = 1; outlen > 0; block++) {
                for (left = rounds, first = 1; left > 0; left -= n, first = 0) {
                        n = left < cut ? left : cut;
                        op(CARDMCU_STRETCH), byte(alg), byte(first);
                        byte((int)(n & 255)), byte((int)(n >> 8));
                        byte((int)passlen), bytes(pass, passlen);
                        if (first) {
                                byte(0), byte(0), byte(0), byte(block);
                                bytes(salt, saltlen);
                        } else
                                bytes(ut, 2 * size);
                        if ((rounds > 100000 ? one() : two()) != 0 ||
                            resplen != 2 + 2 * size)
                                return -1;
                        memcpy(ut, resp + 2, 2 * size);
                }
                k = outlen < size ? outlen : size;
                memcpy(out, ut + size, k);
                out += k;
                outlen -= k;
        }
        return 0;
}

static void
test_stretch(int slow)
{
        static const unsigned long cuts[] = { CARDMCU_ROUNDS, 1000, 7, 1 };
        uint8_t pass[70], salt[40], want[64], got[64];
        size_t i, j, np, ns, n;

        for (i = 0; i < sizeof pbkdf2_v / sizeof pbkdf2_v[0]; i++) {
                np = unhex(pass, pbkdf2_v[i].pass);
                ns = unhex(salt, pbkdf2_v[i].salt);
                n = unhex(want, pbkdf2_v[i].key);
                if (pbkdf2_v[i].rounds > 100000 && !slow)
                        continue;
                for (j = 0; j < 4; j++) {
                        if (pbkdf2_v[i].rounds / cuts[j] > 10000)
                                continue;
                        memset(got, 0, sizeof got);
                        CHECK(pbkdf2(pbkdf2_v[i].alg, pbkdf2_v[i].rounds, pass, np,
                            salt, ns, got, n, cuts[j]) == 0);
                        CHECK(!memcmp(got, want, n));
                }
        }
#define AB20 "00000000000000000000" "00000000000000000000"
        BAD(CARDMCU_STRETCH, CARDMCU_EARGS, "");
        BAD(CARDMCU_STRETCH, CARDMCU_EARGS, "01 01 0100");
        BAD(CARDMCU_STRETCH, CARDMCU_OK, "01 01 0100 00 00000001");
        BAD(CARDMCU_STRETCH, CARDMCU_EARGS, "01 01 0000 00 00000001");
        BAD(CARDMCU_STRETCH, CARDMCU_OK, "01 01 0008 00 00000001");
        BAD(CARDMCU_STRETCH, CARDMCU_EARGS, "01 01 0108 00 00000001");
        BAD(CARDMCU_STRETCH, CARDMCU_EARGS, "03 01 0100 00 00000001");
        BAD(CARDMCU_STRETCH, CARDMCU_EARGS, "00 01 0100 00 00000001");
        BAD(CARDMCU_STRETCH, CARDMCU_EARGS, "01 03 0100 00 00000001");
        BAD(CARDMCU_STRETCH, CARDMCU_EARGS, "01 01 0100 00 000001");
        BAD(CARDMCU_STRETCH, CARDMCU_EARGS, "01 01 0100 01");
        BAD(CARDMCU_STRETCH, CARDMCU_OK, "01 00 0100 00" AB20 AB20);
        BAD(CARDMCU_STRETCH, CARDMCU_EARGS, "01 00 0100 00" AB20);
        BAD(CARDMCU_STRETCH, CARDMCU_EARGS, "01 00 0100 00" AB20 AB20 "00");
}

/* What one SEAL or OPEN after another is told. */
struct how {
        int cipher, mac, taglen;
        const uint8_t *ckey, *mkey, *pre;
        size_t ckeylen, mkeylen, prelen;
};

/*
 * Seal or open n bytes by pieces: in to out, iv updated, and the tag made or
 * tested.  Returns the status that ended it.
 */
static int
pieces(int code, const struct how *h, uint8_t iv[16], const uint8_t *in,
    uint8_t *out, size_t n, uint8_t *tag, size_t piece)
{
        uint8_t state[SHA_MAXSTATE];
        size_t at = 0, k, statelen = 0, skip;
        int first, last, st;

        do {
                first = at == 0;
                last = n - at <= piece + (h->cipher == SEAL_AES_CTS ? 16 : 0);
                k = last ? n - at : piece;
                op(code), byte(h->cipher), byte(h->mac);
                byte((first ? CARDMCU_FIRST : 0) | (last ? CARDMCU_LAST : 0));
                byte(h->taglen), byte((int)h->ckeylen), byte((int)h->mkeylen);
                byte(first ? (int)h->prelen : 0);
                bytes(iv, 16), bytes(h->ckey, h->ckeylen);
                bytes(h->mkey, h->mkeylen);
                if (first)
                        bytes(h->pre, h->prelen);
                else
                        bytes(state, statelen);
                if (code == CARDMCU_OPEN && last)
                        bytes(tag, (size_t)h->taglen);
                bytes(in + at, k);
                if ((st = two()) != 0)
                        return st;
                memcpy(iv, resp + 2, 16);
                skip = last ? code == CARDMCU_SEAL ? (size_t)h->taglen : 0 :
                    resplen - 18 - (h->cipher ? k : 0);
                CHECK(resplen == 18 + skip + (h->cipher ? k : 0));
                if (last)
                        memcpy(tag, resp + 18, skip);
                else
                        memcpy(state, resp + 18, statelen = skip);
                if (h->cipher)
                        memcpy(out + at, resp + 18 + skip, k);
                at += k;
        } while (!last);
        return 0;
}

/* A connection's bytes, whole packets and the start of one, opened at once. */
static void
test_packets(const uint8_t *msg)
{
        static const size_t sizes[] = { 16, 8, 0, 600, 32, 300 };
        uint8_t wire[1200], plain[1200], piece[700], iv[16], tag[16];
        size_t at[8], n = 0, cut, i, k, whole, used;
        uint32_t seq = 0xfffffffe, need;        /* it goes round */
        struct how h;
        int st;

        memset(&h, 0, sizeof h);
        h.cipher = SEAL_CHACHA, h.mac = SEAL_POLY1305, h.taglen = 16;
        h.ckey = msg + 7, h.ckeylen = 64;
        for (i = 0; i < 6; i++) {
                at[i] = n;
                piece[0] = piece[1] = 0;
                piece[2] = (uint8_t)(sizes[i] >> 8), piece[3] = (uint8_t)sizes[i];
                memcpy(piece + 4, msg + 100 * i, sizes[i]);
                memset(iv, 0, 16);
                for (k = 0; k < 4; k++)
                        iv[4 + k] = (uint8_t)((seq + (uint32_t)i) >> (24 - 8 * k));
                CHECK(pieces(CARDMCU_SEAL, &h, iv, piece, wire + n, 4 + sizes[i],
                    tag, CARDMCU_PIECE) == 0);
                memcpy(plain + n, piece, 4 + sizes[i]);
                n += 4 + sizes[i];
                memcpy(wire + n, tag, 16);
                memcpy(plain + n, tag, 16);
                n += 16;
        }
        at[6] = n;
        for (cut = 4; cut <= n; cut++) {
                for (whole = 0; whole < 6 && at[whole + 1] <= cut; whole++)
                        ;
                op(CARDMCU_OPEN);
                hex("05 00 03 00 40 00 00 00000000 fffffffe 0000000000000000");
                bytes(msg + 7, 64);
                bytes(wire, cut);
                sign_off();
                st = send();
                CHECK(st == CARDMCU_OK && resplen == 2 + 16 + cut + 2);
                used = resp[10] | (size_t)resp[11] << 8;
                need = resp[14] | (uint32_t)resp[15] << 8 |
                    (uint32_t)resp[16] << 16 | (uint32_t)resp[17] << 24;
                CHECK(used == at[whole]);
                CHECK(need == (cut - used < 4 ? 0 : at[whole + 1] - at[whole]));
                CHECK(resp[9] == (uint8_t)(0xfe + whole) && resp[2] == 0);
                CHECK(!memcmp(resp + 18, plain, used) &&
                    !memcmp(resp + 18 + used, wire + used, cut - used));
        }
        /* A wrong byte in the first is an error, and in a later one the end. */
        for (i = 0; i < 2; i++) {
                wire[at[i] + 5] ^= 1;
                op(CARDMCU_OPEN);
                hex("05 00 03 00 40 00 00 00000000 fffffffe 0000000000000000");
                bytes(msg + 7, 64);
                bytes(wire, n);
                sign_off();
                st = send();
                if (i == 0)
                        CHECK(st == CARDMCU_EMAC);
                else
                        CHECK(st == CARDMCU_OK && resp[10] == at[1] &&
                            resp[11] == 0 && resp[14] == 0 && resp[9] == 0xff);
                wire[at[i] + 5] ^= 1;
        }
}

static void
test_seal(void)
{
        static const size_t lens[] = { 16, 17, 1663, 1664, 1665, 1680, 1681,
                3328, 5000 };
        static const size_t pres[] = { 0, 4, 20 };
        static uint8_t msg[20 + 5000], want[5000], got[5000], back[5000];
        uint8_t key[32], mkey[131], iv0[16], iv[16], tag[64], wtag[64];
        struct aes a;
        struct how h;
        size_t i, j, n, piece;
        int c, d, ks;

        memset(&h, 0, sizeof h);
        /* RFC 3962, B */
        h.cipher = SEAL_AES_CTS, h.ckeylen = unhex(key, CTS_KEY), h.ckey = key;
        for (i = 0; i < sizeof cts_v / sizeof cts_v[0]; i++) {
                n = unhex(msg, cts_v[i].in);
                unhex(want, cts_v[i].out), unhex(iv0, cts_v[i].iv);
                memset(iv, 0, 16);
                CHECK(pieces(CARDMCU_SEAL, &h, iv, msg, got, n, tag, 128) == 0);
                CHECK(!memcmp(got, want, n) && !memcmp(iv, iv0, 16));
                memset(iv, 0, 16);
                CHECK(pieces(CARDMCU_OPEN, &h, iv, want, got, n, tag, 128) == 0);
                CHECK(!memcmp(got, msg, n) && !memcmp(iv, iv0, 16));
        }
        /* RFC 4231: no cipher.  A longer key than fits is hashed first. */
        memset(&h, 0, sizeof h);
        for (i = 0; i < sizeof hmac_v / sizeof hmac_v[0]; i++)
                for (h.mac = SHA_256; h.mac <= SHA_512; h.mac++) {
                        struct sha s;

                        h.mkey = mkey, h.mkeylen = unhex(mkey, hmac_v[i].key);
                        if (h.mkeylen > SEAL_MAXMACKEY) {
                                sha_init(&s, h.mac);
                                sha_update(&s, mkey, h.mkeylen);
                                sha_final(&s, mkey);
                                h.mkeylen = sha_size(h.mac);
                        }
                        n = unhex(msg, hmac_v[i].msg);
                        h.taglen = (int)unhex(wtag, h.mac == SHA_256 ?
                            hmac_v[i].sha256 : hmac_v[i].sha512);
                        for (piece = 128; piece <= 1664; piece += 1536) {
                                memset(tag, 0, sizeof tag);
                                CHECK(pieces(CARDMCU_SEAL, &h, iv, msg, NULL, n,
                                    tag, piece) == 0);
                                CHECK(!memcmp(tag, wtag, (size_t)h.taglen));
                                CHECK(pieces(CARDMCU_OPEN, &h, iv, msg, NULL, n,
                                    tag, piece) == 0);
                        }
                }
        sha_hmac(SHA_1, mkey, 10, msg, 0, wtag);        /* of nothing */
        h.mac = SHA_1, h.mkeylen = 10, h.taglen = 20;
        CHECK(pieces(CARDMCU_SEAL, &h, iv, msg, NULL, 0, tag, 128) == 0);
        CHECK(!memcmp(tag, wtag, 20));

        /* Everything against the same done in one go. */
        for (i = 0; i < sizeof msg; i++)
                msg[i] = (uint8_t)rnd();
        for (c = SEAL_AES_CTR; c <= SEAL_AES_CTS; c++)
        for (ks = 16; ks <= 32; ks += 8)
        for (d = 0; d <= SHA_512; d++)
        for (j = 0; j < (d ? 3 : 1); j++)
        for (i = 0; i < sizeof lens / sizeof lens[0]; i++)
        for (piece = 128; piece <= 1664; piece += 1536) {
                n = lens[i];
                memset(&h, 0, sizeof h);
                h.cipher = c, h.ckey = msg + 99, h.ckeylen = (size_t)ks;
                unhex(iv0, "ffffffffffffffffffffffffffffff80");
                /* pre lies just before the data, so that one go is one run */
                memcpy(iv, iv0, 16);
                aes_key(&a, h.ckey, h.ckeylen);
                if (c == SEAL_AES_CTR)
                        aes_crypt(&a, AES_CTR, iv, msg + 20, want, n);
                else
                        aes_cts(&a, 0, iv, msg + 20, want, n);
                if (d) {
                        h.mac = d, h.mkey = msg + 200;
                        h.mkeylen = (size_t)(d * 20 + 4 * (int)j);
                        h.taglen = j == 1 ? 12 : (int)sha_size(d);
                        h.prelen = pres[j], h.pre = msg + 20 - pres[j];
                        sha_hmac(d, h.mkey, h.mkeylen, h.pre, h.prelen + n, wtag);
                }
                memset(got, 0, n), memset(tag, 0, sizeof tag);
                {
                        uint8_t iv1[16], iv2[16];

                        memcpy(iv1, iv0, 16), memcpy(iv2, iv0, 16);
                        CHECK(pieces(CARDMCU_SEAL, &h, iv1, msg + 20, got, n, tag,
                            piece) == 0);
                        CHECK(!memcmp(got, want, n) && !memcmp(iv1, iv, 16));
                        CHECK(!memcmp(tag, wtag, (size_t)h.taglen));
                        memset(back, 0, n);
                        CHECK(pieces(CARDMCU_OPEN, &h, iv2, want, back, n, tag,
                            piece) == 0);
                        CHECK(!memcmp(back, msg + 20, n) && !memcmp(iv2, iv, 16));
                        if (d == 0)
                                continue;
                        memcpy(iv2, iv0, 16);
                        tag[rnd() % (unsigned)h.taglen] ^= (uint8_t)(1 << rnd() % 8);
                        CHECK(pieces(CARDMCU_OPEN, &h, iv2, want, back, n, tag,
                            piece) == CARDMCU_EMAC);
                }
        }

        /* Each rule broken, beside the request that keeps it.
         * cipher mac flags taglen ckeylen mkeylen prelen */
#define Z16 "00000000000000000000000000000000"
#define GOOD(args) BAD(CARDMCU_SEAL, CARDMCU_OK, args)
#define WRONG(args) BAD(CARDMCU_SEAL, CARDMCU_EARGS, args); \
        BAD(CARDMCU_OPEN, CARDMCU_EARGS, args)
        GOOD("01 00 03 00 10 00 00" Z16 Z16 "00");
        WRONG("");
        WRONG("01 00 03 00 10 00 00");
        WRONG("01 00 03 00 10 00 00" Z16 "00000000000000");     /* half a key */
        WRONG("05 00 03 00 10 00 00" Z16 Z16 "00");             /* no such cipher */
        WRONG("01 05 03 00 10 00 00" Z16 Z16 "00");             /* nor MAC */
        WRONG("01 00 07 00 10 00 00" Z16 Z16 "00");             /* nor flag */
        WRONG("01 00 03 00 0f 00 00" Z16 Z16 "00");             /* key size */
        WRONG("01 00 03 01 10 00 00" Z16 Z16 "00");             /* tag, no MAC */
        WRONG("01 00 03 00 10 01 00" Z16 Z16 "00");             /* MAC key, none */
        WRONG("01 00 03 00 10 00 01" Z16 Z16 "00");             /* pre, no MAC */
        WRONG("01 00 01 00 10 00 00" Z16 Z16 "00");             /* piece not 128 */
        WRONG("01 00 01 00 10 00 00" Z16 Z16 Z16);
        GOOD("01 00 01 00 10 00 00" Z16 Z16);                   /* but 0 is */
        WRONG("00 00 03 00 00 00 00" Z16 "00");                 /* neither */
        WRONG("00 01 03 14 10 00 00" Z16 Z16 "00");             /* key, no cipher */
        GOOD("00 01 03 14 00 00 00" Z16 "00");
        WRONG("00 01 03 15 00 00 00" Z16 "00");                 /* tag too long */
        WRONG("00 01 03 00 00 00 00" Z16 "00");                 /* no tag */
        WRONG("00 04 03 10 00 00 00" Z16 "00" Z16);             /* Poly1305 alone */
        WRONG("01 04 03 10 10 00 00" Z16 Z16 Z16 "00");
        GOOD("00 01 03 14 00 00 14" Z16 AB20);
        WRONG("00 01 03 14 00 00 15" Z16 AB20 "00");            /* pre too long */
        WRONG("00 01 03 14 00 81 00" Z16 Z16 Z16 Z16 Z16 Z16 Z16 Z16 Z16 "00");
        GOOD("00 01 02 14 00 00 00" Z16 AB20 "4000000000000000" "00");
        WRONG("00 01 02 14 00 00 01" Z16 AB20 "4000000000000000" "00");
        WRONG("00 01 02 14 00 00 00" Z16 AB20 "40000000000000");        /* short */
        WRONG("00 01 02 14 00 00 00" Z16 AB20 "4300000000000000" "0000");
        GOOD("00 01 02 14 00 00 00" Z16 AB20 "4300000000000000" "000000");
        GOOD("02 00 03 00 10 00 00" Z16 Z16 Z16);
        WRONG("02 00 03 00 10 00 00" Z16 Z16 "000000000000000000000000000000");
        GOOD("02 00 02 00 10 00 00" Z16 Z16 Z16 "00");
        WRONG("02 00 02 00 10 00 00" Z16 Z16 Z16);              /* 17 after a cut */
        BAD(CARDMCU_OPEN, CARDMCU_EARGS, "00 01 03 14 00 00 00" Z16 Z16);

#define Z64 Z16 Z16 Z16 Z16
        GOOD("03 04 03 10 40 00 00" Z16 Z64 "00000000");
        WRONG("03 04 03 10 40 00 00" Z16 Z64 "000000");         /* its length */
        WRONG("03 04 01 10 40 00 00" Z16 Z64);                  /* nothing yet */
        WRONG("03 04 03 10 20 00 00" Z16 Z16 Z16 "00000000");
        WRONG("03 04 03 0f 40 00 00" Z16 Z64 Z16 "00000000");
        WRONG("03 00 03 00 40 00 00" Z16 Z64 "00000000");
        WRONG("03 02 03 10 40 00 00" Z16 Z64 Z16 "00000000");
        WRONG("03 04 03 10 40 01 00" Z16 Z64 Z16 "00000000");
        WRONG("03 04 03 10 40 00 01" Z16 Z64 Z16 "00000000");
        WRONG("01 04 03 10 10 00 00" Z16 Z16 Z16 "00000000");
#define AT(n) "0000000000000000" n "00000000000000"
        WRONG("03 04 03 10 40 00 00" AT("80") Z64 Z16 "00000000");
        GOOD("03 04 02 10 40 00 00" AT("80") Z64 AB20);
        WRONG("03 04 02 10 40 00 00" AT("80") Z64 "00000000");  /* no state */
        WRONG("03 04 02 10 40 00 00" AT("40") Z64 AB20 Z16);
        WRONG("03 04 02 10 40 00 00" AT("00") Z64 AB20 Z16);
        GOOD("04 00 03 00 40 00 00" Z16 Z64 "00000000");
        WRONG("04 00 03 00 40 00 00" Z16 Z64 "0000000000");
        WRONG("04 00 01 00 40 00 00" Z16 Z64 "00000000");
        WRONG("04 00 03 00 40 00 00" AT("80") Z64 "00000000");
        WRONG("04 04 03 10 40 00 00" Z16 Z64 Z16 "00000000");
        BAD(CARDMCU_SEAL, CARDMCU_EARGS, "05 00 03 00 40 00 00" Z16 Z64 "00000000");       /* not a SEAL */
        BAD(CARDMCU_OPEN, CARDMCU_EARGS, "05 00 01 00 40 00 00" Z16 Z64 "00000000");
        BAD(CARDMCU_OPEN, CARDMCU_EARGS, "05 04 03 10 40 00 00" Z16 Z64 Z16 "00000000");
        BAD(CARDMCU_OPEN, CARDMCU_EARGS, "05 00 03 00 40 00 00" AT("80") Z64 "00000000");
        BAD(CARDMCU_OPEN, CARDMCU_EARGS, "05 00 03 00 40 00 00" Z16 Z64 "000000");
        BAD(CARDMCU_OPEN, CARDMCU_EARGS, "05 00 03 00 20 00 00" Z16 Z16 Z16 "00000000");
        /* Cut two ways, and back. */
        for (i = 0; i < sizeof lens / sizeof lens[0]; i++) {
                memset(&h, 0, sizeof h);
                h.cipher = SEAL_CHACHA, h.mac = SEAL_POLY1305, h.taglen = 16;
                h.ckey = msg + 7, h.ckeylen = 64, n = lens[i];
                memset(iv, 0, 16);
                CHECK(pieces(CARDMCU_SEAL, &h, iv, msg, want, n, wtag, 128) == 0);
                memset(iv, 0, 16);
                CHECK(pieces(CARDMCU_SEAL, &h, iv, msg, got, n, tag, 1664) == 0);
                CHECK(!memcmp(got, want, n) && !memcmp(tag, wtag, 16));
                memset(iv, 0, 16);
                CHECK(pieces(CARDMCU_OPEN, &h, iv, got, back, n, tag, 1664) == 0);
                CHECK(!memcmp(back, msg, n));
        }

        test_packets(msg);

        /* The most there is room for: the longest of everything. */
        memset(&h, 0, sizeof h);
        h.cipher = SEAL_AES_CTS, h.mac = SHA_512, h.taglen = 64;
        h.ckey = msg, h.ckeylen = 32, h.mkey = msg, h.mkeylen = 128;
        h.pre = msg, h.prelen = 20;
        n = 2 * CARDMCU_PIECE + 16;
        memcpy(iv, iv0, 16);
        CHECK(pieces(CARDMCU_SEAL, &h, iv, msg, got, n, tag, CARDMCU_PIECE) == 0);
        memcpy(iv, iv0, 16);
        CHECK(pieces(CARDMCU_OPEN, &h, iv, got, back, n, tag, CARDMCU_PIECE) == 0);
        CHECK(!memcmp(back, msg, n));
}

/* Good requests again, with room for less than the answer: a failure that is
 * checked too, and nothing written past the room there is. */
static void
test_room(void)
{
        size_t n, room, k;
        uint8_t *out;
        int i;

        for (i = 0; i < nkept; i++) {
                if (kept[i].b[1] >= CARDMCU_STRETCH && i % 8)
                        continue;
                memcpy(req, kept[i].b, reqlen = kept[i].n);
                sign_off();
                n = cardmcu_request(&mcu, req, reqlen, resp, sizeof resp);
                for (room = 0; room <= n; room += room < 300 ? 1 : 97) {
                        out = (uint8_t *)malloc(room ? room : 1);
                        k = cardmcu_request(&mcu, req, reqlen, out, room);
                        CHECK(room < 4 ? k == 0 : room >= n ? k == n :
                            k == 4 && out[1] == CARDMCU_EFAIL);
                        free(out);
                }
        }
}

/*
 * Random requests with a good check, for every op there is or may be: half are
 * random bytes and half are good ones with a little wrong.  The sanitizers and
 * ask() do the looking.  The curves and PBKDF2 are slow, and get fewer.
 */
static void
test_fuzz(void)
{
        int i, j, k, code, st;

        for (i = 0; i < 200000; i++) {
                if (i % 2) {
                        op(0x80 | (int)(rnd() % 16));
                        j = (int)(rnd() % (rnd() % 8 ? 120 : 2040));
                        while (j-- > 0)
                                byte(rnd() % 3 ? (int)(rnd() % 34) :
                                    (int)(rnd() & 255));
                } else {
                        k = (int)(rnd() % (unsigned)nkept);
                        memcpy(req, kept[k].b, reqlen = kept[k].n);
                        for (j = (int)(rnd() % 4); j > 0 && reqlen > 2; j--)
                                req[2 + rnd() % (rnd() % 2 ? reqlen - 2 :
                                    reqlen < 18 ? reqlen - 2 : 16)] =
                                    (uint8_t)(rnd() % 2 ? rnd() : rnd() % 8);
                        if (rnd() % 4 == 0)
                                reqlen = 2 + rnd() % (reqlen - 1);
                        else if (rnd() % 4 == 0)
                                for (j = (int)(rnd() % 40); j > 0 &&
                                    reqlen < CARDMCU_MAXPAYLOAD - 2; j--)
                                        byte((int)(rnd() & 255));
                }
                code = req[1];
                if (code >= CARDMCU_STRETCH && code <= CARDMCU_EDCHECK &&
                    rnd() % 50)
                        continue;
                sign_off();
                st = send();
                CHECK(st >= 0 && st <= CARDMCU_EMAC && st != CARDMCU_ESLOT);
        }
}

int
main(int argc, char **argv)
{
        static uint8_t next;
        int slow = argc > 1 && strcmp(argv[1], "slow") == 0;

        cardmcu_init(&mcu, "test", counter_random, &next, 0);
        test_envelope();
        test_curves();
        test_digest();
        test_stretch(slow);
        test_seal();
        test_room();
        test_fuzz();
        printf("protocol 2: %d checks, %d failed\n", checks, failures);
        return failures != 0;
}
