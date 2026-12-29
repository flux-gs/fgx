/*
 * pad.h -- game controllers on the card's USB port: Sony's DualSense, the PlayStation
 * 5's; Microsoft's for the Xbox 360, One and Series; and any joystick or gamepad that says
 * what it has by a HID report descriptor.  ../PROTOCOL.md has the events and the requests,
 * $BA, $BB and $BF.
 *
 * Written for FGX's A2FPGA card.
 * SPDX-License-Identifier: MIT
 *
 * What a controller sends becomes one simple form, two events, and what a program wants
 * felt, seen or resisted becomes the controller's own report.  The first controller is
 * number 0, the next 1.  The port is the chip's (bl616/usb_io.c).
 *
 * All go through a map: which of its buttons and axes is what.  It is the one that was sent for
 * that kind ($BB), or the one in padmaps[], or a guess.  A DualSense has none until one is sent.
 */
#ifndef PAD_H
#define PAD_H

#include <stddef.h>
#include <stdint.h>

#ifdef __cplusplus
extern "C" {
#endif

#define CARDMCU_PADRAW          0xba
#define CARDMCU_PADMAP          0xbb
#define CARDMCU_PADFEEL         0xbf

#define PADS                    2
#define PAD_FEEL                18      /* bytes of a request */
#define PAD_OUT                 63      /* and of a controller's report, at most */

/* The two events: buttons and sticks; triggers, pad and battery. */
#define PAD_EV_STICKS           3
#define PAD_EV_REST             4

/* In both events' first byte. */
#define PAD_THERE               0x80
#define PAD_PS                  0x04
#define PAD_TOUCH               0x08
#define PAD_MUTE                0x10
#define PAD_XBOX                0x20    /* its buttons say A B X Y */
#define PAD_OTHER               0x40    /* it is neither Sony's nor an Xbox's */
/* In the first event's second and third. */
#define PAD_UP                  0x0001
#define PAD_DOWN                0x0002
#define PAD_LEFT                0x0004
#define PAD_RIGHT               0x0008
#define PAD_CROSS               0x0010
#define PAD_CIRCLE              0x0020
#define PAD_SQUARE              0x0040
#define PAD_TRIANGLE            0x0080
#define PAD_L1                  0x0100
#define PAD_R1                  0x0200
#define PAD_L2                  0x0400
#define PAD_R2                  0x0800
#define PAD_CREATE              0x1000
#define PAD_OPTIONS             0x2000
#define PAD_L3                  0x4000
#define PAD_R3                  0x8000

/* The request's second byte: which of the rest count. */
#define PAD_RUMBLE              0x01
#define PAD_LIGHT               0x02
#define PAD_PLAYER              0x04
#define PAD_LTRIGGER            0x08
#define PAD_RTRIGGER            0x10
#define PAD_MUTELIGHT           0x20
#define PAD_ALLOFF              0x80    /* first everything as when it was plugged in */

/* What a trigger does. */
#define PAD_FREE                0
#define PAD_RESIST              1       /* from 0-9 on, 1-8 hard */
#define PAD_SNAP                2       /* from 2-7 to 3-8, 1-8 hard, and then it gives */
#define PAD_BUZZ                3       /* from 0-9 on, 1-8 strong, 1-255 times a second */

/* What a controller is. */
#define PADIS_SONY              0
#define PADIS_360               1       /* interface $FF, $5D, $01 */
#define PADIS_GIP               2       /* $FF, $47, $D0: One and Series */
#define PADIS_HID               3

/*
 * A map: a place for each thing that FGX knows, in PADMAP_* order, and in it where that
 * comes from: 0 nowhere; 1 to 60 a button, from 1; FROM_HAT and 4 for each hat and 0 to 3, up
 * right down left; FROM_AXIS and 4 for each axis and 0 all of it, 1 all of it the other way
 * about, 2 its half to 32767, 3 the other half.
 */
#define FROM_HAT                0x40
#define FROM_AXIS               0x50
enum {
        MAP_UP, MAP_DOWN, MAP_LEFT, MAP_RIGHT, MAP_CROSS, MAP_CIRCLE, MAP_SQUARE, MAP_TRIANGLE,
        MAP_L1, MAP_R1, MAP_L2, MAP_R2, MAP_CREATE, MAP_OPTIONS, MAP_L3, MAP_R3,
        MAP_PS, MAP_TOUCH, MAP_MUTE,
        MAP_LX,                                 /* two for each: to the left or up, and back */
        MAP_LY = MAP_LX + 2, MAP_RX = MAP_LY + 2, MAP_RY = MAP_RX + 2, MAP_SIZE = MAP_RY + 2
};
#define PADMAP                  (4 + MAP_SIZE)  /* bytes: vendor, product, low byte first */
#define PADMAPS                 8               /* that can be sent */
extern const uint8_t padmaps[][PADMAP];         /* padmap.c: in order */
extern const int npadmaps;

void pad_init(void);

/* Is this a DualSense? */
int pad_known(uint16_t vendor, uint16_t product);

/* Input `input' of usb.h is one, this product, with a program of its own of this version, 0 if it does
 * not say.  Its number, or -1: there are PADS already. */
int pad_plug(int input, uint16_t product, uint16_t version);
/* And another one, PADIS_360 and so on; a HID one with its descriptor.  Or -1 too if that is
 * no pad's. */
int pad_plug_as(int input, int is, uint16_t vendor, uint16_t product, const uint8_t *desc, size_t n);
void pad_unplug(int input);

/* A report from that input. */
void pad_report(int input, const uint8_t *p, size_t n);

/* An event's type and its 7 bytes, if there is something to say at this time, in ms; or 0. */
int pad_event(uint8_t event[7], uint32_t now);

/* What a program wants, $BF: cardmcu.c's status. */
int pad_request(const uint8_t *p, size_t n, uint32_t now);
/* $BB: a map, or without one no map any more. */
int pad_map(const uint8_t *p, size_t n);
/* $BA: a controller before its map; PADRAW bytes. */
#define PADRAW                  38
int pad_raw(const uint8_t *p, size_t n, uint8_t out[PADRAW]);

/* How many bytes of a report for that input, if the controller is to be told something. */
int pad_output(int input, uint8_t out[PAD_OUT], uint32_t now);

#ifdef __cplusplus
}
#endif
#endif
