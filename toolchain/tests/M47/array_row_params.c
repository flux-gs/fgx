/* A parameter that is an array of arrays, or a pointer to an array, in every
 * spelling and both styles of definition (K&R A.10.1, A.8.6.2): it is a
 * pointer to a row, so its subscripts, `p + 1', `p++', `*p' and sizeof all go
 * by the row.  Rows of an odd number of bytes too.  The old-style ones, and
 * `A p[]' in both, were pointers to the element.  Exit 42. */
typedef long A[4];
typedef unsigned char Name[15];
struct s { int a; long b; };
typedef struct s S3[3];

long g[3][4];
unsigned char names[3][15];
unsigned u[2][2];
int cube[2][3][4];
int tess[2][2][3][4];
int fails;

#define T(c) if (!(c)) fails++

int kr1(p) A *p; { T(p[1][2] == 13); T(sizeof *p == 16); p++; T((*p)[1] == 12); return 0; }
int kr2(p) A p[]; { T(p[2][3] == 24); T((char *)(p + 1) - (char *)p == 16); return 0; }
int kr3(n, p, c) long p[3][4]; char c; { T(**p == 1); T(*(*(p + 2) + 1) == 22); T(n == 7 && c == 9); return 0; }
int kr4(p) long (*p)[4]; { long *q; q = *p++; T(q[2] == 3); T(p[0][2] == 13); return 0; }
int kr5(p) unsigned char p[][15]; { T(p[2][3] == 24); T(sizeof p[0] == 15); p += 2; T(**p == 21); return 0; }
int kr6(p) Name p[]; { T((char *)&p[1] - (char *)p == 15); T(*(p[1] + 2) == 13); return 0; }
int kr7(p) unsigned p[][2]; { T(p[1][1] > 5); return 0; }
int kr8(p) int p[][3][4]; { T(p[1][2][3] == 123); T((char *)(p + 1) - (char *)p == 24); T(sizeof p[0][0] == 8); return 0; }

int kr9(p) int p[][2][3][4]; { T(p[1][1][2][3] == 1123); T(*p[1][1][2] == 1120 && **p[1][1] == 1100); return 0; }

int an1(A *p) { T(**p == 1); T(*(*(p + 1) + 1) == 12); T(sizeof **p == 4); return 0; }
int an2(int n, A p[]) { T(p[1][0] == 11 && n == 7); p[1][0] = 5; T(g[1][0] == 5); p[1][0] = 11; return 0; }
int an3(long p[][4], int n) { T((*(p + 1))[3] == 14 && n == 7); **p = 6; T(g[0][0] == 6); *p[0] = 1; return 0; }
int an4(long (*p)[4]) { T(p[2] - p[1] == 4); T((char *)(&p[1] + 1) - (char *)p == 32); return 0; }
int an5(char *(*p)[2]) { T(p[1][1][0] == 'd'); T(**(p[1] + 0) == 'c'); return 0; }
int an6(S3 *p) { T(p[1][2].b == 80000L); T(p[1]->a == 6); T(sizeof *p == 18); return 0; }

char *w[2][2] = { { "a", "b" }, { "c", "d" } };
long sbuf[9];

int main()
{
	int i, j, k;
	struct s *q;

	for (i = 0; i < 3; i++)
		for (j = 0; j < 4; j++) {
			g[i][j] = 10 * i + j + 1;
			names[i][j] = 10 * i + j + 1;
		}
	u[1][1] = 0x9000;
	for (i = 0; i < 2; i++)
		for (k = 0; k < 3; k++)
			for (j = 0; j < 4; j++)
				cube[i][k][j] = 100 * i + 10 * k + j;
	for (i = 0; i < 48; i++)
		((int *)tess)[i] = 1000 * (i / 24) + 100 * (i / 12 % 2) +
			10 * (i / 4 % 3) + i % 4;
	q = (struct s *)sbuf;
	q[3].a = 6;
	q[5].b = 80000L;
	kr1(g); kr2(g); kr3(7, g, 9); kr4(g); kr5(names); kr6(names); kr7(u); kr8(cube); kr9(tess);
	an1(g); an2(7, g); an3(g, 7); an4(g); an5(w); an6((struct s (*)[3])sbuf);
	return fails ? fails : 42;
}
