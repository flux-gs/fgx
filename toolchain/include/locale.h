/* SPDX-License-Identifier: BSD-2-Clause
 * SPDX-FileCopyrightText: Copyright (c) 2026 flux and the FGX contributors
 */
/* locale.h -- setlocale(3).
 *
 * FGX-Provenance: NetBSD 0.9 include/locale.h (5.2 (Berkeley) 2/24/91),
 *   vendored at vendor/netbsd-0-9/include/locale.h.
 *   Copyright (c) 1991 The Regents of the University of California.
 *   All rights reserved.  UCB notice retained per the BSD license.
 *
 * The categories are upstream's.  struct lconv and localeconv(3) are not
 * here: libc has no localeconv.
 */
#ifndef _LOCALE_H_
#define _LOCALE_H_

#ifndef NULL
#define	NULL	0
#endif

#define	LC_ALL		0
#define	LC_COLLATE	1
#define	LC_CTYPE	2
#define	LC_MONETARY	3
#define	LC_NUMERIC	4
#define	LC_TIME		5

#define	_LC_LAST	6		/* marks end */

char	*setlocale(int category, char *locale);

#endif /* _LOCALE_H_ */
