/* SPDX-License-Identifier: BSD-2-Clause
 * SPDX-FileCopyrightText: Copyright (c) 2026 flux and the FGX contributors
 * FGX-Provenance: 2.11BSD usr/sbin/mkfs/mkfs.c
 *   Ported from usr/sbin/mkfs/mkfs.c, 2.11BSD, which has no notice of its own.
 *   2.11BSD is the work of the Regents of the University of California.
 */
/* mkfs -- mkfs(8): make a 2.11BSD file system.
 *
 * From 2.9 (1996/5/8).  FGX deltas: the half that runs with no system under it is
 * gone; the structures of the disk go through the kernel's own encoders (ufs_sb.c,
 * ufs_dinode.c), for this machine keeps the halves of a long the other way round; and
 * there is no newfs(8) and no disk label to know the size from, so the last block is
 * read first, and a device that has not got it is left as it was.
 */
/*
 * Make a file system.
 * usage: mkfs -s size -i byte/ino -n num -m num filsys
 *
 * NOTE:  the size is specified in filesystem (1k) blocks NOT sectors.
 */

#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/file.h>
#include "ufsdisk.h"
#include <sys/stat.h>

extern void	ufs_sbencode(), ufs_fblkencode(), ufs_fblkdecode();
extern void	ufs_idecode(), ufs_iencode();
extern long	atol(), lseek(), time();
extern char	*optarg;
extern int	optind;

#define	EOF_	(-1)
#define	LOSTFOUNDINO	((ino_t)3)
#define	UMASK	0755
#define	MAXFN	750

time_t	utime;


int	fsi;
int	fso;
char	buf[DEV_BSIZE];

char	fbuf[DEV_BSIZE];
char	sbuf[DEV_BSIZE];
struct	ufs_sb filsys;

u_int	f_i	= 4096;		/* bytes/inode default */
int	f_n	= 100;
int	f_m	= 2;

	daddr_t	alloc();

main(argc,argv)
	int	argc;
	char	**argv;
{
register int c;
	long n;
	char *size = 0;
	char	*special;

	time(&utime);
	while	((c = getopt(argc, argv, "i:m:n:s:")) != EOF_)
		{
		switch	(c)
			{
			case	'i':
				f_i = atoi(optarg);
				break;
			case	'm':
				f_m = atoi(optarg);
				break;
			case	'n':
				f_n = atoi(optarg);
				break;
			case	's':
				size = optarg;
				break;
			default:
				usage();
				break;
			}
		}
	argc -= optind;
	argv += optind;
	if	(argc != 1 || !size || !f_i || !f_m || !f_n)
		usage();
	special = *argv;

	n = atol(size);
/*
 * This fails if the device is mounted.  Nothing is written before the last block
 * could be read: the size is all that is known of the device here.
*/
	fsi = open(special, 0);
	if	(fsi < 0)
		{
		perror(special);
		exit(1);
		}
	if	(n > 0 && (lseek(fsi, (n - 1) * DEV_BSIZE, 0) < 0 ||
		 read(fsi, buf, DEV_BSIZE) != DEV_BSIZE))
		{
		fprintf(stderr, "%s: it has not got %ld blocks\n", special, n);
		exit(1);
		}
	fso = open(special, 1);
	if	(fso < 0)
		{
		perror(special);
		exit(1);
		}

	if	(f_n <= 0 || f_n >= MAXFN)
		f_n = MAXFN;
	if	(f_m <= 0 || f_m > f_n)
		f_m = 3;

	if	(n <= 0)
		{
		printf("Can't make zero length filesystem\n");
		exit(1);
		}
	filsys.sb_volblocks = n;

/*
 * Calculate number of blocks of inodes as follows:
 *
 *	dbtob(n) = # of bytes in the filesystem
 *	dbtob(n) / f_i = # of inodes to allocate
 *	(dbtob(n) / f_i) / INOPB = # of fs blocks of inodes
 *	
 * Pretty - isn't it?
*/
	n = (n * DEV_BSIZE / f_i) / INOPB;
	if	(n <= 0)
		n = 1;
	if	(n > 65500/INOPB)
		n = 65500/INOPB;
	filsys.sb_isize = (unsigned)n + 2;
	printf("isize = %ld\n", n*INOPB);

	filsys.sb_step = f_m;
	filsys.sb_cyl = f_n;
	printf("m/n = %d %d\n", f_m, f_n);
	if	(filsys.sb_isize >= filsys.sb_volblocks)
		{
		printf("%ld/%ld: bad ratio\n", filsys.sb_volblocks, filsys.sb_isize-2);
		exit(1);
		}
	filsys.sb_tfree = 0;
	filsys.sb_tinode = 0;
	bzero(buf, DEV_BSIZE);
	for	(n=2; n!=filsys.sb_isize; n++) {
		wtfs(n, buf);
		filsys.sb_tinode += INOPB;
	}

	bflist();

	fsinit();

	filsys.sb_time = utime;
	filsys.sb_lasti = 1;
	ufs_sbencode(&filsys, sbuf);
	wtfs((long)SBLOCK, sbuf);
	exit(0);
}

/*
 * initialize the file system
 */
struct inode node;
#define PREDEFDIR 3
struct direct root_dir[] = {
	{ ROOTINO, sizeof(struct direct), 1, "." },
	{ ROOTINO, sizeof(struct direct), 2, ".." },
	{ LOSTFOUNDINO, sizeof(struct direct), 10, "lost+found" },
};
struct direct lost_found_dir[] = {
	{ LOSTFOUNDINO, sizeof(struct direct), 1, "." },
	{ ROOTINO, sizeof(struct direct), 2, ".." },
	{ 0, DIRBLKSIZ, 0, 0 },
};

fsinit()
{
	register int i;

	/*
	 * initialize the node
	 */
	node.i_atime = utime;
	node.i_mtime = utime;
	node.i_ctime = utime;
	/*
	 * create the lost+found directory
	 */
	(void)makedir(lost_found_dir, 2);
	for (i = DIRBLKSIZ; i < DEV_BSIZE; i += DIRBLKSIZ)
		bcopy(&lost_found_dir[2], &buf[i], DIRSIZ(lost_found_dir[2].d_namlen));
	node.i_number = LOSTFOUNDINO;
	node.i_mode = IFDIR | UMASK;
	node.i_nlink = 2;
	node.i_size = DEV_BSIZE;
	node.i_addr[0] = alloc();
	wtfs(node.i_addr[0], buf);
	iput(&node);
	/*
	 * create the root directory
	 */
	node.i_number = ROOTINO;
	node.i_mode = IFDIR | UMASK;
	node.i_nlink = PREDEFDIR;
	node.i_size = makedir(root_dir, PREDEFDIR);
	node.i_addr[0] = alloc();
	wtfs(node.i_addr[0], buf);
	iput(&node);
}

/*
 * construct a set of directory entries in "buf".
 * return size of directory.
 */
makedir(protodir, entries)
	register struct direct *protodir;
	int entries;
{
	char *cp;
	int i, spcleft;

	spcleft = DIRBLKSIZ;
	for (cp = buf, i = 0; i < entries - 1; i++) {
		protodir[i].d_reclen = DIRSIZ(protodir[i].d_namlen);
		bcopy(&protodir[i], cp, protodir[i].d_reclen);
		cp += protodir[i].d_reclen;
		spcleft -= protodir[i].d_reclen;
	}
	protodir[i].d_reclen = spcleft;
	bcopy(&protodir[i], cp, DIRSIZ(protodir[i].d_namlen));
	return (DIRBLKSIZ);
}

daddr_t
alloc()
{
	daddr_t bno;

	filsys.sb_tfree--;
	bno = filsys.sb_free[--filsys.sb_nfree];
	if(bno == 0) {
		printf("out of free space\n");
		exit(1);
	}
	if(filsys.sb_nfree <= 0) {
		rdfs(bno, fbuf);
		ufs_fblkdecode(fbuf, &filsys);
	}
	return(bno);
}

rdfs(bno, bf)
daddr_t bno;
char *bf;
{
	int n;

	lseek(fsi, bno*DEV_BSIZE, 0);
	n = read(fsi, bf, DEV_BSIZE);
	if(n != DEV_BSIZE) {
		printf("read error: %ld\n", bno);
		exit(1);
	}
}

wtfs(bno, bf)
daddr_t bno;
char *bf;
{
	int n;

	lseek(fso, bno*DEV_BSIZE, 0);
	n = write(fso, bf, DEV_BSIZE);
	if(n != DEV_BSIZE) {
		printf("write error: %ld\n", bno);
		exit(1);
	}
}

bfree(bno)
daddr_t bno;
{
	if (bno != 0)
		filsys.sb_tfree++;
	if(filsys.sb_nfree >= NICFREE) {
		ufs_fblkencode(&filsys, fbuf);
		wtfs(bno, fbuf);
		filsys.sb_nfree = 0;
	}
	filsys.sb_free[filsys.sb_nfree++] = bno;
}

bflist()
{
	struct inode in;
	char flg[MAXFN];
	int adr[MAXFN];
	register int i, j;
	daddr_t f, d;

	bzero(flg, sizeof flg);
	i = 0;
	for(j=0; j<f_n; j++) {
		while(flg[i])
			i = (i+1)%f_n;
		adr[j] = i+1;
		flg[i]++;
		i = (i+f_m)%f_n;
	}

	bzero(&in, sizeof (in));
	in.i_number = 1;		/* inode 1 is a historical hack */
	in.i_mode = IFREG;
	bfree((daddr_t)0);
	d = filsys.sb_volblocks-1;
	while(d%f_n)
		d++;
	for(; d > 0; d -= f_n)
	for(i=0; i<f_n; i++) {
		f = d - adr[i];
		if(f < filsys.sb_volblocks && f >= filsys.sb_isize)
			bfree(f);
	}
	iput(&in);
}

iput(ip)
register struct inode *ip;
{
	char	b[DEV_BSIZE];
	daddr_t d;

	filsys.sb_tinode--;
	d = itod(ip->i_number);
	if(d >= filsys.sb_isize) {
		printf("ilist too small\n");
		return;
	}
	rdfs(d, b);
	ufs_iencode(&ip->i_din, &b[itoo(ip->i_number) * 64]);
	wtfs(d, b);
}

usage()
	{
	printf("usage: [-s size] [-i bytes/ino] [-n num] [-m num] special\n");
	exit(1);
	/* NOTREACHED */
	}
