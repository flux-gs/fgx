/* A signal taken in a loop leaves the loop's pointers alone.  &sa[i] is the
 * same in every iteration, and the register it is in is one a handler, being
 * C, may use for its own: so it must not be kept over the loop's safepoint,
 * where the program yields and the handler runs. */
extern int signal(int sig, void (*h)(int));
extern int alarm(int seconds);

struct s { int a; int b; char c; int d[3]; };
struct s sa[4], other[4];
struct s *op = other, *oq = other + 3;
int g = 2;
volatile int taken;

void on_alarm(int sig)
{
	op->b = oq->a + sig;		/* two far pointers, in registers */
	oq->d[1] = op->d[2] + op->b;
	taken++;
}

/* No calls, so that i and the register stay as they are all the way round. */
int spin(void)
{
	register int i;
	register unsigned n, done;

	i = g;
	n = done = 0;
	sa[i].a = 4;
	while (done < 200) {
		sa[i].b++;
		n++;
		if (taken) done++;	/* and go on for a while after it */
	}
	if (sa[i].a != 4) return 3;
	if ((unsigned)sa[i].b != n) return 4;	/* some went elsewhere */
	return 42;
}

int main(void)
{
	int r;

	if (signal(14, on_alarm) == -1)		/* SIGALRM */
		return 1;
	alarm(1);
	r = spin();
	if (taken != 1) return 2;
	return r;
}
