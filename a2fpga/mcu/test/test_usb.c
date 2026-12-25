/*
 * test_usb.c -- the port's log and reports, and that no request reads past them.
 * SPDX-License-Identifier: MIT
 */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#include "cardmcu.h"
#include "usb.h"

static int bad, begun;

static void
is(int right, const char *what)
{
        printf("%s %s\n", right ? "ok  " : "BAD ", what);
        bad += !right;
}

static int start(void) { return begun++ > 1; }

int
main(void)
{
        uint8_t q[4] = { 0 }, o[2044], r[200];
        size_t l, k;
        uint32_t at;
        int op;

        usb_init(NULL);
        is(usb_request(CARDMCU_USB, q, 0, o, sizeof o, &l) == CARDMCU_EFAIL, "no port, no start");
        usb_init(start);
        l = 0;
        is(usb_request(CARDMCU_USB, q, 0, o, sizeof o, &l) == CARDMCU_OK && begun == 1 && l == 0, "it starts");

        usb_say("New device\r\n");
        is(usb_request(CARDMCU_USBSAID, q, 4, o, sizeof o, &l) == CARDMCU_OK && l == 15 && o[0] == 11 &&
            memcmp(o + 4, "New device\n", 11) == 0, "what was said, without the CR");
        q[0] = 11;
        is(usb_request(CARDMCU_USBSAID, q, 4, o, sizeof o, &l) == CARDMCU_OK && l == 4 && o[0] == 11, "nothing new");
        q[3] = 0x80;
        is(usb_request(CARDMCU_USBSAID, q, 4, o, sizeof o, &l) == CARDMCU_OK && l == 4 && o[0] == 11, "nor in the future");

        for (k = 0; k < 1000; k++)
                usb_say("0123456789");
        memset(q, 0, sizeof q);
        usb_request(CARDMCU_USBSAID, q, 4, o, sizeof o, &l);
        at = o[0] | (uint32_t)o[1] << 8;
        is(l == sizeof o && at == 10011 - USB_LOG + sizeof o - 4 && o[4] == '0' + (10011 - USB_LOG - 11) % 10,
            "too much: from the oldest that is left");

        memset(r, 7, sizeof r);
        usb_inputs[2].kind = 3;
        usb_inputs[2].vendor = 0x054c;
        usb_report(2, r, sizeof r);
        usb_report(USB_INPUTS, r, 8);
        usb_report(-1, r, 8);
        q[0] = 2;
        is(usb_request(CARDMCU_USBREPORT, q, 1, o, sizeof o, &l) == CARDMCU_OK && l == USB_HEAD + USB_REPORT &&
            o[0] == 3 && o[2] == 0x4c && o[3] == 5 && o[8] == 1 && o[USB_HEAD + 63] == 7, "a report, cut to 64");
        q[0] = USB_INPUTS;
        is(usb_request(CARDMCU_USBREPORT, q, 1, o, sizeof o, &l) == CARDMCU_EARGS, "there is no such input");

        for (k = 0; k < 200000; k++) {
                for (op = 0; op < 4; op++)
                        q[op] = (uint8_t)rand();
                l = 0;
                usb_request(0xb8 + rand() % 8, q, (size_t)rand() % 5, o, (size_t)rand() % sizeof o, &l);
                if (l > sizeof o)
                        bad++;
        }
        is(!bad, "anything at all");
        return bad != 0;
}
