/* A second pair of parentheses directly inside a first changes nothing.
 * K&R A.7.2: "A parenthesized expression is a primary expression whose type
 * and value are identical to those of the unadorned expression.  The
 * precedence of parentheses does not affect whether the expression is an
 * lvalue."  So `((x))' is assignable wherever `(x)' is, which is what va_arg
 * needs of an argument that arrives parenthesized; and a pair holding a comma
 * expression stays one function argument.
 * Seven checks at 6. */
#include <stdarg.h>

static int one(int a) { return a; }

static long sum(int n, ...)
{
    va_list ap;
    long t = 0;

    va_start(ap, n);
    while (n-- > 0)
        t += va_arg((ap), int);
    va_end(ap);
    return t;
}

static long mixed(int n, ...)
{
    va_list ap;
    long t;

    va_start(ap, n);
    t = va_arg((ap), long);
    t += va_arg((ap), int);
    va_end(ap);
    return t;
}

int main(void)
{
    int r = 0;
    int a = 5, b = 2;
    char buf[8], *p = buf;

    if ((((a)) += b) == 7 && a == 7) r += 6;
    if ((((a)) = 3) == 3) r += 6;
    ((a))++;
    if (((a))-- == 4 && a == 3) r += 6;
    if ((((p)) += 2) == buf + 2) r += 6;
    if (one((a, b)) == 2) r += 6;
    if (sum(3, 10, 20, 12) == 42L) r += 6;
    if (mixed(2, 100000L, 7) == 100007L) r += 6;
    return r;
}
