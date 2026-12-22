/*
 * update.h -- new programs for the card's two chips, sent over the mailbox.
 *
 * Written for FGX's A2FPGA card.
 * SPDX-License-Identifier: MIT
 *
 * A file comes in pieces into the microcontroller's own flash, STAGE, and is
 * checked there.  Then one order has it installed.  While the FPGA is written it
 * is dead, and the mailbox with it, so nobody can be asked anything: what was
 * ordered and how far it has got is in a record in the flash, and after a power
 * cut the work goes on from there.  What the FPGA's flash held before is kept, and
 * goes back if the new program does not load, or if nobody says UPGOOD: that takes
 * an answer of ours to have come through the FPGA, and a request back.
 *
 * ../PROTOCOL.md has the requests.
 */
#ifndef UPDATE_H
#define UPDATE_H

#include <stddef.h>
#include <stdint.h>

#ifdef __cplusplus
extern "C" {
#endif

/*
 * The microcontroller's flash, 4 MB.  Below STAGE are Sipeed's programmer at 0 and
 * our own program at OWN; at $200000 are Sipeed's settings.  Nothing here writes
 * any of those three.  In a chip that is not locked to Sipeed's firmware our own
 * program is at 0, and nothing else is below STAGE: own() says where it is.
 */
#ifndef UPDATE_BLOCKS
#define UPDATE_BLOCKS   14              /* of 64 KB; a GW2AR-18's is 907,418 */
#endif
#define UPDATE_AREA     (UPDATE_BLOCKS * 65536u)
#define UPDATE_OWN      0x040000u
#define UPDATE_OWNMAX   0x040000u
#define UPDATE_STAGE    0x100000u
#define UPDATE_RECORD   0x1f0000u
#define UPDATE_KEEPER   0x1f1000u       /* says what is in KEPT */
#define UPDATE_KEPT     0x210000u
#define UPDATE_SECTOR   4096u

#define UPDATE_PIECE    1024            /* bytes in a PUT, at most */

/* kinds of order */
#define UPDATE_TRY      0               /* the FPGA down and up, nothing new */
#define UPDATE_FPGA     1
#define UPDATE_OURS     2               /* the microcontroller's own program */
#define UPDATE_UNDO     3               /* the FPGA's from KEPT */

/* states */
#define UPDATE_NONE     0
#define UPDATE_ORDERED  1               /* nothing is changed yet */
#define UPDATE_WRITING  2
#define UPDATE_TRIAL    3               /* it runs; nobody has said so yet */
#define UPDATE_DONE     4
#define UPDATE_FAILED   5               /* and nothing is changed */
#define UPDATE_BACKING  6               /* the kept program is being written */
#define UPDATE_BACK     7               /* it runs */

/* reasons, for the last three, and EWHICH with DONE */
#define UPDATE_ASKED    0               /* UNDO */
#define UPDATE_EFILE    1               /* not what it should be, or damaged */
#define UPDATE_EFPGA    2               /* the FPGA does not answer, or let go */
#define UPDATE_EKEEP    3               /* its program could not be kept */
#define UPDATE_EKEPT    4               /* there is none to go back to */
#define UPDATE_EWRITE   5               /* it did not read back as written */
#define UPDATE_ELOAD    6               /* the FPGA did not load it */
#define UPDATE_ESILENT  7               /* nobody said UPGOOD in 5 minutes */
#define UPDATE_ECUT     8               /* the power went before it began */
#define UPDATE_EPLACE   9               /* our own program is in neither place */
#define UPDATE_EWHICH   10              /* cut while writing, and yet it runs */

#define UPDATE_PATIENCE (5 * 60 * 1000u)        /* ms */

/* What the hardware does.  Those that return int: 0 or -1. */
struct update_io {
        void *ctx;
        uint32_t (*ms)(void *ctx);
        void (*sleep)(void *ctx, uint32_t ms);

        /* the microcontroller's flash; an erase is of whole sectors */
        int (*read)(void *ctx, uint32_t at, uint8_t *p, size_t n);
        int (*erase)(void *ctx, uint32_t at, size_t n);
        int (*write)(void *ctx, uint32_t at, const uint8_t *p, size_t n);
        /* where our own program is: OWN or 0 */
        uint32_t (*own)(void *ctx);
        /* STAGE over that, and start it: does not return.  -1: it cannot, and
         * has done nothing.  0, from a model: think of it as started. */
        int (*become)(void *ctx, uint32_t size);

        /* the FPGA: gowin.h */
        void (*pins)(void *ctx, int on);        /* take them, or leave them idle */
        uint32_t (*fpga_id)(void *ctx);
        int (*fpga_running)(void *ctx);
        int (*fpga_enter)(void *ctx);
        int (*fpga_load)(void *ctx);
        int (*fpga_wait)(void *ctx);
        int (*fpga_read)(void *ctx, uint32_t at, uint8_t *p, size_t n);
        int (*fpga_erase)(void *ctx, uint32_t at);      /* 64 KB */
        int (*fpga_write)(void *ctx, uint32_t at, const uint8_t *p, size_t n);
};

struct update_order {
        uint8_t kind, state, reason;
        uint32_t size;
        uint8_t sha[32];
};

struct update {
        const struct update_io *io;
        struct update_order now;        /* the record's last word */
        struct update_order next;       /* what UPGO has asked for */
        int waiting;                    /*   and is not begun */
        int resume;                     /* a power cut to make good */
        unsigned entry;                 /* the record's next free one */
        int timed;                      /* the trial has an end */
        uint32_t since;                 /*   and began then */
        uint8_t buf[UPDATE_SECTOR], back[UPDATE_SECTOR];
};

/* Reads the record.  io must outlive u. */
void update_init(struct update *u, const struct update_io *io);

/* One of CARDMCU_UPINFO and on: as run2() in cardmcu.c. */
int update_request(struct update *u, int op, const uint8_t *p, size_t n,
    uint8_t *out, size_t max, size_t *len);

/* Whether these bytes of the microcontroller's flash are update.c's to change. */
int update_may(uint32_t at, size_t n);

/*
 * To be called whenever there is nothing to answer, and once at the start: it does
 * what is ordered, left over, or overdue.  Nonzero if it did something, which
 * may have taken minutes; what has come in meanwhile is worth nothing.
 */
int update_run(struct update *u);

#ifdef __cplusplus
}
#endif
#endif
