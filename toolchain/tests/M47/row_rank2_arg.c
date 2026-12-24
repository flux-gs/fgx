/* row_rank2_arg.c -- an element of a RANK-2 row pointer passed as an
 * argument: `char (*t)[11][18]; f(t[6][i], sizeof t[6][i]);'.  OpenTyrian's
 * FGX build holds menuInt this way, and JE_loadHelpText's
 * readEncryptedString(&file, menuInt[6][i], ...) must receive
 * base + 6*198 + i*18 -- the far pointer's bank included.  Returns 42. */
#include <stdlib.h>

char (*table)[11][18];
static char *seen[16];
static unsigned seen_size[16];
static int nseen;

static void take(char *dst, unsigned long size)
{
    seen[nseen] = dst;
    seen_size[nseen] = (unsigned)size;
    nseen++;
    dst[0] = 'A' + (char)nseen;
    dst[1] = '\0';
}

int main(void)
{
    int i;
    char *base;

    table = malloc(12UL * 198UL);
    if (table == NULL) return 1;
    base = (char *)table;
    for (i = 0; i < 4; ++i)
        take(table[6][i], sizeof table[6][i]);
    for (i = 0; i < 4; ++i) {
        if (seen[i] != base + 6 * 198 + i * 18) return 10 + i;
        if (seen_size[i] != 18) return 20 + i;
    }
    if (base[6 * 198 + 3 * 18] != 'A' + 4) return 30;
    take(table[1][2], sizeof table[1][2]);
    if (seen[4] != base + 198 + 36) return 31;
    return 42;
}
