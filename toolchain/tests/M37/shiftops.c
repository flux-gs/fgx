/* Shifts by a count known at run time and by a constant.  The long helpers
 * (_fcc_long_shl, _fcc_long_shr, _fcc_long_shru) take a word step for a count
 * of 16 or more and a byte step for 8 to 15; every count from 0 to 31 over
 * eight values is folded into a checksum the host computed.  A signed int
 * shifted right by a constant is inline code, and each count from 1 to 15 is
 * compared with the same shift by a variable, which is _fcc_shrs16's loop, and
 * folded into a host checksum too.  A constant behind parentheses takes the
 * inline path as well.  K&R A.7.8: a right shift of a negative value is
 * implementation-defined, and here it keeps the sign.
 * Four checksums at 8, the inline-against-helper pass at 6, parentheses 4. */
long vals[8] = { 0x00000001L, 0x12345678L, 0x80000000L, 0xFFFFFFFFL,
                 0x00FF00FFL, 0x7FFFFFFFL, 0x8000FFFFL, 0xDEADBEEFL };
int iv[10] = { 1, -1, 0x7FFF, -0x8000, 0x1234, -0x1234, 0x00FF, -0x00FF,
               -2, 0x4000 };

#define K3 (2 + 1)
#define K9 ((int) 9)

#define CK(k) \
    a = v >> k; n = k; b = v >> n; \
    if (a != b) bad++; \
    ai = ai * 31 + (unsigned) a;

int main(void)
{
    unsigned long al = 0, ar = 0, au = 0, ai = 0;
    long v;
    unsigned long u;
    int i, n, a, b, bad = 0, r = 0;

    for (i = 0; i < 8; i++)
        for (n = 0; n < 32; n++) {
            v = vals[i];
            u = (unsigned long) vals[i];
            al = al * 31 + (unsigned long) (v << n);
            ar = ar * 31 + (unsigned long) (v >> n);
            au = au * 31 + (u >> n);
        }
    if (al == 0x114C96B4L) r += 8;
    if (ar == 0x6E50D5DBL) r += 8;
    if (au == 0x482BAD33L) r += 8;

    for (i = 0; i < 10; i++) {
        int v = iv[i];
        CK(1) CK(2) CK(3) CK(4) CK(5) CK(6) CK(7) CK(8)
        CK(9) CK(10) CK(11) CK(12) CK(13) CK(14) CK(15)
    }
    if (ai == 0xEEAE5F32L) r += 8;
    if (bad == 0) r += 6;

    i = -1000;
    v = 0x80001234L;
    u = 0x80001234L;
    if ((i >> K3) == -125 && (i >> K9) == -2 &&
        (v >> K9) == 0xFFC00009L && (u >> K9) == 0x00400009L &&
        (v << K3) == 0x000091A0L)
        r += 4;
    return r;
}
