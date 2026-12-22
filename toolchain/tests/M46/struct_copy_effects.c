/* The subscripts of a structure assignment are evaluated once: K&R A.7.17,
 * "the value of the expression replaces that of the object". */
struct box { int l, t, r, b; };
struct box v[4] = { {1,2,3,4}, {5,6,7,8}, {9,10,11,12}, {13,14,15,16} };
int one(struct box *p, int i, int n)
{
	p[i--] = p[--n];
	return i * 10 + n;			/* 1, 4: 0 * 10 + 3 */
}
int main()
{
	struct box *p = v, a;
	int i = 2, n = 4, ok = 0;

	if (one(v, 1, 4) == 3 && v[1].l == 13 && v[1].b == 16) ok += 10;
	v[i--] = v[--n];
	if (i == 1 && n == 3 && v[2].r == 15) ok += 10;
	a = *p++;
	if (p == v + 1 && a.l == 1) ok += 10;
	*p++ = a;
	if (p == v + 2 && v[1].t == 2) ok += 10;
	a = v[n++];
	if (n == 4 && a.l == 13) ok += 2;
	return ok;
}
