/* A long local element straddling the 255-byte n,S reach: its low word at
 * frame offset 255 and its high word at 257.  The store gated near/far on the
 * low word alone and emitted `STA 257,S', which does not assemble (65816 n,S
 * is 8-bit).  Each fN puts a long array at a different offset across the edge;
 * initialiser, element store, compound assignment and struct-of-long forms.
 * Exit 42. */
typedef unsigned long size_t;
static int touch(char *b, int n) { b[0] = 1; b[n - 1] = 2; return b[0] + b[n - 1]; }
static long f234(void)
{
	char buffer[234];
	int restart = 3;
	size_t sel[4] = { 0 };
	long l[3] = { 100000L, 2, 3 };
	struct { long a, b; } s = { 70000L, 5 };
	sel[1] = 65537UL;
	sel[2] = sel[1] + 1;
	l[1] += l[0];
	s.b++;
	return touch(buffer, 234) + restart + (long)(sel[2] - sel[1]) + sel[0]
	     + (l[1] - 100002L) + (s.a - 70000L) + s.b + (sel[1] == 65537UL);
}
static long f236(void)
{
	char buffer[236];
	int restart = 3;
	size_t sel[4] = { 0 };
	long l[3] = { 100000L, 2, 3 };
	struct { long a, b; } s = { 70000L, 5 };
	sel[1] = 65537UL;
	sel[2] = sel[1] + 1;
	l[1] += l[0];
	s.b++;
	return touch(buffer, 236) + restart + (long)(sel[2] - sel[1]) + sel[0]
	     + (l[1] - 100002L) + (s.a - 70000L) + s.b + (sel[1] == 65537UL);
}
static long f238(void)
{
	char buffer[238];
	int restart = 3;
	size_t sel[4] = { 0 };
	long l[3] = { 100000L, 2, 3 };
	struct { long a, b; } s = { 70000L, 5 };
	sel[1] = 65537UL;
	sel[2] = sel[1] + 1;
	l[1] += l[0];
	s.b++;
	return touch(buffer, 238) + restart + (long)(sel[2] - sel[1]) + sel[0]
	     + (l[1] - 100002L) + (s.a - 70000L) + s.b + (sel[1] == 65537UL);
}
static long f240(void)
{
	char buffer[240];
	int restart = 3;
	size_t sel[4] = { 0 };
	long l[3] = { 100000L, 2, 3 };
	struct { long a, b; } s = { 70000L, 5 };
	sel[1] = 65537UL;
	sel[2] = sel[1] + 1;
	l[1] += l[0];
	s.b++;
	return touch(buffer, 240) + restart + (long)(sel[2] - sel[1]) + sel[0]
	     + (l[1] - 100002L) + (s.a - 70000L) + s.b + (sel[1] == 65537UL);
}
static long f242(void)
{
	char buffer[242];
	int restart = 3;
	size_t sel[4] = { 0 };
	long l[3] = { 100000L, 2, 3 };
	struct { long a, b; } s = { 70000L, 5 };
	sel[1] = 65537UL;
	sel[2] = sel[1] + 1;
	l[1] += l[0];
	s.b++;
	return touch(buffer, 242) + restart + (long)(sel[2] - sel[1]) + sel[0]
	     + (l[1] - 100002L) + (s.a - 70000L) + s.b + (sel[1] == 65537UL);
}

int main(void)
{
	/* each: 3 + 3 + 1 + 0 + 0 + 0 + 6 + 1 = 14 */
	long t = f234() + f236() + f238() + f240() + f242();
	return t == 70 ? 42 : (int)t;
}
