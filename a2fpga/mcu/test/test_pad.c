/*
 * test_pad.c -- core/pad.c: what a DualSense sends and what it is sent.
 * SPDX-License-Identifier: MIT
 */
#include <stdio.h>
#include <string.h>

#include "cardmcu.h"
#include "pad.h"

static int checks, failed;
#define CHECK(x) (checks++, (x) ? 0 : (failed++, printf("%s:%d: %s\n", __FILE__, __LINE__, #x)))

/* A report as one gave it, nothing touched: sticks 7d 80 82 80, its battery full. */
static const uint8_t rest[64] = {
        0x01, 0x7d, 0x80, 0x82, 0x80, 0x00, 0x00, 0x9f, 0x08, 0x00, 0x00, 0x00, 0x9c, 0x5b, 0x9d, 0xa3,
        0x00, 0x00, 0xfd, 0xff, 0x00, 0x00, 0xf4, 0xfe, 0xbc, 0x19, 0x40, 0xec, 0x4f, 0x92, 0xa7, 0x0c,
        0xfa, 0x81, 0x51, 0x36, 0x2d, 0x80, 0x00, 0x00, 0x00, 0x89, 0x09, 0x09, 0x00, 0x00, 0x00, 0x00,
        0x00, 0x4b, 0x97, 0xa7, 0x0c, 0x29, 0x08, 0x00, 0x34, 0x9f, 0x60, 0xd5, 0x1f, 0x10, 0xf5, 0x34 };
static uint8_t r[64], ev[7], out[PAD_OUT];
static uint32_t t;

static void
fresh(void)
{
        pad_init();
        memcpy(r, rest, sizeof r);
        t = 1000;
}

/* Everything that is to be said by the time `ms' later; the last of each kind. */
static uint8_t last[5][7];
static int said[5], seen;                /* and every button in between */
static void
pass(int ms)
{
        int k;

        memset(said, 0, sizeof said);
        for (; ms > 0; ms--, t++)
                while ((k = pad_event(ev, t)) != 0) {
                        CHECK(k == PAD_EV_STICKS || k == PAD_EV_REST);
                        memcpy(last[k], ev, 7);
                        said[k]++;
                        if (k == PAD_EV_STICKS)
                                seen |= ev[1] | ev[2] << 8;
                }
}
#define S last[PAD_EV_STICKS]
#define B (S[1] | S[2] << 8)
#define R last[PAD_EV_REST]

static void
plugging(void)
{
        fresh();
        CHECK(pad_known(0x054c, 0x0ce6) && pad_known(0x054c, 0x0df2) && !pad_known(0x046d, 0xc077));
        pass(3000);
        CHECK(said[3] == 0 && said[4] == 0);            /* nobody there, nothing said */
        CHECK(pad_plug(5, 0x0ce6, 0x0630) == 0);
        pass(1);
        CHECK(said[3] == 1 && said[4] == 1);
        CHECK(S[0] == PAD_THERE && R[0] == PAD_THERE);
        CHECK(pad_plug(2, 0x0ce6, 0) == 1);
        CHECK(pad_plug(3, 0x0ce6, 0) == -1);
        pass(1);
        CHECK(S[0] == (PAD_THERE | 1));
        pad_unplug(5);
        pass(20);
        CHECK(said[3] >= 1);
        CHECK(pad_plug(3, 0x0ce6, 0) == 0);                     /* its place is free */
        pad_unplug(2);
        pass(1200);
        CHECK(S[0] == PAD_THERE);                       /* of number 1 no more is heard */
        pad_unplug(3);
        pass(300);
        CHECK(S[0] == 0 && B == 0);
        pad_unplug(3);
        pad_unplug(7);
        pad_report(3, rest, 64);
        pass(2000);
        CHECK(said[3] == 0);
}

static void
resting(void)
{
        int i;

        fresh();
        pad_plug(0, 0x0ce6, 0);
        pad_report(0, r, 64);
        pass(300);
        CHECK(B == 0 && S[3] == 0 && S[4] == 0 && S[5] == 0 && S[6] == 0);
        CHECK(R[1] == 0 && R[2] == 0);
        CHECK(R[3] == 0xff && R[4] == 0xff && R[5] == 0xff);
        CHECK(R[6] == (9 | 0x40));                      /* full */
        /* A hand near the sticks says nothing, and once a second all is said again. */
        pass(900);
        for (i = 0; i < 1000; i++) {
                r[1] = 0x7c + i % 5;
                r[4] = 0x84 - i % 7;
                r[7]++;
                pad_report(0, r, 64);
                pass(1);
                CHECK(said[3] <= 1);
                CHECK(S[3] == 0 && S[6] == 0);
        }
        pass(1000);
        CHECK(said[3] == 1 && said[4] == 1);
}

static void
buttons(void)
{
        static const struct { int at, bit; int is; } b[] = {
                { 8, 0x10, PAD_SQUARE }, { 8, 0x20, PAD_CROSS }, { 8, 0x40, PAD_CIRCLE },
                { 8, 0x80, PAD_TRIANGLE }, { 9, 1, PAD_L1 }, { 9, 2, PAD_R1 }, { 9, 4, PAD_L2 },
                { 9, 8, PAD_R2 }, { 9, 0x10, PAD_CREATE }, { 9, 0x20, PAD_OPTIONS },
                { 9, 0x40, PAD_L3 }, { 9, 0x80, PAD_R3 } };
        static const int hat[9] = { PAD_UP, PAD_UP | PAD_RIGHT, PAD_RIGHT, PAD_RIGHT | PAD_DOWN,
                PAD_DOWN, PAD_DOWN | PAD_LEFT, PAD_LEFT, PAD_LEFT | PAD_UP, 0 };
        unsigned i;

        fresh();
        pad_plug(1, 0x0ce6, 0);
        for (i = 0; i < sizeof b / sizeof b[0]; i++) {
                memcpy(r, rest, 64);
                r[b[i].at] |= b[i].bit;
                pad_report(1, r, 64);
                pass(20);
                CHECK(B == b[i].is && S[0] == PAD_THERE);
        }
        for (i = 0; i < 16; i++) {
                memcpy(r, rest, 64);
                r[8] = i;
                pad_report(1, r, 64);
                pass(20);
                CHECK(B == (i < 9 ? hat[i] : 0));
        }
        memcpy(r, rest, 64);
        r[10] = 1; pad_report(1, r, 64); pass(20); CHECK(S[0] == (PAD_THERE | PAD_PS));
        r[10] = 2; pad_report(1, r, 64); pass(20); CHECK(S[0] == (PAD_THERE | PAD_TOUCH));
        r[10] = 4; pad_report(1, r, 64); pass(20); CHECK(S[0] == (PAD_THERE | PAD_MUTE) && B == 0);
        /* A press as short as one report, 4 ms, is heard of; and so is its end. */
        r[10] = 0; pad_report(1, r, 64); pass(200);
        r[8] = 0x28; pad_report(1, r, 64); pass(1);
        CHECK(said[3] == 1 && B == PAD_CROSS);
        r[8] = 0x08; pad_report(1, r, 64); pass(20);
        CHECK(said[3] == 1 && B == 0);
        /* Even if all of it falls between two events, whenever that is. */
        for (i = 0; i < 40; i++) {
                r[8] = 0x48; pad_report(1, r, 64); pass(1 + (int)i % 20);
                r[8] = 0x08; pad_report(1, r, 64); pass(4);
                seen = 0;
                r[8] = 0x28; pad_report(1, r, 64); pass(4);
                r[8] = 0x08; pad_report(1, r, 64); pass(31);
                CHECK((seen & PAD_CROSS) && B == 0);
        }
        /* What was said last is said again after a tenth of a second, for one can be lost. */
        pass(200);
        r[8] = 0x88; pad_report(1, r, 64); pass(20); CHECK(said[3] == 1);
        pass(200); CHECK(said[3] == 1 && B == PAD_TRIANGLE);
        /* Not another report, nor half of one. */
        r[0] = 2; r[8] = 0x08; pad_report(1, r, 64); r[0] = 1; pad_report(1, r, 10); pass(20);
        CHECK(B == PAD_TRIANGLE);
}

static void
sticks(void)
{
        int v, w, was = -200;

        fresh();
        pad_plug(0, 0x0ce6, 0);
        for (v = 0; v < 256; v++) {
                r[1] = v; r[2] = 255 - v; r[3] = v; r[4] = v;
                pad_report(0, r, 64);
                pass(16);
                w = (int8_t)S[3];
                CHECK(w >= was && w >= -127 && w <= 127);
                CHECK(v < 118 || v > 137 || w == 0);
                CHECK((int8_t)S[5] == w && (int8_t)S[6] == w);
                was = w;
                if (v == 0)
                        CHECK(w == -127 && (int8_t)S[4] == 127);
                if (v == 255)
                        CHECK(w == 127 && (int8_t)S[4] == -127);
        }
        CHECK((int8_t)S[3] == 127);
        /* The triggers, all the way. */
        for (v = 0; v < 256; v += 5) {
                r[5] = v; r[6] = 255 - v;
                pad_report(0, r, 64);
                pass(16);
                CHECK(R[1] >= v - 1 && R[1] <= v + 1 && R[2] >= 254 - v && R[2] <= 256 - v);
        }
        r[5] = 0; r[6] = 0xff; pad_report(0, r, 64); pass(16); CHECK(R[1] == 0 && R[2] == 255);
        /* A finger at 1,919 by 1,079, then gone. */
        r[33] = 0x05; r[34] = 0x7f; r[35] = 0x77; r[36] = 0x43;
        pad_report(0, r, 64); pass(16);
        CHECK((R[3] | (R[4] & 15) << 8) == 1919 && (R[4] >> 4 | R[5] << 4) == 1079);
        r[33] |= 0x80; pad_report(0, r, 64); pass(16);
        CHECK(R[3] == 0xff && R[4] == 0xff && R[5] == 0xff);
        /* A battery at a half, charging; and used. */
        r[53] = 0x15; pad_report(0, r, 64); pass(16); CHECK(R[6] == (5 | 0x80));
        r[53] = 0x05; pad_report(0, r, 64); pass(16); CHECK(R[6] == 5);
        /* No more than one event of a kind in 15 ms, whatever happens. */
        for (w = v = 0; v < 300; v++) {
                r[1] = v * 37; r[5] = v * 41;
                pad_report(0, r, 64);
                pass(1);
                w += said[3] + said[4];
        }
        CHECK(w >= 36 && w <= 42);
}

static uint8_t q[PAD_FEEL];
static int
want(int which)
{
        q[1] = which;
        return pad_request(q, PAD_FEEL, t);
}

static void
feeling(void)
{
        int k;

        fresh();
        memset(q, 0, sizeof q);
        CHECK(want(PAD_LIGHT) == CARDMCU_EFAIL);         /* nobody there */
        pad_plug(4, 0x0ce6, 0x0630);
        /* The first thing it is told: the light is ours, and who it is. */
        CHECK(pad_output(4, out, t) == PAD_OUT);
        CHECK(out[0] == 2 && (out[39] & 2) && out[42] == 2);
        CHECK(pad_output(4, out, t) == PAD_OUT && (out[2] & 0x14) == 0x14 && out[44] == 4);
        CHECK(pad_output(4, out, t) == 0);
        CHECK(pad_output(3, out, t) == 0 && pad_output(0, out, t) == 0);

        q[2] = 200; q[3] = 90; q[4] = 30;               /* half a second */
        CHECK(want(PAD_RUMBLE) == CARDMCU_OK);
        CHECK(pad_output(4, out, t) == PAD_OUT);
        CHECK(out[1] == 2 && out[2] == 0 && out[39] == 4 && out[3] == 90 && out[4] == 200);
        CHECK(pad_output(4, out, t + 499) == 0);
        CHECK(pad_output(4, out, t + 500) == PAD_OUT && out[1] == 2 && out[3] == 0 && out[4] == 0);
        CHECK(pad_output(4, out, t + 9000) == 0);
        q[4] = 0;                                       /* nobody says for how long */
        CHECK(want(PAD_RUMBLE) == 0 && pad_output(4, out, t) == PAD_OUT);
        CHECK(pad_output(4, out, t + 4249) == 0 && pad_output(4, out, t + 4250) == PAD_OUT && out[4] == 0);

        q[5] = 1; q[6] = 2; q[7] = 3; q[8] = 0x15; q[17] = 1;
        CHECK(want(PAD_LIGHT | PAD_PLAYER | PAD_MUTELIGHT) == 0 && pad_output(4, out, t) == PAD_OUT);
        CHECK(out[1] == 0 && out[2] == 0x15 && out[39] == 0);
        CHECK(out[45] == 1 && out[46] == 2 && out[47] == 3 && out[44] == 0x15 && out[9] == 1);

        /* The triggers: right at 11, left at 22, eleven bytes each. */
        q[9] = PAD_RESIST; q[10] = 0; q[11] = 8; q[12] = 0;
        CHECK(want(PAD_LTRIGGER) == 0 && pad_output(4, out, t) == PAD_OUT);
        CHECK(out[1] == 8 && out[22] == 0x21 && out[23] == 0xff && out[24] == 0x03);
        CHECK(out[25] == 0xff && out[26] == 0xff && out[27] == 0xff && out[28] == 0x3f && out[29] == 0);
        CHECK(out[11] == 0);
        q[13] = PAD_RESIST; q[14] = 5; q[15] = 3; q[16] = 0;
        CHECK(want(PAD_RTRIGGER) == 0 && pad_output(4, out, t) == PAD_OUT);
        CHECK(out[1] == 4 && out[11] == 0x21 && out[12] == 0xe0 && out[13] == 0x03);
        CHECK((out[14] | out[15] << 8 | (uint32_t)out[16] << 16 | (uint32_t)out[17] << 24) ==
            (2u << 15 | 2u << 18 | 2u << 21 | 2u << 24 | 2u << 27));
        q[13] = PAD_SNAP; q[14] = 2; q[15] = 5; q[16] = 8;
        CHECK(want(PAD_RTRIGGER) == 0 && pad_output(4, out, t) == PAD_OUT);
        CHECK(out[11] == 0x25 && out[12] == 0x24 && out[13] == 0 && out[14] == 7 && out[15] == 0);
        q[13] = PAD_BUZZ; q[14] = 9; q[15] = 8; q[16] = 40;
        CHECK(want(PAD_RTRIGGER) == 0 && pad_output(4, out, t) == PAD_OUT);
        CHECK(out[11] == 0x26 && out[12] == 0 && out[13] == 2 && out[17] == 0x38 && out[20] == 40);
        q[13] = PAD_FREE;
        CHECK(want(PAD_RTRIGGER) == 0 && pad_output(4, out, t) == PAD_OUT);
        CHECK(out[1] == 4 && out[11] == 5 && out[12] == 0);

        /* What it does not know it refuses, and nothing of that request is done. */
        for (k = 0; k < 5; k++) {
                static const uint8_t no[5][4] = { { 4, 0, 0, 0 }, { PAD_RESIST, 10, 1, 0 },
                        { PAD_RESIST, 0, 9, 0 }, { PAD_SNAP, 5, 5, 1 }, { PAD_SNAP, 1, 5, 1 } };
                memcpy(q + 13, no[k], 4);
                CHECK(want(PAD_RTRIGGER | PAD_LIGHT) == CARDMCU_EARGS && pad_output(4, out, t) == 0);
        }
        CHECK(pad_request(q, PAD_FEEL - 1, t) == CARDMCU_EARGS);
        q[0] = 2; CHECK(want(PAD_LIGHT) == CARDMCU_EARGS);
        q[0] = 1; CHECK(want(PAD_LIGHT) == CARDMCU_EFAIL);
        q[0] = 0; CHECK(want(0x40) == CARDMCU_EARGS);

        /* All off, as when a game has ended. */
        q[2] = 9; CHECK(want(PAD_RUMBLE) == 0);
        CHECK(want(PAD_ALLOFF) == 0 && pad_output(4, out, t) == PAD_OUT);
        CHECK(out[1] == 0x0e && out[3] == 0 && out[4] == 0 && out[11] == 5 && out[22] == 5);
        CHECK(out[2] == 0x15 && out[44] == 4 && out[9] == 0);
        CHECK(pad_output(4, out, t + 9000) == 0);

        /* One with a program of its own from before 2.21 is asked for rumble in another place. */
        pad_unplug(4);
        pad_plug(4, 0x0ce6, 0x0214);
        while (pad_output(4, out, t))
                ;
        q[2] = 200; q[3] = 90; q[4] = 9;
        CHECK(want(PAD_RUMBLE) == 0 && pad_output(4, out, t) == PAD_OUT && out[1] == 3 && out[39] == 0);
}

/* Without a map that is sent it is as it always was; with one its buttons are, and the rest stays. */
static void
mapping(void)
{
        /* a:b2, b:b1, lefttrigger:a4, leftx:a1, touchpad:b0, by the numbers of joy.map(5) */
        uint8_t m[PADMAP] = { 0x4c, 0x05, 0xe6, 0x0c }, raw[PADRAW], which = 0, was[7];

        fresh();
        pad_plug(4, 0x0ce6, 0);
        r[8] = 0x22;                            /* right, cross */
        r[9] = 0x81;                            /* L1, the right stick */
        r[10] = 5;                              /* PS and mute */
        r[1] = 255; r[2] = 0; r[5] = 9; r[6] = 200;
        r[33] = 1; r[34] = 0x20; r[35] = 0xc3; r[36] = 0x21;
        pad_report(4, r, sizeof r);
        pass(50);
        CHECK(B == (PAD_RIGHT | PAD_CROSS | PAD_L1 | PAD_R3) && S[0] == (PAD_THERE | PAD_PS | PAD_MUTE));
        memcpy(was, S, 7);
        CHECK(pad_raw(&which, 1, raw) == CARDMCU_OK && raw[2] == 0xe6 && raw[4] == PADIS_SONY && raw[5] == 1 &&
            raw[6] == 15 && raw[7] == 6 && raw[8] == 0x12 && raw[9] == 0x58 && raw[16] == 2);
        m[4 + MAP_CROSS] = 3; m[4 + MAP_CIRCLE] = 2; m[4 + MAP_L2] = FROM_AXIS + 4 * 4;
        m[4 + MAP_LX] = FROM_AXIS + 4 + 3; m[4 + MAP_LX + 1] = FROM_AXIS + 4 + 2; m[4 + MAP_TOUCH] = 5;
        CHECK(pad_map(m, sizeof m) == CARDMCU_OK);
        pad_report(4, r, sizeof r);
        pass(50);
        CHECK(B == (PAD_CIRCLE | PAD_L2) && S[0] == (PAD_THERE | PAD_TOUCH) && (int8_t)S[3] == -127 && S[4] == 0);
        CHECK(R[1] == 200 && R[2] == 0 && R[3] == 0x20 && R[4] == 0xc3 && R[5] == 0x21 && R[6] == 0x49);
        CHECK(pad_map(m, 0) == CARDMCU_OK);
        pad_report(4, r, sizeof r);
        pass(50);
        CHECK(memcmp(S, was, 7) == 0);
        m[2] = 0xf2; m[3] = 0x0d;               /* an Edge's is not this one's */
        CHECK(pad_map(m, sizeof m) == CARDMCU_OK && pad_raw(&which, 1, raw) == CARDMCU_OK && raw[5] == 1);
}

int
main(void)
{
        plugging();
        resting();
        buttons();
        sticks();
        feeling();
        mapping();
        printf("test_pad: %d checks, %d failed\n", checks, failed);
        return failed != 0;
}
