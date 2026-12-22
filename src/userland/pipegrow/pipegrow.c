/* pipegrow - fork train Stage P probe: on-demand pipe ring growth.
 *
 * Part 1 (pure growth): with NO reader at all, a single 3072-byte write
 * must complete without blocking (ring doubles 512 -> 1024 -> 2048 ->
 * 4096) and read back byte-exact across the two unwrap copies.
 *
 * Part 2 (the shape growth exists for): fork; the child writes 2048
 * bytes into the pipe and dies WITHOUT ever exec'ing, while the pipe's
 * only reader -- the snapshot-frozen parent -- is suspended.  On a
 * fixed 512-byte ring this deadlocks; with growth the child completes,
 * the restored parent reaps it and reads all 2048 bytes intact (the
 * ring is KERNEL memory, so pipe data survives the parent's snapshot
 * restore -- exactly what backquote command substitution needs).
 *
 * Part 3 (select): a pipe is ready by its ring, as a BSD socket pair is
 * (a pipe is one there).  Empty: not readable, and a
 * timed select answers 0.  The write end: writable.  A byte resident:
 * readable.  Every writer gone: readable, and the read answers EOF.
 *
 * Part 4 (non-blocking): after fcntl(F_SETFL, O_NONBLOCK) an empty read is
 * EWOULDBLOCK, a write to a full ring stops, the other end still
 * blocks or not by its own flag, and ioctl(FIONBIO) clears it.
 *
 * Part 5 (whose write): a child waits in read(2) while its parent lists the
 * processes and writes to another pipe.  The kernel must describe that write in
 * the parent's u-area: in the child's, it would be the child's read that moved.
 */
#include <stdio.h>
#include <sys/types.h>
#include <sys/time.h>
#include <sys/ioctl.h>
#include <fcntl.h>
#include <errno.h>
#include <fgx.h>

int pipe(int *fd);
int read(int fd, char *buf, int n);
int write(int fd, char *buf, int n);
int close(int fd);
int fork();
int waitpid(int pid, int *status, int options);
void _exit(int code);

int sel_part();
int nb_part();
int whose_part();
int g_fds[2];
int g_st;
char g_buf[3072];

int main(int argc, char **argv)
{
    int i, r, got, pid;

    /* part 1: no-reader growth round trip */
    if (pipe(g_fds) != 0) { printf("FAIL pipe1\n"); return 1; }
    for (i = 0; i < 3072; i++) g_buf[i] = (char)(i * 7 + 3);
    r = write(g_fds[1], g_buf, 3072);
    if (r != 3072) { printf("FAIL wr r=%d\n", r); return 1; }
    for (i = 0; i < 3072; i++) g_buf[i] = 0;
    got = 0;
    while (got < 3072) {
        r = read(g_fds[0], g_buf + got, 3072 - got);
        if (r <= 0) { printf("FAIL rd r=%d\n", r); return 1; }
        got += r;
    }
    for (i = 0; i < 3072; i++)
        if (g_buf[i] != (char)(i * 7 + 3)) { printf("FAIL cmp@%d\n", i); return 1; }
    close(g_fds[0]);
    close(g_fds[1]);

    /* part 2: frozen-reader backquote shape */
    if (pipe(g_fds) != 0) { printf("FAIL pipe2\n"); return 1; }
    pid = fork();
    if (pid < 0) { printf("FAIL fork\n"); return 1; }
    if (pid == 0) {
        for (i = 0; i < 2048; i++) g_buf[i] = (char)(i ^ 0x55);
        r = write(g_fds[1], g_buf, 2048);
        if (r != 2048) _exit(2);     /* would deadlock on a fixed ring */
        _exit(9);
    }
    r = waitpid(pid, &g_st, 0);
    if (r != pid) { printf("FAIL wait\n"); return 1; }
    if (((unsigned)g_st >> 8) != 9) { printf("FAIL st=%d\n", g_st); return 1; }
    got = 0;
    while (got < 2048) {
        r = read(g_fds[0], g_buf + got, 2048 - got);
        if (r <= 0) { printf("FAIL rd2 r=%d\n", r); return 1; }
        got += r;
    }
    for (i = 0; i < 2048; i++)
        if (g_buf[i] != (char)(i ^ 0x55)) { printf("FAIL cmp2@%d\n", i); return 1; }
    if (sel_part())
        return 1;
    if (nb_part())
        return 1;
    if (whose_part())
        return 1;
    printf("PIPEGROW OK\n");
    return 0;
}

static int
sel1(fd, wr, sec)
int fd, wr, sec;
{
    fd_set m;
    struct timeval tv;

    FD_ZERO(&m);
    FD_SET(fd, &m);
    tv.tv_sec = sec;
    tv.tv_usec = 0;
    return (select(fd + 1, wr ? (fd_set *)0 : &m, wr ? &m : (fd_set *)0,
        (fd_set *)0, &tv));
}

int
sel_part()
{
    int p[2], r;
    char c;

    if (pipe(p) != 0) { printf("FAIL pipe3\n"); return 1; }
    if ((r = sel1(p[0], 0, 1)) != 0) { printf("FAIL sel-empty r=%d\n", r); return 1; }
    if ((r = sel1(p[1], 1, 1)) != 1) { printf("FAIL sel-writable r=%d\n", r); return 1; }
    write(p[1], "x", 1);
    if ((r = sel1(p[0], 0, 1)) != 1) { printf("FAIL sel-data r=%d\n", r); return 1; }
    read(p[0], &c, 1);
    close(p[1]);
    if ((r = sel1(p[0], 0, 1)) != 1) { printf("FAIL sel-eof r=%d\n", r); return 1; }
    if ((r = read(p[0], &c, 1)) != 0) { printf("FAIL eof r=%d\n", r); return 1; }
    close(p[0]);
    return 0;
}

int
nb_part()
{
    int i, r, zero;

    if (pipe(g_fds) != 0) { printf("FAIL pipe4\n"); return 1; }
    for (i = 0; i < 2; i++)
        if (fcntl(g_fds[i], F_SETFL, fcntl(g_fds[i], F_GETFL, 0) | O_NONBLOCK) != 0) {
            printf("FAIL setfl %d errno=%d\n", i, errno);
            return 1;
        }
    errno = 0;
    r = read(g_fds[0], g_buf, 1);
    if (r != -1 || errno != EWOULDBLOCK) {
        printf("FAIL nbrd r=%d errno=%d\n", r, errno);
        return 1;
    }
    for (i = 0; i < 10; i++)
        if ((r = write(g_fds[1], g_buf, 1024)) != 1024)
            break;
    if (i == 10 || (r == -1 && errno != EWOULDBLOCK)) {
        printf("FAIL nbwr i=%d r=%d errno=%d\n", i, r, errno);
        return 1;
    }
    /* a file takes the flag and ignores it */
    if ((i = open("/etc/passwd", 0)) < 0 ||
        fcntl(i, F_SETFL, O_NONBLOCK) != 0 || read(i, g_buf, 1) != 1) {
        printf("FAIL nbfile errno=%d\n", errno);
        return 1;
    }
    close(i);
    zero = 0;
    if (ioctl(g_fds[0], FIONBIO, &zero) != 0 ||
        (fcntl(g_fds[0], F_GETFL, 0) & O_NONBLOCK) ||
        !(fcntl(g_fds[1], F_GETFL, 0) & O_NONBLOCK)) {
        printf("FAIL fionbio\n");
        return 1;
    }
    close(g_fds[0]);
    close(g_fds[1]);
    return 0;
}

struct procinfo g_list[24];
char g_in[8], g_out[8];
int g_other[2];

int
whose_part()
{
    int pid, r;

    if (pipe(g_fds) != 0 || pipe(g_other) != 0) { printf("FAIL pipe5\n"); return 1; }
    if ((pid = fork()) == 0) {
        r = read(g_fds[0], g_in, 8);
        _exit(r == 8 && g_in[0] == 'p' && g_in[6] == 'd' ? 7 : 3);
    }
    sleep(2);                           /* it is in its read */
    procs((char *)g_list, 24);          /* the child is the last listed */
    write(g_other[1], g_out, 1);
    write(g_fds[1], "payload", 8);
    r = waitpid(pid, &g_st, 0);
    if (r != pid || ((unsigned)g_st >> 8) != 7) {
        printf("FAIL whose st=%x\n", g_st);
        return 1;
    }
    /* and after a child is reaped, the write is still this process's */
    write(g_other[1], g_out, 2);
    if (read(g_other[0], g_buf, 8) != 3) { printf("FAIL reaped\n"); return 1; }
    return 0;
}
