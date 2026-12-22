/*
 * aes.h -- AES-128, 192 and 256: ECB, CBC and CTR.
 *
 * Written from FIPS 197 and SP 800-38A for FGX's A2FPGA card.  The S-box is
 * the 113-gate circuit published by Boyar and Peralta ("A depth-16 circuit for
 * the AES S-box", 2011).
 * SPDX-License-Identifier: MIT
 *
 * Bit-sliced, two blocks at a time: no table, and no branch or index depends
 * on a key or on data.  CBC encryption cannot be paired and runs at half the
 * speed of the rest.  Working copies on the stack are not wiped.
 */
#ifndef CARDMCU_AES_H
#define CARDMCU_AES_H

#include <stddef.h>
#include <stdint.h>

#ifdef __cplusplus
extern "C" {
#endif

#define AES_ECB_ENC     0       /* these are the link protocol's numbers */
#define AES_ECB_DEC     1
#define AES_CBC_ENC     2
#define AES_CBC_DEC     3
#define AES_CTR         4

struct aes {
        int rounds;             /* 0: no key */
        uint32_t rk[15][8];
};

/* 0, or -1 if len is not 16, 24 or 32. */
int aes_key(struct aes *a, const uint8_t *key, size_t len);

/*
 * len bytes from in to out, which must not overlap.  iv is left as the next
 * call needs it; ECB does not touch it.  CTR counts in all 16 bytes, high byte
 * first, and takes any length, but a part block uses up a whole count.
 * 0, or -1 for a bad mode, or a part block in ECB or CBC.
 */
int aes_crypt(const struct aes *a, int mode, uint8_t iv[16],
    const uint8_t *in, uint8_t *out, size_t len);

/*
 * CBC with ciphertext stealing, as RFC 3962 has it: the last two blocks always
 * change places.  len is 16 or more, and one block alone is plain CBC.  iv is
 * left as that RFC's "next IV".  0, or -1 if len is under 16.
 */
int aes_cts(const struct aes *a, int decrypt, uint8_t iv[16], const uint8_t *in,
    uint8_t *out, size_t len);

#ifdef __cplusplus
}
#endif
#endif
