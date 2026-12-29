/* SPDX-License-Identifier: BSD-2-Clause
 * SPDX-FileCopyrightText: Copyright (c) 2026 flux and the FGX contributors
 * FGX-Provenance: none.  Original FGX code.
 *
 * ftls.h -- TLS by the A2FPGA card, crypto(4), over a connection that is there already.
 * One at a time.
 */
#ifndef FTLS_H
#define FTLS_H

#define TLS_ROOTS	"/etc/ssl/roots"	/* tools/mkroots.py */
#define TLS_UNCHECKED	1			/* tls_open(): any certificate will do */

int tls_open();			/* (fd, name, flags)  the server's name; 0, or -1 */
int tls_read();			/* (p, n)  how many, 0 at the server's end, or -1 */
int tls_write();		/* (p, n)  n, or -1 */
void tls_close();		/* the connection stays open */
char *tls_why();		/* what went wrong, in words */
int tls_lost();			/* was it the card, that started again?  Then try again */

#endif
