/* nullstructcast: a pointer member initialized with a null pointer cast to
 * a pointer to a tagged type.
 *
 * K&R A.6.6: "An integral constant expression with value 0, or such an
 * expression cast to type void *, may be converted, by a cast, by
 * assignment, or by comparison, to a pointer of any type."  The initializer
 * is zsh's (jobs.c), its empty job: `(struct process *) NULL' with NULL
 * itself a cast, beside a null of a typedef'd pointer type.
 *
 * 21 + 21 = 42. */
#define NULL ((char *)0)

struct ns_proc { int pid; };
union ns_u { int i; long l; };
typedef struct ns_proc *Proc;

struct ns_job {
	long gleader;
	int stat;
	char *cwd;
	struct ns_proc *procs;
	union ns_u *u;
	Proc filelist;
	int tail;
};

static struct ns_job ns_zero = {
	0L, 0, (char *)NULL, (struct ns_proc *) NULL, (union ns_u *)0,
	(Proc) NULL, 21
};

int
main()
{
	int r;

	r = 0;
	if (ns_zero.cwd == 0 && ns_zero.procs == 0 && ns_zero.u == 0 &&
	    ns_zero.filelist == 0)
		r += 21;
	return r + ns_zero.tail;
}
