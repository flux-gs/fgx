/* A struct member list of a function-pointer typedef, a two-dimensional
 * char* table with a short row (its missing element a null pointer), and a
 * three-dimensional array decaying at either depth (K&R A.7.1).  OpenTyrian's
 * video_scale.h `ScalerFunction scaler16, scaler32;', config_file.c
 * `bool_values[][2]' and helptext.c `menuInt[i][j]'.  Exit 42. */
typedef int (*SF)(int);
struct S { int w; SF a, b; int h; } sc;
static const char *const bv[][2] = { { "0", "1" }, { "no", "yes" }, { "x" } };
char mi[4][3][6];
int lc[3][4][5];

int twice(int x) { return 2 * x; }
int thrice(int x) { return 3 * x; }

int copy(char *d, const char *s)
{
	int n = 0;
	while ((*d++ = *s++) != 0)
		n++;
	return n;
}

int main()
{
	int ok = 0;
	char *p;
	int *q;

	sc.a = twice;
	sc.b = thrice;
	sc.h = 9;
	if (sc.a(4) == 8 && sc.b(4) == 12 && sc.h == 9 && sc.w == 0) ok += 8;
	if (bv[1][1][0] == 'y' && bv[0][0][0] == '0' && bv[2][0][0] == 'x' &&
	    bv[2][1] == 0) ok += 8;
	if (copy(mi[2][1], "abc") == 3 && mi[2][1][2] == 'c' &&
	    &mi[2][1][0] == &mi[0][0][0] + 2 * 18 + 1 * 6) ok += 8;
	p = mi[3][0];
	p[5] = 'z';
	if (mi[3][0][5] == 'z') ok += 6;
	q = lc[1][2];
	q[3] = 77;
	if (lc[1][2][3] == 77 && q == &lc[1][2][0]) ok += 6;
	if ((char *)lc[2] == (char *)&lc[2][0][0]) ok += 6;
	return ok;
}
