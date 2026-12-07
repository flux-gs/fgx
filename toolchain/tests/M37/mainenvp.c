/* mainenvp: main's third parameter is the environment vector.
 *
 * 2.11BSD's crt0 (lib/libc/pdp/csu/crt0.s) calls main with the addresses of
 * argv[0] and envv[0] under argc, "to set the stack up as main expects to
 * see it", and keeps the second in environ.  zsh's main (init.c) begins
 * `environ = envp;'.
 *
 * The harness runs a fixture with an environment, so the vector is not
 * empty; it is the one environ names, and it ends in a null pointer.
 *
 * 21 + 21 = 42. */
extern char **environ;

int
main(argc, argv, envp)
int argc;
char **argv;
char **envp;
{
	int r, n;

	r = 0;
	if (envp == environ && envp != 0)
		r += 21;
	for (n = 0; envp[n] != 0 && n < 100; n++)
		;
	if (n < 100 && argc >= 1 && argv[0] != 0)
		r += 21;
	return r;
}
