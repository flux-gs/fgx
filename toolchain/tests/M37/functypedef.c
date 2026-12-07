/* functypedef: a typedef name for a function type, used through a pointer.
 *
 * K&R A.8.9: "A typedef declaration attributes a type to each name among its
 * declarators in the usual way (see Par.A.8.6). Thereafter, each such typedef
 * name is syntactically equivalent to a type specifier keyword for the
 * associated type."  The two declarations are zsh's (zle.h): bindfunc is
 * "function of no parameters returning void" and F a pointer to one.  A
 * second typedef of F is the same pointer type.
 *
 * 14 + 14 + 14 = 42. */
typedef void bindfunc(void);
typedef bindfunc *F;
typedef F G;
typedef int cmpfunc(int, int);

struct ft_cmd {
	char *name;
	F func;
	int flags;
};

int ft_n;

void ft_up(void) { ft_n += 14; }
void ft_two(void) { ft_n += 2; }
int ft_less(a, b) int a, b; { return a < b; }

struct ft_cmd ft_tab[] = {
	{ "up", ft_up, 0 },
	{ "two", ft_two, 0 }
};

bindfunc *ft_p;
G ft_g;
cmpfunc *ft_c;

int
main()
{
	ft_tab[0].func();
	ft_p = ft_tab[1].func;
	(*ft_p)();
	ft_g = ft_up;
	ft_g();
	ft_c = ft_less;
	if (ft_c(1, 2) && !ft_c(2, 1))
		ft_n += 12;
	return ft_n;
}
