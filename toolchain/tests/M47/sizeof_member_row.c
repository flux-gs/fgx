/* sizeof_member_row.c -- a ROW of a 2-D member, reached through a pointer to
 * an array, is sized whole (C99 6.5.3.4), as it is by every other spelling;
 * fcc answered 4, the pointer it decays to.  OpenTyrian's data cubes put
 * `sizeof(cube[0].text[0]) - 1' letters on a line, `cube' being (*p).
 * Returns 42. */
struct c { char title[81]; char text[90][37]; int n[5][3]; };
struct c g[4];
struct c (*p)[4];

int main(void)
{
    struct c *q = g;

    if (sizeof((*p)[0].text[0]) != 37) return 1;
    if (sizeof((*p)[0].n[1]) != 6) return 2;
    if (sizeof((*p)[0].text) != 3330) return 3;
    if (sizeof((*p)[0].text[0][0]) != 1) return 4;
    if (sizeof((*p)[0].n[1][2]) != 2) return 5;
    if (sizeof(q->text[0]) != 37) return 6;
    if (sizeof(q[1].n[0]) != 6) return 7;
    if (sizeof(g[0].text[0]) != 37) return 8;
    if (sizeof((*p)[0].title) != 81) return 9;
    return 42;
}
