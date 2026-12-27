/*
 * test_radio.c -- the list of who has been heard, and that nothing on the air or in a
 * request does it harm.
 * SPDX-License-Identifier: MIT
 */
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#include "cardmcu.h"
#include "radio.h"

static uint32_t now_;
static int bad, mode = -1;

static void
is(int right, const char *what)
{
        printf("%s %s\n", right ? "ok  " : "BAD ", what);
        bad += !right;
}

static int set(int m) { mode = m; return 0; }
static int is_ = RADIO_IS_ON;
static int state(uint8_t *step, uint8_t *error) { *step = 7; *error = 0; return is_; }
static uint32_t calls(void) { return 9; }
static uint32_t where(int k) { return 0xa0010203u + (uint32_t)k; }
static uint32_t now(void) { return now_; }
static const struct radio_io io = { set, state, now, calls, where };

/* A report of one: its data are what is given, its strength last. */
static size_t
report(uint8_t *p, int id, int rssi, const char *data, size_t n)
{
        const uint8_t head[] = { 2, 1, 0, 1, (uint8_t)id, (uint8_t)(id >> 8), 3, 4, 5, 6, (uint8_t)n };

        memcpy(p, head, sizeof head);
        memcpy(p + sizeof head, data, n);
        p[sizeof head + n] = (uint8_t)rssi;
        return sizeof head + n + 1;
}

int
main(void)
{
        uint8_t p[300], q[4] = { 0 }, o[2048], *b;
        size_t l, k, n;
        int i;

        is(radio_request(CARDMCU_HEARD, q, 1, o, 2044, &l) == CARDMCU_EOP, "no radio, no answer");
        radio_init(&io);
        q[0] = RADIO_LISTEN;
        is(radio_request(CARDMCU_RADIO, q, 1, o, 2044, &l) == CARDMCU_OK && mode == RADIO_LISTEN, "it is asked to listen");
        now_ = 1000;
        radio_report(p, report(p, 5, -60, "\2\1\6\5\11Desk\3\377\114\0", 13));
        now_ = 1500;
        radio_report(p, report(p, 5, -70, "\3\10De", 4));
        radio_report(p, report(p, 6, -90, "", 0));
        now_ = 2000;
        q[0] = 0;
        is(radio_request(CARDMCU_HEARD, q, 1, o, 2044, &l) == CARDMCU_OK && l == RADIO_HEAD + 2 * RADIO_EACH, "two are heard");
        is(o[0] == RADIO_IS_ON && o[1] == 7 && o[3] == 2 && o[4] == 3 && o[8] == 0, "of three reports");
        b = o + RADIO_HEAD;
        is(b[0] == 5 && b[5] == 6 && b[6] == 1 && (int8_t)b[8] == -60 && (int8_t)b[9] == -70 && b[10] == 2, "the best and the last");
        is(b[12] == 0x4c && b[13] == 0 && b[14] == 5, "whose it is, and half a second ago");
        is(strcmp((char *)b + 16, "Desk") == 0, "a whole name stays when a short one comes");
        is(b[RADIO_EACH + 12] == 0xff && b[RADIO_EACH + 16] == 0, "nothing made up about the other");
        q[0] = 1;
        is(radio_request(CARDMCU_HEARD, q, 1, o, 2044, &l) == CARDMCU_OK && l == RADIO_HEAD + RADIO_EACH && o[RADIO_HEAD] == 6, "from the second on");
        for (i = 0; i < 200; i++, now_ += 10)
                radio_report(p, report(p, 100 + i, -50, "", 0));
        q[0] = 0;
        radio_request(CARDMCU_HEARD, q, 1, o, 2044, &l);
        for (k = n = 0; k < o[3]; k++)
                n += o[RADIO_HEAD + k * RADIO_EACH] >= 252 || o[RADIO_HEAD + k * RADIO_EACH + 1];
        is(o[3] == RADIO_MOST && n == RADIO_MOST, "the last 48 of 200 are kept");
        is(radio_request(CARDMCU_HEARD, q, 1, o, RADIO_HEAD + 3 * RADIO_EACH + 5, &l) == CARDMCU_OK && l == RADIO_HEAD + 3 * RADIO_EACH, "no more than fit");
        srand(1);
        for (i = 0; i < 2000000; i++) {
                n = (size_t)(rand() % 64);
                b = (uint8_t *)malloc(n + 1);
                for (k = 0; k < n; k++)
                        b[k] = (uint8_t)rand();
                if (n > 1 && rand() & 1)
                        b[0] = 2, b[1] &= 3;
                if (n > 10 && rand() & 1)
                        b[10] = (uint8_t)(n - 12);
                radio_report(b, n);
                if (i % 1000 == 0) {
                        q[0] = (uint8_t)rand();
                        radio_request(rand() & 1 ? CARDMCU_HEARD : CARDMCU_RADIO, q, (size_t)(rand() % 3), o, (size_t)(rand() % 2044), &l);
                }
                free(b);
        }
        is(1, "two million of nonsense");
        is_ = RADIO_IS_STOPPED;
        q[0] = 0;
        is(radio_request(CARDMCU_HEARD, q, 1, o, 2044, &l) == CARDMCU_OK && o[0] == RADIO_IS_STOPPED &&
            memcmp(o + 4, "\3\2\1\240\4\2\1\240\5\2\1\240", 12) == 0, "where it stopped");
        printf(bad ? "BAD\n" : "all right\n");
        return bad != 0;
}
