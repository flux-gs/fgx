/* Two silent miscompiles.  (1) An array member reached through an arrow and
 * a subscript, `p->shapes[i].sh', was LOADED as a scalar (its first word)
 * instead of decaying to its address (K&R A.7.1).  (2) sizeof was a SIGNED
 * int, so a size of 32 KB or more sign-extended when it met a long or a
 * size_t -- malloc(sizeof big) asked for 0xFFFF8000 bytes.  K&R A.7.4.8:
 * the result is unsigned.  Exit 42. */
typedef unsigned char Sh[16];
struct M { int a; struct { int k; Sh sh; } shapes[8]; } m, *p;
char big[40000];

int main()
{
	int ok = 0;
	unsigned char *s;
	long n;

	p = &m;
	s = p->shapes[3].sh;
	s[2] = 9;
	if (m.shapes[3].sh[2] == 9 && s == &m.shapes[3].sh[0]) ok += 10;
	if (p->shapes[3].sh + 2 == &m.shapes[3].sh[2]) ok += 10;
	n = sizeof big;
	if (n == 40000L) ok += 11;
	n = sizeof(big) + 0L;
	if (n > 0 && n == 40000L) ok += 11;
	return ok;
}
