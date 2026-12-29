/* SPDX-License-Identifier: BSD-2-Clause
 * SPDX-FileCopyrightText: Copyright (c) 2026 flux and the FGX contributors
 * FGX-Provenance: NetBSD 4 vendor/netbsd-4/sys/sys/joystick.h
 *
 * What /dev/joy0 and /dev/joy1 say and take (joy(4)).  struct joystick and the first six
 * ioctls are upstream's, the ioctls as the low 16 bits of its _IOW and _IOR, as FGX's
 * <sys/ioctl.h> has them.  JOY_GETPAD and JOY_FEEL are FGX's.
 */
/*	$NetBSD: joystick.h,v 1.2 2005/12/03 17:10:46 christos Exp $	*/

#ifndef _SYS_JOYSTICK_H_
#define _SYS_JOYSTICK_H_

#include <sys/types.h>

struct joystick {
	int x;
	int y;
	int b1;
	int b2;
};

#define JOY_SETTIMEOUT		0x4a01	/* _IOW('J', 1, int) set timeout */
#define JOY_GETTIMEOUT		0x4a02	/* _IOR('J', 2, int) get timeout */
#define JOY_SET_X_OFFSET	0x4a03	/* _IOW('J', 3, int) set offset on X-axis */
#define JOY_SET_Y_OFFSET	0x4a04	/* _IOW('J', 4, int) set offset on Y-axis */
#define JOY_GET_X_OFFSET	0x4a05	/* _IOR('J', 5, int) get offset on X-axis */
#define JOY_GET_Y_OFFSET	0x4a06	/* _IOR('J', 6, int) get offset on Y-axis */

/* All of a game controller. */
struct joypad {
	u_short	jp_flags;		/* JPF_*; without JPF_THERE nothing below counts */
	u_short	jp_buttons;		/* JP_*: held now */
	u_short	jp_pressed;		/* went down since the last JOY_GETPAD */
	short	jp_lx, jp_ly;		/* the left stick, -127 left and up to 127 */
	short	jp_rx, jp_ry;		/* the right one */
	short	jp_l2, jp_r2;		/* the triggers, 0 to 255 */
	short	jp_tx, jp_ty;		/* a finger on the touch pad: 0 to 1919, 0 to 1079, */
					/*   or -1 */
	short	jp_battery;		/* 0 to 10 */
};

#define JP_UP		0x0001
#define JP_DOWN		0x0002
#define JP_LEFT		0x0004
#define JP_RIGHT	0x0008
#define JP_CROSS	0x0010
#define JP_CIRCLE	0x0020
#define JP_SQUARE	0x0040
#define JP_TRIANGLE	0x0080
#define JP_L1		0x0100
#define JP_R1		0x0200
#define JP_L2		0x0400
#define JP_R2		0x0800
#define JP_CREATE	0x1000
#define JP_OPTIONS	0x2000
#define JP_L3		0x4000		/* the sticks, pushed in */
#define JP_R3		0x8000

/* The same, as an Xbox's controller has them. */
#define JP_A		JP_CROSS
#define JP_B		JP_CIRCLE
#define JP_X		JP_SQUARE
#define JP_Y		JP_TRIANGLE
#define JP_LB		JP_L1
#define JP_RB		JP_R1
#define JP_LT		JP_L2
#define JP_RT		JP_R2
#define JP_VIEW		JP_CREATE
#define JP_MENU		JP_OPTIONS

#define JPF_THERE	0x0080		/* it is plugged in */
#define JPF_PS		0x0004		/* more buttons: PS, the touch pad, mute */
#define JPF_TOUCH	0x0008
#define JPF_MUTE	0x0010
#define JPF_XBOX	0x0020		/* it is an Xbox's; */
#define JPF_OTHER	0x0040		/*   or neither that nor a PlayStation's */
#define JPF_CHARGING	0x8000
#define JPF_FULL	0x4000		/* the battery is */

/* What it is to do.  The card's microcontroller takes it as it lies here. */
struct joyfeel {
	u_char	jf_what;		/* JF_*: what follows that counts */
	u_char	jf_strong, jf_weak;	/* rumble, 0 to 255: the left, heavy motor and the right */
	u_char	jf_ticks;		/*   for so many 60ths of a second; 0 is 4 seconds */
	u_char	jf_red, jf_green, jf_blue;	/* the light bar */
	u_char	jf_player;		/* the five lights under the touch pad, a bit each */
	u_char	jf_left[4];		/* the triggers L2 and R2: JT_* and its numbers */
	u_char	jf_right[4];
	u_char	jf_mute;		/* the mute button's light: 0 off, 1 on, 2 breathing */
};

#define JF_RUMBLE	0x01
#define JF_LIGHT	0x02
#define JF_PLAYER	0x04
#define JF_LEFT		0x08
#define JF_RIGHT	0x10
#define JF_MUTE		0x20
#define JF_ALLOFF	0x80		/* first of all, everything as at the start */

#define JT_FREE		0		/* no effect */
#define JT_RESIST	1		/* from 0-9 of the way, 1-8 hard */
#define JT_SNAP		2		/* from 2-7, to 3-8 where it gives way, 1-8 hard */
#define JT_BUZZ		3		/* from 0-9, 1-8 strong, so many times a second */

#define JOY_GETPAD	0x4a10		/* _IOR('J', 16, struct joypad) */
#define JOY_FEEL	0x4a11		/* _IOW('J', 17, struct joyfeel) */

#endif /* _SYS_JOYSTICK_H_ */
