/* SPDX-License-Identifier: BSD-2-Clause
 * SPDX-FileCopyrightText: Copyright (c) 2026 flux and the FGX contributors
 * FGX-Provenance: 2.11BSD usr/sys/sys/kern_sysctl.c
 *   Ported from usr/sys/sys/kern_sysctl.c, 2.11BSD.  Original work:
 *   Copyright (c) 1982, 1986, 1989, 1993 The Regents of the University of California.
 *   All rights reserved.
 */
/* root_sysctl.c -- sysctl(2): kern.securelevel and the hw node.  apple/fgx#410.
 *
 * FGX-Origin: ported from 2.11BSD usr/sys/sys/kern_sysctl.c (__sysctl and
 * kern_sysctl), which its own patch #219 records as "sysctl() was borrowed
 * from 4.4BSD-Lite".  4.3BSD-Reno, which this tree's VFS ports from, has no
 * sysctl and no securelevel anywhere in the distribution.  See
 * docs/PROVENANCE.md.
 *
 *----------------------------------------------------------------------------
 * ONE KERN LEAF AND THE HW NODE; EVERY OTHER NAME HERE ANSWERS ENOTSUP.
 *
 * Upstream's kern_sysctl serves twenty-four CTL_KERN ids and __sysctl
 * dispatches six top-level ones.  What this carries of CTL_KERN is
 * KERN_SECURELVL, the leaf securelevel is set through, and of the rest the
 * whole of hw_sysctl, below.  The core answers the vm node and sends the
 * clock's names to the tty bank before a name reaches here (_Sys_Sysctl).
 * The NAMESPACE IS STILL THE
 * KERNEL'S: libc marshals and copies bytes, and every decision about which
 * name exists, who may write it and how big it is, is made here.  A libc that
 * knew the answer would have to be reissued to add a leaf.
 *
 *----------------------------------------------------------------------------
 * THE ARGUMENT BLOCK, and why there is one.
 *
 * sysctl(2) takes six arguments and the FGX syscall ABI carries three
 * registers, so the call arrives as a pointer to a block of words in the
 * CALLER's bank -- select(2) reaches the kernel the same way and for the same
 * reason (toolchain/lib/libc_c/select.c).  libc owns the marshalling; this
 * file owns what the words mean:
 *
 *      [0] name[0]     the top-level id
 *      [1] name[1]     the second-level id
 *      [2] namelen     how many components the caller passed
 *      [3] flags       SYSCTL_OLDP | SYSCTL_NEWP -- which pointers were given
 *      [4] oldlen      in: the caller's *oldlenp;  out: the leaf's size
 *      [5] newlen      in: the caller's newlen, when SYSCTL_NEWP
 *      [6] value       in: the new value, when SYSCTL_NEWP;  out: the old one
 *      [7..9] the rest of a value longer than 2 bytes: the long
 *                  machdep.adjkerntz, the 8-byte structs kern.clockrate and
 *                  kern.boottime
 *      [10] oldp, [11] its bank -- for a value too big for words 6..9
 *
 * flags bit SYSCTL_COPIED ($0004) comes back set when the kernel wrote the
 * value to oldp itself: the vm node's structures, served in the core bank
 * (_Sys_VmSysctl), go there because they do not fit eight bytes.
 *
 * THE VALUE TRAVELS IN THE BLOCK rather than through the caller's own oldp and
 * newp.  Those are two more far pointers this bank would have to build from a
 * bank byte and an offset, and the leaves are ints, one long and one small
 * struct -- so libc copies the value in and out as bytes, up to 8, and the
 * SIZE POLICY stays with each leaf: sysctl_int's two tests below, and
 * tod_sysctl's for machdep and for kern.clockrate, which the core routes to
 * the tty bank because the clock's rate is there.
 */

#include "../vfs/fsparam.h"

/* MIRRORED IN toolchain/include/sys/sysctl.h, which is what userland compiles
 * against; both are 2.11BSD usr/sys/h/sysctl.h's numbers.  Three constants
 * rather than a shared header because a kernel header is not on the userland
 * include path, and every syscall number in this tree is stated twice for the
 * same reason. */
#define CTL_MAXNAME     12      /* largest number of components supported */
#define CTL_KERN         1      /* "high kernel": proc, limits */
#define KERN_SECURELVL   9      /* int: system security level */
#define KERN_NICE       26      /* a process's nice value (FGX) */
#define KERN_BLANKTIME  27      /* int: seconds until the screen blanks (FGX) */
#define KERN_MOUSESPEED 28      /* int: the mouse's speed, 1 to 9 (FGX) */
#define CTL_HW           6      /* generic cpu/io */
#define HW_MACHINE       1      /* string: machine class */
#define HW_MODEL         2      /* string: specific machine model */
#define HW_NCPU          3      /* int: number of cpus */
#define HW_BYTEORDER     4      /* int: machine byte order */
#define HW_PHYSMEM       5      /* long: total memory */
#define HW_USERMEM       6      /* long: memory a process can still be given */
#define HW_PAGESIZE      7      /* int: software page size */
#define HW_CPUSPEED     10      /* int: cpu speed, tenths of a megahertz (FGX) */

/* ...and the flag words libc sets, which stand in for upstream's test of
 * `uap->old != NULL' and `uap->new != NULL'. */
#define SYSCTL_OLDP     0x0001
#define SYSCTL_NEWP     0x0002
#define SYSCTL_COPIED   0x0004  /* out: the value was written to oldp here */

/* vfs.mod, through vfs_import.s.  The variable lives beside spec_open's gate,
 * which is the reader on the hot path; this is the rare direction. */
extern int vfs_getsecurelevel();
extern int vfs_setsecurelevel();

/* kc_sys.s: what the core and the Memory Manager know of the machine. */
extern int kc_ramkb();
extern int kc_freekb();
extern int kc_romver();
extern int kc_cpuspeed();
extern int kc_prio();
extern int kc_blanktime();
extern int kc_mousespeed();

/* sysctl_rdint, sysctl_rdlong and sysctl_rdstring, kern_sysctl.c: a read-only
 * leaf of each type.  Each is upstream's four steps in upstream's order --
 *
 *      if (oldp && *oldlenp < size)  return (ENOMEM);
 *      if (newp)                     return (EPERM);
 *      *oldlenp = size;
 *      if (oldp)  error = copyout(&val, oldp, size);
 *
 * -- over the argument block: an int or a long is left in words 6 and 7 for
 * libc to copy out, and a string, which may be longer than the block's eight
 * bytes, is written to oldp from here, with SYSCTL_COPIED to say so. */
static int
sysctl_rdint(blk, val)
int *blk;
int  val;
{
    if ((blk[3] & SYSCTL_OLDP) && blk[4] < 2)
        return (ENOMEM);
    if (blk[3] & SYSCTL_NEWP)
        return (EPERM);
    blk[4] = 2;
    blk[6] = val;
    return (0);
}

static int
sysctl_rdlong(blk, val)
int *blk;
long val;
{
    if ((blk[3] & SYSCTL_OLDP) && blk[4] < 4)
        return (ENOMEM);
    if (blk[3] & SYSCTL_NEWP)
        return (EPERM);
    blk[4] = 4;
    *(long *)&blk[6] = val;
    return (0);
}

static int
sysctl_rdstring(blk, str)
int  *blk;
char *str;
{
    int   len;
    char *p;

    for (len = 1; str[len - 1] != 0; len++)     /* strlen(str) + 1 */
        ;
    if ((blk[3] & SYSCTL_OLDP) && blk[4] < len)
        return (ENOMEM);
    if (blk[3] & SYSCTL_NEWP)
        return (EPERM);
    blk[4] = len;
    if (blk[3] & SYSCTL_OLDP) {
        p = *(char **)&blk[10];         /* oldp: words 10 and 11 */
        while (len-- > 0)
            *p++ = *str++;
        blk[3] |= SYSCTL_COPIED;
    }
    return (0);
}

/* hw_sysctl -- "hardware related system variables", kern_sysctl.c.
 *
 * Upstream's seven leaves, each through the helper upstream sends it through,
 * and one of FGX's own.  HW_MACHINE is the machine class, upstream's "pdp11".
 * HW_MODEL is upstream's cputype as a string, "70" for an 11/70; here it names
 * the ROM, the one thing that tells one IIgs from another.  HW_PHYSMEM is the
 * Memory Manager's total.  HW_USERMEM is upstream's `ctob((long)freemem)',
 * free memory and not installed memory less the kernel: what the Memory
 * Manager and the coremap have left between them.  HW_PAGESIZE is the
 * coremap's 256-byte page, the unit of vm.meter.  HW_BYTEORDER is 1234,
 * upstream's ENDIAN being the PDP's 3412.  HW_CPUSPEED is not upstream's: an
 * accelerated IIgs is the same model at another speed.
 *
 * In: blk[1] the leaf, blk[2] the count of name components. */
static char hw_model[] = "Apple IIgs ROM 0?";

static int
hw_sysctl(blk)
int *blk;
{
    /* all sysctl names at this level are terminal */
    if (blk[2] != 2)
        return (ENOTDIR);               /* overloaded */

    switch (blk[1]) {
    case HW_MACHINE:
        return (sysctl_rdstring(blk, "apple2gs"));
    case HW_MODEL:
        hw_model[sizeof(hw_model) - 2] = '0' + kc_romver();
        return (sysctl_rdstring(blk, hw_model));
    case HW_NCPU:
        return (sysctl_rdint(blk, 1));
    case HW_BYTEORDER:
        return (sysctl_rdint(blk, 1234));
    case HW_PHYSMEM:
        return (sysctl_rdlong(blk, (long)(unsigned)kc_ramkb() << 10));
    case HW_USERMEM:
        return (sysctl_rdlong(blk, (long)(unsigned)kc_freekb() << 10));
    case HW_PAGESIZE:
        return (sysctl_rdint(blk, 256));
    case HW_CPUSPEED:
        return (sysctl_rdint(blk, kc_cpuspeed()));
    default:
        return (ENOTSUP);               /* upstream's EOPNOTSUPP */
    }
}


/* kern_nice -- getpriority(2) and setpriority(2), for libc, which sends the new
 * value as two ints: a pid, 0 for the caller's own, and a nice value, or
 * NICE_ASK to change nothing.  The old value comes back.
 *
 * The checks are donice's (2.11BSD usr/sys/sys/kern_resource.c): the value is
 * held to PRIO_MIN..PRIO_MAX, EACCES lowers it for nobody but root, EPERM
 * another user's process.  This bank cannot read another process's uid, so for
 * anyone but root every process but the caller's own is another's.
 *
 * THE SCHEDULER HAS EIGHT LEVELS, and 4 is where a process starts: five nice
 * values are one level, away from 0, so any nice at all makes a difference.
 * What is read back is the level's value and not the one that was set. */
#define ESRCH           3       /* no such process */
#define PRIO_MIN        (-20)
#define PRIO_MAX        20
#define NICE_ASK        100

static int
kern_nice(pid, uid, blk)
int  pid;
int  uid;
int *blk;
{
    int who, n, old;

    if ((blk[3] & SYSCTL_NEWP) == 0 || blk[5] != 4)
        return (EINVAL);
    who = blk[6] ? blk[6] : pid;
    n   = blk[7];
    old = kc_prio(who, -1);
    if (old < 0)
        return (ESRCH);
    blk[4] = 2;
    blk[6] = (old - 4) * 5;
    if (n == NICE_ASK)
        return (0);
    if (uid != 0 && who != pid)
        return (EPERM);
    if (n > PRIO_MAX)
        n = PRIO_MAX;
    if (n < PRIO_MIN)
        n = PRIO_MIN;
    n = 4 + (n > 0 ? (n + 4) / 5 : -((4 - n) / 5));
    if (n > 7)
        n = 7;
    if (n < old && uid != 0)
        return (EACCES);
    kc_prio(who, n);
    return (0);
}


/* root_sysctl -- the whole of sysctl(2).
 *
 * `pid' and `uid' are the CALLER's, supplied by the core-bank stub because
 * that is where a credential can be read.  Upstream takes them from `u.'
 * directly -- `suser()' at kern_sysctl.c:100 and `u.u_procp->p_pid' at :233 --
 * and this bank has no u-area to read.
 *
 * Out: 0, or the errno.  The block is updated in place, in the caller's bank.
 */
int
root_sysctl(pid, uid, blk)
int  pid;
int  uid;
int *blk;
{
    int flags, namelen, level, newval;

    flags   = blk[3];
    namelen = blk[2];

    /* THE ORDER IS UPSTREAM'S, and the first test is the interesting one:
     *
     *      if (uap->new != NULL && !suser())
     *              return (u.u_error);
     *
     * A WRITE NEEDS ROOT, which the work item's scope paragraph had as "the
     * level may be RAISED by anyone"; reading kern_sysctl.c says otherwise and
     * the code follows the source.  Raising is the safe direction, but an
     * unprivileged raise would still lock root out of repairing a filesystem
     * until the machine reboots, which is a denial the superuser did not
     * choose. */
    if (blk[0] == CTL_KERN && blk[1] == KERN_NICE && namelen == 2)
        return (kern_nice(pid, uid, blk));      /* has its own rules */
    if ((flags & SYSCTL_NEWP) && uid != 0)
        return (EPERM);
    /*   if (uap->namelen > CTL_MAXNAME || uap->namelen < 2)
     *           return (u.u_error = EINVAL);
     * -- "all top-level sysctl names are non-terminal", so two components is
     * the shortest name that can name anything. */
    if (namelen > CTL_MAXNAME || namelen < 2)
        return (EINVAL);
    /* __sysctl's switch on name[0]: `case CTL_HW: fn = hw_sysctl;'. */
    if (blk[0] == CTL_HW)
        return (hw_sysctl(blk));
    /* __sysctl's `default:' arm, and kern_sysctl's "all sysctl names at this
     * level are terminal" (:192) folded into it -- with one leaf there is no
     * node below CTL_KERN for a third component to mean anything in. */
    if (blk[0] != CTL_KERN || namelen != 2 ||
        (blk[1] != KERN_SECURELVL && blk[1] != KERN_BLANKTIME &&
         blk[1] != KERN_MOUSESPEED))
        return (ENOTSUP);

    /* sysctl_int, kern_sysctl.c, which every int leaf goes through:
     *
     *      if (oldp && *oldlenp < sizeof(int))  return (ENOMEM);
     *      if (newp && newlen != sizeof(int))   return (EINVAL);
     *      *oldlenp = sizeof(int);
     *      if (oldp)  error = copyout(valp, oldp, sizeof(int));
     *      if (error == 0 && newp) error = copyin(newp, valp, sizeof(int));
     *
     * THE OLD VALUE IS PUBLISHED BEFORE THE NEW ONE IS REFUSED, which is the
     * copyout-then-copyin order above: a caller that asked for both gets the
     * reading it asked for even when the write is denied. */
    if ((flags & SYSCTL_OLDP) && blk[4] < 2)
        return (ENOMEM);
    if ((flags & SYSCTL_NEWP) && blk[5] != 2)
        return (EINVAL);
    newval = blk[6];
    if (blk[1] == KERN_BLANKTIME) {
        blk[4] = 2;
        blk[6] = kc_blanktime(flags & SYSCTL_NEWP, newval);
        return (0);
    }
    if (blk[1] == KERN_MOUSESPEED) {
        if ((flags & SYSCTL_NEWP) && (newval < 1 || newval > 9))
            return (EINVAL);
        blk[4] = 2;
        blk[6] = kc_mousespeed(flags & SYSCTL_NEWP, newval);
        return (0);
    }
    level  = vfs_getsecurelevel();
    blk[4] = 2;                         /* sizeof(int) on this machine */
    blk[6] = level;

    if (flags & SYSCTL_NEWP) {
        /* kern_sysctl.c:233.  LOWERING IS PID 1's ALONE:
         *
         *      if (level < securelevel && u.u_procp->p_pid != 1)
         *              return (EPERM);
         *
         * Equal is not lower, so a re-raise to the level already in force is
         * permitted -- which is what makes init's raise idempotent across a
         * re-read of /etc/rc. */
        if (newval < level && pid != 1)
            return (EPERM);
        return (vfs_setsecurelevel(newval));
    }
    return (0);
}
