/* C99 for-init declarations of every kind, not just int/char/long: a typedef
 * name, unsigned, short, a pointer, a struct pointer, two in one clause.  Each
 * name is scoped to its loop: the outer `i' and `n' come back unchanged, and
 * the next loop may declare the same name again.  Exit 42. */
typedef unsigned long size_t;
typedef unsigned char Uint8;
struct pt { int x, y; };
struct pt pts[3] = { { 1, 2 }, { 3, 4 }, { 5, 6 } };
char word[] = "fgx";

int main()
{
	int i = 100;
	int n = 7;
	int ok = 0;
	long sum = 0;

	for (size_t i = 0; i < 4; ++i)		/* 0+1+2+3 */
		sum += i;
	if (sum == 6) ok += 5;
	for (size_t i = 70000UL; i < 70002UL; ++i)	/* a typedef'd 32-bit counter */
		sum += 1;
	if (sum == 8) ok += 5;
	for (Uint8 b = 250; b != 2; ++b)	/* wraps at 8 bits */
		n++;
	if (n == 15) ok += 5;
	for (unsigned u = 0, v = 10; u < v; u += 5)
		ok += 1;			/* twice */
	for (short s = -3; s < 0; s++)
		ok += 1;			/* three times */
	for (char *p = word; *p; p++)
		ok += 1;			/* three times */
	{
		int t = 0;
		for (struct pt *q = pts; q < pts + 3; q++)
			t += q->y - q->x;	/* 1 each */
		if (t == 3) ok += 5;
	}
	if (i == 100) ok += 5;			/* outer i untouched */
	if (n == 15) ok += 9;
	return ok;			/* 5+5+5+2+3+3+5+5+9 = 42 */
}
