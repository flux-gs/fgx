/*
 * cardmcud.c -- serve the A2FPGA card's crypto link from a Mac or a Linux PC.
 *
 *      cardmcud [-v] [-l n] [-w ms] /dev/cu.usbserial-XXXX
 *      cardmcud [-v] -u socket
 *
 * Opens the port raw at 2,000,000 baud, says "I am here" twice a second, and
 * answers requests until Ctrl-C.  A pty will do for a port.
 *
 * -l and -w are for testing whoever asks.  With -l one answer in n, the same ones
 * every run, is spoiled, and in turn it is left out, cut short, or has a byte
 * changed in a frame that is otherwise good; with -w every fourth comes ms late
 * instead, and what is asked meanwhile waits.
 *
 * With -u it is for MAME's model of the card, which has all but TLS itself and is told of
 * the socket by A2FPGA_TLS: a request there is its length (2, low byte first) and the
 * payload, and so is an answer.  It ends when MAME does.
 *
 * Written for FGX's A2FPGA card.
 * SPDX-License-Identifier: MIT
 */
#if defined(__APPLE__)
#define _DARWIN_C_SOURCE
#else
#define _DEFAULT_SOURCE
#define _XOPEN_SOURCE 700
#endif

#include <sys/ioctl.h>
#include <sys/random.h>
#include <sys/select.h>
#include <sys/socket.h>
#include <sys/un.h>
#include <errno.h>
#include <fcntl.h>
#include <pthread.h>
#include <signal.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <termios.h>
#include <time.h>
#include <unistd.h>
#if defined(__APPLE__)
#include <IOKit/serial/ioss.h>
#endif

#include "cardlink.h"
#include "cardmcu.h"
#include "tls.h"

/*
 * Longer than any gap inside a frame, however the USB driver hands it over;
 * much shorter than the card's patience, which is 10 s.
 */
#define QUIET_MS        200

/*
 * PBKDF2 past what a computer does in the card's 10 s would answer nobody and
 * keep the next request waiting.
 */
#define MAX_ROUNDS      20000000

static volatile sig_atomic_t stop;
static pthread_mutex_t wire = PTHREAD_MUTEX_INITIALIZER;
static int fd;
static int verbose;
static int spoil, late;                 /* -l, -w */
static unsigned long spoiled;

static void
on_signal(int sig)
{
        (void)sig;
        stop = 1;
}

static int
os_random(void *ctx, uint8_t *buf, size_t n)
{
        size_t k;

        (void)ctx;
        for (; n > 0; buf += k, n -= k) {
                k = n < 256 ? n : 256;          /* getentropy's limit */
                if (getentropy(buf, k) != 0)
                        return -1;
        }
        return 0;
}

/* ---- TLS ---- */

static uint32_t
micros(void)
{
        struct timespec t;

        clock_gettime(CLOCK_MONOTONIC, &t);
        return (uint32_t)((uint64_t)t.tv_sec * 1000000u + (uint64_t)t.tv_nsec / 1000u);
}

static uint32_t
millis(void)
{
        struct timespec t;

        clock_gettime(CLOCK_MONOTONIC, &t);
        return (uint32_t)((uint64_t)t.tv_sec * 1000u + (uint64_t)t.tv_nsec / 1000000u);
}

static int
tls_random(uint8_t *p, size_t n)
{
        return os_random(NULL, p, n);
}

/* The card lends what its world of things has, and there is none here.  Pointers are
 * twice as long, so there is more of it. */
static uint8_t *
lend(size_t *n, int anyway)
{
        static uint64_t memory[16384];

        (void)anyway;
        *n = sizeof memory;
        return (uint8_t *)memory;
}

static unsigned uses(void) { return 0; }
static void back(void) { }

static const struct tls_io tls_io = {
        millis, micros, 1000, tls_random, lend, uses, back
};

static void
die(const char *what)
{
        fprintf(stderr, "cardmcud: %s: %s\n", what, strerror(errno));
        exit(1);
}

static void
open_port(const char *path)
{
        struct termios t;

        /* Not blocking, or the open may wait for a carrier. */
        fd = open(path, O_RDWR | O_NOCTTY | O_NONBLOCK);
        if (fd < 0)
                die(path);
        if (fd >= FD_SETSIZE) {
                errno = EMFILE;
                die(path);
        }
        if (tcgetattr(fd, &t) != 0)
                die(path);
        ioctl(fd, TIOCEXCL);            /* a second cardmcud would steal bytes */
        cfmakeraw(&t);
        t.c_cflag |= CLOCAL | CREAD;
        t.c_cflag &= ~(tcflag_t)(CRTSCTS | CSTOPB | PARENB | HUPCL);
        t.c_cc[VMIN] = 1;
        t.c_cc[VTIME] = 0;
#if defined(__APPLE__)
        {
                speed_t baud = CARDLINK_BAUD;

                /* termios has no 2 Mbaud here; the ioctl must come last. */
                cfsetspeed(&t, B115200);
                if (tcsetattr(fd, TCSANOW, &t) != 0)
                        die(path);
                if (ioctl(fd, IOSSIOSPEED, &baud) != 0) {
                        if (errno != ENOTTY)
                                die("cannot set 2000000 baud");
                        fprintf(stderr, "cardmcud: %s has no speed to set; "
                            "taking it for a pty\n", path);
                }
        }
#else
        cfsetispeed(&t, B2000000);
        cfsetospeed(&t, B2000000);
        if (tcsetattr(fd, TCSANOW, &t) != 0)
                die(path);
#endif
        tcflush(fd, TCIOFLUSH);
}

/*
 * Write all of it, as one piece: the answer comes from main() and the event
 * from its own thread.  If the port takes nothing for a second, give up on it;
 * the other end's CRC or sum catches what was cut short.
 */
static int
send_all(const uint8_t *p, size_t n)
{
        struct timeval tv;
        fd_set set;
        ssize_t k;
        int good = 1;

        pthread_mutex_lock(&wire);
        while (n > 0) {
                k = write(fd, p, n);
                if (k > 0) {
                        p += k;
                        n -= (size_t)k;
                        continue;
                }
                if (k < 0 && errno == EINTR)
                        continue;
                FD_ZERO(&set);
                FD_SET(fd, &set);
                tv.tv_sec = 1;
                tv.tv_usec = 0;
                if ((k < 0 && errno != EAGAIN) ||
                    select(fd + 1, NULL, &set, NULL, &tv) == 0) {
                        good = 0;
                        break;
                }
        }
        pthread_mutex_unlock(&wire);
        return good;
}

/* Its own thread, so that the card sees us through a long PBKDF2. */
static void *
say_here(void *arg)
{
        static const uint8_t none[7];
        struct timespec half = { 0, CARDLINK_EVENT_MS * 1000000L };
        uint8_t ev[CARDLINK_EVENT];

        (void)arg;
        cardlink_event(ev, CARDLINK_EV_HERE, none);
        for (;;) {
                send_all(ev, sizeof ev);
                nanosleep(&half, NULL);
        }
        return NULL;
}

static double
now(void)
{
        struct timespec t;

        clock_gettime(CLOCK_MONOTONIC, &t);
        return (double)t.tv_sec + (double)t.tv_nsec / 1e9;
}

static void
serve(struct cardmcu *mcu, const uint8_t *req, size_t len)
{
        static uint8_t resp[CARDMCU_MAXPAYLOAD], out[CARDLINK_MAXFRAME];
        static const char *ways[] = { "", ", LEFT OUT", ", CUT SHORT",
            ", CHANGED", ", LATE" };
        double t = now();
        size_t n = cardmcu_request(mcu, req, len, resp, sizeof resp), k;
        struct timespec wait;
        int sent = 1, way = 0;

        if (n == 0)
                return;
        t = now() - t;
        if (spoil > 0 && random() % spoil == 0)
                way = 1 + (int)(spoiled++ % (late > 0 ? 4 : 3));
        if (way == 3)
                resp[(size_t)random() % n] ^= (uint8_t)(1 + random() % 255);
        if (way == 4) {
                wait.tv_sec = late / 1000;
                wait.tv_nsec = late % 1000 * 1000000L;
                nanosleep(&wait, NULL);
        }
        k = cardlink_frame(out, sizeof out, resp, n);
        if (way == 2)
                k = 1 + (size_t)random() % (k - 1);
        if (way != 1)
                sent = send_all(out, k);
        if (verbose)
                printf("seq %3d op $%02x  %4zu in, status %d, %4zu out, "
                    "%.3f ms%s%s\n", req[0], len > 1 ? req[1] : 0, len, resp[1],
                    n, t * 1e3, ways[way], sent ? "" : "  NOT SENT");
}

/* n bytes, with the session's work done while there are none: 0 at the end. */
static int
take(int from, uint8_t *p, size_t n)
{
        struct timeval tv = { 0, 0 };
        fd_set set;
        ssize_t k;

        while (n > 0 && !stop) {
                FD_ZERO(&set);
                FD_SET(from, &set);
                tv.tv_usec = tls_work() ? 0 : 50000;
                if (select(from + 1, &set, NULL, NULL, &tv) <= 0)
                        continue;
                k = read(from, p, n);
                if (k <= 0)
                        return 0;
                p += k;
                n -= (size_t)k;
        }
        return n == 0;
}

static int
serve_mame(struct cardmcu *mcu, const char *path)
{
        static uint8_t req[2 + CARDMCU_MAXPAYLOAD], resp[2 + CARDMCU_MAXPAYLOAD];
        struct sockaddr_un a;
        unsigned long served = 0;
        size_t n;
        int s;

        memset(&a, 0, sizeof a);
        a.sun_family = AF_UNIX;
        if (strlen(path) >= sizeof a.sun_path) {
                errno = ENAMETOOLONG;
                die(path);
        }
        strcpy(a.sun_path, path);
        unlink(path);
        if ((s = socket(AF_UNIX, SOCK_STREAM, 0)) < 0 ||
            bind(s, (struct sockaddr *)&a, sizeof a) != 0 || listen(s, 1) != 0)
                die(path);
        printf("cardmcud: waiting for MAME at %s\n", path);
        fd = accept(s, NULL, NULL);
        unlink(path);
        if (fd < 0)
                die(path);
        while (take(fd, req, 2) && (n = req[0] | (size_t)req[1] << 8) <= CARDMCU_MAXPAYLOAD &&
            take(fd, req + 2, n)) {
                n = cardmcu_request(mcu, req + 2, n, resp + 2, CARDMCU_MAXPAYLOAD);
                if (verbose)
                        printf("op $%02x  %4d in, status %d, %4zu out\n", req[3],
                            req[0] | req[1] << 8, n > 1 ? resp[3] : -1, n);
                resp[0] = (uint8_t)n;
                resp[1] = (uint8_t)(n >> 8);
                if (!send_all(resp, n + 2))
                        break;
                served++;
        }
        printf("cardmcud: %lu requests served\n", served);
        return 0;
}

int
main(int argc, char **argv)
{
        static struct cardmcu mcu;
        static struct cardlink_rx rx;
        struct sigaction sa;
        struct timeval tv;
        pthread_t thread;
        sigset_t set;
        fd_set in;
        uint8_t buf[4096];
        double last = 0;
        ssize_t n, i;
        int c, got, err;
        unsigned long served = 0;
        const char *mame = NULL;

        while ((c = getopt(argc, argv, "vl:w:u:")) != -1) {
                if (c == 'v')
                        verbose = 1;
                else if (c == 'l' && atoi(optarg) > 0)
                        spoil = atoi(optarg);
                else if (c == 'w' && atoi(optarg) > 0)
                        late = atoi(optarg);
                else if (c == 'u')
                        mame = optarg;
                else
                        goto usage;
        }
        if (optind != argc - (mame == NULL)) {
usage:
                fprintf(stderr, "usage: cardmcud [-v] [-l n] [-w ms] port\n"
                    "       cardmcud [-v] -u socket\n");
                return 2;
        }
        setvbuf(stdout, NULL, _IOLBF, 0);
        if (mame == NULL)
                open_port(argv[optind]);
        cardmcu_init(&mcu,
#if defined(__APPLE__)
            "Mac cardmcud 0.2",
#else
            "Linux cardmcud 0.2",
#endif
            os_random, NULL, MAX_ROUNDS);
        tls_init(&tls_io);
        mcu.tls = tls_request;
        cardlink_rx_init(&rx, 0);

        /* One Ctrl-C is polite; a second ends a PBKDF2 of any length. */
        memset(&sa, 0, sizeof sa);
        sa.sa_handler = on_signal;
        sa.sa_flags = SA_RESETHAND;
        sigaction(SIGINT, &sa, NULL);
        sigaction(SIGTERM, &sa, NULL);
        sigemptyset(&set);
        sigaddset(&set, SIGINT);
        sigaddset(&set, SIGTERM);
        if (mame != NULL)
                return serve_mame(&mcu, mame);
        pthread_sigmask(SIG_BLOCK, &set, NULL);         /* main's, not its */
        if ((errno = pthread_create(&thread, NULL, say_here, NULL)) != 0)
                die("thread");
        pthread_sigmask(SIG_UNBLOCK, &set, NULL);
        printf("cardmcud: serving %s; Ctrl-C to quit\n", argv[optind]);

        err = 0;
        while (!stop) {
                FD_ZERO(&in);
                FD_SET(fd, &in);
                tv.tv_sec = 0;
                tv.tv_usec = tls_work() ? 0 : 50000;
                n = select(fd + 1, &in, NULL, NULL, &tv);
                if (n > 0) {
                        n = read(fd, buf, sizeof buf);
                        if (n == 0) {
                                fprintf(stderr, "cardmcud: the port closed\n");
                                err = 1;
                                break;
                        }
                }
                if (n < 0 && errno != EINTR && errno != EAGAIN) {
                        fprintf(stderr, "cardmcud: the port is gone: %s\n",
                            strerror(errno));
                        err = 1;
                        break;
                }
                for (i = 0; i < n; i++)
                        for (got = cardlink_rx_byte(&rx, buf[i]); got;
                            got = cardlink_rx_next(&rx), served++)
                                serve(&mcu, rx.data, rx.len);
                if (n > 0)
                        last = now();
                else if (rx.n > 0 && now() - last > QUIET_MS / 1e3)
                        for (got = cardlink_rx_idle(&rx); got;
                            got = cardlink_rx_next(&rx), served++)
                                serve(&mcu, rx.data, rx.len);
        }
        tcflush(fd, TCOFLUSH);          /* or a stuck port would hold us in exit */
        printf("cardmcud: %lu requests served", served);
        if (spoil > 0)
                printf(", %lu spoiled", spoiled);
        printf("\n");
        return err;
}
