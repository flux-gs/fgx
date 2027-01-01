/* `*p++ = e' used for its value.  K&R A.7.17: "the value is the value stored in
 * the left operand after the assignment has taken place", so a char's is the
 * byte; A.7.3.4: p is stepped once, after its old value is noted.  In a loop p
 * lives in a register, and what stands on the right -- another such assignment,
 * a call, a conditional -- may not disturb it.  Host clang agrees on every
 * case with int 16 bits wide.  14 cases at 3 make 42. */
char a[20], b[20], c[20];
int ia[8], ib[8];
int calls;

int id(int x) { calls++; return x; }

int same(char *s, char *t)
{
    while (*s && *s == *t) { s++; t++; }
    return *s == *t;
}

int copy(register char *t, register char *s)
{
    register int n = 0;
    while (*t++ = *s++) n++;
    return n;
}

int copyn(char *t, char *s, int n)       /* n on the frame, a break on the value */
{
    do { if ((*t++ = *s++) == 0) break; } while (--n);
    return n;
}

int main(void)
{
    register char *p, *q;
    char *r;
    register int *ip;
    int *iq, i, n, r42 = 0, v;

    if (copy(a, "hello") == 5 && same(a, "hello") && a[5] == 0) r42 += 3;
    if (copyn(b, "abc", 9) == 6 && same(b, "abc")) r42 += 3;
    if (copyn(b, "xyz", 2) == 0 && same(b, "xyc")) r42 += 3;

    /* nested: the same byte through two pointers */
    for (p = a, q = b, i = 0; i < 3; i++) *p++ = *q++ = 'k' + i;
    if (a[0] == 'k' && a[2] == 'm' && b[2] == 'm' && p == a + 3 && q == b + 3) r42 += 3;
    for (p = a, q = b, n = 0, i = 0; i < 3; i++) n += (*p++ = *q++ = i + 1) * 10;
    if (n == 60 && a[1] == 2 && b[2] == 3) r42 += 3;

    /* the value is the byte stored */
    for (p = a, n = 0, i = 0; i < 2; i++) n += (*p++ = 0x0141 + i);
    if (n == 0x41 + 0x42 && p == a + 2) r42 += 3;

    /* a call and a conditional on the right */
    for (p = c, n = 0, i = 0; i < 4; i++) n += (*p++ = id(i * 2));
    if (n == 12 && calls == 4 && c[3] == 6 && p == c + 4) r42 += 3;
    for (p = c, n = 0, i = 0; i < 4; i++) n += (*p++ = i & 1 ? 'a' : 'b');
    if (n == 2 * 'a' + 2 * 'b' && c[0] == 'b' && c[3] == 'a') r42 += 3;

    /* backwards */
    for (p = a + 4, n = 0, i = 4; p > a; i--) n = n * 2 + (*p-- = i);
    if (n == 4 * 8 + 3 * 4 + 2 * 2 + 1 && a[4] == 4 && a[1] == 1 && p == a) r42 += 3;

    /* ints */
    for (i = 0; i < 7; i++) ia[i] = 0x100 * (i + 1);
    ia[7] = 0;
    ip = ib; iq = ia; n = 0;
    while (*ip++ = *iq++) n++;
    if (n == 7 && ib[6] == 0x700 && ib[7] == 0 && ip == ib + 8 && iq == ia + 8) r42 += 3;
    for (ip = ib, v = 0, i = 0; i < 3; i++) v ^= (*ip++ = 0x1111 * (i + 1));
    if (v == 0 && ib[2] == 0x3333) r42 += 3;
    for (ip = ib + 3, n = 0, i = 0; i < 3; i++) if ((*ip-- = i) == 0) n++;
    if (n == 1 && ib[3] == 0 && ib[1] == 2 && ip == ib) r42 += 3;

    /* in a condition with more to it, and through a pointer that is assigned */
    p = a; q = "ab:cd"; n = 0;
    while (*q != ':' && (*p++ = *q++) != 0) n++;
    *p = 0;
    if (n == 2 && same(a, "ab") && *q == ':') r42 += 3;
    for (r = b, i = 0; i < 2; i++) { p = r; while (*p++ = *q++) ; r = p; q = "zz"; }
    if (same(b, ":cd") && same(b + 4, "zz") && r == b + 7) r42 += 3;
    return r42;
}
