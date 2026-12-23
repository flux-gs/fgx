/* local_array_index_deref.c -- a local array read at an index that is itself
 * read through a pointer: `small[in[x]]'.  The element's address took its
 * bank from what the index had left in _fcc_ptr+2, the pointer's, so the read
 * was from that bank and not the stack's.  OpenTyrian's levels had no
 * backgrounds.  Returns 42. */
void *malloc(unsigned long);

struct s { int a; unsigned char b; long c; };
unsigned char dat[8];
int gi[8];

int *far_p; long *far_l; unsigned char *far_c;      /* another bank's */

int get(const unsigned char *in, int x) { return in[x]; }

int main(void)
{
    unsigned short us[8]; int si[8]; unsigned char uc[8]; long sl[8];
    int two[4][8]; struct s st[4]; char *sp[4];
    const unsigned char *in = dat;
    int *ip = gi;
    int x, k;

    for (x = 0; x < 8; x++) {
        dat[x] = 7 - x; gi[x] = x;
        us[x] = 70 + x; si[x] = 80 + x; uc[x] = 90 + x; sl[x] = 100000L + x;
        two[1][x] = 200 + x; two[2][x] = 300 + x;
    }
    for (x = 0; x < 4; x++) {
        st[x].a = 10 + x; st[x].b = 20 + x; st[x].c = 70000L + x;
        sp[x] = (char *)dat + x;
    }
    far_p = malloc(64); far_l = malloc(64); far_c = malloc(8);
    for (x = 0; x < 8; x++) { far_p[x] = 400 + x; far_l[x] = 500000L + x; far_c[x] = 60 + x; }
    x = 5;                                   /* in[5] is 2 */
    if (us[in[x]] != 72 || us[in[x] & 7] != 72)     return 1;
    if (si[in[x]] != 82 || si[in[x] + 1] != 83)     return 2;
    if (uc[in[x]] != 92 || uc[*in] != 97)           return 3;
    if (sl[in[x]] != 100002L)                       return 4;
    if (us[ip[in[x]]] != 72 || us[get(in, x)] != 72) return 5;
    if (two[in[x]][in[x]] != 302 || two[1][in[x]] != 202) return 6;
    if (st[in[x]].a != 12 || st[in[x]].b != 22 || st[in[x]].c != 70002L) return 7;
    if (*sp[in[x]] != 5)                            return 8;
    si[in[x]] += 5;   if (si[2] != 87)              return 9;
    uc[in[x]] |= 1;   if (uc[2] != 93)              return 21;
    uc[in[x]] = 92;   sl[in[x]] += 7;  if (sl[2] != 100009L) return 22;
    sl[in[x]] = 100002L; ++si[in[x]]; if (si[2] != 88) return 23;
    si[in[x]]--;      if (si[2] != 87)              return 24;
    k = si[in[x]]++;  if (k != 87 || si[2] != 88)   return 10;
    us[in[x]] = uc[in[x]]; if (us[2] != 92)         return 11;
    uc[in[x]] = us[in[x]] + 1; if (uc[2] != 93)     return 12;
    k = x < 6 ? us[in[x]] : 0; if (k != 92)         return 13;
    if (us[us[in[x]] - 90] != 92)                   return 14;
    in = dat + 5;                            /* *in is 2 */
    {
        int *fp = far_p; long *lp = far_l; unsigned char *cp = far_c;
        if (us[*in] != 92 || si[*in] != 88 || sl[*in] != 100002L) return 15;
        if (fp[*in] != 402 || lp[*in] != 500002L || cp[*in] != 62) return 16;
        if (far_p[*in] != 402 || gi[*in] != 2)      return 17;
        if (fp[*ip] != 400 || two[*in][*in] != 302) return 18;
        if (st[*in].c != 70002L || *sp[*in] != 5)   return 19;
    }
    return 42;
}
