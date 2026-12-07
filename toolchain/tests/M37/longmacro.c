/* longmacro: a macro name longer than 31 characters is one name.
 *
 * K&R A.2.1: "the next token is the longest string of characters that could
 * constitute a token"; A.2.3: "Identifiers may have any length".  The two
 * names differ only after their 26th character and are 34 and 33 long; a
 * name cut at 31 would leave its tail as the macro's body.  They are zsh's
 * (zle.h), with their values.
 *
 * The same name is tested by #ifdef, removed by #undef, and used as a
 * function-like macro's parameter.
 *
 * 41 + 42 - 41 = 42. */
#define z_historyincrementalsearchbackward 41
#define z_historyincrementalsearchforward 42
#define lm_twice(a_parameter_name_of_more_than_31_characters) \
	((a_parameter_name_of_more_than_31_characters) * 2)

int lm_tab[] = {
	z_historyincrementalsearchbackward,
	z_historyincrementalsearchforward
};

int
main()
{
	int r;

	r = lm_tab[0] + lm_tab[1];
#ifdef z_historyincrementalsearchforward
	r -= 41;
#endif
#undef z_historyincrementalsearchbackward
#ifdef z_historyincrementalsearchbackward
	r += 100;
#endif
	if (lm_twice(21) != 42)
		r = 0;
	return r;
}
