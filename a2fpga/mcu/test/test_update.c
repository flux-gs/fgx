/*
 * test_update.c -- update.c and gowin.c against a model of both flashes and the
 * FPGA, with the power cut at every step.
 * SPDX-License-Identifier: MIT
 *
 * Compiled with UPDATE_BLOCKS=1 for the power cuts, and as it is for the rest.
 */
#include <setjmp.h>
#include "helpers.h"
#include "gowin.h"
#include "update.h"
#include "fpga_model.h"

#define FLASH   0x400000u
#define SETTINGS 0x200000u

static struct fpga_model fpga;
static uint8_t flash[FLASH], before[FLASH];
static int strays, became;
static uint32_t place;                  /* of our own program: UPDATE_OWN or 0 */
static long steps, cut;                 /* the power goes at the cut'th step */
static long calls, fails;               /* the fails'th erase or write does not work */
static jmp_buf power;
static struct update up;

/* Half done, as a power cut leaves it: 64 bytes at a time old, new or neither. */
static void
half(uint8_t *p, size_t n, const uint8_t *now)
{
        size_t i, k;
        int how;

        for (i = 0; i < n; i += 64) {
                how = (int)(rnd() % 3);
                for (k = i; k < i + 64 && k < n; k++)
                        p[k] = how == 0 ? p[k] : how == 1 ? now[k] :
                            (uint8_t)(now[k] & rnd());
        }
}

static int
step(void)
{
        return ++steps == cut;
}

static void
fpga_step(void)
{
        if (step()) {
                if (fpga.head[0] == 0xd8)
                        half(fpga.flash + (fpga.addr & ~0xffffu), 65536,
                            fpga.flash + (fpga.addr & ~0xffffu));
                longjmp(power, 1);
        }
}

/* Only STAGE, the record, the keeper and KEPT. */
static void
guard(uint32_t at, size_t n)
{
        if (!((at >= UPDATE_STAGE && at + n <= UPDATE_STAGE + UPDATE_AREA) ||
            (at >= UPDATE_RECORD && at + n <= UPDATE_KEEPER + UPDATE_SECTOR) ||
            (at >= UPDATE_KEPT && at + n <= UPDATE_KEPT + UPDATE_AREA)))
                strays++;
}

static int
mread(void *ctx, uint32_t at, uint8_t *p, size_t n)
{
        (void)ctx;
        if (at + n > FLASH)
                return -1;
        memcpy(p, flash + at, n);
        return 0;
}

static int
merase(void *ctx, uint32_t at, size_t n)
{
        static uint8_t blank[65536];

        (void)ctx;
        guard(at, n);
        strays += !update_may(at, n);
        if (at % UPDATE_SECTOR != 0 || n % UPDATE_SECTOR != 0 || n > 65536)
                strays++;
        memset(blank, 0xff, sizeof blank);
        if (++calls == fails)
                return -1;
        if (step()) {
                half(flash + at, n, blank);
                longjmp(power, 1);
        }
        memset(flash + at, 0xff, n);
        return 0;
}

static int
mwrite(void *ctx, uint32_t at, const uint8_t *p, size_t n)
{
        size_t i;
        int dies;

        (void)ctx;
        if (++calls == fails)
                return -1;
        dies = step();
        guard(at, n);
        strays += !update_may(at, n);
        if (dies)
                n = rnd() % n;
        for (i = 0; i < n; i++)
                flash[at + i] &= p[i];
        if (dies)
                longjmp(power, 1);
        return 0;
}

static int
mbecome(void *ctx, uint32_t size)
{
        (void)ctx;
        became++;
        if (became == 2)
                return -1;
        memcpy(flash + place, flash + UPDATE_STAGE, size);
        return 0;
}

static uint32_t mown(void *ctx) { (void)ctx; return place; }

static const struct gowin gowin = { &fpga, model_clock, model_ms, model_sleep };

static void pins(void *c, int on) { (void)c, (void)on; }
static uint32_t fid(void *c) { (void)c; return gowin_id(&gowin); }
static int frun(void *c) { (void)c; return gowin_running(&gowin); }
static int fenter(void *c) { (void)c; return gowin_enter(&gowin); }
static int fload(void *c) { (void)c; return gowin_load(&gowin); }
static int fwait(void *c) { (void)c; return gowin_wait(&gowin); }
static int fread_(void *c, uint32_t at, uint8_t *p, size_t n)
{ (void)c; return gowin_read(&gowin, at, p, n); }
static int ferase(void *c, uint32_t at) { (void)c; return gowin_erase(&gowin, at); }
static int fwrite_(void *c, uint32_t at, const uint8_t *p, size_t n)
{ (void)c; return gowin_write(&gowin, at, p, n); }

static const struct update_io io = {
        &fpga, model_ms, model_sleep, mread, merase, mwrite, mown, mbecome, pins, fid,
        frun, fenter, fload, fwait, fread_, ferase, fwrite_
};

/* ---- */

static uint8_t oldp[UPDATE_AREA], newp[UPDATE_AREA], ours[UPDATE_AREA];
static uint32_t newsize, oursize;

static void le4(uint8_t *p, uint32_t v);

static void
program(uint8_t *p, uint32_t n, uint8_t mark)
{
        uint32_t i;

        for (i = 0; i < n; i++)
                p[i] = (uint8_t)rnd();
        memset(p, 0xff, 22);
        memcpy(p + 22, MODEL_HEAD, 10);
        memset(p + 32, mark, 32);
        le4(p + 64, n);
        le4(p + 68, model_sum(p, n));
}

static void
start(void)             /* a card as it is today, with everything else full */
{
        uint32_t i;

        memset(&fpga, 0, sizeof fpga);
        memset(fpga.flash, 0xff, sizeof fpga.flash);
        memcpy(fpga.flash, oldp, UPDATE_AREA);
        fpga.step = fpga_step;
        for (i = 0; i < FLASH; i++)
                flash[i] = (uint8_t)(i * 7 + (i >> 8));
        memset(flash + UPDATE_STAGE, 0xff, SETTINGS - UPDATE_STAGE);
        memset(flash + UPDATE_KEPT, 0xff, UPDATE_AREA);
        memcpy(before, flash, FLASH);
        steps = cut = calls = fails = 0;
        became = 0;
        model_power(&fpga);
        update_init(&up, &io);
        fpga.us += 3e6;
        gowin_id(&gowin);
        mcu.up = &up;
}

static int
ask2(int op, const uint8_t *p, size_t n)        /* -> status, data in resp + 2 */
{
        static uint8_t q[CARDMCU_MAXPAYLOAD];
        uint16_t c;

        q[0] = 9;
        q[1] = (uint8_t)op;
        if (n > 0)
                memcpy(q + 2, p, n);
        c = cardmcu_check(0xffff, q, n + 2);
        q[n + 2] = (uint8_t)c;
        q[n + 3] = (uint8_t)(c >> 8);
        resplen = cardmcu_request(&mcu, q, n + 4, resp, sizeof resp);
        return resplen < 4 ? -1 : resp[1];
}

static void
le4(uint8_t *p, uint32_t v)
{
        int i;

        for (i = 0; i < 4; i++)
                p[i] = (uint8_t)(v >> 8 * i);
}

static int
upload(const uint8_t *file, uint32_t n)
{
        uint8_t q[4 + UPDATE_PIECE];
        uint32_t at, k;
        int bad = 0;

        for (at = 0; at < n; at += k) {
                k = n - at < UPDATE_PIECE ? n - at : UPDATE_PIECE;
                le4(q, at);
                memcpy(q + 4, file + at, k);
                bad |= ask2(CARDMCU_UPPUT, q, 4 + k);
                if (rnd() % 8 == 0)             /* its answer was lost */
                        bad |= ask2(CARDMCU_UPPUT, q, 4 + k);
        }
        return bad;
}

static int
go(int kind, const uint8_t *file, uint32_t n)
{
        uint8_t q[37];
        struct sha s;

        memset(q, 0, sizeof q);
        q[0] = (uint8_t)kind;
        le4(q + 1, n);
        if (file != NULL) {
                sha_init(&s, SHA_256);
                sha_update(&s, file, n);
                sha_final(&s, q + 5);
        }
        return ask2(CARDMCU_UPGO, q, sizeof q);
}

static int
info(void)              /* state, and reason * 16; asked as FGX would */
{
        uint8_t q[8];

        if (ask2(CARDMCU_UPINFO, NULL, 0) != 0 || resplen != 44)
                return -1;
        if (resp[3] == UPDATE_TRIAL) {
                memcpy(q, resp + 2, 8);
                q[4] ^= 1;
                CHECK(ask2(CARDMCU_UPGOOD, q, 8) == CARDMCU_EARGS);
                q[4] ^= 1;
                CHECK(ask2(CARDMCU_UPGOOD, q, 8) == 0 &&
                    ask2(CARDMCU_UPGOOD, q, 8) == 0);
                CHECK(ask2(CARDMCU_UPINFO, NULL, 0) == 0);
        }
        return resp[3] | resp[4] << 4;
}
#define STATE(s, r)     ((s) | (r) << 4)

static int
is(const uint8_t *p, uint32_t n)        /* the FPGA has it and runs it */
{
        return fpga.running && memcmp(fpga.flash, p, n) == 0 &&
            memcmp(fpga.image, p + 32, 32) == 0;
}

static int
rest(void)              /* nobody else's bytes were touched */
{
        return strays == 0 && fpga.errors == 0 &&
            memcmp(flash + (UPDATE_OWN - place), before + (UPDATE_OWN - place),
            UPDATE_OWN) == 0 &&
            memcmp(flash + SETTINGS, before + SETTINGS, 4096) == 0 &&
            memcmp(flash + UPDATE_KEPT + UPDATE_AREA, before + UPDATE_KEPT +
            UPDATE_AREA, FLASH - UPDATE_KEPT - UPDATE_AREA) == 0;
}

static int
own(void)
{
        return memcmp(flash + place, before + place, UPDATE_OWNMAX) == 0;
}

/* ---- */

static void
orders(void)
{
        uint8_t q[64], digest[32];
        struct sha s;
        uint32_t at, k;

        /* the one thing between a mistake and the board's only programmer */
        for (at = 0; at < FLASH; at += 256)
                for (k = 256; k <= 65536; k *= 16)
                        if (update_may(at, k) != (
                            (at >= UPDATE_STAGE && at + k <= UPDATE_STAGE +
                            UPDATE_AREA) || (at >= 0x1f0000 && at + k <= 0x1f2000) ||
                            (at >= 0x210000 && at + k <= 0x210000 + UPDATE_AREA)))
                                strays++;
        CHECK(strays == 0 && !update_may(0, 1) && !update_may(0, FLASH) &&
            !update_may(UPDATE_STAGE, 0) && !update_may(UPDATE_STAGE, FLASH) &&
            !update_may(UPDATE_STAGE, (size_t)0 - 4096) &&
            !update_may(0xfffff000u, 8192) && !update_may(SETTINGS, 1) &&
            !update_may(UPDATE_OWN, 4096));

        start();
        CHECK(fpga.running && info() == UPDATE_NONE);
        CHECK(ask2(CARDMCU_ABOUT, NULL, 0) == 0 && resp[3] == 0x3f);
        CHECK(ask2(CARDMCU_UPLOOK, NULL, 0) == 0 && resplen == 9 &&
            memcmp(resp + 2, "\x1b\x08\0\0\1", 5) == 0);
        CHECK(update_run(&up) == 0 && rest() && resp[5] == 0);

        /* the rehearsal: down, kept, up, and nothing else */
        CHECK(go(UPDATE_TRY, NULL, 0) == 0 && info() == UPDATE_ORDERED);
        CHECK(update_run(&up) == 1 && info() == UPDATE_DONE);
        CHECK(is(oldp, UPDATE_AREA) && rest() && own());
        CHECK(memcmp(flash + UPDATE_KEPT, oldp, UPDATE_AREA) == 0 && resp[5] == 1);
        /* a second one does not touch what is kept */
        memset(flash + UPDATE_KEPT + 5000, 0x55, 10);
        CHECK(go(UPDATE_TRY, NULL, 0) == 0 && update_run(&up) == 1 &&
            info() == UPDATE_DONE && flash[UPDATE_KEPT + 5000] == 0x55);
        start();

        /* a file, and its sum as cardflash asks for it */
        CHECK(upload(newp, newsize) == 0);
        for (at = 0; at < newsize; at += k) {
                k = newsize - at < 65536 / 4 ? newsize - at : 65536 / 4;
                memset(q, 0, sizeof q);
                q[1] = (uint8_t)((at == 0 ? 1 : 0) | (at + k == newsize ? 2 : 0));
                le4(q + 2, at);
                le4(q + 6, k);
                if (at > 0)
                        memcpy(q + 10, resp + 2, 40);
                CHECK(ask2(CARDMCU_UPSUM, q, at == 0 ? 10 : 50) == 0);
        }
        sha_init(&s, SHA_256);
        sha_update(&s, newp, newsize);
        sha_final(&s, digest);
        CHECK(resplen == 36 && memcmp(resp + 2, digest, 32) == 0);

        CHECK(go(UPDATE_FPGA, newp, newsize) == 0 && update_run(&up) == 1);
        CHECK(up.now.state == UPDATE_TRIAL && is(newp, newsize));
        CHECK(info() == UPDATE_DONE && update_run(&up) == 0);
        CHECK(rest() && own());

        /* and back, by order; then there again: STAGE still has it */
        CHECK(go(UPDATE_UNDO, NULL, 0) == 0 && update_run(&up) == 1);
        CHECK(info() == STATE(UPDATE_BACK, UPDATE_ASKED) &&
            is(oldp, UPDATE_AREA));
        CHECK(go(UPDATE_FPGA, newp, newsize) == 0 && update_run(&up) == 1);
        CHECK(is(newp, newsize) && info() == UPDATE_DONE);

        /* a third program, that begins as the second did: what is kept now is
         * the second */
        newp[2000] ^= 0xff, newp[newsize - 1] ^= 0xff;
        le4(newp + 68, model_sum(newp, newsize));
        CHECK(upload(newp, newsize) == 0);
        CHECK(go(UPDATE_FPGA, newp, newsize) == 0 && update_run(&up) == 1);
        CHECK(is(newp, newsize) && info() == UPDATE_DONE);
        newp[2000] ^= 0xff, newp[newsize - 1] ^= 0xff;
        le4(newp + 68, model_sum(newp, newsize));
        CHECK(go(UPDATE_UNDO, NULL, 0) == 0 && update_run(&up) == 1);
        CHECK(is(newp, newsize) && info() == STATE(UPDATE_BACK, UPDATE_ASKED));

        /* nobody speaks: after 5 minutes it goes back */
        start();
        CHECK(upload(newp, newsize) == 0);
        CHECK(go(UPDATE_FPGA, newp, newsize) == 0 && update_run(&up) == 1);
        fpga.us += 299e6;
        CHECK(update_run(&up) == 0 && is(newp, newsize));
        fpga.us += 2e6;
        CHECK(update_run(&up) == 1 && is(oldp, UPDATE_AREA));
        CHECK(info() == STATE(UPDATE_BACK, UPDATE_ESILENT) && rest());
        CHECK(update_run(&up) == 0);

        /* for another FPGA */
        start();
        CHECK(upload(newp, newsize) == 0);
        newp[30] = 0;
        CHECK(upload(newp, 1024) == 0 && go(UPDATE_FPGA, newp, newsize) == 0);
        newp[30] = 8;
        CHECK(update_run(&up) == 1 &&
            info() == STATE(UPDATE_FAILED, UPDATE_EFILE) && is(oldp, UPDATE_AREA));

        /* damaged on the way, the wrong kind, the wrong size */
        start();
        CHECK(upload(newp, newsize) == 0);
        flash[UPDATE_STAGE + newsize - 1] ^= 1;
        CHECK(go(UPDATE_FPGA, newp, newsize) == 0 && update_run(&up) == 1);
        CHECK(info() == STATE(UPDATE_FAILED, UPDATE_EFILE) &&
            is(oldp, UPDATE_AREA));
        CHECK(upload(ours, oursize) == 0 && go(UPDATE_FPGA, ours, oursize) == 0 &&
            update_run(&up) == 1);
        CHECK(info() == STATE(UPDATE_FAILED, UPDATE_EFILE));
        CHECK(go(UPDATE_FPGA, newp, 100) == CARDMCU_EARGS);
        le4(q, UPDATE_AREA);
        CHECK(ask2(CARDMCU_UPPUT, q, 5) == CARDMCU_EARGS);
        le4(q, 512);
        CHECK(ask2(CARDMCU_UPPUT, q, 5) == CARDMCU_EARGS);
        le4(q, 0xfffffc00u);
        CHECK(ask2(CARDMCU_UPPUT, q, 5) == CARDMCU_EARGS);
        q[0] = 2, q[1] = 3;
        le4(q + 2, UPDATE_OWNMAX);
        le4(q + 6, 1);
        CHECK(ask2(CARDMCU_UPSUM, q, 10) == CARDMCU_EARGS);
        le4(q + 2, 0xffffffffu);
        CHECK(ask2(CARDMCU_UPSUM, q, 10) == CARDMCU_EARGS);
        CHECK(update_run(&up) == 0 && is(oldp, UPDATE_AREA) && rest() && own());

        /* nothing to go back to */
        start();
        CHECK(go(UPDATE_UNDO, NULL, 0) == 0 && update_run(&up) == 1);
        CHECK(info() == STATE(UPDATE_FAILED, UPDATE_EKEPT) &&
            is(oldp, UPDATE_AREA));

        /* our own program */
        CHECK(upload(ours, oursize) == 0 && go(UPDATE_OURS, newp, oursize) == 0 &&
            update_run(&up) == 1 && became == 0);
        CHECK(info() == STATE(UPDATE_FAILED, UPDATE_EFILE));
        CHECK(go(UPDATE_OURS, ours, oursize) == 0 && update_run(&up) == 1);
        CHECK(became == 1 && memcmp(flash + place, ours, oursize) == 0);
        CHECK(info() == UPDATE_DONE && rest());
        memset(q, 0, 10);               /* its sum, from where it is */
        q[0] = 2, q[1] = 3;
        k = oursize < 65536 ? oursize : 65536;
        le4(q + 6, k);
        sha_init(&s, SHA_256);
        sha_update(&s, ours, k);
        sha_final(&s, digest);
        CHECK(ask2(CARDMCU_UPSUM, q, 10) == 0 && resplen == 36 &&
            memcmp(resp + 2, digest, 32) == 0);
        CHECK(go(UPDATE_OURS, ours, oursize) == 0 && update_run(&up) == 1);
        CHECK(became == 2 && info() == STATE(UPDATE_FAILED, UPDATE_EPLACE));

        /* a page that goes wrong once, and one that always does */
        start();
        CHECK(upload(newp, newsize) == 0);
        fpga.spoil = 1;
        CHECK(go(UPDATE_FPGA, newp, newsize) == 0 && update_run(&up) == 1);
        CHECK(is(newp, newsize) && info() == UPDATE_DONE);
        start();
        CHECK(upload(newp, newsize) == 0);
        fpga.spoil = 1 << 30;
        CHECK(go(UPDATE_FPGA, newp, newsize) == 0 && update_run(&up) == 1);
        CHECK(up.now.state == UPDATE_BACKING && !fpga.running);
        fpga.spoil = 0;                 /* better after a night's rest */
        model_power(&fpga);
        update_init(&up, &io);
        CHECK(update_run(&up) == 1 && is(oldp, UPDATE_AREA));
        CHECK(info() == STATE(UPDATE_BACK, UPDATE_EWRITE) && rest());

        /* no FPGA on the pins; one that does not let go */
        start();
        fpga.dead = 1;
        CHECK(go(UPDATE_TRY, NULL, 0) == 0 && update_run(&up) == 1);
        CHECK(info() == STATE(UPDATE_FAILED, UPDATE_EFPGA));
        fpga.dead = 0;
        fpga.no_enter = 1;
        CHECK(go(UPDATE_TRY, NULL, 0) == 0 && update_run(&up) == 1);
        CHECK(info() == STATE(UPDATE_FAILED, UPDATE_EFPGA) &&
            is(oldp, UPDATE_AREA) && rest());

        /* more orders than the record has room for */
        for (k = 0; k < 70; k++) {
                fpga.no_enter = 1;
                CHECK(go(UPDATE_TRY, NULL, 0) == 0 && update_run(&up) == 1);
        }
        CHECK(rest());
}

/* A program that the FPGA will not load, though the file looks right. */
static void
refuses(void)
{
        start();
        CHECK(upload(newp, newsize) == 0);
        CHECK(go(UPDATE_FPGA, newp, newsize) == 0);
        fpga.refuse = newp[40];
        CHECK(update_run(&up) == 1);
        CHECK(is(oldp, UPDATE_AREA) &&
            info() == STATE(UPDATE_BACK, UPDATE_ELOAD) && rest());
}

static void
on(void)                /* the power comes back, and the FPGA loads */
{
        model_power(&fpga);
        fpga.us += 3e6;
        gowin_id(&gowin);
        update_init(&up, &io);
        update_run(&up);
}

/* What a fresh reader found. */
static void
found(void)
{
        static uint8_t macs[UPDATE_AREA];
        volatile int kind, ok = 0, broken = 0;
        volatile long at;

        /* The card's own writing fails, for good; the card comes out, and another
         * computer writes a program.  That one stays. */
        program(macs, UPDATE_AREA, 'M');
        for (kind = UPDATE_FPGA; kind <= UPDATE_UNDO; kind += 2) {
                start();
                CHECK(upload(newp, newsize) == 0);
                CHECK(go(UPDATE_FPGA, newp, newsize) == 0);
                if (kind == UPDATE_UNDO)
                        fpga.spoil = 1 << 30;
                else {
                        steps = 0;
                        cut = 2 * UPDATE_AREA / 4096 + 200;
                        if (setjmp(power) == 0)
                                update_run(&up);
                        cut = 0;
                }
                if (kind == UPDATE_UNDO)
                        update_run(&up);
                CHECK(up.now.state == (kind == UPDATE_UNDO ? UPDATE_BACKING :
                    UPDATE_WRITING) && !fpga.running);
                fpga.spoil = 0;
                memcpy(fpga.flash, macs, UPDATE_AREA);
                on();
                CHECK(is(macs, UPDATE_AREA));
                fpga.us += 400e6;
                update_run(&up);
                CHECK(is(macs, UPDATE_AREA) && rest());
        }

        /* The power goes while the FPGA is written.  FGX has started without the
         * card before that is made good, so nothing is heard: no reason to go back. */
        start();
        CHECK(upload(newp, newsize) == 0 && go(UPDATE_FPGA, newp, newsize) == 0);
        cut = steps + UPDATE_AREA / 4096 + UPDATE_BLOCKS + 60;
        if (setjmp(power) == 0)
                update_run(&up);
        cut = 0;
        on();
        CHECK(is(newp, newsize));
        fpga.us += 400e6;
        CHECK(update_run(&up) == 0 && is(newp, newsize));
        on();                           /* the next time it is heard */
        CHECK(is(newp, newsize) && info() == UPDATE_DONE && rest());

        /* An erase or a write in the card's own flash does not work, and later the
         * power goes. */
        for (kind = UPDATE_TRY; kind <= UPDATE_UNDO; kind++) {
                if (kind == UPDATE_OURS)
                        continue;
                for (at = 1; at < 60; at++) {
                        start();
                        CHECK(upload(newp, newsize) == 0);
                        CHECK(go(UPDATE_FPGA, newp, newsize) == 0 &&
                            update_run(&up) == 1 && info() == UPDATE_DONE);
                        CHECK(upload(oldp, UPDATE_AREA) == 0);
                        CHECK(go(kind, oldp, UPDATE_AREA) == 0);
                        calls = steps = 0;
                        fails = at;
                        cut = at % 3 == 0 ? 0 : 20 + (long)(rnd() % 400);
                        if (setjmp(power) == 0)
                                update_run(&up);
                        cut = fails = 0;
                        if (at % 3 != 0)
                                on();
                        if (is(oldp, UPDATE_AREA) || is(newp, newsize))
                                ok++;
                        else if (broken++ == 0)
                                printf("kind %d, call %ld fails: state %d reason %d\n",
                                    kind, at, up.now.state, up.now.reason);
                }
        }
        CHECK(broken == 0 && ok > 100 && rest());
}

/*
 * kind, with the power cut at each step, and now and then once more while that is
 * made good.  In the end the FPGA runs the old program or the new, whole.
 */
static void
cuts(int kind, int talks)
{
        static uint8_t sent[FLASH];
        volatile long at, all = 0, again;
        volatile int ups, often = 0, olds = 0, news = 0;
        long every = getenv("EVERY") != NULL ? atol(getenv("EVERY")) : 1;
        int good;

        /* It has been done before, so the record and KEPT are not blank. */
        start();
        CHECK(upload(newp, newsize) == 0 && go(UPDATE_FPGA, newp, newsize) == 0 &&
            update_run(&up) == 1 && info() == UPDATE_DONE);
        memcpy(sent, flash, FLASH);
        for (at = 0; at == 0 || at <= all; at += at != 0 &&
            (at > 12 || ++often % 40 == 0) ? every : at == 0) {
                start();
                memcpy(flash, sent, FLASH);
                if (kind == UPDATE_UNDO)
                        memcpy(fpga.flash, newp, newsize);
                model_power(&fpga);
                fpga.us += 3e6;
                update_init(&up, &io);
                CHECK(go(kind, newp, newsize) == 0);
                steps = 0;
                cut = at;
                again = at != 0 && at % 5 == 0 ? (long)(rnd() % 1200) + 1 : 0;
                ups = 0;
                if (setjmp(power) != 0) {       /* and on again */
                        ups++;
                        model_power(&fpga);
                        update_init(&up, &io);
                        steps = 0;
                        cut = ups == 1 ? again : 0;
                }
                update_run(&up);
                if (at == 0) {
                        all = steps;
                        continue;
                }
                cut = 0;
                fpga.us += 3e6;
                gowin_id(&gowin);
                if (talks && fpga.running)
                        info();
                else if (!talks) {
                        fpga.us += 301e6;
                        update_run(&up);
                        if (up.now.state == UPDATE_TRIAL) {
                                on();           /* not timed until now */
                                fpga.us += 301e6;
                                update_run(&up);
                        }
                }
                good = is(oldp, UPDATE_AREA) ? 1 : is(newp, newsize) ? 2 : 0;
                olds += good == 1;
                news += good == 2 && (talks || up.now.reason != UPDATE_EWHICH);
                if (!good || !rest() || !own() || up.now.state == UPDATE_WRITING ||
                    up.now.state == UPDATE_BACKING ||
                    up.now.state == UPDATE_TRIAL) {
                        printf("cut at %ld of %ld, again at %ld: state %d reason %d\n",
                            at, all, again, up.now.state, up.now.reason);
                        CHECK(0 && "the card is not whole");
                        return;
                }
                checks++;
        }
        CHECK(kind == UPDATE_TRY || !talks ? news == 0 : olds > 0 && news > 0);
        printf("  kind %d, talks %d: cut at %ld steps, %d times old and %d new\n",
            kind, talks, all, olds, news);
}

int
main(void)
{
        program(oldp, UPDATE_AREA, 'o');
        newsize = UPDATE_BLOCKS == 14 ? 907418 : UPDATE_AREA - 1990;
        program(newp, newsize, 'n');
        oursize = 40001;
        if (oursize < UPDATE_AREA / 16)
                oursize = 86001;
        program(ours, oursize, 'm');
        memcpy(ours, "BFNP", 4);
        cardmcu_init(&mcu, "a test", NULL, NULL, 0);
        for (place = 0; place <= UPDATE_OWN; place += UPDATE_OWN) {
                orders();
                refuses();
                found();
        }
        place = UPDATE_OWN;
        if (UPDATE_BLOCKS == 1) {
                cuts(UPDATE_FPGA, 1);
                cuts(UPDATE_FPGA, 0);
                cuts(UPDATE_UNDO, 1);
                cuts(UPDATE_TRY, 1);
        }
        printf("test_update, %d blocks: %d checks, %d failed\n", UPDATE_BLOCKS,
            checks, failures);
        return failures != 0;
}
