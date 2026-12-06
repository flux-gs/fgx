/* SPDX-License-Identifier: BSD-2-Clause
 * SPDX-FileCopyrightText: Copyright (c) 2026 flux and the FGX contributors
 * FGX-Provenance: FreeBSD 2.2.8 vendor/FreeBSD-2.2.8/lib/libcalendar/calendar.h
 *   (1.3.2.1, 1998/01/12).  Original work: Copyright (c) 1997 Wolfgang Helbig.
 *   Its notice is kept below; FGX changes are BSD-2-Clause (see LICENSE /
 *   docs/PROVENANCE.md).
 *
 * calendar(3): the declarations of libcalendar.
 *
 * FGX delta: a day number is a long.  It counts days from March 1st of
 * year zero, 740,000 of them by 2026, and FreeBSD keeps it in a 32-bit int;
 * the int here is 16 bits.
 */
/*-
 * Copyright (c) 1997 Wolfgang Helbig
 * All rights reserved.
 *
 * Redistribution and use in source and binary forms, with or without
 * modification, are permitted provided that the following conditions
 * are met:
 * 1. Redistributions of source code must retain the above copyright
 *    notice, this list of conditions and the following disclaimer.
 * 2. Redistributions in binary form must reproduce the above copyright
 *    notice, this list of conditions and the following disclaimer in the
 *    documentation and/or other materials provided with the distribution.
 *
 * THIS SOFTWARE IS PROVIDED BY THE AUTHOR AND CONTRIBUTORS ``AS IS'' AND
 * ANY EXPRESS OR IMPLIED WARRANTIES, INCLUDING, BUT NOT LIMITED TO, THE
 * IMPLIED WARRANTIES OF MERCHANTABILITY AND FITNESS FOR A PARTICULAR PURPOSE
 * ARE DISCLAIMED.  IN NO EVENT SHALL THE AUTHOR OR CONTRIBUTORS BE LIABLE
 * FOR ANY DIRECT, INDIRECT, INCIDENTAL, SPECIAL, EXEMPLARY, OR CONSEQUENTIAL
 * DAMAGES (INCLUDING, BUT NOT LIMITED TO, PROCUREMENT OF SUBSTITUTE GOODS
 * OR SERVICES; LOSS OF USE, DATA, OR PROFITS; OR BUSINESS INTERRUPTION)
 * HOWEVER CAUSED AND ON ANY THEORY OF LIABILITY, WHETHER IN CONTRACT, STRICT
 * LIABILITY, OR TORT (INCLUDING NEGLIGENCE OR OTHERWISE) ARISING IN ANY WAY
 * OUT OF THE USE OF THIS SOFTWARE, EVEN IF ADVISED OF THE POSSIBILITY OF
 * SUCH DAMAGE.
 *
 *	$Id: calendar.h,v 1.3.2.1 1998/01/12 05:11:19 obrien Exp $
 */
struct date {
	int y;	/* year */
	int m;	/* month */
	int d;	/* day */
};

struct date	*easterg(int _year, struct date *_dt);
struct date	*easterog(int _year, struct date *_dt);
struct date	*easteroj(int _year, struct date *_dt);
struct date	*gdate(long _nd, struct date *_dt);
struct date	*jdate(long _nd, struct date *_dt);
long		 ndaysg(struct date *_dt);
long		 ndaysj(struct date *_dt);
int		 week(long _nd, int *_year);
int		 weekday(long _nd);
