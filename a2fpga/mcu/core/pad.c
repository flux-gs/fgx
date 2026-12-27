/*
 * pad.c -- game controllers: see pad.h.
 * SPDX-License-Identifier: MIT
 *
 * A DualSense's reports, as Linux's drivers/hid/hid-playstation.c has them: what it sends,
 * number 1, is there struct dualsense_input_report, and what it is sent, number 2,
 * dualsense_output_report_common.  The eleven bytes of a trigger are as John "Nielk1" Klein's
 * TriggerEffectGenerator (MIT license) works them out.  None of either's code is here.
 */
#include <string.h>

#include "cardmcu.h"
#include "pad.h"

#define EVERY           15              /* ms: FGX looks 60 times a second */
#define AGAIN           100             /* ms */
#define ANYWAY          1000            /* ms: FGX may have started since */
#define MIDDLE          10              /* a stick that is left alone is not quite there */
#define LONGEST         255             /* 60ths of a second, of a rumble */

/* Of the output report: offsets, and bits in its three bytes of flags. */
#define OUT_FLAGS       1
#define  RUMBLE_OLD     0x01
#define  RUMBLE         0x02
#define  RIGHT          0x04
#define  LEFT           0x08
#define OUT_FLAGS1      2
#define  MUTELIGHT      0x01
#define  LIGHT          0x04
#define  PLAYER         0x10
#define OUT_WEAK        3
#define OUT_STRONG      4
#define OUT_MUTELIGHT   9
#define OUT_RIGHT       11
#define OUT_LEFT        22
#define OUT_FLAGS2      39
#define  SETUP          0x02
#define  RUMBLE_NEW     0x04
#define OUT_SETUP       42
#define OUT_PLAYER      44
#define OUT_COLOR       45
#define NEW_RUMBLE      0x0215          /* 2.21 */

#define SAID            2               /* kinds of event */

static struct pad {
        int input;                      /* and one more: 0, nobody */
        uint16_t version;
        uint8_t now[SAID][7];           /* what is so */
        uint8_t brief[3];               /* and what was, since the last event */
        struct { uint8_t what[7]; uint8_t begun, again; uint32_t when; } told[SAID];
        /* for it */
        uint8_t setup, todo;            /* PAD_RUMBLE and so on */
        uint8_t strong, weak, color[3], lights, mute, trigger[2][11];
        uint8_t rumbles;
        uint32_t since, ends;
} pads[PADS];

static struct pad *
of(int input)
{
        int k;

        for (k = 0; k < PADS; k++)
                if (input >= 0 && pads[k].input == input + 1)
                        return &pads[k];
        return NULL;
}

void
pad_init(void)
{
        memset(pads, 0, sizeof pads);
}

int
pad_known(uint16_t vendor, uint16_t product)
{
        return vendor == 0x054c && (product == 0x0ce6 || product == 0x0df2);
}

/* As it is when nobody wants anything: who it is, and no more. */
static void
plain(struct pad *d)
{
        int k = (int)(d - pads);

        d->strong = d->weak = d->rumbles = d->mute = 0;
        memset(d->color, 0, sizeof d->color);
        d->color[k == 0 ? 2 : 0] = 64;          /* blue, and red */
        d->lights = k == 0 ? 0x04 : 0x0a;
        memset(d->trigger, 0, sizeof d->trigger);
        d->trigger[0][0] = d->trigger[1][0] = 0x05;
}

int
pad_plug(int input, uint16_t version)
{
        struct pad *d;
        int k;

        for (k = 0; k < PADS && pads[k].input != 0; k++)
                ;
        if (k == PADS || input < 0)
                return -1;
        d = &pads[k];
        memset(d, 0, sizeof *d);
        d->input = input + 1;
        d->version = version;
        d->now[0][0] = d->now[1][0] = (uint8_t)(PAD_THERE | k);
        d->now[1][3] = d->now[1][4] = d->now[1][5] = 0xff;
        plain(d);
        d->setup = 1;
        d->todo = PAD_LIGHT | PAD_PLAYER;
        return k;
}

/* Its last word is that it is gone. */
void
pad_unplug(int input)
{
        struct pad *d = of(input);

        if (d == NULL)
                return;
        d->input = 0;
        memset(d->now, 0, sizeof d->now);
        memset(d->brief, 0, sizeof d->brief);
        d->now[0][0] = d->now[1][0] = (uint8_t)(d - pads);
        d->now[1][3] = d->now[1][4] = d->now[1][5] = 0xff;
}

/* 0 to 255, -127 to 127 with some room about the middle, unless it is as good as before. */
static uint8_t
stick(int raw, uint8_t was)
{
        int v = raw - 128;

        v = v < -127 ? -127 : v;
        v = v > MIDDLE ? (v - MIDDLE) * 127 / (127 - MIDDLE) :
            v < -MIDDLE ? (v + MIDDLE) * 127 / (127 - MIDDLE) : 0;
        if (v != 0 && v != 127 && v != -127 && v - (int8_t)was < 2 && v - (int8_t)was > -2)
                return was;
        return (uint8_t)(int8_t)v;
}

static uint8_t
pull(int raw, uint8_t was)
{
        return raw != 0 && raw != 255 && raw - was < 2 && raw - was > -2 ? was : (uint8_t)raw;
}

void
pad_report(int input, const uint8_t *p, size_t n)
{
        static const uint8_t hat[8] = { PAD_UP, PAD_UP | PAD_RIGHT, PAD_RIGHT, PAD_RIGHT | PAD_DOWN,
                PAD_DOWN, PAD_DOWN | PAD_LEFT, PAD_LEFT, PAD_LEFT | PAD_UP };
        struct pad *d = of(input);
        uint8_t *a, *b;
        int k;

        if (d == NULL || n < 54 || p[0] != 1)
                return;
        a = d->now[0];
        b = d->now[1];
        a[0] = (uint8_t)((a[0] & (PAD_THERE | 3)) | (p[10] & 7) << 2);
        a[1] = (uint8_t)((p[8] & 15) < 8 ? hat[p[8] & 15] : 0);
        a[1] |= (uint8_t)((p[8] & 0x20 ? PAD_CROSS : 0) | (p[8] & 0x40 ? PAD_CIRCLE : 0) |
            (p[8] & 0x10 ? PAD_SQUARE : 0) | (p[8] & 0x80 ? PAD_TRIANGLE : 0));
        a[2] = p[9];                            /* PAD_L1 and on are in its order */
        for (k = 0; k < 4; k++)
                a[3 + k] = stick(p[1 + k], a[3 + k]);
        for (k = 0; k < 3; k++)
                d->brief[k] |= a[k];
        b[1] = pull(p[5], b[1]);
        b[2] = pull(p[6], b[2]);
        if (p[33] & 0x80)
                b[3] = b[4] = b[5] = 0xff;
        else
                memcpy(b + 3, p + 34, 3);       /* across 12 bits, down 12 */
        k = p[53] >> 4;
        b[6] = (uint8_t)((p[53] & 15) > 10 ? 10 : p[53] & 15);
        b[6] |= k == 1 ? 0x80 : k == 2 ? 0x40 : 0;
}

/* The card may have no room for an event, and then it is lost.  So each has all there is
 * to say of its kind, and after a change it is said again. */
int
pad_event(uint8_t event[7], uint32_t now)
{
        uint8_t is[7];
        uint32_t ago;
        int i, k, n;

        for (i = 0; i < PADS; i++)
                for (k = 0; k < SAID; k++) {
                        ago = now - pads[i].told[k].when;
                        if (pads[i].input == 0 && !pads[i].told[k].begun)
                                continue;               /* gone, and that has been said */
                        if (pads[i].told[k].begun && ago < EVERY)
                                continue;
                        memcpy(is, pads[i].now[k], 7);
                        if (k == 0)                     /* a press that is over already */
                                for (n = 0; n < 3; n++)
                                        is[n] |= pads[i].brief[n];
                        if (!pads[i].told[k].begun || memcmp(is, pads[i].told[k].what, 7) != 0)
                                pads[i].told[k].again = 1;
                        else if (ago >= AGAIN && pads[i].told[k].again) {
                                pads[i].told[k].again = 0;
                                if (pads[i].input == 0)
                                        pads[i].told[k].begun = 0;
                        } else if (ago < ANYWAY)
                                continue;
                        if (pads[i].input != 0 || pads[i].told[k].again)
                                pads[i].told[k].begun = 1;
                        if (k == 0)
                                memset(pads[i].brief, 0, sizeof pads[i].brief);
                        memcpy(pads[i].told[k].what, is, 7);
                        pads[i].told[k].when = now;
                        memcpy(event, is, 7);
                        return k == 0 ? PAD_EV_STICKS : PAD_EV_REST;
                }
        return 0;
}

/* ---- what a program wants ---- */

/* Eleven bytes for a trigger: -1 if it cannot. */
static int
effect(uint8_t *t, int kind, int a, int b, int c)
{
        uint32_t force = 0;
        int k, zones = 0;

        memset(t, 0, 11);
        t[0] = 0x05;
        switch (kind) {
        case PAD_FREE:
                return 0;
        case PAD_RESIST:
        case PAD_BUZZ:
                if (a > 9 || b > 8)
                        return -1;
                if (b == 0 || (kind == PAD_BUZZ && c == 0))
                        return 0;
                for (k = a; k < 10; k++) {              /* ten zones, three bits each */
                        zones |= 1 << k;
                        force |= (uint32_t)(b - 1) << 3 * k;
                }
                t[0] = kind == PAD_RESIST ? 0x21 : 0x26;
                for (k = 0; k < 4; k++)
                        t[3 + k] = (uint8_t)(force >> 8 * k);
                if (kind == PAD_BUZZ)
                        t[9] = (uint8_t)c;
                break;
        case PAD_SNAP:
                if (a < 2 || a > 7 || b <= a || b > 8 || c > 8)
                        return -1;
                if (c == 0)
                        return 0;
                zones = 1 << a | 1 << b;
                t[0] = 0x25;
                t[3] = (uint8_t)(c - 1);
                break;
        default:
                return -1;
        }
        t[1] = (uint8_t)zones;
        t[2] = (uint8_t)(zones >> 8);
        return 0;
}

int
pad_request(const uint8_t *p, size_t n, uint32_t now)
{
        uint8_t left[11], right[11];
        struct pad *d;
        int which;

        if (n != PAD_FEEL || p[0] >= PADS || (p[1] & 0x40) != 0)
                return CARDMCU_EARGS;
        which = p[1];
        if (((which & PAD_LTRIGGER) && effect(left, p[9], p[10], p[11], p[12]) < 0) ||
            ((which & PAD_RTRIGGER) && effect(right, p[13], p[14], p[15], p[16]) < 0))
                return CARDMCU_EARGS;
        d = &pads[p[0]];
        if (d->input == 0)
                return CARDMCU_EFAIL;
        if (which & PAD_ALLOFF) {
                plain(d);
                d->todo = 0x3f;
        }
        if (which & PAD_RUMBLE) {
                d->strong = p[2];
                d->weak = p[3];
                d->rumbles = d->strong != 0 || d->weak != 0;
                d->since = now;
                d->ends = (uint32_t)(p[4] != 0 ? p[4] : LONGEST) * 1000 / 60;
        }
        if (which & PAD_LIGHT)
                memcpy(d->color, p + 5, 3);
        if (which & PAD_PLAYER)
                d->lights = p[8] & 0x1f;
        if (which & PAD_LTRIGGER)
                memcpy(d->trigger[0], left, sizeof left);
        if (which & PAD_RTRIGGER)
                memcpy(d->trigger[1], right, sizeof right);
        if (which & PAD_MUTELIGHT)
                d->mute = p[17] > 2 ? 2 : p[17];
        d->todo |= which & 0x3f;
        return CARDMCU_OK;
}

int
pad_output(int input, uint8_t out[PAD_OUT], uint32_t now)
{
        struct pad *d = of(input);

        if (d == NULL)
                return 0;
        if (d->rumbles && now - d->since >= d->ends) {
                d->strong = d->weak = d->rumbles = 0;
                d->todo |= PAD_RUMBLE;
        }
        if (!d->setup && d->todo == 0)
                return 0;
        memset(out, 0, PAD_OUT);
        out[0] = 2;
        if (d->setup) {                         /* its own play with the light ends first */
                d->setup = 0;
                out[OUT_FLAGS2] = SETUP;
                out[OUT_SETUP] = 2;
                return 1;
        }
        if (d->todo & PAD_RUMBLE) {
                out[OUT_FLAGS] |= RUMBLE;
                if (d->version == 0 || d->version >= NEW_RUMBLE)
                        out[OUT_FLAGS2] |= RUMBLE_NEW;
                else
                        out[OUT_FLAGS] |= RUMBLE_OLD;
                out[OUT_WEAK] = d->weak;
                out[OUT_STRONG] = d->strong;
        }
        if (d->todo & PAD_LTRIGGER) {
                out[OUT_FLAGS] |= LEFT;
                memcpy(out + OUT_LEFT, d->trigger[0], 11);
        }
        if (d->todo & PAD_RTRIGGER) {
                out[OUT_FLAGS] |= RIGHT;
                memcpy(out + OUT_RIGHT, d->trigger[1], 11);
        }
        if (d->todo & PAD_LIGHT) {
                out[OUT_FLAGS1] |= LIGHT;
                memcpy(out + OUT_COLOR, d->color, 3);
        }
        if (d->todo & PAD_PLAYER) {
                out[OUT_FLAGS1] |= PLAYER;
                out[OUT_PLAYER] = d->lights;
        }
        if (d->todo & PAD_MUTELIGHT) {
                out[OUT_FLAGS1] |= MUTELIGHT;
                out[OUT_MUTELIGHT] = d->mute;
        }
        d->todo = 0;
        return 1;
}
