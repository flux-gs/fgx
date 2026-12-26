/* fioctest.c -- FIOCARD (mmc(4)), its refusals and what it reads.
 *
 * FGX-Provenance: none.  Original FGX code.
 *
 * The A2FPGA card and a root on its SD card.  The picture's memory cannot be read back, so
 * what gets there is for the eye and the test bench (sd_card_tb.sv, picture_tb.sv); here it is
 * the errors, how far the structure moves on, and that a file written a moment ago is on
 * the SD card by then.
 */
#include <sys/types.h>
#include <sys/ioctl.h>
#include <stdio.h>
#include <errno.h>
#include <fcntl.h>
#include "../card/card.h"

static char buf[4096];
static int bad;

static void is(char *what, int fd, long off, long len, int err, long done)
{
	struct fiocard fc;
	int e;

	fc.fc_off = off;
	fc.fc_len = len;
	errno = 0;
	e = ioctl(fd, FIOCARD, (char *)&fc) < 0 ? errno : 0;
	if (e != err || fc.fc_off != off + done || fc.fc_len != len - done) {
		bad++;
		printf("%s: error %d not %d, %ld done not %ld\n", what, e, err, fc.fc_off - off, done);
	}
}

int main(void)
{
	int fd, n;

	if ((fd = open("/tmp/fio", O_RDWR | O_CREAT | O_TRUNC, 0600)) < 0) {
		perror("/tmp/fio");
		return 1;
	}
	for (n = 0; n < 75; n++)
		write(fd, buf, 4096);			/* 300 blocks, past the first indirect one */
	write(fd, buf, 100);
	lseek(fd, 500L * 1024, 0);
	write(fd, buf, 1024);
	if (card_open("fioctest") < 0)
		return 1;
	card_mode(CARD_640);
	card_wr(3, 0);
	card_wr(4, 0);
	card_wr(6, 0);
	is("all of it", fd, 0L, 300L * 1024, 0, 300L * 1024);
	if (card_rd(3) != 0xFC || card_rd(4) != 0x83)	/* 230,400 is a page, and it stays at the end */
		bad++, printf("the pointer: %x %x\n", card_rd(3), card_rd(4));
	is("nothing", fd, 1024L, 0L, 0, 0L);
	is("a piece", fd, 299L * 1024, 1024L, 0, 1024L);
	is("into a hole", fd, 299L * 1024, 4096L, EINVAL, 2048L);
	is("past the end", fd, 500L * 1024, 2048L, EINVAL, 0L);
	is("far past it", fd, 600L * 1024, 1024L, EINVAL, 0L);
	is("an odd place", fd, 512L, 1024L, EINVAL, 0L);
	is("an odd length", fd, 0L, 1000L, EINVAL, 0L);
	is("before it", fd, -1024L, 1024L, EINVAL, 0L);
	card_close();
	close(fd);
	unlink("/tmp/fio");
	fd = open("/", O_RDONLY);
	is("a directory", fd, 0L, 1024L, ENOTTY, 0L);
	close(fd);
	puts(bad ? "FIO BAD" : "FIO GOOD");
	return bad;
}
