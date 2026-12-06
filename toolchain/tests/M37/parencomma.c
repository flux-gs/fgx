/* parencomma: a comma expression statement whose first operand is
 * parenthesized.
 *
 * K&R A.7.18: "A pair of expressions separated by a comma is evaluated
 * left-to-right, and the value of the left expression is discarded."  The
 * statement is zsh's (builtin.c): `(*argv)--, argv--, ready = 1;' steps the
 * string the pointer points at back by one, and then the pointer.
 *
 * 20 + 12 + 10 = 42. */
char pc_a[] = "xab";
char pc_b[] = "cd";
char *pc_v[3];
int pc_ready;

int
main()
{
	char **argv;
	int r;

	pc_v[0] = pc_a + 1;
	pc_v[1] = pc_b + 1;
	argv = pc_v + 1;
	r = 0;

	(*argv)--, argv--, pc_ready = 1;
	if (pc_v[1] == pc_b && argv == pc_v)
		r += 20;
	if (pc_ready == 1)
		r += 12;
	if (pc_ready)
		(*argv)--, pc_ready = 2;
	else
		pc_ready = 3;
	if (pc_v[0] == pc_a && pc_ready == 2 && **argv == 'x')
		r += 10;
	return r;
}
