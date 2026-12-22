/*
 * aes.c -- AES-128, 192 and 256.  See aes.h.
 * SPDX-License-Identifier: MIT
 *
 * The state is two blocks as eight planes: bit j of q[i] is bit i of byte j,
 * bytes 0-15 being the first block and 16-31 the second.  So a row is every
 * fourth bit, a column is a nibble, and a block is a 16-bit half.
 */
#include <string.h>

#include "aes.h"

/* Swap rows and columns of eight bytes seen as an 8 by 8 square of bits. */
static uint64_t
flip(uint64_t x)
{
        uint64_t t;

        t = (x ^ x >> 7) & 0x00aa00aa00aa00aaULL;
        x ^= t ^ t << 7;
        t = (x ^ x >> 14) & 0x0000cccc0000ccccULL;
        x ^= t ^ t << 14;
        t = (x ^ x >> 28) & 0x00000000f0f0f0f0ULL;
        return x ^ t ^ t << 28;
}

static void
pack(uint32_t q[8], const uint8_t b[32])
{
        uint64_t x;
        int g, i;

        memset(q, 0, 8 * sizeof q[0]);
        for (g = 0; g < 4; g++) {
                for (x = 0, i = 0; i < 8; i++)
                        x |= (uint64_t)b[8 * g + i] << 8 * i;
                x = flip(x);
                for (i = 0; i < 8; i++)
                        q[i] |= (uint32_t)(x >> 8 * i & 0xff) << 8 * g;
        }
}

static void
unpack(uint8_t b[32], const uint32_t q[8])
{
        uint64_t x;
        int g, i;

        for (g = 0; g < 4; g++) {
                for (x = 0, i = 0; i < 8; i++)
                        x |= (uint64_t)(q[i] >> 8 * g & 0xff) << 8 * i;
                x = flip(x);
                for (i = 0; i < 8; i++)
                        b[8 * g + i] = (uint8_t)(x >> 8 * i);
        }
}

/* Boyar and Peralta's circuit, in their names; x0 and s0 are the top bits. */
static void
sub_bytes(uint32_t q[8])
{
        uint32_t x0 = q[7], x1 = q[6], x2 = q[5], x3 = q[4];
        uint32_t x4 = q[3], x5 = q[2], x6 = q[1], x7 = q[0];
        uint32_t y1, y2, y3, y4, y5, y6, y7, y8, y9, y10, y11, y12, y13, y14;
        uint32_t y15, y16, y17, y18, y19, y20, y21;
        uint32_t t0, t1, t2, t3, t4, t5, t6, t7, t8, t9, t10, t11, t12, t13;
        uint32_t t14, t15, t16, t17, t18, t19, t20, t21, t22, t23, t24, t25;
        uint32_t t26, t27, t28, t29, t30, t31, t32, t33, t34, t35, t36, t37;
        uint32_t t38, t39, t40, t41, t42, t43, t44, t45, t46, t47, t48, t49;
        uint32_t t50, t51, t52, t53, t54, t55, t56, t57, t58, t59, t60, t61;
        uint32_t t62, t63, t64, t65, t66, t67;
        uint32_t z0, z1, z2, z3, z4, z5, z6, z7, z8, z9, z10, z11, z12, z13;
        uint32_t z14, z15, z16, z17;
        uint32_t s0, s1, s2, s3, s4, s5, s6, s7;

        /* linear, in */
        y14 = x3 ^ x5; y13 = x0 ^ x6; y9 = x0 ^ x3; y8 = x0 ^ x5; t0 = x1 ^ x2;
        y1 = t0 ^ x7; y4 = y1 ^ x3; y12 = y13 ^ y14; y2 = y1 ^ x0;
        y5 = y1 ^ x6; y3 = y5 ^ y8; t1 = x4 ^ y12; y15 = t1 ^ x5;
        y20 = t1 ^ x1; y6 = y15 ^ x7; y10 = y15 ^ t0; y11 = y20 ^ y9;
        y7 = x7 ^ y11; y17 = y10 ^ y11; y19 = y10 ^ y8; y16 = t0 ^ y11;
        y21 = y13 ^ y16; y18 = x0 ^ y16;

        /* the inversion */
        t2 = y12 & y15; t3 = y3 & y6; t4 = t3 ^ t2; t5 = y4 & x7; t6 = t5 ^ t2;
        t7 = y13 & y16; t8 = y5 & y1; t9 = t8 ^ t7; t10 = y2 & y7;
        t11 = t10 ^ t7; t12 = y9 & y11; t13 = y14 & y17; t14 = t13 ^ t12;
        t15 = y8 & y10; t16 = t15 ^ t12; t17 = t4 ^ t14; t18 = t6 ^ t16;
        t19 = t9 ^ t14; t20 = t11 ^ t16; t21 = t17 ^ y20; t22 = t18 ^ y19;
        t23 = t19 ^ y21; t24 = t20 ^ y18; t25 = t21 ^ t22; t26 = t21 & t23;
        t27 = t24 ^ t26; t28 = t25 & t27; t29 = t28 ^ t22; t30 = t23 ^ t24;
        t31 = t22 ^ t26; t32 = t31 & t30; t33 = t32 ^ t24; t34 = t23 ^ t33;
        t35 = t27 ^ t33; t36 = t24 & t35; t37 = t36 ^ t34; t38 = t27 ^ t36;
        t39 = t29 & t38; t40 = t25 ^ t39; t41 = t40 ^ t37; t42 = t29 ^ t33;
        t43 = t29 ^ t40; t44 = t33 ^ t37; t45 = t42 ^ t41; z0 = t44 & y15;
        z1 = t37 & y6; z2 = t33 & x7; z3 = t43 & y16; z4 = t40 & y1;
        z5 = t29 & y7; z6 = t42 & y11; z7 = t45 & y17; z8 = t41 & y10;
        z9 = t44 & y12; z10 = t37 & y3; z11 = t33 & y4; z12 = t43 & y13;
        z13 = t40 & y5; z14 = t29 & y2; z15 = t42 & y9; z16 = t45 & y14;
        z17 = t41 & y8;

        /* linear, out */
        t46 = z15 ^ z16; t47 = z10 ^ z11; t48 = z5 ^ z13; t49 = z9 ^ z10;
        t50 = z2 ^ z12; t51 = z2 ^ z5; t52 = z7 ^ z8; t53 = z0 ^ z3;
        t54 = z6 ^ z7; t55 = z16 ^ z17; t56 = z12 ^ t48; t57 = t50 ^ t53;
        t58 = z4 ^ t46; t59 = z3 ^ t54; t60 = t46 ^ t57; t61 = z14 ^ t57;
        t62 = t52 ^ t58; t63 = t49 ^ t58; t64 = z4 ^ t59; t65 = t61 ^ t62;
        t66 = z1 ^ t63; s0 = t59 ^ t63; s6 = t56 ^ ~t62; s7 = t48 ^ ~t60;
        t67 = t64 ^ t65; s3 = t53 ^ t66; s4 = t51 ^ t66; s5 = t47 ^ t65;
        s1 = t64 ^ ~s3; s2 = t55 ^ ~t67;

        q[7] = s0; q[6] = s1; q[5] = s2; q[4] = s3;
        q[3] = s4; q[2] = s5; q[1] = s6; q[0] = s7;
}

/* The inverse of the S-box's last step, which is affine. */
static void
inv_affine(uint32_t q[8])
{
        uint32_t t[8];
        int i;

        memcpy(t, q, sizeof t);
        for (i = 0; i < 8; i++)
                q[i] = t[(i + 2) & 7] ^ t[(i + 5) & 7] ^ t[(i + 7) & 7];
        q[0] = ~q[0];
        q[2] = ~q[2];
}

/*
 * S(x) = A(1/x), so 1/x = A'(S(x)), and S'(y) = 1/A'(y) = A'(S(A'(y))).
 */
static void
inv_sub_bytes(uint32_t q[8])
{
        inv_affine(q);
        sub_bytes(q);
        inv_affine(q);
}

/* Row r turns by r columns: each half's every fourth bit turns by 4r. */
static void
shift_rows(uint32_t q[8], int inverse)
{
        uint32_t x, y, m;
        int i, r, n;

        for (i = 0; i < 8; i++) {
                x = q[i] & 0x11111111;
                for (r = 1; r < 4; r++) {
                        y = q[i] & (uint32_t)0x11111111 << r;
                        n = inverse ? 16 - 4 * r : 4 * r;
                        m = ((uint32_t)0xffff >> n) * 0x10001;
                        x |= (y >> n & m) | (y << (16 - n) & ~m);
                }
                q[i] = x;
        }
}

/* Every byte's neighbor one, or two, further down its column. */
static uint32_t
down1(uint32_t x)
{
        return (x >> 1 & 0x77777777) | (x << 3 & 0x88888888);
}

static uint32_t
down2(uint32_t x)
{
        return (x >> 2 & 0x33333333) | (x << 2 & 0xcccccccc);
}

/* Multiply every byte by 2 in AES's field. */
static void
twice(uint32_t t[8])
{
        uint32_t top = t[7];

        t[7] = t[6];
        t[6] = t[5];
        t[5] = t[4];
        t[4] = t[3] ^ top;
        t[3] = t[2] ^ top;
        t[2] = t[1];
        t[1] = t[0] ^ top;
        t[0] = top;
}

static void
mix_columns(uint32_t q[8])
{
        uint32_t t[8], rest[8];
        int i;

        for (i = 0; i < 8; i++) {
                t[i] = q[i] ^ down1(q[i]);
                rest[i] = down1(q[i]) ^ down2(t[i]);
        }
        twice(t);
        for (i = 0; i < 8; i++)
                q[i] = t[i] ^ rest[i];
}

/* The inverse matrix is the forward one times (5, 0, 4, 0). */
static void
inv_mix_columns(uint32_t q[8])
{
        uint32_t t[8];
        int i;

        for (i = 0; i < 8; i++)
                t[i] = q[i] ^ down2(q[i]);
        twice(t);
        twice(t);
        for (i = 0; i < 8; i++)
                q[i] ^= t[i];
        mix_columns(q);
}

static void
add_key(uint32_t q[8], const uint32_t rk[8])
{
        int i;

        for (i = 0; i < 8; i++)
                q[i] ^= rk[i];
}

/* Two blocks in place. */
static void
encrypt2(const struct aes *a, uint8_t b[32])
{
        uint32_t q[8];
        int r;

        pack(q, b);
        add_key(q, a->rk[0]);
        for (r = 1; r <= a->rounds; r++) {
                sub_bytes(q);
                shift_rows(q, 0);
                if (r < a->rounds)
                        mix_columns(q);
                add_key(q, a->rk[r]);
        }
        unpack(b, q);
}

static void
decrypt2(const struct aes *a, uint8_t b[32])
{
        uint32_t q[8];
        int r;

        pack(q, b);
        for (r = a->rounds; r > 0; r--) {
                add_key(q, a->rk[r]);
                if (r < a->rounds)
                        inv_mix_columns(q);
                shift_rows(q, 1);
                inv_sub_bytes(q);
        }
        add_key(q, a->rk[0]);
        unpack(b, q);
}

int
aes_key(struct aes *a, const uint8_t *key, size_t len)
{
        uint8_t w[15 * 16], b[32], rcon = 1, t;
        uint32_t q[8];
        size_t i, total;
        int r;

        if (len != 16 && len != 24 && len != 32)
                return -1;
        a->rounds = (int)len / 4 + 6;
        total = 16 * ((size_t)a->rounds + 1);
        memcpy(w, key, len);
        memset(b, 0, sizeof b);
        for (i = len; i < total; i += 4) {
                memcpy(b, w + i - 4, 4);
                if (i % len == 0 || (len == 32 && i % len == 16)) {
                        pack(q, b);
                        sub_bytes(q);
                        unpack(b, q);
                }
                if (i % len == 0) {
                        t = b[0];
                        b[0] = b[1] ^ rcon;
                        b[1] = b[2];
                        b[2] = b[3];
                        b[3] = t;
                        rcon = (uint8_t)(rcon << 1 ^ (rcon >> 7) * 0x1b);
                }
                w[i] = w[i - len] ^ b[0];
                w[i + 1] = w[i + 1 - len] ^ b[1];
                w[i + 2] = w[i + 2 - len] ^ b[2];
                w[i + 3] = w[i + 3 - len] ^ b[3];
        }
        for (r = 0; r <= a->rounds; r++) {      /* the same key for both blocks */
                memcpy(b, w + 16 * r, 16);
                memcpy(b + 16, w + 16 * r, 16);
                pack(a->rk[r], b);
        }
        return 0;
}

static void
count(uint8_t iv[16])
{
        unsigned c = 1;
        int i;

        for (i = 15; i >= 0; i--) {
                c += iv[i];
                iv[i] = (uint8_t)c;
                c >>= 8;
        }
}

int
aes_crypt(const struct aes *a, int mode, uint8_t iv[16], const uint8_t *in,
    uint8_t *out, size_t len)
{
        uint8_t b[32];
        size_t i, n;

        if (mode < AES_ECB_ENC || mode > AES_CTR ||
            (mode != AES_CTR && len % 16 != 0))
                return -1;
        memset(b, 0, sizeof b);
        for (; len > 0; in += n, out += n, len -= n) {
                n = mode == AES_CBC_ENC ? 16 : 32;
                if (n > len)
                        n = len;
                if (mode == AES_CTR) {
                        memcpy(b, iv, 16);
                        count(iv);
                        if (n > 16) {
                                memcpy(b + 16, iv, 16);
                                count(iv);
                        }
                        encrypt2(a, b);
                        for (i = 0; i < n; i++)
                                out[i] = in[i] ^ b[i];
                        continue;
                }
                memcpy(b, in, n);
                if (mode == AES_CBC_ENC)
                        for (i = 0; i < 16; i++)
                                b[i] ^= iv[i];
                if (mode == AES_ECB_ENC || mode == AES_CBC_ENC)
                        encrypt2(a, b);
                else
                        decrypt2(a, b);
                if (mode == AES_CBC_DEC)
                        for (i = 0; i < n; i++)
                                b[i] ^= i < 16 ? iv[i] : in[i - 16];
                memcpy(out, b, n);
                if (mode == AES_CBC_ENC)
                        memcpy(iv, out, 16);
                else if (mode == AES_CBC_DEC)
                        memcpy(iv, in + n - 16, 16);
        }
        return 0;
}

int
aes_cts(const struct aes *a, int decrypt, uint8_t iv[16], const uint8_t *in,
    uint8_t *out, size_t len)
{
        uint8_t last[16], full[16];
        size_t tail, head, i;

        if (len < 16)
                return -1;
        if (len == 16)
                return aes_crypt(a, decrypt ? AES_CBC_DEC : AES_CBC_ENC, iv, in,
                    out, len);
        tail = (len - 1) % 16 + 1;
        head = len - 16 - tail;
        in += head;
        if (!decrypt) {
                /* The last full block goes last, cut to the tail's length. */
                aes_crypt(a, AES_CBC_ENC, iv, in - head, out, head);
                aes_crypt(a, AES_CBC_ENC, iv, in, full, 16);
                memset(last, 0, sizeof last);
                memcpy(last, in + 16, tail);
                aes_crypt(a, AES_CBC_ENC, iv, last, out + head, 16);
                memcpy(out + head + 16, full, tail);
                return 0;
        }
        aes_crypt(a, AES_CBC_DEC, iv, in - head, out, head);
        aes_crypt(a, AES_ECB_DEC, NULL, in, last, 16);
        memcpy(full, last, 16);                 /* what was cut off is in there */
        memcpy(full, in + 16, tail);
        for (i = 0; i < tail; i++)
                out[head + 16 + i] = last[i] ^ in[16 + i];
        aes_crypt(a, AES_CBC_DEC, iv, full, out + head, 16);
        memcpy(iv, in, 16);
        return 0;
}
