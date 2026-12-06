/* FGX libc -- sys/errno.h.  The error codes, which FGX keeps in <errno.h>
 * and this forwards to.
 *
 * 2.11BSD has the codes at `/usr/include/errno.h' for userland and at
 * `usr/sys/h/errno.h' for the kernel, and `/usr/include/sys' is the kernel's
 * h/ directory, so <sys/errno.h> and <errno.h> are the same content there.
 * FGX has one file, and this is how the sys/ spelling reaches it.
 */
#ifndef _SYS_ERRNO_H
#define _SYS_ERRNO_H

#include <errno.h>

#endif /* _SYS_ERRNO_H */
