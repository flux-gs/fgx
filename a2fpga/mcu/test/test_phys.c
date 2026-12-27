/*
 * test_phys.c -- the world of things: that a pile stands, that a request can be
 * sent again, that a joint breaks, and that nothing at all that is sent does harm.
 * SPDX-License-Identifier: MIT
 */
#include <math.h>
#include <stdint.h>
#include <stdio.h>
#include <string.h>

#include "cardmcu.h"
#include "phys.h"
#undef fprintf

static uint8_t q[2100], o[2048], keep[2048];
static size_t n, l;
static int bad;

static void
w(int v)
{
        q[n++] = (uint8_t)v;
        q[n++] = (uint8_t)(v >> 8);
}

static void
is(int right, const char *what)
{
        printf("%s %s\n", right ? "ok  " : "BAD ", what);
        bad += !right;
}

static int
ask(int op)
{
        int s;

        l = 0;
        s = phys_request(op, q, n, o, 2044, &l);
        n = 0;
        return s;
}

static int
fresh(void)
{
        w(0); w(150); q[n++] = 10; w(65400); q[n++] = 30;
        return ask(CARDMCU_PHNEW);
}

static void
box(int x, int y, int wide, int high)
{
        q[n++] = PH_BOX; q[n++] = PHF_TOLD; q[n++] = 0; w(16); q[n++] = 6; q[n++] = 45;
        w(x * 16); w(y * 16); q[n++] = 0; q[n++] = 0; w(wide * 16); w(high * 16);
}

static void
ground(void)
{
        q[n++] = PH_LINE; q[n++] = 0; q[n++] = 6; q[n++] = 50; q[n++] = 4;
        w(0); w(340); w(640); w(340);
}

static int
y(int k)
{
        return (int16_t)(o[4 + 5 * k] | o[5 + 5 * k] << 8) / 16;
}

static uint32_t seed = 1;
static uint32_t
rnd(void)
{
        seed = seed * 1664525u + 1013904223u;
        return seed >> 8;
}

/* The four worlds of tumble(1), the fullest there are, with its keys pressed at random:
 * they must have room.  ../../src/userland/tumble/tumble.c says what is in the file. */
static void
tumble(void)
{
        static uint8_t head[10], b[8192];
        FILE *f = fopen("../../src/userland/tumble/tumble.dat", "rb");
        uint32_t x = 1;
        int scene, k, t, went, len, keys[4], long_[4];

        for (scene = 0; f != NULL && scene < 4 && fread(head, 1, 10, f) == 10; ) {
                len = head[6] | head[7] << 8 | head[8] << 16;
                if (head[1])
                        fseek(f, (ftell(f) + 1023) & ~1023L, SEEK_SET);
                if (head[0] != 50 + scene || len > (int)sizeof b) {
                        fseek(f, len, SEEK_CUR);
                        continue;
                }
                went = fread(b, 1, (size_t)len, f) == (size_t)len;
#define W(i)    (b[2 * (i)] | b[2 * (i) + 1] << 8)
                t = 2 * 17 + 2 * W(16);
                memcpy(q, b + t, n = 8);
                went = went && ask(CARDMCU_PHNEW) == CARDMCU_OK;
                t += 8;
                for (k = 0; k < W(16); k++) {
                        memcpy(q, b + t, n = (size_t)W(17 + k));
                        t += (int)n;
                        went = went && ask(CARDMCU_PHADD) == CARDMCU_OK;
                }
                for (k = 0; k < 4; k++) {
                        keys[k] = t;
                        t += long_[k] = W(12 + k);
                }
                for (t = 0; t < 6000 && went; t++) {
                        x ^= x << 13; x ^= x >> 17; x ^= x << 5;
                        q[n++] = (uint8_t)t;
                        q[n++] = (uint8_t)W(0);
                        if (x % 16 == 0) {
                                memcpy(q + n, b + keys[x >> 8 & 3], (size_t)long_[x >> 8 & 3]);
                                n += (size_t)long_[x >> 8 & 3];
                        }
                        went = ask(CARDMCU_PHSTEP) == CARDMCU_OK && o[1] == W(1);
                }
#undef W
                printf("     %d frames, the store: %lu of %lu\n", t, (unsigned long)phys_used(),
                    (unsigned long)PHYS_STORE);
                is(went, "a world of tumble's has room");
                scene++;
        }
        is(scene == 4, "all four of them");
        if (f != NULL)
                fclose(f);
}

int
main(void)
{
        int k, i, s = 0;

        q[n++] = 1; q[n++] = 1;
        is(ask(CARDMCU_PHSTEP) == CARDMCU_ESLOT, "no step without a world");
        is(fresh() == CARDMCU_OK, "a new world");
        q[n++] = 0;
        ground();
        for (k = 0; k < 8; k++)
                box(300, 324 - 24 * k, 24, 24);
        is(ask(CARDMCU_PHADD) == CARDMCU_OK && l == 2 && o[0] == 8, "eight boxes, one on the other");
        q[n++] = 0;
        box(300, 0, 24, 24);
        is(ask(CARDMCU_PHADD) == CARDMCU_OK && o[0] == 8, "an add that is sent again adds nothing");
        for (k = 0; k < 600; k++) {
                q[n++] = (uint8_t)k; q[n++] = 1;
                s |= ask(CARDMCU_PHSTEP);
        }
        is(s == 0 && o[1] == 8 && y(7) >= 154 && y(7) <= 158, "they stand after 10 seconds");
        q[n++] = (uint8_t)k; q[n++] = 1; q[n++] = PHC_PUSH; q[n++] = 7; w(80); w(-80);
        ask(CARDMCU_PHSTEP);
        memcpy(keep, o, l);
        i = (int)l;
        q[n++] = (uint8_t)k; q[n++] = 1; q[n++] = PHC_PUSH; q[n++] = 7; w(80); w(-80);
        ask(CARDMCU_PHSTEP);
        is((int)l == i && memcmp(keep, o, l) == 0, "a step that is sent again is not done again");

        /* A world that is told of first and worked out after is the same world. */
        for (k = 0; k < 2; k++) {
                fresh();
                q[n++] = 0;
                ground();
                box(300, 100, 24, 24); box(310, 60, 24, 24);
                ask(CARDMCU_PHADD);
                for (i = 0; i < 90 + k; i++) {
                        q[n++] = (uint8_t)i; q[n++] = k ? 0x81 : 1;
                        s |= ask(CARDMCU_PHSTEP);
                        if (i % 3)
                                phys_work();
                }
                if (k == 0)
                        memcpy(keep, o, i = (int)l);
        }
        is(s == 0 && memcmp(keep + 1, o + 1, l - 1) == 0, "with the answer first, a step later, it is the same");

        fresh();
        q[n++] = 0;
        box(300, 100, 20, 20);
        q[n++] = PH_ROPE; q[n++] = 0xff; q[n++] = 0; w(24); w(300); w(50); w(0); w(0); w(120); w(0);
        ask(CARDMCU_PHADD);
        for (k = i = 0; k < 200; k++) {
                q[n++] = (uint8_t)k; q[n++] = 2;
                ask(CARDMCU_PHSTEP);
                i += o[8 + 8 * o[7]];
        }
        is(i == 1 && y(0) > 400, "a rope that bears less breaks, and says so once");

        fresh();
        for (k = 0; k < 200 && !s; k++) {
                q[n++] = (uint8_t)k;
                box(100 + 5 * k, 100, 10, 10);
                s = ask(CARDMCU_PHADD);
        }
        is(s == CARDMCU_EARGS && k == PHYS_BODIES + 1, "no more bodies than there is room for");

        /* Anything at all, in worlds of all kinds; what it says does not matter. */
        for (k = 0; k < 60000; k++) {
                static const uint8_t len[] = { 0, 17, 15, 20, 13, 17 };
                int kind;

                if (rnd() % 40 == 0) {
                        fresh();
                        if (rnd() % 4 == 0) {
                                for (i = 0; i < 8; i++)
                                        q[n++] = (uint8_t)rnd();
                                ask(CARDMCU_PHNEW);
                        }
                }
                if (rnd() % 3) {
                        q[n++] = (uint8_t)rnd();
                        for (i = rnd() % 12; i > 0; i--) {
                                int c = rnd() % 13;

                                kind = c < 5 ? c : c + 11;
                                q[n++] = (uint8_t)kind;
                                for (s = 1; s < len[c < 5 ? c : 5]; s++)
                                        q[n++] = (uint8_t)(rnd() % 3 ? rnd() % 12 : rnd());
                        }
                        if (rnd() % 8 == 0)
                                n -= rnd() % (n + 1);
                        ask(CARDMCU_PHADD);
                } else {
                        q[n++] = (uint8_t)rnd();
                        q[n++] = (uint8_t)(rnd() % 9 | (rnd() & 0x80));
                        for (i = rnd() % 5; i > 0; i--) {
                                q[n++] = (uint8_t)(rnd() % 8);
                                for (s = 0; s < 5; s++)
                                        q[n++] = (uint8_t)(rnd() % 2 ? rnd() % 20 : rnd());
                        }
                        ask(CARDMCU_PHSTEP);
                }
        }
        is(fresh() == CARDMCU_OK, "60,000 requests of nonsense, and then a new world");
        tumble();
        printf("the store: %lu of %lu\n", (unsigned long)phys_used(), (unsigned long)PHYS_STORE);
        return bad != 0;
}
