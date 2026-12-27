/* expect: 'turn' is declared as an object and as a function */
/* K&R A.11.1: objects and functions share one name space. */
int turn;
static void turn(int sig) { }
int main() { turn = 3; return 0; }
