/* pp_intmax.c -- #if arithmetic is intmax_t/uintmax_t (C99 6.10.1p4).
 * fcc evaluated it in 32-bit-literal `long', so a 64-bit constant was
 * truncated and `4294967295UL >= 18446744073709551615ULL' held: OpenTyrian's
 * swar.h picked a uint64_t lane type on a 16-bit machine.  Each failed check
 * adds to `bad'.  Returns 42. */
int bad;

#if 4294967295UL >= 18446744073709551615ULL
int c1 = 1;
#else
int c1 = 0;
#endif
#if 18446744073709551615ULL > 4294967295UL
int c2 = 0;
#else
int c2 = 1;
#endif
#if 0xFFFFFFFFFFFFFFFF > 0           /* too big for intmax_t: unsigned */
int c3 = 0;
#else
int c3 = 1;
#endif
#if -1 < 0
int c4 = 0;
#else
int c4 = 1;
#endif
#if -1 < 0U                          /* unsigned contagion: -1 is UINTMAX_MAX */
int c5 = 1;
#else
int c5 = 0;
#endif
#if (0U - 1) > 0
int c6 = 0;
#else
int c6 = 1;
#endif
#if (-1 >> 1) != -1                  /* signed right shift keeps the sign */
int c7 = 1;
#else
int c7 = 0;
#endif
#if (1LL << 40) <= 4294967295
int c8 = 1;
#else
int c8 = 0;
#endif
#if 9223372036854775807 / -1 != -9223372036854775807
int c9 = 1;
#else
int c9 = 0;
#endif
#define BIG  18446744073709551615ULL
#define SMALL 4294967295UL
#if SMALL >= BIG
int c11 = 1;
#else
int c11 = 0;
#endif
#if (-9223372036854775807LL - 1) >= 0
int c12 = 1;
#else
int c12 = 0;
#endif

int main(void)
{
    bad = c1 + c2 + c3 + c4 + c5 + c6 + c7 + c8 + c9 + c11 + c12;
    return bad == 0 ? 42 : bad;
}
