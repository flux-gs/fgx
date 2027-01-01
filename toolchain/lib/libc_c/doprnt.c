/* SPDX-License-Identifier: BSD-2-Clause
 * SPDX-FileCopyrightText: Copyright (c) 2026 flux and the FGX contributors
 * FGX-Provenance: 4.3BSD-Reno vendor/4.3BSD-Reno/lib/libc/stdio/doprnt.c
 *   Original work: doprnt.c 5.39 (Berkeley) 6/28/90,
 *	Copyright (c) 1988 Regents of the University of California.
 */
/* _doprnt, the printf engine: upstream's body, writing into the FILE's
 * buffer through putc and bcopy.  The #include lines are the aggregate's
 * (libc_c.c).  FGX deltas:
 * - ARG casts the plain int to its basetype.  Upstream's int is 32 bits, so
 *   `va_arg(argp, int)' into a u_long is the same either way; here it is 16,
 *   and %x of 0xffff sign-extended to ffffffff.
 * - %qd and %lld are 64-bit (QUADINT), from netbsd-0-9's vfprintf.c, which
 *   is 4.4BSD's: the four words are divided in place, 32 bits at a time,
 *   because this pile cannot reach the long long runtime.
 * - The %e/%f/%g digits are __lc_pf_float's, with cvt's interface: fltpr.c,
 *   cvt itself is double arithmetic.  A static program that prints no
 *   float takes toolchain/lib/sdoprnt.c in place of this file, as 2.11BSD
 *   splits pdp/stdio/fltpr.s from doprnt.s so that a program with no
 *   floating point loads none.
 * - The [diouxX] digits are 4.4BSD's (netbsd-0-9 vfprintf.c): octal and
 *   hex by mask and shift, decimal by a loop that leaves the last digit
 *   undivided.  A decimal value that fits in 16 bits finishes in u_int,
 *   where the division is the machine's word, not a 32-bit routine.
 *   Each decimal digit costs one division, not a division and a modulus:
 *   it is the value less ten times the quotient, by two shifts and an add.
 * - %s's memchr is <string.h>'s: upstream's block-scope `char *memchr()'
 *   hid the prototype, and prec, an int, went where a size_t is read.
 * - `*buf = '\0'', where upstream assigns NULL, which is a pointer here.
 * - A precision on [diouxX] counts digits, K&R B1.2: "the number of digits
 *   to be printed for an integer (leading 0s will be added to make up the
 *   necessary width)".  Upstream, and 4.4BSD after it, count the sign and
 *   the 0x prefix as part of that number.
 * - A run of ordinary characters is found first and copied at once, and
 *   padding is one memset, when the buffer has the room: 4.4BSD's shape
 *   (netbsd-0-9 vfprintf.c scans to the `%' and PRINTs the run, and PADs
 *   from a block of blanks).  Its is_digit reads a width or precision in
 *   place of isascii and isdigit.
 * - The common conversions on a fully buffered stream or a string are an
 *   assembly loop at the head of the format loop, which the comment there
 *   describes.  2.11BSD's own _doprnt is assembly (pdp/stdio/doprnt.s),
 *   with this loop's shape: copy to the `%', read the specification,
 *   convert, pad.
 * - The cases a format uses most (s, d, a width, -, a precision, l, u, c)
 *   stand first in the switch.  The compiler tests the cases in the order
 *   they are written.
 */
/* 11-bit exponent (VAX G floating point) is 308 decimal digits */
#define	MAXEXP		308
/* 128 bit fraction takes up 39 decimal digits; max reasonable precision */
#define	MAXFRACT	39

#define	DEFPREC		6

#define	BUF		(MAXEXP+MAXFRACT+1)	/* + decimal point */

#define	PUTC(ch)	(void) putc(ch, fp)

#define ARG(basetype) \
	_ulong = flags&LONGINT ? va_arg(argp, long basetype) : \
	    flags&SHORTINT ? (short basetype)va_arg(argp, int) : \
	    (basetype)va_arg(argp, int)

#define	todigit(c)	((c) - '0')
#define	is_digit(c)	((unsigned)todigit(c) <= 9)
#define	tochar(n)	((n) + '0')

/* FGX: n bytes from t, and n copies of one byte, in one move when the buffer
 * has the room; through putc when not.  A line-buffered stream counts down
 * from zero, as putc's own test has it (<stdio.h>), and takes a newline
 * through putc, which is what writes the line out. */
#define	ROOM() \
	(fp->_flag & _IOLBF ? -(fp->_cnt - n) < fp->_bufsiz : fp->_cnt - n >= 0)
#define	PRINT() \
	if (ROOM() && \
	    ((fp->_flag & _IOLBF) == 0 || memchr(t, '\n', n) == 0)) { \
		fp->_cnt -= n; \
		bcopy(t, (char *)fp->_ptr, n); \
		fp->_ptr += n; \
	} else \
		while (--n >= 0) \
			PUTC(*t++)
#define	PAD(howmany, with) \
	if ((n = (howmany)) > 0) { \
		if (ROOM()) { \
			fp->_cnt -= n; \
			memset((char *)fp->_ptr, with, n); \
			fp->_ptr += n; \
		} else \
			while (--n >= 0) \
				PUTC(with); \
	}

#define	LONGINT		0x01		/* long integer */
#define	LONGDBL		0x02		/* long double; unimplemented */
#define	SHORTINT	0x04		/* short integer */
#define	ALT		0x08		/* alternate form */
#define	LADJUST		0x10		/* left adjustment */
#define	ZEROPAD		0x20		/* zero (as opposed to blank) pad */
#define	HEXPREFIX	0x40		/* add 0x or 0X prefix */
#define	QUADINT		0x80		/* FGX: %qd, %lld */

int	__lc_pf_float(double, int, int, char *, int, char *, char *);

/* FGX: a quad's four words, lowest first, as the caller pushed them. */
#define	QARG() \
	for (n = 0; n < 4; n++) \
		_quad[n] = va_arg(argp, unsigned)
#define	QNONZERO()	(_quad[0] | _quad[1] | _quad[2] | _quad[3])

/* A 64-bit value as four 16-bit words, w[0] lowest, divided in place by base
 * (8, 10 or 16); the remainder is returned.  Each step divides a value below
 * base * 65536, so it stays in 32 bits. */
static int
__lc_pf_qdiv(w, base)
	unsigned *w;
	int base;
{
	unsigned long cur, r;
	int i;

	r = 0;
	for (i = 3; i >= 0; i--) {
		cur = (r << 16) | w[i];
		w[i] = (unsigned)(cur / base);
		r = cur % base;
	}
	return ((int)r);
}

_doprnt(fmt0, argp, fp)
	u_char *fmt0;
	va_list argp;
	register FILE *fp;
{
	register u_char *fmt;	/* format string */
	register int ch;	/* character from fmt */
	register int cnt;	/* return value accumulator */
	register int n;		/* random handy integer */
	register char *t;	/* buffer pointer */
	u_long _ulong;		/* integer arguments %[diouxX] */
	u_int _uint;		/* FGX: _ulong once it fits in 16 bits */
	u_long _lq;		/* FGX: a decimal quotient, 32 bits */
	u_int _iq;		/* FGX: and 16 */
	unsigned _quad[4];	/* FGX: %q[diouxX] */
	int base;		/* base for [diouxX] conversion */
	int dprec;		/* decimal precision in [diouxX] */
	int fieldsz;		/* field size expanded by sign, etc */
	int flags;		/* flags as above */
	int fpprec;		/* `extra' floating precision in [eEfgG] */
	int prec;		/* precision from format (%.3d), or -1 */
	int realsz;		/* field size expanded by decimal precision */
	int size;		/* size of converted field or string */
	int width;		/* width from format (%8d), or 0 */
	char sign;		/* sign prefix (' ', '+', '-', or \0) */
	char softsign;		/* temporary negative sign for floats */
	char *digs;		/* digits for [diouxX] conversion */
	char buf[BUF];		/* space for %c, %[diouxX], %[eEfgG] */

	if (fp->_flag & _IORW) {
		fp->_flag |= _IOWRT;
		fp->_flag &= ~(_IOEOF|_IOREAD);
	}
	if ((fp->_flag & _IOWRT) == 0)
		return (EOF);

	fmt = fmt0;
	digs = "0123456789abcdef";
	for (cnt = 0;; ++fmt) {
		/*
		 * FGX: the conversions most formats are made of, straight
		 * into the buffer.  It takes ordinary characters and %s, %c,
		 * %d, %i, %u, %ld, %lu and %%, with -, 0, a width and a
		 * precision on a string, for as long as the buffer has room for
		 * each whole field; a number may have a precision too.  It
		 * stops at the first thing it does not take -- any other
		 * flag or conversion, a precision of zero on a number, a
		 * null string, a field that does not fit -- with
		 * fmt and argp where that begins, and the C below does that
		 * one as it does every one on a line-buffered or unbuffered
		 * stream.  What it writes is what the C would write.
		 *
		 * The registers: c_strcmp_a the format, c_strcmp_b the
		 * output, _fcc_ptr the arguments, _fcc_fp a string,
		 * _fcc_long_b_lo/_hi a number, _fcc_long_hi the width and
		 * then "a digit has been written", _fcc_ptr2 the body's
		 * length and +2 the padding.  __asm_w0 is the precision
		 * ( for none) and on the way out the count written,
		 * and for a number the zeroes its precision adds,
		 * __asm_w1 the room left, __asm_w2 the flags: 1 -, 2 0, 4 l,
		 * 8 negative, $10 a four-byte argument, $20 a character,
		 * $40 a number.  A decimal number is written from its first
		 * digit by taking each power of ten off it, so nothing
		 * divides.
		 */
		if ((fp->_flag & (_IOLBF|_IONBF)) == 0 && fp->_cnt > 0) {
			__asm_p0 = (char *)fp->_ptr;
			__asm(
			    "LDA __asm_p0",
			    "STA c_strcmp_b",
			    "SEP #$20",
			    "MX %10",
			    "LDA __asm_p0+2",
			    "STA c_strcmp_b+2",
			    "REP #$20",
			    "MX %00"
			);
			__asm_p0 = (char *)fmt;
			__asm_p1 = (char *)argp;
			__asm_w1 = fp->_cnt;
			__asm(
			    "LDA __asm_p0",
			    "STA c_strcmp_a",
			    "LDA __asm_p1",
			    "STA _fcc_ptr",
			    "LDA __asm_p1+2",
			    "STA _fcc_ptr+2",
			    "SEP #$20",
			    "MX %10",
			    "LDA __asm_p0+2",
			    "STA c_strcmp_a+2",
			    "REP #$20",
			    "MX %00",
			    "LDA c_strcmp_b",
			    "PHA",	/* where the output began */
			    "@pf_top",
			    "LDA __asm_w1",
			    "BNE @pf_j1",
			    "BRL @pf_exit",
			    "@pf_j1",
			    "SEP #$20",
			    "MX %10",
			    "LDY #0",
			    "@pf_lit",
			    "LDA [c_strcmp_a],Y",
			    "BEQ @pf_lite",
			    "CMP #$25",
			    "BEQ @pf_lite",
			    "STA [c_strcmp_b],Y",
			    "INY",
			    "CPY __asm_w1",
			    "BNE @pf_lit",
			    "@pf_lite",
			    "REP #$20",
			    "MX %00",
			    "TYA",
			    "BEQ @pf_pct",
			    "CLC",
			    "ADC c_strcmp_a",
			    "STA c_strcmp_a",
			    "TYA",
			    "CLC",
			    "ADC c_strcmp_b",
			    "STA c_strcmp_b",
			    "TYA",
			    "EOR #$FFFF",
			    "SEC",
			    "ADC __asm_w1",
			    "STA __asm_w1",
			    "@pf_pct",
			    "LDA [c_strcmp_a]",
			    "AND #$00FF",
			    "CMP #$25",
			    "BEQ @pf_j2",	/* the end, or no room left */
			    "BRL @pf_exit",
			    "@pf_j2",
			    "STZ __asm_w2",
			    "STZ _fcc_long_hi",
			    "LDA #$FFFF",
			    "STA __asm_w0",
			    "LDY #1",
			    "@pf_flag",
			    "LDA [c_strcmp_a],Y",
			    "AND #$00FF",
			    "CMP #$2D",
			    "BNE @pf_f0",
			    "LDA #1",
			    "TSB __asm_w2",	/* - */
			    "INY",
			    "BRA @pf_flag",
			    "@pf_f0",
			    "CMP #$30",
			    "BNE @pf_wid",
			    "LDA #2",
			    "TSB __asm_w2",	/* 0 */
			    "INY",
			    "BRA @pf_flag",
			    "@pf_wid",
			    "SEC",
			    "SBC #$30",
			    "CMP #10",
			    "BCS @pf_dot",
			    "PHA",
			    "LDA _fcc_long_hi",
			    "ASL",
			    "ASL",
			    "CLC",
			    "ADC _fcc_long_hi",
			    "ASL",
			    "STA _fcc_long_hi",
			    "PLA",
			    "CLC",
			    "ADC _fcc_long_hi",
			    "STA _fcc_long_hi",
			    "INY",
			    "LDA [c_strcmp_a],Y",
			    "AND #$00FF",
			    "BRA @pf_wid",
			    "@pf_dot",	/* A is the character less '0' from here to the dispatch */
			    "CMP #$FFFE",
			    "BNE @pf_len",
			    "STZ __asm_w0",
			    "@pf_prec",
			    "INY",
			    "LDA [c_strcmp_a],Y",
			    "AND #$00FF",
			    "SEC",
			    "SBC #$30",
			    "CMP #10",
			    "BCS @pf_len",
			    "PHA",
			    "LDA __asm_w0",
			    "ASL",
			    "ASL",
			    "CLC",
			    "ADC __asm_w0",
			    "ASL",
			    "STA __asm_w0",
			    "PLA",
			    "CLC",
			    "ADC __asm_w0",
			    "STA __asm_w0",
			    "BRA @pf_prec",
			    "@pf_len",
			    "CMP #$3C",
			    "BNE @pf_conv",
			    "LDA #4",
			    "TSB __asm_w2",	/* l */
			    "INY",
			    "LDA [c_strcmp_a],Y",
			    "AND #$00FF",
			    "SEC",
			    "SBC #$30",
			    "@pf_conv",
			    "PHY",	/* the conversion character's index */
			    "CMP #$43",
			    "BNE @pf_ns",
			    "LDA [_fcc_ptr]",
			    "STA _fcc_fp",
			    "LDY #2",
			    "LDA [_fcc_ptr],Y",
			    "STA _fcc_fp+2",
			    "ORA _fcc_fp",
			    "BNE @pf_j3",	/* a null pointer prints (null) */
			    "BRL @pf_quit",
			    "@pf_j3",
			    "LDA #$10",
			    "TSB __asm_w2",	/* a four-byte argument */
			    "LDY #0",
			    "CPY __asm_w0",
			    "BEQ @pf_sn",
			    "SEP #$20",
			    "MX %10",
			    "@pf_sl",
			    "LDA [_fcc_fp],Y",
			    "BEQ @pf_sle",
			    "INY",
			    "CPY __asm_w0",
			    "BNE @pf_sl",
			    "@pf_sle",
			    "REP #$20",
			    "MX %00",
			    "@pf_sn",
			    "STY _fcc_ptr2",
			    "BRL @pf_field",
			    "@pf_ns",
			    "CMP #$33",
			    "BNE @pf_nc",
			    "LDA #$20",
			    "TSB __asm_w2",	/* a character */
			    "LDA [_fcc_ptr]",
			    "STA _fcc_long_b_lo",
			    "LDA #1",
			    "STA _fcc_ptr2",
			    "BRL @pf_field",
			    "@pf_nc",
			    "CMP #$FFF5",
			    "BNE @pf_np",
			    "LDA __asm_w1",
			    "BNE @pf_j4",
			    "BRL @pf_quit",
			    "@pf_j4",
			    "DEC __asm_w1",
			    "SEP #$20",
			    "MX %10",
			    "LDA #$25",
			    "STA [c_strcmp_b]",
			    "REP #$20",
			    "MX %00",
			    "INC c_strcmp_b",
			    "BRL @pf_next",
			    "@pf_np",
			    "CMP #$45",
			    "BNE @pf_nu",
			    "LDA __asm_w0",
			    "BNE @pf_j5",	/* a precision of none: perhaps no digit at all */
			    "BRL @pf_quit",
			    "@pf_j5",
			    "INC",
			    "BEQ @pf_u0",
			    "LDA #2",
			    "TRB __asm_w2",	/* a precision turns the 0 flag off */
			    "@pf_u0",
			    "LDA [_fcc_ptr]",
			    "STA _fcc_long_b_lo",
			    "STZ _fcc_long_b_hi",
			    "LDA #4",
			    "BIT __asm_w2",
			    "BEQ @pf_num",
			    "LDY #2",
			    "LDA [_fcc_ptr],Y",
			    "STA _fcc_long_b_hi",
			    "LDA #$10",
			    "TSB __asm_w2",
			    "BRA @pf_num",
			    "@pf_nu",
			    "CMP #$34",
			    "BEQ @pf_d",
			    "CMP #$39",
			    "BEQ @pf_d",
			    "@pf_quit",	/* not one of these: the C below has it */
			    "PLY",
			    "BRL @pf_exit",
			    "@pf_d",
			    "LDA __asm_w0",
			    "BEQ @pf_quit",
			    "INC",
			    "BEQ @pf_d0",
			    "LDA #2",
			    "TRB __asm_w2",
			    "@pf_d0",
			    "STZ _fcc_long_b_hi",
			    "LDA [_fcc_ptr]",
			    "STA _fcc_long_b_lo",
			    "BPL @pf_d1",
			    "DEC _fcc_long_b_hi",
			    "@pf_d1",
			    "LDA #4",
			    "BIT __asm_w2",
			    "BEQ @pf_d2",
			    "LDY #2",
			    "LDA [_fcc_ptr],Y",
			    "STA _fcc_long_b_hi",
			    "LDA #$10",
			    "TSB __asm_w2",
			    "@pf_d2",
			    "LDA _fcc_long_b_hi",
			    "BPL @pf_num",
			    "LDA #0",
			    "SEC",
			    "SBC _fcc_long_b_lo",
			    "STA _fcc_long_b_lo",
			    "LDA #0",
			    "SBC _fcc_long_b_hi",
			    "STA _fcc_long_b_hi",
			    "LDA #8",
			    "TSB __asm_w2",	/* negative */
			    "@pf_num",
			    "LDA #$40",
			    "TSB __asm_w2",	/* a number */
			    "LDX #1",
			    "LDA _fcc_long_b_hi",
			    "BNE @pf_n32",
			    "LDA _fcc_long_b_lo",
			    "CMP #10",
			    "BCC @pf_nd",
			    "INX",
			    "CMP #100",
			    "BCC @pf_nd",
			    "INX",
			    "CMP #1000",
			    "BCC @pf_nd",
			    "INX",
			    "CMP #10000",
			    "BCC @pf_nd",
			    "INX",
			    "@pf_nd",
			    "STX _fcc_ptr2",
			    "LDA __asm_w0",
			    "INC",
			    "BEQ @pf_nz",
			    "DEC",
			    "SEC",
			    "SBC _fcc_ptr2",	/* the precision counts digits */
			    "BCS @pf_nw",
			    "LDA #0",
			    "@pf_nw",
			    "STA __asm_w0",	/* zeroes the precision adds */
			    "CLC",
			    "ADC _fcc_ptr2",
			    "STA _fcc_ptr2",
			    "BRL @pf_field",
			    "@pf_nz",
			    "STZ __asm_w0",
			    "BRL @pf_field",
			    "@pf_n32",
			    "LDX #5",
			    "LDA _fcc_long_b_lo",
			    "CMP #$86A0",
			    "LDA _fcc_long_b_hi",
			    "SBC #$0001",
			    "BCC @pf_n32e",
			    "INX",
			    "LDA _fcc_long_b_lo",
			    "CMP #$4240",
			    "LDA _fcc_long_b_hi",
			    "SBC #$000F",
			    "BCC @pf_n32e",
			    "INX",
			    "LDA _fcc_long_b_lo",
			    "CMP #$9680",
			    "LDA _fcc_long_b_hi",
			    "SBC #$0098",
			    "BCC @pf_n32e",
			    "INX",
			    "LDA _fcc_long_b_lo",
			    "CMP #$E100",
			    "LDA _fcc_long_b_hi",
			    "SBC #$05F5",
			    "BCC @pf_n32e",
			    "INX",
			    "LDA _fcc_long_b_lo",
			    "CMP #$CA00",
			    "LDA _fcc_long_b_hi",
			    "SBC #$3B9A",
			    "BCC @pf_n32e",
			    "INX",
			    "@pf_n32e",
			    "BRL @pf_nd",
			    "@pf_field",	/* _fcc_ptr2 holds the body's length */
			    "LDA #8",
			    "AND __asm_w2",
			    "BEQ @pf_fz",
			    "LDA #1",
			    "@pf_fz",
			    "CLC",
			    "ADC _fcc_ptr2",
			    "STA _fcc_ptr2+2",
			    "CMP _fcc_long_hi",
			    "BCS @pf_nopad",
			    "LDA _fcc_long_hi",
			    "SEC",
			    "SBC _fcc_ptr2+2",
			    "STA _fcc_ptr2+2",
			    "LDA _fcc_long_hi",
			    "BRA @pf_tot",
			    "@pf_nopad",
			    "STZ _fcc_ptr2+2",
			    "@pf_tot",	/* A is the whole field */
			    "TAX",
			    "CPX __asm_w1",
			    "BEQ @pf_fits",
			    "BCC @pf_j6",	/* it does not fit: leave it whole */
			    "BRL @pf_quit",
			    "@pf_j6",
			    "@pf_fits",
			    "TXA",
			    "EOR #$FFFF",
			    "SEC",
			    "ADC __asm_w1",
			    "STA __asm_w1",
			    "LDA __asm_w2",
			    "AND #3",
			    "BNE @pf_e1",
			    "LDX _fcc_ptr2+2",
			    "BEQ @pf_e1",
			    "SEP #$20",
			    "MX %10",
			    "LDA #$20",
			    "LDY #0",
			    "@pf_fa",
			    "STA [c_strcmp_b],Y",
			    "INY",
			    "DEX",
			    "BNE @pf_fa",
			    "REP #$20",
			    "MX %00",
			    "TYA",
			    "CLC",
			    "ADC c_strcmp_b",
			    "STA c_strcmp_b",
			    "@pf_e1",
			    "LDA #8",
			    "BIT __asm_w2",
			    "BEQ @pf_e2",
			    "SEP #$20",
			    "MX %10",
			    "LDA #$2D",
			    "STA [c_strcmp_b]",
			    "REP #$20",
			    "MX %00",
			    "INC c_strcmp_b",
			    "@pf_e2",
			    "LDA __asm_w2",
			    "AND #3",
			    "CMP #2",
			    "BNE @pf_e3",
			    "LDX _fcc_ptr2+2",
			    "BEQ @pf_e3",
			    "SEP #$20",
			    "MX %10",
			    "LDA #$30",
			    "LDY #0",
			    "@pf_fb",
			    "STA [c_strcmp_b],Y",
			    "INY",
			    "DEX",
			    "BNE @pf_fb",
			    "REP #$20",
			    "MX %00",
			    "TYA",
			    "CLC",
			    "ADC c_strcmp_b",
			    "STA c_strcmp_b",
			    "@pf_e3",
			    "LDA #$40",
			    "BIT __asm_w2",
			    "BEQ @pf_j7",
			    "BRL @pf_dec",
			    "@pf_j7",
			    "LDA #$20",
			    "BIT __asm_w2",
			    "BNE @pf_chr",
			    "LDY #0",
			    "LDA _fcc_ptr2",
			    "LSR",
			    "BEQ @pf_cb",
			    "TAX",	/* two bytes at a time */
			    "@pf_cp",
			    "LDA [_fcc_fp],Y",
			    "STA [c_strcmp_b],Y",
			    "INY",
			    "INY",
			    "DEX",
			    "BNE @pf_cp",
			    "@pf_cb",
			    "LDA _fcc_ptr2",
			    "LSR",
			    "BCC @pf_cd",
			    "SEP #$20",
			    "MX %10",
			    "LDA [_fcc_fp],Y",
			    "STA [c_strcmp_b],Y",
			    "REP #$20",
			    "MX %00",
			    "INY",
			    "@pf_cd",
			    "TYA",
			    "CLC",
			    "ADC c_strcmp_b",
			    "STA c_strcmp_b",
			    "@pf_e4a",
			    "BRL @pf_e4",
			    "@pf_chr",
			    "SEP #$20",
			    "MX %10",
			    "LDA _fcc_long_b_lo",
			    "STA [c_strcmp_b]",
			    "REP #$20",
			    "MX %00",
			    "INC c_strcmp_b",
			    "BRL @pf_e4",
			    "@pf_dec",
			    "LDX __asm_w0",
			    "BEQ @pf_dz",
			    "SEP #$20",
			    "MX %10",
			    "LDA #$30",
			    "LDY #0",
			    "@pf_fd",
			    "STA [c_strcmp_b],Y",
			    "INY",
			    "DEX",
			    "BNE @pf_fd",
			    "REP #$20",
			    "MX %00",
			    "TYA",
			    "CLC",
			    "ADC c_strcmp_b",
			    "STA c_strcmp_b",
			    "@pf_dz",
			    "STZ _fcc_long_hi",	/* no digit yet */
			    "LDA _fcc_long_b_hi",
			    "BNE @pf_j8",
			    "BRL @pf_d16",
			    "@pf_j8",
			    "LDX #$30",
			    "@pf_ql0",
			    "LDA _fcc_long_b_lo",
			    "CMP #$CA00",
			    "LDA _fcc_long_b_hi",
			    "SBC #$3B9A",
			    "BCC @pf_rl0",
			    "STA _fcc_long_b_hi",
			    "LDA _fcc_long_b_lo",
			    "SEC",
			    "SBC #$CA00",
			    "STA _fcc_long_b_lo",
			    "INX",
			    "BRA @pf_ql0",
			    "@pf_rl0",
			    "CPX #$30",
			    "BNE @pf_wl0",
			    "LDA _fcc_long_hi",
			    "BEQ @pf_sl0",	/* a leading zero */
			    "@pf_wl0",
			    "SEP #$20",
			    "MX %10",
			    "TXA",
			    "STA [c_strcmp_b]",
			    "REP #$20",
			    "MX %00",
			    "INC c_strcmp_b",
			    "INC _fcc_long_hi",
			    "@pf_sl0",
			    "LDX #$30",
			    "@pf_ql1",
			    "LDA _fcc_long_b_lo",
			    "CMP #$E100",
			    "LDA _fcc_long_b_hi",
			    "SBC #$05F5",
			    "BCC @pf_rl1",
			    "STA _fcc_long_b_hi",
			    "LDA _fcc_long_b_lo",
			    "SEC",
			    "SBC #$E100",
			    "STA _fcc_long_b_lo",
			    "INX",
			    "BRA @pf_ql1",
			    "@pf_rl1",
			    "CPX #$30",
			    "BNE @pf_wl1",
			    "LDA _fcc_long_hi",
			    "BEQ @pf_sl1",	/* a leading zero */
			    "@pf_wl1",
			    "SEP #$20",
			    "MX %10",
			    "TXA",
			    "STA [c_strcmp_b]",
			    "REP #$20",
			    "MX %00",
			    "INC c_strcmp_b",
			    "INC _fcc_long_hi",
			    "@pf_sl1",
			    "LDX #$30",
			    "@pf_ql2",
			    "LDA _fcc_long_b_lo",
			    "CMP #$9680",
			    "LDA _fcc_long_b_hi",
			    "SBC #$0098",
			    "BCC @pf_rl2",
			    "STA _fcc_long_b_hi",
			    "LDA _fcc_long_b_lo",
			    "SEC",
			    "SBC #$9680",
			    "STA _fcc_long_b_lo",
			    "INX",
			    "BRA @pf_ql2",
			    "@pf_rl2",
			    "CPX #$30",
			    "BNE @pf_wl2",
			    "LDA _fcc_long_hi",
			    "BEQ @pf_sl2",	/* a leading zero */
			    "@pf_wl2",
			    "SEP #$20",
			    "MX %10",
			    "TXA",
			    "STA [c_strcmp_b]",
			    "REP #$20",
			    "MX %00",
			    "INC c_strcmp_b",
			    "INC _fcc_long_hi",
			    "@pf_sl2",
			    "LDX #$30",
			    "@pf_ql3",
			    "LDA _fcc_long_b_lo",
			    "CMP #$4240",
			    "LDA _fcc_long_b_hi",
			    "SBC #$000F",
			    "BCC @pf_rl3",
			    "STA _fcc_long_b_hi",
			    "LDA _fcc_long_b_lo",
			    "SEC",
			    "SBC #$4240",
			    "STA _fcc_long_b_lo",
			    "INX",
			    "BRA @pf_ql3",
			    "@pf_rl3",
			    "CPX #$30",
			    "BNE @pf_wl3",
			    "LDA _fcc_long_hi",
			    "BEQ @pf_sl3",	/* a leading zero */
			    "@pf_wl3",
			    "SEP #$20",
			    "MX %10",
			    "TXA",
			    "STA [c_strcmp_b]",
			    "REP #$20",
			    "MX %00",
			    "INC c_strcmp_b",
			    "INC _fcc_long_hi",
			    "@pf_sl3",
			    "LDX #$30",
			    "@pf_ql4",
			    "LDA _fcc_long_b_lo",
			    "CMP #$86A0",
			    "LDA _fcc_long_b_hi",
			    "SBC #$0001",
			    "BCC @pf_rl4",
			    "STA _fcc_long_b_hi",
			    "LDA _fcc_long_b_lo",
			    "SEC",
			    "SBC #$86A0",
			    "STA _fcc_long_b_lo",
			    "INX",
			    "BRA @pf_ql4",
			    "@pf_rl4",
			    "CPX #$30",
			    "BNE @pf_wl4",
			    "LDA _fcc_long_hi",
			    "BEQ @pf_sl4",	/* a leading zero */
			    "@pf_wl4",
			    "SEP #$20",
			    "MX %10",
			    "TXA",
			    "STA [c_strcmp_b]",
			    "REP #$20",
			    "MX %00",
			    "INC c_strcmp_b",
			    "INC _fcc_long_hi",
			    "@pf_sl4",
			    "LDX #$30",
			    "@pf_ql5",
			    "LDA _fcc_long_b_lo",
			    "CMP #$2710",
			    "LDA _fcc_long_b_hi",
			    "SBC #$0000",
			    "BCC @pf_rl5",
			    "STA _fcc_long_b_hi",
			    "LDA _fcc_long_b_lo",
			    "SEC",
			    "SBC #$2710",
			    "STA _fcc_long_b_lo",
			    "INX",
			    "BRA @pf_ql5",
			    "@pf_rl5",
			    "CPX #$30",
			    "BNE @pf_wl5",
			    "LDA _fcc_long_hi",
			    "BEQ @pf_sl5",	/* a leading zero */
			    "@pf_wl5",
			    "SEP #$20",
			    "MX %10",
			    "TXA",
			    "STA [c_strcmp_b]",
			    "REP #$20",
			    "MX %00",
			    "INC c_strcmp_b",
			    "INC _fcc_long_hi",
			    "@pf_sl5",
			    "BRL @pf_d1k",
			    "@pf_d16",
			    "LDX #$30",
			    "@pf_qw0",
			    "LDA _fcc_long_b_lo",
			    "CMP #10000",
			    "BCC @pf_rw0",
			    "SBC #10000",
			    "STA _fcc_long_b_lo",
			    "INX",
			    "BRA @pf_qw0",
			    "@pf_rw0",
			    "CPX #$30",
			    "BNE @pf_ww0",
			    "LDA _fcc_long_hi",
			    "BEQ @pf_sw0",	/* a leading zero */
			    "@pf_ww0",
			    "SEP #$20",
			    "MX %10",
			    "TXA",
			    "STA [c_strcmp_b]",
			    "REP #$20",
			    "MX %00",
			    "INC c_strcmp_b",
			    "INC _fcc_long_hi",
			    "@pf_sw0",
			    "@pf_d1k",
			    "LDX #$30",
			    "@pf_qw1",
			    "LDA _fcc_long_b_lo",
			    "CMP #1000",
			    "BCC @pf_rw1",
			    "SBC #1000",
			    "STA _fcc_long_b_lo",
			    "INX",
			    "BRA @pf_qw1",
			    "@pf_rw1",
			    "CPX #$30",
			    "BNE @pf_ww1",
			    "LDA _fcc_long_hi",
			    "BEQ @pf_sw1",	/* a leading zero */
			    "@pf_ww1",
			    "SEP #$20",
			    "MX %10",
			    "TXA",
			    "STA [c_strcmp_b]",
			    "REP #$20",
			    "MX %00",
			    "INC c_strcmp_b",
			    "INC _fcc_long_hi",
			    "@pf_sw1",
			    "LDX #$30",
			    "@pf_qw2",
			    "LDA _fcc_long_b_lo",
			    "CMP #100",
			    "BCC @pf_rw2",
			    "SBC #100",
			    "STA _fcc_long_b_lo",
			    "INX",
			    "BRA @pf_qw2",
			    "@pf_rw2",
			    "CPX #$30",
			    "BNE @pf_ww2",
			    "LDA _fcc_long_hi",
			    "BEQ @pf_sw2",	/* a leading zero */
			    "@pf_ww2",
			    "SEP #$20",
			    "MX %10",
			    "TXA",
			    "STA [c_strcmp_b]",
			    "REP #$20",
			    "MX %00",
			    "INC c_strcmp_b",
			    "INC _fcc_long_hi",
			    "@pf_sw2",
			    "LDX #$30",
			    "@pf_qw3",
			    "LDA _fcc_long_b_lo",
			    "CMP #10",
			    "BCC @pf_rw3",
			    "SBC #10",
			    "STA _fcc_long_b_lo",
			    "INX",
			    "BRA @pf_qw3",
			    "@pf_rw3",
			    "CPX #$30",
			    "BNE @pf_ww3",
			    "LDA _fcc_long_hi",
			    "BEQ @pf_sw3",	/* a leading zero */
			    "@pf_ww3",
			    "SEP #$20",
			    "MX %10",
			    "TXA",
			    "STA [c_strcmp_b]",
			    "REP #$20",
			    "MX %00",
			    "INC c_strcmp_b",
			    "INC _fcc_long_hi",
			    "@pf_sw3",
			    "SEP #$20",
			    "MX %10",
			    "LDA _fcc_long_b_lo",
			    "CLC",
			    "ADC #$30",
			    "STA [c_strcmp_b]",
			    "REP #$20",
			    "MX %00",
			    "INC c_strcmp_b",
			    "@pf_e4",
			    "LDA #1",
			    "BIT __asm_w2",
			    "BEQ @pf_done",
			    "LDX _fcc_ptr2+2",
			    "BEQ @pf_done",
			    "SEP #$20",
			    "MX %10",
			    "LDA #$20",
			    "LDY #0",
			    "@pf_fc",
			    "STA [c_strcmp_b],Y",
			    "INY",
			    "DEX",
			    "BNE @pf_fc",
			    "REP #$20",
			    "MX %00",
			    "TYA",
			    "CLC",
			    "ADC c_strcmp_b",
			    "STA c_strcmp_b",
			    "@pf_done",
			    "LDA #$10",
			    "BIT __asm_w2",
			    "BEQ @pf_a2",
			    "INC _fcc_ptr",
			    "INC _fcc_ptr",
			    "@pf_a2",
			    "INC _fcc_ptr",
			    "INC _fcc_ptr",
			    "@pf_next",
			    "PLA",	/* the conversion character's index */
			    "SEC",
			    "ADC c_strcmp_a",
			    "STA c_strcmp_a",
			    "BRL @pf_top",
			    "@pf_exit",
			    "LDA c_strcmp_a",
			    "STA __asm_p0",
			    "LDA _fcc_ptr",
			    "STA __asm_p1",
			    "PLA",	/* where the output began */
			    "EOR #$FFFF",
			    "SEC",
			    "ADC c_strcmp_b",
			    "STA __asm_w0"
			);
			fmt = (u_char *)__asm_p0;
			argp = (va_list)__asm_p1;
			fp->_ptr += __asm_w0;
			fp->_cnt = __asm_w1;
			cnt += __asm_w0;
		}
		for (t = (char *)fmt; (ch = *fmt) && ch != '%'; ++fmt)
			/* void */;
		if ((n = (char *)fmt - t) != 0) {
			cnt += n;
			PRINT();
		}
		if (!ch)
			return (cnt);

		flags = 0; dprec = 0; fpprec = 0; width = 0;
		prec = -1;
		sign = '\0';

rflag:		switch (*++fmt) {
		case 's':
			if (!(t = va_arg(argp, char *)))
				t = "(null)";
			if (prec >= 0) {
				/*
				 * can't use strlen; can only look for the
				 * NUL in the first `prec' characters, and
				 * strlen() will go further.
				 */
				char *p;

				if (p = memchr(t, 0, prec)) {
					size = p - t;
					if (size > prec)
						size = prec;
				} else
					size = prec;
			} else
				size = strlen(t);
			sign = '\0';
			goto pforw;
		case 'D':
			flags |= LONGINT;
			/*FALLTHROUGH*/
		case 'd':
		case 'i':
			if (flags & QUADINT) {
				QARG();
				if (_quad[3] & 0x8000) {	/* negate in place */
					for (n = 0; n < 4; n++)
						_quad[n] = ~_quad[n];
					for (n = 0; n < 4; n++)
						if (++_quad[n] != 0)
							break;
					sign = '-';
				}
			} else {
				ARG(int);
				if ((long)_ulong < 0) {
					_ulong = -_ulong;
					sign = '-';
				}
			}
			base = 10;
			goto number;
		case '1': case '2': case '3': case '4':
		case '5': case '6': case '7': case '8': case '9':
			n = 0;
			do {
				n = 10 * n + todigit(*fmt);
			} while (is_digit(*++fmt));
			width = n;
			--fmt;
			goto rflag;
		case '*':
			/*
			 * ``A negative field width argument is taken as a
			 * - flag followed by a  positive field width.''
			 *	-- ANSI X3J11
			 * They don't exclude field widths read from args.
			 */
			if ((width = va_arg(argp, int)) >= 0)
				goto rflag;
			width = -width;
			/* FALLTHROUGH */
		case '-':
			flags |= LADJUST;
			goto rflag;
		case '.':
			if (*++fmt == '*')
				n = va_arg(argp, int);
			else {
				n = 0;
				while (is_digit(*fmt))
					n = 10 * n + todigit(*fmt++);
				--fmt;
			}
			prec = n < 0 ? -1 : n;
			goto rflag;
		case 'l':
			if (flags & LONGINT)
				flags |= QUADINT;
			flags |= LONGINT;
			goto rflag;
		case 'U':
			flags |= LONGINT;
			/*FALLTHROUGH*/
		case 'u':
			if (flags & QUADINT)
				QARG();
			else
				ARG(unsigned);
			base = 10;
			goto nosign;
		case 'c':
			*(t = buf) = va_arg(argp, int);
			size = 1;
			sign = '\0';
			goto pforw;
		case ' ':
			/*
			 * ``If the space and + flags both appear, the space
			 * flag will be ignored.''
			 *	-- ANSI X3J11
			 */
			if (!sign)
				sign = ' ';
			goto rflag;
		case '#':
			flags |= ALT;
			goto rflag;
		case '+':
			sign = '+';
			goto rflag;
		case '0':
			/*
			 * ``Note that 0 is taken as a flag, not as the
			 * beginning of a field width.''
			 *	-- ANSI X3J11
			 */
			flags |= ZEROPAD;
			goto rflag;
		case 'L':
			flags |= LONGDBL;
			goto rflag;
		case 'h':
			flags |= SHORTINT;
			goto rflag;
		case 'q':
			flags |= QUADINT;
			goto rflag;
		case 'e':
		case 'E':
		case 'f':
		case 'g':
		case 'G':
			/*
			 * don't do unrealistic precision; just pad it with
			 * zeroes later, so buffer size stays rational.
			 */
			if (prec > MAXFRACT) {
				if (*fmt != 'g' && *fmt != 'G' || (flags&ALT))
					fpprec = prec - MAXFRACT;
				prec = MAXFRACT;
			}
			else if (prec == -1)
				prec = DEFPREC;
			softsign = 0;
			*buf = '\0';
			size = __lc_pf_float(va_arg(argp, double), prec, flags,
			    &softsign, *fmt, buf, buf + sizeof(buf));
			if (softsign)
				sign = '-';
			t = *buf ? buf : buf + 1;
			goto pforw;
		case 'n':
			if (flags & LONGINT)
				*va_arg(argp, long *) = cnt;
			else if (flags & SHORTINT)
				*va_arg(argp, short *) = cnt;
			else
				*va_arg(argp, int *) = cnt;
			break;
		case 'O':
			flags |= LONGINT;
			/*FALLTHROUGH*/
		case 'o':
			if (flags & QUADINT)
				QARG();
			else
				ARG(unsigned);
			base = 8;
			goto nosign;
		case 'p':
			/*
			 * ``The argument shall be a pointer to void.  The
			 * value of the pointer is converted to a sequence
			 * of printable characters, in an implementation-
			 * defined manner.''
			 *	-- ANSI X3J11
			 */
			/* NOSTRICT */
			_ulong = (u_long)va_arg(argp, void *);
			base = 16;
			goto nosign;
		case 'X':
			digs = "0123456789ABCDEF";
			/* FALLTHROUGH */
		case 'x':
			if (flags & QUADINT)
				QARG();
			else
				ARG(unsigned);
			base = 16;
			/* leading 0x/X only if non-zero */
			if (flags & ALT &&
			    (flags & QUADINT ? QNONZERO() : _ulong) != 0)
				flags |= HEXPREFIX;

			/* unsigned conversions */
nosign:			sign = '\0';
			/*
			 * ``... diouXx conversions ... if a precision is
			 * specified, the 0 flag will be ignored.''
			 *	-- ANSI X3J11
			 */
number:			if ((dprec = prec) >= 0)
				flags &= ~ZEROPAD;

			/*
			 * ``The result of converting a zero value with an
			 * explicit precision of zero is no characters.''
			 *	-- ANSI X3J11
			 */
			t = buf + BUF;
			if (flags & QUADINT) {
				if (QNONZERO() != 0 || prec != 0) {
					do {
						*--t = digs[__lc_pf_qdiv(_quad, base)];
					} while (QNONZERO());
					digs = "0123456789abcdef";
					if (flags & ALT && base == 8 && *t != '0')
						*--t = '0'; /* octal leading 0 */
				}
			} else if (_ulong != 0 || prec != 0) {
				/*
				 * Unsigned mod is hard, and unsigned mod
				 * by a constant is easier than that by
				 * a variable; hence this switch.
				 */
				switch (base) {
				case 8:
					do {
						*--t = digs[_ulong & 7];
						_ulong >>= 3;
					} while (_ulong);
					break;
				case 10:
					/* One division a digit: the digit is
					 * what ten times the quotient leaves. */
					while (_ulong > 0xffff) {
						_lq = _ulong / 10;
						*--t = tochar((int)(_ulong -
						    ((_lq << 3) + (_lq << 1))));
						_ulong = _lq;
					}
					/* many numbers are 1 digit */
					_uint = _ulong;
					while (_uint >= 10) {
						_iq = _uint / 10;
						*--t = tochar(_uint -
						    ((_iq << 3) + (_iq << 1)));
						_uint = _iq;
					}
					*--t = tochar(_uint);
					break;
				default:
					do {
						*--t = digs[_ulong & 15];
						_ulong >>= 4;
					} while (_ulong);
					break;
				}
				digs = "0123456789abcdef";
				if (flags & ALT && base == 8 && *t != '0')
					*--t = '0'; /* octal leading 0 */
			}
			size = buf + BUF - t;

pforw:
			/*
			 * All reasonable formats wind up here.  At this point,
			 * `t' points to a string which (if not flags&LADJUST)
			 * should be padded out to `width' places.  If
			 * flags&ZEROPAD, it should first be prefixed by any
			 * sign or other prefix; otherwise, it should be blank
			 * padded before the prefix is emitted.  After any
			 * left-hand padding and prefixing, emit zeroes
			 * required by a decimal [diouxX] precision, then print
			 * the string proper, then emit zeroes required by any
			 * leftover floating precision; finally, if LADJUST,
			 * pad with blanks.
			 */

			/*
			 * compute actual size, so we know how much to pad
			 * fieldsz excludes decimal prec; realsz includes it
			 *
			 * FGX: dprec becomes the zeroes the precision adds,
			 * and it adds them to the digits alone.  Upstream
			 * takes the sign and the 0x off the precision first
			 * (realsz = dprec > fieldsz ? dprec : fieldsz), so
			 * its %.3d of -5 is -05.
			 */
			fieldsz = size + fpprec;
			if (sign)
				fieldsz++;
			if (flags & HEXPREFIX)
				fieldsz += 2;
			dprec = dprec > size ? dprec - size : 0;
			realsz = fieldsz + dprec;

			/* right-adjusting blank padding */
			if ((flags & (LADJUST|ZEROPAD)) == 0)
				PAD(width - realsz, ' ');
			/* prefix */
			if (sign)
				PUTC(sign);
			if (flags & HEXPREFIX) {
				PUTC('0');
				PUTC((char)*fmt);
			}
			/* right-adjusting zero padding */
			if ((flags & (LADJUST|ZEROPAD)) == ZEROPAD)
				PAD(width - realsz, '0');
			/* leading zeroes from decimal precision */
			PAD(dprec, '0');

			/* the string or number proper */
			n = size;
			PRINT();
			/* trailing f.p. zeroes */
			PAD(fpprec, '0');
			/* left-adjusting padding (always blank) */
			if (flags & LADJUST)
				PAD(width - realsz, ' ');
			/* finally, adjust cnt */
			cnt += width > realsz ? width : realsz;
			break;
		case '\0':	/* "%?" prints ?, unless ? is NULL */
			return (cnt);
		default:
			PUTC((char)*fmt);
			cnt++;
		}
	}
	/* NOTREACHED */
}

/* One translation unit (libc_c.c): the names above end with this member. */
#undef	MAXEXP
#undef	MAXFRACT
#undef	DEFPREC
#undef	BUF
#undef	PUTC
#undef	ARG
#undef	todigit
#undef	tochar
#undef	is_digit
#undef	ROOM
#undef	PRINT
#undef	PAD
#undef	LONGINT
#undef	LONGDBL
#undef	SHORTINT
#undef	ALT
#undef	LADJUST
#undef	ZEROPAD
#undef	HEXPREFIX
#undef	QUADINT
#undef	QARG
#undef	QNONZERO
