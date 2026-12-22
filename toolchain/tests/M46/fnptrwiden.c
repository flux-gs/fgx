struct ops { int (*f)(char *p, unsigned long n, unsigned char *q); };
int got(char *p, unsigned long n, unsigned char *q) { return n == 7 && *q == 'q' && *p == 'p'; }
struct ops o = { got };
struct ops *op = &o;
int rnd(int n) { return n; }
int main()
{
	unsigned int len = 7; int ok = 0;
	if (op->f("p", len, (unsigned char *)"q")) ok += 20;
	if (o.f("p", len, (unsigned char *)"q")) ok += 2;
	if (got("p", len, (unsigned char *)"q")) ok += 10;
	if (rnd(7L) == 7) ok += 10;
	return ok;
}
