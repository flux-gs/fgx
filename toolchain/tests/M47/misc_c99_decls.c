/* Declarations and operands C99 allows that fcc refused: an enum and a
 * typedef in a block (the same typedef name in two functions), an assignment
 * as a conditional's middle operand, and a sized first dimension on a 2-D
 * array parameter (`int d[4][3]', the same as `int d[][3]').  Exit 42. */
int f1(void)
{
	enum { SHP_NUM = 12 };
	typedef enum { A = 0, B } M;
	M m = B;
	return SHP_NUM + m;		/* 13 */
}

int f2(void)
{
	typedef enum { X = 5 } M;
	M m = X;
	return m;			/* 5 */
}

char buf[4];
char *g;

char *pick(int c)
{
	return c ? g = buf + 1 : buf;
}

int sum2(int d[4][3], int n)
{
	int s = 0, i;
	for (i = 0; i < n; i++)
		s += d[i][2];
	return s;
}

int grid[4][3] = { { 0, 0, 1 }, { 0, 0, 2 }, { 0, 0, 3 }, { 0, 0, 4 } };

int main()
{
	int ok = 0;

	if (f1() == 13) ok += 8;
	if (f2() == 5) ok += 8;
	if (pick(1) == buf + 1 && g == buf + 1) ok += 8;
	g = 0;
	if (pick(0) == buf && g == 0) ok += 8;
	if (sum2(grid, 4) == 10) ok += 10;
	return ok;
}
