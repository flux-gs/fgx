/* calloc_big.c -- calloc whose product does not fit 16 signed bits.  The
 * product was taken as int * int: calloc(64000, 1) asked malloc for -1536,
 * widened to 0xFFFFFA00, and returned NULL (OpenTyrian's picture decode then
 * wrote over bank 0).  A block past 64 KB must come back zeroed in every
 * bank it spans.  Returns 42 on success. */
#include <stdlib.h>
#include <string.h>

int main(void)
{
    char *a, *b;
    unsigned long i;

    a = malloc(64000UL);                /* leave nonzero junk behind */
    if (a == NULL) return 1;
    memset(a, 0x5A, 64000U);
    free(a);

    a = calloc(64000U, 1U);
    if (a == NULL) return 2;
    if (a[0] || a[32767] || a[32768] || a[63999]) return 3;

    b = calloc(2U, 50000U);             /* 100000 bytes: two banks */
    if (b == NULL) return 4;
    for (i = 0; i < 100000UL; i += 997UL)
        if (b[i]) return 5;
    if (b[65535UL] || b[65536UL] || b[99999UL]) return 6;

    a[63999] = 7;
    b[99999UL] = 9;
    if (a[63999] + b[99999UL] != 16) return 7;
    return 42;
}
