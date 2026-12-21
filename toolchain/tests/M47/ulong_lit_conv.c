/* An unsigned long literal converts and operates as unsigned: (float) of
 * 0xffffffffUL was -1.0 (the signed _fcc_ltof), which made OpenTyrian's
 * mt_rand_1() -- u / (float)MT_RAND_MAX -- negative.  Returns 42. */
int main(void)
{
    float f = (float)0xffffffffUL;
    float g = (float)0x80000000UL + 1.0f;
    double d = (double)0xffffffffUL;
    unsigned long u = 0xfcaf6c87UL;
    float r = (float)u / (float)0xffffffffUL;
    int bad = 0;

    if (!(f > 4.0e9f)) bad |= 1;
    if (!(g > 2.0e9f)) bad |= 2;
    if (!(d > 4.0e9)) bad |= 4;
    if (!(r > 0.98f && r < 0.99f)) bad |= 8;
    if (0xffffffffUL / 2 != 0x7fffffffUL) bad |= 16;
    if (!(0xffffffffUL > 1UL)) bad |= 32;
    if ((0x80000000UL >> 31) != 1UL) bad |= 64;
    return bad ? bad : 42;
}
