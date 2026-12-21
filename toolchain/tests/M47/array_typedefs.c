/* Array typedefs used as C allows: a multi-dimensional one as a struct
 * member, an array of a scalar array typedef, an array of a struct array
 * typedef, a pointer to one as a parameter (`(*cb)[x]', `cb[0][x]'), its
 * elements copied as structs, and sizeof over all of them.  These are
 * OpenTyrian's `typedef JE_byte *JE_MapType[300][14]', `typedef SDL_Color
 * Palette[256]', `Palette palettes[23]' and `void JE_gammaCorrect(Palette *)'.
 * Exit 42. */
#include <string.h>

typedef struct { unsigned char r, g, b, a; } C;
typedef C Palette[8];
typedef unsigned char *Map[5][3];
typedef unsigned char Items[6];

struct { int pad; Map mainmap; int tail; } md;
Palette palettes[4];
Palette colors;
Items items[3];
unsigned char cell[2];

void dim(Palette *cb, int by)
{
	int x;
	for (x = 0; x < 8; x++)
		(*cb)[x].g -= by;
	cb[0][1].b = 99;
}

int main()
{
	int ok = 0, i, j;
	unsigned char **q;

	for (i = 0; i < 4; i++)
		for (j = 0; j < 8; j++) {
			palettes[i][j].r = i;
			palettes[i][j].g = 10 * i + j;
		}
	colors[2] = palettes[3][5];			/* struct copy */
	if (colors[2].r == 3 && colors[2].g == 35) ok += 5;
	memcpy(colors, palettes[1], sizeof(colors));
	if (colors[7].g == 17 && colors[0].r == 1) ok += 5;
	dim(&colors, 2);
	if (colors[7].g == 15 && colors[1].b == 99 && palettes[1][7].g == 17) ok += 5;

	md.mainmap[4][2] = &cell[1];
	md.mainmap[1][0] = &cell[0];
	q = &md.mainmap[1][0] - 1;
	if (q[1] == &cell[0] && md.mainmap[4][2] == &cell[1] && md.tail == 0) ok += 5;

	for (i = 0; i < 3; i++)
		for (j = 0; j < 6; j++)
			items[i][j] = i * 6 + j;
	if (items[2][5] == 17 && items[1][0] == 6) ok += 5;

	if (sizeof(Palette) == 32 && sizeof(palettes) == 128 &&
	    sizeof(Map) == 15 * sizeof(unsigned char *) && sizeof(items) == 18 &&
	    sizeof(md.mainmap) == sizeof(Map)) ok += 17;
	return ok;
}
