/* Compound literals (C99 6.5.2.5) in expression statements and returns -- a
 * struct with runtime members returned by value, an array literal passed as
 * a pointer (sized and sizeless), a struct passed by value from the body of
 * an unbraced `if' -- and `a->m' on an array of structs, which is `a[0].m'
 * (K&R A.7.1, A.7.3.3).  OpenTyrian's file.c `return (File) { f, errno,
 * f == NULL };' and tyrian2.c `COUNTOF(player->old_x)'.  (A literal in an
 * `if' or loop condition is not taken; see lex_compound_literal_stmt.)
 * Exit 42. */
typedef struct { char *f; int e; int bad; } File;
typedef struct { unsigned char r, g, b, a; } C;
typedef struct { int x; int old_x[20]; } P;

int errv = 7;
P player[2];
int seen;

File open1(char *f)
{
	return (File) { f, errv, f == 0 };
}

int sum(unsigned char *p, int n)
{
	int s = 0;
	while (n-- > 0)
		s += *p++;
	return s;
}

void take(C c, int k)
{
	seen = c.r + c.g + c.b + k;
}

int main()
{
	int ok = 0;
	File a, b;
	char name[2];

	a = open1(name);
	b = open1((char *)0);
	if (a.f == name && a.e == 7 && a.bad == 0 && b.bad == 1) ok += 8;
	int s3, s2;

	s3 = sum((unsigned char[3]) { 1, 2, 3 }, 3);
	s2 = sum((unsigned char[]) { 10, 20 }, 2);
	if (s3 == 6) ok += 8;
	if (s2 == 30) ok += 8;
	if (ok == 24)
		take((C) { 1, 2, 3 }, 4);
	else
		seen = -1;
	if (seen == 10) ok += 8;
	player->x = 5;
	player->old_x[3] = 9;
	if (player[0].x == 5 && player[0].old_x[3] == 9 &&
	    sizeof(player->old_x) / sizeof(*(player->old_x)) == 20) ok += 10;
	return ok;
}
