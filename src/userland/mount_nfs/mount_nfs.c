/* SPDX-License-Identifier: BSD-2-Clause
 * SPDX-FileCopyrightText: Copyright (c) 2026 flux and the FGX contributors
 *
 * FGX-Provenance: 2.11BSD mount(8)
 *   vendor/2.11BSD/usr/sbin/mount/mount_ufs.c, by way of mount_isofs.c, as
 *   the standalone mount_<type> mount.c execs for `-t nfs'.  FGX DELTAS from
 *   BSD's mount_nfs: the MOUNT call that fetches the file handle is the
 *   kernel's and not this program's, because mount(2)'s data is a string of
 *   at most 127 bytes here and a version 3 handle may be 64; so what is
 *   passed is `[options ]a.b.c.d:/path', the server's name resolved here.
 *   The mount is read-only whatever is asked: nfs.mod cannot write.  nfs.mod
 *   is not loaded at boot, so a mount the kernel answers ENODEV loads it
 *   with modload(8) and is retried, as mount_isofs(8) does.
 *   Copyright (c) 1993, 1994 The Regents of the University of California.
 *   All rights reserved.  UCB notice retained per the BSD license; the FGX
 *   header above is BSD-2-Clause (see LICENSE / docs/PROVENANCE.md).
 */
#include <sys/param.h>
#include <sys/mount.h>
#include <sys/socket.h>
#include <sys/wait.h>

#include <netinet/in.h>
#include <arpa/inet.h>

#include <errno.h>
#include <netdb.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>

#include "../mount/mntopts.h"

#define	NFS_DATAMAX	127	/* mount(2)'s data, less its NUL */

void	nfs_usage();
static int nfs_modload();

static struct mntopt mopts[] = {
	MOPT_STDOPTS,
	{ NULL }
};

int
main(argc, argv)
	int argc;
	register char *argv[];
{
	static char std[128], ours[64], data[NFS_DATAMAX + 1];
	struct in_addr in;
	struct hostent *hp;
	register char *opt, *path;
	int ch, mntflags, rv;

	mntflags = 0;
	std[0] = ours[0] = '\0';
	while ((ch = getopt(argc, argv, "ro:")) != EOF)
		switch (ch) {
		case 'r':
			break;		/* it is read-only anyway */
		case 'o':
			/* port=, mountport= and pmapport= go to the kernel;
			 * the rest are mount(8)'s own. */
			for (opt = strtok(optarg, ","); opt != NULL;
			    opt = strtok((char *)NULL, ",")) {
				register char *to;

				to = (strncmp(opt, "port=", 5) == 0 ||
				    strncmp(opt, "mountport=", 10) == 0 ||
				    strncmp(opt, "pmapport=", 9) == 0) ?
				    ours : std;
				if (strlen(to) + strlen(opt) + 2 >
				    (to == ours ? sizeof(ours) : sizeof(std)))
					nfs_usage();
				if (to[0] != '\0')
					(void)strcat(to, ",");
				(void)strcat(to, opt);
			}
			break;
		case '?':
		default:
			nfs_usage();
		}
	argc -= optind;
	argv += optind;

	if (argc != 2)
		nfs_usage();
	if (std[0] != '\0')
		getmntopts(std, mopts, &mntflags);

	if ((path = index(argv[0], ':')) == NULL || path[1] != '/')
		nfs_usage();
	*path++ = '\0';
	in.s_addr = inet_addr(argv[0]);
	if (in.s_addr == (u_long)-1) {
		if ((hp = gethostbyname(argv[0])) == NULL) {
			(void)fprintf(stderr, "mount_nfs: %s: unknown host\n",
			    argv[0]);
			exit(1);
		}
		bcopy(hp->h_addr, (char *)&in, sizeof(in));
	}
	opt = inet_ntoa(in);
	if (strlen(ours) + 1 + strlen(opt) + 1 + strlen(path) > NFS_DATAMAX) {
		(void)fprintf(stderr, "mount_nfs: %s: path too long\n", path);
		exit(1);
	}
	(void)sprintf(data, "%s%s%s:%s", ours, ours[0] ? " " : "", opt, path);
	/* The name as typed follows a newline: what df and mount(8) show,
	 * as Reno's nfs_args.hostname is.  Left off when it will not fit; the
	 * kernel then shows the address. */
	if (strlen(data) + 1 + strlen(argv[0]) + 1 + strlen(path) <= NFS_DATAMAX)
		(void)sprintf(data + strlen(data), "\n%s:%s", argv[0], path);

	mntflags |= MNT_RDONLY;
	rv = mount(MOUNT_NFS, argv[1], mntflags, data);
	if (rv < 0 && errno == ENODEV && nfs_modload("nfs") == 0)
		rv = mount(MOUNT_NFS, argv[1], mntflags, data);
	if (rv < 0) {
		(void)fprintf(stderr, "mount_nfs: %s:%s on %s: %s\n", argv[0],
		    path, argv[1], strerror(errno));
		fflush(stderr);
		exit(1);
	}
	exit(0);
}

/* Load module `name' with /sbin/modload; 0 when it came up.  mount_isofs's
 * iso_modload. */
static int
nfs_modload(name)
	char *name;
{
	char *av[3];
	int pid, st;

	av[0] = "modload";
	av[1] = name;
	av[2] = (char *)0;
	pid = fork();
	if (pid == 0) {
		execv("/sbin/modload", av);
		_exit(127);
	}
	if (pid < 0 || waitpid(pid, &st, 0) != pid)
		return (-1);
	return (st == 0 ? 0 : -1);
}

void
nfs_usage()
{
	(void)fprintf(stderr,
	    "usage: mount_nfs [-r] [-o options] host:/path node\n");
	exit(1);
}
