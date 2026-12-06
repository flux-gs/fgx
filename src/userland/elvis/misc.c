/* SPDX-License-Identifier: LicenseRef-Elvis
 * SPDX-FileCopyrightText: Copyright (c) 2026 flux and the FGX contributors
 *
 * FGX-Provenance: NetBSD-0.9 elvis misc.c
 *   Ported from elvis 1.7 misc.c as vendored in NetBSD 0.9
 *   (vendor/netbsd-0-9/usr.bin/elvis/misc.c), by Steve Kirkendall.
 *   Elvis's terms (its README): "Elvis is freely redistributable, in either
 *   source form or executable form.  There are no restrictions on how you may
 *   use it."  FGX's changes are BSD-2-Clause.
 *
 * VERBATIM EXCEPT IN fetchline(), where the two loops that walk a block a
 * character at a time -- one stepping over the lines before the one wanted,
 * one copying that line out -- find the newline with memchr and move the text
 * with bcopy.  Every line in a block ends in a newline inside the block, which
 * is what the loops they replace rely on too, so BLKSIZE bounds each search.
 * fetchline() runs for every line drawn and every cursor movement.
 */
/* misc.c */

/* Author:
 *	Steve Kirkendall
 *	14407 SW Teal Blvd. #C
 *	Beaverton, OR 97005
 *	kirkenda@cs.pdx.edu
 */


/* This file contains functions which didn't seem happy anywhere else */

#include "config.h"
#include "vi.h"


/* find a particular line & return a pointer to a copy of its text */
char *fetchline(line)
	long	line;	/* line number of the line to fetch */
{
	int		i;
	REG char	*scan;	/* used to search for the line in a BLK */
	long		l;	/* line number counter */
	static BLK	buf;	/* holds ONLY the selected line (as string) */
	REG char	*cpy;	/* used while copying the line */
	static long	nextline;	/* }  These four variables are used */
	static long	chglevel;	/*  } to implement a shortcut when  */
	static char	*nextscan;	/*  } consecutive lines are fetched */
	static long	nextlnum;	/* }                                */

	/* can we do a shortcut? */
	if (changes == chglevel && line == nextline)
	{
		scan = nextscan;
	}
	else
	{
		/* scan lnum[] to determine which block its in */
		for (i = 1; line > lnum[i]; i++)
		{
		}
		nextlnum = lnum[i];

		/* fetch text of the block containing that line */
		scan = blkget(i)->c;

		/* find the line in the block */
		/* FGX: memchr steps over each line */
		for (l = lnum[i - 1]; ++l < line; )
		{
			scan = (char *)memchr(scan, '\n', BLKSIZE) + 1;
		}
	}

	/* copy it into a block by itself, with no newline */
	/* FGX: found by memchr and moved by bcopy */
	i = (char *)memchr(scan, '\n', BLKSIZE) - scan;
	bcopy(scan, buf.c, i);
	cpy = buf.c + i;
	scan += i;
	*cpy = '\0';

	/* maybe speed up the next call to fetchline() ? */
	if (line < nextlnum)
	{
		nextline = line + 1;
		chglevel = changes;
		nextscan = scan + 1;
	}
	else
	{
		nextline = 0;
	}

	/* Calls to fetchline() interfere with calls to pfetch().  Make sure
	 * that pfetch() resets itself on its next invocation.
	 */
	pchgs = 0L;

	/* Return a pointer to the line's text */
	return buf.c;
}


/* error message from the regexp code */
void regerror(txt)
	char	*txt;	/* an error message */
{
	msg("RE error: %s", txt);
}

/* This function is equivelent to the pfetch() macro */
void	pfetch(l)
	long	l;	/* line number of line to fetch */
{
	if(l != pline || changes != pchgs)
	{
		pline = (l);
		ptext = fetchline(pline);
		plen = strlen(ptext);
		pchgs = changes;
	}
}
