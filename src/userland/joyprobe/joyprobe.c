/* joyprobe - /dev/joy0 and joy1 (joy(4)): NetBSD's half of the interface, and what is
 * refused.  What a controller does and feels is joytest(1)'s to show.
 *
 * FGX-Provenance: none
 *
 * It wants a controller in the card's port that nobody touches, and no second one.
 */
#include <sys/types.h>
#include <sys/ioctl.h>
#include <sys/time.h>
#include <sys/joystick.h>
#include <errno.h>
#include <fcntl.h>
#include <stdio.h>
#include <string.h>
#include <unistd.h>

static int fails;

static void
ok(what, good)
char *what;
int good;
{
	if (!good)
		printf("JP FAIL %s (errno %d)\n", what, errno);
	fails += !good;
}

main()
{
	struct joystick j;
	struct joypad p;
	struct joyfeel f;
	struct timeval none;
	fd_set r;
	int fd, two, n, k;

	fd = open("/dev/joy0", O_RDWR);
	ok("open", fd >= 0);
	ok("a second open", open("/dev/joy0", O_RDONLY) < 0 && errno == EBUSY);
	two = open("/dev/joy1", O_RDONLY);
	ok("the other one", two >= 0);

	for (k = 0; k < 50; k++) {		/* its first word is a second away at most */
		if (ioctl(fd, JOY_GETPAD, &p) == 0 && p.jp_flags & JPF_THERE)
			break;
		none.tv_sec = 0;
		none.tv_usec = 100000L;
		select(0, (fd_set *)0, (fd_set *)0, (fd_set *)0, &none);
	}
	ok("it is there", k < 50);
	ok("nothing is held", p.jp_buttons == 0 && p.jp_lx == 0 && p.jp_ly == 0 && p.jp_l2 == 0 &&
	    p.jp_tx == -1 && p.jp_ty == -1);
	ok("where things lie", sizeof j == 8 && (char *)&f.jf_mute - (char *)&f == 16);

	memset(&j, 0x55, sizeof j);
	n = read(fd, &j, sizeof j);
	ok("read", n == sizeof j && j.x == 128 && j.y == 128 && j.b1 == 0 && j.b2 == 0);
	memset(&j, 0x55, sizeof j);
	ok("read in part", read(fd, &j, 4) == 4 && j.y == 128 && j.b1 == 0x5555);
	n = -28;
	ok("offsets", ioctl(fd, JOY_SET_X_OFFSET, &n) == 0 && ioctl(fd, JOY_GET_X_OFFSET, &k) == 0 &&
	    k == -28 && read(fd, &j, sizeof j) == sizeof j && j.x == 100 && j.y == 128);
	ok("timeout", ioctl(fd, JOY_GETTIMEOUT, &k) == 0 && k == 2000);
	n = 0;
	ok("no timeout", ioctl(fd, JOY_SETTIMEOUT, &n) < 0 && errno == EINVAL);
	ok("write", write(fd, &j, sizeof j) < 0 && errno == ENODEV);
	ok("no such ioctl", ioctl(fd, 0x4a7f, &n) < 0 && errno == ENOTTY);
	FD_ZERO(&r);
	FD_SET(fd, &r);
	none.tv_sec = none.tv_usec = 0;
	ok("select", select(fd + 1, &r, (fd_set *)0, (fd_set *)0, &none) == 1);

	memset(&f, 0, sizeof f);
	f.jf_what = JF_LEFT;
	f.jf_left[0] = 9;
	ok("no such effect", ioctl(fd, JOY_FEEL, &f) < 0 && errno == EINVAL);
	f.jf_what = JF_LIGHT | JF_RUMBLE;
	f.jf_red = 1; f.jf_green = 2; f.jf_blue = 3;
	f.jf_strong = 10; f.jf_weak = 20; f.jf_ticks = 6;
	ok("feel", ioctl(fd, JOY_FEEL, &f) == 0);

	n = read(two, &j, sizeof j);
	ok("nobody there", n == sizeof j && j.x == (int)0x8000 && j.y == (int)0x8000 && !j.b1);
	ok("nobody there, all of it", ioctl(two, JOY_GETPAD, &p) == 0 && p.jp_flags == 0);
	ok("nobody to feel", ioctl(two, JOY_FEEL, &f) < 0 && errno == ENXIO);
	close(two);
	close(fd);
	fd = open("/dev/joy0", O_RDONLY);
	ok("open again", fd >= 0);
	ok("no offset is left", ioctl(fd, JOY_GET_X_OFFSET, &k) == 0 && k == 0);
	printf("JPDONE %d failed\n", fails);
	return fails;
}
