/* _doprnt's assembly loop against its C: every format here is printed twice,
 * through snprintf, whose string the loop serves, and through a string
 * marked line buffered, which only the C engine serves, and the two must
 * agree in every byte and in the count returned -- with room to spare and
 * with room for 0, 1, 3 and 6 characters, where the loop has to stop at the
 * field that does not fit.  A newline is in no format: a line-buffered
 * string drops one.  No mismatch is 42. */
#include <stdio.h>
#include <stdarg.h>
#include <string.h>

char a[80], b[80];
int bad;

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

void same(char *fmt, int r1, int r2)
{
    if (r1 != r2 || strcmp(a, b) != 0) {
        bad++;
        printf("%s: [%s] %d, C [%s] %d\n", fmt, a, r1, b, r2);
    }
}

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

int main(void)
{
    int f, v, z, sz, r1, r2;

    for (z = 0; z < 5; z++) {
        sz = sizes[z];
        for (f = 0; f < 25; f++)
            for (v = 0; v < 15; v++) {
                if (f >= 14 && f < 18 && ival[v] == '\n')
                    continue;           /* %c of a newline */
                r1 = snprintf(a, sz, ifmt[f], ival[v]);
                r2 = ref(b, sz, ifmt[f], ival[v]);
                same(ifmt[f], r1, r2);
            }
        for (f = 0; f < 11; f++)
            for (v = 0; v < 20; v++) {
                r1 = snprintf(a, sz, lfmt[f], lval[v]);
                r2 = ref(b, sz, lfmt[f], lval[v]);
                same(lfmt[f], r1, r2);
            }
        for (f = 0; f < 12; f++)
            for (v = 0; v < 4; v++) {
                r1 = snprintf(a, sz, sfmt[f], sval[v]);
                r2 = ref(b, sz, sfmt[f], sval[v]);
                same(sfmt[f], r1, r2);
            }
    }
    for (sz = 1; sz < 60; sz += 3) {
        r1 = snprintf(a, sz, "a%db%xc%sd%+de%uf%ldg%ch", 5, 255, "s", 7, 9, 100000L, 'q');
        r2 = ref(b, sz, "a%db%xc%sd%+de%uf%ldg%ch", 5, 255, "s", 7, 9, 100000L, 'q');
        same("mixed", r1, r2);
        r1 = snprintf(a, sz, "%3d,%4d %s%s%s|%-9.9s|%8ld|%5%|%%|%-6u|%.3d", -1, 22, "a", "", "bc", "longer than nine", -373120L, 65535, 7);
        r2 = ref(b, sz, "%3d,%4d %s%s%s|%-9.9s|%8ld|%5%|%%|%-6u|%.3d", -1, 22, "a", "", "bc", "longer than nine", -373120L, 65535, 7);
        same("ls", r1, r2);
        r1 = snprintf(a, sz, "%s|%s|%d|%lu|%c", (char *)0, "x", 3, 4000000000UL, 0101);
        r2 = ref(b, sz, "%s|%s|%d|%lu|%c", (char *)0, "x", 3, 4000000000UL, 0101);
        same("null", r1, r2);
        r1 = snprintf(a, sz, "%hd %lld %*d %-*d| %o %#x %e", 7, 123456789012LL, 4, 5, 4, 6, 8, 255, 1.5);
        r2 = ref(b, sz, "%hd %lld %*d %-*d| %o %#x %e", 7, 123456789012LL, 4, 5, 4, 6, 8, 255, 1.5);
        same("others", r1, r2);
    }
    return bad ? (bad > 40 ? 41 : bad) : 42;
}
