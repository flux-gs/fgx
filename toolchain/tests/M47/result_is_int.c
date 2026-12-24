/* The signedness of a result, seen when it is widened.  K&R A.7.9, of the
 * relational operators: "The type of the result is int"; A.7.10, A.7.14 and
 * A.7.15 say the same of ==, && and ||.  A.7.4.5 and A.7.4.6: the operand of
 * unary - and of ~ is promoted, and an unsigned char becomes an int (A.6.1). */
unsigned long ul = 1;
unsigned u = 1;
unsigned char uc = 200;
int one = 1;

int main(void)
{
	long l;

	l = -(ul == 1UL);		if (l != -1L) return 1;
	l = -(u < 2);			if (l != -1L) return 2;
	l = -(one && 4294967295UL);	if (l != -1L) return 3;
	l = -(u || ul);			if (l != -1L) return 4;
	l = -(ul >= u);			if (l != -1L) return 5;
	l = -uc;			if (l != -200L) return 6;
	l = ~uc;			if (l != -201L) return 7;
	l = -u;				if (l != 65535L) return 8;
	l = ~u;				if (l != 65534L) return 9;
	return 42;
}
