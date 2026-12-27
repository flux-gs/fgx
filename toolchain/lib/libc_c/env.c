char *getenv(char *name)
{
    /* Through `environ', which the program may have changed: tcsh's setenv
     * points it at a vector of its own. */
    extern char **environ;
    char **e;
    char *ep;
    int  y;

    for (e = environ; (ep = *e) != (char *)0; e++) {
        for (y = 0; name[y] != 0 && name[y] == ep[y]; y++)
            ;
        if (name[y] == 0 && ep[y] == '=')
            return &ep[y + 1];
    }
    return (char *)0;
}

