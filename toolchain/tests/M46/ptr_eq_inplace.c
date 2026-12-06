/* An equality comparison of two pointers reads a register-held local and a
 * global where they live, and a comparison with a constant 0 is the pointer's
 * truth test.  K&R A.7.10: "a pointer may be compared to a constant integral
 * expression with value 0, or to a pointer to void"; A.6.6: the constant
 * "produces a null pointer that is equal to another null pointer of the same
 * type, but unequal to any pointer to a function or object."  The cases are
 * the ones half a comparison gets wrong: pointers that differ only in the
 * bank, one whose offset is 0 in a bank that is not, and a local that is
 * used again after the comparison.  Returns 42; any other value names the
 * check that failed. */
char buf[8];
char *gp, *gq;

int eq(p, q)
register char *p, *q;
{
	int r;
	r = 0;
	if (p == q) r |= 1;
	if (p != q) r |= 2;
	if (p == gq) r |= 4;
	if (gp != gq) r |= 8;
	if (gp == q) r |= 16;
	return r;
}

int nul(p)
register char *p;
{
	int r;
	r = 0;
	if (p == 0) r |= 1;
	if (p != 0) r |= 2;
	if (0 == p) r |= 4;
	if ((char *)0 != p) r |= 8;
	if (gp == 0) r |= 16;
	if (gp != (char *)0) r |= 32;
	if (!p) r |= 64;
	return r;
}

int walk(p, e)
register char *p, *e;
{
	int n;
	n = 0;
	while (p != e) {
		p++;
		n++;
	}
	return n;
}

int scan()
{
	int n;
	n = 0;
	for (gp = buf; gp != gq; gp++)
		n++;
	return n;
}

/* A local set from a global, compared, then used: the register that carried
 * it into the comparison still holds it for the use.  The eight pointers
 * ahead of it keep it in the frame. */
int held(a, b)
register char *a, *b;
{
	register char *c, *d, *e, *f, *g, *h, *i, *j;
	char *vp;

	c = d = e = f = g = h = i = j = a;
	while (a != b) { a++; c++; d++; e++; f++; g++; h++; i++; j++; }
	while (c != j) { c++; d++; e++; f++; g++; h++; i++; }
	vp = gp;
	if (vp == 0)
		return -1;
	return *vp;
}

int held_rel(a, b)
register char *a, *b;
{
	register char *c, *d, *e, *f, *g, *h, *i, *j;
	char *vp;

	c = d = e = f = g = h = i = j = a;
	while (a != b) { a++; c++; d++; e++; f++; g++; h++; i++; j++; }
	while (c != j) { c++; d++; e++; f++; g++; h++; i++; }
	vp = gp;
	if (vp >= gq)
		return -1;
	return *vp;
}

int main()
{
	gp = &buf[1];
	gq = &buf[1];
	if (eq(&buf[1], &buf[1]) != 1 + 4 + 16) return 1;
	if (eq(&buf[1], &buf[2]) != 2 + 4) return 2;
	gq = &buf[3];
	if (eq(&buf[3], &buf[3]) != 1 + 4 + 8) return 3;
	gp = (char *)0x00090010L;
	gq = (char *)0x00080010L;
	if (eq((char *)0x00090010L, (char *)0x00080010L) != 2 + 8) return 4;
	if (eq((char *)0x00080010L, (char *)0x00090010L) != 2 + 4 + 8 + 16) return 5;
	if (eq(gp, gp) != 1 + 8 + 16) return 6;
	gp = (char *)0;
	if (nul((char *)0) != 1 + 4 + 16 + 64) return 7;
	if (nul(&buf[0]) != 2 + 8 + 16) return 8;
	gp = (char *)0x00090000L;
	if (nul((char *)0x00090000L) != 2 + 8 + 32) return 9;
	if (nul((char *)0x00000001L) != 2 + 8 + 32) return 10;
	if (walk(&buf[0], &buf[5]) != 5) return 11;
	if (walk(&buf[5], &buf[5]) != 0) return 12;
	gq = &buf[6];
	if (scan() != 6) return 13;
	buf[2] = 7;
	gp = &buf[2];
	gq = &buf[6];
	if (held(buf, &buf[1]) != 7) return 14;
	if (held_rel(buf, &buf[1]) != 7) return 15;
	gp = (char *)0;
	if (held(buf, &buf[1]) != -1) return 16;
	gp = &buf[6];
	if (held_rel(buf, &buf[1]) != -1) return 17;
	return 42;
}
