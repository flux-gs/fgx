/* A store through a pointer member reached by two member steps or more,
 * then subscripted: `ap->val.s[n] = c'.  K&R A.7.3.1: "The expression E1[E2]
 * is identical (by definition) to *((E1)+(E2))", whatever E1 is spelled as;
 * pdksh's `struct tbl' keeps its string in a union member and writes it so.
 * Plain, compound and incrementing stores, through `->' then `.' and through
 * `.' twice, with the neighbors checked.
 * Seven checks at 6. */
struct in { char *q; char b[4]; };
struct tbl { int flag; union { char *s; long i; } val; struct in in; };

char buf1[8] = "abcdefg";
char buf2[8] = "0123456";

static int fill(struct tbl *ap, int n)
{
    ap->val.s[n] = '/';
    ap->val.s[n + 1] = '\0';
    return n;
}

int main(void)
{
    int r = 0;
    struct tbl t, *ap = &t;

    t.flag = 77;
    t.val.s = buf1;
    t.in.q = buf2;
    if (fill(ap, 3) == 3 && buf1[3] == '/' && buf1[4] == '\0') r += 6;
    ap->in.q[2] = 'x';
    if (buf2[2] == 'x') r += 6;
    t.val.s[0] = 'Z';
    if (buf1[0] == 'Z') r += 6;
    ap->val.s[1] += 1;
    if (buf1[1] == 'c') r += 6;
    ap->val.s[2]++;
    if (buf1[2] == 'd') r += 6;
    ap->in.q[0] |= 0x40;
    if (buf2[0] == 'p') r += 6;
    if (buf1[5] == 'f' && buf2[3] == '3' && t.flag == 77 &&
        t.val.s == buf1 && t.in.q == buf2) r += 6;
    return r;
}
