/* #if arithmetic is long: K&R A.12.5, "each integer constant is considered to
 * be suffixed with L, so that all arithmetic is taken to be long or unsigned
 * long."  0xFFFF and 0177777, unsigned ints elsewhere, are signed there. */
int main(void)
{
#if !(-1 < 0xFFFF)
	return 1;
#endif
#if !(-1 < 0177777)
	return 2;
#endif
#if !(-0x8000 < 0)
	return 3;
#endif
#if !(~0xFFFF < 0)
	return 4;
#endif
#if !(-1 / 0x8000 == 0)
	return 5;
#endif
#if -1 < 1U
	return 6;
#endif
#if -1 < 0xFFFFU
	return 7;
#endif
	if (-1 < 0xFFFF) return 8;	/* an unsigned int here (A.2.5.1) */
	return 42;
}
