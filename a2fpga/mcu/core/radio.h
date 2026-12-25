/*
 * radio.h -- what the card's microcontroller hears of Bluetooth LE: the requests $B8
 * and $B9.  ../PROTOCOL.md has them.
 *
 * Written for FGX's A2FPGA card.
 * SPDX-License-Identifier: MIT
 *
 * This keeps the list of who has been heard.  The radio itself is the chip's
 * (bl616/radio_io.c), and says what it hears with radio_report().
 */
#ifndef RADIO_H
#define RADIO_H

#include <stddef.h>
#include <stdint.h>

#ifdef __cplusplus
extern "C" {
#endif

#define CARDMCU_RADIO           0xb8
#define CARDMCU_HEARD           0xb9

/* RADIO's byte. */
#define RADIO_OFF               0
#define RADIO_LISTEN            1       /* and send nothing */
#define RADIO_ASK               2       /* ask those who offer it for more, as their names */

#define RADIO_HEAD              16      /* HEARD's bytes before the first of them */
#define RADIO_EACH              36
#define RADIO_MOST              48      /* that are kept; the one last heard longest ago
                                         * makes room */
#define RADIO_NAME              20

/* What the radio is: 0 off, 1 being set up, 2 listening, 3 it could not, 4 off, and the
 * last time it stopped the program, which has started again since. */
#define RADIO_IS_OFF            0
#define RADIO_IS_STARTING       1
#define RADIO_IS_ON             2
#define RADIO_IS_BROKEN         3
#define RADIO_IS_STOPPED        4

/* The chip's part: set the radio to one of the above, 0 if it can be tried; and how it
 * is, with how far it came and what went wrong in *step and *error; the milliseconds; how often the
 * radio has interrupted, and in the upper half how far the receiver's samples have spread
 * since the last time; and, when it stopped the program, three
 * addresses that tell where. */
struct radio_io {
        int (*set)(int mode);
        int (*state)(uint8_t *step, uint8_t *error);
        uint32_t (*now)(void);
        uint32_t (*signs)(void);
        uint32_t (*where)(int k);
};
void radio_init(const struct radio_io *io);

/* An LE advertising report as HCI has it (Core Specification, vol. 4, part E,
 * 7.7.65.2), from its subevent code, 2, on. */
void radio_report(const uint8_t *p, size_t n);

/* One came in that was spoiled on the way. */
void radio_spoiled(void);

/* As cardmcu.c's run2(): the status, and the answer's data and its length. */
int radio_request(int op, const uint8_t *p, size_t n, uint8_t *out, size_t max,
    size_t *len);

#ifdef __cplusplus
}
#endif
#endif
