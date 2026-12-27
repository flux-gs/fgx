/*
 * usb.h -- what is plugged into the card's USB port: the requests $BC to $BF.
 * ../PROTOCOL.md has them.
 *
 * Written for FGX's A2FPGA card.
 * SPDX-License-Identifier: MIT
 *
 * This keeps what the port has to say for itself, and the last report of each keyboard,
 * mouse and pad, and makes events of what the mice do, and pad.h of what game controllers
 * do.  The port is the chip's (bl616/usb_io.c).
 */
#ifndef USB_H
#define USB_H

#include <stddef.h>
#include <stdint.h>

#ifdef __cplusplus
extern "C" {
#endif

#define CARDMCU_USB             0xbc
#define CARDMCU_USBSAID         0xbd
#define CARDMCU_USBREPORT       0xbe

#define USB_LOG                 2048    /* a power of 2 */
#define USB_INPUTS              8
#define USB_REPORT              64
#define USB_HEAD                12      /* USBREPORT's bytes before the report */

struct usb_input {
        uint16_t vendor, product;
        uint8_t kind;                   /* 0 nothing there; 1 keyboard, 2 mouse, 3 other, 4 pad.h's */
        uint8_t speed;                  /* 1 low, 2 full, 3 high */
        uint8_t len;
        uint32_t times;
        uint8_t report[USB_REPORT];
};
extern struct usb_input usb_inputs[USB_INPUTS];

/* start: make the port a host, 0 if it is one. */
void usb_init(int (*start)(void));

/* A piece of text; carriage returns are left out. */
void usb_say(const char *s);

/* A report from input `which'. */
void usb_report(int which, const uint8_t *p, size_t n);

/* That input is there no more. */
void usb_gone(int which);

/* An event's type and its 7 bytes, if the mice or the game controllers have something to
 * say at this time, in ms; or 0. */
#define USB_EV_MOUSE            2
int usb_event(uint8_t event[7], uint32_t now);

/* As cardmcu.c's run2(): the status, and the answer's data and its length. */
int usb_request(int op, const uint8_t *p, size_t n, uint8_t *out, size_t max,
    size_t *len);

#ifdef __cplusplus
}
#endif
#endif
