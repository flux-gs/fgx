
/* isatty -- is the thing behind the descriptor a terminal.  The question is
 * the DEVICE's, and 2.11BSD's implementation is this and nothing else:
 *
 *      isatty(f)
 *      {
 *              struct sgttyb ttyb;
 *
 *              if (ioctl(f, TIOCGETP, &ttyb) < 0)
 *                      return(0);
 *              return(1);
 *      }
 *
 * -- vendor/2.11BSD/usr/lib/libc/gen/isatty.c.  The ioctl reaches the device
 * through `_Io_CdThenTty', which every descriptor road passes, so this answers
 * for a terminal reached any way it can be reached.
 */
int isatty(int fd)
{
    char ttyb[6];               /* struct sgttyb */

    if (gtty(fd, ttyb) < 0)
        return (0);
    return (1);
}

int close(int fd)
{
    int r = (int)__syscall(6, fd, 0, 0);
    if (__syscall_c() == 0) { errno = r; return -1; }
    return 0;
}

/* fsync(2) - force one file's data + metadata to disk NOW (SYS_FSYNC=97,
 * FGX train-3 F4).  Errors: EBADF, EIO (including a deferred write error
 * latched by a failed switch-away flush, reported here once). */
int fsync(int fd)
{
    int r = (int)__syscall(97, fd, 0, 0);
    if (__syscall_c() == 0) { errno = r; return -1; }
    return 0;
}

/* sync(2) - commit every open file's dirty state + the block bitmap
 * (SYS_SYNC=98).  BSD shape: cannot fail; per-file errors stay latched on
 * their FCBs for the owner's next write/fsync/close. */
void sync()
{
    __syscall(98, 0, 0, 0);
}

int dup(int fd)
{
    /* SYS_DUP: lowest free fd sharing fd's FCB. */
    int r = (int)__syscall(41, fd, 0, 0);
    if (__syscall_c() == 0) { errno = r; return -1; }
    return r;
}

int dup2(int oldfd, int newfd)
{
    /* SYS_DUP2: A=oldfd, X=newfd. */
    int r = (int)__syscall(89, oldfd, newfd, 0);
    if (__syscall_c() == 0) { errno = r; return -1; }
    return r;
}

/* yield/waitkey/pollkey/ticks -> lib/libfgx_c/libfgx.c (BSD-foundations P1). */

int nanosleep(int ticks)                      /* SYS_NANOSLEEP=83: 0 / -1 (EINTR) */
{
    int r = (int)__syscall(83, ticks, 0, 0);
    if (__syscall_c() == 0) { errno = r; return -1; }
    return 0;
}

/* sleep(sec) -- 2.11BSD's sleep(3), vendor/2.11BSD/usr/lib/libc/gen/sleep.c:
 * one blocking call for the whole interval, which "returns the amount of time
 * left unslept if an interrupt occurs", the time taken with gettimeofday on
 * each side of it.  The blocking call is nanosleep(2) where upstream's is a
 * select with no descriptors.  nanosleep takes 16-bit ticks, so an interval
 * over SLEEP_PIECE seconds is slept that many at a time.  A sleeping process
 * is woken once, when its time comes or a signal does. */
#define SLEEP_PIECE 500                 /* 30000 ticks: fits an int */
int sleep(int sec)
{
    struct timeval f, s;
    int left, n;

    if (sec <= 0)
        return 0;
    (void)gettimeofday(&f, (struct timezone *)0);
    for (left = sec; left > 0; left -= n) {
        n = left > SLEEP_PIECE ? SLEEP_PIECE : left;
        if (nanosleep(n * 60) < 0)
            break;                      /* a signal */
    }
    if (left <= 0)
        return 0;
    (void)gettimeofday(&s, (struct timezone *)0);
    sec -= (int)(s.tv_sec - f.tv_sec);
    return sec < 0 ? 0 : sec;
}

/* alarm(sec) — arm a SIGALRM after `sec` seconds (0 cancels).  SYS_ALARM=64,
 * seconds in A.lo (kernel caps at 255).  The kernel returns 0 (no "previous
 * remaining"), the shape BSD's alarm return takes.  2.11BSD sh's fork-retry
 * `sigchk(); alarm(10); pause()` and the shell timeout use it. */
int alarm(int sec)
{
    return (int)__syscall(64, sec, 0, 0);
}

/* getppid() — parent pid.  SYS_GETPPID=39 has been in the kernel all along;
 * only the libc side was missing, so unistd.h listed it among the gaps.  BSD's
 * getppid cannot fail, and neither can this: an orphan's parent is init. */
int getppid(void)
{
    return (int)__syscall(39, 0, 0, 0);
}

/* pause() -- suspend until a signal: 2.11BSD's lib/libc/compat-4.1/pause.c,
 * which is sigsuspend with nothing blocked.  Returns -1 with errno EINTR,
 * and only after a signal has been delivered. */
int pause(void)
{
    sigset_t set;

    set = 0L;                   /* upstream's sigemptyset(&set) */
    (void)sigsuspend(&set);
    return -1;
}

/* umask(mask) - file-creation mask.  Sets the new value, returns the old, which
 * is the shape sh's `umask` builtin needs: it reads the current mask via the
 * set-and-restore idiom `umask(i = umask(0))`.
 *
 * WAS A STATIC IN THIS FILE, and the move to the kernel is the fix rather than
 * a tidy-up.  A libc static is per-IMAGE, so the mask did not survive exec and
 * did not cross fork -- and the kernel could not see it at all, which means
 * nothing could ever apply it.  BSD keeps it in the u-area for exactly those
 * three reasons.  It now lives there (SYS_UMASK), inherits with the rest of the
 * u-area at fork, and survives exec because no exec path touches it.
 *
 * The kernel masks to 07777, not the 0777 this static used: a mask naming the
 * setuid/setgid/sticky bits used to have them silently dropped. */
int umask(int mask)
{
    return (int)__syscall(104, (unsigned)mask, 0, 0);
}

/* __rutime(sel) -- one of the caller's processor times in 60 Hz ticks
 * (SYS_RUTIME, 135; src/kernel/tty/kern_ru.s): 0 user, 1 system for the
 * process itself; 2, 3 for the children it has reaped; 4, 5 for the child
 * it reaped last.  The high word comes back in Y. */
long __rutime(int sel)
{
    unsigned lo = (unsigned)__syscall(135, (unsigned)sel, 0, 0);

    if (__syscall_c() == 0)
        return 0L;
    return ((long)__syscall_y() << 16) | (long)lo;
}

/* execload() -- the caller's next exec loads its image and exits with status
 * 0 where the image would have started (SYS_EXECLOAD, 136; _Sys_ExecLoad in
 * src/kernel/sched.s).  preload(8) calls it in a vfork child. */
int execload(void)
{
    int r = (int)__syscall(136, 0, 0, 0);

    if (__syscall_c() == 0) { errno = r; return -1; }
    return 0;
}

/* __rufill(rup, sel) -- a struct rusage whose two times are counts sel and
 * sel+1; the kernel keeps nothing else of it, so the rest is zero. */
void __rufill(struct rusage *rup, int sel)
{
    char *p = (char *)rup;
    int   n = (int)sizeof(struct rusage);
    long  t;

    while (n-- > 0)
        *p++ = 0;
    t = __rutime(sel);
    rup->ru_utime.tv_sec = t / 60L;
    rup->ru_utime.tv_usec = (t % 60L) * 16667L;
    t = __rutime(sel + 1);
    rup->ru_stime.tv_sec = t / 60L;
    rup->ru_stime.tv_usec = (t % 60L) * 16667L;
}

/* times(buf) -- the process's and its reaped children's CPU times (user,
 * sys, cuser, csys) in 60 Hz ticks.  buf is a long[4] (sh's L_INT t[4]). */
int times(long *buf)
{
    int i;

    for (i = 0; i < 4; i++)
        buf[i] = __rutime(i);
    return 0;
}

/* bcmp(a,b,n) — BSD byte compare: 0 iff the n bytes are equal, else nonzero (no
 * ordering).  memcmp's 0/nonzero result satisfies that exactly. */
int bcmp(void *a, void *b, int n)
{
    return memcmp(a, b, n);
}

int pipe(int *fds)
{
    /* SYS_PIPE: X=&fd[0] offset, DBR=its bank; kernel stores fd[0]
     * (read end) and fd[1] (write end) through DBR. */
    unsigned long lp = (unsigned long)fds;
    int r = (int)__syscall_db(88, (unsigned)(lp >> 16), 0, (unsigned)lp, 0);
    if (__syscall_c() == 0) { errno = r; return -1; }
    return 0;
}
