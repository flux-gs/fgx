/* fnptrinitcast: a function pointer member initialized with a function name
 * that is cast and grouped, and with a null pointer whose cast has a
 * parameter list.
 *
 * K&R A.7.19: "More latitude is permitted for the constant expressions of
 * initializers" and "The unary & operator can also be applied implicitly by
 * appearance of unsubscripted arrays and functions."  The shapes are zsh's:
 * params.c's IFN(X), `((int (*)())(X))', applied to itself, and builtin.c's
 * NULLBINCMD, `((int (*)(char *, char **, char *, int)) 0)'.
 *
 * 14 + 14 + 14 = 42. */
int fi_seven() { return 7; }
int fi_nine(a) int a; { return a + 9; }

#define IFN(X) ((int (*)())(X))
#define NULLCMD ((int (*)(char *, char **, char *, int)) 0)

struct fi_ent {
	char *nam;
	int (*sets)();
	int (*gets)();
	int base;
};

struct fi_ent fi_tab[] = {
	{ "a", IFN(IFN(fi_seven)), IFN(fi_nine), 10 },
	{ "b", NULLCMD, IFN(fi_seven), 11 },
	{ 0, 0, 0, 0 }
};

int
main()
{
	int r;

	r = 0;
	if (fi_tab[0].sets() == 7 && fi_tab[0].gets(5) == 14)
		r += 14;
	if (fi_tab[1].sets == 0 && fi_tab[1].gets() == 7)
		r += 14;
	if (fi_tab[0].base == 10 && fi_tab[1].base == 11 && fi_tab[2].nam == 0)
		r += 14;
	return r;
}
