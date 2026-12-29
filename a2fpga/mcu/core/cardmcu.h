/*
 * cardmcu.h -- the far end of the A2FPGA card's crypto link: one request in,
 * one answer out.
 *
 * Written for FGX's A2FPGA card.
 * SPDX-License-Identifier: MIT
 *
 * The same code runs on the card's BL616, in a program on a Mac or PC, and in
 * MAME.  It allocates nothing, calls no system, and needs only memcpy, memmove
 * and memset.  Payloads only: cardlink.h has the framing.
 */
#ifndef CARDMCU_H
#define CARDMCU_H

#include <stddef.h>
#include <stdint.h>

#include "aes.h"
#include "sha.h"

#ifdef __cplusplus
extern "C" {
#endif

#define CARDMCU_PROTOCOL        2
#define CARDMCU_MAXPAYLOAD      2048
#define CARDMCU_SLOTS           4       /* each, of hashes and of AES keys */

#define CARDMCU_PING            0x00
#define CARDMCU_INFO            0x01
#define CARDMCU_RANDOM          0x02
#define CARDMCU_HASH_START      0x10
#define CARDMCU_HASH_DATA       0x11
#define CARDMCU_HASH_END        0x12
#define CARDMCU_HASH            0x13
#define CARDMCU_HMAC            0x20
#define CARDMCU_AES_KEY         0x30
#define CARDMCU_AES             0x31
#define CARDMCU_PBKDF2          0x40
#define CARDMCU_X25519          0x50

/*
 * Protocol 2, ../PROTOCOL.md: complete in themselves, so that any can be sent
 * again, and with a check at the end of both payloads.
 */
#define CARDMCU_ECHO            0x80
#define CARDMCU_ABOUT           0x81
#define CARDMCU_RAND            0x82
#define CARDMCU_DIGEST          0x83
#define CARDMCU_SEAL            0x84
#define CARDMCU_OPEN            0x85
#define CARDMCU_STRETCH         0x86
#define CARDMCU_DH              0x87
#define CARDMCU_EDPUB           0x88
#define CARDMCU_EDSIGN          0x89
#define CARDMCU_EDCHECK         0x8a
#define CARDMCU_UPINFO          0x90    /* update.h's, where there is one */
#define CARDMCU_UPLOOK          0x91
#define CARDMCU_UPPUT           0x92
#define CARDMCU_UPSUM           0x93
#define CARDMCU_UPGO            0x94
#define CARDMCU_UPGOOD          0x95

#define CARDMCU_FIRST           1       /* flags: pieces of one message */
#define CARDMCU_LAST            2
/*
 * Data that always fits a SEAL or an OPEN, whatever the keys; the last piece of
 * CTS, which may not be short, can have 16 more.
 */
#define CARDMCU_PIECE           1664

/* Both keep well inside a quarter of a second on the BL616. */
#define CARDMCU_ROUNDS          2048    /* most that STRETCH does at a time */
#define CARDMCU_MAXRAND         256     /* most bytes that RAND gives */
#define CARDMCU_MAXSIGN         1948    /* bytes that EDSIGN signs */

#define CARDMCU_OK              0
#define CARDMCU_EOP             1       /* unknown op */
#define CARDMCU_EARGS           2       /* bad arguments */
#define CARDMCU_ESLOT           3       /* no such slot, or nothing in it */
#define CARDMCU_EFAIL           4
#define CARDMCU_EMAC            5       /* not the right MAC or signature */

/* Fill buf with n random bytes; 0 if it could, nonzero if not. */
typedef int cardmcu_random_fn(void *ctx, uint8_t *buf, size_t n);

struct update;

/* phys.h's phys_request(), mp3.h's mp3_request(), radio.h's radio_request(), usb.h's
 * usb_request() and tls.h's tls_request(). */
typedef int cardmcu_phys_fn(int op, const uint8_t *p, size_t n, uint8_t *out,
    size_t max, size_t *len);

struct cardmcu {
        struct update *up;              /* NULL: it has no flash to write */
        cardmcu_phys_fn *phys;          /* NULL: it has no world of things */
        cardmcu_phys_fn *mp3;           /* NULL: it decodes no MP3 */
        cardmcu_phys_fn *radio;         /* NULL: its radio is off for good */
        cardmcu_phys_fn *usb;           /* NULL: its USB port is nobody's host */
        cardmcu_phys_fn *tls;           /* NULL: it has no TLS */
        cardmcu_random_fn *random;
        void *ctx;
        const char *name;
        uint32_t max_rounds;
        struct sha hash[CARDMCU_SLOTS];
        struct aes key[CARDMCU_SLOTS];
};

/*
 * name is what "info" answers with, and must outlive c; random may be NULL, and
 * then that op fails.  max_rounds limits CARDMCU_PBKDF2, whose caller could otherwise
 * ask for hours of work: a request for more than that many rounds fails.  They
 * count again for each digest's length of output, and SHA-512's count three
 * times, which is what they cost on a 32-bit processor.  0 is no limit.
 * c->up, c->phys, c->mp3, c->radio, c->usb and c->tls are NULL afterwards, and the
 * caller's to set.
 */
void cardmcu_init(struct cardmcu *c, const char *name,
    cardmcu_random_fn *random, void *ctx, uint32_t max_rounds);

/*
 * Do the request and return the answer's length, at most respmax.  resp must
 * not overlap req; CARDMCU_MAXPAYLOAD bytes of it are always enough, and an
 * answer that does not fit becomes a failure.  0, for no answer, if the request
 * is empty or respmax is under 2, and for protocol 2's, under 4, or if the
 * request's check is wrong.
 */
size_t cardmcu_request(struct cardmcu *c, const uint8_t *req, size_t reqlen,
    uint8_t *resp, size_t respmax);

/*
 * Protocol 2's check: CRC-16, polynomial $8005, low bit first.  A request's
 * starts from $FFFF and an answer's from its request's.  It goes on the end low
 * byte first, and a payload with its own check on it comes to 0.
 */
uint16_t cardmcu_check(uint16_t crc, const uint8_t *p, size_t n);

#ifdef __cplusplus
}
#endif
#endif
