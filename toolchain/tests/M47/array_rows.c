/* The NAME of a two- or three-dimensional array, a member that is one, and
 * `*' of a pointer to an array, as values: a pointer to the first row, or to
 * its first element (K&R A.7.1, A.8.6.2).  `a + 1' was the next element, `**a'
 * loaded through the array's first bytes and `**a = x' stored through them,
 * and `&sa[i].m[j]' was j elements on, not j rows.  Exit 42. */
struct m { int n; char c[3][5]; long l[2][4]; char *names[3]; };

char c[3][5];
long l[2][4];
int cube[2][3][4];
struct m mv, ma[2], *mp;
char (*cp)[5];
int fails;

#define T(x) if (!(x)) fails++
#define OFF(p, q) ((int)((char *)(p) - (char *)(q)))

int third(p) char *p; { return p[2]; }

int main()
{
	int i, j, k;
	long loc[2][4], *lp;

	for (i = 0; i < 3; i++)
		for (j = 0; j < 5; j++)
			c[i][j] = ma[1].c[i][j] = 10 * i + j + 1;
	for (i = 0; i < 2; i++)
		for (j = 0; j < 4; j++)
			l[i][j] = loc[i][j] = mv.l[i][j] = 1000L * i + j;
	for (i = 0; i < 2; i++)
		for (k = 0; k < 3; k++)
			for (j = 0; j < 4; j++)
				cube[i][k][j] = 100 * i + 10 * k + j;
	mp = &ma[1];

	T(OFF(c + 1, c) == 5 && OFF(l + 1, l) == 16 && OFF(cube + 1, cube) == 24);
	T(OFF(cube[1] + 1, cube) == 32 && OFF(&cube[1][1] + 1, cube) == 40);
	T(OFF(&c[1] + 1, c) == 10);
	T(**c == 1 && *(*(c + 2) + 1) == 22 && *(*(loc + 1) + 3) == 1003L);
	T((*loc)[2] == 2L && (*(l + 1))[1] == 1001L && ***(cube + 1) == 100);
	T(third(*(c + 1)) == 13 && third(c[2] + 1) == 24);
	**c = 70; *(*(c + 1) + 1) = 71; (*(loc + 1))[0] = 72;
	T(c[0][0] == 70 && c[1][1] == 71 && loc[1][0] == 72);
	T(sizeof **c == 1 && sizeof *l == 16 && sizeof **l == 4 && sizeof *cube[1] == 8);

	for (k = 0, cp = c; cp < c + 3; cp++)
		k += (*cp)[2];
	T(k == 3 + 13 + 23);
	cp = c + 1;
	lp = *l;
	T(cp - c == 1 && lp[3] == 3L && *cp++ == c[1] && **cp == 21);

	T(OFF(mp->c + 1, mp->c) == 5 && OFF(mv.l + 1, mv.l) == 16);
	T(**mp->c == 1 && *(*(mp->c + 1) + 2) == 13 && (*(mv.l + 1))[2] == 1002L);
	T(OFF(&ma[1].c[2], ma[1].c) == 10 && OFF(&ma[1].l[1], ma[1].l) == 16);
	T(OFF(&mp->c[1] + 1, mp->c) == 10 && OFF(ma[1].names + 1, ma[1].names) == 4);
	T(sizeof *mp->c == 5 && sizeof *mv.l == 16);
	return fails ? fails : 42;
}
