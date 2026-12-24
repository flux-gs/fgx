/* Three gaps OpenTyrian met.  (1) `FN *cb' with FN a function-pointer typedef
 * (SDL_LogGetOutputFunction's out-parameter) is the `(**cb)(...)' of the
 * spelled-out form.  (2) A list may end with a comma at any depth (K&R A.8.7,
 * C99 6.7.8) -- inside a struct element and inside a member's own braces.
 * (3) sizeof an ARRAY member reached through a computed pointer is the whole
 * array (A.7.4.8): COUNTOF(((T *)NULL)->buf) was the size of a pointer.
 * (4) A rank-2 member of structs read through an element, `j[c].as[s][i].t',
 * steps a ROW per first subscript (A.8.6.2); it was taken as a flat array.
 * Exit 42. */
#define NULL ((void *)0)

typedef int (*FN)(int);
static int twice(int x) { return 2 * x; }
static void getfn(FN *out, void **ud) { *out = twice; *ud = 0; }

typedef struct { int id; const char *name; int (*cnt)(int); } MI;
typedef struct { const char *header; MI items[3]; } M;
static const M menus[] = {
	{ 0, { { -1 } } },
	{
		"Setup",
		{
			{ 7, "a", twice },
			{ -1 },
		},
	},
	{ "Full", { { 1, "x" }, { 2, "y" }, { 3, "z" }, } },
};
struct I { int a; int b; };
struct S2 { int h; struct I it[3]; int k[3]; } s2[] = {
	{ 1, { { 1, 2 }, { 3 }, }, { 4, 5, }, },
};

typedef struct { int q; char b[16]; } In;
typedef struct { int z; In in; In arr[3]; char *l; } C;
#define CTA(name, cond) typedef int assert_ ## name[(cond) * 2 - 1]
CTA(buf_ok, sizeof(char *) + 1 <= sizeof(((C *)0)->in.b));

typedef struct { int t; int n; unsigned char x, y; } As;
typedef struct { void *h; As as[10][2]; int tail; } Jy;
static Jy jys[2], *jp = jys;

int main(void)
{
	int ok = 0, s, i;
	As *row;
	FN f;
	void *ud;
	C c, *p = &c;

	getfn(&f, &ud);
	if (f(5) == 10 && ud == 0) ok += 6;

	if (menus[0].header == 0 && menus[0].items[0].id == -1 &&
	    menus[1].items[0].cnt(4) == 8 && menus[1].items[1].id == -1 &&
	    menus[1].items[1].name == 0 && menus[1].items[2].id == 0 &&
	    menus[2].items[2].id == 3 && menus[2].items[2].name[0] == 'z') ok += 12;
	if (s2[0].it[0].b == 2 && s2[0].it[1].a == 3 && s2[0].it[1].b == 0 &&
	    s2[0].it[2].a == 0 && s2[0].k[1] == 5 && s2[0].k[2] == 0) ok += 6;

	if (sizeof(((C *)0)->in.b) == 16 && sizeof(((C *)0)->arr) == 3 * sizeof(In) &&
	    sizeof(((C *)0)->arr[1].b) == 16 && sizeof(p->arr[1].b) == 16 &&
	    sizeof(p->in.b) == 16 && sizeof((&c)->in.b) == 16) ok += 12;
	if (sizeof(((In *)NULL)->b) / sizeof(((In *)NULL)->b[0]) == 16) ok += 3;

	for (s = 0; s < 10; s++)
		for (i = 0; i < 2; i++) {
			jys[1].as[s][i].t = s * 10 + i;
			jys[1].as[s][i].x = (unsigned char)(s + i);
		}
	jys[1].tail = 77;
	s = 7; i = 1;
	row = jys[1].as[s];
	if (jp[1].as[s][i].t == 71 && jys[1].as[3][0].t == 30 &&
	    jp[1].as[9][1].x == 10 && row[1].t == 71 && row == &jys[1].as[7][0] &&
	    jys[1].tail == 77 && jys[0].as[9][1].t == 0) ok += 3;
	return ok;
}
