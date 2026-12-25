/*
 * usb.c -- what is plugged in: see usb.h.
 * SPDX-License-Identifier: MIT
 */
#include <string.h>

#include "cardmcu.h"
#include "usb.h"

struct usb_input usb_inputs[USB_INPUTS];

static int (*start_)(void);
static char text[USB_LOG];
static uint32_t said;                   /* bytes in all; the last USB_LOG are in text[] */

void
usb_init(int (*start)(void))
{
        start_ = start;
        said = 0;
        memset(usb_inputs, 0, sizeof usb_inputs);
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
        }
        return CARDMCU_EOP;
}
