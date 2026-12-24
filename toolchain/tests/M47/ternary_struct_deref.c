/* ternary_struct_deref.c -- a struct-valued `?:' with an arm `*p'.  A struct
 * value is its address; the arm was built as a load, so `c ? *p : a[i]' took
 * the struct's first word for an address and copied from there, and
 * `c ? *p : *q' was refused.  OpenTyrian's fade to white ended yellow.
 * K&R A.7.16.  Returns 42. */
struct s { unsigned char r, g, b, a; };
struct t { int v[5]; };
struct s A = {1,2,3,4}, B = {5,6,7,8}, T[2] = {{9,9,9,9},{10,11,12,13}};
struct t P = {{1,2,3,4,5}}, Q = {{6,7,8,9,10}};
struct w { struct s in; struct s *ip; } W = {{7,7,7,7}, &B}, *wp = &W;

int sum(struct s x) { return x.r + 2 * x.g + 3 * x.b + 4 * x.a; }
struct s pick(int c, struct s *p, struct s *q) { return c ? *p : *q; }
int pal(const struct s *solid, const struct s *to, int i)
{
    struct s x;
    x = solid != (struct s *)0 ? *solid : to[i];
    return sum(x);
}

int main(void)
{
    struct s x, *p = &A, *q = &B;
    struct t y, *m = &P, *n = &Q;
    int i = 1, c;

    for (c = 0; c < 2; c++) {
        int a = sum(A), b = sum(B), t1 = sum(T[1]);
        x = c ? *p : *q;    if (sum(x) != (c ? a : b)) return 1;
        x = c ? *p : T[i];  if (sum(x) != (c ? a : t1)) return 2;
        x = c ? T[i] : *q;  if (sum(x) != (c ? t1 : b)) return 3;
        x = c ? A : *q;     if (sum(x) != (c ? a : b)) return 4;
        x = c ? *p : B;     if (sum(x) != (c ? a : b)) return 5;
        y = c ? *m : *n;    if (y.v[0] + y.v[4] != (c ? 6 : 16)) return 6;
        x = c ? wp->in : *wp->ip;
                            if (sum(x) != (c ? 70 : b)) return 7;
        if (sum(c ? *p : *q) != (c ? a : b))               return 8;
        x = pick(c, p, q);  if (sum(x) != (c ? a : b)) return 9;
        { struct s z = c ? *p : *q; if (sum(z) != (c ? a : b)) return 10; }
        if (pal(c ? p : (struct s *)0, T, 1) != (c ? a : t1)) return 11;
    }
    return 42;
}
