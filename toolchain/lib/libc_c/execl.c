/* execl(path, arg0, arg1, ..., (char *)0): the varargs spelling of execv.
 * The arguments ARE the vector: fcc pushes them right to left, four bytes a
 * pointer, so they lie in order.  2.11BSD's execl passes `&argv' for the same
 * reason (usr/lib/libc/pdp/sys/execl.s). */
int execl(char *path, ...)
{
    va_list ap;

    va_start(ap, path);
    return execv(path, (char **)ap);
}
