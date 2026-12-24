/* sizeof_paren_postfix.c -- sizeof an array reached through a parenthesized
 * operand is the array's size, not a pointer's or an element's.  A macro that
 * parenthesizes its argument makes these: OpenTyrian's tag byte, the last of
 * `(s).short_buf', was written at [3] and read at [15].  Returns 42. */
#define N(a)   (sizeof(a) / sizeof(*(a)))
#define TAG(s) ((s).buf[N((s).buf) - 1])
struct in { int q; char a[16]; int m[3][5]; };
struct s { char buf[16]; int m[3][5]; struct in n; struct in v[2]; };
struct s g, *gp = &g;
int t[4][7];
char *names[5];

int row(int q[9][3])
{
    if (sizeof(q[1]) != 6 || sizeof((q)[1]) != 6) return 1;
    if (sizeof((q)) != 4) return 1;
    return 0;
}

int main(void)
{
    struct s l, *lp = &l;

    if (sizeof((l).buf) != 16 || sizeof((g).buf) != 16)   return 1;
    if (sizeof((lp)->buf) != 16 || sizeof((gp)->buf) != 16) return 2;
    if (sizeof((l).m) != 30 || sizeof((l).m[1]) != 10)    return 3;
    if (sizeof((gp)->m[1]) != 10 || sizeof((lp)->m[1]) != 10) return 4;
    if (sizeof((g).m[1][2]) != 2)                         return 5;
    if (sizeof((l).n.a) != 16 || sizeof((g).n.m[0]) != 10) return 6;
    if (sizeof((l).v[1].a) != 16 || sizeof((g).v[1].m) != 30) return 7;
    if (sizeof((l).v) != 96 || sizeof((l).v[0]) != 48)    return 8;
    if (sizeof((t)[1]) != 14 || sizeof((t)) != 56)        return 9;
    if (sizeof((names)) != 20 || sizeof((names)[1]) != 4) return 10;
    if (row((int (*)[3])0) != 0)                                      return 11;
    l.buf[3] = 9;
    TAG(l) = 5;
    if (l.buf[15] != 5 || l.buf[3] != 9)                  return 12;
    if (N((gp)->buf) != 16)                               return 13;
    return 42;
}
