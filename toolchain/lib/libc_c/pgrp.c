/* killpg(pgrp, sig) == kill(-pgrp, sig): a negative pid is "the process group"
 * (the kernel's SYS_KILL already honours that convention). */
int killpg(int pgrp, int sig)
{
    return kill(-pgrp, sig);
}

/* getgid/getegid used to return a hardcoded 0 here (FGX is single-user and has
 * no group database).  They now issue the real SYS_GETGID and live next to
 * getuid further down, so userland reads what the KERNEL says. */

/* abort(3): BSD raises SIGABRT then exits.  FGX signal delivery is partial, so
 * go straight to the conventional 128+SIGABRT status -- the same code the fcc
 * stack guard uses, so an abort is distinguishable from an ordinary failure. */
void abort()
{
    _exit(128 + SIGABRT);
}

