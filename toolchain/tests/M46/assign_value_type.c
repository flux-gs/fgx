/* The value of an assignment has its left operand's type, signedness
 * included, and so has an element of an unsigned long array or pointer.  K&R A.7.17:
 * "The type of an assignment expression is that of its left operand, and
 * the value is the value stored in the left operand after the assignment
 * has taken place."  Each store below puts a value with its top bit set
 * into an unsigned object and compares the assignment with 1: unsigned, it
 * is not less.  The signed twins must still be less.  Returns 42; any other
 * value names the check that failed. */
struct s { unsigned long len; unsigned w; long sl; int si; };
unsigned long ula[4];
unsigned ua[4];
long sla[4];
struct s gs;

int f(p, m) struct s *p; unsigned long m; { if ((p->len = m) < 1) return 1; return 0; }
int g(p, m) struct s *p; unsigned m; { if ((p->w = m) < 1) return 1; return 0; }
int h(i, m) int i; unsigned long m; { if ((ula[i] = m) < 1) return 1; return 0; }
int k(p, m) struct s *p; long m; { if ((p->sl = m) < 1) return 1; return 0; }
int d(m) unsigned m; { if ((gs.w = m) < 1) return 1; return 0; }
int e(p, m) unsigned *p; unsigned m; { if ((*p = m) < 1) return 1; return 0; }
int a(i, m) int i; unsigned m; { if ((ua[i] = m) < 1) return 1; return 0; }
int si(p, m) struct s *p; int m; { if ((p->si = m) < 1) return 1; return 0; }
int rd(i) int i; { if (ula[i] < 1) return 1; return 0; }	/* a read, same path */
int rs(i) int i; { if (sla[i] < 1) return 1; return 0; }
int rp(p, i) unsigned long *p; int i; { if (p[i] < 1) return 1; return 0; }
int rl(i) int i;
{
	unsigned long loc[3];
	loc[0] = (unsigned long)0;
	loc[1] = (unsigned long)0x80000001L;
	if (loc[i] < 1) return 1;
	return 0;
}

int main()
{
	struct s x;
	unsigned u;

	if (f(&x, (unsigned long)0x80000000L) != 0) return 1;
	if (f(&x, (unsigned long)0) != 1) return 2;
	if (g(&x, (unsigned)0x8000) != 0) return 3;
	if (h(1, (unsigned long)0xFFFFFFFFL) != 0) return 4;
	if (k(&x, -5L) != 1) return 5;
	if (d((unsigned)0xFFFF) != 0) return 6;
	if (e(&u, (unsigned)0x8000) != 0) return 7;
	if (a(2, (unsigned)0x9000) != 0) return 8;
	if (si(&x, -3) != 1) return 9;
	ula[3] = (unsigned long)0xC0000000L;
	if (rd(3) != 0) return 10;
	sla[3] = -1L;
	if (rs(3) != 1) return 11;
	if (rp(ula, 3) != 0) return 13;
	if (rl(1) != 0) return 14;
	if (rl(0) != 1) return 15;
	if (x.len != 0L || u != 0x8000 || ula[1] != (unsigned long)0xFFFFFFFFL) return 12;
	return 42;
}
