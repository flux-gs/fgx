/* expect: a pointer to an array of an odd number of bytes is not supported */
/* A pointer to an array steps by the array's size.  It is kept as a pointer
 * to a structure holding the array, and a structure's size is rounded up to
 * an even number of bytes, so a row of three chars would be stepped by four:
 * refused, not mis-stepped. */
char (*p)[3];
