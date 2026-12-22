/* A pointer member of an element of an array that is itself a member:
 * `s.v[i].p = x' and `sp->v[i].p = x'.  The whole pointer is stored, its bank
 * with it, for every kind of pointer; the members beside it are left alone,
 * and the element's `+=' and `++' go on as they did.  Exit 42. */
struct in { char *c; int *i; void *v; unsigned n; };
struct out { int a; struct in v[4]; int z; };

struct out g, *gp;
char text[] = "abcdef";
int nums[4] = { 10, 20, 30, 40 };

void set(i, c, n)
int i;
char *c;
int *n;
{
	g.v[i].c = c;
	g.v[i].i = n;
	g.v[i].v = (void *)c;
	g.v[i].n = 7;
}

void aset(p, i, c, n)
struct out *p;
int i;
char *c;
int *n;
{
	p->v[i].c = c;
	p->v[i].i = n;
	p->v[i].v = (void *)n;
	p->v[i].n = 9;
}

int main()
{
	struct out l;
	int ok;

	ok = 0;
	gp = &g;
	set(1, text, nums);
	if (*g.v[1].c == 'a' && g.v[1].c == text)
		ok += 1;
	if (*g.v[1].i == 10 && g.v[1].i == nums && g.v[1].n == 7)
		ok += 2;
	if (*(char *)g.v[1].v == 'a' && g.v[0].n == 0 && g.v[2].c == 0)
		ok += 4;
	aset(gp, 2, text + 3, nums + 2);
	if (*g.v[2].c == 'd' && *g.v[2].i == 30 && *(int *)g.v[2].v == 30)
		ok += 8;
	/* a local's, with another object's address, and a null over the two */
	l.z = 5;
	l.v[3].c = text + 5;
	l.v[3].i = &l.z;
	if (*l.v[3].c == 'f' && *l.v[3].i == 5)
		ok += 16;
	l.v[3].c = 0;
	gp->v[2].c = 0;
	if (l.v[3].c == 0 && g.v[2].c == 0 && l.v[3].i == &l.z)
		ok += 5;
	g.v[1].c++;
	gp->v[1].i += 2;
	if (*g.v[1].c == 'b' && *g.v[1].i == 30)
		ok += 6;
	return ok;			/* 42 */
}
