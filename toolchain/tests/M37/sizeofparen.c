/* The operand of sizeof may itself begin with a parenthesis: a macro that
 * parenthesizes its argument writes `sizeof ((a)[0])'.  K&R A.7.2 makes a
 * parenthesized expression a primary expression with the type of what is
 * inside, and A.7.4.8 sizes an array operand as the whole array.
 * Seven checks at 6. */
struct rec { int a; long b; char c[3]; };
int tab[13];
char *names[7];
struct rec recs[5];
long lv;

#define N(a)	(sizeof (a) / sizeof ((a)[0]))

int main(void)
{
    int r = 0;
    struct rec *rp = recs;

    if (N(tab) == 13) r += 6;
    if (N(names) == 7 && N(recs) == 5) r += 6;
    if (sizeof ((tab)[0]) == 2 && sizeof ((names)[1]) == 4) r += 6;
    if (sizeof ((recs)[0]) == sizeof (struct rec)) r += 6;
    if (sizeof ((lv)) == 4 && sizeof ((tab)) == 26) r += 6;
    if (sizeof ((rp)->b) == 4 && sizeof ((*rp).c) == 3) r += 6;
    if (sizeof (((struct rec *) 0)->c) == 3) r += 6;
    return r;
}
