/* A qualifier after `*' in a declarator is the pointer's own.  K&R A.8.6.1:
 * "Qualifiers following * apply to pointer itself, rather than to the object
 * to which the pointer points."  fcc keeps no qualifiers, so each form below
 * is the declarator without them: an object (the section's own example,
 * `*const cpi'), a parameter, an abstract declarator in a prototype, a local,
 * a member, a typedef, a cast and sizeof.
 * Seven checks at 6. */
int i = 7, *pi, *const cpi = &i;
struct s { char * const m; int * volatile * n; };
typedef char * const cp_t;
char buf[4] = "abc";

static int deep(char ** volatile *);

static int take(char * const p, int * const volatile q)
{
    return p[1] + *q;
}

static int deep(char ** volatile *ppp)
{
    return ***ppp;
}

int main(void)
{
    int r = 0;
    char *bp = buf, **bpp = &bp;
    char * volatile lp = buf;
    char *const *pp = &bp;
    cp_t gp = buf;
    int *ip = &i;

    if (*cpi == 7) r += 6;
    if (take(buf, &i) == 'b' + 7) r += 6;
    if (deep(&bpp) == 'a') r += 6;
    if (lp[2] == 'c' && **pp == 'a') r += 6;
    if (sizeof(char * const) == 4 && sizeof(struct s) == 8) r += 6;
    if (gp[0] == 'a') r += 6;
    if (*(int * const)ip == 7 && i * *cpi == 49) r += 6;
    return r;
}
