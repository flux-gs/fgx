/* `&tab[i]->m', `&tab[i]->m[j]' and `&tab[i][j]', tab an array of pointers:
 * postfix expressions group left to right (K&R A.7.3), and `&' takes the
 * whole run. */
struct row { int z; unsigned char c[8]; int col[8]; struct row *next; };
struct row rows[4], *scr[4];
char *names[3] = { "abc", "def", "ghi" };
int same(char *a, char *b) { return a == b; }
int f(r, a)
int r, a;
{
	struct row *loc[2];
	int ok = 0;

	loc[1] = &rows[1];
	if (same((char *)&scr[r]->c[a], (char *)rows[r].c + a)) ok += 10;
	if (same((char *)&scr[r]->col[a], (char *)&rows[r].col[a])) ok += 10;
	if (&scr[r]->z == &rows[r].z) ok += 5;
	if (&names[r][a] == names[r] + a && *&names[r][1] == 'h') ok += 10;
	if (&loc[1]->next->col[a] == &rows[3].col[a]) ok += 5;
	if (&(scr[0]->c[1]) == &rows[0].c[1]) ok += 2;
	return ok;
}
int main()
{
	int i;

	for (i = 0; i < 4; i++)
		scr[i] = &rows[i];
	rows[1].next = &rows[3];
	return f(2, 3);
}
