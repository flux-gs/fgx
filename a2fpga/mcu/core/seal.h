/*
 * seal.h -- a cipher and a MAC over one piece of a message: protocol 2's SEAL
 * and OPEN.  ../PROTOCOL.md has the layout.
 *
 * Written for FGX's A2FPGA card.
 * SPDX-License-Identifier: MIT
 */
#ifndef CARDMCU_SEAL_H
#define CARDMCU_SEAL_H

#include <stddef.h>
#include <stdint.h>

#ifdef __cplusplus
extern "C" {
#endif

#define SEAL_NONE               0       /* these are the link protocol's numbers */
#define SEAL_AES_CTR            1
#define SEAL_AES_CTS            2
#define SEAL_CHACHA             3       /* chacha20-poly1305@openssh.com */
#define SEAL_CHACHA_LENGTH      4       /* its 4-byte length, to be read early */
#define SEAL_CHACHA_PACKETS     5       /* every whole packet in what came in */

#define SEAL_POLY1305           4       /* a MAC; 1 to 3 are HMAC with SHA_... */

#define SEAL_MAXPRE             20      /* bytes in the MAC and not the data */
#define SEAL_MAXMACKEY          128

/*
 * The arguments are p[0..n-1], the answer's data goes to out[0..max-1], and its
 * length to *len.  Returns a CARDMCU_ status.
 */
int seal_run(int open, const uint8_t *p, size_t n, uint8_t *out, size_t max,
    size_t *len);

#ifdef __cplusplus
}
#endif
#endif
