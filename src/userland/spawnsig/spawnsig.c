/* spawnsig - a signal a dead process never took is not its successor's.
 *
 * Forty children are spawned one after another, more than there are process
 * slots, so the slots are used again.  Each holds SIGHUP, sends it to itself
 * and exits with it still pending.  The next one spawned in that slot must not
 * get it: every one of the forty has to end by its own exit(7).
 * Output: "SPAWNSIG OK", or what the first bad one said and how many were.
 */
#include <stdio.h>
#include <signal.h>
#include <unistd.h>
#include <sys/wait.h>

#define N 40

int main(int argc, char **argv)
{
    static char *av[3];
    int i, pid, st, bad = 0;

    if (argc > 1) {
        sigblock(sigmask(SIGHUP));
        kill(getpid(), SIGHUP);
        _exit(7);
    }
    av[0] = argv[0];
    av[1] = "child";
    for (i = 0; i < N; i++) {
        pid = spawnv("/testbin/spawnsig", av);
        if (pid < 0) { printf("FAIL spawn %d\n", i); return 1; }
        st = 0;
        waitpid(pid, &st, 0);
        if (st != 7 << 8 && bad++ == 0)
            printf("child %d, pid %d: status %x\n", i, pid, st);
    }
    if (bad)
        printf("FAIL %d of %d\n", bad, N);
    else
        printf("SPAWNSIG OK\n");
    return 0;
}
