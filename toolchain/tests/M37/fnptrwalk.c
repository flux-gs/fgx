/* fnptrwalk: a call through `*fp++', fp a pointer to function pointers.
 *
 * K&R A.7.3.2: "The postfix expression ... must be of type ``pointer to
 * function returning T,'' for some type T", and `(*fp++)' is one, whatever
 * else it does to fp.  The loop is zsh's (glob.c insert), which runs a
 * file's qualifier functions from a null-terminated list.
 *
 * 1 + 2 + 39 = 42, and the walk ends on the null. */
int fw_one(n) int n; { return n + 1; }
int fw_two(n) int n; { return n + 2; }
int fw_big(n) int n; { return n + 39; }

int (*fw_tab[4])() = { fw_one, fw_two, fw_big, 0 };

int
main()
{
	int (**fp)();
	int r;

	fp = fw_tab;
	r = 0;
	while (*fp)
		r += (*fp++)(0);
	if (fp != fw_tab + 3)
		return 1;
	return r;
}
