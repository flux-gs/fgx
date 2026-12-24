/* A comparison of long longs or long doubles where its 0 or 1 is used at once,
 * as an index or an operand: both answers, not only 1. */
char ca[2] = { 11, 22 };
int ia[2] = { 100, 200 };
struct p { int a, b, c; } sa[2];
long long p = 5, q = 7;
long double x = 1.5, y = 2.5;

int main(void)
{
	int i = -1;
	int base = 30;

	if (ca[p < i] != 11) return 1;
	if (ca[p < q] != 22) return 2;
	if (ca[p >= q] != 11) return 3;
	if (ca[p > q] != 11 || ca[q > p] != 22) return 4;
	if (ca[q <= p] != 11 || ca[p <= p] != 22) return 5;
	if (ia[p == q] != 100 || ia[p != q] != 200) return 6;
	if (base + (p < i) != 30) return 7;
	if (base + (p < q) != 31) return 8;
	sa[p < i].b = 3;
	sa[p < q].b = 4;
	if (sa[0].b != 3 || sa[1].b != 4) return 9;
	if (ca[x > y] != 11 || ca[x < y] != 22) return 10;
	if (ia[x >= y] != 100 || ia[x <= y] != 200) return 11;
	if (base + (x == y) != 30 || base + (x != y) != 31) return 12;
	return 42;
}
