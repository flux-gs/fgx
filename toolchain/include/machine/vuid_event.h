/* SPDX-License-Identifier: BSD-2-Clause
 * SPDX-FileCopyrightText: Copyright (c) 2026 flux and the FGX contributors
 * FGX-Provenance: 4.4BSD-Lite2 sys/sparc/dev/vuid_event.h
 *   Original work:
 *   Copyright (c) 1992, 1993 The Regents of the University of California.
 *   All rights reserved.
 */
/* What /dev/mouse sends (mouse(4)).  Upstream's but for the two ioctls, which
 * are the low 16 bits of its _IOW and _IOR, as FGX's <sys/ioctl.h> has them.
 * An int is two bytes, so an event is 14. */
#ifndef _MACHINE_VUID_EVENT_H_
#define _MACHINE_VUID_EVENT_H_

#include <sys/types.h>
#include <sys/time.h>

/*
 * The following is a minimal emulation of Sun's `Firm_event' structures
 * and related operations necessary to make X11 happy (i.e., make it
 * compile, and make old X11 binaries run).
 */
typedef struct firm_event {
	u_short	id;		/* key or MS_* or LOC_[XY]_DELTA */
	u_short	pad;		/* unused, at least by X11 */
	int	value;		/* VKEY_{UP,DOWN} or locator delta */
	struct	timeval time;
} Firm_event;

/*
 * Special `id' fields.  These weird numbers simply match the old binaries.
 * Others are in 0..0x7f and are keyboard key numbers (keyboard dependent!).
 */
#define	MS_LEFT		0x7f20	/* left mouse button */
#define	MS_MIDDLE	0x7f21	/* middle mouse button */
#define	MS_RIGHT	0x7f22	/* right mouse button */
#define	LOC_X_DELTA	0x7f80	/* mouse delta-X */
#define	LOC_Y_DELTA	0x7f81	/* mouse delta-Y */

/*
 * Special `value' fields.  These apply to keys and mouse buttons.  The
 * value of a mouse delta is the delta.  Positive deltas are right and up.
 */
#define	VKEY_UP		0	/* key or button went up */
#define	VKEY_DOWN	1	/* key or button went down */

/*
 * The following ioctls are clearly intended to take things in and out
 * of `firm event' mode.  Since we always run in this mode (as far as
 * /dev/mouse is concerned, anyway), we always claim to be in this mode
 * and reject anything else.
 */
#define	VUIDSFORMAT	0x7601	/* _IOW('v', 1, int) */
#define	VUIDGFORMAT	0x7602	/* _IOR('v', 2, int) */
#define	VUID_FIRM_EVENT	1	/* the only format we support */

#endif /* _MACHINE_VUID_EVENT_H_ */
