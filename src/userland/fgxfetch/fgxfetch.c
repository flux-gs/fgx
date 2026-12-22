/* SPDX-License-Identifier: BSD-2-Clause
 * SPDX-FileCopyrightText: Copyright (c) Dave Plummer
 * SPDX-FileCopyrightText: Copyright (c) 2026 flux and the FGX contributors
 *
 * FGX-Provenance: davepl/pdpsrc bsd/pdpfetch (commit 7fc5a31), Dave Plummer's
 *   pdpfetch 1.0 for 2.11BSD; vendor/pdpsrc/bsd/pdpfetch/pdpfetch.c.  Its
 *   author states his pdpsrc code is BSD-2-Clause.
 *
 * fgxfetch - a small system summary: a logo beside what the machine is.
 *
 * Upstream's layout, options, color rules and bounded copying are kept as
 * written.  What changes is the machine described:
 *   - the logo is FGX's, each row in its own color, where upstream draws a
 *     PDP-11 front panel in one;
 *   - the host name is gethostname(3)'s and the release and kernel lines are
 *     /etc/version and /etc/build, which uname(1) prints: the kernel serves
 *     no kern.hostname, kern.osrelease or kern.version;
 *   - CPU is the 65C816 at hw.cpuspeed, and the row upstream calls Arch is
 *     Machine, hw.model;
 *   - upstream's second disk row, /usr, is gone: /usr is on the root;
 *   - color is automatic for vt100 and fgxpty as well, the names FGX gives
 *     its console and its ptys, both of which do color.
 * Uptime, memory, load, login shell, terminal, the root disk and the count
 * of mounts are upstream's code over the same sysctl, statfs and getfsstat.
 */
#include <sys/param.h>
#include <sys/sysctl.h>
#include <sys/mount.h>
#include <sys/ioctl.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>
#include <pwd.h>
#include <sys/time.h>
#include <sys/resource.h>
#include <sys/vmparam.h>
#include <time.h>

#define VERSION "1.0"
#define ROWS 13
#define WIDTH 192
static char values[ROWS][WIDTH];
static char *labels[ROWS] = {
    "", "OS", "Kernel", "CPU", "Machine", "Uptime", "Memory",
    "Load", "Login shell", "Terminal", "Disk /",
    "Mounts", ""
};
/* A 29-column bitmap.  Keep the same silhouette on ASCII terminals. */
static char *logo[ROWS] = {
    "",
    "    #######  ######  ###  ###",
    "   ###      ###  ###  ## ###",
    "   ###     ###        #####",
    "  ######   ### ####   ###",
    "  ###     ###   ###  #####",
    " ###      ###  ###  ### ###",
    " ###       ######  ###   ###",
    "",
    "         Apple IIgs",
    "      2.11BSD / 65C816",
    "",
    ""
};
/* Approximate the IIgs rainbow with the console's ANSI palette. */
static char *hue[ROWS] = {
    "", "\033[32m", "\033[1;33m", "\033[33m", "\033[1;31m", "\033[31m",
    "\033[35m", "\033[36m", "", "\033[1m", "\033[36m", "", ""
};

/* Reverse spaces form solid pixels without needing a block glyph: in the row's
 * color, or with solid alone in the terminal's own. */
static void
printlogo(row, color, solid)
int row, color, solid;
{
    char *p;
    int reverse, pixel, width;

    if (!color && !solid) {
        printf("%-29s  ", logo[row]);
        return;
    }
    if (color) fputs(hue[row], stdout);
    reverse = width = 0;
    for (p = logo[row]; *p; p++) {
        pixel = *p == '#';
        if (pixel != reverse) {
            fputs(pixel ? "\033[7m" : "\033[27m", stdout);
            reverse = pixel;
        }
        putchar(pixel ? ' ' : *p);
        width++;
    }
    fputs("\033[0m", stdout);
    while (width++ < 31) putchar(' ');
}

/* Copy bounded, printable ASCII only: environment/host names are data. */
static void
copy(dst, src, len)
char *dst, *src;
int len;
{
    int c;
    if (src == NULL) src = "unknown";
    while (--len > 0 && *src) {
        c = (unsigned char)*src++;
        *dst++ = c >= 32 && c < 127 ? c : '?';
    }
    *dst = 0;
}

static int
query(group, item, ptr, len)
int group, item, len;
char *ptr;
{
    int mib[2];
    size_t size;
    mib[0] = group; mib[1] = item; size = len;
    /* This BSD returns a byte count on success, unlike modern BSDs. */
    return sysctl(mib, 2, ptr, &size, NULL, 0) < 0 ? -1 : 0;
}

static void
textquery(group, item, buf, len)
int group, item, len;
char *buf;
{
    buf[0] = 0;
    if (query(group, item, buf, len) < 0) copy(buf, "unknown", len);
    buf[len - 1] = 0;
}

/* The first line of a file, as copy() cleans it; nothing if it is absent. */
static void
fileline(path, out, len)
char *path, *out;
int len;
{
    char line[128], *p;
    FILE *fp;
    if ((fp = fopen(path, "r")) == NULL) return;
    if (fgets(line, sizeof(line), fp) != NULL) {
        p = strchr(line, '\n');
        if (p) *p = 0;
        copy(out, line, len);
    }
    fclose(fp);
}

static void
diskinfo(path, out)
char *path, *out;
{
    struct statfs fs;
    long total, used;
    if (statfs(path, &fs) < 0 || fs.f_bsize <= 0) return;
    /* Convert to KiB before any multiplication; disks exceed 16-bit ints. */
    if (fs.f_bsize >= 1024) {
        total = fs.f_blocks * (fs.f_bsize / 1024L);
        used = (fs.f_blocks - fs.f_bfree) * (fs.f_bsize / 1024L);
    } else {
        total = fs.f_blocks / (1024L / fs.f_bsize);
        used = (fs.f_blocks - fs.f_bfree) / (1024L / fs.f_bsize);
    }
    sprintf(out, "%ld / %ld KiB used", used, total);
}

static void
collect()
{
    char host[64], user[32], release[32], model[32];
    char shell[80], term[80];
    struct passwd *pw;
    struct timeval boot;
    struct loadavg load;
    long phys, freebytes, elapsed, now, a[3];
    int i, speed, mounts;

    for (i = 0; i < ROWS; i++) copy(values[i], "unavailable", WIDTH);
    host[0] = 0;
    if (gethostname(host, sizeof(host)) < 0 || host[0] == 0)
        copy(host, "unknown", sizeof(host));
    host[sizeof(host) - 1] = 0;
    pw = getpwuid(getuid());
    copy(user, pw ? pw->pw_name : NULL, sizeof(user));
    copy(shell, pw && pw->pw_shell && *pw->pw_shell ?
        pw->pw_shell : "/bin/sh", sizeof(shell));
    sprintf(values[0], "%s@%s", user, host);
    copy(release, "unknown", sizeof(release));
    fileline("/etc/version", release, sizeof(release));
    sprintf(values[1], "FGX %s", release);
    fileline("/etc/build", values[2], WIDTH);
    if (query(CTL_HW, HW_CPUSPEED, (char *)&speed, sizeof(speed)) == 0)
        sprintf(values[3], "65C816 @ %d.%d MHz", speed / 10, speed % 10);
    textquery(CTL_HW, HW_MODEL, model, sizeof(model));
    copy(values[4], model, WIDTH);
    if (query(CTL_KERN, KERN_BOOTTIME, (char *)&boot, sizeof(boot)) == 0) {
        now = time((time_t *)0);
        elapsed = now - boot.tv_sec;
        if (elapsed >= 0)
            sprintf(values[5], "%ldd %ldh %ldm", elapsed / 86400L,
                (elapsed / 3600L) % 24L, (elapsed / 60L) % 60L);
    }
    if (query(CTL_HW, HW_PHYSMEM, (char *)&phys, sizeof(phys)) == 0 &&
        query(CTL_HW, HW_USERMEM, (char *)&freebytes, sizeof(freebytes)) == 0) {
        /* 2.11BSD HW_USERMEM returns freemem, not installed user RAM. */
        if (phys > 0 && freebytes >= 0 && freebytes <= phys)
            sprintf(values[6], "%ld / %ld KiB used", (phys-freebytes)/1024L,
                phys/1024L);
    }
    if (query(CTL_VM, VM_LOADAVG, (char *)&load, sizeof(load)) == 0 &&
        load.fscale > 0) {
        for (i = 0; i < 3; i++)
            a[i] = ((long)load.ldavg[i] * 100L + load.fscale / 2) / load.fscale;
        sprintf(values[7], "%ld.%02ld %ld.%02ld %ld.%02ld",
            a[0]/100, a[0]%100, a[1]/100, a[1]%100, a[2]/100, a[2]%100);
    }
    copy(values[8], shell, WIDTH);
    copy(term, getenv("TERM"), sizeof(term));
    copy(values[9], term, WIDTH);
    diskinfo("/", values[10]);
    mounts = getfsstat((struct statfs *)0, 0L, MNT_NOWAIT);
    if (mounts >= 0) sprintf(values[11], "%d filesystems", mounts);
    sprintf(values[12], "fgxfetch %s", VERSION);
}

int
main(argc, argv)
int argc;
char **argv;
{
    int i, color, plain, limit, available, alone;
    char *term, clean[WIDTH];
    struct winsize ws;
    term = getenv("TERM");
    color = isatty(1) && term && strcmp(term, "dumb") &&
        (strncmp(term, "xterm", 5) == 0 ||
         strncmp(term, "screen", 6) == 0 ||
         strncmp(term, "tmux", 4) == 0 || strcmp(term, "ansi") == 0 ||
         strcmp(term, "vt100") == 0 || strcmp(term, "fgxpty") == 0);
    if (getenv("NO_COLOR") != NULL) color = 0;
    plain = alone = 0; available = 80;
    if (isatty(1) && ioctl(1, TIOCGWINSZ, (char *)&ws) == 0 && ws.ws_col > 0)
        available = ws.ws_col;
    if (available < 72) plain = 1;
    for (i = 1; i < argc; i++) {
        if (!strcmp(argv[i], "-n") || !strcmp(argv[i], "--no-color")) color = 0;
        else if (!strcmp(argv[i], "-c") || !strcmp(argv[i], "--color")) color = 1;
        else if (!strcmp(argv[i], "-p") || !strcmp(argv[i], "--plain")) {
            plain = 1; color = 0;
        } else if (!strcmp(argv[i], "-l") || !strcmp(argv[i], "--logo")) {
            alone = 1;
        } else if (!strcmp(argv[i], "-v") || !strcmp(argv[i], "--version")) {
            printf("fgxfetch %s\n", VERSION); return 0;
        } else if (!strcmp(argv[i], "-h") || !strcmp(argv[i], "--help")) {
            puts("Usage: fgxfetch [-n | -c] [-p | -l] [-v] [-h]");
            puts("  -n  No color       -c  Force ANSI color");
            puts("  -p  Plain, no logo -l  The logo alone");
            puts("  -v  Version        -h  Help");
            return 0;
        } else {
            fputs("fgxfetch: unknown option; use -h for help\n", stderr);
            return 1;
        }
    }
    if (alone) {
        /* Rows 1 to 10, solid, at the left margin. */
        for (i = 1; i <= 10; i++) {
            if (*logo[i]) printlogo(i, color, 1);
            putchar('\n');
        }
        return 0;
    }
    if (plain) color = 0;
    collect();
    if (!plain) putchar('\n');
    for (i = 0; i < ROWS; i++) {
        if (!plain) printlogo(i, color, color);
        limit = available - (plain ? 0 : 31) - (*labels[i] ? 13 : 0) - 1;
        if (limit < 1) limit = 1;
        if (limit >= WIDTH) limit = WIDTH - 1;
        copy(clean, values[i], limit + 1);
        if (*labels[i]) printf("%s%-11s%s: %s\n", color ? "\033[1;33m" : "",
            labels[i], color ? "\033[0m" : "", clean);
        else printf("%s%s%s\n", color ? "\033[1m" : "", clean,
            color ? "\033[0m" : "");
    }
    if (!plain) putchar('\n');
    return ferror(stdout) ? 1 : 0;
}
