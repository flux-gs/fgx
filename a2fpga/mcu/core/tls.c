/*
 * tls.c -- one TLS session: see tls.h.  The work is Mbed TLS's.
 *
 * Written for FGX's A2FPGA card.
 * SPDX-License-Identifier: MIT
 */
#include <string.h>
#include <time.h>

#include "mbedtls/entropy.h"
#include "mbedtls/memory_buffer_alloc.h"
#include "mbedtls/platform.h"
#include "mbedtls/platform_time.h"
#include "mbedtls/ssl.h"
#include "psa/crypto.h"

#include "cardmcu.h"
#include "co.h"
#include "tls.h"
#include "tls_tick.h"

#define STACK           12288           /* of which 3.2 KB, and the interrupts */
#define LEAST           49152           /* of heap: a handshake takes 42 KB */
#define STEPS           4               /* turns of work inside a request */

enum { RUN, NEWS, ROOT, OVER };         /* what the session waits for */

/* At the front of the memory that is lent. */
struct session {
        uint8_t stack[STACK];
        uint8_t in[4096];               /* from the network, and to it */
        uint8_t net[2048];
        uint8_t text[2048];             /* for the program, and from it; or a root */
        uint8_t said[2048];
        uint8_t kept[CARDMCU_MAXPAYLOAD];       /* the last answer */
        size_t nin, nnet, ntext, nsaid, nkept;
        size_t size;                    /* of all that is lent */
        const uint8_t *name;            /* of the root that is wanted */
        size_t nname;
        uint8_t id[4];
        int number;                     /* the last request's, or -1 */
        int state, waits, news, reason;
        int unchecked, closed, last;
        uint32_t time, begun, asked;
        char host[256];
        uint64_t heap[];
};

static const struct tls_io *io;
static struct session *s;
static mbedtls_ssl_context ssl;
static mbedtls_ssl_config conf;
static int inside;                      /* it is the session that runs */
static uint32_t since;                  /* when it was let go on */
static unsigned uses;                   /* of the memory, by whoever lends it */
static uint32_t used_ms;

/* ---- the session's own line of work ---- */

static void
leave(int waits)
{
        s->waits = waits;
        inside = 0;
        co_back();
        inside = 1;
}

void
tls_tick(void)
{
        if (inside && io->clock() - since >= io->slice)
                leave(RUN);
}

static int
put(void *ctx, const unsigned char *p, size_t n)
{
        size_t room = sizeof s->net - s->nnet;

        (void)ctx;
        if (n > room)
                n = room;
        if (n == 0)
                return MBEDTLS_ERR_SSL_WANT_WRITE;
        memcpy(s->net + s->nnet, p, n);
        s->nnet += n;
        return (int)n;
}

static int
get(void *ctx, unsigned char *p, size_t n)
{
        (void)ctx;
        if (s->nin == 0)
                return s->closed ? 0 : MBEDTLS_ERR_SSL_WANT_READ;
        if (n > s->nin)
                n = s->nin;
        memcpy(p, s->in, n);
        s->nin -= n;
        memmove(s->in, s->in + n, s->nin);
        return (int)n;
}

static int
some_random(void *ctx, unsigned char *p, size_t n)
{
        (void)ctx;
        return psa_generate_random(p, n) == PSA_SUCCESS ? 0 : -1;
}

/* The roots that can have signed child.  Mbed TLS frees them, and after a failure too
 * the heap is cleared as one. */
static int
find_root(void *ctx, const mbedtls_x509_crt *child, mbedtls_x509_crt **found)
{
        mbedtls_x509_crt *list = NULL;
        int r = 0;

        (void)ctx;
        s->name = child->issuer_raw.p;
        s->nname = child->issuer_raw.len;
        do {
                s->state = TLS_WANTROOT;
                leave(ROOT);
                s->state = TLS_WORKING;
                if (s->nsaid > 0 && r == 0) {
                        if (list == NULL) {
                                list = mbedtls_calloc(1, sizeof *list);
                                if (list == NULL)
                                        return MBEDTLS_ERR_X509_ALLOC_FAILED;
                                mbedtls_x509_crt_init(list);
                        }
                        r = mbedtls_x509_crt_parse_der(list, s->said, s->nsaid);
                }
                s->nsaid = 0;
        } while (!s->last);
        *found = list;
        return r;
}

static int
waiting(int r)
{
        return r == MBEDTLS_ERR_SSL_WANT_READ || r == MBEDTLS_ERR_SSL_WANT_WRITE;
}

/* 0 when the server has ended it. */
static int
session(void)
{
        int r, did;

        if ((r = psa_crypto_init()) != 0 ||
            (r = mbedtls_ssl_config_defaults(&conf, MBEDTLS_SSL_IS_CLIENT,
            MBEDTLS_SSL_TRANSPORT_STREAM, MBEDTLS_SSL_PRESET_DEFAULT)) != 0)
                return r;
        mbedtls_ssl_conf_rng(&conf, some_random, NULL);
        mbedtls_ssl_conf_ca_cb(&conf, find_root, NULL);
        if (s->unchecked)
                mbedtls_ssl_conf_authmode(&conf, MBEDTLS_SSL_VERIFY_NONE);
        if ((r = mbedtls_ssl_setup(&ssl, &conf)) != 0 ||
            (r = mbedtls_ssl_set_hostname(&ssl, s->host)) != 0)
                return r;
        mbedtls_ssl_set_bio(&ssl, NULL, put, get, NULL);
        while ((r = mbedtls_ssl_handshake(&ssl)) != 0) {
                if (!waiting(r))
                        return r;
                s->state = TLS_SHAKING;
                leave(NEWS);
                s->state = TLS_WORKING;
        }
        for (;;) {
                s->state = TLS_OPEN;
                did = 0;
                if (s->nsaid > 0) {
                        r = mbedtls_ssl_write(&ssl, s->said, s->nsaid);
                        if (r > 0) {
                                s->nsaid -= (size_t)r;
                                memmove(s->said, s->said + r, s->nsaid);
                                did = 1;
                        } else if (!waiting(r))
                                return r;
                }
                if (s->ntext < sizeof s->text) {
                        r = mbedtls_ssl_read(&ssl, s->text + s->ntext,
                            sizeof s->text - s->ntext);
                        if (r > 0) {
                                s->ntext += (size_t)r;
                                did = 1;
                        } else if (r == MBEDTLS_ERR_SSL_PEER_CLOSE_NOTIFY)
                                return 0;
                        else if (r == 0)        /* the network's end, and not the server's */
                                return MBEDTLS_ERR_SSL_CONN_EOF;
                        else if (r == MBEDTLS_ERR_SSL_RECEIVED_NEW_SESSION_TICKET)
                                did = 1;
                        else if (!waiting(r))
                                return r;
                }
                if (!did)
                        leave(NEWS);
        }
}

static void
body(void)
{
        inside = 1;
        s->reason = session();
        s->state = s->reason == 0 ? TLS_ENDED : TLS_FAILED;
        for (;;)
                leave(OVER);
}

/* ---- what Mbed TLS asks of its surroundings ---- */

static mbedtls_time_t
the_time(mbedtls_time_t *t)
{
        mbedtls_time_t v = (mbedtls_time_t)s->time +
            (mbedtls_time_t)((io->ms() - s->begun) / 1000);

        if (t != NULL)
                *t = v;
        return v;
}

mbedtls_ms_time_t
mbedtls_ms_time(void)
{
        return (mbedtls_ms_time_t)io->ms();
}

/* Days since 1970 as a date: in years that begin with March a leap day is the last. */
struct tm *
mbedtls_platform_gmtime_r(const mbedtls_time_t *t, struct tm *b)
{
        long days = (long)(*t / 86400), secs = (long)(*t % 86400);
        long z = days + 719468, era = z / 146097, d = z - era * 146097;
        long y = (d - d / 1460 + d / 36524 - d / 146096) / 365;
        long yday = d - (365 * y + y / 4 - y / 100);
        long m = (5 * yday + 2) / 153;

        memset(b, 0, sizeof *b);
        b->tm_mday = (int)(yday - (153 * m + 2) / 5 + 1);
        b->tm_mon = (int)(m < 10 ? m + 2 : m - 10);
        b->tm_year = (int)(y + era * 400 + (b->tm_mon <= 1) - 1900);
        b->tm_hour = (int)(secs / 3600);
        b->tm_min = (int)(secs / 60 % 60);
        b->tm_sec = (int)(secs % 60);
        return b;
}

int
mbedtls_hardware_poll(void *ctx, unsigned char *p, size_t n, size_t *got)
{
        (void)ctx;
        *got = 0;
        if (io->random(p, n) != 0)
                return MBEDTLS_ERR_ENTROPY_SOURCE_FAILED;
        *got = n;
        return 0;
}

/* ---- the main line ---- */

void
tls_init(const struct tls_io *with)
{
        io = with;
        uses = io->uses();
        used_ms = io->ms();
}

/* The session may be in the middle of anything.  What it had is in its heap, so only
 * what Mbed TLS keeps for itself has to be put right. */
static void
end(void)
{
        if (s == NULL)
                return;
        co_drop();
        mbedtls_psa_crypto_free();
        mbedtls_memory_buffer_alloc_free();
        memset(&ssl, 0, sizeof ssl);
        memset(&conf, 0, sizeof conf);
        memset(s, 0, s->size);
        s = NULL;
        io->back();
}

/* A turn of work, or 0 if it waits for something that has not come. */
static int
slice(void)
{
        if (s == NULL || s->waits == OVER || s->waits == ROOT ||
            (s->waits == NEWS && !s->news))
                return 0;
        s->news = 0;
        since = io->clock();
        co_go();
        return 1;
}

int
tls_work(void)
{
        if (io == NULL)
                return 0;
        if (io->uses() != uses) {
                uses = io->uses();
                used_ms = io->ms();
        }
        if (s != NULL && io->ms() - s->asked >= TLS_DEAD_MS)
                end();
        return slice();
}

static int
begin(const uint8_t *p, size_t n)
{
        struct session *m;
        size_t size;

        if (s != NULL)
                return memcmp(s->id, p, 4) == 0 ? s->state : TLS_BUSY;
        m = (struct session *)(void *)io->lend(&size, io->ms() - used_ms >= TLS_IDLE_MS);
        if (m == NULL)
                return TLS_BUSY;
        if (size < sizeof *m + LEAST) {
                io->back();
                return TLS_BUSY;
        }
        s = m;
        memset(s, 0, size);
        s->size = size;
        memcpy(s->id, p, 4);
        s->time = p[4] | (uint32_t)p[5] << 8 | (uint32_t)p[6] << 16 | (uint32_t)p[7] << 24;
        s->unchecked = p[8] & TLF_UNCHECKED;
        memcpy(s->host, p + 9, n - 9);
        s->number = -1;
        s->begun = s->asked = io->ms();
        memset(s->stack, 0xa5, sizeof s->stack);
        mbedtls_memory_buffer_alloc_init((unsigned char *)s->heap, size - sizeof *s);
        mbedtls_platform_set_time(the_time);
        mbedtls_ssl_init(&ssl);
        mbedtls_ssl_config_init(&conf);
        co_make(s->stack, sizeof s->stack, body);
        return TLS_WORKING;
}

static void
two(uint8_t *p, size_t v)
{
        p[0] = (uint8_t)v;
        p[1] = (uint8_t)(v >> 8);
}

/* flags, n (2), n bytes from the network, text; as much of both as there is room for */
static void
turn(const uint8_t *p, size_t n, size_t max)
{
        uint8_t *a = s->kept;
        size_t net = p[1] | (size_t)p[2] << 8, text = n - 3 - net, k;
        const uint8_t *said = p + 3 + net;
        int i;

        if (net > sizeof s->in - s->nin)
                net = sizeof s->in - s->nin;
        memcpy(s->in + s->nin, p + 3, net);
        s->nin += net;
        if (s->state != TLS_OPEN)
                text = 0;
        if (text > sizeof s->said - s->nsaid)
                text = sizeof s->said - s->nsaid;
        memcpy(s->said + s->nsaid, said, text);
        s->nsaid += text;
        if (p[0] & TLF_CLOSED)
                s->closed = 1;
        s->news = 1;
        for (i = 0; i < STEPS && slice(); i++)
                ;
        a[1] = (uint8_t)s->state;
        two(a + 2, (size_t)(s->reason < 0 ? -s->reason : s->reason));
        two(a + 4, s->reason == MBEDTLS_ERR_X509_CERT_VERIFY_FAILED ?
            mbedtls_ssl_get_verify_result(&ssl) : 0);
        two(a + 6, net);
        two(a + 8, text);
        max -= TLS_HEAD;
        k = s->nnet < max ? s->nnet : max;
        two(a + 10, k);
        memcpy(a + TLS_HEAD, s->net, k);
        s->nnet -= k;
        memmove(s->net, s->net + k, s->nnet);
        a += TLS_HEAD + k;
        max -= k;
        s->nkept = TLS_HEAD + k;
        if (s->state == TLS_WANTROOT) {
                k = s->nname <= max ? s->nname : 0;
                memcpy(a, s->name, k);
        } else {
                k = s->ntext < max ? s->ntext : max;
                memcpy(a, s->text, k);
                s->ntext -= k;
                memmove(s->text, s->text + k, s->ntext);
        }
        s->nkept += k;
        s->news = 1;                    /* there is room again */
}

int
tls_request(int op, const uint8_t *p, size_t n, uint8_t *out, size_t max,
    size_t *len)
{
        int ours;

        if (io == NULL || op < CARDMCU_TLBEGIN || op > CARDMCU_TLEND)
                return CARDMCU_EOP;
        if (n < 4 || max < 256 || max > sizeof s->kept)
                return CARDMCU_EARGS;
        ours = s != NULL && memcmp(s->id, p, 4) == 0;
        if (ours)
                s->asked = io->ms();
        switch (op) {
        case CARDMCU_TLBEGIN:
                if (n < 10 || n - 9 >= sizeof s->host || memchr(p + 9, 0, n - 9) != NULL)
                        return CARDMCU_EARGS;
                out[0] = (uint8_t)begin(p, n);
                *len = 1;
                return CARDMCU_OK;

        case CARDMCU_TLEND:
                if (ours)
                        end();
                return CARDMCU_OK;

        case CARDMCU_TLROOT:
                if (n < 6 || n - 6 > sizeof s->said)
                        return CARDMCU_EARGS;
                break;

        case CARDMCU_TLTURN:
                if (n < 8 || (p[6] | (size_t)p[7] << 8) > n - 8)
                        return CARDMCU_EARGS;
        }
        if (!ours) {
                out[0] = p[4];
                out[1] = TLS_GONE;
                memset(out + 2, 0, TLS_HEAD - 2);
                *len = op == CARDMCU_TLTURN ? TLS_HEAD : 2;
                return CARDMCU_OK;
        }
        if (p[4] != s->number) {
                s->number = p[4];
                s->kept[0] = p[4];
                if (op == CARDMCU_TLTURN)
                        turn(p + 5, n - 5, max);
                else {
                        if (s->waits == ROOT) {
                                s->last = p[5];
                                s->nsaid = n - 6;
                                memcpy(s->said, p + 6, n - 6);
                                s->waits = RUN;
                                s->state = TLS_WORKING;
                        }
                        s->kept[1] = (uint8_t)s->state;
                        s->nkept = 2;
                }
        }
        if (s->nkept > max)
                return CARDMCU_EFAIL;
        memcpy(out, s->kept, s->nkept);
        *len = s->nkept;
        return CARDMCU_OK;
}

size_t
tls_used(size_t *stack)
{
        size_t most = 0, n = 0;

        if (s != NULL) {
                while (n < sizeof s->stack && s->stack[n] == 0xa5)
                        n++;
                n = sizeof s->stack - n;
#ifdef MBEDTLS_MEMORY_DEBUG
                {
                        size_t blocks;

                        mbedtls_memory_buffer_alloc_max_get(&most, &blocks);
                }
#endif
        }
        *stack = n;
        return most;
}
