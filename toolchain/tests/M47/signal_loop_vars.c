/* A signal taken in a loop leaves the loop's variables alone.  A loop with no
 * calls keeps them in registers that a function may use freely, and a handler
 * is a function: it runs at the loop's safepoint, in the middle of them. */
extern int signal(int sig, void (*h)(int));
extern int alarm(int seconds);

volatile int taken;
int start = 1;
int out[16];
long total;
float ratio;

/* Every one of those registers, and nothing that makes it put them back. */
void on_alarm(int sig)
{
	register int a, b, c, d, e, f, g, h;
	register int i, j, k, l, m, n, o, p;

	a = b = c = d = e = f = g = h = sig;
	i = j = k = l = m = n = o = sig;
	for (p = 0; p < 16; p++) {
		a += p; b ^= a; c += b; d ^= c; e += d; f ^= e; g += f; h ^= g;
		i += h; j ^= i; k += j; l ^= k; m += l; n ^= m; o += n;
		out[p] = a + b + c + d + e + f + g + h
		       + i + j + k + l + m + n + o;
	}
	taken++;
}

/* The runtime's scratch cells: pointer, long and float arithmetic. */
void on_second(int sig)
{
	register int *q;

	for (q = out; q < out + 16; q++)
		total += (long)*q * sig;
	ratio = total;
	ratio = ratio / 3.0;
	taken++;
}

/* No calls, and sixteen words that go up together or stay as they are. */
int spin(void)
{
	register int a, b, c, d, e, f, g, h;
	register int i, j, k, l, m, n, o;
	register int done;

	a = b = c = d = e = f = g = h = start;
	i = j = k = l = m = n = o = start;
	done = 0;
	while (done < 200) {
		a++; b++; c++; d++; e++; f++; g++; h++;
		i++; j++; k++; l++; m++; n++; o++;
		if (taken) done++;	/* and go on for a while after it */
	}
	if (b != a || c != a || d != a || e != a) return 3;
	if (f != a || g != a || h != a || i != a) return 4;
	if (j != a || k != a || l != a || m != a) return 5;
	if (n != a || o != a) return 6;
	return 42;
}

int main(void)
{
	int r;

	if (signal(14, on_alarm) == -1)		/* SIGALRM */
		return 1;
	alarm(1);
	r = spin();
	if (r != 42) return r;
	if (taken != 1) return 2;
	signal(14, on_second);
	taken = 0;
	alarm(1);
	r = spin();
	if (taken != 1) return 7;
	if (total == 0 || ratio == 0.0) return 8;
	return r;
}
