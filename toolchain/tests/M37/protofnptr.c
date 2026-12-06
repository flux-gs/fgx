/* A prototype parameter that is a function-pointer typedef needs no name.
 * K&R A.8.6.3: "parameter-declaration: declaration-specifiers declarator /
 * declaration-specifiers abstract-declarator(opt)", so the typedef name alone
 * declares the parameter, in any position and before an ellipsis.
 * Seven checks at 6. */
typedef int (*handler_t)(int);
struct trap { int signal; handler_t cur; };

int setsig(struct trap *, handler_t, int);
int first(handler_t, int);
int last(int, handler_t);
int only(handler_t);

static int twice(int n) { return n + n; }
static int neg(int n) { return -n; }

int setsig(struct trap *p, handler_t f, int flags)
{
    p->cur = f;
    return (*f)(p->signal) + flags;
}
int first(handler_t f, int n) { return (*f)(n); }
int last(int n, handler_t f) { return (*f)(n) + 1; }
int only(handler_t f) { return (*f)(21); }

int main(void)
{
    int r = 0;
    struct trap t;

    t.signal = 5;
    if (setsig(&t, twice, 3) == 13) r += 6;
    if (t.cur == twice) r += 6;
    if ((*t.cur)(4) == 8) r += 6;
    if (first(neg, 9) == -9) r += 6;
    if (last(7, twice) == 15) r += 6;
    if (only(twice) == 42) r += 6;
    if (setsig(&t, neg, 0) == -5 && t.cur == neg) r += 6;
    return r;
}
