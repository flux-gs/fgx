/* A pointer comparison reads a register-held local and a global where they
 * live instead of copying each into a far-pointer register first (the
 * peephole's img and global alias patterns, on emit_ptr_cmp_branch's note
 * that both registers are free).  The four relational operators with the
 * operands as local and global in either order, global against global, the
 * order decided by the bank alone, the high byte above a global's bank
 * holding junk, a loop bounded by a global as sed's gline is, and operands
 * the rewrite has to leave alone: a global stored to between its load and the
 * comparison, and a register that is read again afterwards.  Returns 42; any
 * other value names the check that failed.  K&R A.7.9: "Pointers to objects of
 * the same type (ignoring any qualifiers) may be compared; the result depends
 * on the relative locations in the address space of the pointed-to objects." */
char buf[16];
char *gp, *gq;
char *gend;
struct { char *p; char pad; } junk;

#define LT 3	/* <, <= */
#define EQ 10	/* <=, >= */
#define GT 12	/* >, >= */

int lg(a)
char *a;
{
	register char *p;
	int r;
	p = a;
	r = 0;
	if (p < gq)  r |= 1;
	if (p <= gq) r |= 2;
	if (p > gq)  r |= 4;
	if (p >= gq) r |= 8;
	return r;
}

int gl(b)
char *b;
{
	register char *q;
	int r;
	q = b;
	r = 0;
	if (gp < q)  r |= 1;
	if (gp <= q) r |= 2;
	if (gp > q)  r |= 4;
	if (gp >= q) r |= 8;
	return r;
}

int gg()
{
	int r;
	r = 0;
	if (gp < gq)  r |= 1;
	if (gp <= gq) r |= 2;
	if (gp > gq)  r |= 4;
	if (gp >= gq) r |= 8;
	return r;
}

int ll(a, b)
char *a, *b;
{
	register char *p, *q;
	int r;
	p = a;
	q = b;
	r = 0;
	if (p < q)  r |= 1;
	if (p <= q) r |= 2;
	if (p > q)  r |= 4;
	if (p >= q) r |= 8;
	return r;
}

/* sed's gline: one comparison against a global for every byte moved */
int fill(c)
int c;
{
	register char *p;
	int n;
	n = 0;
	for (p = buf; p < gend; p++) {
		*p = c;
		n++;
	}
	return n;
}

char *bump()
{
	gq = &buf[9];
	return &buf[4];
}

char *drop()
{
	gq = &buf[0];
	return &buf[4];
}

/* the comparison's value, and the pointer used again after it */
int after(a)
char *a;
{
	register char *p;
	p = a;
	if (p < gend)
		return *p;
	return -1;
}

int main()
{
	gp = &buf[2];
	gq = &buf[5];
	if (lg(&buf[1]) != LT) return 1;
	if (lg(&buf[5]) != EQ) return 2;
	if (lg(&buf[7]) != GT) return 3;
	if (gl(&buf[3]) != LT) return 4;
	if (gl(&buf[2]) != EQ) return 5;
	if (gl(&buf[0]) != GT) return 6;
	if (gg() != LT) return 7;
	gp = &buf[5];
	if (gg() != EQ) return 8;
	gp = &buf[6];
	if (gg() != GT) return 9;
	if (ll(&buf[1], &buf[2]) != LT) return 10;
	if (ll(&buf[2], &buf[2]) != EQ) return 11;
	if (ll(&buf[3], &buf[2]) != GT) return 12;

	/* the bank decides, against the offsets */
	gq = (char *)0x00090003L;
	if (lg((char *)0x0008FF00L) != LT) return 13;
	gq = (char *)0x0008FF00L;
	if (lg((char *)0x00090003L) != GT) return 14;
	gp = (char *)0x00090003L;
	if (gl((char *)0x0008FF00L) != GT) return 15;
	gp = (char *)0x0008FF00L;
	gq = (char *)0x00090003L;
	if (gg() != LT) return 16;
	if (ll((char *)0x00090003L, (char *)0x0008FF00L) != GT) return 17;

	/* the byte above a global's bank is not part of the pointer */
	junk.p = &buf[5];
	junk.pad = 0x7F;
	gq = &buf[5];
	((char *)&gq)[3] = 0x55;
	if (lg(&buf[5]) != EQ) return 18;
	if (lg(&buf[6]) != GT) return 19;
	gp = &buf[4];
	((char *)&gp)[3] = 0x66;
	if (gg() != LT) return 20;

	gend = &buf[11];
	if (fill('x') != 11) return 21;
	if (buf[10] != 'x' || buf[11] != 0) return 22;
	gend = &buf[0];
	if (fill('y') != 0) return 23;

	/* a call between the load of one operand and the comparison stores to
	 * the global the other is; either order of evaluation gives a true */
	gq = &buf[8];
	if (!(bump() < gq)) return 24;
	gq = &buf[8];
	if (!(gq > bump())) return 25;

	/* fcc evaluates the left operand first, so the global's value is taken
	 * before the call stores to it, and that is the value compared */
	gq = &buf[8];
	if (!(gq > drop())) return 28;

	gend = &buf[11];
	if (after(&buf[3]) != 'x') return 26;
	if (after(&buf[12]) != -1) return 27;
	return 42;
}
