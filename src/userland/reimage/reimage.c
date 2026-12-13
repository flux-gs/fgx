/* SPDX-License-Identifier: BSD-2-Clause
 * SPDX-FileCopyrightText: Copyright (c) 2026 flux and the FGX contributors
 *
 * FGX-Provenance: none.  Original FGX code.
 *
 * reimage -- replace the disk the system is running from with an image
 * fetched by HTTP.  See reimage(8).
 *
 *     reimage host port       check the image, leave the request, reboot
 *     reimage -r              /etc/rc: carry the request out
 *
 * tools/reimage.py is the server, and describes what it sends: the blocks of
 * the image that hold something, in runs.
 *
 * The writing is done from /etc/rc because that is the one time it can be:
 * the network is up, the security level is still 0 so the mounted root's raw
 * device may be written, and no daemon has started that would write a file
 * to the old file system.
 *
 * FROM THE FIRST WRITE ON, NOTHING MAY BE READ FROM A FILE, and the file
 * system must not be synced: the kernel still believes in the old one.  So
 * every name is resolved and every descriptor opened before that, a failure
 * is retried rather than reported by exiting, and the end is reboot(2) with
 * RB_NOSYNC from this process.
 */
#include <sys/types.h>
#include <sys/socket.h>
#include <sys/time.h>
#include <sys/reboot.h>
#include <netinet/in.h>
#include <arpa/inet.h>
#include <netdb.h>
#include <errno.h>
#include <fcntl.h>
#include <signal.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>

#define REQUEST "/etc/reimage"
#define DISK    "/dev/rsd0"
#define BLK     1024            /* the image is counted in these */
#define RUN     16              /* most blocks in a run */
#define MAGIC   "FGXIMG1\n"
#define STALL   60              /* seconds of silence before a new connection */

static char *buf, *chk;
static char req[512];
static char host[128], port[8];
static struct sockaddr_in sa;
static int disk, sock;
static long pos;                /* bytes of the body used so far */

struct head {
    char magic[8];
    long send;                  /* blocks that follow */
    long size;                  /* blocks in the volume */
};

struct run {
    long first, count;
};

static int
resolve()
{
    struct hostent *he;

    memset((char *)&sa, 0, sizeof sa);
    sa.sin_family = AF_INET;
    sa.sin_port = htons((unsigned short)atol(port));
    sa.sin_addr.s_addr = inet_addr(host);
    if (sa.sin_addr.s_addr != (unsigned long)-1)
        return (0);
    he = gethostbyname(host);
    if (he == NULL || he->h_addrtype != AF_INET) {
        fprintf(stderr, "reimage: unknown host %s\n", host);
        return (-1);
    }
    memcpy((char *)&sa.sin_addr, he->h_addr, sizeof sa.sin_addr);
    return (0);
}

/* Exactly n bytes from the connection into p, or -1. */
static int
fill(s, p, n)
    int s, n;
    char *p;
{
    fd_set r;
    struct timeval tv;
    int k;

    while (n > 0) {
        FD_ZERO(&r);
        FD_SET(s, &r);
        tv.tv_sec = STALL;
        tv.tv_usec = 0;
        k = select(s + 1, &r, (fd_set *)0, (fd_set *)0, &tv);
        if (k < 0 && errno == EINTR)
            continue;
        if (k <= 0)
            return (-1);
        k = read(s, p, n);
        if (k < 0 && errno == EINTR)
            continue;
        if (k <= 0)
            return (-1);
        p += k;
        n -= k;
    }
    return (0);
}

/* Ask for the image.  Returns 0 with sock at the first byte of the body, or -1
 * having said why. */
static int
fetch()
{
    static char line[256];
    int n, first;

    sock = socket(AF_INET, SOCK_STREAM, 0);
    if (sock < 0 || connect(sock, (struct sockaddr *)&sa, sizeof sa) < 0) {
        fprintf(stderr, "reimage: cannot connect to %s port %s (error %d)\n",
            host, port, errno);
        goto bad;
    }
    n = strlen(req);
    if (write(sock, req, n) != n)
        goto lost;
    for (first = 1;; first = 0) {
        for (n = 0;;) {
            if (fill(sock, &line[n], 1) < 0)
                goto lost;
            if (line[n] == '\n')
                break;
            if (n < sizeof line - 2)
                n++;
        }
        if (n > 0 && line[n - 1] == '\r')
            n--;
        line[n] = '\0';
        if (first) {
            if (strncmp(line, "HTTP/1.", 7) != 0 ||
                strncmp(line + 8, " 200", 4) != 0) {
                fprintf(stderr, "reimage: the server says: %s\n", line);
                goto bad;
            }
        } else if (n == 0)
            return (0);
    }
lost:
    fprintf(stderr, "reimage: lost the connection\n");
bad:
    if (sock >= 0)
        close(sock);
    return (-1);
}

/* Is this something to put on the disk?  Its last sector must be there. */
static int
sane(h)
    struct head *h;
{
    memset((char *)h, 0, sizeof *h);
    if (fill(sock, (char *)h, sizeof *h) < 0 ||
        strncmp(h->magic, MAGIC, 8) != 0 || h->size < 1024 ||
        h->send < 1 || h->send > h->size) {
        fprintf(stderr, "reimage: that is not tools/reimage.py's answer\n");
        return (0);
    }
    if (lseek(disk, h->size * BLK - 512, 0) < 0 || read(disk, chk, 512) != 512) {
        fprintf(stderr, "reimage: %ld KB will not fit on %s\n", h->size, DISK);
        return (0);
    }
    return (1);
}

/* The next n bytes of the body, however many connections that takes: a new one
 * starts from the first byte, and what was used already is read past. */
static void
get(p, n)
    char *p;
    int n;
{
    long skip;
    int k;

    while (fill(sock, p, n) < 0) {
        close(sock);
        for (;;) {
            printf("\nreimage: connecting again\n");
            sleep(5);
            if (fetch() < 0)
                continue;
            for (skip = pos; skip > 0; skip -= k) {
                k = skip > BLK ? BLK : (int)skip;
                if (fill(sock, chk, k) < 0)
                    break;
            }
            if (skip == 0)
                break;
            close(sock);
        }
    }
    pos += n;
}

/* n bytes of buf onto the disk.  What is there is read first and left alone
 * when it is the same already; what is written is read back by the next time
 * round. */
static int
put(at, n)
    long at;
    unsigned n;
{
    int try;

    for (try = 0; try < 6; try++) {
        if (lseek(disk, at, 0) == at && read(disk, chk, n) == n &&
            memcmp(buf, chk, n) == 0)
            return (0);
        if (try > 0)
            printf("\nreimage: bad write at %ld (error %d), trying again\n",
                at, errno);
        if (lseek(disk, at, 0) == at)
            write(disk, buf, n);
    }
    return (-1);
}

static void
carryout()
{
    struct head h;
    struct run r;
    long done, said;

    if (fetch() < 0)
        return;
    if (!sane(&h)) {
        close(sock);
        return;
    }
    pos = sizeof h;
    printf("reimage: writing %ld KB to %s; do not turn the power off\n",
        h.send, DISK);
    fflush(stdout);
    signal(SIGINT, SIG_IGN);
    signal(SIGQUIT, SIG_IGN);
    signal(SIGTSTP, SIG_IGN);
    signal(SIGHUP, SIG_IGN);
    signal(SIGTERM, SIG_IGN);
    signal(SIGPIPE, SIG_IGN);
    sync();

    for (done = said = 0;; done += r.count) {
        if (done - said >= 512 || done == h.send) {
            printf("\r%ld of %ld KB", done, h.send);
            fflush(stdout);
            said = done;
        }
        get((char *)&r, sizeof r);
        if (r.count == 0)
            break;
        if (r.count < 0 || r.count > RUN || r.first < 0 ||
            r.first + r.count > h.size) {
            printf("\nreimage: the server sent nonsense; stopped\n");
            goto stop;
        }
        get(buf, (int)r.count * BLK);
        if (put(r.first * BLK, (unsigned)r.count * BLK) < 0) {
            printf("\nreimage: the disk will not take it; stopped\n");
            goto stop;
        }
    }
    printf("\nreimage: done, starting the new system\n");
    fflush(stdout);
    sleep(2);
    reboot(RB_NOSYNC);
stop:
    for (;;)
        sleep(60);
}

main(argc, argv)
    int argc;
    char **argv;
{
    FILE *f;
    struct head h;
    int ok, writing;

    writing = argc == 2 && strcmp(argv[1], "-r") == 0;
    if (!writing && (argc != 3 || atol(argv[2]) <= 0 ||
        atol(argv[2]) > 65535L || strlen(argv[1]) >= sizeof host ||
        strlen(argv[2]) >= sizeof port)) {
        fprintf(stderr, "usage: reimage host port\n");
        exit(1);
    }
    if (geteuid() != 0) {
        fprintf(stderr, "reimage: you must be root\n");
        exit(1);
    }
    if ((buf = malloc(RUN * BLK)) == NULL || (chk = malloc(RUN * BLK)) == NULL) {
        fprintf(stderr, "reimage: no memory\n");
        exit(1);
    }
    if (writing) {
        /* The request goes first: one that fails is not tried at each boot. */
        if ((f = fopen(REQUEST, "r")) == NULL)
            exit(0);
        ok = fscanf(f, "%127s %7s", host, port) == 2;
        fclose(f);
        unlink(REQUEST);
        if (!ok) {
            fprintf(stderr, "reimage: %s makes no sense\n", REQUEST);
            exit(1);
        }
    } else {
        strcpy(host, argv[1]);
        strcpy(port, argv[2]);
    }
    sprintf(req, "GET / HTTP/1.0\r\nHost: %s:%s\r\n\r\n", host, port);
    if (resolve() < 0)
        exit(1);
    if ((disk = open(DISK, writing ? O_RDWR : O_RDONLY)) < 0) {
        perror(DISK);
        exit(1);
    }
    if (writing) {
        carryout();             /* returns only if nothing was written */
        exit(1);
    }

    if (fetch() < 0 || !sane(&h))
        exit(1);
    close(sock);
    if ((f = fopen(REQUEST, "w")) == NULL) {
        perror(REQUEST);
        exit(1);
    }
    fprintf(f, "%s %s\n", host, port);
    if (fclose(f) != 0) {
        perror(REQUEST);
        unlink(REQUEST);
        exit(1);
    }
    printf("The system will restart and replace this disk with the image at\n");
    printf("%s port %s, %ld KB.\n", host, port, h.send);
    fflush(stdout);
    execl("/sbin/reboot", "reboot", (char *)0);
    perror("/sbin/reboot");
    unlink(REQUEST);
    exit(1);
}
