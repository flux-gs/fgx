/* FGX-Origin: original -- FGX code.  Nothing here derives from the Regents'
 * work.  It asks /dev/cda for a desk accessory's block the way NetBSD 0.9's
 * modstat(8) asks /dev/lkm for a module's, with LMSTAT by name
 * (sys/kern/kern_lkm.c).
 */
/* fgxmon(8) -- print the report FGXmon, the monitor desk accessory, saved.
 *
 *     fgxmon [-v]
 *
 * FGXmon's `s' writes a report of every panel into its own block, from inside
 * the Ctrl-OA-Esc menu, where nothing can reach a disk.  This finds the block
 * with CDAIOCSTAT on /dev/cda (cda.mod), which names an installed desk
 * accessory's block by the name its header gives the menu, and reads it
 * through /dev/mem, whose file offset is the 24-bit address.
 *
 * The block starts with the CDA header -- a length byte, the name, and two
 * long addresses -- and the report's descriptor follows it: `FGXR', the
 * report's offset in the block, its length (0 until the first save), the
 * number of saves, and its room (src/cda/fgxmon/fgxmon.s).  -v first says, on
 * the standard error, where the block is and how many saves it has had.
 *
 * THE ARGUMENT STRUCTURE LIVES IN THE DATA BANK, as loadcda's do: the kernel
 * takes an ioctl argument's bank from the caller's data bank.
 */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <fcntl.h>
#include <unistd.h>
#include <errno.h>
#include <sys/ioctl.h>

/* MUST match src/modules/cda/cda.s. */
#define CDAIOCSTAT      0x6305

struct cdastat {
    int id;                     /* in: a slot, or -1 to look up name */
    char name[16];              /* in for -1, out */
    unsigned long addr;         /* out: the desk accessory's block */
    unsigned size;              /* out: its size */
    unsigned uid;               /* out: its user ID */
};

#define CHUNK   512

struct cdastat st;
unsigned char hdr[64];
char buf[CHUNK];
char *prog = "fgxmon";

static unsigned
le16(p)
    unsigned char *p;
{
    return (p[0] | (p[1] << 8));
}

static int
fail(why)
    char *why;
{
    fprintf(stderr, "%s: %s\n", prog, why);
    return (1);
}

main(argc, argv)
int    argc;
char **argv;
{
    int dev, mem, n, verbose;
    unsigned char *d;
    unsigned off, len, done;

    verbose = argc == 2 && strcmp(argv[1], "-v") == 0;
    if (argc > 2 || (argc == 2 && !verbose)) {
        fprintf(stderr, "usage: %s [-v]\n", prog);
        exit(2);
    }
    dev = open("/dev/cda", O_RDONLY);
    if (dev < 0) {
        fprintf(stderr, "%s: /dev/cda: %s\n", prog, strerror(errno));
        exit(1);
    }
    st.id = -1;
    strcpy(st.name, "FGXmon");
    if (ioctl(dev, CDAIOCSTAT, (char *)&st) < 0) {
        if (errno == ENOENT)
            exit(fail("FGXmon is not installed; see loadcda(8)"));
        exit(fail(strerror(errno)));
    }
    close(dev);

    mem = open("/dev/mem", O_RDONLY);
    if (mem < 0) {
        fprintf(stderr, "%s: /dev/mem: %s\n", prog, strerror(errno));
        exit(1);
    }
    if (lseek(mem, (long)st.addr, 0) < 0L ||
        read(mem, (char *)hdr, sizeof(hdr)) != sizeof(hdr))
        exit(fail("cannot read FGXmon's block"));
    n = hdr[0];
    d = hdr + 1 + n + 8;
    if (n > 15 || d[0] != 'F' || d[1] != 'G' || d[2] != 'X' || d[3] != 'R')
        exit(fail("FGXmon's block has no report descriptor"));
    off = le16(d + 4);
    len = le16(d + 6);
    if (verbose)
        fprintf(stderr,
                "%s: FGXmon is CDA slot %d; its block is $%02X:%04X, %u bytes; %u saves\n",
                prog, st.id, (unsigned)(st.addr >> 16) & 0xFF,
                (unsigned)st.addr, st.size, le16(d + 8));
    if (len == 0)
        exit(fail("no report saved since FGXmon was loaded"));
    if ((unsigned long)off + len > st.size)
        exit(fail("the report runs past FGXmon's block"));

    if (lseek(mem, (long)st.addr + off, 0) < 0L)
        exit(fail("cannot read the report"));
    for (done = 0; done < len; done += n) {
        n = len - done > CHUNK ? CHUNK : len - done;
        if (read(mem, buf, n) != n)
            exit(fail("cannot read the report"));
        fwrite(buf, 1, n, stdout);
    }
    exit(0);
}
