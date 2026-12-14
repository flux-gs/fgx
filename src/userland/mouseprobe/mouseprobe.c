/* mouseprobe - /dev/mouse, the ADB mouse as a stream of Firm_events.
 *
 * FGX-Provenance: none
 *
 * The mouse is moved by the harness, once MPREADY is on the screen: 40 right
 * and 20 down, the button pressed and let go, then 10 left and 5 up.  The
 * first movement is waited for in select(2), the second in a blocking read.
 */
#include <stdio.h>
#include <fcntl.h>
#include <errno.h>
#include <time.h>
#include <sys/ioctl.h>
#include <sys/time.h>
#include <sys/sysctl.h>
#include <machine/vuid_event.h>

static Firm_event ev[8];
static int fails;
static struct timeval last;

static void ok(what, good)
char *what;
int good;
{
	printf("MP %s %s\n", good ? "ok  " : "FAIL", what);
	fails += !good;
	fflush(stdout);
}

/* One event, its time checked: no earlier than the one before, and within two
 * seconds of the clock. */
static int timeok(e)
Firm_event *e;
{
	struct timeval now;
	int r;

	gettimeofday(&now, (struct timezone *)0);
	r = e->time.tv_usec >= 0 && e->time.tv_usec < 1000000 &&
	    (e->time.tv_sec > last.tv_sec || (e->time.tv_sec == last.tv_sec &&
	    e->time.tv_usec >= last.tv_usec)) &&
	    now.tv_sec - e->time.tv_sec >= 0 && now.tv_sec - e->time.tv_sec <= 2;
	last = e->time;
	return r;
}

/* mousespeed(1)'s number. */
static int speed(n)
int n;
{
	int mib[2];

	mib[0] = CTL_KERN;
	mib[1] = KERN_MOUSESPEED;
	return sysctl(mib, 2, (char *)0, (unsigned *)0, (char *)&n, sizeof n);
}

main()
{
	int fd, i, n, v, x, y, down, up, other, badtime;
	long mask;
	struct timeval tv;

	printf("MPSTART\n");
	fd = open("/dev/mouse", O_RDONLY);
	ok("open", fd >= 0);
	if (fd < 0)
		goto out;
	ok("second open refused EBUSY",
	    open("/dev/mouse", O_RDONLY) < 0 && errno == EBUSY);
	ok("a short read refused EMSGSIZE",
	    read(fd, (char *)ev, 13) < 0 && errno == EMSGSIZE);
	ok("write fails", write(fd, (char *)ev, 1) < 0);
	v = 0;
	ok("VUIDGFORMAT", ioctl(fd, VUIDGFORMAT, &v) == 0 && v == VUID_FIRM_EVENT);
	v = 7;
	ok("VUIDSFORMAT refuses another", ioctl(fd, VUIDSFORMAT, &v) < 0);
	v = 1;
	ioctl(fd, FIONBIO, &v);
	ok("no movement: EWOULDBLOCK",
	    read(fd, (char *)ev, sizeof ev) < 0 && errno == EWOULDBLOCK);
	ok("speeds are 1 to 9", speed(0) < 0 && errno == EINVAL && speed(10) < 0
	    && speed(9) == 0);
	ok("speed 1, the mouse's own counts", speed(1) == 0);
	tv.tv_sec = 1;
	tv.tv_usec = 0;
	mask = 1L << fd;
	ok("no movement: select waits",
	    select(fd + 1, &mask, (char *)0, (char *)0, &tv) == 0);

	printf("MPREADY\n");
	fflush(stdout);
	x = y = down = up = other = badtime = 0;
	while (!up) {
		tv.tv_sec = 30;
		mask = 1L << fd;
		if (select(fd + 1, &mask, (char *)0, (char *)0, &tv) != 1) {
			ok("select wakes for the mouse", 0);
			goto out;
		}
		/* room for two and a bit: two must come back, whole */
		n = read(fd, (char *)ev, 2 * sizeof ev[0] + 5);
		if (n <= 0 || n % sizeof ev[0]) {
			printf("MP read gave %d, errno %d\n", n, errno);
			ok("whole events", 0);
			goto out;
		}
		for (i = 0; i < n / (int)sizeof ev[0]; i++) {
			badtime += !timeok(&ev[i]);
			switch (ev[i].id) {
			case LOC_X_DELTA:
				x += ev[i].value;
				break;
			case LOC_Y_DELTA:
				y += ev[i].value;
				break;
			case MS_LEFT:
				if (ev[i].value == VKEY_DOWN)
					down++;
				else
					up += down;
				break;
			default:
				other++;
			}
		}
	}
	printf("MP x=%d y=%d down=%d up=%d other=%d\n", x, y, down, up, other);
	ok("movement: right and up are positive", x == 40 && y == -20);
	ok("the button, and no other", down == 1 && up == 1 && other == 0);

	v = 0;
	ioctl(fd, FIONBIO, &v);
	ok("speed 2, two for each", speed(2) == 0);
	x = y = 0;
	while (x != -20 || y != 10) {
		n = read(fd, (char *)ev, sizeof ev[0]);	/* waits */
		if (n != sizeof ev[0])
			break;
		badtime += !timeok(&ev[0]);
		if (ev[0].id == LOC_X_DELTA)
			x += ev[0].value;
		else if (ev[0].id == LOC_Y_DELTA)
			y += ev[0].value;
	}
	ok("a blocked read wakes for the mouse", x == -20 && y == 10);
	ok("the times", badtime == 0);
	close(fd);
	ok("reopen after a close", (fd = open("/dev/mouse", O_RDONLY)) >= 0);
out:
	speed(5);
	printf("MPDONE %d failed\n", fails);
	return fails;
}
