/*
 * tls_qemu.c -- core/tls.c with bl616/co.c as RV32, in QEMU's "virt" machine, whose serial
 * port is joined to a server's.  tls_on_qemu.py builds and runs it.
 *
 * Written for FGX's A2FPGA card.
 * SPDX-License-Identifier: MIT
 */
#include <stdint.h>
#include <string.h>

#include "cardmcu.h"
#include "tls.h"
#include "roots.h"

#define UART    ((volatile uint8_t *)0x10000000)

/* As much as the card's world of things has. */
static uint8_t memory[96 * 1024] __attribute__((aligned(16)));
static uint32_t seed = SEED;

static void sys(int op, const void *a)
{ register int x __asm__("a0") = op; register const void *y __asm__("a1") = a;
  __asm__ volatile(".option push\n.option norvc\nslli x0,x0,0x1f\nebreak\nsrai x0,x0,7\n.option pop" : "+r"(x) : "r"(y) : "memory"); }
static void say(const char *s) { sys(4, s); }
static void num(const char *s, uint32_t v) { char b[12], *p = b + 11; int neg = 0; *p = 0; if ((int32_t)v < 0 && s[0] == 'e') { neg = 1; v = -v; }
  do *--p = '0' + v % 10; while (v /= 10); if (neg) *--p = '-'; say(s); say(p); say("\n"); }
static uint64_t ins(void) { uint32_t h, l, h2; do { __asm__ volatile("csrr %0,minstreth\ncsrr %1,minstret\ncsrr %2,minstreth" : "=r"(h), "=r"(l), "=r"(h2)); } while (h != h2); return (uint64_t)h << 32 | l; }
/* a certificate's subject is the sixth thing in it, after [0] version, serial, algorithm, issuer, dates */
static const uint8_t *tl(const uint8_t *p, size_t *n) { size_t l = p[1]; p += 2; if (l > 127) { int k = l & 127; for (l = 0; k--; ) l = l << 8 | *p++; } *n = l; return p; }
const uint8_t *root_named(const uint8_t *dn, size_t n, size_t *len, int *i)
{ const uint8_t *q = rootder, *p, *v; size_t l; int k, j = 0;
  for (; q < rootder + sizeof rootder; q = v + l, j++) { v = tl(q, &l); if (j < *i) continue; p = tl(v, &(size_t){0});
    for (k = 0; k < 5; k++) { size_t m; const uint8_t *w = tl(p, &m); p = w + m; }
    { size_t m; const uint8_t *w = tl(p, &m); if (w + m - p == n && !memcmp(p, dn, n)) { *i = j + 1; *len = v + l - q; return q; } } }
  return 0; }

static uint32_t ms(void) { uint32_t t; __asm__ volatile("rdtime %0" : "=r"(t)); return t / 10000; }
static uint32_t clock_(void) { return (uint32_t)ins(); }
static int rnd(uint8_t *p, size_t n) { while (n--) { seed ^= seed << 13; seed ^= seed >> 17; seed ^= seed << 5; *p++ = seed; } return 0; }
static uint8_t *lend(size_t *n, int anyway) { (void)anyway; *n = sizeof memory; return memory; }
static unsigned uses(void) { return 0; }
static void back(void) { }
/* An instruction takes 1/245,000,000 s on the BL616, so this is 1 ms. */
static const struct tls_io io = { ms, clock_, 245000, rnd, lend, uses, back };

static uint64_t spent;
static uint32_t longest;
static uint8_t q[2044], a[2044];
static size_t l;

static void bye(void) { *(volatile uint32_t *)0x100000 = 0x5555; for (;;); }

static int
work(void)
{
        uint64_t t = ins();
        int r = tls_work();
        uint32_t d = (uint32_t)(ins() - t);

        spent += d;
        if (d > longest)
                longest = d;
        return r;
}

static void
tell(const char *what)
{
        say(what);
        num(": thousands of instructions ", (uint32_t)(spent / 1000));
        num("  longest without a switch, thousands ", longest / 1000);
        spent = longest = 0;
}

void
main_(void)
{
        static const char get[] = "GET " PATH " HTTP/1.0\r\nHost: " HOST "\r\nUser-Agent: wget\r\n\r\n";
        static uint8_t net[1800];
        size_t n = 0, sent = 0, k, text = 0, most, stack;
        uint32_t now = NOW, idle = 0, number = 0, sum = 0;
        int state = 0, open = 0, r, asked = 0, at = 0, closed = 0, line = 1;
        const uint8_t *root;

        tls_init(&io);
        memcpy(q, "test", 4);
        memcpy(q + 4, &now, 4);
        q[8] = FLAGS;
        memcpy(q + 9, HOST, sizeof HOST - 1);
        if (tls_request(CARDMCU_TLBEGIN, q, 9 + sizeof HOST - 1, a, sizeof a, &l) || a[0] != TLS_WORKING)
                say("BAD: no session\n");
        for (;;) {
                while (n < sizeof net && (UART[5] & 1)) {
                        net[n++] = UART[0];
                        idle = 0;
                }
                if (work())
                        continue;
                if (n > 0 && n < sizeof net && idle < 20000) {
                        idle++;
                        continue;
                }
                q[4] = ++number;
                q[5] = closed;
                q[6] = n, q[7] = n >> 8;
                memcpy(q + 8, net, n);
                k = open && sent < sizeof get - 1 ? sizeof get - 1 - sent : 0;
                memcpy(q + 8 + n, get + sent, k);
                r = tls_request(CARDMCU_TLTURN, q, 8 + n + k, a, sizeof a, &l);
                if (r != CARDMCU_OK || a[1] == TLS_GONE) {
                        say("BAD: a turn\n");
                        break;
                }
                state = a[1];
                k = a[6] | a[7] << 8;
                memmove(net, net + k, n -= k);
                sent += a[8] | a[9] << 8;
                k = a[10] | a[11] << 8;
                for (size_t i = 0; i < k; i++) {
                        while (!(UART[5] & 0x20))
                                ;
                        UART[0] = a[12 + i];
                }
                if (state == TLS_WANTROOT) {
                        size_t len = 0;

                        asked++;
                        at = 0;
                        root = root_named(a + 12 + k, l - 12 - k, &len, &at);
                        q[4] = ++number;
                        q[5] = 1;
                        if (root)
                                memcpy(q + 6, root, len);
                        tls_request(CARDMCU_TLROOT, q, 6 + (root ? len : 0), a, sizeof a, &l);
                        continue;
                }
                if (state == TLS_OPEN && !open) {
                        open = 1;
                        tell("handshake");
                }
                for (size_t i = 12 + k; i < l; i++) {
                        char c[2] = { a[i], 0 };

                        if (line && c[0] == '\r')
                                line = 0, say("\n");
                        if (line)
                                say(c);
                        sum = sum * 31 + a[i];
                }
                text += l - 12 - k;
                if (l > 12 || (open && sent < sizeof get - 1)) {
                        idle = 0;
                        continue;
                }
                if (state >= TLS_ENDED)
                        break;
                /* QEMU's clock is no measure of the network's: a few real seconds. */
                for (idle = 0; n == 0 && state != TLS_WORKING && !(UART[5] & 1); )
                        if (++idle > 60000000) {
                                closed = 1;
                                break;
                        }
                idle = 0;
        }
        num("state ", state);
        num("reason ", a[2] | a[3] << 8);
        num("verify ", a[4] | a[5] << 8);
        num("roots asked for ", asked);
        num("bytes ", text);
        num("sum ", sum);
        tell("after");
        most = tls_used(&stack);
        num("heap ", most);
        num("stack ", stack);
        q[0] = 't';
        tls_request(CARDMCU_TLEND, q, 4, a, sizeof a, &l);
        for (k = 0; k < sizeof memory && memory[k] == 0; k++)
                ;
        say(k == sizeof memory ? "memory cleared\n" : "BAD: memory not cleared\n");
        bye();
}

void trap(void) { uint32_t c, e; __asm__ volatile("csrr %0,mcause\ncsrr %1,mepc" : "=r"(c), "=r"(e)); num("trap ", c); num("at ", e); bye(); }
