/*
 * phys.h -- a world of solid things that the card works out: Chipmunk2D, asked
 * in the requests $A0 to $A2.  ../PROTOCOL.md has them.
 *
 * Written for FGX's A2FPGA card.
 * SPDX-License-Identifier: MIT
 *
 * There is one world.  Its unit of length is a dot and of time a frame.  All its
 * memory is PHYS_STORE bytes here, so that it can fill and nothing else does.
 */
#ifndef PHYS_H
#define PHYS_H

#include <stddef.h>
#include <stdint.h>

#ifdef __cplusplus
extern "C" {
#endif

#define CARDMCU_PHNEW           0xa0
#define CARDMCU_PHADD           0xa1
#define CARDMCU_PHSTEP          0xa2

/* The fullest world of tumble(1) takes 87 KB of it on the BL616 (test/phys_on_elf.py).  One
 * takes 1.24 to 1.36 times that on a 64-bit machine, which has a third more: what has
 * room there has it on the card. */
#define PHYS_STORE              (sizeof(void *) == 4 ? 96 * 1024L : 128 * 1024L)
#define PHYS_BODIES             96
#define PHYS_JOINTS             128
#define PHYS_HITS               6

/* The things that PHADD is given, a byte each, with what follows it. */
#define PH_BOX                  1
#define PH_BALL                 2
#define PH_POLY                 3
#define PH_LINE                 4
#define PH_PIVOT                16
#define PH_PIN                  17
#define PH_ROPE                 18
#define PH_SPRING               19
#define PH_GROOVE               20
#define PH_MOTOR                21
#define PH_LIMIT                22
#define PH_STIFF                23

#define PHF_TOLD                1       /* its place is in each answer */
#define PHF_MOVED               2       /* only commands move it */
#define PHF_UPRIGHT             4       /* it does not turn */

/* PHSTEP's commands. */
#define PHC_SPEED               1
#define PHC_PUSH                2
#define PHC_MOTOR               3
#define PHC_CUT                 4
#define PHC_PLACE               5
#define PHC_SPIN                6

/* As cardmcu.c's run2(): the status, and the answer's data and its length. */
int phys_request(int op, const uint8_t *p, size_t n, uint8_t *out, size_t max,
    size_t *len);

/*
 * What the last request left to be done after its answer has gone.  Whoever calls
 * phys_request() calls this when there is nothing else to do; if not, the next
 * request does it first.
 */
void phys_work(void);

/* The most of the store that has been in use, for tests. */
size_t phys_used(void);

/*
 * The store for somebody else, n bytes of it, until phys_back(): there can be no new
 * world meanwhile.  NULL if there is a world, unless anyway, and then that is gone; or
 * if it is lent.  phys_uses() counts requests, for who wants to know if it is in use.
 */
uint8_t *phys_lend(size_t *n, int anyway);
void phys_back(void);
unsigned phys_uses(void);

#ifdef __cplusplus
}
#endif
#endif
