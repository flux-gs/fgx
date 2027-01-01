/* execbig NAME - an exec refused for its argument list, and life after it.
 *
 * Eighty thousand bytes of arguments are past what a stack can hold, so execv
 * must come back with E2BIG, and the program it comes back to runs on: it
 * sleeps, which lets the kernel park its stack for somebody else's.  Three
 * times over.  Output: "NAME whole", or "NAME FAIL <errno>".
 */
#include <stdio.h>
#include <string.h>
#include <unistd.h>
#include <errno.h>

static char s[201];
static char *v[401];

int main(int argc, char **argv)
{
    int i;

    memset(s, 'x', 200);
    for (i = 0; i < 400; i++)
        v[i] = s;
    for (i = 0; i < 3; i++) {
        execv("/bin/echo", v);
        if (errno != E2BIG) { printf("%s FAIL %d\n", argv[1], errno); return 1; }
        sleep(1);
    }
    printf("%s whole\n", argv[1]);
    return 0;
}
