/* blkoverlay: the large objects of blocks that do not enclose one another
 * share the frame's storage.
 *
 * K&R A.4.1: "Automatic objects are local to a block (Par.9.3), and are
 * discarded on exit from the block."  The shape is zsh's (zle_misc.c putprompt), six
 * cases each with a `char tbuf[2048]' of its own: 12 KB of frame laid end to
 * end, 2 KB when they share.
 *
 * bo_pick's eight 2048-byte buffers would be 16 KB, more than a frame may
 * be, so this compiles only if they share.  A block's object and its inner
 * block's are both live at once and must not share: the second check writes
 * the inner one and reads the outer.
 *
 * 14 + 14 + 14 = 42. */
int
bo_sum(p, n)
char *p;
int n;
{
	int s;

	s = 0;
	while (n-- > 0)
		s += *p++;
	return s;
}

int
bo_pick(k)
int k;
{
	int i;

	switch (k) {
	case 0: { char b[2048]; for (i = 0; i < 2048; i++) b[i] = 1; return bo_sum(b, 2048) == 2048; }
	case 1: { char b[2048]; for (i = 0; i < 2048; i++) b[i] = 2; return bo_sum(b, 2048) == 4096; }
	case 2: { char b[2048]; b[0] = 3; return b[0] == 3; }
	case 3: { char b[2048]; b[2047] = 4; return b[2047] == 4; }
	case 4: { char b[2048]; b[0] = 5; return b[0] == 5; }
	case 5: { char b[2048]; b[0] = 6; return b[0] == 6; }
	case 6: { char b[2048]; b[0] = 7; return b[0] == 7; }
	default: { char b[2048]; b[0] = 8; return b[0] == 8; }
	}
}

int
bo_nest()
{
	int i, ok;

	ok = 0;
	{
		char outer[64];

		for (i = 0; i < 64; i++)
			outer[i] = 9;
		{
			char in[64];

			for (i = 0; i < 64; i++)
				in[i] = 1;
			ok = bo_sum(in, 64) == 64;
		}
		{
			char in2[32];

			for (i = 0; i < 32; i++)
				in2[i] = 2;
			ok = ok && bo_sum(in2, 32) == 64;
		}
		ok = ok && bo_sum(outer, 64) == 576;
	}
	return ok;
}

int
main()
{
	int r, k;

	r = 0;
	for (k = 0; k < 8; k++)
		if (!bo_pick(k))
			return 1;
	r += 14;
	if (bo_nest())
		r += 14;
	if (bo_pick(1) && bo_nest())
		r += 14;
	return r;
}
