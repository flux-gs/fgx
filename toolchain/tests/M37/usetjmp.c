/* usetjmp: _setjmp and _longjmp, the pair that leaves the signal mask alone.
 * FGX-only (MAME oracle): the mask is the kernel's.
 *
 * 2.11BSD's setjmp.3: "Setjmp and longjmp save and restore the signal mask
 * sigmask(2), while _setjmp and _longjmp manipulate only the C stack and
 * registers."
 *
 * The first part is the double return in each context the builtin is parsed
 * in: a statement, an assignment with the jump made from a deeper frame, and
 * a condition, where a value of 0 arrives as 1.
 *
 * The second part blocks SIGTERM between the save and the jump, once with
 * each pair.  After _longjmp the signal is still blocked; after longjmp it is
 * not.  A _longjmp that was longjmp under another name fails the first, and
 * a longjmp that had lost its mask fails the second.
 *
 * 14 + 14 + 14 = 42. */
#include <signal.h>
#include <setjmp.h>

jmp_buf usj_env;
int     usj_n;

void
usj_deep(v)
int v;
{
	_longjmp(usj_env, v);
}

int
main()
{
	int r, s;

	r = 0;

	usj_n = 0;
	_setjmp(usj_env);
	if (usj_n++ < 2)
		_longjmp(usj_env, 9);
	if (usj_n != 3)
		return 1;
	s = _setjmp(usj_env);
	if (s == 0) {
		usj_deep(5);
		return 2;
	}
	if (s != 5)
		return 3;
	usj_n = 0;
	if (_setjmp(usj_env) == 0) {
		usj_n = 1;
		_longjmp(usj_env, 0);
		return 4;
	}
	if (usj_n != 1)
		return 5;
	r += 14;

	sigsetmask(0L);
	if (_setjmp(usj_env) == 0) {
		sigblock(sigmask(SIGTERM));
		_longjmp(usj_env, 1);
	}
	if (sigblock(0L) & sigmask(SIGTERM))
		r += 14;

	sigsetmask(0L);
	if (setjmp(usj_env) == 0) {
		sigblock(sigmask(SIGTERM));
		longjmp(usj_env, 1);
	}
	if ((sigblock(0L) & sigmask(SIGTERM)) == 0)
		r += 14;

	return r;
}
