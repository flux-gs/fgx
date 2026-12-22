/*
 * update.c -- new programs for the card's two chips.  See update.h.
 * SPDX-License-Identifier: MIT
 */
#include <string.h>

#include "cardmcu.h"
#include "gowin.h"
#include "sha.h"
#include "update.h"

#define ENTRY   64                      /* bytes of one in the record */
#define ENTRIES (UPDATE_SECTOR / ENTRY)
#define USED    46                      /* of them; the check is the last two */

#define IO(u)   (u)->io
#define CTX(u)  (u)->io->ctx

static uint32_t
get4(const uint8_t *p)
{
        return p[0] | (uint32_t)p[1] << 8 | (uint32_t)p[2] << 16 |
            (uint32_t)p[3] << 24;
}

static void
put4(uint8_t *p, uint32_t v)
{
        p[0] = (uint8_t)v;
        p[1] = (uint8_t)(v >> 8);
        p[2] = (uint8_t)(v >> 16);
        p[3] = (uint8_t)(v >> 24);
}

int
update_may(uint32_t at, size_t n)
{
        static const struct {
                uint32_t at, n;
        } area[] = {
                { UPDATE_STAGE, UPDATE_AREA },
                { UPDATE_RECORD, UPDATE_KEEPER + UPDATE_SECTOR - UPDATE_RECORD },
                { UPDATE_KEPT, UPDATE_AREA },
        };
        unsigned i;

        for (i = 0; i < sizeof area / sizeof area[0]; i++)
                if (at >= area[i].at && n <= area[i].n &&
                    at - area[i].at <= area[i].n - n)
                        return n > 0;
        return 0;
}

/* ---- the record, and the keeper, which is a record of one entry ---- */

static void
pack(uint8_t e[ENTRY], const struct update_order *o)
{
        uint16_t check;

        memset(e, 0xff, ENTRY);
        memcpy(e, "CUP1", 4);
        e[4] = o->kind;
        e[5] = o->state;
        e[6] = o->reason;
        put4(e + 8, o->size);
        memcpy(e + 12, o->sha, 32);
        check = cardmcu_check(0xffff, e, USED - 2);
        e[USED - 2] = (uint8_t)check;
        e[USED - 1] = (uint8_t)(check >> 8);
}

static int
unpack(struct update_order *o, const uint8_t e[ENTRY])
{
        if (memcmp(e, "CUP1", 4) != 0 || cardmcu_check(0xffff, e, USED) != 0)
                return -1;
        o->kind = e[4];
        o->state = e[5];
        o->reason = e[6];
        o->size = get4(e + 8);
        memcpy(o->sha, e + 12, 32);
        return 0;
}

/*
 * Write the order down as it is now; -1 if it does not stand there afterwards.  An
 * erase that is cut short may leave anything, so the old entries are made worthless
 * before it, the last, which counts, last.
 */
static int
say(struct update *u, int state, int reason)
{
        uint8_t e[ENTRY], is[ENTRY];
        uint32_t at;
        unsigned i;

        u->now.state = (uint8_t)state;
        u->now.reason = (uint8_t)reason;
        if (u->entry >= ENTRIES || state == UPDATE_ORDERED) {
                memset(e, 0, ENTRY);
                for (i = 0; i < u->entry; i++)
                        IO(u)->write(CTX(u), UPDATE_RECORD + i * ENTRY, e, ENTRY);
                if (IO(u)->erase(CTX(u), UPDATE_RECORD, UPDATE_SECTOR) == 0)
                        u->entry = 0;
                else if (u->entry >= ENTRIES)
                        return -1;
        }
        pack(e, &u->now);
        at = UPDATE_RECORD + u->entry++ * ENTRY;
        return IO(u)->write(CTX(u), at, e, ENTRY) == 0 &&
            IO(u)->read(CTX(u), at, is, ENTRY) == 0 &&
            memcmp(e, is, ENTRY) == 0 ? 0 : -1;
}

void
update_init(struct update *u, const struct update_io *io)
{
        struct update_order o;
        uint8_t e[ENTRY];
        unsigned i, k;

        memset(u, 0, sizeof *u);
        u->io = io;
        for (i = 0; i < ENTRIES; i++) {
                if (io->read(io->ctx, UPDATE_RECORD + i * ENTRY, e, ENTRY) != 0)
                        break;
                for (k = 0; k < ENTRY && e[k] == 0xff; k++)
                        ;
                if (k < ENTRY)
                        u->entry = i + 1;
                if (unpack(&o, e) == 0)         /* one cut short is skipped, */
                        u->now = o;             /*   and one that is missing */
        }
        u->resume = u->now.state == UPDATE_ORDERED ||
            u->now.state == UPDATE_WRITING || u->now.state == UPDATE_TRIAL ||
            u->now.state == UPDATE_BACKING;
}

/* ---- sums and looks ---- */

static int
sum(struct update *u, uint32_t at, uint32_t n, uint8_t digest[32])
{
        struct sha s;
        uint32_t k;

        sha_init(&s, SHA_256);
        for (; n > 0; at += k, n -= k) {
                k = n < UPDATE_SECTOR ? n : UPDATE_SECTOR;
                if (IO(u)->read(CTX(u), at, u->buf, k) != 0)
                        return -1;
                sha_update(&s, u->buf, k);
        }
        sha_final(&s, digest);
        return 0;
}

static int
sum_is(struct update *u, uint32_t at, uint32_t n, const uint8_t sha[32])
{
        uint8_t digest[32];

        return sum(u, at, n, digest) == 0 && memcmp(digest, sha, 32) == 0;
}

/* $FF, Gowin's sync word, and the FPGA's number 6 bytes after that. */
static int
fpga_file(const uint8_t *p)
{
        int i;

        for (i = 0; i < 54 && p[i] == 0xff; i++)
                ;
        return p[i] == 0xa5 && p[i + 1] == 0xc3 &&
            p[i + 6] == (uint8_t)(GOWIN_ID >> 24) &&
            p[i + 7] == (uint8_t)(GOWIN_ID >> 16) &&
            p[i + 8] == (uint8_t)(GOWIN_ID >> 8) && p[i + 9] == (uint8_t)GOWIN_ID;
}

/* Is STAGE what was ordered? */
static int
staged(struct update *u)
{
        if (!sum_is(u, UPDATE_STAGE, u->now.size, u->now.sha) ||
            IO(u)->read(CTX(u), UPDATE_STAGE, u->buf, 64) != 0)
                return 0;
        return u->now.kind == UPDATE_FPGA ? fpga_file(u->buf) :
            memcmp(u->buf, "BFNP", 4) == 0;
}

static int
keeper(struct update *u, struct update_order *o)
{
        uint8_t e[ENTRY];

        return IO(u)->read(CTX(u), UPDATE_KEEPER, e, ENTRY) == 0 &&
            unpack(o, e) == 0;
}

static int
kept(struct update *u)
{
        struct update_order o;

        return keeper(u, &o) && sum_is(u, UPDATE_KEPT, UPDATE_AREA, o.sha);
}

/* ---- the FPGA, which is down from here on ---- */

/* What its flash holds into KEPT; it is read twice, and has to be alike. */
static int
keep(struct update *u)
{
        struct update_order o;
        struct sha s;
        uint8_t e[ENTRY];
        uint32_t at;

        if (IO(u)->erase(CTX(u), UPDATE_KEEPER, UPDATE_SECTOR) != 0)
                return -1;
        for (at = 0; at < UPDATE_AREA; at += 65536)
                if (IO(u)->erase(CTX(u), UPDATE_KEPT + at, 65536) != 0)
                        return -1;
        for (at = 0; at < UPDATE_AREA; at += UPDATE_SECTOR)
                if (IO(u)->fpga_read(CTX(u), at, u->buf, UPDATE_SECTOR) != 0 ||
                    IO(u)->write(CTX(u), UPDATE_KEPT + at, u->buf,
                    UPDATE_SECTOR) != 0)
                        return -1;
        sha_init(&s, SHA_256);
        for (at = 0; at < UPDATE_AREA; at += UPDATE_SECTOR) {
                if (IO(u)->fpga_read(CTX(u), at, u->buf, UPDATE_SECTOR) != 0 ||
                    IO(u)->read(CTX(u), UPDATE_KEPT + at, u->back,
                    UPDATE_SECTOR) != 0 ||
                    memcmp(u->buf, u->back, UPDATE_SECTOR) != 0 ||
                    (at == 0 && !fpga_file(u->buf)))
                        return -1;
                sha_update(&s, u->buf, UPDATE_SECTOR);
        }
        memset(&o, 0, sizeof o);
        o.size = UPDATE_AREA;
        sha_final(&s, o.sha);
        pack(e, &o);
        return IO(u)->write(CTX(u), UPDATE_KEEPER, e, ENTRY);
}

/*
 * A rehearsal with something in KEPT already leaves that alone: it may be what
 * somebody wants to go back to.  Is what comes over JTAG twice the same?
 */
static int
steady(struct update *u)
{
        struct sha s;
        uint8_t sum[2][32];
        uint32_t at;
        int i;

        for (i = 0; i < 2; i++) {
                sha_init(&s, SHA_256);
                for (at = 0; at < UPDATE_AREA; at += UPDATE_SECTOR) {
                        if (IO(u)->fpga_read(CTX(u), at, u->buf,
                            UPDATE_SECTOR) != 0)
                                return 0;
                        sha_update(&s, u->buf, UPDATE_SECTOR);
                }
                sha_final(&s, sum[i]);
        }
        return memcmp(sum[0], sum[1], 32) == 0;
}

/* n bytes at from into its flash, and read them back; a second time if need be. */
static int
burn(struct update *u, uint32_t from, uint32_t n)
{
        uint32_t at, k, i, j;
        int tries, good;

        for (tries = 0; tries < 2; tries++) {
                good = 1;
                for (at = 0; good && at < n; at += GOWIN_BLOCK)
                        good = IO(u)->fpga_erase(CTX(u), at) == 0;
                for (at = 0; good && at < n; at += k) {
                        k = n - at < UPDATE_SECTOR ? n - at : UPDATE_SECTOR;
                        good = IO(u)->read(CTX(u), from + at, u->buf, k) == 0;
                        for (i = 0; good && i < k; i += j) {
                                j = k - i < GOWIN_PAGE ? k - i : GOWIN_PAGE;
                                good = IO(u)->fpga_write(CTX(u), at + i,
                                    u->buf + i, j) == 0;
                        }
                }
                for (at = 0; good && at < n; at += k) {
                        k = n - at < UPDATE_SECTOR ? n - at : UPDATE_SECTOR;
                        good = IO(u)->read(CTX(u), from + at, u->buf, k) == 0 &&
                            IO(u)->fpga_read(CTX(u), at, u->back, k) == 0 &&
                            memcmp(u->buf, u->back, k) == 0;
                }
                if (good)
                        return 0;
        }
        return -1;
}

/* Let it load; a second time if the first came to nothing. */
static int
load(struct update *u)
{
        return IO(u)->fpga_load(CTX(u)) == 0 || IO(u)->fpga_load(CTX(u)) == 0 ?
            0 : -1;
}

/*
 * Back to what it ran before.  The FPGA may be up or down.  If this fails too,
 * the record still says BACKING, and the next power-up tries again.  If BACKING
 * cannot be written down, only an order has to wait: in the other cases the
 * record has something that leads here too.
 */
static void
back(struct update *u, int why)
{
        if (!kept(u)) {
                load(u);
                say(u, UPDATE_FAILED, UPDATE_EKEPT);
        } else if (u->now.state != UPDATE_BACKING &&
            say(u, UPDATE_BACKING, why) != 0 && why == UPDATE_ASKED) {
                load(u);
                say(u, UPDATE_FAILED, UPDATE_EWRITE);
        } else if (IO(u)->fpga_enter(CTX(u)) != 0) {
                load(u);
        } else if (burn(u, UPDATE_KEPT, UPDATE_AREA) == 0 && load(u) == 0)
                say(u, UPDATE_BACK, why);
}

/* What was ordered into the FPGA's flash, its old program being safe in KEPT. */
static void
renew(struct update *u)
{
        if (burn(u, UPDATE_STAGE, u->now.size) != 0) {
                back(u, UPDATE_EWRITE);
                return;
        }
        say(u, UPDATE_TRIAL, 0);
        if (load(u) != 0)
                back(u, UPDATE_ELOAD);
        u->timed = 1;
        u->since = IO(u)->ms(CTX(u));
}

/* ---- */

/*
 * The power has been off, and the FPGA has tried to load what its flash holds.
 *
 * If it runs, that is whole, for it has a checksum, and it stays: it may be the new
 * program or the old, or one that somebody put there by other means meanwhile.
 *
 * If we write it now, the IIgs has started without the card.  Nobody will speak
 * to it until the next start, so that is no reason to go back.
 */
static void
resume(struct update *u)
{
        int runs;

        if (u->now.state == UPDATE_ORDERED) {
                say(u, UPDATE_FAILED, UPDATE_ECUT);
                return;
        }
        if (u->now.kind == UPDATE_OURS) {       /* it is us: are we whole? */
                if (sum_is(u, IO(u)->own(CTX(u)), u->now.size, u->now.sha))
                        say(u, UPDATE_DONE, 0);
                else
                        say(u, UPDATE_FAILED, UPDATE_ECUT);
                return;
        }
        IO(u)->pins(CTX(u), 1);
        runs = IO(u)->fpga_wait(CTX(u)) == 0;
        if (runs && u->now.state == UPDATE_TRIAL) {
                u->timed = 1;
                u->since = IO(u)->ms(CTX(u));
        } else if (runs && u->now.state == UPDATE_BACKING)
                say(u, UPDATE_BACK, u->now.reason);
        else if (runs)
                say(u, UPDATE_DONE, UPDATE_EWHICH);
        else if (IO(u)->fpga_id(CTX(u)) != GOWIN_ID)
                ;                               /* the next power-up, then */
        else if (u->now.state == UPDATE_BACKING)
                back(u, u->now.reason);
        else if (u->now.state == UPDATE_TRIAL)
                back(u, UPDATE_ELOAD);
        else if (!staged(u))
                back(u, UPDATE_EFILE);
        else if (IO(u)->fpga_enter(CTX(u)) == 0) {
                renew(u);
                u->timed = 0;
        } else
                load(u);
        IO(u)->pins(CTX(u), 0);
}

/* Begin.  Until WRITING is written down, a power cut changes nothing. */
static void
begin(struct update *u)
{
        struct update_order o;
        int kind = u->now.kind;

        say(u, UPDATE_ORDERED, 0);
        if ((kind == UPDATE_FPGA || kind == UPDATE_OURS) && !staged(u)) {
                say(u, UPDATE_FAILED, UPDATE_EFILE);
                return;
        }
        if (kind == UPDATE_UNDO && !kept(u)) {
                say(u, UPDATE_FAILED, UPDATE_EKEPT);
                return;
        }
        if (kind == UPDATE_OURS) {
                if (say(u, UPDATE_WRITING, 0) != 0)
                        say(u, UPDATE_FAILED, UPDATE_EWRITE);
                else if (IO(u)->become(CTX(u), u->now.size) == 0)
                        resume(u);
                else
                        say(u, UPDATE_FAILED, UPDATE_EPLACE);
                return;
        }
        IO(u)->sleep(CTX(u), 200);      /* the answer is read through the FPGA */
        IO(u)->pins(CTX(u), 1);
        if (IO(u)->fpga_id(CTX(u)) != GOWIN_ID) {
                say(u, UPDATE_FAILED, UPDATE_EFPGA);
        } else if (IO(u)->fpga_enter(CTX(u)) != 0) {
                load(u);
                say(u, UPDATE_FAILED, UPDATE_EFPGA);
        } else if (kind == UPDATE_UNDO) {
                back(u, UPDATE_ASKED);
        } else if (kind == UPDATE_TRY && keeper(u, &o) ?
            !steady(u) : keep(u) != 0) {
                load(u);
                say(u, UPDATE_FAILED, UPDATE_EKEEP);
        } else if (kind == UPDATE_TRY) {
                if (load(u) == 0)
                        say(u, UPDATE_DONE, 0);
                else
                        say(u, UPDATE_FAILED, UPDATE_ELOAD);
        } else if (say(u, UPDATE_WRITING, 0) != 0) {
                load(u);
                say(u, UPDATE_FAILED, UPDATE_EWRITE);
        } else
                renew(u);
        IO(u)->pins(CTX(u), 0);
}

int
update_run(struct update *u)
{
        if (u->resume) {
                u->resume = 0;
                resume(u);
                return 1;
        }
        if (u->waiting) {
                u->waiting = 0;
                u->now = u->next;
                begin(u);
                return 1;
        }
        if (u->now.state == UPDATE_TRIAL && u->timed &&
            IO(u)->ms(CTX(u)) - u->since >= UPDATE_PATIENCE) {
                IO(u)->pins(CTX(u), 1);
                back(u, UPDATE_ESILENT);
                IO(u)->pins(CTX(u), 0);
                return 1;
        }
        return 0;
}

/* ---- the requests ---- */

/*
 * A piece of a file.  If it is there already it was sent again.  If it needs the
 * sector erased, what is in front of it there is put back, and what is behind it is
 * not: that is a former file's, and gone for the next piece.
 */
static int
put(struct update *u, uint32_t at, const uint8_t *p, size_t n)
{
        uint32_t in = at % UPDATE_SECTOR;
        size_t i;

        if (at % UPDATE_PIECE != 0 || n < 1 || n > UPDATE_PIECE ||
            at >= UPDATE_AREA)
                return CARDMCU_EARGS;
        at += UPDATE_STAGE;
        if (IO(u)->read(CTX(u), at, u->back, n) != 0)
                return CARDMCU_EFAIL;
        if (memcmp(u->back, p, n) == 0)
                return CARDMCU_OK;
        for (i = 0; i < n && (u->back[i] & p[i]) == p[i]; i++)
                ;
        if (i < n && ((in > 0 &&
            IO(u)->read(CTX(u), at - in, u->buf, in) != 0) ||
            IO(u)->erase(CTX(u), at - in, UPDATE_SECTOR) != 0 || (in > 0 &&
            IO(u)->write(CTX(u), at - in, u->buf, in) != 0)))
                return CARDMCU_EFAIL;
        if (IO(u)->write(CTX(u), at, p, n) != 0 ||
            IO(u)->read(CTX(u), at, u->back, n) != 0 ||
            memcmp(u->back, p, n) != 0)
                return CARDMCU_EFAIL;
        return CARDMCU_OK;
}

/* area, flags, offset (4), count (4), [state] */
static int
area_sum(struct update *u, const uint8_t *p, size_t n, uint8_t *out, size_t max,
    size_t *len)
{
        struct sha s;
        uint32_t at, left, size, k;

        if (n < 10 || p[0] > 2 || p[1] & ~(CARDMCU_FIRST | CARDMCU_LAST))
                return CARDMCU_EARGS;
        at = get4(p + 2);
        left = get4(p + 6);
        size = p[0] == 2 ? UPDATE_OWNMAX : UPDATE_AREA;
        if (left > 65536 || at > size || left > size - at ||
            (!(p[1] & CARDMCU_LAST) && left % 128 != 0))
                return CARDMCU_EARGS;
        if (p[1] & CARDMCU_FIRST) {
                if (n != 10)
                        return CARDMCU_EARGS;
                sha_init(&s, SHA_256);
        } else if (sha_load(&s, SHA_256, p + 10, n - 10) != n - 10 ||
            s.len % 128 != 0)
                return CARDMCU_EARGS;
        if (max < 40)
                return CARDMCU_EFAIL;
        at += p[0] == 0 ? UPDATE_STAGE : p[0] == 1 ? UPDATE_KEPT :
            IO(u)->own(CTX(u));
        for (; left > 0; at += k, left -= k) {
                k = left < UPDATE_SECTOR ? left : UPDATE_SECTOR;
                if (IO(u)->read(CTX(u), at, u->back, k) != 0)
                        return CARDMCU_EFAIL;
                sha_update(&s, u->back, k);
        }
        if (p[1] & CARDMCU_LAST) {
                sha_final(&s, out);
                *len = 32;
        } else
                *len = sha_save(&s, out);
        return CARDMCU_OK;
}

/* kind, state, reason, whether there is something in KEPT, size (4) */
static void
head(struct update *u, uint8_t out[8])
{
        const struct update_order *o = u->waiting ? &u->next : &u->now;
        struct update_order k;

        out[0] = o->kind;
        out[1] = o->state;
        out[2] = o->reason;
        out[3] = (uint8_t)keeper(u, &k);
        put4(out + 4, o->size);
}

int
update_request(struct update *u, int op, const uint8_t *p, size_t n,
    uint8_t *out, size_t max, size_t *len)
{
        uint8_t h[8];

        switch (op) {
        case CARDMCU_UPINFO:
                if (n != 0)
                        return CARDMCU_EARGS;
                if (max < 40)
                        return CARDMCU_EFAIL;
                head(u, out);
                memcpy(out + 8, (u->waiting ? &u->next : &u->now)->sha, 32);
                *len = 40;
                return CARDMCU_OK;

        case CARDMCU_UPGOOD:    /* what UPINFO's answer begins with (8) */
                head(u, h);
                if (h[1] == UPDATE_DONE)        /* it was sent again */
                        h[1] = UPDATE_TRIAL;
                if (n != 8 || h[1] != UPDATE_TRIAL || memcmp(h, p, 8) != 0)
                        return CARDMCU_EARGS;
                if (u->now.state == UPDATE_TRIAL)
                        say(u, UPDATE_DONE, 0);
                return CARDMCU_OK;

        case CARDMCU_UPLOOK:
                if (n != 0)
                        return CARDMCU_EARGS;
                if (max < 5)
                        return CARDMCU_EFAIL;
                IO(u)->pins(CTX(u), 1);
                put4(out, IO(u)->fpga_id(CTX(u)));
                out[4] = (uint8_t)IO(u)->fpga_running(CTX(u));
                IO(u)->pins(CTX(u), 0);
                *len = 5;
                return CARDMCU_OK;

        case CARDMCU_UPPUT:                     /* offset (4), bytes */
                if (n < 4)
                        return CARDMCU_EARGS;
                return put(u, get4(p), p + 4, n - 4);

        case CARDMCU_UPSUM:
                return area_sum(u, p, n, out, max, len);

        case CARDMCU_UPGO:                      /* kind, size (4), sha (32) */
                if (n != 37 || p[0] > UPDATE_UNDO)
                        return CARDMCU_EARGS;
                u->next.kind = p[0];
                u->next.state = UPDATE_ORDERED;
                u->next.reason = 0;
                u->next.size = get4(p + 1);
                memcpy(u->next.sha, p + 5, 32);
                if ((p[0] == UPDATE_FPGA || p[0] == UPDATE_OURS) &&
                    (u->next.size < UPDATE_AREA / 16 || u->next.size >
                    (p[0] == UPDATE_OURS ? UPDATE_OWNMAX : UPDATE_AREA)))
                        return CARDMCU_EARGS;
                u->waiting = 1;
                return CARDMCU_OK;
        }
        return CARDMCU_EOP;
}
