/* A pointer to an array, `T (*p)[N]'.  K&R A.8.6: the parentheses "may
 * change the binding of complex declarators", so A.8.6.1's pointer is to
 * A.8.6.2's array: `p + 1' is N elements on, `sizeof *p' is N elements, and
 * `p[i]' is the i-th row, which A.7.1 makes a pointer to its first element
 * for `p[i][j]'.  Rows of char, of pointers and of int; file-scope and local
 * pointers; the cast; a row used as a pointer; and stepping the pointer.
 * Seven checks at 6. */
typedef unsigned char Findex;

static Findex (*x_tab)[8];
static char *(*x_atab)[8];
static int (*ip)[4];

Findex ftab[3][8];
char *atab[2][8];
int itab[3][4];
char s1[] = "one";

int main(void)
{
    int r = 0;
    int (*lp)[4];
    int *rp;
    char *cp;

    x_tab = (Findex (*)[8]) ftab;
    x_atab = (char *(*)[8]) atab;
    ip = (int (*)[4]) itab;

    x_tab[2][5] = 9;
    x_tab[0][7] = 1;
    if (ftab[2][5] == 9 && ftab[0][7] == 1 && x_tab[2][5] == 9) r += 6;
    if (sizeof(*x_tab) == 8 && sizeof(*x_atab) == 32 && sizeof(*ip) == 8)
        r += 6;
    x_atab[1][3] = s1;
    cp = x_atab[1][3];
    if (atab[1][3] == s1 && cp[1] == 'n' && x_atab[0][3] == 0)
        r += 6;
    itab[1][3] = 10;
    ip[2][1] = 1234;
    ip[1][3] += 5;
    if (itab[2][1] == 1234 && itab[1][3] == 15) r += 6;
    ip++;
    lp = ip;
    lp[0][0] = 7;
    if (ip[1][1] == 1234 && itab[1][0] == 7) r += 6;
    ip--;
    rp = ip[1];
    if (rp[3] == 15 && rp == &itab[1][0]) r += 6;
    x_tab[1][2]++;
    x_tab[1][2]++;
    if (ftab[1][2] == 2 && x_tab == (Findex (*)[8]) ftab && x_tab != 0)
        r += 6;
    return r;
}
