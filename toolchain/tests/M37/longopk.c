/* A long `&', `|', `^', `+' or `-' with a constant right operand is written on
 * the two words in place, the high word untouched where the constant leaves
 * it alone.  Each of sixteen constants -- a clear high word, a full one, a
 * clear low word, an int that sign-extends, an unsigned one that does not, a
 * carry and a borrow into the high word -- meets ten values under the five
 * operators, and each result is compared with the same operation on a
 * variable, which is the runtime routine, and folded into a checksum the host
 * computed.  K&R A.7.11: "The usual arithmetic conversions are performed; the
 * result is the bitwise AND function of the operands."
 * The checksum 22, the comparison 20. */
long vals[10] = { 0x00000000L, 0x00000001L, 0x0000FFFFL, 0x00010000L,
                  0x12345678L, 0x7FFFFFFFL, 0x80000000L, 0xFFFFFFFFL,
                  0xFFFF0000L, 0xDEADBEEFL };

#define T(op, K) \
    a = v op K; kv = K; b = v op kv; \
    if (a != b) bad++; \
    ck = ck * 31 + (unsigned long) a;

int main(void)
{
    unsigned long ck = 0;
    long v, a, b, kv;
    int i, bad = 0, r = 0;

    for (i = 0; i < 10; i++) {
        v = vals[i];
        T(&, 0x20L)
        T(|, 0x20L)
        T(^, 0x20L)
        T(+, 0x20L)
        T(-, 0x20L)
        T(&, 0x0000FFDFL)
        T(|, 0x0000FFDFL)
        T(^, 0x0000FFDFL)
        T(+, 0x0000FFDFL)
        T(-, 0x0000FFDFL)
        T(&, 0xFFFF0000L)
        T(|, 0xFFFF0000L)
        T(^, 0xFFFF0000L)
        T(+, 0xFFFF0000L)
        T(-, 0xFFFF0000L)
        T(&, 0xFFFFFFDFL)
        T(|, 0xFFFFFFDFL)
        T(^, 0xFFFFFFDFL)
        T(+, 0xFFFFFFDFL)
        T(-, 0xFFFFFFDFL)
        T(&, 0x00FF00FFL)
        T(|, 0x00FF00FFL)
        T(^, 0x00FF00FFL)
        T(+, 0x00FF00FFL)
        T(-, 0x00FF00FFL)
        T(&, 0L)
        T(|, 0L)
        T(^, 0L)
        T(+, 0L)
        T(-, 0L)
        T(&, 1L)
        T(|, 1L)
        T(^, 1L)
        T(+, 1L)
        T(-, 1L)
        T(&, 0xFFFFL)
        T(|, 0xFFFFL)
        T(^, 0xFFFFL)
        T(+, 0xFFFFL)
        T(-, 0xFFFFL)
        T(&, 0x10000L)
        T(|, 0x10000L)
        T(^, 0x10000L)
        T(+, 0x10000L)
        T(-, 0x10000L)
        T(&, 0x12348000L)
        T(|, 0x12348000L)
        T(^, 0x12348000L)
        T(+, 0x12348000L)
        T(-, 0x12348000L)
        T(&, -2)
        T(|, -2)
        T(^, -2)
        T(+, -2)
        T(-, -2)
        T(&, -1)
        T(|, -1)
        T(^, -1)
        T(+, -1)
        T(-, -1)
        T(&, 0xFFFFu)
        T(|, 0xFFFFu)
        T(^, 0xFFFFu)
        T(+, 0xFFFFu)
        T(-, 0xFFFFu)
        T(&, 255)
        T(|, 255)
        T(^, 255)
        T(+, 255)
        T(-, 255)
        T(&, 0x8000L)
        T(|, 0x8000L)
        T(^, 0x8000L)
        T(+, 0x8000L)
        T(-, 0x8000L)
        T(&, 0x7FFFFFFFL)
        T(|, 0x7FFFFFFFL)
        T(^, 0x7FFFFFFFL)
        T(+, 0x7FFFFFFFL)
        T(-, 0x7FFFFFFFL)
    }
    if (ck == 0xE322AE1CL) r += 22;
    if (bad == 0) r += 20;
    return r;
}
