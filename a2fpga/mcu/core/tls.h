/*
 * tls.h -- one TLS session, the client's end, moved on by the requests $B4 to $B7.
 * ../PROTOCOL.md has them.
 *
 * Written for FGX's A2FPGA card.
 * SPDX-License-Identifier: MIT
 *
 * It has a line of work of its own (co.h), for a handshake takes far longer than a
 * request may.  All its memory is lent, and cleared before it goes back.
 */
#ifndef TLS_H
#define TLS_H

#include <stddef.h>
#include <stdint.h>

#ifdef __cplusplus
extern "C" {
#endif

#define CARDMCU_TLBEGIN         0xb4    /* id (4), time (4), flags, name */
#define CARDMCU_TLROOT          0xb5    /* id (4), number, last, certificate or nothing */
#define CARDMCU_TLTURN          0xb6    /* id (4), number, flags, n (2), n bytes, text */
#define CARDMCU_TLEND           0xb7    /* id (4) */

#define TLF_UNCHECKED           1       /* BEGIN's flags: any certificate will do */
#define TLF_CLOSED              1       /* TURN's: nothing more comes from the network */

/* states */
#define TLS_WORKING             0       /* ask again */
#define TLS_SHAKING             1       /* it waits for the network */
#define TLS_WANTROOT            2       /* it waits for a root: the text is its name */
#define TLS_OPEN                3
#define TLS_ENDED               4       /* the server has said so */
#define TLS_FAILED              5       /* see the reason */
#define TLS_BUSY                6       /* BEGIN only: the memory is somebody else's */
#define TLS_GONE                7       /* there is no session with that id */

#define TLS_HEAD                12      /* what TURN's answer begins with */

#define TLS_DEAD_MS             30000   /* a session that nobody has asked for */
#define TLS_IDLE_MS             10000   /* a world of things likewise */

struct tls_io {
        uint32_t (*ms)(void);
        uint32_t (*clock)(void);        /* a fast one, and what a turn of work is in it */
        uint32_t slice;
        int (*random)(uint8_t *p, size_t n);            /* 0 if it could */
        /* Memory, or NULL if it is in use, unless anyway; how often that use has been
         * asked for; and the memory back. */
        uint8_t *(*lend)(size_t *n, int anyway);
        unsigned (*uses)(void);
        void (*back)(void);
};

void tls_init(const struct tls_io *io);
int tls_request(int op, const uint8_t *p, size_t n, uint8_t *out, size_t max,
    size_t *len);
int tls_work(void);             /* a turn of work, if there is any: 1 if there was */

/* For tests: the most of its heap and of its stack that the session has used. */
size_t tls_used(size_t *stack);

#ifdef __cplusplus
}
#endif
#endif
