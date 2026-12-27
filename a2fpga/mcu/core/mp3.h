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
#define MPF_HDMI                16      /* alone, with a byte for how loud: they do not
                                         * come back, but go to the card, for HDMI */

/* MPMORE's second byte. */
#define MPM_LAST                1       /* no more pieces come */
#define MPM_HOLD                2       /* it does not begin for HDMI yet, but when it is full,
                                         * or with a piece that says so no more */

/* Bytes of MP3 it holds, 3.4 s of the densest.  The first of the two pieces that they are
 * in is what the BL616 has set aside for a radio, and nobody uses. */
#define MP3_IN_A                65536
#define MP3_IN_B                73728
#define MP3_IN                  (MP3_IN_A + MP3_IN_B)
#define MP3_OUT                 16384   /* and of samples */

/* As cardmcu.c's run2(): the status, and the answer's data and its length. */
int mp3_request(int op, const uint8_t *p, size_t n, uint8_t *out, size_t max,
    size_t *len);

/* When there is nothing else to do: a frame, if there is one, and room for it.
 * 1 if there was. */
int mp3_work(void);

/*
 * With MPF_HDMI, for whoever has the wire.  mp3_block() puts the next 64 samples of
 * both channels in to, if they are there or the end is, and returns 1; it can be
 * called from an interrupt.  mp3_begins() is 1 when there is enough to begin with.
 * mp3_heard() says what is known of the card: 1 it asks for blocks, 2 it does not.
 */
#define MP3_BLOCK               256
int mp3_block(uint8_t *to);
int mp3_begins(void);
void mp3_heard(int how);

#ifdef __cplusplus
}
#endif

#endif
