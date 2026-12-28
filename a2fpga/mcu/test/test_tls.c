/*
 * test_tls.c -- whose memory it is, TLS's or the world's; who may have the session, and
 * that one can be dropped wherever it is.  test_tls.py has whole sessions.
 * SPDX-License-Identifier: MIT
 */
#include <stdio.h>
#include <string.h>

#include "cardmcu.h"
#include "phys.h"
#include "tls.h"

static int bad;
static uint32_t now, turns;
static uint8_t o[2044];
static size_t l;

static void
is(int right, const char *what)
{
        printf("%s %s\n", right ? "ok  " : "BAD ", what);
        bad += !right;
}

static uint32_t ms(void) { return now; }
static uint32_t tick(void) { return turns++; }  /* a turn of work is so many looks */
static int rnd(uint8_t *p, size_t n) { while (n-- > 0) *p++ = (uint8_t)(n * 37 + turns); return 0; }

static struct tls_io io = { ms, tick, 50, rnd, phys_lend, phys_uses, phys_back };

static int
begin(int who)
{
        uint8_t q[13] = { (uint8_t)who, 1, 2, 3, 0, 0, 0, 0x6b, 0, 'a', '.', 'b', 'c' };

        return tls_request(CARDMCU_TLBEGIN, q, sizeof q, o, sizeof o, &l) == CARDMCU_OK && l == 1 ? o[0] : -1;
}

static int
turn(int who, int number)
{
        uint8_t q[8] = { (uint8_t)who, 1, 2, 3, (uint8_t)number, 0, 0, 0 };

        return tls_request(CARDMCU_TLTURN, q, sizeof q, o, sizeof o, &l) == CARDMCU_OK && l >= TLS_HEAD &&
            o[0] == number ? o[1] : -1;
}

static int
finish(int who)
{
        uint8_t q[4] = { (uint8_t)who, 1, 2, 3 };

        return tls_request(CARDMCU_TLEND, q, 4, o, sizeof o, &l);
}

static int
world(void)
{
        static const uint8_t q[8] = { 0, 0, 40, 0, 10, 0, 0xff, 0 };

        return phys_request(CARDMCU_PHNEW, q, 8, o, sizeof o, &l);
}

static int
clean(void)
{
        size_t n, i;
        uint8_t *p = phys_lend(&n, 0);

        for (i = 0; p != NULL && i < n && p[i] == 0; i++)
                ;
        if (p != NULL)
                phys_back();
        return p != NULL && i == n;
}

int
main(void)
{
        uint8_t q[300] = { 0 }, first[2044];
        size_t n, k;
        int i, r;

        is(tls_request(CARDMCU_TLBEGIN, q, 20, o, sizeof o, &l) == CARDMCU_EOP, "nothing before it is set up");
        tls_init(&io);
        is(!tls_work(), "nor any work");
        is(turn(1, 1) == TLS_GONE && l == TLS_HEAD, "no session: gone");
        is(finish(1) == CARDMCU_OK, "an end too many");

        is(world() == CARDMCU_OK, "a world");
        tls_work();
        now += TLS_IDLE_MS - 1;
        is(begin(1) == TLS_BUSY, "it is played in: busy");
        q[0] = 1, q[1] = 1;
        r = phys_request(CARDMCU_PHSTEP, q, 2, o, sizeof o, &l);
        tls_work();
        now += TLS_IDLE_MS - 1;
        is(r == CARDMCU_OK && begin(1) == TLS_BUSY, "a step, and it still is");
        now++;
        is(begin(1) == TLS_WORKING, "nobody has for 10 s: a session");
        is(phys_request(CARDMCU_PHSTEP, q, 2, o, sizeof o, &l) == CARDMCU_ESLOT, "and there is no world");
        is(world() == CARDMCU_EFAIL, "nor a new one");
        is(begin(1) >= 0 && o[0] != TLS_BUSY, "begun again under its id");
        is(begin(2) == TLS_BUSY && turn(2, 1) == TLS_GONE, "another's: busy");
        for (i = 0; i < 100000 && tls_work(); i++)
                ;
        is(turn(1, 1) == TLS_SHAKING && l > 100, "a greeting to the server");
        memcpy(first, o, n = l);
        is(turn(1, 1) == TLS_SHAKING && l == n && memcmp(first, o, n) == 0, "the same request, the same answer");
        is(turn(1, 2) == TLS_SHAKING && l == TLS_HEAD, "the next, nothing more");
        is(finish(1) == CARDMCU_OK && turn(1, 3) == TLS_GONE && clean(), "ended, and nothing left behind");
        is(world() == CARDMCU_OK, "a world again");

        now += TLS_IDLE_MS;
        tls_work();
        now += TLS_IDLE_MS;
        is(begin(1) == TLS_WORKING, "and a session");
        now += TLS_DEAD_MS - 1;
        turn(1, 1);
        now += TLS_DEAD_MS - 1;
        tls_work();
        is(turn(1, 2) != TLS_GONE, "it is asked for in time");
        now += TLS_DEAD_MS;
        tls_work();
        is(turn(1, 3) == TLS_GONE && clean(), "nobody asks for 30 s: gone");

        /* Dropped after any number of turns of work, and the next one as good as new. */
        io.slice = 5;
        for (i = 0, r = 1; i < 400; i++) {
                r &= begin(3) == TLS_WORKING;
                for (k = 0; k < (size_t)i * 3 && tls_work(); k++)
                        ;
                finish(3);
                r &= clean();
        }
        is(r, "dropped in 400 places");
        io.slice = 1000000;
        begin(4);
        while (tls_work())
                ;
        is(turn(4, 1) == TLS_SHAKING && l > 100, "and it still works");
        q[0] = 4, q[1] = 1, q[2] = 2, q[3] = 3, q[4] = 2, q[5] = 0, q[6] = 200, q[7] = 0;
        memcpy(q + 8, "HTTP/1.1 400 Bad Request\r\n\r\n", 28);
        r = tls_request(CARDMCU_TLTURN, q, 208, o, sizeof o, &l);
        is(r == CARDMCU_OK && o[1] == TLS_FAILED && (o[2] | o[3] << 8) != 0, "not TLS at the other end: failed, with a reason");
        q[6] = 201;
        is(tls_request(CARDMCU_TLTURN, q, 208, o, sizeof o, &l) == CARDMCU_EARGS, "more than there is");
        finish(4);
        for (i = 0; i < 300; i++)
                for (k = CARDMCU_TLBEGIN; k <= CARDMCU_TLEND; k++) {
                        memset(q, i, sizeof q);
                        tls_request((int)k, q, (size_t)i, o, 256 + (size_t)i, &l);
                }
        is(1, "no request reads past its end");
        printf("%d bad\n", bad);
        return bad != 0;
}
