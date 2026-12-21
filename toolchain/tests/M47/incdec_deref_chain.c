/* ++/-- through a pointer reached by a member chain, with and without the
 * grouping parens: `++*pp->lives', `++(*player[i].lives)', `(*pp->lives)++'.
 * The bare form used to bump the struct *pp instead (a silent miscompile),
 * and the parenthesized forms did not parse.  OpenTyrian's tyrian2.c:
 * `++(*player[0].lives);'.  Exit 42. */
typedef struct { unsigned char *lives; long cash; } P;
unsigned char store[4] = { 10, 20, 30, 40 };
P player[2];
P *pp;

int main()
{
	int ok = 0;
	int i = 1;

	player[0].lives = &store[0];
	player[1].lives = &store[1];
	player[0].cash = 5;
	pp = &player[1];

	++*pp->lives;			/* store[1] 21 */
	++(*player[0].lives);		/* store[0] 11 */
	++(*player[i].lives);		/* store[1] 22 */
	(*pp->lives)++;			/* store[1] 23 */
	(*player[0].lives)--;		/* store[0] 10 */
	--(*pp->lives);			/* store[1] 22 */
	if (store[0] == 10) ok += 7;
	if (store[1] == 22) ok += 7;
	if (pp == &player[1] && player[1].lives == &store[1]) ok += 7;	/* pointers untouched */
	if (player[0].cash == 5) ok += 7;
	if ((*player[1].lives)-- == 22 && store[1] == 21) ok += 7;	/* value of postfix */
	if (++(*pp->lives) == 22) ok += 7;			/* value of prefix */
	return ok;
}
