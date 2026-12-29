/*
 * hidpad.h -- where a USB joystick or gamepad has its buttons, hats and axes, by its report
 * descriptor (Device Class Definition for HID 1.11, 6.2.2).
 *
 * Written for FGX's A2FPGA card.
 * SPDX-License-Identifier: MIT
 */
#ifndef HIDPAD_H
#define HIDPAD_H

#include <stddef.h>
#include <stdint.h>

#ifdef __cplusplus
extern "C" {
#endif

#define RAW_BUTTONS     60
#define RAW_HATS        2
#define RAW_AXES        10

/* What any controller does, before a map says which of it is what.  The numbers are those that
 * Linux gives, since the maps of SDL's database for Linux are used: buttons by their usage;
 * axes X Y Z Rx Ry Rz slider dial wheel accelerator brake, those that there are, from 0. */
#define HAT_UP          1
#define HAT_RIGHT       2
#define HAT_DOWN        4
#define HAT_LEFT        8
struct rawpad {
        uint8_t button[8];              /* a bit each */
        uint8_t hat[RAW_HATS];          /* HAT_* */
        int16_t axis[RAW_AXES];         /* -32768 up or left, 32767; a trigger from -32768 */
};

struct hidfield {
        uint8_t id;                     /* of its report; 0: they have none */
        uint8_t code;                   /* an axis's place in the order above */
        uint8_t size;                   /* bits; 0: no field */
        uint16_t at;                    /* the first bit, the report's number counted */
        int32_t min, max;
};
struct hidrun {
        uint8_t id, usage, n;           /* buttons of a bit each, from usage on */
        uint16_t at;
};
#define HID_RUNS        10
struct hidpad {
        struct hidfield axis[RAW_AXES], hat[RAW_HATS];
        struct hidrun run[HID_RUNS];
        uint8_t axes, hats, runs, ids;  /* how many; ids: reports have numbers */
        uint8_t buttons;
        uint8_t has[8];                 /* the usages that there are */
};

/* 0, or -1: this is no joystick and no gamepad, or not one that can be read. */
int hidpad_parse(struct hidpad *h, const uint8_t *desc, size_t n);

/* A report: 0 if there is nothing of the pad in it.  What another one has stays in raw. */
int hidpad_read(const struct hidpad *h, struct rawpad *raw, const uint8_t *p, size_t n);

#ifdef __cplusplus
}
#endif
#endif
