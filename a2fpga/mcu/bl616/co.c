/*
 * co.c -- co.h on the BL616: two stacks, and a switch from one to the other.
 *
 * Written for FGX's A2FPGA card.
 * SPDX-License-Identifier: MIT
 */
#include <stdint.h>
#include <string.h>

#include "co.h"

#define SAVED   112             /* what co_switch() leaves, ra first */

void co_switch(void **was, void *to);

static void *its, *ours;

void
co_make(void *stack, size_t size, void (*body)(void))
{
        void **top = (void **)(((uintptr_t)stack + size - SAVED) & ~(uintptr_t)15);

        memset(top, 0, SAVED);
        top[0] = (void *)body;
        its = top;
}

void co_go(void) { co_switch(&ours, its); }
void co_back(void) { co_switch(&its, ours); }
void co_drop(void) { }
