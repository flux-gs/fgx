/* A member, or an element, of what a pointer pointed to before it moved.  K&R A.7.3:
 * "The operators in postfix expressions group left to right", and
 * postfix-expression ++ is a postfix-expression: p++->a is (p++)->a, and (*p++).a is
 * the same by A.7.3.3, "The expression E1->MOS is the same as (*E1).MOS".
 * Seven checks at 6. */
struct s { int a; struct s *next; char name[4]; };
struct box { struct s *p; struct s *row[2]; };

struct s v[4] = { { 1, 0, "ab" }, { 2, 0, "cd" }, { 3, 0, "ef" }, { 4, 0, "gh" } };
struct s *g = v;

static int two(int a, int b) { return a * 10 + b; }

int main(void)
{
    struct s *p = v, *q = &v[3];
    struct box b, *m = &b;
    int n[3], *w = n;
    int r = 0, x;

    b.p = v;
    b.row[1] = &v[1];
    n[0] = 5; n[1] = 6; n[2] = 7;
    x = p++->a;
    if (x == 1 && p == &v[1]) r += 6;
    x = (*p++).a + q--->a;
    if (x == 6 && p == q) r += 6;
    if (m->p++->name[1] == 'b' && m->row[1]++->a == 2 && b.p == &v[1] && b.row[1] == &v[2]) r += 6;
    g++->a = 9;
    g++->a += 5;
    if (v[0].a == 9 && v[1].a == 7 && g == &v[2]) r += 6;
    if (two(g++->a, w++[1]) == 36 && w == &n[1]) r += 6;
    v[3].next = v;
    if (q++->a == 3 && q->next++->a == 9 && v[3].next == &v[1]) r += 6;
    while (p-- > v && p->a != 9)
        ;
    if ((p)++->a == 9 && p == &v[1]) r += 6;
    return r;
}
