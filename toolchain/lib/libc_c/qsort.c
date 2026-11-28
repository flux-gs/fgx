/* ---- qsort ----------------------------------------------------------------
 * Shellsort under the qsort(3) contract: in place, no recursion, so the
 * stack it needs does not grow with the array.  2.11BSD's qsort
 * (lib/libc/gen/qsort.c) is a recursive quicksort that exchanges records a
 * byte at a time; here a record moves as a block, with bcopy.
 *
 * The gaps are Ciura's, carried on by 2.25 a step.  Within a gap an element
 * out of place is lifted out, the larger ones before it each move up one
 * place, and it is set down in the hole: one copy a place where an exchange
 * is three.  An element already in place costs one comparison and no copy,
 * so an array that arrives sorted is never written.
 *
 * cmp gets two far element pointers, and the second may be to a copy of an
 * element.  ABI NOTE: the cmp sig is TYPED (2 fixed params, L-to-R) --
 * callers must pass a PROTOTYPED cmp (or a K&R one with a full-prototype
 * forward decl).  An empty-paren `int fcmp();` decl makes the callee read
 * params SHALLOWEST-first (RTL-ABI) while a ()-sig fn-ptr call pushes
 * L-to-R: two same-size args arrive exactly REVERSED (ls -1 sorted
 * descending).  The general ()-fn-ptr vs K&R-callee mismatch is registered
 * in fgx docs/fcc-known-issues.md.
 *
 * n * size is the array's length in bytes and must fit 16 bits, as an array
 * must fit a bank. */
#define _QS_TMP 64              /* the largest element lifted out whole */

static int _qs_gaps[] = {
    17961, 7983, 3548, 1577, 701, 301, 132, 57, 23, 10, 4, 1
};

/* Exchange two elements too large to lift out, a piece at a time. */
static void _qs_swap(char *a, char *b, unsigned n)
{
    char     t[_QS_TMP];
    unsigned k;

    while (n != 0) {
        k = n < _QS_TMP ? n : _QS_TMP;
        bcopy(a, t, k);
        bcopy(b, a, k);
        bcopy(t, b, k);
        a += k;
        b += k;
        n -= k;
    }
}

void qsort(char *base, int n, int size, int (*cmp)(char *, char *))
{
    char     tmp[_QS_TMP];
    unsigned nb, gb, o, h;
    int      g;

    if (n < 2 || size < 1)
        return;
    nb = (unsigned)n * (unsigned)size;
    for (g = 0; g < sizeof _qs_gaps / sizeof _qs_gaps[0]; g++) {
        if (_qs_gaps[g] >= n)
            continue;
        gb = (unsigned)_qs_gaps[g] * (unsigned)size;
        for (o = gb; o < nb; o += size) {
            if ((*cmp)(base + (o - gb), base + o) <= 0)
                continue;
            h = o;
            if (size <= _QS_TMP) {
                bcopy(base + o, tmp, size);
                do {
                    bcopy(base + (h - gb), base + h, size);
                    h -= gb;
                } while (h >= gb && (*cmp)(base + (h - gb), tmp) > 0);
                bcopy(tmp, base + h, size);
            } else {
                do {
                    _qs_swap(base + (h - gb), base + h, (unsigned)size);
                    h -= gb;
                } while (h >= gb &&
                         (*cmp)(base + (h - gb), base + h) > 0);
            }
        }
    }
}
