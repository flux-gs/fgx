/*
 * usb.c -- what is plugged in: see usb.h.
 * SPDX-License-Identifier: MIT
 */
#include <string.h>

#include "cardmcu.h"
#include "pad.h"
#include "usb.h"

struct usb_input usb_inputs[USB_INPUTS];

static int (*start_)(void);
static char text[USB_LOG];
static uint32_t said;                   /* bytes in all; the last USB_LOG are in text[] */

/*
 * All mice are one.  Their reports are the boot protocol's: buttons, right, down.  They
 * count about 1,000 to the inch, and the IIgs's own mouse, for which FGX's speeds are
 * made, about 200.
 */
#define FINER           4
#define EVERY           15              /* ms: FGX looks 60 times a second */
#define AGAIN           100             /* ms */
#define FURTHEST        63              /* in one event */
static struct {
        int32_t x, y;
        uint8_t held[USB_INPUTS];       /* 4 left, 2 middle, 1 right */
        uint8_t told;
        int again;                      /* what is held is to be said once more */
        uint32_t when;
} mice;
static uint32_t latest;                 /* usb_event's time */

void
usb_init(int (*start)(void))
{
        memset(&mice, 0, sizeof mice);
        start_ = start;
        said = 0;
        memset(usb_inputs, 0, sizeof usb_inputs);
        latest = 0;
        pad_init();
}

void
usb_say(const char *s)
{
        for (; *s != 0; s++)
                if (*s != '\r')
                        text[said++ % USB_LOG] = *s;
}

void
usb_report(int which, const uint8_t *p, size_t n)
{
        struct usb_input *in;

        if (which < 0 || which >= USB_INPUTS)
                return;
        in = &usb_inputs[which];
        in->len = (uint8_t)(n > USB_REPORT ? USB_REPORT : n);
        memcpy(in->report, p, in->len);
        in->times++;
        if (in->kind == 2 && n >= 3) {
                mice.held[which] = (uint8_t)((p[0] & 1) << 2 | (p[0] & 4) >> 1 | (p[0] & 2) >> 1);
                mice.x += (int8_t)p[1];
                mice.y += (int8_t)p[2];
        }
        pad_report(which, p, n);
}

void
usb_gone(int which)
{
        if (which < 0 || which >= USB_INPUTS)
                return;
        usb_inputs[which].kind = 0;
        pad_unplug(which);
        mice.held[which] = 0;
}

static int32_t
step(int32_t *left)
{
        int32_t n = *left / FINER;

        n = n > FURTHEST ? FURTHEST : n < -FURTHEST ? -FURTHEST : n;
        *left -= n * FINER;
        return n;
}

/* The card may have no room for an event, and then it is lost.  So each has all that is held,
 * and after a change it is said again. */
static int
mouse(uint8_t event[7], uint32_t now)
{
        int32_t x, y;
        uint8_t held = 0;
        int k;

        if (now - mice.when < EVERY)
                return 0;
        for (k = 0; k < USB_INPUTS; k++)
                held |= mice.held[k];
        x = step(&mice.x);
        y = step(&mice.y);
        if (held != mice.told)
                mice.again = 1;
        else if (x == 0 && y == 0) {
                if (!mice.again || now - mice.when < AGAIN)
                        return 0;
                mice.again = 0;
        }
        mice.told = held;
        mice.when = now;
        memset(event, 0, 7);
        event[0] = held;
        event[1] = (uint8_t)x;
        event[2] = (uint8_t)y;
        return USB_EV_MOUSE;
}

int
usb_event(uint8_t event[7], uint32_t now)
{
        int type;

        latest = now;
        return (type = mouse(event, now)) != 0 ? type : pad_event(event, now);
}

static void
put(uint8_t *p, uint32_t v, int n)
{
        for (; n > 0; n--, v >>= 8)
                *p++ = (uint8_t)v;
}

int
usb_request(int op, const uint8_t *p, size_t n, uint8_t *out, size_t max,
    size_t *len)
{
        const struct usb_input *in;
        uint32_t from;
        int status;

        switch (op) {
        case CARDMCU_USB:
                if (n != 0)
                        return CARDMCU_EARGS;
                return start_ != NULL && start_() == 0 ? CARDMCU_OK : CARDMCU_EFAIL;

        case CARDMCU_USBSAID:           /* from (4) */
                if (n != 4 || max < 4)
                        return CARDMCU_EARGS;
                from = p[0] | (uint32_t)p[1] << 8 | (uint32_t)p[2] << 16 | (uint32_t)p[3] << 24;
                if (from > said)
                        from = said;
                if (said - from > USB_LOG)
                        from = said - USB_LOG;
                for (*len = 4; from < said && *len < max; from++)
                        out[(*len)++] = (uint8_t)text[from % USB_LOG];
                put(out, from, 4);
                return CARDMCU_OK;

        case CARDMCU_USBREPORT:         /* which (1) */
                if (n != 1 || p[0] >= USB_INPUTS || max < USB_HEAD + USB_REPORT)
                        return CARDMCU_EARGS;
                in = &usb_inputs[p[0]];
                out[0] = in->kind;
                out[1] = in->speed;
                put(out + 2, in->vendor, 2);
                put(out + 4, in->product, 2);
                out[6] = in->len;
                out[7] = 0;
                put(out + 8, in->times, 4);
                memcpy(out + USB_HEAD, in->report, in->len);
                *len = USB_HEAD + (size_t)in->len;
                return CARDMCU_OK;

        case CARDMCU_PADRAW:
                if (max < PADRAW)
                        return CARDMCU_EARGS;
                if ((status = pad_raw(p, n, out)) == CARDMCU_OK)
                        *len = PADRAW;
                return status;

        case CARDMCU_PADMAP:
                return pad_map(p, n);

        case CARDMCU_PADFEEL:
                return pad_request(p, n, latest);
        }
        return CARDMCU_EOP;
}
