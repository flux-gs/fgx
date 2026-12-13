/* What Dropbear 2026.95 is written with: a # line after blanks (K&R A.12,
 * "perhaps preceded by white space"), a function-like macro of more than 8
 * parameters, nulls in a table of struct pointers and a table longer than its
 * initializer, `s.p[i].m = x' with p a pointer member, and an assignment to a
 * parenthesized `s.a[i]'.  Exit 42. */
#define NULLP	((char *)0)
#define NINE(a, b, c, d, e, f, g, h, i) ((a) + (b) + (c) + (d) + (e) + (f) + (g) + (h) + (i))
 #ifndef NOTHERE
int there = 1;
 #else
int there = 100;
 # endif

struct d { int v; };
struct s { int n; struct d *p; char *a[3]; };
struct d one = { 1 }, two = { 2 };
struct d *tab[] = { &one, NULLP, &two, 0 };
struct d *part[4] = { &two };
int after = 9;
struct s g;
struct d room[3];

int main()
{
	int i, ok;

	ok = there;
	if (tab[0]->v == 1 && tab[1] == 0 && tab[2]->v == 2 && tab[3] == 0 &&
	    sizeof tab == 16)
		ok += 10;
	if (part[0]->v == 2 && part[1] == 0 && part[2] == 0 && part[3] == 0 &&
	    after == 9)
		ok += 10;
	g.p = room;
	for (i = 0; i < 3; i++) {
		g.p[i].v = i + 5;
		(g.a[i]) = i == 1 ? "x" : NULLP;
	}
	if (room[0].v == 5 && room[2].v == 7)
		ok += 10;
	if (g.a[0] == 0 && *g.a[1] == 'x' && g.a[2] == 0)
		ok += 6;
	if (NINE(1, 1, 1, 1, 1, 1, 1, 1, 1) == 9)
		ok += 5;
	return ok;
}
