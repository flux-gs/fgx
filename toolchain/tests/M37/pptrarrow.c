/* pptrarrow: a store through `pp[i]->member' where pp is a pointer to
 * struct pointers, a parameter or a local.
 *
 * K&R A.7.3.1: "The expression E1[E2] is identical (by definition) to
 * *((E1)+(E2))", so it is the same lvalue whether E1 is an array of pointers
 * or a pointer to them.  The statements are zsh's (exec.c addfd), whose mfds
 * is a `struct multio **' parameter.
 *
 * 14 + 14 + 14 = 42. */
struct multio {
	int ct;
	int rflag;
	int fds[4];
};

struct multio pp_m0, pp_m1;
struct multio *pp_tab[2];

int
pp_add(mfds, fd1)
struct multio **mfds;
int fd1;
{
	mfds[fd1]->ct = 1;
	mfds[fd1]->fds[0] = fd1 + 7;
	mfds[fd1]->fds[mfds[fd1]->ct++] = 3;
	mfds[fd1]->rflag += 2;
	return mfds[fd1]->ct;
}

int
main()
{
	struct multio **lp;
	int r;

	r = 0;
	pp_tab[0] = &pp_m0;
	pp_tab[1] = &pp_m1;
	pp_m1.rflag = 5;
	if (pp_add(pp_tab, 1) == 2 && pp_m1.ct == 2 && pp_m0.ct == 0)
		r += 14;
	if (pp_m1.fds[0] == 8 && pp_m1.fds[1] == 3 && pp_m1.rflag == 7)
		r += 14;
	lp = pp_tab;
	lp[0]->ct = 9;
	lp[0]->rflag = lp[1]->ct;
	if (pp_m0.ct == 9 && pp_m0.rflag == 2 && pp_m1.ct == 2)
		r += 14;
	return r;
}
