/* A static local pointer whose initializer is the address of a static object, plus
 * or minus a constant.  K&R A.7.19: "Initializers must evaluate either to a
 * constant or to the address of a previously declared external or static object
 * plus or minus a constant."  The object is one of the file's, or an earlier
 * static of the same function.  Seven checks at 6. */
struct step { char what; int a; };

static struct step steps[] = { { 'w', 3 }, { 'm', 5 }, { 0, 0 } };
static int table[4] = { 10, 20, 30, 40 };
static struct { int x; char name[4]; } one = { 7, "abc" };

static int next(void)
{
    static struct step *s = steps;
    int a = s->a;

    if (s->what)
        s++;
    return a;
}

int main(void)
{
    static int *third = &table[2], *second = table + 1;
    static char *name = one.name, *cast = (char *)&one;
    static char buf[6] = "hello";
    static char *last = &buf[4];
    int r = 0;

    if (next() == 3 && next() == 5 && next() == 0) r += 6;
    if (*third == 30) r += 6;
    if (*second == 20) r += 6;
    if (name[1] == 'b') r += 6;
    if (*(int *)cast == 7) r += 6;
    if (*last == 'o') r += 6;
    if (last - buf == 4) r += 6;
    return r;
}
