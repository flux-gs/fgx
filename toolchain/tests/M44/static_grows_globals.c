/* A static in a block adds a global while the function around it is half
 * parsed, and the table of globals may have to grow for it.  What is parsed
 * already points at globals, which have to stay where they are.  Whether an fcc
 * that moves them gives other code is the host allocator's affair, so it is
 * tests/grow that finds one.  Host clang agrees.  42. */
int a = 3, b = 7;
char c = 5;
long l = 70000;

int
f(n)
int n;
{
	int sum;

	sum = a + c + b + n;
	b = sum;
	c = b + a;
	{ static int s0 = 1; static long t0 = 2; s0 += n; t0 += s0; sum += t0 + b; }
	{ static char s1 = 3; s1 += c; l += s1; }
	{ static int *p = &a; sum += *p + l - 70000; }
	return sum + c - b;
}

int
main()
{
	if (f(1) != 64 || b != 16 || c != 19 || l != 70022)
		return 1;
	if (f(2) != 181 || l != 70087)
		return 2;
	return 42;
}
