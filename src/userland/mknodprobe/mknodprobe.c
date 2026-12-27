/* mknodprobe - mknod(2), and mkdir(2) which has its way in.
 *
 * FGX-Provenance: none
 */
#include <sys/types.h>
#include <sys/stat.h>
#include <errno.h>
#include <fcntl.h>
#include <stdio.h>
#include <unistd.h>

#define NODE	"/tmp/mknp"

static int fails;

static void
ok(what, good)
char *what;
int good;
{
	if (!good)
		printf("MK FAIL %s (errno %d)\n", what, errno);
	fails += !good;
}

main()
{
	struct stat nul, zero, st;
	char c;
	int fd;

	unlink(NODE);
	rmdir(NODE);
	umask(022);
	ok("the real ones", stat("/dev/null", &nul) == 0 && stat("/dev/sd0", &zero) == 0);

	ok("a character device", mknod(NODE, S_IFCHR | 0666, nul.st_rdev) == 0);
	ok("what it is", stat(NODE, &st) == 0 && st.st_mode == (S_IFCHR | 0644) &&
	    st.st_rdev == nul.st_rdev && st.st_nlink == 1 && st.st_uid == 0);
	ok("it is there already", mknod(NODE, S_IFCHR | 0666, 0) < 0 && errno == EEXIST);
	fd = open(NODE, O_RDWR);
	ok("it is the null device", fd >= 0 && write(fd, "x", 1) == 1 && read(fd, &c, 1) == 0);
	close(fd);
	ok("and goes", unlink(NODE) == 0 && stat(NODE, &st) < 0 && errno == ENOENT);

	ok("a block device", mknod(NODE, S_IFBLK | 07600, zero.st_rdev) == 0 &&
	    stat(NODE, &st) == 0 && st.st_mode == (S_IFBLK | 07600) && st.st_rdev == zero.st_rdev);
	unlink(NODE);

	ok("a file", mknod(NODE, S_IFREG | 0644, 0) < 0 && errno == EINVAL);
	ok("no type", mknod(NODE, 0644, 0) < 0 && errno == EINVAL);
	ok("nothing is left", stat(NODE, &st) < 0 && errno == ENOENT);
	ok("no such directory", mknod("/tmp/nodir/x", S_IFCHR | 0666, 0) < 0 && errno == ENOENT);

	ok("mkdir", mkdir(NODE, S_IFCHR | 07777) == 0 && stat(NODE, &st) == 0 &&
	    st.st_mode == (S_IFDIR | 0755) && st.st_nlink == 2);
	ok("mkdir again", mkdir(NODE, 0777) < 0 && errno == EEXIST);
	rmdir(NODE);

	chmod("/tmp", 01777);
	ok("another user", seteuid(1) == 0);
	ok("may not", mknod(NODE, S_IFCHR | 0666, nul.st_rdev) < 0 && errno == EPERM);
	ok("nor have it be a file", mknod(NODE, S_IFREG | 0666, 0) < 0 && errno == EPERM);
	ok("but may have a directory", mkdir(NODE, 0700) == 0);
	rmdir(NODE);
	seteuid(0);
	printf("MKDONE %d failed\n", fails);
	return fails;
}
