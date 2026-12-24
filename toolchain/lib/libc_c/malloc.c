/* ---- malloc family: sbrk-backed, first-fit, BSD shape ---------------------
 * The heap is the tail of the process DATA segment, grown by sbrk(2) from
 * `end` — exactly BSD, and exactly what the kernel already provides:
 * _Sys_Brk (process.s) keeps the break in the task's own data bank, so
 * snapshot-fork's pair-0 copy carries the heap with the image.
 *
 * This REPLACES the previous SYS_MALLOC32 kernel-arena backing, which was a
 * correctness bug, not just a style one: the shared kernel arena is
 * deliberately NOT part of fork's mutable set (process.s:1233-1237), so a
 * fork child's heap writes leaked into the parent while its data-bank writes
 * were rolled back at exec.  tcsh hit exactly that — its child's pflushall()
 * zeroed the parent's live job ring, leaving no member with
 * p_pid == p_jobid, and pendjob/pprint spun forever after any pipeline
 * (issue #4).  Every forking port had the same landmine under it.
 *
 * WHEN THE BREAK CANNOT GROW, the heap continues in an ARENA: a dedicated MM
 * block of one bank, taken whole and put on the free list, from which small
 * requests are then cut as they are from the break.  2.11BSD's malloc returns
 * NULL there (usr/lib/libc/gen/malloc.c:143, `if ((INT)q == -1)
 * return(NULL);'), its data space being all the memory a process has; here
 * the data bank's free span [end, LIM) is what the program's own static data
 * leaves of 64 KB -- ~36 KB for tcsh, ~23 KB for a program with 34 KB of
 * data -- and the machine has banks beyond it.  A process takes at most
 * _MARENAS of them (more under a set RLIMIT_DATA, see _marenas), so one that
 * allocates until it is refused stops.  An
 * arena is a big block like any other to the kernel: fork copies it with the
 * image and exit frees it.  It is never given back before then.
 *
 * LARGE requests (>= $F000, or anything over 64 KB) cannot come from the break
 * at all — the break lives inside one bank — so they go to SYS_MALLOC32, which
 * hands back a DEDICATED bank-aligned MM block at bank:0000 spanning as many
 * banks as the request needs.  That is the 4.4BSD shape, not a workaround:
 * 2.11BSD had no large path (64 KB of data space; ed.c spools to /tmp instead),
 * 4.2/4.3BSD on a flat VAX never needed one, and 4.4BSD's malloc services large
 * requests from a separate anonymous mmap rather than from the contiguous
 * break — with fork COPYING those mappings.  _Kmalloc_Big's dedicated block is
 * that mapping in all but name, and since 2026-08-02 fork copies it too (the
 * kind-4 rows carry an owner pid; see _Fork_Snapshot).  Routing it back here
 * restores what #11 broke: the heap ceiling fell to a single data bank and
 * malloc(80000L) started failing outright.
 *
 * free() tells the two apart by SHAPE: a big block is bank-aligned at OFFSET 0,
 * and the sbrk heap can never produce offset 0 (its break starts at `end', and
 * a payload pointer is a further _MHDR past its header).  That is the same test
 * the kernel's _Sys_Free uses.
 *
 * Free list: singly linked, ADDRESS-ORDERED, with forward+backward coalesce
 * on free so adjacent frees merge instead of fragmenting.  Blocks carry a
 * 6-byte header (far next + total size).  Sizes are rounded even — the
 * PDP-11/2.11BSD word-alignment convention fcc already follows.
 *
 * The list is ordered by the whole address, bank and offset, compared as
 * unsigned long.  Two blocks join only where one ends at the other's start,
 * which blocks in different banks never do: no block reaches its bank's
 * end. */

struct _mblk {
    struct _mblk *m_next;               /* next FREE block, address-ordered */
    unsigned      m_size;               /* TOTAL bytes, header included */
};

static struct _mblk *_mfreelist;        /* per-process (libc statics live in
                                         * the program's data segment) */

#define _MHDR   ((unsigned)sizeof(struct _mblk))
#define _MBLOCK 1024U                    /* the break grows in these */
#define _MOFF(p) ((unsigned)(unsigned long)(p))     /* 16-bit heap offset */
#define _MADDR(p) ((unsigned long)(p))              /* bank and offset */
#define _MARENA  0xFF00UL               /* an arena: over the big-block
                                         * threshold, under a bank */
/* The count is _MARENAS unless the process has SET a data-size limit.  Each
 * arena is one more bank copied at fork, and fork's descriptor holds eight
 * banks in all -- a task past that fails fork with EAGAIN (_Fork_AddPair), it
 * does not corrupt -- so the default stays small.
 *
 * A FINITE soft RLIMIT_DATA is the process's own budget, the meaning 4.4BSD
 * gives it (kern_mman.c:342, the break checked against it): the arena count is
 * that many bytes in arenas, and never fewer than the default.  The default
 * limit is RLIM_INFINITY, which keeps _MARENAS -- so no program that sets
 * nothing changes, and one that needs more says how much (OpenTyrian holds
 * ~450 KB of sprites as small blocks; `limit datasize' in tcsh does the same
 * from outside).  Read when an arena is wanted, which is at most a handful of
 * times in a process's life. */
#define _MARENAS 2
static int _mnarena;                    /* arenas this process has taken */

static int
_marenas(void)
{
    struct rlimit rl;
    unsigned long n;

    if (getrlimit(RLIMIT_DATA, &rl) != 0 || rl.rlim_cur == RLIM_INFINITY)
        return _MARENAS;
    n = (unsigned long)rl.rlim_cur / _MARENA;
    return n > _MARENAS ? (n > 255UL ? 255 : (int)n) : _MARENAS;
}

/* Grow the break by `need` bytes and return the old break, or NULL.
 *
 * ONE CALL COVERS THE WHOLE RANGE.  sbrk(2)'s increment is an unsigned addend
 * that libc adds to the break before the kernel validates the sum -- BSD's
 * shape, `add curbrk,r0' (2.11BSD pdp/sys/sbrk.s) -- so a request with bit 15
 * set is a grow like any other.  This used to split anything over 0x7FFE into
 * two calls and roll the first back on failure, because the increment was
 * signed and reached the kernel as a SHRINK.
 *
 * `p == 0' and an offset of 0xFFFF are the two failure shapes: NULL for a
 * refusal that came back as a null far pointer, and 0xFFFF for sbrk's
 * (char *)-1.  Plain sbrk since #13 restored its POSIX -1 -- malloc's whole
 * contract is returning NULL when the heap is out, and it no longer needs a
 * private back door to get a checkable failure out of the break. */
static char *_mgrow(unsigned need)
{
    char *p;
    unsigned cur = _MOFF(sbrk(0));

    /* A grow that passes the end of the bank WRAPS: sbrk adds in 16 bits and
     * the kernel takes the sum for a shrink, which it allows above the floor.
     * Refuse it here, as upstream does before it asks -- 2.11BSD
     * usr/lib/libc/gen/malloc.c:141, `if (q+temp+GRANULE < q) return(NULL);'.
     * The caller's arithmetic is where BSD puts this (proc.c, update #58). */
    if ((unsigned)(cur + need) < cur)
        return (char *)0;
    p = sbrk((int)need);
    return (p == (char *)0 || _MOFF(p) == 0xFFFF) ? (char *)0 : p;
}

/* A dedicated MM block: SYS_MALLOC32 (#96) takes A = size lo16, X = size hi16
 * and returns the base bank in A with the offset (always 0) in Y. */
static void *_malloc_big(unsigned long size)
{
    unsigned bank = __syscall(96, (unsigned)size, (unsigned)(size >> 16), 0);
    if (__syscall_c() == 0) {
        errno = (int)(bank & 0xFF);         /* ENOMEM from the kernel */
        return (void *)0;
    }
    return (void *)(((unsigned long)(bank & 0xFF) << 16)
                    | (unsigned long)__syscall_y());
}

void *malloc(unsigned long size)
{
    struct _mblk *p, *prev, *tail;
    unsigned need, rest;

    if (size == 0) {
        errno = ENOMEM;
        return (void *)0;
    }
    if (size >= 0xF000UL)                   /* past one bank of break: MM block */
        return _malloc_big(size);
    need = ((unsigned)size + 1) & 0xFFFE;   /* even payload */
    need += _MHDR;

    for (;;) {
        prev = (struct _mblk *)0;
        for (p = _mfreelist; p != (struct _mblk *)0; p = p->m_next) {
            if (p->m_size >= need) {
                rest = p->m_size - need;
                if (rest >= _MHDR + 2) {    /* split; tail stays free */
                    tail = (struct _mblk *)((char *)p + need);
                    tail->m_size = rest;
                    tail->m_next = p->m_next;
                    p->m_size = need;
                    if (prev != (struct _mblk *)0)
                        prev->m_next = tail;
                    else
                        _mfreelist = tail;
                } else {                    /* take the whole block */
                    if (prev != (struct _mblk *)0)
                        prev->m_next = p->m_next;
                    else
                        _mfreelist = p->m_next;
                }
                return (void *)((char *)p + _MHDR);
            }
            prev = p;
        }

        /* Nothing fits: grow the break to the next _MBLOCK boundary past the
         * request, as upstream does -- 2.11BSD usr/lib/libc/gen/malloc.c:138,
         * "Line up on page boundry so we can get the last drip at the end" --
         * and free the new span, which joins a free block that ends at the old
         * break.  The search above then takes the request out of it.  Where the
         * bank ends before the boundary, the grow is for the request alone. */
        rest = _MOFF(sbrk(0));
        rest = ((rest + need + _MBLOCK - 1) & ~(_MBLOCK - 1)) - rest;
        p = (struct _mblk *)0;
        if (rest >= need)
            p = (struct _mblk *)_mgrow(rest);
        if (p == (struct _mblk *)0) {
            rest = need;
            p = (struct _mblk *)_mgrow(rest);
        }
        if (p == (struct _mblk *)0) {
            /* The break is at its end: an arena, if the request fits one
             * and there is one left to take. */
            if (_mnarena >= _marenas() || need > (unsigned)_MARENA ||
                (p = (struct _mblk *)_malloc_big(_MARENA))
                    == (struct _mblk *)0) {
                errno = ENOMEM;
                return (void *)0;
            }
            _mnarena++;
            rest = (unsigned)_MARENA;
        }
        p->m_size = rest;
        free((void *)((char *)p + _MHDR));
    }
}

void free(void *ptr)
{
    struct _mblk *b, *p, *prev;
    unsigned long lp;

    if (ptr == (void *)0)
        return;
    lp = (unsigned long)ptr;
    if ((unsigned)lp == 0) {
        /* Offset 0 = a dedicated MM block (an arena's first block starts
         * there, but its payload is a header past it, so this is never one
         * of the heap's).  SYS_FREE (#63) takes A.lo = bank,
         * X = offset; the kernel disposes the whole block and tombstones its
         * row.  It honours the free only from the block's OWNER, so a fork
         * child freeing a block it inherited in place is a no-op -- which is
         * the same rollback the child's data-bank writes get. */
        __syscall(63, (unsigned)(lp >> 16) & 0xFF, 0, 0);
        return;
    }
    b = (struct _mblk *)((char *)ptr - _MHDR);

    prev = (struct _mblk *)0;
    p = _mfreelist;
    while (p != (struct _mblk *)0 && _MADDR(p) < _MADDR(b)) {
        prev = p;
        p = p->m_next;
    }
    b->m_next = p;
    if (prev != (struct _mblk *)0)
        prev->m_next = b;
    else
        _mfreelist = b;

    /* coalesce forward, then backward */
    if (p != (struct _mblk *)0 && _MADDR(b) + b->m_size == _MADDR(p)) {
        b->m_size += p->m_size;
        b->m_next = p->m_next;
    }
    if (prev != (struct _mblk *)0 && _MADDR(prev) + prev->m_size == _MADDR(b)) {
        prev->m_size += b->m_size;
        prev->m_next = b->m_next;
    }
}

void *realloc(void *old, unsigned long size)
{
    struct _mblk *b;
    void *nu;
    unsigned oldpay;

    if (old == (void *)0)
        return malloc(size);
    /* No big-block realloc, in EITHER direction, and the refusal is the whole
     * feature: a dedicated MM block carries no length libc can read, so a grow
     * would copy from past the end of the old block, and handing an offset-0
     * pointer to the sbrk-heap path below would take a phantom header six bytes
     * BEFORE the block.  (That second one is a real hole this closes -- the
     * pre-#4 allocator refused only on the new size and passed an offset-0 old
     * pointer straight to SYS_REALLOC.)  No caller needs it: the growth path
     * that matters runs through the ordinary heap.  Fail closed, as documented
     * in stdlib.h. */
    if (size >= 0xF000UL || (unsigned)(unsigned long)old == 0) {
        errno = ENOMEM;
        return (void *)0;
    }
    nu = malloc(size);
    if (nu == (void *)0)
        return (void *)0;
    b = (struct _mblk *)((char *)old - _MHDR);
    oldpay = b->m_size - _MHDR;             /* header carries the old length,
                                             * so realloc no longer has the
                                             * arena version's blind spot */
    memcpy(nu, old, (int)(oldpay < (unsigned)size ? oldpay : (unsigned)size));
    free(old);
    return nu;
}

