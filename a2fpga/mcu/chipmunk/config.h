/*
 * config.h -- what Chipmunk is built with here, before any of it.
 * SPDX-License-Identifier: MIT
 *
 * Single precision, memory from phys.c's own store, no stdio, and an error goes
 * back to phys.c in place of ending the program.
 */
#ifndef PHYS_CHIPMUNK_CONFIG
#define PHYS_CHIPMUNK_CONFIG

#include <math.h>
#include <stdarg.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#define CP_USE_CGTYPES          0
#define CP_USE_DOUBLES          0
#define CP_BUFFER_BYTES         1024    /* what it takes at a time for its lists */
#define NDEBUG                  1

void *phys_calloc(size_t n, size_t size);
void *phys_realloc(void *p, size_t size);
void phys_free(void *p);
void phys_die(void);

#define cpcalloc                phys_calloc
#define cprealloc               phys_realloc
#define cpfree                  phys_free
#define abort                   phys_die
#define fprintf(...)            ((void)0)
#define vfprintf(...)           ((void)0)

#endif
