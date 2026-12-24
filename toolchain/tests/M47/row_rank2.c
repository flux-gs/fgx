/* A pointer to a two-dimensional array, `char (*p)[2][256]' (K&R A.8.6.2:
 * "arrays are stored by rows"): p[i] steps N*M elements, p[i][j] is a row of
 * M, p[i][j][k] one element; sizeof each level; reads, stores, decay.  The
 * shape OpenTyrian's text tables take once they leave the data bank.  (Rows
 * of structs are refused at the declarator.)
 * Exit 42. */
#include <stdlib.h>
#include <string.h>

char (*sp)[2][256];
static short (*mp)[11][18];

int main(void)
{
	int ok = 0, i, j;
	char *row;
	char buf[3][2][256];

	sp = malloc(13 * sizeof *sp);
	mp = malloc(15 * sizeof *mp);
	if (sp == NULL || mp == NULL) return 1;
	if (sizeof *sp == 512 && sizeof sp[0] == 512 && sizeof sp[1][1] == 256 &&
	    sizeof *mp == 396 && sizeof mp[2][3] == 36) ok += 8;

	for (i = 0; i < 13; i++)
		for (j = 0; j < 2; j++) {
			memset(sp[i][j], 0, sizeof sp[i][j]);
			sp[i][j][0] = (char)('a' + i);
			sp[i][j][255] = (char)j;
		}
	row = sp[5][1];
	if (row == (char *)sp + 5 * 512 + 256 && row[0] == 'f' && row[255] == 1 &&
	    sp[12][0][0] == 'm' && sp[12][1][255] == 1) ok += 8;

	for (i = 0; i < 15; i++)
		for (j = 0; j < 11; j++)
			mp[i][j][17] = (short)(i * 100 + j);
	if (mp[14][10][17] == 1410 && mp[3][0][17] == 300 &&
	    &mp[1][0][0] == (short *)mp + 198 &&
	    &mp[2][3][5] == (short *)mp + 2 * 198 + 3 * 18 + 5 &&
	    ((short *)mp)[14 * 198 + 10 * 18 + 17] == 1410) ok += 8;

	sp = buf;
	sp[2][1][3] = 'z';
	if (buf[2][1][3] == 'z') ok += 18;
	return ok;
}
