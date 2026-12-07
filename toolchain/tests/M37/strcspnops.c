/* strcspnops: strcspn(3), and rindex(3) declared by <string.h>.
 *
 * 2.11BSD's lib/libc/string/strcspn.c spans the complement of its second
 * argument: the count of leading characters that are not in it, the whole
 * length when none is.  <string.h> there includes <strings.h>, so rindex
 * returns a pointer to a caller that included only the first.
 *
 * 14 + 14 + 14 = 42. */
#include <string.h>

char scs_line[16];

int
main()
{
	char set[4];
	char *p;
	int r;

	r = 0;
	strcpy(scs_line, "GET /a.b\r\n");
	strcpy(set, "\r\n");
	if (strcspn(scs_line, set) == 8)
		r += 14;
	if (strcspn(scs_line, "xyz") == 10 && strcspn(scs_line, "G") == 0)
		r += 14;
	scs_line[strcspn(scs_line, set)] = 0;
	p = rindex(scs_line, '.');
	if (p == scs_line + 6 && p[1] == 'b')
		r += 14;
	return r;
}
