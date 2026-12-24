/*
 * radio.c -- who has been heard: see radio.h.
 * SPDX-License-Identifier: MIT
 */
#include <string.h>

#include "cardmcu.h"
#include "radio.h"

struct one {
        uint8_t addr[6], type, kind;    /* the address low byte first */
        int8_t best, last;              /* dBm */
        uint16_t times, maker;
        uint32_t when;
        uint8_t name[RADIO_NAME];       /* zeros after it */
};

static struct {
        const struct radio_io *io;
        struct one all[RADIO_MOST];
        int n;
        uint32_t reports, bad, since;
} r;

void
radio_init(const struct radio_io *io)
{
        memset(&r, 0, sizeof r);
        r.io = io;
}

static struct one *
of(const uint8_t *addr, int type)
{
        struct one *o, *old = r.all;

        for (o = r.all; o < r.all + r.n; o++) {
                if (o->type == type && memcmp(o->addr, addr, 6) == 0)
                        return o;
                if ((int32_t)(o->when - old->when) < 0)
                        old = o;
        }
        if (r.n < RADIO_MOST)
                old = &r.all[r.n++];
        memset(old, 0, sizeof *old);
        memcpy(old->addr, addr, 6);
        old->type = (uint8_t)type;
        old->best = -128;
        old->maker = 0xffff;
        return old;
}

void
radio_report(const uint8_t *p, size_t n)
{
        const uint8_t *d, *end;
        struct one *o;
        size_t k, len;
        int many;

        if (r.io == NULL)
                return;
        if (n < 2 || p[0] != 2) {
                r.bad++;
                return;
        }
        /* One after the other: kind, address type, address, length, data, strength. */
        for (many = p[1], p += 2, n -= 2; many > 0; many--) {
                if (n < 10 || (len = p[8]) > 31 || n < 10 + len) {
                        r.bad++;
                        return;
                }
                r.reports++;
                o = of(p + 2, p[1]);
                o->kind = p[0];
                o->last = (int8_t)p[9 + len];
                if (o->last != 127 && o->last > o->best)
                        o->best = o->last;
                if (o->times < 0xffff)
                        o->times++;
                o->when = r.io->now();
                /* Its data are fields of a length, a type and the rest. */
                for (d = p + 9, end = d + len; d < end && d[0] != 0; d += k + 1) {
                        k = d[0];
                        if (d + 1 + k > end)
                                break;
                        if ((d[1] == 9 || (d[1] == 8 && o->name[0] == 0)) && k > 1) {
                                memset(o->name, 0, sizeof o->name);
                                memcpy(o->name, d + 2, k - 1 > RADIO_NAME ? RADIO_NAME : k - 1);
                        } else if (d[1] == 0xff && k >= 3)
                                o->maker = (uint16_t)(d[2] | d[3] << 8);
                }
                p += 10 + len;
                n -= 10 + len;
        }
}

static void
put(uint8_t *p, uint32_t v, int n)
{
        for (; n > 0; n--, v >>= 8)
                *p++ = (uint8_t)v;
}

int
radio_request(int op, const uint8_t *p, size_t n, uint8_t *out, size_t max,
    size_t *len)
{
        const struct one *o;
        uint32_t now;
        int k;

        if (r.io == NULL)
                return CARDMCU_EOP;
        switch (op) {
        case CARDMCU_RADIO:             /* mode (1) */
                if (n != 1 || p[0] > RADIO_ASK)
                        return CARDMCU_EARGS;
                if (r.io->set(p[0]) != 0)
                        return CARDMCU_EFAIL;
                if (p[0] != RADIO_OFF) {
                        r.n = 0;
                        r.reports = r.bad = 0;
                        r.since = r.io->now();
                }
                return CARDMCU_OK;

        case CARDMCU_HEARD:             /* the first that is wanted (1) */
                if (n != 1 || max < RADIO_HEAD)
                        return CARDMCU_EARGS;
                now = r.io->now();
                memset(out, 0, RADIO_HEAD);
                out[0] = (uint8_t)r.io->state(&out[1], &out[2]);
                out[3] = (uint8_t)r.n;
                if (out[0] == RADIO_IS_STOPPED)
                        for (k = 0; k < 3; k++)
                                put(out + 4 + 4 * k, r.io->where(k), 4);
                else {
                        put(out + 4, r.reports, 4);
                        put(out + 8, r.bad, 4);
                        put(out + 12, now - r.since, 4);
                }
                *len = RADIO_HEAD;
                for (k = p[0]; k < r.n && *len + RADIO_EACH <= max; k++) {
                        o = &r.all[k];
                        out += *len;
                        memcpy(out, o->addr, 6);
                        out[6] = o->type;
                        out[7] = o->kind;
                        out[8] = (uint8_t)o->best;
                        out[9] = (uint8_t)o->last;
                        put(out + 10, o->times, 2);
                        put(out + 12, o->maker, 2);
                        put(out + 14, (now - o->when) / 100 > 0xffff ? 0xffff : (now - o->when) / 100, 2);
                        memcpy(out + 16, o->name, RADIO_NAME);
                        out -= *len;
                        *len += RADIO_EACH;
                }
                return CARDMCU_OK;
        }
        return CARDMCU_EOP;
}
