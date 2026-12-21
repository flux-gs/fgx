/* struct_ret_chain.c -- a struct returned by value through a CHAIN of calls:
 * `return inner(...)' as a whole return expression, and `T x = f(...)' as an
 * initializer.  OpenTyrian's File { FILE *f; int errnum; bool error; } goes
 * through exactly this (fileOpen -> userFileOpen -> config caller) and came
 * back with errnum read from never-written stack: a struct local's
 * initializer stored one word.  `T b = a;' and a for-declaration took the
 * same path.  Returns 42 on success. */
typedef unsigned char bool;
#define true 1
#define false 0
#define NULL ((void *)0)

typedef struct File {
    char *f;
    int errnum;
    bool error;
} File;

int g_err = 2;

static File inner(const char *name, const char *mode)
{
    File file = { NULL, 0, false };
    (void)name; (void)mode;
    file.errnum = g_err;
    file.error = file.f == NULL;
    return file;
}

static File middle(const char *name, const char *mode, int direct)
{
    if (direct)
        return inner(name, mode);
    File file = inner(name, mode);
    file.errnum += 1;
    return file;
}

int main(void)
{
    File a = middle("x", "r", 1);
    File b = middle("y", "r", 0);
    if (!a.error || a.errnum != 2 || a.f != NULL) return 1;
    if (!b.error || b.errnum != 3 || b.f != NULL) return 2;
    File c = b;
    if (!c.error || c.errnum != 3 || c.f != NULL) return 3;
    int n = 0;
    for (File d = inner("z", "r"); n < 1; n++)
        if (!d.error || d.errnum != 2 || d.f != NULL) return 4;
    return 42;
}
