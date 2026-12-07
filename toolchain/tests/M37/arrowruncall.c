/* arrowruncall: a call through a function pointer member reached by two
 * `->' and a `.', `v->pm->gets.afn(v->pm)'.
 *
 * The statement is zsh's (subst.c), whose get function is a member of a
 * union member of the parameter a value points at.  One `->' and a `.', and
 * two `->', were already called through; this run takes the general member
 * walk, whose result was not.
 *
 * 21 + 21 = 42. */
struct ar_param {
	int flags;
	union {
		char *(*cfn)();
		int (*ifn)();
	} gets;
	int val;
};

struct ar_value {
	struct ar_param *pm;
};

int
ar_get(pm)
struct ar_param *pm;
{
	return pm->val + 1;
}

int
ar_twice(n)
int n;
{
	return n * 2;
}

struct ar_param ar_p;
struct ar_value ar_v;

int
main()
{
	struct ar_value *v;
	int r;

	ar_p.val = 20;
	ar_p.gets.ifn = ar_get;
	ar_v.pm = &ar_p;
	v = &ar_v;
	r = 0;
	if (v->pm->gets.ifn(v->pm) == 21)
		r += 21;
	if (ar_twice(v->pm->gets.ifn(v->pm)) == 42)
		r += 21;
	return r;
}
