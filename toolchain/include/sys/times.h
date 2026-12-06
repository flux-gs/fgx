/* SPDX-License-Identifier: BSD-2-Clause
 * SPDX-FileCopyrightText: Copyright (c) 2026 flux and the FGX contributors
 */
/* sys/times.h -- times(3).
 *
 * FGX-Provenance: 2.11BSD usr/sys/h/times.h (7.1 (Berkeley) 6/4/86), vendored
 *   at vendor/2.11BSD/usr/sys/h/times.h.  Copyright (c) 1982, 1986
 *   Regents of the University of California.  All rights reserved.  UCB
 *   notice retained per the BSD license.  The structure is upstream's; the include guard, the
 *   include of <sys/types.h> for time_t and the declaration are FGX's.
 */
#ifndef _SYS_TIMES_H_
#define _SYS_TIMES_H_

#include <sys/types.h>

/*
 * Structure returned by times()
 */
struct tms {
	time_t	tms_utime;		/* user time */
	time_t	tms_stime;		/* system time */
	time_t	tms_cutime;		/* user time, children */
	time_t	tms_cstime;		/* system time, children */
};

int	times();			/* times(tmsp): 0, or -1 */

#endif /* _SYS_TIMES_H_ */
