/* joymap.c -- which button and axis of a game controller is what: a line of joy.map(5),
 * which is one of SDL's database, made into what the A2FPGA card's microcontroller takes
 * (a2fpga/mcu/PROTOCOL.md, PADMAP), and a file of them sent to it.
 *
 * FGX-Provenance: none.  Original FGX code.
 */
#include <sys/types.h>
#include <sys/ioctl.h>
#include <crypto/cryptodev.h>
#include <ctype.h>
#include <errno.h>
#include <stdio.h>
#include <string.h>
#include "joymap.h"

/* In the card's order.  From the sticks on, two bytes for each. */
static char *places[] = {
	"dpup", "dpdown", "dpleft", "dpright", "a", "b", "x", "y",
	"leftshoulder", "rightshoulder", "lefttrigger", "righttrigger",
	"back", "start", "leftstick", "rightstick", "guide", "touchpad", "misc1",
	"leftx", "lefty", "rightx", "righty" };
#define NPLACE	(sizeof places / sizeof places[0])
#define STICKS	19

static int
hex(s, n)
char *s;
int n;
{
	int v = 0;

	for (; n > 0; n--, s++) {
		if (!isxdigit(*s))
			return (0);
		v = v << 4 | (isdigit(*s) ? *s - '0' : (*s & 0x5F) - 'A' + 10);
	}
	return (v);
}

static int
allhex(s, n)
char *s;
int n;
{
	while (n > 0 && isxdigit(*s))
		n--, s++;
	return (n == 0);
}

static int
number(sp)
char **sp;
{
	int n = 0;

	if (!isdigit(**sp))
		return (-1);
	while (isdigit(**sp) && n < 1000)
		n = n * 10 + *(*sp)++ - '0';
	return (n);
}

/* b3, h0.4, a2, a2~, +a2 or -a2 as the card's byte.  0: there is no such, or no room. */
static int
source(s)
char *s;
{
	int half = 0, n, way;

	if (*s == '+' || *s == '-')
		half = *s++ == '+' ? 2 : 3;
	switch (*s++) {
	case 'b':
		n = number(&s);
		return (n >= 0 && n < 60 && !half && *s == 0 ? n + 1 : 0);
	case 'h':
		n = number(&s);
		if (n < 0 || n > 1 || half || *s++ != '.')
			return (0);
		way = number(&s);
		way = way == 1 ? 0 : way == 2 ? 1 : way == 4 ? 2 : way == 8 ? 3 : -1;
		return (way >= 0 && *s == 0 ? 0x40 + 4 * n + way : 0);
	case 'a':
		n = number(&s);
		if (n < 0 || n > 9)
			return (0);
		if (*s == '~') {
			half ^= 1;
			s++;
		}
		return (*s == 0 ? 0x50 + 4 * n + half : 0);
	}
	return (0);
}

/* The line is cut up. */
int
joymap_line(s, map)
char *s;
unsigned char *map;
{
	char *t, *from;
	int half, k, b, any = 0, vendor, product;

	while (isspace(*s))
		s++;
	if (*s == 0 || *s == '#')
		return (0);
	for (t = s + strlen(s); t > s && isspace(t[-1]);)
		*--t = 0;
	if ((t = index(s, ',')) == 0)
		return (-1);
	if (t == s + 9 && s[4] == ':' && allhex(s, 4) && allhex(s + 5, 4)) {
		vendor = hex(s, 4);
		product = hex(s + 5, 4);
	} else if (t == s + 32 && allhex(s, 32)) {	/* SDL's: a byte the other way about */
		if (hex(s + 26, 2) & 0x80)	/* Linux has a driver for it, with other numbers */
			return (0);
		vendor = hex(s + 10, 2) << 8 | hex(s + 8, 2);
		product = hex(s + 18, 2) << 8 | hex(s + 16, 2);
	} else
		return (-1);
	if (vendor == 0 && product == 0)
		return (-1);
	memset((char *)map, 0, JM_SIZE);
	map[0] = vendor;
	map[1] = vendor >> 8;
	map[2] = product;
	map[3] = product >> 8;
	if ((s = index(t + 1, ',')) == 0)		/* over the name */
		return (-1);
	for (s++; *s; s = t) {
		if ((t = index(s, ',')) != 0)
			*t++ = 0;
		else
			t = s + strlen(s);
		if (*s == 0)
			continue;
		if ((from = index(s, ':')) == 0)
			return (-1);
		*from++ = 0;
		if (strcmp(s, "platform") == 0) {	/* the others have other numbers */
			if (strcmp(from, "Linux") != 0)
				return (0);
			continue;
		}
		half = *s == '+' || *s == '-' ? *s++ : 0;
		for (k = 0; k < NPLACE && strcmp(s, places[k]) != 0; k++)
			;
		if (k == NPLACE || (b = source(from)) == 0)
			continue;
		if (k < STICKS) {
			if (!half)
				map[4 + k] = b;
		} else {
			k = 4 + STICKS + 2 * (k - STICKS);
			if (half)
				map[k + (half == '+')] = b;
			else if (b >= 0x50 && (b & 3) < 2) {	/* all of an axis: its halves */
				map[k] = b & ~3 | (b & 1 ? 2 : 3);
				map[k + 1] = b & ~3 | (b & 1 ? 3 : 2);
			} else
				continue;
		}
		any = 1;
	}
	return (any ? 1 : -1);
}

int
joymap_send(mcu, map)
int mcu;
unsigned char *map;
{
	static struct card_op op;
	static char none[4];

	op.co_op = CO_PADMAP;
	op.co_len = map ? JM_SIZE : 0;
	op.co_arg = map ? (caddr_t)map : (caddr_t)none;
	op.co_ans = (caddr_t)none;
	op.co_max = sizeof none;
	return (ioctl(mcu, CIOCCARD, &op));
}

int
joymap_file(mcu, name, loud)
int mcu, loud;
char *name;
{
	static char line[1024];
	unsigned char map[JM_SIZE];
	FILE *f;
	int at = 0, r, bad = 0;

	if (joymap_send(mcu, (unsigned char *)0) < 0) {
		if (loud)
			fprintf(stderr, "the card's microcontroller takes no maps: it wants program 0.28\n");
		return (loud ? -1 : 0);
	}
	if ((f = fopen(name, "r")) == 0) {		/* no such file: no maps but the card's */
		if (errno == ENOENT && strcmp(name, JOYMAP) == 0)
			return (0);
		perror(name);
		return (-1);
	}
	while (fgets(line, sizeof line, f)) {
		at++;
		if ((r = joymap_line(line, map)) < 0) {
			fprintf(stderr, "%s: line %d is no map\n", name, at);
			bad = -1;
		} else if (r > 0 && joymap_send(mcu, map) < 0) {
			fprintf(stderr, "%s: line %d: the card has room for 8\n", name, at);
			bad = -1;
			break;
		}
	}
	fclose(f);
	return (bad);
}
