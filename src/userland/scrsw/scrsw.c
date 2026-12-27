/* scrsw - a program that has the screen, for the test of the console keys.
 *
 * FGX-Provenance: none.  Original FGX code.
 *
 *   scrsw plain|deaf|tell|never seconds
 *
 * It takes the screen, looks at the clock five times a second for so long, and says
 * what it saw: how often it was told, and the longest time between two looks.  plain
 * knows nothing of other consoles and is to sleep while one is shown; deaf asks to be
 * told and never answers, and is put to sleep after a while; tell answers and is to run
 * on; never cannot be left.
 */
#include <sys/types.h>
#include <sys/time.h>
#include <signal.h>
#include <stdio.h>
#include <stdlib.h>
#include <fgx.h>

static int told, asked;

static void turn(int sig)
{
	told++;
	asked = 1;
}

int main(int argc, char **argv)
{
	struct timeval tv;
	long now, last, end;
	int how, most = 0, away = 0, left = 0;

	if (argc != 3) {
		fprintf(stderr, "usage: scrsw plain|deaf|tell|never seconds\n");
		return 2;
	}
	how = argv[1][0];
	signal(SIGUSR1, turn);
	screen_ctl(1);
	if (how == 'd' || how == 't')
		screen_ctl(4);
	else if (how == 'n')
		screen_ctl(6);
	last = ticks();
	end = last + 60L * atoi(argv[2]);
	while ((now = ticks()) < end) {
		if (now - last > most)
			most = (int)(now - last);
		last = now;
		if (asked && how == 't') {
			asked = 0;
			away = screen_ctl(5);
			left += away != 0;
		}
		tv.tv_sec = 0;
		tv.tv_usec = 200000L;
		select(0, (fd_set *)0, (fd_set *)0, (fd_set *)0, &tv);
	}
	screen_ctl(0);
	printf("scrsw %s: told %d, left %d, longest %s\n", argv[1], told, left,
	    most < 30 ? "short" : most < 200 ? "middling" : "long");
	return 0;
}
