/* A structure assignment whose value is used, or that is one part of a larger
 * expression, with *p on the right: K&R A.7.17, the operands may be structures
 * "of the same type", and A.7.4.3, the type of *p is the structure's. */
struct box { int l, t, r, b; };
struct pair { struct box x, y; };
struct box cl, arr[3], *gp;
int way(int n) { return n < 3 ? cl.l : 0; }
struct box give(struct box *p) { return *p; }
int comma(struct box *d) { return (cl = *d, cl.r); }
int cond(struct box *d, int n) { return n ? (cl = *d, cl.b) : 7; }
int loop(struct box *d, int n)
{
	int k = 0;

	for (; cl = *d, n == 9 ? 0 : way(n); n++) {
		k++;
		cl.l = 0;
	}
	return k;
}
int local(struct box *d) { struct box x; return (x = *d, x.l + x.b); }
int chain(struct box *d) { cl = arr[0] = *d; return cl.t + arr[0].r; }
int member(struct pair *q, struct box *d) { return (q->y = *d, q->y.t); }
int through(struct box *e, struct box *d) { return (*e = *d, e->b); }
int global(void) { return (arr[2] = *gp, arr[2].r); }
int step(struct box *d) { return (cl = *d++, d->l + cl.l); }
int sum(struct box b) { return b.l + b.b; }
int arg(struct box *d) { int n = sum(*d++); return n * 10 + d->l; }
int main()
{
	struct box v[2], w;
	struct pair q;
	int ok = 0;

	v[0].l = 1; v[0].t = 2; v[0].r = 3; v[0].b = 4;
	v[1].l = 5; v[1].t = 6; v[1].r = 7; v[1].b = 8;
	gp = &v[1];
	if (comma(v) == 3) ok += 4;
	if (cond(v + 1, 1) == 8 && cl.l == 5) ok += 4;
	if (loop(v, 0) == 3) ok += 4;
	if (local(v) == 5) ok += 4;
	if (chain(v + 1) == 13) ok += 4;
	if (member(&q, v) == 2 && q.y.b == 4) ok += 4;
	if (through(&w, v + 1) == 8 && w.l == 5) ok += 4;
	if (global() == 7 && arr[2].l == 5) ok += 4;
	if (step(v) == 6) ok += 2;
	if (arg(v) == 55) ok += 2;
	w = give(v);
	if (w.l == 1 && w.b == 4) ok += 4;
	return ok + 2;
}
