/* expect: array typedef */
typedef long A[4];
int f() { A *p[3]; return sizeof *p[0]; }
