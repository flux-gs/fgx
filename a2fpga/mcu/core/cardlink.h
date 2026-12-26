/*
 * cardlink.h -- frames and events on the wire between the A2FPGA card and its
 * far end.
 *
 * Written for FGX's A2FPGA card.
 * SPDX-License-Identifier: MIT
 *
 *   frame, both ways:     $A5 lenlo lenhi payload(1..2048) crclo crchi
 *   event, to the card:   $5A type 7-bytes sum
 *
 *   sound, to the card:   $C3 and 64 samples: left, right, 16 bits each
 *   and from the card:    $C3, between frames: send a block
 *
 * The CRC is CRC-16/CCITT-FALSE over the length and the payload; an event's ten
 * bytes add to 0 mod 256.
 */
#ifndef CARDLINK_H
#define CARDLINK_H

#include <stddef.h>
#include <stdint.h>

#ifdef __cplusplus
extern "C" {
#endif

#define CARDLINK_BAUD           2000000
#define CARDLINK_MAXPAYLOAD     2048
#define CARDLINK_MAXFRAME       (CARDLINK_MAXPAYLOAD + 5)
#define CARDLINK_EVENT          10      /* bytes in an event */
#define CARDLINK_SOUND          0xc3    /* before a block, and to ask for one */
#define CARDLINK_EVENT_MS       500     /* "I am here" is sent this often */

#define CARDLINK_EV_HERE        0
#define CARDLINK_EV_KEYBOARD    1
#define CARDLINK_EV_MOUSE       2       /* held (4 left, 2 middle, 1 right), right, down */

#define CARDLINK_GOT_FRAME      1
#define CARDLINK_GOT_EVENT      2

/*
 * A receiver.  After cardlink_rx_init():
 *
 *      for (got = cardlink_rx_byte(rx, byte); got; got = cardlink_rx_next(rx))
 *              use rx->data, rx->len
 *
 * A frame gives its payload; an event gives 8 bytes, type first.  They are good
 * until the next call.  After a false start or a bad CRC the receiver looks for
 * a start again in the bytes it already holds, so noise that looks like the
 * head of a frame does not cost the real frame behind it: that frame comes out
 * when enough bytes have followed, or when the line has been quiet for longer
 * than any gap inside a frame and cardlink_rx_idle() is called, in the same
 * loop in place of cardlink_rx_byte().
 */
struct cardlink_rx {
        const uint8_t *data;
        size_t len;
        int events;                     /* look for events too */
        size_t n;                       /* bytes held */
        size_t used;                    /* of them, done with */
        uint8_t buf[CARDLINK_MAXFRAME];
};

/*
 * What the card sends, before a receiver sees it: 1 if the byte is part of a frame, 0 if
 * it is $C3 between frames, which asks for a block of sound.  A frame may hold any
 * byte, so its length is followed; and its bytes come one behind the other, so after
 * CARDLINK_GAP milliseconds without one what comes next begins anew.  Without that, a
 * byte that was lost on the way would have the next frames taken for the rest of its
 * frame, and their $C3 taken out of them.  Here, so that an interrupt has it at hand.
 */
#define CARDLINK_GAP            2

struct cardlink_sift {
        uint32_t when, left;
        int state;                      /* 0 between frames; then what comes next */
};

static inline int
cardlink_sift(struct cardlink_sift *s, uint8_t c, uint32_t ms)
{
        if (ms - s->when >= CARDLINK_GAP)
                s->state = 0;
        s->when = ms;
        switch (s->state) {
        case 0:
                if (c == CARDLINK_SOUND)
                        return 0;
                s->state = c == 0xa5;
                break;
        case 1:
                s->left = c;
                s->state = 2;
                break;
        case 2:
                s->left |= (uint32_t)c << 8;
                s->state = s->left <= CARDLINK_MAXPAYLOAD ? 3 : 0;
                s->left += 2;
                break;
        default:
                if (--s->left == 0)
                        s->state = 0;
        }
        return 1;
}

/* events: nonzero at the card's end, 0 at the far end, which gets none. */
void cardlink_rx_init(struct cardlink_rx *rx, int events);
int cardlink_rx_byte(struct cardlink_rx *rx, uint8_t byte);
int cardlink_rx_next(struct cardlink_rx *rx);
int cardlink_rx_idle(struct cardlink_rx *rx);

/* Both return the bytes written; a frame, 0 if len or outmax is no good. */
size_t cardlink_frame(uint8_t *out, size_t outmax, const uint8_t *payload,
    size_t len);
size_t cardlink_event(uint8_t out[CARDLINK_EVENT], uint8_t type,
    const uint8_t data[7]);

uint16_t cardlink_crc(uint16_t crc, const uint8_t *p, size_t n);

#ifdef __cplusplus
}
#endif
#endif
