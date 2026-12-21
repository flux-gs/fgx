/* The element-address CSE (peephole pat_elem_cse): a register that already
 * holds &arr[i] is not built again -- but it must be built again whenever
 * the index, the register, or anything a call may touch has changed on SOME
 * path in.  Each case below breaks one of those on one path only: the index
 * written in one arm, the register reloaded with another element in one arm,
 * a call in one arm, a loop's back edge with the index stepped, a while loop
 * that steps the index in its body, and a goto that lands with the index
 * changed.  Returns 42. */
struct E { int a, b; char c; int pad[40]; int e, f; };
struct E arr[8];
static int calls;

int touch(int v) { calls++; arr[v].e = 900 + v; return v; }

int main(void)
{
    int i, j, s = 0, n;

    for (i = 0; i < 8; i++) {
        arr[i].a = i; arr[i].b = 10 * i; arr[i].c = (char)(i & 1);
        arr[i].e = 100 + i; arr[i].f = 1000 + i;
    }

    /* index written in one arm */
    i = 2;
    s = arr[i].a;                         /* 2 */
    if (s == 2) i = 5;
    s += arr[i].a;                        /* + 5 */
    if (s != 7) return 1;

    /* the register reloaded with another element in one arm */
    i = 3; j = 6;
    s = arr[i].b;                         /* 30 */
    if (arr[i].c) s += arr[j].b;          /* odd: + 60 */
    s += arr[i].b;                        /* + 30 */
    if (s != 120) return 2;

    /* a call in one arm that writes the element */
    i = 4;
    s = arr[i].e;                         /* 104 */
    if (s == 104) touch(i);
    s += arr[i].e;                        /* + 904 */
    if (s != 1008) return 3;

    /* loop back edge, index stepped */
    s = 0;
    for (i = 0; i < 8; i++) {
        s += arr[i].a;
        arr[i].f = arr[i].a + arr[i].b;  /* 11 * i */
    }
    if (s != 28) return 4;
    for (i = 0, s = 0; i < 8; i++) s += arr[i].f;
    if (s != 308) return 5;

    /* while loop stepping the index mid-body */
    i = 0; s = 0; n = 0;
    while (i < 7) {
        s += arr[i].a;
        i++;
        s += arr[i].a;
        n++;
    }
    if (s != 49 || n != 7) return 6;   /* (0+1)+(1+2)+...+(6+7) */

    /* goto landing with the index changed */
    i = 1; s = 0;
again:
    s += arr[i].b;
    if (i < 3) { i++; goto again; }
    if (s != 60) return 7;             /* 10 + 20 + 30 */

    if (calls != 1) return 8;
    return 42;
}
