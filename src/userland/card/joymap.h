/* joymap.h -- joymap.c's: the maps of game controllers, joy.map(5). */
#define JOYMAP		"/etc/joy.map"
#define JM_SIZE		31		/* bytes of a map, as the card has it */

int	joymap_line();		/* line, map: 1 a map, 0 nothing to do, -1 it cannot be read */
int	joymap_file();		/* fd of /dev/crypto, name, and does it complain? -1: no */
int	joymap_send();		/* fd, a map or 0 to forget all: as ioctl(2) */
