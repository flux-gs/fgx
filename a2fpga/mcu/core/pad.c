/*
 * pad.c -- game controllers: see pad.h.
 * SPDX-License-Identifier: MIT
 *
 * A DualSense's reports, as Linux's drivers/hid/hid-playstation.c has them: what it sends,
 * number 1, is there struct dualsense_input_report, and what it is sent, number 2,
 * dualsense_output_report_common.  The eleven bytes of a trigger are as John "Nielk1" Klein's
 * TriggerEffectGenerator (MIT license) works them out.  What an Xbox's sends and is sent is as
 * Linux's drivers/input/joystick/xpad.c has it.  None of anybody's code is here.
 */
#include <string.h>

#include "cardmcu.h"
#include "hidpad.h"
#include "pad.h"

#define EVERY           15              /* ms: FGX looks 60 times a second */
#define AGAIN           100             /* ms */
#define ANYWAY          1000            /* ms: FGX may have started since */
#define MIDDLE          10              /* a stick that is left alone is not quite there */
#define LONGEST         255             /* 60ths of a second, of a rumble */
#define LOOSE           5200            /* of 32767: the sticks of the others are worse */
#define TIGHT           2560            /* a DualSense's, as MIDDLE is */
#define FAR             31700           /* and this is all the way */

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

/* The Xbox One's and its successors' packets: a command, flags, a number, how long. */
#define GIP_ACK         0x01
#define GIP_ANNOUNCE    0x02
#define GIP_POWER       0x05
#define GIP_PROVE       0x06
#define GIP_BUTTON      0x07            /* the one with the X */
#define GIP_RUMBLE      0x09
#define GIP_LIGHT       0x0a
#define GIP_INPUT       0x20
#define  GIP_WANTSACK   0x10
#define  GIP_OWN        0x20
#define  GIP_CLIENT     0x0f            /* 0 the controller; others are things in it or on it */
#define RESTART         1000            /* ms: not sooner after the last start */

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
        uint8_t is;                     /* PADIS_* */
        uint16_t vendor, product;
        uint8_t from, map[MAP_SIZE];    /* 0 a guess, 1 padmaps[], 2 it was sent */
        uint8_t step, number, ack, acked;       /* GIP: how far the start is, packets */
        uint32_t started;
        struct rawpad raw;
        struct hidpad hid;
} pads[PADS];

static uint8_t sent[PADMAPS][PADMAP];   /* a product and a vendor of 0: free */
static uint32_t clock_;                 /* pad_event's time */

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
        memset(sent, 0, sizeof sent);
        clock_ = 0;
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

/* ---- maps ---- */

#define B(n)            ((n) + 1)
#define H(way)          (FROM_HAT + (way))
#define A(n, how)       (FROM_AXIS + 4 * (n) + (how))
#define STICK(n)        A(n, 3), A(n, 2)

/* An Xbox's, by the numbers that decoders here give, which are Linux's. */
static const uint8_t xbox[MAP_SIZE] = { H(0), H(2), H(3), H(1), B(0), B(1), B(2), B(3),
        B(4), B(5), A(2, 0), A(5, 0), B(6), B(7), B(9), B(10), B(8), 0, B(11),
        STICK(0), STICK(1), STICK(3), STICK(4) };
/* A DualSense's, by the numbers of its own: a map that is sent has them. */
static const uint8_t sony[MAP_SIZE] = { H(0), H(2), H(3), H(1), B(1), B(2), B(0), B(3),
        B(4), B(5), A(3, 0), A(4, 0), B(8), B(9), B(10), B(11), B(12), B(13), B(14),
        STICK(0), STICK(1), STICK(2), STICK(5) };
/* And what another may be like. */
static const uint8_t guess[MAP_SIZE] = { H(0), H(2), H(3), H(1), B(0), B(1), B(2), B(3),
        B(4), B(5), B(6), B(7), B(8), B(9), B(10), B(11), B(12), B(13), 0,
        STICK(0), STICK(1), STICK(2), STICK(3) };

static uint16_t
two(const uint8_t *p)
{
        return (uint16_t)(p[0] | p[1] << 8);
}

static void
choose(struct pad *d)
{
        int lo, hi, k;
        uint32_t want = (uint32_t)d->vendor << 16 | d->product, is;

        for (k = 0; k < PADMAPS; k++)
                if (want != 0 && two(sent[k]) == d->vendor && two(sent[k] + 2) == d->product) {
                        memcpy(d->map, sent[k] + 4, MAP_SIZE);
                        d->from = 2;
                        return;
                }
        d->from = 1;
        if (d->is != PADIS_HID) {
                memcpy(d->map, d->is == PADIS_SONY ? sony : xbox, MAP_SIZE);
                return;
        }
        for (lo = 0, hi = npadmaps; lo < hi;) {
                k = (lo + hi) / 2;
                is = (uint32_t)two(padmaps[k]) << 16 | two(padmaps[k] + 2);
                if (is == want) {
                        memcpy(d->map, padmaps[k] + 4, MAP_SIZE);
                        return;
                }
                if (is < want)
                        lo = k + 1;
                else
                        hi = k;
        }
        d->from = 0;
        memcpy(d->map, guess, MAP_SIZE);
}

/* How much of it, 0 to 32767. */
static int32_t
much(const struct rawpad *r, int from)
{
        static const uint8_t way[4] = { HAT_UP, HAT_RIGHT, HAT_DOWN, HAT_LEFT };
        int32_t v;

        if (from == 0)
                return 0;
        if (from <= RAW_BUTTONS)
                return r->button[(from - 1) >> 3] >> ((from - 1) & 7) & 1 ? 32767 : 0;
        if (from >= FROM_HAT && from < FROM_HAT + 4 * RAW_HATS)
                return r->hat[(from - FROM_HAT) >> 2] & way[from & 3] ? 32767 : 0;
        if (from < FROM_AXIS || from >= FROM_AXIS + 4 * RAW_AXES)
                return 0;
        v = r->axis[(from - FROM_AXIS) >> 2];
        switch (from & 3) {
        case 0:
                return (v + 32768) >> 1;
        case 1:
                return (32767 - v) >> 1;
        case 2:
                return v > 0 ? v : 0;
        }
        return v < 0 ? (v == -32768 ? 32767 : -v) : 0;
}

static uint8_t
loose(int32_t v, uint8_t was, int32_t room)
{
        v = v > FAR ? FAR : v < -FAR ? -FAR : v;
        v = v > room ? (v - room) * 127 / (FAR - room) :
            v < -room ? (v + room) * 127 / (FAR - room) : 0;
        if (v != 0 && v != 127 && v != -127 && v - (int8_t)was < 2 && v - (int8_t)was > -2)
                return was;
        return (uint8_t)(int8_t)v;
}

static uint8_t pull(int raw, uint8_t was);

/* What is so now, from what the controller has. */
static void
mapped(struct pad *d)
{
        static const uint8_t flag[3] = { PAD_PS, PAD_TOUCH, PAD_MUTE };
        uint8_t *a = d->now[0], *b = d->now[1];
        int32_t v;
        int k;

        a[0] = (uint8_t)(PAD_THERE | (d - pads) | (d->is == PADIS_SONY ? 0 : d->is == PADIS_HID ? PAD_OTHER : PAD_XBOX));
        a[1] = a[2] = 0;
        b[0] = a[0];
        for (k = 0; k < 16; k++) {
                v = much(&d->raw, d->map[k]);
                if (k == MAP_L2 || k == MAP_R2) {
                        b[1 + k - MAP_L2] = pull(v >> 7, b[1 + k - MAP_L2]);
                        if (v > 32767 / 8)
                                a[1 + (k >> 3)] |= (uint8_t)(1 << (k & 7));
                } else if (v > 32767 / 2)
                        a[1 + (k >> 3)] |= (uint8_t)(1 << (k & 7));
        }
        for (k = 0; k < 3; k++)
                if (much(&d->raw, d->map[MAP_PS + k]) > 32767 / 2)
                        a[0] |= flag[k];
        for (k = 0; k < 4; k++)
                a[3 + k] = loose(much(&d->raw, d->map[MAP_LX + 2 * k + 1]) -
                    much(&d->raw, d->map[MAP_LX + 2 * k]), a[3 + k], d->is == PADIS_SONY ? TIGHT : LOOSE);
        for (k = 0; k < 3; k++)
                d->brief[k] |= a[k];
        if (d->is != PADIS_SONY) {
                b[3] = b[4] = b[5] = 0xff;
                b[6] = 10;                      /* it has the port's power */
        }
}

int
pad_map(const uint8_t *p, size_t n)
{
        int k, at = -1;

        if (n == 0)
                memset(sent, 0, sizeof sent);
        else {
                if (n != PADMAP || (two(p) == 0 && two(p + 2) == 0))
                        return CARDMCU_EARGS;
                for (k = PADMAPS - 1; k >= 0; k--)
                        if (two(sent[k]) == 0 && two(sent[k] + 2) == 0)
                                at = k;
                for (k = 0; k < PADMAPS; k++)
                        if (memcmp(sent[k], p, 4) == 0)
                                at = k;
                if (at < 0)
                        return CARDMCU_EFAIL;
                memcpy(sent[at], p, PADMAP);
        }
        for (k = 0; k < PADS; k++)
                if (pads[k].input != 0)
                        choose(&pads[k]);
        return CARDMCU_OK;
}

int
pad_raw(const uint8_t *p, size_t n, uint8_t out[PADRAW])
{
        const struct pad *d;
        int k;

        if (n != 1 || p[0] >= PADS)
                return CARDMCU_EARGS;
        d = &pads[p[0]];
        if (d->input == 0)
                return CARDMCU_EFAIL;
        memset(out, 0, PADRAW);
        out[0] = (uint8_t)d->vendor;
        out[1] = (uint8_t)(d->vendor >> 8);
        out[2] = (uint8_t)d->product;
        out[3] = (uint8_t)(d->product >> 8);
        out[4] = d->is;
        out[5] = d->from;
        out[6] = d->is == PADIS_HID ? d->hid.buttons : d->is == PADIS_SONY ? 15 : 12;
        out[7] = d->is == PADIS_HID ? d->hid.axes : 6;
        memcpy(out + 8, d->raw.button, 8);
        memcpy(out + 16, d->raw.hat, 2);
        for (k = 0; k < RAW_AXES; k++) {
                out[18 + 2 * k] = (uint8_t)d->raw.axis[k];
                out[19 + 2 * k] = (uint8_t)((uint16_t)d->raw.axis[k] >> 8);
        }
        return CARDMCU_OK;
}

/* ---- coming and going ---- */

int
pad_plug_as(int input, int is, uint16_t vendor, uint16_t product, const uint8_t *desc, size_t n)
{
        struct hidpad hid;
        int k;

        if (is == PADIS_HID && hidpad_parse(&hid, desc, n) < 0)
                return -1;
        if ((k = pad_plug(input, product, 0)) < 0)
                return -1;
        pads[k].is = (uint8_t)is;
        pads[k].vendor = vendor;
        pads[k].product = product;
        pads[k].started = clock_;
        pads[k].todo = 0;
        pads[k].setup = is != PADIS_HID;
        if (is == PADIS_HID)
                pads[k].hid = hid;
        pads[k].now[0][0] |= is == PADIS_HID ? PAD_OTHER : PAD_XBOX;
        pads[k].now[1][0] = pads[k].now[0][0];
        pads[k].now[1][6] = 10;
        pads[k].raw.axis[2] = pads[k].raw.axis[5] = is == PADIS_HID ? 0 : -32768;       /* let go */
        choose(&pads[k]);
        return k;
}

int
pad_plug(int input, uint16_t product, uint16_t version)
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
        d->vendor = 0x054c;
        d->product = product;
        d->now[0][0] = d->now[1][0] = (uint8_t)(PAD_THERE | k);
        d->now[1][3] = d->now[1][4] = d->now[1][5] = 0xff;
        plain(d);
        d->setup = 1;
        d->todo = PAD_LIGHT | PAD_PLAYER;
        choose(d);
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

/* An Xbox 360's report, or a One's from its buttons on: the same things in another order. */
static void
microsoft(struct pad *d, const uint8_t *p)
{
        /* Linux's numbers: A B X Y LB RB back start X left right */
        static const uint8_t one[12] = { 4, 5, 6, 7, 12, 13, 3, 2, 255, 14, 15, 255 };
        static const uint8_t old[12] = { 12, 13, 14, 15, 8, 9, 5, 4, 10, 6, 7, 255 };
        static const uint8_t way[4] = { HAT_UP, HAT_DOWN, HAT_LEFT, HAT_RIGHT };
        const uint8_t *from = d->is == PADIS_GIP ? one : old, *s;
        struct rawpad *r = &d->raw;
        int held = two(p), k, v;

        for (k = 0; k < 12; k++)
                if (from[k] != 255)
                        r->button[k >> 3] = (uint8_t)((r->button[k >> 3] & ~(1 << (k & 7))) |
                            (held >> from[k] & 1) << (k & 7));
        for (r->hat[0] = 0, k = 0; k < 4; k++)
                if (held >> (d->is == PADIS_GIP ? 8 + k : k) & 1)
                        r->hat[0] |= way[k];
        if (d->is == PADIS_GIP) {               /* triggers of 10 bits */
                for (k = 0; k < 2; k++) {
                        v = two(p + 2 + 2 * k);
                        r->axis[2 + 3 * k] = (int16_t)((v > 1023 ? 1023 : v) * 65535 / 1023 - 32768);
                }
                s = p + 6;
        } else {
                r->axis[2] = (int16_t)(p[2] * 257 - 32768);
                r->axis[5] = (int16_t)(p[3] * 257 - 32768);
                s = p + 4;
        }
        for (k = 0; k < 4; k++) {               /* up is more, and here it is less */
                v = (int16_t)two(s + 2 * k);
                r->axis[k + k / 2] = (int16_t)(k & 1 ? ~v : v);
        }
}

static void
other(struct pad *d, const uint8_t *p, size_t n)
{
        switch (d->is) {
        case PADIS_360:
                if (n < 14 || p[0] != 0 || p[1] < 14)
                        return;
                microsoft(d, p + 2);
                break;
        case PADIS_GIP:
                if (n < 4 || (p[1] & GIP_CLIENT) != 0)
                        return;
                if (p[0] == GIP_ANNOUNCE && clock_ - d->started >= RESTART) {
                        d->step = 0;            /* it has begun anew */
                        d->setup = 1;
                        d->started = clock_;
                }
                if (p[0] == GIP_BUTTON && n >= 5) {
                        if (p[1] & GIP_WANTSACK) {      /* or it says it for ever */
                                d->ack = 1;
                                d->acked = p[2];
                        }
                        d->raw.button[1] = (uint8_t)((d->raw.button[1] & ~1) | ((p[4] & 3) != 0));
                } else if (p[0] == GIP_INPUT && n >= 18)
                        microsoft(d, p + 4);
                else
                        return;
                break;
        case PADIS_HID:
                if (!hidpad_read(&d->hid, &d->raw, p, n))
                        return;
                break;
        }
        mapped(d);
}

void
pad_report(int input, const uint8_t *p, size_t n)
{
        static const uint8_t hat[8] = { PAD_UP, PAD_UP | PAD_RIGHT, PAD_RIGHT, PAD_RIGHT | PAD_DOWN,
                PAD_DOWN, PAD_DOWN | PAD_LEFT, PAD_LEFT, PAD_LEFT | PAD_UP };
        static const uint8_t way[8] = { HAT_UP, HAT_UP | HAT_RIGHT, HAT_RIGHT, HAT_RIGHT | HAT_DOWN,
                HAT_DOWN, HAT_DOWN | HAT_LEFT, HAT_LEFT, HAT_LEFT | HAT_UP };
        static const uint8_t place[6] = { 0, 1, 2, 5, 3, 4 };
        struct pad *d = of(input);
        uint8_t *a, *b;
        int k;

        if (d != NULL && d->is != PADIS_SONY) {
                other(d, p, n);
                return;
        }
        if (d == NULL || n < 54 || p[0] != 1)
                return;
        a = d->now[0];
        b = d->now[1];
        if (p[33] & 0x80)
                b[3] = b[4] = b[5] = 0xff;
        else
                memcpy(b + 3, p + 34, 3);       /* across 12 bits, down 12 */
        k = p[53] >> 4;
        b[6] = (uint8_t)((p[53] & 15) > 10 ? 10 : p[53] & 15);
        b[6] |= k == 1 ? 0x80 : k == 2 ? 0x40 : 0;
        for (k = 0; k < 6; k++)
                d->raw.axis[place[k]] = (int16_t)(p[1 + k] * 257 - 32768);
        d->raw.button[0] = (uint8_t)(p[8] >> 4 | p[9] << 4);
        d->raw.button[1] = (uint8_t)(p[9] >> 4 | (p[10] & 7) << 4);
        d->raw.hat[0] = (uint8_t)((p[8] & 15) < 8 ? way[p[8] & 15] : 0);
        if (d->from == 2) {                     /* somebody wants it otherwise */
                mapped(d);
                return;
        }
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
}

/* The card may have no room for an event, and then it is lost.  So each has all there is
 * to say of its kind, and after a change it is said again. */
int
pad_event(uint8_t event[7], uint32_t now)
{
        uint8_t is[7];
        uint32_t ago;
        int i, k, n;

        clock_ = now;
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

/* A packet for a One: n bytes of it. */
static int
gip(struct pad *d, uint8_t *out, int what, int flags, const uint8_t *p, int n)
{
        if (++d->number == 0)
                d->number = 1;
        out[0] = (uint8_t)what;
        out[1] = (uint8_t)flags;
        out[2] = d->number;
        out[3] = (uint8_t)n;
        memcpy(out + 4, p, (size_t)n);
        return 4 + n;
}

/* What it has to be told before it says anything. */
static int
start(struct pad *d, uint8_t *out)
{
        static const uint8_t light[3] = { 0, 1, 0x14 }, prove[2] = { 1, 0 };
        /* Microsoft's One S and Elite 2, if Bluetooth was what they did last. */
        static const uint8_t cable = 0x06;
        static const uint8_t on = 0;

        switch (d->step++) {
        case 0:
                return gip(d, out, GIP_POWER, GIP_OWN, &on, 1);
        case 1:
                if (d->vendor == 0x045e && (d->product == 0x02ea || d->product == 0x0b00)) {
                        gip(d, out, GIP_POWER, GIP_OWN, &cable, 1);
                        out[3] = 15;            /* so it is said, and no more is sent */
                        return 5;
                }
                d->step++;
                /* FALLTHROUGH */
        case 2:
                return gip(d, out, GIP_LIGHT, GIP_OWN, light, 3);
        }
        d->setup = 0;
        return gip(d, out, GIP_PROVE, GIP_OWN, prove, 2);
}

static int
tell(struct pad *d, uint8_t *out)
{
        uint8_t p[9];

        if (d->is == PADIS_HID) {
                d->todo = 0;
                return 0;
        }
        memset(out, 0, PAD_OUT);
        memset(p, 0, sizeof p);
        if (d->is == PADIS_360) {
                if (d->setup) {                 /* the light of its number */
                        d->setup = 0;
                        out[0] = 1;
                        out[1] = 3;
                        out[2] = (uint8_t)(6 + (d - pads));
                        return 3;
                }
                if (!(d->todo & PAD_RUMBLE))
                        return d->todo = 0;
                d->todo = 0;
                out[1] = 8;
                out[3] = d->strong;
                out[4] = d->weak;
                return 8;
        }
        if (d->ack) {
                d->ack = 0;
                p[1] = GIP_BUTTON;
                p[2] = GIP_OWN;
                p[3] = 2;
                gip(d, out, GIP_ACK, GIP_OWN, p, 9);
                out[2] = d->acked;
                return 13;
        }
        if (d->setup)
                return start(d, out);
        if (!(d->todo & PAD_RUMBLE))
                return d->todo = 0;
        d->todo = 0;
        p[1] = 0x0f;                            /* all four motors; the triggers' stay still */
        p[4] = d->strong >> 1;
        p[5] = d->weak >> 1;
        p[6] = p[8] = 0xff;                     /* until it is told to end */
        return gip(d, out, GIP_RUMBLE, 0, p, 9);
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
        if (!d->setup && d->todo == 0 && !d->ack)
                return 0;
        if (d->is != PADIS_SONY)
                return tell(d, out);
        memset(out, 0, PAD_OUT);
        out[0] = 2;
        if (d->setup) {                         /* its own play with the light ends first */
                d->setup = 0;
                out[OUT_FLAGS2] = SETUP;
                out[OUT_SETUP] = 2;
                return PAD_OUT;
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
        return PAD_OUT;
}
