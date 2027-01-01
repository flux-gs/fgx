/* Each block's static is an object of its own, and its name means it to the
 * end of that block and no further: K&R A.4.1, "Static objects may be local to
 * a block", and A.11.1, "any declaration of the identifier outside the block
 * is suspended until the end of the block".  Over an automatic, a parameter,
 * another static and a file-scope object, and `extern' back to the last; the
 * names of a function are not the file's after it.  Host clang agrees.  42. */
int s = 100;

int c1(k) int k; {
	int r;

	if (k) { static int v = 10; r = v++; }
	else { static int v = 20; r = v++; }
	return r;
}
int c2() { static int v = 1; int r; r = v; { static int v = 2; r = r * 10 + v; } return r * 10 + v; }
int c3() { int v; int r; v = 3; { static int v = 4; r = v; v = 9; } return r * 10 + v; }
int c4() { static int v = 5; int r; { int v; v = 6; r = v; } return r * 10 + v; }
int c5(v) int v; { int r; { static int v = 7; r = v; } return r * 10 + v; }
int c6() { int r; { static int s = 8; r = s; } return r * 10 + (s == 100); }
int c7() {
	int r;

	{ static long v = 70000; r = v == 70000; }
	{ static char v = 3; r = r * 10 + v; }
	{ static int v[2] = { 4, 5 }; r = r * 10 + v[1]; }
	return r;
}
int c8() { int s; int r; s = 2; { extern int s; r = s == 100; } return r * 10 + s; }
int c9() { static int s = 2; int r; { extern int s; r = s == 100; } return r * 10 + s; }
int c10() {
	int r, i;

	r = 0;
	for (i = 0; i < 3; i++) {
		static int v = 0;
		v++;
		{ static int v = 50; v += 2; r = v; }
		r = r * 10 + v;
	}
	return r;
}
int c11() {
	int v; int r;

	v = 1;
	{ static int v = 2; { int v; v = 3; r = v; } r = r * 10 + v; }
	return r * 10 + v;
}
int c12() { static char *p = (char *)&p; return *(char **)p == p; }

int c13() { static int w = 1; return w; }
int w = 50;
int c14() { return w; }
int c15() { char q[3]; q[0] = 1; return q[0] + sizeof q; }
int q = 7;
int nq = sizeof q;

int
main()
{
	if (c1(1) != 10 || c1(0) != 20 || c1(1) != 11 || c1(0) != 21) return 1;
	if (c2() != 121) return 2;
	if (c3() != 43 || c3() != 93) return 3;
	if (c4() != 65) return 4;
	if (c5(3) != 73) return 5;
	if (c6() != 81) return 6;
	if (c7() != 135) return 7;
	if (c8() != 12) return 8;
	if (c9() != 12) return 9;
	if (c10() != 563) return 10;
	if (c11() != 321) return 11;
	if (!c12()) return 12;
	if (c13() != 1 || c14() != 50) return 13;
	if (c15() != 4 || nq != sizeof(int)) return 15;
	return 42;
}
