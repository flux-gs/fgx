/* slfnptrarr: a static local array of function pointers.
 *
 * K&R A.4.1: "Static objects may be local to a block or external to all
 * blocks, but in either case retain their values across exit from and
 * reentry to functions and blocks."  The declaration is zsh's (exec.c
 * execcmd), which dispatches a command through
 * `static int (*func[])(Cmd) = { execcursh, exectime, ... };'.
 *
 * 10 + 12 + 20 = 42. */
int sl_ten(n) int n; { return n + 10; }
int sl_twelve(n) int n; { return n + 12; }
int sl_twenty(n) int n; { return n + 20; }

int
sl_run(type)
int type;
{
	static int (*func[])(int) = {
		sl_ten, sl_twelve, sl_twenty
	};
	static int (*two[2])(int) = { sl_twelve };

	if (type == 3)
		return two[1] == 0 ? two[0](0) : -1;
	return (func[type])(0);
}

int
main()
{
	int r;

	r = sl_run(0) + sl_run(2);
	if (sl_run(3) == 12)
		r += sl_run(1);
	return r;
}
