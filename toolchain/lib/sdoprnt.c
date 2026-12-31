/* SPDX-License-Identifier: BSD-2-Clause
 * SPDX-FileCopyrightText: Copyright (c) 2026 flux and the FGX contributors
 * FGX-Provenance: 4.3BSD-Reno vendor/4.3BSD-Reno/lib/libc/stdio/doprnt.c
 *   Original work: doprnt.c 5.39 (Berkeley) 6/28/90,
 *	Copyright (c) 1988 Regents of the University of California.
 */
/*
 * sdoprnt -- the small _doprnt, for a static program that prints no floating
 * point.
 *
 * libc's own (libc_c/doprnt.c) is built for speed and serves every dynamic
 * program from the one copy in libc.so.  A static program carries its own
 * copy, so fgx_static links this file, compiled as program source, into one
 * that reaches _doprnt and none of whose units carries fcc's
 * `]__lc_fltused' marker.  Its _doprnt, a definition in the program, shadows
 * libc's (fgx_gc.graph's archive search), and libc's is never reached.
 *
 * What it prints, and the count it returns, are what libc's gives, for every
 * conversion but %e, %f and %g.  Those print a `?' and step over the double,
 * as 2.11BSD's "Fake floating output support for doprnt"
 * (vendor/2.11BSD/usr/lib/libc/pdp/stdio/ffltpr.s) does for a program with no
 * fltused.
 *
 * The layout and the flags are upstream's.  The digits are made as 2.11BSD's
 * are (pdp/stdio/doprnt.s, compute): one loop for every base, by division,
 * the division in assembly.
 * A number is up to four 16-bit words, lowest first, as the caller pushed
 * them, so one path serves int, long and long long.
 */
#include <stdio.h>
#include <stdarg.h>

/* The runtime's cells that carry values into and out of an __asm(). */
extern unsigned __asm_w0, __asm_w1, __asm_w2;

#define	LONGINT		0x01		/* long integer */
#define	ALT		0x08		/* alternate form */
#define	LADJUST		0x10		/* left adjustment */
#define	ZEROPAD		0x20		/* zero (as opposed to blank) pad */
#define	QUADINT		0x80		/* %qd, %lld */

#define	todigit(c)	((c) - '0')
#define	is_digit(c)	((unsigned)todigit(c) <= 9)

/* n bytes from t, or n of the byte at t when `step' is 0. */
static void
out(FILE *fp, char *t, int n, int step)
{
	while (--n >= 0) {
		putc(*t, fp);
		t += step;
	}
}

int
_doprnt(char *fmt, va_list argp, FILE *fp)
{
	char *t;		/* what to print */
	int ch;			/* character from fmt */
	int cnt;		/* return value accumulator */
	int n;			/* random handy integer */
	int base;		/* 8, 10 or 16; 0 for no number */
	int dprec;		/* zeroes a precision adds to a number */
	int flags;
	int prec;		/* precision, or -1 */
	int size;		/* size of converted field or string */
	int top;		/* a number's highest word */
	int width;
	unsigned r;		/* a division's remainder */
	unsigned num[4];
	char pre[2];		/* the sign or the 0x */
	char buf[24];		/* a long long in octal is 22 digits */

	if (fp->_flag & _IORW) {
		fp->_flag |= _IOWRT;
		fp->_flag &= ~(_IOEOF|_IOREAD);
	}
	if ((fp->_flag & _IOWRT) == 0)
		return (EOF);

	for (cnt = 0;; ++fmt) {
		for (t = fmt; (ch = *fmt) && ch != '%'; ++fmt)
			/* void */;
		n = fmt - t;
		out(fp, t, n, 1);
		cnt += n;
		if (!ch)
			return (cnt);

		flags = base = dprec = width = 0;
		prec = -1;
		pre[0] = pre[1] = '\0';
		t = buf;
		size = 1;

rflag:		switch (ch = *++fmt) {
		case '\0':
			return (cnt);
		case ' ':
			if (!pre[0])
				pre[0] = ' ';
			goto rflag;
		case '+':
			pre[0] = '+';
			goto rflag;
		case '#':
			flags |= ALT;
			goto rflag;
		case '0':
			flags |= ZEROPAD;
			goto rflag;
		case '*':
			if ((width = va_arg(argp, int)) >= 0)
				goto rflag;
			width = -width;
			/* FALLTHROUGH */
		case '-':
			flags |= LADJUST;
			goto rflag;
		case '.':
			if (fmt[1] == '*') {
				++fmt;
				n = va_arg(argp, int);
				prec = n < 0 ? -1 : n;
				goto rflag;
			}
			prec = 0;
			while (is_digit(fmt[1]))
				prec = 10 * prec + todigit(*++fmt);
			goto rflag;
		case '1': case '2': case '3': case '4':
		case '5': case '6': case '7': case '8': case '9':
			width = todigit(ch);
			while (is_digit(fmt[1]))
				width = 10 * width + todigit(*++fmt);
			goto rflag;
		case 'l':
			if (flags & LONGINT)
				flags |= QUADINT;
			flags |= LONGINT;
			/* FALLTHROUGH */
		case 'h':		/* a short is an int */
		case 'L':
			goto rflag;
		case 'q':
			flags |= QUADINT;
			goto rflag;
		case 'c':
			buf[0] = va_arg(argp, int);
			pre[0] = '\0';
			break;
		case 's':
			if (!(t = va_arg(argp, char *)))
				t = "(null)";
			for (size = 0; size != prec && t[size]; ++size)
				/* void */;
			pre[0] = '\0';
			break;
		case 'e': case 'E': case 'f': case 'g': case 'G':
			for (n = 0; n < 4; n++)
				(void)va_arg(argp, unsigned);
			buf[0] = '?';
			break;
		case 'n':
			if (flags & LONGINT)
				*va_arg(argp, long *) = cnt;
			else
				*va_arg(argp, int *) = cnt;
			continue;
		case 'D':
			flags |= LONGINT;
			/* FALLTHROUGH */
		case 'd':
		case 'i':
			base = -10;	/* signed */
			break;
		case 'U':
			flags |= LONGINT;
			/* FALLTHROUGH */
		case 'u':
			base = 10;
			break;
		case 'O':
			flags |= LONGINT;
			/* FALLTHROUGH */
		case 'o':
			base = 8;
			break;
		case 'p':
			flags = flags & ~(ALT|QUADINT) | LONGINT;
			/* FALLTHROUGH */
		case 'x':
		case 'X':
			base = 16;
			break;
		default:	/* "%?" prints ? */
			buf[0] = ch;
			pre[0] = '\0';
			width = 0;
			break;
		}

		if (base) {
			top = flags & QUADINT ? 3 : flags & LONGINT ? 1 : 0;
			for (n = 0; n <= top; n++)
				num[n] = va_arg(argp, unsigned);
			if (ch == 'p')		/* a pointer is 24 bits */
				num[1] &= 0xff;
			if (base > 0)
				pre[0] = '\0';
			else {
				base = 10;
				if (num[top] & 0x8000) {	/* negate */
					pre[0] = '-';
					r = 1;
					for (n = 0; n <= top; n++)
						if ((num[n] = ~num[n] + r) != 0)
							r = 0;
				}
			}
			while (top && num[top] == 0)
				top--;
			if (prec >= 0)
				flags &= ~ZEROPAD;
			t = buf + sizeof(buf);
			/* no digits for a zero with a precision of zero */
			if (top || num[0] || prec) {
				/* leading 0x/X only if non-zero */
				if (base == 16 && flags & ALT &&
				    (top || num[0])) {
					pre[0] = '0';
					pre[1] = ch;
				}
				do {
					r = 0;
					/* r:num[n] / base: r is below base, so
					 * 16 shifts and subtractions do it. */
					for (n = top; n >= 0; n--) {
						__asm_w0 = num[n];
						__asm_w1 = r;
						__asm_w2 = base;
						__asm(
						    "LDA __asm_w1",
						    "LDX #16",
						    "@sd_div",
						    "ASL __asm_w0",
						    "ROL",
						    "CMP __asm_w2",
						    "BCC @sd_bit",
						    "SBC __asm_w2",
						    "INC __asm_w0",
						    "@sd_bit",
						    "DEX",
						    "BNE @sd_div",
						    "STA __asm_w1"
						);
						num[n] = __asm_w0;
						r = __asm_w1;
					}
					if (top && num[top] == 0)
						top--;
					*--t = r < 10 ? r + '0' :
					    r - 10 + (ch == 'X' ? 'A' : 'a');
				} while (top || num[0]);
				if (base == 8 && flags & ALT && *t != '0')
					*--t = '0';
			}
			size = buf + sizeof(buf) - t;
			if ((dprec = prec - size) < 0)
				dprec = 0;
		}

		/*
		 * Blanks, the prefix, zeroes, the zeroes of a precision, the
		 * string or number proper, blanks.
		 */
		n = pre[0] == 0 ? 0 : pre[1] == 0 ? 1 : 2;
		width -= n + dprec + size;
		if (width < 0)
			width = 0;
		cnt += n + dprec + size + width;
		if (width && (flags & (LADJUST|ZEROPAD)) == 0)
			out(fp, " ", width, 0);
		if (n)
			out(fp, pre, n, 1);
		if (width && (flags & (LADJUST|ZEROPAD)) == ZEROPAD)
			out(fp, "0", width, 0);
		if (dprec)
			out(fp, "0", dprec, 0);
		out(fp, t, size, 1);
		if (width && flags & LADJUST)
			out(fp, " ", width, 0);
	}
}
