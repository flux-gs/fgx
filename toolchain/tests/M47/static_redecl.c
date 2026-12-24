/* A function declared `static' and later defined without a storage class
 * keeps internal linkage (C99 6.2.2p5; OpenTyrian config.c does this with
 * decryptSaveData).  Callers before and after the definition, and a pointer
 * taken to it, must all reach the one definition. */
static int twice(int x);
static int (*fp)(int) = twice;

int before(int v) { return twice(v); }

int twice(int x)
{
    return x * 2;
}

static int thrice(int x);
extern int thrice(int x);          /* extern after static: still internal */
int thrice(int x) { return x * 3; }

int main(void)
{
    /* 2*5 + 2*4 + 3*6 + 2*3 = 10 + 8 + 18 + 6 = 42 */
    return before(5) + twice(4) + thrice(6) + fp(3);
}
