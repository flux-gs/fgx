/* _doprnt's runs, padding and %.Ns, and memchr: an ordinary run copied at
 * once, a pad written as one fill, the precision's search for the NUL when
 * it is there and when it is not, and the cases the switch tests first.
 * A precision on a number counts digits, not the sign or the 0x (K&R B1.2).
 * Host clang cross-checks every string: eleven at 3, the precision's 3 and
 * memchr's three at 2 = 42. */
#include <stdio.h>
#include <string.h>

char buf[96];

int streq(char *s, char *t)
{
    int i = 0;
    while (s[i] && s[i] == t[i]) i++;
    return s[i] == t[i];
}

int main(void)
{
    int r = 0, n;
    char *abc = "abc";
    char raw[4];

    n = sprintf(buf, "total %d of %d, done", 7, 12);
    if (streq(buf, "total 7 of 12, done") && n == 19) r += 3;

    sprintf(buf, "[%-9.9s][%-9.9s]", "abcdefghijklmn", "ab");
    if (streq(buf, "[abcdefghi][ab       ]")) r += 3;

    sprintf(buf, "[%.9s][%.3s][%.0s][%10s]", "ab", "xyz123", "q", "hi");
    if (streq(buf, "[ab][xyz][][        hi]")) r += 3;

    sprintf(buf, "[%5d][%05d][%-6d][%.5d][%8.3d]", 42, 42, -7, 42, 7);
    if (streq(buf, "[   42][00042][-7    ][00042][     007]")) r += 3;

    sprintf(buf, "[%8ld][%lu][%-8ld][%08ld]", 70000L, 3000000000UL, -70000L, -70000L);
    if (streq(buf, "[   70000][3000000000][-70000  ][-0070000]")) r += 3;

    sprintf(buf, "[%x][%#x][%#06x][%o][%#o][%X]", 255, 255, 255, 8, 8, 0xbeef);
    if (streq(buf, "[ff][0xff][0x00ff][10][010][BEEF]")) r += 3;

    sprintf(buf, "[%+d][% d][%+5d][%-+5d][%c][%3c][%-3c]", 5, 5, 5, 5, 'Q', 'Q', 'Q');
    if (streq(buf, "[+5][ 5][   +5][+5   ][Q][  Q][Q  ]")) r += 3;

    sprintf(buf, "%3d,%4d %3d %s%s%s%s%s", 1, 22, 333, "a", "", "bc", "", "d");
    if (streq(buf, "  1,  22 333 abcd")) r += 3;

    n = sprintf(buf, "%d%% of %s%c", 50, "it", '\n');
    if (streq(buf, "50% of it\n") && n == 10) r += 3;

    n = sprintf(buf, "%40s|%-40s|", "r", "l");
    if (n == 82 && buf[39] == 'r' && buf[38] == ' ' && buf[0] == ' ' &&
        buf[40] == '|' && buf[41] == 'l' && buf[42] == ' ' && buf[80] == ' ' &&
        buf[81] == '|' && buf[82] == 0) r += 3;

    n = snprintf(buf, 8, "%-12s|%5d", "abc", 9);
    if (streq(buf, "abc    ") && n == 18) r += 3;

    sprintf(buf, "[%.3d][%5.3d][%-7.4d|][%+.3d][%#.4x][%.3ld][%07.3d]",
        -5, -5, -12, 5, 255, -70000L, -5);
    if (streq(buf, "[-005][ -005][-0012  |][+005][0x00ff][-70000][   -005]")) r += 3;

    if ((char *)memchr(abc, 'c', 3) == abc + 2 && memchr(abc, 'z', 3) == 0 &&
        (char *)memchr(abc, 0, 10) == abc + 3) r += 2;

    if (memchr(abc, 'a', 0) == 0 && (char *)memchr(abc, 'a', 1) == abc &&
        memchr(abc, 'b', 1) == 0) r += 2;

    raw[0] = (char)0x80; raw[1] = (char)0xff; raw[2] = 0; raw[3] = (char)0xff;
    if ((char *)memchr(raw, 0xff, 4) == raw + 1 && (char *)memchr(raw, 0x80, 4) == raw &&
        (char *)memchr(raw, 0x1ff, 4) == raw + 1) r += 2;

    return r;
}
