/* The type of ?: is the common type of its arms (K&R A.7.16, A.6.5): unsigned if
 * either is, whichever comes last; and an int with a char is an int. */
unsigned u = 0xC000;
int neg = -2;
char ch = 7;

int main()
{
	int bad = 0, one = 1, none = 0;
	unsigned long l;
	long s;

	l = one ? 0xC000 : 0x6000;		/* the unsigned arm first, and run */
	if (l != 0xC000L) bad |= 1;
	l = none ? 0x6000 : u;
	if (l != 0xC000L) bad |= 2;
	l = one ? u : 5;
	if (l != 0xC000L) bad |= 4;
	s = one ? neg : 3;			/* both signed */
	if (s != -2L) bad |= 8;
	s = one ? neg : ch;			/* an int and a char */
	if (s != -2L) bad |= 16;
	s = none ? neg : ch;
	if (s != 7L) bad |= 32;
	if ((one ? neg : u) < 5) bad |= 64;	/* neg became unsigned */
	l = (unsigned long)0x12 << 16 | (one ? 0xC000 : 0x6000);
	if (l != 0x12C000L) bad |= 128;
	return bad ? bad : 255;
}
