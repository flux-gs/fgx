/*
 * test_hidpad.c -- core/hidpad.c and what core/pad.c makes of controllers that are not a
 * DualSense: a HID pad by its descriptor and a map, and an Xbox 360's and One's packets.
 * SPDX-License-Identifier: MIT
 */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#include "cardmcu.h"
#include "hidpad.h"
#include "pad.h"

static int checks, failed;
#define CHECK(x) (checks++, (x) ? 0 : (failed++, printf("%s:%d: %s\n", __FILE__, __LINE__, #x)))

/* A gamepad as the 8BitDo Lite 2's map wants one: a hat, X Y Z Rz, accelerator and brake,
 * 15 buttons.  Made up for this test, but for its map. */
static const uint8_t lite[] = {
        0x05, 0x01, 0x09, 0x05, 0xa1, 0x01, 0x85, 0x03,
        0x15, 0x00, 0x25, 0x07, 0x35, 0x00, 0x46, 0x3b, 0x01, 0x65, 0x14, 0x09, 0x39, 0x75, 0x04, 0x95, 0x01, 0x81, 0x42,
        0x65, 0x00, 0x75, 0x04, 0x95, 0x01, 0x81, 0x01,
        0x09, 0x30, 0x09, 0x31, 0x09, 0x32, 0x09, 0x35, 0x26, 0xff, 0x00, 0x75, 0x08, 0x95, 0x04, 0x81, 0x02,
        0x05, 0x02, 0x09, 0xc4, 0x09, 0xc5, 0x95, 0x02, 0x81, 0x02,
        0x05, 0x09, 0x19, 0x01, 0x29, 0x0f, 0x25, 0x01, 0x75, 0x01, 0x95, 0x0f, 0x81, 0x02, 0x95, 0x01, 0x81, 0x01,
        0x05, 0x08, 0x09, 0x43, 0x75, 0x08, 0x91, 0x02, 0xc0 };
/* A stick of 1998: signed axes, a cross of four usages, buttons with a gap, no numbers. */
static const uint8_t old[] = {
        0x05, 0x01, 0x09, 0x04, 0xa1, 0x01, 0x09, 0x01, 0xa1, 0x00,
        0x15, 0x81, 0x25, 0x7f, 0x75, 0x08, 0x95, 0x02, 0x09, 0x31, 0x09, 0x30, 0x81, 0x02, 0xc0,
        0x15, 0x00, 0x25, 0x01, 0x75, 0x01, 0x95, 0x04, 0x09, 0x90, 0x09, 0x91, 0x09, 0x92, 0x09, 0x93, 0x81, 0x02,
        0x05, 0x09, 0x95, 0x03, 0x09, 0x01, 0x09, 0x03, 0x09, 0x04, 0x81, 0x02, 0x95, 0x01, 0x81, 0x03, 0xc0 };
static const uint8_t mouse[] = { 0x05, 0x01, 0x09, 0x02, 0xa1, 0x01, 0x05, 0x09, 0x19, 0x01, 0x29, 0x03, 0x15, 0x00,
        0x25, 0x01, 0x75, 0x01, 0x95, 0x03, 0x81, 0x02, 0xc0 };

static uint8_t s[7], r[7], out[PAD_OUT];        /* the last events of controller 0 */
static uint32_t t;
static void
pass(int ms)
{
        uint8_t ev[7];
        int k;

        for (; ms > 0; ms--, t++)
                while ((k = pad_event(ev, t)) != 0)
                        if ((ev[0] & 3) == 0)
                                memcpy(k == PAD_EV_STICKS ? s : r, ev, 7);
}
#define HELD (s[1] | s[2] << 8)

static void
reads(void)
{
        struct hidpad h;
        struct rawpad w;
        static const uint8_t a[] = { 0x80, 0x7f, 0x05 }, b[] = { 0x7f, 0x00, 0x7a };

        CHECK(hidpad_parse(&h, mouse, sizeof mouse) < 0);
        CHECK(hidpad_parse(&h, old, sizeof old) == 0);
        CHECK(h.axes == 2 && h.buttons == 3 && (h.hats & 15) == 1);
        memset(&w, 0, sizeof w);
        CHECK(hidpad_read(&h, &w, a, 3) == 1);
        /* Y came first, and X is still number 0; -128 is under what it may be */
        CHECK(w.axis[0] == 32767 && w.axis[1] == -32768);
        CHECK(w.hat[0] == (HAT_UP | HAT_RIGHT) && w.button[0] == 0);
        CHECK(hidpad_read(&h, &w, b, 3) == 1);
        CHECK(w.axis[1] == 32767 && w.axis[0] > -300 && w.axis[0] < 300);
        CHECK(w.hat[0] == (HAT_DOWN | HAT_LEFT) && w.button[0] == 7);   /* 1, 3, 4: 0, 1, 2 */
        CHECK(hidpad_read(&h, &w, a, 0) == 0);
        CHECK(hidpad_parse(&h, lite, sizeof lite) == 0);
        CHECK(h.axes == 6 && h.buttons == 15 && h.hats == 1 && h.runs == 1);
        CHECK(h.axis[4].code == 9 && h.axis[5].code == 10);
        CHECK(hidpad_read(&h, &w, a, 3) == 0);          /* another report's number */
}

static void
hid(void)
{
        uint8_t p[] = { 3, 0x0f, 0x80, 0x80, 0x80, 0x80, 0, 0, 0, 0 }, m[PADMAP], raw[PADRAW], which = 0;

        pad_init();
        t = 5000;
        CHECK(pad_plug_as(3, PADIS_HID, 0x046d, 0xc077, mouse, sizeof mouse) == -1);
        CHECK(pad_plug_as(3, PADIS_HID, 0x2dc8, 0x5112, lite, sizeof lite) == 0);
        pass(50);
        CHECK(s[0] == (PAD_THERE | PAD_OTHER) && HELD == 0 && r[1] == 0 && r[2] == 0);
        CHECK(pad_output(3, out, t) == 0);
        pad_report(3, p, sizeof p);
        pass(50);
        CHECK(HELD == 0 && s[3] == 0 && s[4] == 0 && s[5] == 0 && s[6] == 0 && r[1] == 0 && r[2] == 0 &&
            r[3] == 0xff && r[6] == 10);
        p[1] = 0x03;            /* right and down */
        p[2] = 0; p[3] = 0xff;  /* left stick to the left, down */
        p[4] = 0xff; p[5] = 0;  /* the right one right, up */
        p[6] = 0xff; p[7] = 0x80;       /* accelerator all, brake half: R2, L2 */
        p[8] = 0x01 | 0x40;     /* buttons 1 and 7: what SDL calls b, and L1 */
        p[9] = 0x10;            /* and 13, the middle one */
        pad_report(3, p, sizeof p);
        pass(50);
        CHECK(HELD == (PAD_RIGHT | PAD_DOWN | PAD_CIRCLE | PAD_L1 | PAD_L2 | PAD_R2));
        CHECK(s[0] == (PAD_THERE | PAD_OTHER | PAD_PS));
        CHECK((int8_t)s[3] == -127 && s[4] == 127 && s[5] == 127 && (int8_t)s[6] == -127);
        CHECK(r[2] == 255 && r[1] >= 126 && r[1] <= 130);
        /* A map that is sent is the one that counts, at once. */
        memset(m, 0, sizeof m);
        m[0] = 0xc8; m[1] = 0x2d; m[2] = 0x12; m[3] = 0x51;
        m[4 + MAP_CROSS] = 1;
        m[4 + MAP_UP] = FROM_AXIS + 4 * 1 + 2;          /* the lower half of an axis */
        m[4 + MAP_LX] = FROM_HAT + 1;                   /* the hat's right is left */
        m[4 + MAP_TRIANGLE] = 200;                      /* no such thing */
        CHECK(pad_map(m, sizeof m) == CARDMCU_OK && pad_map(m, 5) == CARDMCU_EARGS);
        pad_report(3, p, sizeof p);
        pass(50);
        CHECK(HELD == (PAD_CROSS | PAD_UP) && (int8_t)s[3] == -127 && s[4] == 0 && r[1] == 0);
        CHECK(pad_raw(&which, 1, raw) == CARDMCU_OK && raw[0] == 0xc8 && raw[3] == 0x51 && raw[4] == PADIS_HID &&
            raw[5] == 2 && raw[6] == 15 && raw[7] == 6 && raw[8] == 0x41 && raw[9] == 0x10 &&
            raw[16] == (HAT_RIGHT | HAT_DOWN) && raw[18] == 0 && raw[19] == 0x80);
        CHECK(pad_map(m, 0) == CARDMCU_OK && pad_raw(&which, 1, raw) == CARDMCU_OK && raw[5] == 1);
        for (which = 1; which < 10; which++) {
                m[0] = which;
                CHECK(pad_map(m, sizeof m) == (which <= PADMAPS ? CARDMCU_OK : CARDMCU_EFAIL));
        }
        which = 1;
        CHECK(pad_raw(&which, 1, raw) == CARDMCU_EFAIL);
        /* One that nobody has heard of works somehow. */
        pad_unplug(3);
        pass(200);
        CHECK(s[0] == 0);
        CHECK(pad_plug_as(2, PADIS_HID, 0x1234, 0x5678, old, sizeof old) == 0);
        p[0] = 0x7f; p[1] = 0; p[2] = 0x11;
        pad_report(2, p, 3);
        pass(50);
        CHECK(HELD == (PAD_UP | PAD_CROSS) && s[4] == 127 && s[3] == 0);
}

static int
packet(const uint8_t *want, int n)
{
        return pad_output(1, out, t) == n && memcmp(out, want, (size_t)n) == 0;
}

static void
one(void)
{
        static const uint8_t power[] = { 5, 0x20, 1, 1, 0 }, light[] = { 0x0a, 0x20, 2, 3, 0, 1, 0x14 },
            prove[] = { 6, 0x20, 3, 2, 1, 0 }, ack[] = { 1, 0x20, 0x77, 9, 0, 7, 0x20, 2, 0, 0, 0, 0, 0 },
            cable[] = { 5, 0x20, 2, 15, 6 };
        uint8_t p[32], feel[PAD_FEEL];

        pad_init();
        t = 5000;
        pass(1);
        CHECK(pad_plug_as(1, PADIS_GIP, 0x045e, 0x02dd, NULL, 0) == 0);
        memset(p, 0, sizeof p);
        p[0] = 2; p[1] = 0x20;                          /* it says who it is: no new start */
        pad_report(1, p, 32);
        CHECK(packet(power, 5) && packet(light, 7) && packet(prove, 6) && pad_output(1, out, t) == 0);
        pass(50);
        CHECK(s[0] == (PAD_THERE | PAD_XBOX) && HELD == 0 && r[1] == 0 && r[2] == 0);
        memset(p, 0, sizeof p);
        p[0] = 0x20; p[2] = 9; p[3] = 14;
        p[4] = 0x10 | 0x08 | 0x04;                      /* A, view, menu */
        p[5] = 0x01 | 0x04 | 0x20 | 0x40;               /* up, left, RB, the left stick */
        p[6] = 0xff; p[7] = 3;                          /* LT 1023, RT 512 */
        p[8] = 0; p[9] = 2;
        p[10] = 0xff; p[11] = 0x7f;                     /* right */
        p[12] = 0xff; p[13] = 0x7f;                     /* up */
        p[14] = 0; p[15] = 0x10;                        /* a little: loose */
        p[16] = 0; p[17] = 0x80;                        /* down */
        pad_report(1, p, 18);
        pass(50);
        CHECK(HELD == (PAD_CROSS | PAD_CREATE | PAD_OPTIONS | PAD_UP | PAD_LEFT | PAD_R1 | PAD_L3 | PAD_L2 | PAD_R2));
        CHECK(s[3] == 127 && (int8_t)s[4] == -127 && s[5] == 0 && s[6] == 127);
        CHECK(r[1] == 255 && r[2] >= 126 && r[2] <= 129 && r[6] == 10);
        pad_report(1, p, 17);                           /* cut off: as it was */
        /* The button in the middle, which wants an answer. */
        memset(p, 0, sizeof p);
        p[0] = 7; p[1] = 0x30; p[2] = 0x77; p[3] = 2; p[4] = 1; p[5] = 0x5b;
        pad_report(1, p, 6);
        CHECK(packet(ack, 13) && pad_output(1, out, t) == 0);
        pass(50);
        CHECK(s[0] == (PAD_THERE | PAD_XBOX | PAD_PS) && (HELD & PAD_CROSS));
        p[4] = 0;
        pad_report(1, p, 6);
        pass(50);
        CHECK(s[0] == (PAD_THERE | PAD_XBOX));
        CHECK(pad_output(1, out, t) == 13);
        /* A rumble, and it ends by itself.  A light is nothing here. */
        memset(feel, 0, sizeof feel);
        feel[1] = PAD_RUMBLE | PAD_LIGHT; feel[2] = 200; feel[3] = 100; feel[4] = 30;
        CHECK(pad_request(feel, sizeof feel, t) == CARDMCU_OK);
        CHECK(pad_output(1, out, t) == 13 && out[0] == 9 && out[1] == 0 && out[5] == 15 && out[8] == 100 && out[9] == 50);
        CHECK(pad_output(1, out, t + 499) == 0);
        CHECK(pad_output(1, out, t + 501) == 13 && out[0] == 9 && out[8] == 0 && out[9] == 0);
        feel[1] = PAD_LIGHT;
        CHECK(pad_request(feel, sizeof feel, t) == CARDMCU_OK && pad_output(1, out, t) == 0);
        /* It lost its power for a moment: all over again. */
        pass(1000);
        p[0] = 2; p[1] = 0x20;
        pad_report(1, p, 32);
        CHECK(pad_output(1, out, t) == 5 && out[0] == 5 && pad_output(1, out, t) == 7 && pad_output(1, out, t) == 6 &&
            pad_output(1, out, t) == 0);
        /* Two of them; and the ones that Bluetooth had. */
        pad_unplug(1);
        CHECK(pad_plug_as(1, PADIS_GIP, 0x045e, 0x0b00, NULL, 0) == 0);
        CHECK(pad_output(1, out, t) == 5 && packet(cable, 5) && pad_output(1, out, t) == 7);
        CHECK(pad_plug_as(4, PADIS_GIP, 0x045e, 0x02dd, NULL, 0) == 1 &&
            pad_plug_as(5, PADIS_GIP, 0x045e, 0x02dd, NULL, 0) == -1);
}

/* An Elite 2 as one was: something else in it, client 1, says twice a second who it is, for
 * nobody answers it.  That is no new start for the controller, and what it does is not the
 * controller's either. */
static void
two_in_one(void)
{
        static const uint8_t guest[32] = { 0x02, 0x21, 0xba, 0x1c, 0x7e, 0xed, 0x83, 0x07, 0x97, 0x7e, 0, 0, 0x5e, 0x04,
                0x02, 0x0b, 0x05, 0, 0x16, 0, 0x10, 0, 0, 0, 0x05, 0x06, 0x01, 0, 0x01, 0, 0x01, 0 };
        uint8_t p[18] = { 0x20, 0, 1, 14, 0x10 };
        int k, told = 0;

        pad_init();
        t = 5000;
        pass(1);
        CHECK(pad_plug_as(1, PADIS_GIP, 0x045e, 0x0b00, NULL, 0) == 0);
        while (pad_output(1, out, t) != 0)
                told++;
        CHECK(told == 4);
        for (k = 0; k < 20; k++) {
                pass(500);
                pad_report(1, guest, sizeof guest);
                CHECK(pad_output(1, out, t) == 0);
        }
        pad_report(1, p, sizeof p);
        pass(50);
        CHECK(HELD == PAD_CROSS);
        p[1] = 1;
        p[4] = 0x20;
        pad_report(1, p, sizeof p);
        pass(50);
        CHECK(HELD == PAD_CROSS);
}

static void
older(void)
{
        static const uint8_t light[] = { 1, 3, 6 }, shake[] = { 0, 8, 0, 200, 100, 0, 0, 0 };
        uint8_t p[20], feel[PAD_FEEL];

        pad_init();
        t = 5000;
        CHECK(pad_plug_as(1, PADIS_360, 0x045e, 0x028e, NULL, 0) == 0);
        CHECK(packet(light, 3) && pad_output(1, out, t) == 0);
        memset(p, 0, sizeof p);
        p[1] = 20;
        p[2] = 0x02 | 0x08 | 0x10 | 0x80;               /* down, right, start, the right stick */
        p[3] = 0x04 | 0x01 | 0x20 | 0x80;               /* the X, LB, B, Y */
        p[4] = 255; p[5] = 10;
        p[7] = 0x80; p[8] = 1; p[9] = 0x80;             /* left, nearly down */
        p[11] = 0x7f; p[12] = 0xff; p[13] = 0x7f;
        pad_report(1, p, 20);
        pass(50);
        CHECK(HELD == (PAD_DOWN | PAD_RIGHT | PAD_OPTIONS | PAD_R3 | PAD_L1 | PAD_CIRCLE | PAD_TRIANGLE | PAD_L2));
        CHECK(s[0] == (PAD_THERE | PAD_XBOX | PAD_PS));
        CHECK((int8_t)s[3] == -127 && s[4] == 127 && s[5] >= 126 && (int8_t)s[6] == -127);
        CHECK(r[1] == 255 && r[2] >= 9 && r[2] <= 10);
        memset(feel, 0, sizeof feel);
        feel[1] = PAD_RUMBLE; feel[2] = 200; feel[3] = 100;
        CHECK(pad_request(feel, sizeof feel, t) == CARDMCU_OK && packet(shake, 8));
        p[0] = 1; p[1] = 3;                             /* what it says of its light */
        p[2] = 0xff;
        pad_report(1, p, 3);
        pass(50);
        CHECK(!(HELD & PAD_UP));
}

static uint32_t
id(const uint8_t *m)
{
        return (uint32_t)m[1] << 24 | (uint32_t)m[0] << 16 | (uint32_t)m[3] << 8 | m[2];
}

/* The maps are in order, and none names what is not there. */
static void
table(void)
{
        int k, i, b, n = 0;

        CHECK(npadmaps > 400);
        for (k = 0; k < npadmaps; k++) {
                if (k > 0)
                        n += id(padmaps[k - 1]) >=
                            id(padmaps[k]);
                for (i = 4; i < PADMAP; i++)
                        if ((b = padmaps[k][i]) > RAW_BUTTONS && (b < FROM_HAT || (b >= FROM_HAT + 4 * RAW_HATS && b < FROM_AXIS) ||
                            b >= FROM_AXIS + 4 * RAW_AXES))
                                n++;
        }
        CHECK(n == 0);
}

/* Whatever is plugged in: nothing is read or written that is not there, and it ends. */
static void
nonsense(void)
{
        static const uint8_t *const from[] = { lite, old, mouse };
        static const size_t size[] = { sizeof lite, sizeof old, sizeof mouse };
        static uint8_t d[600];
        uint8_t *exact, p[64];
        int i, k, m, pads = 0;
        size_t n;

        srand(1);
        for (i = 0; i < 400000; i++) {
                m = rand() % 4;
                n = m == 3 ? (size_t)(rand() % 200) : size[m];
                if (m == 3)
                        for (k = 0; k < (int)n; k++)
                                d[k] = (uint8_t)rand();
                else {
                        memcpy(d, from[m], n);
                        for (k = rand() % 6; k > 0; k--)
                                d[(size_t)rand() % n] = (uint8_t)(rand() % 3 ? rand() : 0xff);
                        n -= (size_t)(rand() % 4 == 0 ? rand() % (int)n : 0);
                }
                exact = (uint8_t *)malloc(n + 1);       /* so that one too many is seen */
                memcpy(exact + 1, d, n);
                pad_init();
                if (pad_plug_as(1, PADIS_HID, 1, 2, exact + 1, n) == 0) {
                        pads++;
                        for (k = 0; k < 4; k++) {
                                uint8_t *q;
                                n = (size_t)(rand() % 65);
                                q = (uint8_t *)malloc(n + 1);
                                memset(p, 0, sizeof p);
                                for (m = 0; m < (int)n; m++)
                                        q[m + 1] = (uint8_t)rand();
                                pad_report(1, q + 1, n);
                                free(q);
                        }
                }
                free(exact);
        }
        CHECK(pads > 50000);
        for (i = 0; i < 200000; i++) {
                pad_init();
                pad_plug_as(1, 1 + i % 2, 0x045e, 0x0b00, NULL, 0);
                for (k = 0; k < 4; k++) {
                        n = (size_t)(rand() % 65);
                        exact = (uint8_t *)malloc(n + 1);
                        for (m = 0; m < (int)n; m++)
                                exact[m] = (uint8_t)(m == 0 && rand() % 2 ? "\0\2\7\40"[rand() % 4] : rand());
                        pad_report(1, exact, n);
                        pad_output(1, out, (uint32_t)i);
                        free(exact);
                }
        }
}

int
main(void)
{
        reads();
        hid();
        one();
        two_in_one();
        older();
        table();
        nonsense();
        printf("test_hidpad: %d checks, %d failed\n", checks, failed);
        return failed != 0;
}
