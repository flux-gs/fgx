/* memcmp(3) orders by the first byte that differs, as unsigned chars, whether that
 * byte is the low or the high of a pair or the odd one at the end; and no byte past
 * the count has a say. */
int memcmp();

char a[9], b[9];

int main()
{
	int i, n, bad = 0;

	for (i = 0; i < 9; i++)
		a[i] = b[i] = i;
	for (n = 0; n < 9; n++)
		for (i = 0; i < 9; i++) {
			a[i] = 0x7F;			/* less, though what */
			b[i] = 0x80;
			if (i < 8) {
				a[i + 1] = 0xFF;	/* follows is more */
				b[i + 1] = 0;
			}
			if (i < n ? memcmp(a, b, n) >= 0 || memcmp(b, a, n) <= 0 : memcmp(a, b, n) != 0)
				bad++;
			a[i] = b[i] = i;
			if (i < 8)
				a[i + 1] = b[i + 1] = i + 1;
		}
	return bad ? bad : 42;
}
