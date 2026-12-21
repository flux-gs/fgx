/* An unsigned char promotes to int (C99 6.3.1.1p2), so arithmetic on it is
 * signed: `m < 2 + flag * 4' with m = -2 is true.  OpenTyrian's free-flying
 * sidekick (mainint.c) never turned round on FGX because this compared
 * unsigned.  Returns 42. */
unsigned char flag = 0;
int m = -2;
volatile unsigned char vf = 1;

int main(void)
{
	unsigned char u = 3;
	if (!(m < 2 + flag * 4)) return 1;
	if (!(m < flag * 4)) return 2;
	if (!(m < flag + 2)) return 3;
	if (!(m < (int)flag)) return 4;
	if (!(m < flag)) return 5;
	if (!(-1 < u * 1)) return 6;
	if ((flag - 1) / 2 != 0) return 7;        /* -1 / 2 == 0, not 32767 */
	if (((flag - 1) >> 1) != -1) return 8;    /* arithmetic shift of a negative int */
	if (!(m < vf * 4 + 2)) return 9;
	if (flag * 4 - 8 >= 0) return 10;
	return 42;
}
