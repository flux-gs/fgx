/* wslag -- how it feels in a window: the times one waits for, measured from inside a
 * terminal of the window system.
 *
 * FGX-Provenance: none.  Original FGX code.
 *
 *	term -e /testbin/wslag label file
 *	wslag -n 10 command ...		the command, so much nicer
 *
 * It types to itself through the server and adds a row to the file, in ms and as a
 * mean over many times:
 *	key	from the server's having a key to this program's reading it
 *	echo	key, and then the character written and seen to by the terminal
 *	draw	a window opened: until the server asks for its contents
 *	exec	/bin/true started and waited for
 *	cpu	turns of a loop in a second, of a program that wants all it can get
 *	idle	how much of the processor nobody wants, in percent
 *	csw	switches from one process to another, a second
 */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>
#include <sgtty.h>
#include <sys/types.h>
#include <sys/time.h>
#include <sys/resource.h>
#include <sys/sysctl.h>
#include <sys/dk.h>
#include <sys/vmmeter.h>
#include <sys/vmparam.h>
#include <sys/wait.h>
#include <fgx.h>
#include "ws.h"

#define ROUNDS	40
#define SECS	6

long cp0[CPUSTATES], cp1[CPUSTATES];
struct vmsum s0, s1;

void get(name, p, size)
int name, size;
char *p;
{
	int mib[2];
	size_t n;

	mib[0] = CTL_VM;
	mib[1] = name;
	n = size;
	sysctl(mib, 2, p, &n, NULL, 0);
}

/* A key, as if it were typed: the server gives it to the window in front. */
void press(c)
int c;
{
	int m[4];

	m[0] = 3 + WS_HEAD;			/* the kind and the character */
	m[1] = WS_FAKE;
	m[2] = 0;
	write(ws_fd, (char *)m, 6);
	m[0] = WE_KEY;
	((char *)m)[2] = c;
	write(ws_fd, (char *)m, 3);
}

int tenths(t, n)		/* t ticks for n times, in tenths of a ms */
long t;
int n;
{
	return (int)(t * 10000 / 60 / n);
}

int main(argc, argv)
int argc;
char **argv;
{
	struct sgttyb b;
	struct ws_event e;
	struct timeval nap;
	long t, key, echo, draw, run, turns, all;
	int i, w, st;
	char c, *args[2];
	FILE *f;

	if (argc > 3 && strcmp(argv[1], "-n") == 0) {	/* -n 10 command ...: as nice does */
		setpriority(PRIO_PROCESS, 0, atoi(argv[2]));
		execvp(argv[3], argv + 3);
		return 1;
	}
	if (argc < 3 || ws_connect() < 0)
		return 1;
	gtty(0, &b);
	b.sg_flags = b.sg_flags & ~ECHO | CBREAK;
	stty(0, &b);
	sleep(2);
	key = echo = 0;
	for (i = 0; i < ROUNDS; i++) {
		t = ticks();
		press('a' + i % 26);
		read(0, &c, 1);
		key += ticks() - t;
		write(1, &c, 1);
		write(1, "\033[6n", 4);
		do
			read(0, &c, 1);
		while (c != 'R');
		echo += ticks() - t;
		nap.tv_sec = 0;
		nap.tv_usec = 20000L + 7000L * (i % 5);	/* not in step with the clock */
		select(0, (fd_set *)0, (fd_set *)0, (fd_set *)0, &nap);
	}
	draw = 0;
	for (i = 0; i < 10; i++) {
		t = ticks();
		w = ws_open(0, 719, 1, 1, WF_BARE | WF_NOKEY | WF_TOP, "");
		do
			if (!ws_next(&e))
				return 1;
		while (e.what != WE_EXPOSE || e.win != w);
		draw += ticks() - t;
		ws_close(w);
	}
	args[0] = "true";
	args[1] = 0;
	t = ticks();
	for (i = 0; i < 10; i++) {
		if (vfork() == 0) {
			execv("/bin/true", args);
			_exit(1);
		}
		wait(&st);
	}
	run = ticks() - t;
	turns = 0;
	t = ticks() + 120;
	while (ticks() < t)
		for (i = 0; i < 100; i++)
			turns++;
	get(VM_CPTIME, (char *)cp0, sizeof cp0);
	get(VM_SUM, (char *)&s0, sizeof s0);
	sleep(SECS);
	get(VM_CPTIME, (char *)cp1, sizeof cp1);
	get(VM_SUM, (char *)&s1, sizeof s1);
	for (all = 0, i = 0; i < CPUSTATES; i++)
		all += cp1[i] - cp0[i];
	f = fopen(argv[2], "a");
	i = tenths(key, ROUNDS);
	fprintf(f, "%-22s key %3d.%d", argv[1], i / 10, i % 10);
	i = tenths(echo, ROUNDS);
	fprintf(f, "  echo %3d.%d", i / 10, i % 10);
	fprintf(f, "  draw %3d  exec %3d  cpu %5ld  idle %3ld  csw %4ld\n",
	    tenths(draw, 10) / 10, tenths(run, 10) / 10, turns / 2,
	    all ? (cp1[CP_IDLE] - cp0[CP_IDLE]) * 100 / all : 0L,
	    (s1.v_swtch - s0.v_swtch) / SECS);
	fclose(f);
	stty(0, &b);
	return 0;
}
