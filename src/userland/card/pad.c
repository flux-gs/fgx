/* pad.c -- a game controller for the A2FPGA card's shows and games: joy(4).
 *
 * FGX-Provenance: none.  Original FGX code.
 */
#include <sys/types.h>
#include <sys/ioctl.h>
#include <sys/joystick.h>
#include <fcntl.h>
#include "pad.h"

struct joypad pad;			/* as pad_look found it */
static struct joyfeel feel;
static int fd = -1;

/* The first controller.  Without one, or without a card that has them, pad stays empty. */
void
pad_open()
{
	fd = open("/dev/joy0", O_RDWR);
}

/* What it does now, and 1 if there is one.  A stick pushed over half its way is the
 * cross of buttons too, and jp_pressed has that as it has a button. */
int
pad_look()
{
	static u_short was;
	u_short now;

	if (fd < 0 || ioctl(fd, JOY_GETPAD, &pad) < 0 || !(pad.jp_flags & JPF_THERE)) {
		pad.jp_flags = pad.jp_buttons = pad.jp_pressed = was = 0;
		return (0);
	}
	now = (pad.jp_lx < -64 ? JP_LEFT : pad.jp_lx > 64 ? JP_RIGHT : 0) |
	    (pad.jp_ly < -64 ? JP_UP : pad.jp_ly > 64 ? JP_DOWN : 0);
	pad.jp_buttons |= now;
	pad.jp_pressed |= now & ~was;
	was = now;
	return (1);
}

/* The heavy motor and the light one, 0 to 255, for so many 60ths of a second.  A request
 * takes the card's microcontroller a few ms, so a game asks when something happens and
 * not with every picture. */
void
pad_rumble(strong, weak, len)
int strong, weak, len;
{
	if (!(pad.jp_flags & JPF_THERE))
		return;
	feel.jf_what = JF_RUMBLE;
	feel.jf_strong = strong;
	feel.jf_weak = weak;
	feel.jf_ticks = len;
	ioctl(fd, JOY_FEEL, &feel);
}

void
pad_light(red, green, blue)
int red, green, blue;
{
	if (!(pad.jp_flags & JPF_THERE))
		return;
	feel.jf_what = JF_LIGHT;
	feel.jf_red = red;
	feel.jf_green = green;
	feel.jf_blue = blue;
	ioctl(fd, JOY_FEEL, &feel);
}
