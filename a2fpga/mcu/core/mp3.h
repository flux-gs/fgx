/*
 * mp3.h -- MP3 made into samples by the card, with minimp3: the requests $B0 and
 * $B1.  ../PROTOCOL.md has them.
 *
 * Written for FGX's A2FPGA card.
 * SPDX-License-Identifier: MIT
 */
#ifndef MP3_H
#define MP3_H

#include <stddef.h>
#include <stdint.h>

#ifdef __cplusplus
extern "C" {
#endif

#define CARDMCU_MPNEW           0xb0
#define CARDMCU_MPMORE          0xb1

/* MPNEW's byte. */
#define MPF_STEREO              1       /* or both channels in one */
#define MPF_16                  2       /* signed, low byte first, or 8, 128 is 0 */
#define MPF_HALF                4       /* of the samples a second, */
#define MPF_QUARTER             8       /* or a quarter */

#define MP3_IN                  8192    /* bytes of MP3 it holds */
#define MP3_OUT                 16384   /* and of samples */

/* As cardmcu.c's run2(): the status, and the answer's data and its length. */
int mp3_request(int op, const uint8_t *p, size_t n, uint8_t *out, size_t max,
    size_t *len);

/* When there is nothing else to do: a frame, if there is one, and room for it.
 * 1 if there was. */
int mp3_work(void);

#ifdef __cplusplus
}
#endif

#endif
