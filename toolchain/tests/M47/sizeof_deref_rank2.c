/* sizeof_deref_rank2.c -- `sizeof *a' for a 2-D array is the size of a ROW.
 * C99 6.5.3.4: the operand's type is char[21] here, so 21; fcc answered 1
 * (char), and OpenTyrian's COUNTOF(x) = sizeof(x) / sizeof *(x) became the
 * byte count: JE_loadHelpText's `for (i < COUNTOF(inGameText))' ran 126 times
 * over a 6-row table and wrote strings across the data bank.  Returns 42. */
char a[6][21];
int  w[4][3];
char c3[2][3][5];

int main(void)
{
    if (sizeof *a != 21) return 1;
    if (sizeof(*a) != 21) return 2;
    if (sizeof a / sizeof *a != 6) return 3;
    if (sizeof a / sizeof *(a) != 6) return 4;
    if (sizeof a[0] != 21) return 5;
    if (sizeof *w != 6) return 6;
    if (sizeof w / sizeof *w != 4) return 7;
    if (sizeof **w != 2) return 8;
    if (sizeof *c3 != 15) return 9;
    if (sizeof **c3 != 5) return 10;
    if (sizeof ***c3 != 1) return 11;
    return 42;
}
