/*
 * cardlink.c -- frames and events on the card's serial link.  See cardlink.h.
 * SPDX-License-Identifier: MIT
 */
#include <string.h>

#include "cardlink.h"

#define FRAME   0xa5
#define EVENT   0x5a

/* Poly $1021, high bit first, a byte at a time.  Start with $FFFF. */
uint16_t
cardlink_crc(uint16_t crc, const uint8_t *p, size_t n)
{
        uint32_t c = crc, x;

        while (n-- > 0) {
                x = (c >> 8 ^ *p++) & 0xff;
                x ^= x >> 4;
                c = (c << 8 ^ x << 12 ^ x << 5 ^ x) & 0xffff;
        }
        return (uint16_t)c;
}

void
cardlink_rx_init(struct cardlink_rx *rx, int events)
{
        memset(rx, 0, sizeof *rx);
        rx->events = events;
}

int
cardlink_rx_next(struct cardlink_rx *rx)
{
        const uint8_t *p;
        size_t at = rx->used, left, len, i;
        uint16_t crc;
        uint8_t sum;
        int got = 0;

        for (; at < rx->n; at++) {
                p = rx->buf + at;
                left = rx->n - at;
                if (p[0] == FRAME) {
                        if (left < 3)
                                break;
                        len = p[1] | (size_t)p[2] << 8;
                        if (len == 0 || len > CARDLINK_MAXPAYLOAD)
                                continue;
                        if (left < len + 5)
                                break;
                        crc = cardlink_crc(0xffff, p + 1, len + 2);
                        if (p[len + 3] != (crc & 0xff) || p[len + 4] != crc >> 8)
                                continue;
                        rx->data = p + 3;
                        rx->len = len;
                        rx->used = at + len + 5;
                        got = CARDLINK_GOT_FRAME;
                        break;
                }
                if (p[0] == EVENT && rx->events) {
                        if (left < CARDLINK_EVENT)
                                break;
                        for (sum = 0, i = 0; i < CARDLINK_EVENT; i++)
                                sum = (uint8_t)(sum + p[i]);
                        if (sum != 0)
                                continue;
                        rx->data = p + 1;
                        rx->len = 8;
                        rx->used = at + CARDLINK_EVENT;
                        got = CARDLINK_GOT_EVENT;
                        break;
                }
        }
        if (got)
                return got;
        /*
         * What is left begins with part of a frame or event, so it is short of
         * the buffer by at least a byte.
         */
        rx->n -= at;
        memmove(rx->buf, rx->buf + at, rx->n);
        rx->used = 0;
        return 0;
}

int
cardlink_rx_byte(struct cardlink_rx *rx, uint8_t byte)
{
        if (rx->used > 0) {
                rx->n -= rx->used;
                memmove(rx->buf, rx->buf + rx->used, rx->n);
                rx->used = 0;
        }
        if (rx->n < sizeof rx->buf)
                rx->buf[rx->n++] = byte;
        /* In the middle of a frame there is nothing to look at yet. */
        if (rx->n > 3 && rx->buf[0] == FRAME &&
            rx->n < (rx->buf[1] | (size_t)rx->buf[2] << 8) + 5 &&
            (rx->buf[1] | (size_t)rx->buf[2] << 8) <= CARDLINK_MAXPAYLOAD)
                return 0;
        return cardlink_rx_next(rx);
}

int
cardlink_rx_idle(struct cardlink_rx *rx)
{
        int got = cardlink_rx_next(rx);

        while (!got && rx->n > 0) {     /* what is first will never finish */
                rx->used = 1;
                got = cardlink_rx_next(rx);
        }
        return got;
}

size_t
cardlink_frame(uint8_t *out, size_t outmax, const uint8_t *payload, size_t len)
{
        uint16_t crc;

        if (len == 0 || len > CARDLINK_MAXPAYLOAD || outmax < len + 5)
                return 0;
        out[0] = FRAME;
        out[1] = (uint8_t)len;
        out[2] = (uint8_t)(len >> 8);
        memcpy(out + 3, payload, len);
        crc = cardlink_crc(0xffff, out + 1, len + 2);
        out[len + 3] = (uint8_t)crc;
        out[len + 4] = (uint8_t)(crc >> 8);
        return len + 5;
}

size_t
cardlink_event(uint8_t out[CARDLINK_EVENT], uint8_t type, const uint8_t data[7])
{
        uint8_t sum = 0;
        int i;

        out[0] = EVENT;
        out[1] = type;
        memcpy(out + 2, data, 7);
        for (i = 0; i < CARDLINK_EVENT - 1; i++)
                sum = (uint8_t)(sum + out[i]);
        out[CARDLINK_EVENT - 1] = (uint8_t)-sum;
        return CARDLINK_EVENT;
}
