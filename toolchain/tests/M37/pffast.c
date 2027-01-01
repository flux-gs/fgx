/* _doprnt's assembly loop and the small _doprnt (lib/sdoprnt.c) against
 * _doprnt's C: every format here is printed three times -- through snprintf,
 * whose string the loop serves; through a string marked line buffered, which
 * only the C engine serves; and by sdoprnt, into both kinds of string -- and
 * they must agree in every byte and in the count returned, with room to spare
 * and with room for 0, 1, 3 and 6 characters, where the loop has to stop at
 * the field that does not fit.  A line-buffered string drops a newline, so
 * the formats with one compare the line-buffered strings alone.
 * The %e marks this program, so its _doprnt is libc's.  No mismatch is 42. */
#define _doprnt small_doprnt
#include "../../lib/sdoprnt.c"
#undef _doprnt
#include <string.h>

char a[80], b[80], c[80];
int bad;

int smalll(char *buf, int sz, char *fmt, ...)    /* line buffered */
{
    FILE f;
    va_list ap;
    int r;

    f._flag = _IOWRT + _IOSTRG + _IOLBF;
    f._ptr = buf;
    f._base = buf;
    f._cnt = 0;
    f._bufsiz = sz;
    va_start(ap, fmt);
    r = small_doprnt(fmt, ap, &f);
    va_end(ap);
    *f._ptr = 0;
    return r;
}

int small(char *buf, int sz, char *fmt, ...)
{
    FILE f;
    va_list ap;
    int r;

    f._flag = _IOWRT + _IOSTRG;
    f._ptr = buf;
    f._cnt = sz - 1;
    va_start(ap, fmt);
    r = small_doprnt(fmt, ap, &f);
    va_end(ap);
    *f._ptr = 0;
    return r;
}

int ref(char *buf, int sz, char *fmt, ...)
{
    FILE f;
    va_list ap;
    int r;

    f._flag = _IOWRT + _IOSTRG + _IOLBF;
    f._ptr = buf;
    f._base = buf;
    f._cnt = 0;
    f._bufsiz = sz;
    va_start(ap, fmt);
    r = _doprnt(fmt, ap, &f);
    va_end(ap);
    *f._ptr = 0;
    return r;
}

int same(char *fmt, int r1, int r2, int r3)
{
    if (r3 != r2 || strcmp(c, b) != 0) {
        bad++;
        printf("%s: small [%s] %d, C [%s] %d\n", fmt, c, r3, b, r2);
    }
    if (r1 != r2 || strcmp(a, b) != 0) {
        bad++;
        printf("%s: [%s] %d, C [%s] %d\n", fmt, a, r1, b, r2);
    }
    return 0;
}

#define TRY1(f, x) \
    (r1 = snprintf(a, sz, f, x), r2 = ref(b, sz, f, x), \
     r3 = small(c, sz, f, x), same(f, r1, r2, r3), \
     (sz == 64 || sz == 4) && \
     (r3 = smalll(c, sz, f, x), same(f, r1, r2, r3), 0))

int sizes[5] = { 64, 1, 2, 4, 7 };

char *ifmt[25] = {
    "%d", "%5d", "%-5d|", "%05d", "%-05d|", "%1d", "%12d", "%i", "%u", "%7u",
    "%07u", "%-7u|", "x%dy", "%3d,", "%c", "%3c", "%-3c|", "%03c",
    "%.2d", "%02.2d", "%5.3d", "%-6.4d|", "%.0d|", "%.1u", "%08.3d"
};
int ival[15] = {
    0, 1, -1, 9, 10, 99, 100, 999, 1000, 9999, 10000, 32767, -32768, -12345, 'Q'
};
char *lfmt[11] = {
    "%ld", "%8ld", "%-12ld|", "%012ld", "%lu", "%11lu", "%li", "<%ld>", "%-3lu|",
    "%.5ld", "%14.12ld|"
};
long lval[20] = {
    0L, 1L, -1L, 65535L, 65536L, 99999L, 100000L, 999999L, 1000000L, 9999999L,
    10000000L, 99999999L, 100000000L, 999999999L, 1000000000L, 2147483647L,
    0x80000000L, 0xFFFFFFFFL, 123456789L, -70000L
};
char *sfmt[12] = {
    "%s", "%5s", "%-5s|", "%.3s", "%-9.9s|", "%10.2s", "%.0s|", "%05s",
    "[%s]", "%.s|", "%20s", "%-20s|"
};
char *sval[4] = { "", "a", "hello", "abcdefghijklmnop" };

char *xfmt[22] = {
    "%x", "%X", "%#x", "%#X", "%o", "%#o", "%#08x", "%-#8x|", "%.6x", "%#.4o",
    "%+d", "% d", "%+06d", "% -7d|", "%+.3d", "%hd", "%hu", "%04X", "%.0x",
    "%#.0o", "%+c", "%+%"
};
char *Xfmt[14] = {
    "%lx", "%lX", "%#lx", "%lo", "%#lo", "%D", "%O", "%U", "%p", "%+ld",
    "% 12ld", "%#012lx", "%20.15ld", "%#20.12lo"
};
char *qfmt[12] = {
    "%lld", "%llu", "%llx", "%llX", "%llo", "%qd", "%qu", "%#llx", "%#llo",
    "%+24lld", "%-24lld|", "%030.22lld"
};
long long qval[12] = {
    0LL, 1LL, -1LL, 65535LL, 65536LL, -65536LL, 4294967295LL, 4294967296LL,
    281474976710656LL, 1000000000000000000LL, 9223372036854775807LL,
    -9223372036854775807LL - 1
};

int main(void)
{
    int f, v, z, sz, r1, r2, r3, n1, n2, n3;

    for (z = 0; z < 5; z++) {
        sz = sizes[z];
        for (f = 0; f < 25; f++)
            for (v = 0; v < 15; v++) {
                if (f >= 14 && f < 18 && ival[v] == '\n')
                    continue;           /* %c of a newline */
                TRY1(ifmt[f], ival[v]);
            }
        for (f = 0; f < 11; f++)
            for (v = 0; v < 20; v++) {
                TRY1(lfmt[f], lval[v]);
            }
        for (f = 0; f < 22; f++)
            for (v = 0; v < 15; v++)
                if (f < 20 || ival[v] >= ' ')
                    TRY1(xfmt[f], ival[v]);
        for (f = 0; f < 14; f++)
            for (v = 0; v < 20; v++)
                TRY1(Xfmt[f], lval[v]);
        for (f = 0; f < 12; f++)
            for (v = 0; v < 12; v++)
                TRY1(qfmt[f], qval[v]);
        for (f = 0; f < 12; f++)
            for (v = 0; v < 4; v++) {
                TRY1(sfmt[f], sval[v]);
            }
    }
    for (sz = 1; sz < 60; sz += 3) {
        r1 = snprintf(a, sz, "a%db%xc%sd%+de%uf%ldg%ch", 5, 255, "s", 7, 9, 100000L, 'q');
        r2 = ref(b, sz, "a%db%xc%sd%+de%uf%ldg%ch", 5, 255, "s", 7, 9, 100000L, 'q');
        r3 = small(c, sz, "a%db%xc%sd%+de%uf%ldg%ch", 5, 255, "s", 7, 9, 100000L, 'q');
        same("mixed", r1, r2, r3);
        r1 = snprintf(a, sz, "%3d,%4d %s%s%s|%-9.9s|%8ld|%5%|%%|%-6u|%.3d", -1, 22, "a", "", "bc", "longer than nine", -373120L, 65535, 7);
        r2 = ref(b, sz, "%3d,%4d %s%s%s|%-9.9s|%8ld|%5%|%%|%-6u|%.3d", -1, 22, "a", "", "bc", "longer than nine", -373120L, 65535, 7);
        r3 = small(c, sz, "%3d,%4d %s%s%s|%-9.9s|%8ld|%5%|%%|%-6u|%.3d", -1, 22, "a", "", "bc", "longer than nine", -373120L, 65535, 7);
        same("ls", r1, r2, r3);
        r1 = snprintf(a, sz, "%s|%s|%d|%lu|%c", (char *)0, "x", 3, 4000000000UL, 0101);
        r2 = ref(b, sz, "%s|%s|%d|%lu|%c", (char *)0, "x", 3, 4000000000UL, 0101);
        r3 = small(c, sz, "%s|%s|%d|%lu|%c", (char *)0, "x", 3, 4000000000UL, 0101);
        same("null", r1, r2, r3);
        r1 = snprintf(a, sz, "%hd %lld %*d %-*d| %o %#x %e", 7, 123456789012LL, 4, 5, 4, 6, 8, 255, 1.5);
        r2 = ref(b, sz, "%hd %lld %*d %-*d| %o %#x %e", 7, 123456789012LL, 4, 5, 4, 6, 8, 255, 1.5);
        strcpy(c, b);                   /* sdoprnt prints a ? for %e */
        same("float", r1, r2, r2);
        n1 = n2 = n3 = 0;
        r1 = snprintf(a, sz, "%hd %lld%n %*d %-*d| %.*s %o %#x %", 7, 123456789012LL, &n1, 4, 5, -4, 6, 2, "abc", 8, 255);
        r2 = ref(b, sz, "%hd %lld%n %*d %-*d| %.*s %o %#x %", 7, 123456789012LL, &n2, 4, 5, -4, 6, 2, "abc", 8, 255);
        r3 = small(c, sz, "%hd %lld%n %*d %-*d| %.*s %o %#x %", 7, 123456789012LL, &n3, 4, 5, -4, 6, 2, "abc", 8, 255);
        same("others", r1, r2, r3);
        if (n1 != 14 || n2 != 14 || n3 != 14)
            bad++;
    }
    for (sz = 1; sz < 70; sz += 4) {
        r2 = ref(b, sz, "one\ntwo %s|%d\n\n%-9s\n%c%%\nlast", "li\nne\n", 7001, "\nab", '\n');
        r3 = smalll(c, sz, "one\ntwo %s|%d\n\n%-9s\n%c%%\nlast", "li\nne\n", 7001, "\nab", '\n');
        strcpy(a, b);
        same("newlines", r2, r2, r3);
    }
    small(c, 40, "[%5e|%-4.2f|%d]", 1.5, 2.5, 7);
    if (strcmp(c, "[    ?|?   |7]") != 0)
        bad++;
    return bad ? (bad > 40 ? 41 : bad) : 42;
}
