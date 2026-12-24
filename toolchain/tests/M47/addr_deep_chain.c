/* `&a[i].m.v[j].f': the address of a member reached through two subscripts,
 * which used to stop at the second '['.  OpenTyrian's mainint.c:
 * `player[p].lives = &player[p].items.weapon[p].power;'.  Exit 42. */
typedef struct { unsigned char power, pad; int x; } W;
typedef struct { int ship; W weapon[2]; } I;
typedef struct { int armor; I items; unsigned char *lives; } P;
P player[2];

int main()
{
	int ok = 0;
	int p;

	for (p = 0; p < 2; p++) {
		player[p].items.weapon[0].power = 3 + p;
		player[p].items.weapon[1].power = 7 + p;
		player[p].lives = &player[p].items.weapon[p].power;
	}
	if (*player[0].lives == 3) ok += 10;
	if (*player[1].lives == 8) ok += 10;
	p = 1;
	if (&player[p].items.weapon[0].power == &player[1].items.weapon[0].power) ok += 10;
	if ((char *)&player[p].items.weapon[1].x - (char *)&player[p] ==
	    (char *)&player[0].items.weapon[1].x - (char *)&player[0]) ok += 6;
	*player[1].lives = 40;
	if (player[1].items.weapon[1].power == 40) ok += 6;
	return ok;
}
