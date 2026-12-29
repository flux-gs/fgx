/*
 * co.h -- a second line of work, on a stack of its own.  bl616/co.S on the card, and
 * host/co_thread.c on a computer.
 *
 * Written for FGX's A2FPGA card.
 * SPDX-License-Identifier: MIT
 */
#ifndef CO_H
#define CO_H

#include <stddef.h>

#ifdef __cplusplus
extern "C" {
#endif

/* It will begin with body(), which must not return, at the first co_go().  There is one at
 * a time; the one before it is forgotten wherever it was. */
void co_make(void *stack, size_t size, void (*body)(void));
void co_go(void);               /* from the main line: until it calls co_back() */
void co_back(void);
void co_drop(void);             /* from the main line: it will not go on */

#ifdef __cplusplus
}
#endif
#endif
