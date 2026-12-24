/* far_byte_field.c -- a byte member of a struct local that lies past 255 bytes
 * of frame.  Its address was worked out with A eight bits wide, so the byte
 * went elsewhere in the frame and the member kept what was there: OpenTyrian's
 * saved games were "invalid", `error' being 2 before anything was read.
 * Returns 42. */
struct r { char *p; long size; char error; char more; };

int fill(char *b, int n) { while (n--) b[n] = 0x55; return 0; }

int first(void)               /* leaves $55 where second's frame will be */
{
    char junk[900];
    return fill(junk, 900);
}

int second(void)
{
    struct r a = { (char *)0, 7L, 0, 3 };
    char data[700];
    struct r b = { (char *)0, 9L, 0, 4 };

    fill(data, 700);
    if (a.error != 0 || a.more != 3 || a.size != 7L) return 1;
    if (b.error != 0 || b.more != 4 || b.size != 9L) return 2;
    b.error = 5;
    a.more = 6;
    if (b.error != 5 || b.more != 4 || a.more != 6 || a.error != 0) return 3;
    if (data[0] != 0x55 || data[699] != 0x55) return 4;
    return 0;
}

int main(void)
{
    int e;

    first();
    e = second();
    return e ? e : 42;
}
