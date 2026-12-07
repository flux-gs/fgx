/* expect: a pointer to an array as a structure member is not supported */
/* `int (*p)[4]' is taken as an object and in a cast.  A member of that type
 * could be declared but not subscripted twice, so the declaration is refused
 * rather than left to fail at its first use. */
struct s { int n; int (*p)[4]; };
