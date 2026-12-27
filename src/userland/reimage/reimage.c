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
 *     reimage -u host port    put in place the files that changed
 *     reimage -d disk host port   write the image on a disk that is not in use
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
 *
 * -d has none of that either: the disk must not be mounted.
 *
 * -u has none of that: it is an ordinary program on an ordinary file system.
 * It sends /etc/manifest and does what comes back, a line at a time; the lines
 * are described in tools/reimage.py.  Each file is written beside the one it
 * replaces, and the renames start when the last of them is there.
 */
#include <sys/types.h>
#include <sys/socket.h>
#include <sys/time.h>
#include <sys/mount.h>
#include <sys/reboot.h>
#include <sys/stat.h>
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
#define MANIFEST "/etc/manifest"
#define DISK    "/dev/rsd0"
#define ROOT    "/dev/sd0"      /* DISK, as the mount table names it */
#define BLK     1024            /* the image is counted in these */
#define RUN     16              /* most blocks in a run */
#define MAGIC   "FGXIMG1\n"
#define STALL   60              /* seconds of silence before a new connection */

int mkdir(), utimes();
static void fail();

static char *buf, *chk;
static char req[512];
static char host[128], port[8];
static struct sockaddr_in sa;
static int disk, sock, mani = -1;
static char *target = DISK;
static char in[2048];           /* read from sock and not used yet */
static int inpos, inlen;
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
        if (inpos < inlen) {
            k = inlen - inpos < n ? inlen - inpos : n;
            memcpy(p, &in[inpos], k);
            inpos += k;
            p += k;
            n -= k;
            continue;
        }
        FD_ZERO(&r);
        FD_SET(s, &r);
        tv.tv_sec = STALL;
        tv.tv_usec = 0;
        k = select(s + 1, &r, (fd_set *)0, (fd_set *)0, &tv);
        if (k < 0 && errno == EINTR)
            continue;
        if (k <= 0)
            return (-1);
        if (n >= sizeof in) {
            k = read(s, p, n);
            if (k > 0) {
                p += k;
                n -= k;
            }
        } else {
            k = read(s, in, sizeof in);
            inpos = 0;
            inlen = k > 0 ? k : 0;
        }
        if (k < 0 && errno == EINTR)
            continue;
        if (k <= 0)
            return (-1);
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

    inpos = inlen = 0;
    sock = socket(AF_INET, SOCK_STREAM, 0);
    if (sock < 0 || connect(sock, (struct sockaddr *)&sa, sizeof sa) < 0) {
        fprintf(stderr, "reimage: cannot connect to %s port %s (error %d)\n",
            host, port, errno);
        goto bad;
    }
    n = strlen(req);
    if (write(sock, req, n) != n)
        goto lost;
    if (mani >= 0) {
        lseek(mani, 0L, 0);
        while ((n = read(mani, chk, RUN * BLK)) > 0)
            if (write(sock, chk, n) != n)
                goto lost;
    }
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
        fprintf(stderr, "reimage: %ld KB will not fit on %s\n", h->size, target);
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
        h.send, target);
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
    if (target != DISK) {
        if (close(disk) < 0)
            fail(target);
        printf("\nreimage: done\n");
        exit(0);
    }
    printf("\nreimage: done, starting the new system\n");
    fflush(stdout);
    sleep(2);
    reboot(RB_NOSYNC);
stop:
    if (target != DISK)
        exit(1);
    for (;;)
        sleep(60);
}

/* CRC-32, zlib's, four bits at a time.  -1 when there is no such file. */
static int
crcfile(path, crc)
    char *path;
    unsigned long *crc;
{
    static unsigned long tab[16];
    unsigned long c;
    int i, j, f, n;

    for (i = 0; i < 16; i++) {
        c = i;
        for (j = 0; j < 4; j++)
            c = c & 1 ? (c >> 1) ^ 0xEDB88320L : c >> 1;
        tab[i] = c;
    }
    if ((f = open(path, O_RDONLY)) < 0)
        return (-1);
    c = 0xFFFFFFFFL;
    while ((n = read(f, chk, RUN * BLK)) > 0)
        for (i = 0; i < n; i++) {
            c ^= (unsigned char)chk[i];
            c = (c >> 4) ^ tab[(int)c & 15];
            c = (c >> 4) ^ tab[(int)c & 15];
        }
    close(f);
    *crc = ~c;
    return (0);
}

/* Is path a file somebody has changed since the system put it there? */
static int
edited(path, was)
    char *path, *was;
{
    unsigned long now;

    if (*was == '-' || crcfile(path, &now) < 0)
        return (0);
    return (now != strtoul(was, (char **)0, 16));
}

static void
fail(what)
    char *what;
{
    fprintf(stderr, "\nreimage: %s: %s\n", what, strerror(errno));
    exit(1);
}

static void
room(where, need)
char *where;
long need;
{
    struct statfs fs;

    if (statfs(where, &fs) == 0 && fs.f_bavail < need) {
        fprintf(stderr, "reimage: %ld KB are needed on %s and %ld are free\n",
            need, fs.f_mntonname, fs.f_bavail);
        exit(1);
    }
}

#define NARG 7

static void
update()
{
    static char line[400], tmp[300];
    char *w[NARG], *p;
    struct statfs fs;
    struct timeval tv[2];
    long left, got, said;
    int n, f, k, restart, placing;

    if ((mani = open(MANIFEST, O_RDONLY)) < 0)
        fail(MANIFEST);
    left = lseek(mani, 0L, 2);
    /* This system can make a device: the server sends them only then. */
    sprintf(req, "POST / HTTP/1.0\r\nHost: %s:%s\r\nContent-Length: %ld\r\n%s\r\n",
        host, port, left, mknod(MANIFEST, S_IFCHR, 0) < 0 && errno == ENOSYS ?
        "" : "Devices: yes\r\n");
    signal(SIGPIPE, SIG_IGN);
    if (fetch() < 0)
        exit(1);
    got = said = 0;
    restart = placing = 0;
    for (;;) {
        for (n = 0;; n++) {
            if (n >= sizeof line - 1) {
                fprintf(stderr, "reimage: the server sent nonsense\n");
                exit(1);
            }
            get(&line[n], 1);
            if (line[n] == '\n')
                break;
        }
        line[n] = '\0';
        if (line[0] == '#') {
            printf("%s\n", line + 2);
            continue;
        }
        if (line[0] == '!') {
            fprintf(stderr, "reimage: %s\n", line + 2);
            exit(1);
        }
        for (n = 0, p = line; n < NARG && p != NULL; n++) {
            w[n] = p;
            if ((p = strchr(p, ' ')) != NULL)
                *p++ = '\0';
        }
        p = w[n - 1];                   /* the path is always last */
        if (strlen(p) > sizeof tmp - 5)
            continue;
        sprintf(tmp, "%s.upd", p);
        if (strchr("mhlcbx", line[0]) != NULL && !placing) {
            /* everything is here: from now on it is finished, not left */
            placing = 1;
            signal(SIGINT, SIG_IGN);
            signal(SIGQUIT, SIG_IGN);
            signal(SIGTSTP, SIG_IGN);
            signal(SIGHUP, SIG_IGN);
            signal(SIGTERM, SIG_IGN);
            printf("\r%ld KB, putting them in place\n", got / 1024);
            fflush(stdout);
        }
        switch (line[0]) {
        case 's':
            left = atol(w[1]);
            if (n == 4) {               /* the second place may be the first */
                static char root[MNAMELEN];

                if (statfs("/", &fs) == 0)
                    strcpy(root, fs.f_mntonname);
                if (statfs(w[2], &fs) == 0 && strcmp(root, fs.f_mntonname) != 0)
                    room(w[2], atol(w[3]));
                else
                    left += atol(w[3]);
            }
            room("/", left);
            break;
        case 'd':
            if (mkdir(p, 0755) < 0 && errno != EEXIST)
                fail(p);
            chown(p, atoi(w[2]), atoi(w[3]));
            chmod(p, (int)strtol(w[1], (char **)0, 8));
            break;
        case 'f':
            unlink(tmp);
            if ((f = open(tmp, O_WRONLY | O_CREAT | O_TRUNC, 0600)) < 0)
                fail(tmp);
            for (left = atol(w[5]); left > 0; left -= k) {
                k = left > RUN * BLK ? RUN * BLK : (int)left;
                get(buf, k);
                if (write(f, buf, k) != k)
                    fail(tmp);
                got += k;
                if (got - said >= 65536L) {
                    printf("\r%ld KB", got / 1024);
                    fflush(stdout);
                    said = got;
                }
            }
            if (close(f) < 0)
                fail(tmp);
            chown(tmp, atoi(w[2]), atoi(w[3]));
            chmod(tmp, (int)strtol(w[1], (char **)0, 8));
            tv[0].tv_sec = tv[1].tv_sec = atol(w[4]);
            tv[0].tv_usec = tv[1].tv_usec = 0;
            utimes(tmp, tv);
            break;
        case 'm':
            if (edited(p, w[1])) {
                sprintf(buf, "%s.new", p);
                printf("kept your %s; the new one is %s\n", p, buf);
                p = buf;
            }
            if (rename(tmp, p) < 0)
                perror(p);
            break;
        case 'h':
        case 'l':
            unlink(tmp);
            if ((line[0] == 'h' ? link(w[1], tmp) : symlink(w[1], tmp)) < 0 ||
                rename(tmp, p) < 0)
                perror(p);
            break;
        case 'c':
        case 'b':
            unlink(tmp);
            if (mknod(tmp, line[0] == 'c' ? S_IFCHR : S_IFBLK, atoi(w[4])) < 0)
                perror(p);
            else {
                chown(tmp, atoi(w[2]), atoi(w[3]));
                chmod(tmp, (int)strtol(w[1], (char **)0, 8));
                if (rename(tmp, p) < 0)
                    perror(p);
            }
            break;
        case 'x':
            if (edited(p, w[1]))
                printf("kept your %s, which the system no longer has\n", p);
            else if (unlink(p) < 0)
                rmdir(p);
            break;
        case 'r':
            restart = 1;
            break;
        case '.':
            close(sock);
            close(mani);        /* renamed over: open at a restart, it is lost */
            sync();
            if (!restart) {
                printf("done\n");
                exit(0);
            }
            /* Not /sbin/reboot: it may be new, and the libc in memory old. */
            printf("done, and the system restarts to use them\n");
            fflush(stdout);
            sleep(2);
            kill(1, SIGTSTP);
            kill(-1, SIGTERM);
            sleep(3);
            sync();
            reboot(RB_AUTOBOOT);
            fail("reboot");
        default:
            fprintf(stderr, "reimage: the server sent nonsense\n");
            exit(1);
        }
    }
}

main(argc, argv)
    int argc;
    char **argv;
{
    FILE *f;
    struct head h;
    struct statfs fs;
    int ok, writing, some;

    if (argc == 5 && strcmp(argv[1], "-d") == 0) {
        target = argv[2];
        argc -= 2;
        argv += 2;
    }
    if ((some = argc == 4 && strcmp(argv[1], "-u") == 0) != 0) {
        argc--;
        argv++;
    }
    writing = argc == 2 && strcmp(argv[1], "-r") == 0;
    if (!writing && (argc != 3 || atol(argv[2]) <= 0 ||
        atol(argv[2]) > 65535L || strlen(argv[1]) >= sizeof host ||
        strlen(argv[2]) >= sizeof port)) {
        fprintf(stderr, "usage: reimage [-u | -d disk] host port\n");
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
    if (some)
        update();
    if (target != DISK)
        writing = 1;
    else if (!writing && statfs("/", &fs) == 0 &&
        strcmp(fs.f_mntfromname, ROOT) != 0) {
        fprintf(stderr, "reimage: the system runs from %s, not %s: use -u, "
            "or -d %s\n", fs.f_mntfromname, ROOT, DISK);
        exit(1);
    }
    if ((disk = open(target, writing ? O_RDWR : O_RDONLY)) < 0) {
        perror(target);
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
