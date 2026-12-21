/* long_fold_const.c -- a long `*', `/' or `%' of two constants is folded.
 * OpenTyrian's SWAR8(x) is `(uint8_t)x * ((Swar8)~(Swar8)0 / 0xFF)', and with
 * a 32-bit Swar8 that division ran in _fcc_long_divu on every call.  The
 * values must still be right once folded, through a (uint8_t) cast too.
 * Returns 42. */
#include <stdint.h>

#define SWAR8(x) ((uint32_t)((uint8_t)(x) * (uint32_t)((uint32_t)~(uint32_t)0 / 0xFFU)))

volatile unsigned char seven = 7;

int main(void)
{
    uint32_t ones = (uint32_t)~(uint32_t)0 / 0xFFU;
    long big = 100000L * 3 / 7;
    long rem = 1000000L % 999;
    unsigned long sh = 0x12345678UL / 0x100UL;

    if (ones != 0x01010101UL) return 1;
    if (big != 42857L) return 2;
    if (rem != 1000000L % 999) return 3;
    if (rem != 1) return 4;
    if (sh != 0x123456UL) return 5;
    if (SWAR8(seven) != 0x07070707UL) return 6;
    if (SWAR8(0x80) != 0x80808080UL) return 7;
    if (SWAR8(0x17F) != 0x7F7F7F7FUL) return 8;      /* (uint8_t) keeps the low byte */
    if ((unsigned char)0x1FF * 2L != 0x1FEL) return 9;
    if ((char)'A' * 70000L != 4550000L) return 10;
    return 42;
}
