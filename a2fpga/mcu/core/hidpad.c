/*
 * hidpad.c -- joysticks and gamepads by their report descriptors: see hidpad.h.
 * SPDX-License-Identifier: MIT
 *
 * The descriptor and the reports come from whatever is plugged in, so nothing in them is
 * believed: a length ends the walk, and a field outside of the report is not there.
 */
#include <string.h>

#include "hidpad.h"

/* Items, their two low bits (how much data) left out. */
#define INPUT           0x80
#define COLLECTION      0xa0
#define END             0xc0
#define OUTPUT          0x90
#define FEATURE         0xb0
#define PAGE            0x04
#define LOGICAL_MIN     0x14
#define LOGICAL_MAX     0x24
#define SIZE            0x74
#define ID              0x84
#define COUNT           0x94
#define PUSH            0xa4
#define POP             0xb4
#define USAGE           0x08
#define USAGE_MIN       0x18
#define USAGE_MAX       0x28

#define DESKTOP         1
#define SIMULATION      2
#define BUTTON          9

#define USAGES          16              /* that an item may name one by one */
#define IDS             8
#define SEEN            (64 * 8)        /* bits of a report that are looked at */
/* The buttons past RAW_BUTTONS are a cross of four: up, down, right, left ($90 to $93). */
#define CROSS           61

struct global {
        uint32_t page, size, count, id;
        int32_t min, max;
        uint32_t umax;                  /* max, if it is not signed */
};

static int
place(uint32_t usage)
{
        switch (usage) {
        case SIMULATION << 16 | 0xbb:
                return 6;
        case SIMULATION << 16 | 0xba:
                return 7;
        case SIMULATION << 16 | 0xc8:
                return 8;
        case SIMULATION << 16 | 0xc4:
                return 9;
        case SIMULATION << 16 | 0xc5:
                return 10;
        }
        return usage >= (DESKTOP << 16 | 0x30) && usage <= (DESKTOP << 16 | 0x38) ?
            (int)(usage & 15) : -1;
}

/* One field of an Input item. */
static void
field(struct hidpad *h, const struct global *g, uint32_t usage, uint32_t at)
{
        struct hidfield f;
        struct hidrun *r;
        uint32_t u;
        int code, k;

        if (at + g->size > SEEN || g->size == 0 || g->size > 32)
                return;
        f.id = (uint8_t)g->id;
        f.code = 0;
        f.size = (uint8_t)g->size;
        f.at = (uint16_t)at;
        f.min = g->min;
        f.max = g->min < 0 || g->umax > 0x7fffffff ? g->max : (int32_t)g->umax;

        u = usage >> 16 == BUTTON ? usage & 0xffff :
            usage >= (DESKTOP << 16 | 0x90) && usage <= (DESKTOP << 16 | 0x93) ?
            (usage & 3) + CROSS : 0;
        if (u != 0) {
                if (g->size != 1 || u > 64 || (usage >> 16 == BUTTON && u > RAW_BUTTONS) ||
                    (h->has[(u - 1) >> 3] >> ((u - 1) & 7) & 1))
                        return;
                r = h->runs > 0 ? &h->run[h->runs - 1] : NULL;
                if (r != NULL && r->id == f.id && r->usage + r->n == (int)u && r->at + r->n == f.at)
                        r->n++;
                else {
                        if (h->runs == HID_RUNS)
                                return;
                        r = &h->run[h->runs++];
                        r->id = f.id;
                        r->usage = (uint8_t)u;
                        r->n = 1;
                        r->at = f.at;
                }
                h->has[(u - 1) >> 3] |= (uint8_t)(1 << ((u - 1) & 7));
                if (u <= RAW_BUTTONS)
                        h->buttons++;
                else
                        h->hats |= 0x80;
                return;
        }
        if (f.max <= f.min)
                return;
        if (usage == (DESKTOP << 16 | 0x39)) {
                if ((h->hats & 15) < RAW_HATS)
                        h->hat[h->hats++ & 15] = f;
                return;
        }
        if ((code = place(usage)) < 0 || h->axes == RAW_AXES)
                return;
        /* A second one of a kind takes the next place that is free. */
        for (k = 0; k < h->axes; k++)
                if (h->axis[k].code == code) {
                        code++;
                        k = -1;
                }
        f.code = (uint8_t)code;
        for (k = h->axes++; k > 0 && h->axis[k - 1].code > code; k--)
                h->axis[k] = h->axis[k - 1];
        h->axis[k] = f;
}

int
hidpad_parse(struct hidpad *h, const uint8_t *desc, size_t n)
{
        struct global g, stack[4];
        struct { uint32_t id, bits; } at[IDS];
        uint32_t usage[USAGES], first = 0, last = 0, v, u, k;
        int usages = 0, ranged = 0, deep = 0, in = 0, had = 0, pushed = 0, ids = 0, i, len;
        size_t p;

        memset(h, 0, sizeof *h);
        memset(&g, 0, sizeof g);
        memset(at, 0, sizeof at);
        for (p = 0; p < n; p += (size_t)len) {
                int item = desc[p];

                len = (item & 3) == 3 ? 4 : item & 3;
                if (item == 0xfe) {             /* a long one: nobody has defined any */
                        if (n - p < 2)
                                break;
                        len = desc[p + 1] + 3;
                        continue;
                }
                p++;
                if (n - p < (size_t)len)
                        break;
                for (v = 0, i = 0; i < len; i++)
                        v |= (uint32_t)desc[p + (size_t)i] << 8 * i;
                switch (item & 0xfc) {
                case PAGE:
                        g.page = v & 0xffff;
                        continue;
                case LOGICAL_MIN:
                        g.min = len == 1 ? (int8_t)v : len == 2 ? (int16_t)v : (int32_t)v;
                        continue;
                case LOGICAL_MAX:
                        g.max = len == 1 ? (int8_t)v : len == 2 ? (int16_t)v : (int32_t)v;
                        g.umax = v;
                        continue;
                case SIZE:
                        g.size = v;
                        continue;
                case COUNT:
                        g.count = v;
                        continue;
                case ID:
                        g.id = v & 0xff;
                        h->ids = 1;
                        continue;
                case PUSH:
                        if (pushed == 4)
                                return -1;
                        stack[pushed++] = g;
                        continue;
                case POP:
                        if (pushed == 0)
                                return -1;
                        g = stack[--pushed];
                        continue;
                case USAGE:
                        if (usages < USAGES)
                                usage[usages++] = len == 4 ? v : g.page << 16 | v;
                        continue;
                case USAGE_MIN:
                        first = len == 4 ? v : g.page << 16 | v;
                        ranged = 1;
                        continue;
                case USAGE_MAX:
                        last = len == 4 ? v : g.page << 16 | v;
                        ranged = 1;
                        continue;
                case COLLECTION:
                        /* The first application that is a joystick, a gamepad or a
                         * multi-axis controller is the pad; others here are not. */
                        if (v == 1 && deep == 0)
                                in = !had && usages > 0 && (usage[0] == (DESKTOP << 16 | 4) ||
                                    usage[0] == (DESKTOP << 16 | 5) || usage[0] == (DESKTOP << 16 | 8));
                        had |= in;
                        deep++;
                        break;
                case END:
                        if (deep > 0 && --deep == 0)
                                in = 0;
                        break;
                case INPUT:
                        for (i = 0; i < ids && at[i].id != g.id; i++)
                                ;
                        if (i == IDS)
                                return -1;
                        if (i == ids) {
                                at[ids].id = g.id;
                                at[ids++].bits = g.id != 0 ? 8 : 0;
                        }
                        if (g.size == 0 || g.count == 0)
                                break;
                        if (g.size > SEEN || g.count > SEEN) {
                                at[i].bits = SEEN;   /* what is behind it is out of sight */
                                break;
                        }
                        for (k = 0; in && (v & 3) == 2 && k < g.count && at[i].bits + k * g.size < SEEN; k++) {
                                if (usages > 0)
                                        u = usage[k < (uint32_t)usages ? k : (uint32_t)usages - 1];
                                else if (ranged && last >= first)
                                        u = k < last - first ? first + k : last;
                                else
                                        break;
                                field(h, &g, u, at[i].bits + k * g.size);
                        }
                        if ((at[i].bits += g.size * g.count) > SEEN)
                                at[i].bits = SEEN;
                        break;
                case OUTPUT:
                case FEATURE:
                        break;
                default:
                        continue;
                }
                usages = ranged = 0;            /* what is local ends with a main item */
                first = last = 0;
        }
        if (h->hats & 0x80)                     /* the cross of four is a hat */
                h->hats = (uint8_t)((h->hats & 15) < RAW_HATS ? 0x80 | ((h->hats & 15) + 1) : h->hats & 15);
        return h->axes > 0 || h->buttons > 0 ? 0 : -1;
}

static uint32_t
bits(const uint8_t *p, uint32_t at, int size)
{
        uint32_t v = 0;
        int k;

        for (k = 0; k < size; k++, at++)
                v |= (uint32_t)(p[at >> 3] >> (at & 7) & 1) << k;
        return v;
}

/* Is it in this report?  Then *v is what it says. */
static int
value(const struct hidpad *h, const struct hidfield *f, const uint8_t *p, size_t n, int32_t *v)
{
        uint32_t u;

        if ((h->ids && f->id != p[0]) || f->at + f->size > n * 8)
                return 0;
        u = bits(p, f->at, f->size);
        if (f->min < 0 && f->size < 32 && u >> (f->size - 1) & 1)
                u |= 0xffffffffu << f->size;
        *v = (int32_t)u;
        return 1;
}

int
hidpad_read(const struct hidpad *h, struct rawpad *raw, const uint8_t *p, size_t n)
{
        static const uint8_t way[8] = { HAT_UP, HAT_UP | HAT_RIGHT, HAT_RIGHT, HAT_RIGHT | HAT_DOWN,
                HAT_DOWN, HAT_DOWN | HAT_LEFT, HAT_LEFT, HAT_LEFT | HAT_UP };
        static const uint8_t cross[4] = { HAT_UP, HAT_DOWN, HAT_RIGHT, HAT_LEFT };
        const struct hidrun *r;
        int64_t wide;
        int32_t v;
        int i, k, b, u, on, any = 0;

        if (n == 0)
                return 0;
        for (i = 0; i < h->runs; i++) {
                r = &h->run[i];
                if (h->ids && r->id != p[0])
                        continue;
                for (k = 0; k < r->n && (size_t)(r->at + k) < n * 8; k++) {
                        any = 1;
                        on = p[(r->at + k) >> 3] >> ((r->at + k) & 7) & 1;
                        if ((u = r->usage + k) >= CROSS) {
                                b = (h->hats & 15) - 1;
                                if (h->hats & 0x80)
                                        raw->hat[b] = (uint8_t)((raw->hat[b] & ~cross[u - CROSS]) |
                                            (on ? cross[u - CROSS] : 0));
                                continue;
                        }
                        for (b = 0, u--; u > 0; u--)    /* its number: how many there are before */
                                b += h->has[(u - 1) >> 3] >> ((u - 1) & 7) & 1;
                        raw->button[b >> 3] = (uint8_t)((raw->button[b >> 3] & ~(1 << (b & 7))) | on << (b & 7));
                }
        }
        for (i = 0; i < h->axes; i++)
                if (value(h, &h->axis[i], p, n, &v)) {
                        any = 1;
                        v = v < h->axis[i].min ? h->axis[i].min : v > h->axis[i].max ? h->axis[i].max : v;
                        wide = (int64_t)h->axis[i].max - h->axis[i].min;
                        raw->axis[i] = (int16_t)(((int64_t)v - h->axis[i].min) * 65535 / wide - 32768);
                }
        for (i = 0; i < (h->hats & 15) - (h->hats >> 7); i++)
                if (value(h, &h->hat[i], p, n, &v)) {
                        any = 1;
                        wide = (int64_t)h->hat[i].max - h->hat[i].min + 1;
                        raw->hat[i] = v < h->hat[i].min || v > h->hat[i].max || (wide != 8 && wide != 4) ? 0 :
                            way[((int64_t)v - h->hat[i].min) * 8 / wide];
                }
        return any;
}
