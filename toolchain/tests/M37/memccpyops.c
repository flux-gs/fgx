/* memccpyops: memccpy(3), reached through <memory.h>.
 *
 * 2.11BSD's lib/libc/compat-sys5/memccpy.c copies through the first c and
 * returns the address after its copy, or 0 when the n bytes hold none.  The
 * source is a stack local and the destination a global, so the copy and the
 * returned pointer cross banks.
 *
 * 14 + 14 + 14 = 42. */
#include <memory.h>

char mcc_dst[16];

int
main()
{
	char src[8];
	char *p;
	int r;

	r = 0;
	strcpy(src, "ab:cd");
	p = memccpy(mcc_dst, src, ':', 8);
	if (p == mcc_dst + 3)
		r += 14;
	if (mcc_dst[0] == 'a' && mcc_dst[2] == ':' && mcc_dst[3] == 0)
		r += 14;
	if (memccpy(mcc_dst + 8, src, 'z', 5) == (char *)0 && mcc_dst[12] == 'd')
		r += 14;
	return r;
}
