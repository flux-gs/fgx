/* H1: qsort(3) (shellsort in the pile) — int array via cmp fn, then a
 * struct array sorted by a field (the ls port's afile pattern), then a
 * reverse cmp.  cmp signatures are const-void* so the HOST oracle's own
 * qsort prototype accepts them (fcc skips const).  Then the sizes the small
 * cases never reach: 200 scrambled ints, which every gap of the sequence up
 * to 132 works on; 30 records of 70 bytes, too large to lift out whole and
 * so exchanged piecewise, each checked to have arrived intact; and arrays
 * that arrive sorted, reversed and all equal.  6 * 14 = 84. */
#include <stdlib.h>

struct rec { int key; int tag; };

int icmp(const void *a, const void *b)
{
    return *(const int *)a - *(const int *)b;
}

int rcmp(const void *a, const void *b)
{
    return *(const int *)b - *(const int *)a;
}

int scmp(const void *a, const void *b)
{
    return ((const struct rec *)a)->key - ((const struct rec *)b)->key;
}

int iv[7];
struct rec rv[4];

struct big { int key; char pad[68]; };

int bcmp_(const void *a, const void *b)
{
    return ((const struct big *)a)->key - ((const struct big *)b)->key;
}

int lv[200];
struct big bv[30];

int main(void)
{
    int r = 0, i, ok;

    iv[0] = 9; iv[1] = 1; iv[2] = 8; iv[3] = 0;
    iv[4] = 5; iv[5] = 3; iv[6] = 7;
    qsort(iv, 7, sizeof(int), icmp);
    ok = 1;
    for (i = 1; i < 7; i++)
        if (iv[i - 1] > iv[i]) ok = 0;
    if (ok && iv[0] == 0 && iv[6] == 9) r += 14;

    rv[0].key = 3; rv[0].tag = 30;
    rv[1].key = 1; rv[1].tag = 10;
    rv[2].key = 2; rv[2].tag = 20;
    rv[3].key = 0; rv[3].tag = 0;
    qsort(rv, 4, sizeof(struct rec), scmp);
    if (rv[0].tag == 0 && rv[1].tag == 10 &&
        rv[2].tag == 20 && rv[3].tag == 30) r += 14;

    qsort(iv, 7, sizeof(int), rcmp);
    if (iv[0] == 9 && iv[6] == 0) r += 14;

    {
        unsigned seed = 12345;
        long before = 0, after = 0;
        for (i = 0; i < 200; i++) {
            seed = seed * 25173 + 13849;
            lv[i] = (int)((seed >> 4) & 1023);
            before += lv[i];
        }
        qsort(lv, 200, sizeof(int), icmp);
        ok = 1;
        for (i = 0; i < 200; i++) {
            after += lv[i];
            if (i > 0 && lv[i - 1] > lv[i]) ok = 0;
        }
        if (ok && before == after) r += 14;
    }

    {
        int j;
        for (i = 0; i < 30; i++) {
            bv[i].key = (i * 7) % 30;
            for (j = 0; j < 68; j++)
                bv[i].pad[j] = (char)(bv[i].key + j);
        }
        qsort(bv, 30, sizeof(struct big), bcmp_);
        ok = 1;
        for (i = 0; i < 30; i++) {
            if (bv[i].key != i) ok = 0;
            for (j = 0; j < 68; j++)
                if (bv[i].pad[j] != (char)(i + j)) ok = 0;
        }
        if (ok) r += 14;
    }

    ok = 1;
    for (i = 0; i < 200; i++) lv[i] = i;
    qsort(lv, 200, sizeof(int), icmp);
    for (i = 0; i < 200; i++) if (lv[i] != i) ok = 0;
    for (i = 0; i < 200; i++) lv[i] = 199 - i;
    qsort(lv, 200, sizeof(int), icmp);
    for (i = 0; i < 200; i++) if (lv[i] != i) ok = 0;
    for (i = 0; i < 200; i++) lv[i] = 5;
    qsort(lv, 200, sizeof(int), icmp);
    for (i = 0; i < 200; i++) if (lv[i] != 5) ok = 0;
    if (ok) r += 14;

    return r;
}
