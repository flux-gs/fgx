/* A cast of 0 is a null pointer whatever qualifies the cast's type.  K&R
 * A.6.6: "An integral constant expression with value 0, or such an expression
 * cast to type void *, may be converted, by a cast, by assignment, or by
 * comparison, to a pointer of any type."  An initializer item `(const char *)
 * 0' or `(unsigned char *) 0' is that null pointer, in an array of pointers
 * and in a structure, at file scope and in a static local.
 * Seven checks at 6. */
struct pair { char *a; char *b; };

static const char *const args[] = { "unalias", "-ta", (const char *) 0 };
char *mixed[] = { (unsigned char *) 0, "y", (const char *)0 };
struct pair pr = { "x", (const char *)0 };

static int count(const char *const *v)
{
    int n = 0;
    while (v[n] != 0)
        n++;
    return n;
}

int main(void)
{
    static const char *const local[] = { "a", "b", "c", (const char *) 0 };
    int r = 0;

    if (sizeof(args) == 12) r += 6;
    if (args[2] == 0 && args[1][1] == 't') r += 6;
    if (count(args) == 2) r += 6;
    if (mixed[0] == 0 && mixed[2] == 0 && mixed[1][0] == 'y') r += 6;
    if (pr.b == 0 && pr.a[0] == 'x') r += 6;
    if (count(local) == 3) r += 6;
    if (local[3] == 0 && local[2][0] == 'c') r += 6;
    return r;
}
