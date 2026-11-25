/* A long or pointer comparison used as a condition is compared in line and
 * branches on the flags (emit_long_cmp_branch, emit_ptr_cmp_branch).  Each
 * of the six operators, signed and unsigned, with the cases a 32-bit
 * subtraction gets wrong when half of it is skipped: words that differ only
 * above or only below bit 16, the signed overflow at the ends of the range,
 * two pointers whose order is decided by the bank, and a comparison whose
 * operand holds another comparison.  Returns 42; any other value names the
 * check that failed.  K&R A.7.9: "Pointers to objects of the same type
 * (ignoring any qualifiers) may be compared; the result depends on the
 * relative locations in the address space of the pointed-to objects." */
char buf[8];

int lsel(a, b)
long a, b;
{
	int r;
	r = 0;
	if (a < b)  r |= 1;
	if (a <= b) r |= 2;
	if (a > b)  r |= 4;
	if (a >= b) r |= 8;
	if (a == b) r |= 16;
	if (a != b) r |= 32;
	return r;
}

int usel(a, b)
unsigned long a, b;
{
	int r;
	r = 0;
	if (a < b)  r |= 1;
	if (a <= b) r |= 2;
	if (a > b)  r |= 4;
	if (a >= b) r |= 8;
	if (a == b) r |= 16;
	if (a != b) r |= 32;
	return r;
}

int psel(a, b)
char *a, *b;
{
	int r;
	r = 0;
	if (a < b)  r |= 1;
	if (a <= b) r |= 2;
	if (a > b)  r |= 4;
	if (a >= b) r |= 8;
	if (a == b) r |= 16;
	if (a != b) r |= 32;
	return r;
}

int nest(a, b, c)
long a, b, c;
{
	if (a > (b > c ? b : c))
		return 1;
	return 0;
}

int walk(p, e)
char *p, *e;
{
	int n;
	n = 0;
	while (p < e) {
		p++;
		n++;
	}
	return n;
}

#define LT 35	/* <, <=, != */
#define EQ 26	/* <=, >=, == */
#define GT 44	/* >, >=, != */

int main()
{
	long big, small;
	int i;
	unsigned u;

	if (lsel(1L, 2L) != LT) return 1;
	if (lsel(2L, 1L) != GT) return 2;
	if (lsel(5L, 5L) != EQ) return 3;
	if (lsel(-1L, 1L) != LT) return 4;
	if (usel((unsigned long)-1L, (unsigned long)1L) != GT) return 5;
	if (lsel(0x10000L, 0xFFFFL) != GT) return 6;
	if (lsel(0xFFFFL, 0x10000L) != LT) return 7;
	if (lsel(0x10001L, 0x10002L) != LT) return 8;
	if (lsel(0x20000L, 0x10000L) != GT) return 9;
	big = 0x7FFFFFFFL;
	small = -big - 1L;
	if (lsel(big, small) != GT) return 10;
	if (lsel(small, big) != LT) return 11;
	if (usel((unsigned long)small, (unsigned long)big) != GT) return 12;
	if (lsel(small, small) != EQ) return 13;
	if (psel(&buf[1], &buf[2]) != LT) return 14;
	if (psel(&buf[2], &buf[2]) != EQ) return 15;
	if (psel(&buf[3], &buf[2]) != GT) return 16;
	if (psel((char *)0x00090003L, (char *)0x0008FF00L) != GT) return 17;
	if (psel((char *)0x0008FF00L, (char *)0x00090003L) != LT) return 18;
	if (nest(5L, 3L, 4L) != 1) return 19;
	if (nest(4L, 3L, 4L) != 0) return 20;
	if (nest(4L, 6L, 2L) != 0) return 21;
	if (walk(&buf[0], &buf[5]) != 5) return 22;
	if (walk(&buf[5], &buf[5]) != 0) return 23;
	big = 100000L;
	if (big > 100000L) return 24;
	if (!(big >= 100000L)) return 25;
	if (big < 99999L) return 26;
	if (big != 100000L) return 27;
	if (big == 34464L) return 28;		/* the low word alone */
	i = -1;
	small = 1L;
	if (!(i < small)) return 29;		/* the int widens signed */
	u = 65535;
	if (!(u > small)) return 30;		/* and the unsigned one does not */
	return 42;
}
