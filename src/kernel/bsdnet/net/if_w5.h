/* SPDX-License-Identifier: BSD-2-Clause
 * SPDX-FileCopyrightText: Copyright (c) 2026 flux and the FGX contributors
 */
/* if_w5.h -- the table of the machine's Ethernet cards, which if_w5.c keeps and
 * if_cs.c has rows of.  The W5100s' rows come first and a W5100's row is its
 * unit; the CS8900As' follow, so cs0's is row NW5.  What is the same for either
 * chip is if_w5.c's and takes any row: w5output, w5ioctl, w5input. */
#define	NW5	6		/* W5100s: as many as the kernel lists, U2_MAXCARDS */
#define	NCS	6		/* CS8900As */
#define	NETHER	(NW5 + NCS)

/* An interface's row: `cs' is the only name here that begins with a c. */
#define	W5_ROW(ifp) \
	((ifp)->if_name[0] == 'c' ? NW5 + (ifp)->if_unit : (ifp)->if_unit)

extern	struct arpcom w5_ac[NETHER];
extern	long w5_iqdrops;

/* if_w5d.c: the socket whose datagrams go straight to a card, and which card. */
extern	struct socket *w5_dso;
extern	int w5_dcard, w5_dlook, w5_dother, w5_dout, w5_din;
extern	int w5_direct();
extern	void w5_dcount();
