/* unionfnptr: a union's function pointer members are at offset 0.
 *
 * K&R A.8.3: "A union may be thought of as a structure all of whose members
 * begin at offset 0 and whose size is sufficient to contain any of its
 * members."  The union is zsh's (zsh.h struct param), which keeps a
 * parameter's get function in one of three members by the parameter's type.
 * Laid end to end with a size of 0, the second member was the storage of
 * whatever followed the union.
 *
 * 14 + 14 + 14 = 42. */
typedef int (*uf_fn)();

union uf_u {
	char *(*cfn)();
	int (*ifn)();
};

union uf_t {
	uf_fn a;
	uf_fn b;
	char c;
};

struct uf_p {
	int flags;
	union {
		char *(*cfn)();
		int (*ifn)();
	} gets;
	int val;
};

int uf_one() { return 1; }

struct uf_p uf_g;
union uf_t uf_gt;

int
main()
{
	int r;

	r = 0;
	if (sizeof(union uf_u) == 4 && sizeof(union uf_t) == 4 &&
	    sizeof(struct uf_p) == 8)
		r += 14;
	uf_g.flags = 3;
	uf_g.val = 5;
	uf_g.gets.ifn = uf_one;
	if (uf_g.val == 5 && uf_g.flags == 3 && uf_g.gets.ifn() == 1)
		r += 14;
	uf_gt.a = uf_one;
	if (uf_gt.b == uf_one && uf_gt.b() == 1)
		r += 14;
	return r;
}
