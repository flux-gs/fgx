/* A function's value can be called wherever it ends up.  K&R A.7.3.2: "A
 * function call is a postfix expression, called the function designator,
 * followed by parentheses containing a possibly empty, comma-separated list
 * of assignment expressions", and A.7.1 has made a function name a pointer
 * to the function by then.  So a parenthesized name and a conditional
 * between two names are callable, as a conditional between two function
 * pointers already was.
 * Seven checks at 6. */
static int twice(int n) { return n + n; }
static int neg(int n) { return -n; }
static long big(long a, int b) { return a + b; }
static long small(long a, int b) { return a - b; }

int sel = 1;

int main(void)
{
    int r = 0;
    int (*fp)(int);

    if ((sel ? twice : neg)(4) == 8) r += 6;
    if ((!sel ? twice : neg)(4) == -4) r += 6;
    if ((twice)(5) == 10) r += 6;
    if ((*(sel ? twice : neg))(6) == 12) r += 6;
    if ((sel ? big : small)(100000L, 7) == 100007L &&
        (!sel ? big : small)(100000L, 7) == 99993L) r += 6;
    fp = sel ? twice : neg;
    if (fp(3) == 6 && fp == twice) r += 6;
    if ((sel ? fp : neg)(2) == 4 && (sel ? neg : fp)(2) == -2) r += 6;
    return r;
}
