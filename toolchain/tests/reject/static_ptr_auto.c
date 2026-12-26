/* expect: static object */
/* The address of an automatic variable is no constant (K&R A.7.19), and the
 * variable hides the global of its name. */
int n;
int main(void)
{
    int n = 1;
    static int *p = &n;

    return *p;
}
