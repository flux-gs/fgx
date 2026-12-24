/* --explicit-signed-char: `signed char' is signed (C99 6.2.5p3, p15); a plain
 * char stays 0..255, as fcc's char always has been.  OpenTyrian's Sint8 and
 * JE_shortint are `signed char', and without this a brightness of -99 read
 * back as 157 and the fade filter never switched off.  Returns 42. */
typedef signed char Sint8;
typedef Sint8 JE_shortint;
typedef unsigned char Uint8;

JE_shortint lb = -99, chg;
signed char sc[3] = { -1, 0x7F, -128 };
char plain = 0xF0;
char str[4] = { 0x80, 'a', 0, 0 };
Uint8 u = 0xF0;
struct S { Sint8 dx; char name; } s = { -3, 0xE0 };

static int brightness_test(JE_shortint col, JE_shortint b)
{
    return (col != -99) + 2 * (b != -99);
}

int main(void)
{
    signed char d;
    char e;
    Sint8 *p = &sc[0];

    if (lb != -99) return 1;
    if (brightness_test(-99, lb) != 0) return 2;
    lb = 0; chg = -1;
    lb += chg;
    if (lb != -1) return 3;
    lb = -15;
    if (!(lb < -14)) return 4;
    if (sc[0] != -1 || sc[2] != -128 || sc[1] != 127) return 5;
    if (*p >= 0) return 6;
    if (s.dx != -3) return 7;
    if ((d = 0xFF) != -1) return 8;
    if ((signed char)200 != -56) return 9;
    /* plain char stays unsigned */
    if (plain != 0xF0 || plain < 0) return 10;
    if (str[0] != 0x80) return 11;
    if ((e = 0xFF) != 255) return 12;
    if ((char)200 != 200) return 13;
    if (s.name != 0xE0) return 14;
    if (u != 240) return 15;
    for (char k = (char)250; k != (char)252; k++)
        if (k < 0) return 16;
    return 42;
}
