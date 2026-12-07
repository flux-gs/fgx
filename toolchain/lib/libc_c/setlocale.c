/* SPDX-License-Identifier: BSD-2-Clause
 * SPDX-FileCopyrightText: Copyright (c) 2026 flux and the FGX contributors
 */
/* setlocale.c -- setlocale(3), for the C locale, which is the only one.
 *
 * FGX-Provenance: NetBSD 0.9 lib/libc/locale/setlocale.c
 *   (5.2 (Berkeley) 2/24/91), vendored at
 *   vendor/netbsd-0-9/lib/libc/locale/setlocale.c.  Original work:
 *   Copyright (c) 1991 The Regents of the University of California.
 *   All rights reserved.  UCB notice retained per the BSD license; FGX
 *   changes are BSD-2-Clause (see LICENSE / docs/PROVENANCE.md).
 *
 * FGX delta: "" names the C locale.  ANSI makes "" the implementation's
 * native environment, and the only environment here is C.  Upstream 5.2
 * refuses every name but "C", "" among them, and a program that opens with
 * setlocale(LC_ALL, "") then reports a failure on every run.
 */
#include <locale.h>
#include <string.h>

static char C[] = "C";

/*
 * The setlocale function.
 *
 * Sorry, for now we only accept the C locale.
 */
char *
setlocale(category, locale)
	int category;
	char *locale;
{
	if ((unsigned int)category >= _LC_LAST)
		return (NULL);
	if (locale == NULL || *locale == '\0')
		return (C);
	return(strcmp(locale, C) ? NULL : C);
}
