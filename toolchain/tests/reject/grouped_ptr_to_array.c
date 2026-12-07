/* expect: pointer to array/function declared as */
/* `int (**p)[4]' is a pointer to a pointer to an array of four ints (K&R
 * A.8.6: the group changes the binding).  A pointer to an array is taken,
 * `int (*p)[4]'; a pointer to one is not, and fcc refuses the declaration
 * rather than reading it as `int **p[4]'. */
int (**p)[4];
