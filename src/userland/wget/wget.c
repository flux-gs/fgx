/* SPDX-License-Identifier: BSD-2-Clause
 * SPDX-FileCopyrightText: Copyright (c) 2026 flux and the FGX contributors
 * FGX-Provenance: connect_to_host(), sendall() and the form with a host, a port and a path
 * are davepl/pdpsrc's bsd/wget/wget.c, commit e77a0bd, vendor/pdpsrc/bsd/wget.
 *
 * wget.c -- fetch a file by http or, with the A2FPGA card, https.
 *
 * A URL's file goes under its own name, once all of it is there.  The older form
 * writes the whole answer, headers and all, to standard output, as it always has.
 */
#include <sys/types.h>
#include <sys/socket.h>
#include <netinet/in.h>
#include <arpa/inet.h>
#include <errno.h>
#include <fcntl.h>
#include <netdb.h>
#include <signal.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>
#include "../fcrypt/ftls.h"

#define BUFSIZE		2048
#define OUTSIZE		4096
#define LINE		1100		/* of a header, and so of a new place */
#define HOPS		10
#define AGAIN		(-2)		/* fetch(): the card started again */

struct url {
	int	tls;
	u_int	port;
	char	host[128];
	char	path[LINE];
};

static struct url here, there;
static char buf[BUFSIZE], out[OUTSIZE], line[LINE], temp[160], from[LINE + 240];
static int nbuf, at, nout;
static int sock = -1, fd = -1;		/* the server's, and the file's */
static int unchecked, quiet, tty, shown;	/* shown: how far it is, on the last line */
static long done;			/* bytes of the file */

/* What is said next begins a line. */
static void
new_line()
{
	if (shown)
		fputc('\n', stderr);
	shown = 0;
}

/* ---- one connection ---- */

static int
connect_to_host(host, port)
char *host;
u_int port;
{
	struct hostent *he;
	struct sockaddr_in sa;
	int s;

	memset((char *)&sa, 0, sizeof sa);
	sa.sin_family = AF_INET;
	sa.sin_addr.s_addr = inet_addr(host);
	if (sa.sin_addr.s_addr == INADDR_NONE) {
		he = gethostbyname(host);
		if (!he || he->h_addrtype != AF_INET ||
		    he->h_length != sizeof sa.sin_addr || !he->h_addr) {
			fprintf(stderr, "wget: unknown IPv4 host %s\n", host);
			return -1;
		}
		memcpy((char *)&sa.sin_addr, (char *)he->h_addr, he->h_length);
	}
	if ((s = socket(AF_INET, SOCK_STREAM, 0)) < 0) {
		perror("wget: socket");
		return -1;
	}
	sa.sin_port = htons(port);
	if (connect(s, (struct sockaddr *)&sa, sizeof sa) < 0) {
		fprintf(stderr, "wget: %s, port %u: ", host, port);
		perror("connect failed");
		close(s);
		return -1;
	}
	return s;
}

static int
sendall(d, p, n)
int d, n;
char *p;
{
	int k;

	while (n) {
		k = write(d, p, n);
		if (k < 0 && errno == EINTR)
			continue;
		if (k <= 0)
			return -1;
		p += k;
		n -= k;
	}
	return 0;
}

/* The next byte from the server is buf[at]: how many there are, 0 at its end, or -1, which
 * is told of. */
static int
more()
{
	if (at < nbuf)
		return nbuf - at;
	at = 0;
	if (here.tls) {
		if ((nbuf = tls_read(buf, sizeof buf)) < 0) {
			new_line();
			fprintf(stderr, "wget: %s: %s\n", here.host, tls_why());
		}
	} else {
		while ((nbuf = read(sock, buf, sizeof buf)) < 0 && errno == EINTR)
			;
		if (nbuf < 0) {
			new_line();
			perror("wget: read");
		}
	}
	if (nbuf >= 0)
		return nbuf;
	nbuf = 0;
	return -1;
}

/* A line of it into line, without its end; what is too long for it is left out, and then
 * 1 is given back and not 0.  -1 if there is no whole line. */
static int
getline_()
{
	int n = 0, c, over = 0;

	for (;;) {
		if ((c = more()) <= 0) {
			if (c == 0) {
				new_line();
				fprintf(stderr, "wget: %s: the answer is cut short\n", here.host);
			}
			return -1;
		}
		c = buf[at++];
		if (c == '\n')
			break;
		if (n < LINE - 1)
			line[n++] = c;
		else
			over = 1;
	}
	if (n > 0 && line[n - 1] == '\r')
		n--;
	line[n] = 0;
	return over;
}

/* ---- the file ---- */

static int
flush()
{
	if (nout > 0 && sendall(fd, out, nout) < 0) {
		new_line();
		perror("wget: write");
		return -1;
	}
	nout = 0;
	return 0;
}

/* n bytes of the file, or all there are if n is -1: 0, or -1. */
static int
body(n, size)
long n, size;
{
	int k;

	while (n != 0) {
		if ((k = more()) < 0)
			return -1;
		if (k == 0) {
			if (n < 0)
				return 0;
			new_line();
			fprintf(stderr, "wget: %s: the file is cut short, at %ld bytes\n", here.host, done);
			return -1;
		}
		if (n > 0 && k > n)
			k = n;
		if (k > OUTSIZE - nout)
			k = OUTSIZE - nout;
		memcpy(out + nout, buf + at, k);
		at += k;
		nout += k;
		done += k;
		if (n > 0)
			n -= k;
		if (nout == OUTSIZE) {
			if (flush() < 0)
				return -1;
			if (tty && !quiet) {
				shown = 1;
				if (size >= 0)
					fprintf(stderr, "\r%ld of %ld", done, size);
				else
					fprintf(stderr, "\r%ld", done);
			}
		}
	}
	return 0;
}

/* The number in line that p points to, in base 10 or 16: -1 if there is none, or it is one
 * that a long does not hold. */
static long
number(p, base)
char *p;
int base;
{
	long n = 0;
	int c, some = 0;

	while (*p == ' ' || *p == '\t')
		p++;
	for (;; p++, some = 1) {
		c = *p;
		if (c >= '0' && c <= '9')
			c -= '0';
		else if (base == 16 && (c | 32) >= 'a' && (c | 32) <= 'f')
			c = (c | 32) - 'a' + 10;
		else
			break;
		if (n > (0x7fffffffL - c) / base)
			return -1;
		n = n * base + c;
	}
	return !some || (c && c != ' ' && c != '\t' && c != ';') ? -1 : n;
}

static int
chunks()
{
	long n;

	for (;;) {
		if (getline_() < 0)
			return -1;
		if ((n = number(line, 16)) < 0) {
			new_line();
			fprintf(stderr, "wget: %s: the answer makes no sense\n", here.host);
			return -1;
		}
		if (n == 0)			/* and what may follow it does not matter */
			return 0;
		if (body(n, -1L) < 0 || getline_() < 0)
			return -1;
	}
}

/* ---- URLs ---- */

/* u is s, or where s leads from u: 0, or -1 if it is not one of ours. */
static int
parse(u, s)
struct url *u;
char *s;
{
	char *p, *q;
	long port;
	int n;

	for (p = s; *p; p++)
		if ((*p & 0xff) <= ' ' || *p == 127)
			return -1;
	if ((p = strchr(s, '#')) != 0)
		*p = 0;
	if (strncasecmp(s, "http://", 7) == 0) {
		u->tls = 0;
		s += 5;
	} else if (strncasecmp(s, "https://", 8) == 0) {
		u->tls = 1;
		s += 6;
	}
	if (s[0] == '/' && s[1] == '/') {
		s += 2;
		n = strcspn(s, "/?");
		p = s + n;
		u->port = u->tls ? 443 : 80;
		for (q = s; q < p && *q != ':'; q++)
			if (*q == '@' || *q == '[')
				return -1;
		if (q == s || q - s >= sizeof u->host)
			return -1;
		if (q < p) {
			for (port = 0, n = 1; q + n < p; n++) {
				if (q[n] < '0' || q[n] > '9' || (port = port * 10 + q[n] - '0') > 65535L)
					return -1;
			}
			if (port == 0)
				return -1;
			u->port = port;
		}
		memcpy(u->host, s, q - s);
		u->host[q - s] = 0;
		s = p;
		strcpy(u->path, "/");
		if (*s == '/')
			s++;
	} else if (u->host[0] == 0)
		return -1;
	else if (*s == '/') {
		strcpy(u->path, "/");
		s++;
	} else {				/* beside the last one */
		u->path[strcspn(u->path, "?")] = 0;
		if (*s != '?')
			strrchr(u->path, '/')[1] = 0;
	}
	if (strlen(u->path) + strlen(s) >= sizeof u->path)
		return -1;
	strcat(u->path, s);
	return 0;
}

/* The name for its file: what is behind the last / of the path. */
static char *
name_of(u)
struct url *u;
{
	static char name[64];
	char *p;
	int n;

	p = u->path + strcspn(u->path, "?");
	for (n = 0; p[-1] != '/'; n++)
		p--;
	if (n == 0 || n >= 56 || (p[0] == '.' && (n == 1 || (n == 2 && p[1] == '.'))))
		return n >= 56 ? (char *)0 : "index.html";
	memcpy(name, p, n);
	name[n] = 0;
	return name;
}

/* ---- */

static void
hang_up()
{
	if (sock < 0)
		return;
	if (here.tls)
		tls_close();
	close(sock);
	sock = -1;
}

static void
stop()
{
	signal(SIGINT, SIG_IGN);
	hang_up();
	if (temp[0])
		unlink(temp);
	_exit(1);
}

/* All of p to the server. */
static int
say(p)
char *p;
{
	if (here.tls) {
		if (tls_write(p, strlen(p)) >= 0)
			return 0;
		fprintf(stderr, "wget: %s: %s\n", here.host, tls_why());
	} else {
		if (sendall(sock, p, strlen(p)) == 0)
			return 0;
		perror("wget: write");
	}
	return -1;
}

/* What is at here, into fd: 0; 1 if it is somewhere else, which is there then; or -1.  It
 * is AGAIN if that is the card's doing. */
static int
fetch()
{
	long size = -1;
	int code, chunked = 0, moved = 0, k;
	char *p;

	nbuf = at = nout = 0;
	done = 0;
	if ((sock = connect_to_host(here.host, here.port)) < 0)
		return -1;
	if (here.tls && tls_open(sock, here.host, unchecked ? TLS_UNCHECKED : 0) < 0) {
		fprintf(stderr, "wget: %s: %s\n", here.host, tls_why());
		return tls_lost() ? AGAIN : -1;
	}
	/* 1.1, for its chunks say where the end is: there are servers that end a file of 1.0's
	 * by breaking off.  In one piece, as it is one record. */
	sprintf(from, "GET %s HTTP/1.1\r\nHost: %s", here.path, here.host);
	if (here.port != (here.tls ? 443 : 80))
		sprintf(from + strlen(from), ":%u", here.port);
	strcat(from, "\r\nUser-Agent: wget\r\nAccept-Encoding: identity\r\nConnection: close\r\n\r\n");
	if (say(from) < 0)
		goto bad;
	do {				/* 100 and its like come before the answer */
		if (getline_() < 0)
			goto bad;
		if (strncmp(line, "HTTP/1.", 7) != 0 || (p = strchr(line, ' ')) == 0 ||
		    (code = atoi(p)) < 100 || code > 999) {
			fprintf(stderr, "wget: %s: that is no answer of http\n", here.host);
			return -1;
		}
		strncpy(from, p + 1, 100);
		from[100] = 0;
		for (;;) {
			if ((k = getline_()) < 0)
				goto bad;
			if (line[0] == 0)
				break;
			if (strncasecmp(line, "Content-Length:", 15) == 0) {
				if ((size = number(line + 15, 10)) < 0) {
					fprintf(stderr, "wget: %s: a size that makes no sense\n", here.host);
					return -1;
				}
			} else if (strncasecmp(line, "Transfer-Encoding:", 18) == 0) {
				for (p = line + 18; *p == ' ' || *p == '\t'; p++)
					;
				chunked = strncasecmp(p, "chunked", 7) == 0;
				if (!chunked && strncasecmp(p, "identity", 8) != 0) {
					fprintf(stderr, "wget: %s: %s\n", here.host, line);
					return -1;
				}
			} else if (strncasecmp(line, "Location:", 9) == 0 && (code == 301 ||
			    code == 302 || code == 303 || code == 307 || code == 308)) {
				for (p = line + 9; *p == ' ' || *p == '\t'; p++)
					;
				there = here;
				if (k > 0 || parse(&there, p) < 0) {
					fprintf(stderr, "wget: %s: it is at %.200s\n", here.host, p);
					return -1;
				}
				moved = 1;
			}
		}
	} while (code < 200);
	if (moved)
		return 1;
	if (code >= 300) {
		for (p = from; *p; p++)
			if (*p < ' ' || *p == 127)
				*p = '?';
		fprintf(stderr, "wget: %s%.200s: %s\n", here.host, here.path, from);
		return -1;
	}
	if (chunked)
		size = -1;
	k = code == 204 ? 0 : chunked ? chunks() : body(size, size);
	if (k == 0)
		k = flush();
	new_line();
	if (k == 0)
		return 0;
bad:
	return here.tls && tls_lost() ? AGAIN : -1;
}

static int
get(url, file)
char *url, *file;
{
	int hops, tries, r;

	/* host/path will do, but not somebody else's scheme. */
	if (strstr(url, "://") == 0) {
		if (strlen(url) + 8 > sizeof line) {
			fputs("wget: that is too long\n", stderr);
			return 1;
		}
		sprintf(line, "http://%s", url);
		url = line;
	}
	if (parse(&here, url) < 0) {
		fprintf(stderr, "wget: %s: only http://host/path and https://host/path\n", url);
		return 1;
	}
	if (file == 0 && (file = name_of(&here)) == 0) {
		fputs("wget: its name is too long for a file: give one with -O\n", stderr);
		return 1;
	}
	if (strcmp(file, "-") == 0)
		fd = 1;
	else {
		if (strlen(file) + 7 > sizeof temp) {
			fprintf(stderr, "wget: %s: too long\n", file);
			return 1;
		}
		sprintf(temp, "%s.%u", file, getpid());
		if ((fd = open(temp, O_WRONLY | O_CREAT | O_TRUNC, 0666)) < 0) {
			perror(temp);
			temp[0] = 0;
			return 1;
		}
	}
	for (hops = tries = 0;;) {
		r = fetch();
		hang_up();
		if (r == AGAIN && tries++ == 0 && (done == 0 || (fd != 1 && lseek(fd, 0L, 0) == 0))) {
			fputs("wget: once more\n", stderr);
			continue;
		}
		if (r != 1)
			break;
		if (++hops > HOPS) {
			fprintf(stderr, "wget: it was sent on more than %d times\n", HOPS);
			break;
		}
		if (here.tls && !there.tls && !unchecked) {
			fprintf(stderr, "wget: http://%s%.200s: from https to http only with -k\n",
			    there.host, there.path);
			break;
		}
		here = there;
		if (!quiet)
			fprintf(stderr, "at %s://%s%.200s\n", here.tls ? "https" : "http",
			    here.host, here.path);
	}
	if (fd != 1 && close(fd) < 0 && r == 0) {
		perror(temp);
		r = -1;
	}
	if (r == 0 && temp[0] && rename(temp, file) < 0) {
		perror(file);
		r = -1;
	}
	if (r != 0) {
		if (temp[0])
			unlink(temp);
		return 1;
	}
	if (!quiet)
		fprintf(stderr, "%s: %ld bytes\n", fd == 1 ? "all" : file, done);
	return 0;
}

/* wget host port path */
static int
old(argv)
char **argv;
{
	char *cp;
	long portnum = 0;
	int n;

	for (cp = argv[2]; *cp; cp++) {
		if (*cp < '0' || *cp > '9')
			break;
		portnum = portnum * 10 + (*cp - '0');
		if (portnum > 65535L)
			break;
	}
	if (*cp || !portnum || !argv[1][0] || argv[3][0] != '/')
		goto invalid;
	for (n = 1; n <= 3; n++)
		for (cp = argv[n]; *cp; cp++)
			if ((*cp & 0xff) <= 32 || *cp == 127)
				goto invalid;
	if ((sock = connect_to_host(argv[1], (u_int)portnum)) < 0)
		return 1;
	if (say("GET ") || say(argv[3]) || say(" HTTP/1.0\r\nHost: ") || say(argv[1]) ||
	    say(":") || say(argv[2]) || say("\r\n\r\n"))
		return 1;
	for (;;) {
		n = read(sock, buf, sizeof buf);
		if (n < 0 && errno == EINTR)
			continue;
		if (n < 0 || (n && sendall(1, buf, n))) {
			perror("wget");
			return 1;
		}
		if (!n)
			return 0;
	}
invalid:
	fputs("wget: expected host, port 1..65535 and /path\n", stderr);
	return 1;
}

int
main(argc, argv)
int argc;
char **argv;
{
	extern char *optarg;
	extern int optind;
	char *file = 0;
	int c;

	if (argc == 4 && argv[1][0] != '-')
		return old(argv);
	while ((c = getopt(argc, argv, "kqO:")) != -1)
		switch (c) {
		case 'k':
			unchecked = 1;
			break;
		case 'q':
			quiet = 1;
			break;
		case 'O':
			file = optarg;
			break;
		default:
			goto usage;
		}
	if (optind != argc - 1) {
usage:
		fputs("usage: wget [-kq] [-O file] url\n       wget host port /path\n", stderr);
		return 2;
	}
	tty = isatty(2);
	signal(SIGPIPE, SIG_IGN);
	signal(SIGINT, stop);
	signal(SIGTERM, stop);
	signal(SIGHUP, stop);
	return get(argv[optind], file);
}
