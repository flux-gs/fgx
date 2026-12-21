/* Big objects moved out of the data bank without touching the code that uses
 * them: `#define name (*name_p)' turns the header's `extern T name[N];' and
 * the definition into a pointer to the whole object, which is allocated at
 * startup in a bank of its own (malloc of $F000 or more).  Every use keeps
 * its meaning -- name[i].f[j], sizeof(name), &name[i], a struct object's
 * members.  This is the OpenTyrian port's shape for weapons[], enemyDat and
 * megaData1.  Also: a redeclared pointer to an array (`extern T (*p)[N];'
 * then `T (*p)[N];'), `p->row[i].b[j]', COUNTOF through the pointer, and a
 * size of 32 KB or more reaching malloc unsigned.  Exit 42. */
#include <stdlib.h>

typedef struct { int a; unsigned char b[10]; } WT;
typedef struct { unsigned char ani; short xm; unsigned short eg[20]; } ET[851];
typedef unsigned char Sh[64];
struct M1 { unsigned char *mainmap[300][14]; struct { Sh sh; } shapes[72]; int t; };

#define weapons (*weapons_p)
#define enemyDat (*enemyDat_p)
#define megaData1 (*megaData1_p)

extern WT weapons[5200];
extern ET enemyDat;
extern struct M1 megaData1;
WT weapons[5200];
ET enemyDat;
struct M1 megaData1;

int main()
{
	int ok = 0, i;
	unsigned char **q;

	weapons_p = malloc(sizeof(weapons));
	enemyDat_p = malloc(0xF000);		/* its own bank too */
	megaData1_p = malloc(sizeof(megaData1));
	if (weapons_p == 0) return 1;
	if (enemyDat_p == 0) return 2;
	if (megaData1_p == 0) return 3;
	if (sizeof(weapons) == 5200 * sizeof(WT) &&
	    sizeof(weapons) / sizeof(*(weapons)) == 5200 &&	/* COUNTOF */
	    sizeof(weapons) / sizeof *(weapons) == 5200) ok += 6;

	for (i = 0; i < 5200; i++) {
		weapons[i].a = i;
		weapons[i].b[3] = (unsigned char)i;
	}
	if (weapons[5199].a == 5199 && weapons[4321].b[3] == (4321 & 255) &&
	    &weapons[10] == &weapons[0] + 10) ok += 8;

	for (i = 0; i < 851; i++) {
		enemyDat[i].ani = (unsigned char)i;
		enemyDat[i].eg[19] = i * 3;
	}
	enemyDat[7].xm = -3;
	if (enemyDat[850].eg[19] == 2550 && enemyDat[200].ani == 200 &&
	    enemyDat[7].xm == -3) ok += 8;

	megaData1.mainmap[299][13] = &megaData1.shapes[71].sh[0];
	q = &megaData1.mainmap[1][0] - 1;
	q[1] = megaData1.shapes[2].sh;
	megaData1.shapes[2].sh[5] = 77;
	megaData1.t = 9;
	if (megaData1.mainmap[1][0][5] == 77 && megaData1.t == 9 &&
	    megaData1.mainmap[299][13] == megaData1.shapes[71].sh) ok += 8;
	/* $F000 or more: a bank of its own, from offset 0 */
	if (((unsigned long)weapons_p & 0xFFFF) == 0 &&
	    ((unsigned long)enemyDat_p & 0xFFFF) == 0) ok += 6;
	/* an array member through the pointer decays (it is not loaded) */
	if (megaData1.shapes[5].sh == &megaData1.shapes[5].sh[0] &&
	    megaData1.shapes[5].sh + 1 == &megaData1.shapes[5].sh[1]) ok += 6;
	return ok;
}
