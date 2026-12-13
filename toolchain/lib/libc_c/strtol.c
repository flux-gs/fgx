/* strtol(3): parse a signed long in `base` (0 = C auto: 0x->16, 0->8, else
 * 10).  Skips leading whitespace + optional sign, stops at the first char not
 * a digit in the base; *endp (if non-NULL) is left pointing there.  No
 * overflow clamping.  Added for tar(1)'s octal header fields (base 8) so it
 * uses a real libc primitive instead of sscanf("%o"). */
long strtol(char *s, char **endp, int base)
{
    long val;
    int neg, c, d;

    while (*s == ' ' || *s == '\t' || *s == '\n')
        s++;
    neg = 0;
    if (*s == '-') { neg = 1; s++; }
    else if (*s == '+') s++;
    if (base == 0) {
        if (*s == '0') {
            if (s[1] == 'x' || s[1] == 'X') { base = 16; s += 2; }
            else base = 8;
        } else
            base = 10;
    } else if (base == 16 && *s == '0' && (s[1] == 'x' || s[1] == 'X'))
        s += 2;
    val = 0;
    for (;;) {
        c = *s;
        if (c >= '0' && c <= '9')      d = c - '0';
        else if (c >= 'a' && c <= 'z') d = c - 'a' + 10;
        else if (c >= 'A' && c <= 'Z') d = c - 'A' + 10;
        else break;
        if (d >= base)
            break;
        val = val * base + d;
        s++;
    }
    if (endp != 0)
        *endp = s;
    return neg ? -val : val;
}

/* strtoul(3): the same for an unsigned long.  A `-' negates, and a number too big
 * is ULONG_MAX, with ERANGE. */
unsigned long strtoul(char *s, char **endp, int base)
{
    char *p = s;
    unsigned long v = 0, top;
    int neg = 0, any = 0, d;

    while (*p == ' ' || (*p >= '\t' && *p <= '\r')) p++;
    if (*p == '-' || *p == '+') neg = *p++ == '-';
    if ((base == 0 || base == 16) && *p == '0' && (p[1] | 32) == 'x') {
        p += 2;
        base = 16;
    }
    if (base == 0) base = *p == '0' ? 8 : 10;
    top = 0xFFFFFFFFUL / (unsigned long)base;
    for (;; p++) {
        d = *p;
        if (d >= '0' && d <= '9') d -= '0';
        else if ((d | 32) >= 'a' && (d | 32) <= 'z') d = (d | 32) - 'a' + 10;
        else break;
        if (d >= base) break;
        if (any >= 0 && (v > top || (v == top &&
            (unsigned long)d > 0xFFFFFFFFUL - top * (unsigned long)base)))
            any = -1;
        else if (any >= 0) {
            any = 1;
            v = v * (unsigned long)base + (unsigned long)d;
        }
    }
    if (any < 0) {
        v = 0xFFFFFFFFUL;
        errno = ERANGE;
    } else if (neg)
        v = 0UL - v;
    if (endp) *endp = any ? p : s;
    return v;
}
