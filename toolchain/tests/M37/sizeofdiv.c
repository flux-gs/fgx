/* A `*', `/' or `%' of two constants is a constant, sizeof operands among
 * them (K&R A.7.19): the array-count idiom and a block size over an element
 * size are loop bounds, and were divided at run time on every pass.  The
 * counts come out right whether folded or not, so the fixture pins the
 * values; the listing shows no division routine called for them.  A negative
 * operand is left to the run-time routine and keeps its answer.
 * Seven checks at 6. */
struct rec { int a; long b; char c[3]; };
int tab[13];
char *names[7];
struct rec recs[5];

#define N(a)	(sizeof (a) / sizeof (a[0]))
#define BLK	1024

int main(void)
{
    int i, n = 0, r = 0;
    int m7 = -7;

    for (i = 0; i < N(tab); i++)
        n++;
    if (n == 13) r += 6;
    if (N(names) == 7 && N(recs) == 5) r += 6;
    if (BLK / sizeof (unsigned short) == 512) r += 6;
    if (sizeof (tab) % sizeof (long) == 2) r += 6;
    if (sizeof (tab) * 3 == 78) r += 6;
    if (-7 / 2 == -3 && -7 % 2 == -1 && m7 / 2 == -3) r += 6;
    if (100 / 7 == 14 && 100 % 7 == 2 && (BLK / 3) * 3 == 1023) r += 6;
    return r;
}
