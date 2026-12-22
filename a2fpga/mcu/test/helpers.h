/*
 * helpers.h -- what test_core.c and test_two.c share: a far end, a request put
 * together from bytes and hex, and a look at its answer.
 * SPDX-License-Identifier: MIT
 */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>

#include "cardlink.h"
#include "cardmcu.h"

static struct cardmcu mcu;
static uint8_t resp[CARDMCU_MAXPAYLOAD];
static size_t resplen;
static int checks, failures;
static FILE *tape;                      /* "record": every request and answer */

static void
check(int good, const char *what, int line)
{
        checks++;
        if (!good) {
                failures++;
                printf("line %d: FAILED: %s\n", line, what);
        }
}
#define CHECK(x) check((x) != 0, #x, __LINE__)

static int
counter_random(void *ctx, uint8_t *buf, size_t n)
{
        uint8_t *next = (uint8_t *)ctx;

        while (n-- > 0)
                *buf++ = (*next)++;
        return 0;
}

static int
broken_random(void *ctx, uint8_t *buf, size_t n)
{
        (void)ctx, (void)buf, (void)n;
        return 1;
}

static uint32_t
rnd(void)               /* the same every run */
{
        static uint32_t x = 2463534242u;

        x ^= x << 13;
        x ^= x >> 17;
        return x ^= x << 5;
}

static void
record(const uint8_t *q, size_t len)
{
        size_t i;

        for (i = 0; i < len; i++)
                fprintf(tape, "%02x", q[i]);
        fputc(' ', tape);
        for (i = 0; i < resplen; i++)
                fprintf(tape, "%02x", resp[i]);
        fputc('\n', tape);
}

/*
 * Run a request from a heap copy of its exact size, so that the address
 * sanitizer sees any read past it.  Returns the status.
 */
static int
ask(const uint8_t *req, size_t len)
{
        uint8_t *copy = (uint8_t *)malloc(len ? len : 1);
        uint8_t *out = (uint8_t *)malloc(sizeof resp);
        size_t least;

        memcpy(copy, req, len);
        resplen = cardmcu_request(&mcu, copy, len, out, sizeof resp);
        memcpy(resp, out, resplen);
        if (tape != NULL)
                record(req, len);
        free(copy);
        free(out);
        least = len > 1 && req[1] & 0x80 ? 4 : 2;       /* with its check */
        CHECK(resplen >= least && resplen <= sizeof resp);
        CHECK(resp[0] == req[0]);
        CHECK(resp[1] == 0 || resplen == least);
        return resp[1];
}

/* A request being put together. */
static uint8_t req[CARDMCU_MAXPAYLOAD + 64];
static size_t reqlen;

static void
op(int code)
{
        req[0]++;
        req[1] = (uint8_t)code;
        reqlen = 2;
}

static void
byte(int b)
{
        req[reqlen++] = (uint8_t)b;
}

static void
bytes(const void *p, size_t n)
{
        memcpy(req + reqlen, p, n);
        reqlen += n;
}

static size_t
unhex(uint8_t *out, const char *s)
{
        size_t n = 0;
        unsigned b;

        for (; *s; s++) {
                if (*s == ' ')
                        continue;
                sscanf(s++, "%2x", &b);
                out[n++] = (uint8_t)b;
        }
        return n;
}

static size_t
hex(const char *s)
{
        size_t n = unhex(req + reqlen, s);

        reqlen += n;
        return n;
}

static int
send(void)
{
        return ask(req, reqlen);
}

static int
answer(const char *want)
{
        uint8_t w[CARDMCU_MAXPAYLOAD];
        size_t n = unhex(w, want);

        return resplen == n + 2 && resp[1] == 0 && memcmp(resp + 2, w, n) == 0;
}
