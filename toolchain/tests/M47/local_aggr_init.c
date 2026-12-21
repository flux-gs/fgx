/* An automatic array with an aggregate initializer: a 2-D table, an array of
 * (anonymous) structs, one of more than 64 elements, two in one declaration.
 * Each is a fresh object on every execution of its declaration, so a change
 * made by one call is gone at the next.  OpenTyrian's varz.c
 * `const struct { JE_word sprite; JE_byte ttl; } explosion_data[53]'.
 * Exit 42. */
int table(int k)
{
	const int t[3][2] = { { 144, 7 }, { 120, 12 }, { 190, 12 } };
	return t[k][0] + t[k][1];
}

int structs(int k)
{
	const struct { unsigned short sprite; unsigned char ttl; } e[3] =
		{ { 144, 7 }, { 120, 12 }, { 190, 13 } };
	return e[k].ttl;
}

int fresh(int bump)
{
	int big[70] = { 5, 6, 7 };	/* the rest zero */
	int r = big[0] + big[69];
	big[0] += bump;
	big[69] = 100;
	return r;
}

int pair(int k)
{
	const int a[2][2] = { { 1, 2 }, { 3, 4 } }, b[2][2] = { { 5, 6 }, { 7, 8 } };
	return a[k][1] + b[k][0];
}

int main()
{
	int ok = 0;

	if (table(0) == 151 && table(2) == 202) ok += 10;
	if (structs(1) == 12 && structs(2) == 13) ok += 10;
	if (fresh(9) == 5 && fresh(9) == 5) ok += 10;	/* reinitialized */
	if (pair(0) == 7 && pair(1) == 11) ok += 12;
	return ok;
}
