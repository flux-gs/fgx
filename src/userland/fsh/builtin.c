/* SPDX-License-Identifier: BSD-2-Clause
 * SPDX-FileCopyrightText: Copyright (c) 2026 flux and the FGX contributors
 *
 * builtin.c -- the commands that are in the shell.
 */
#include "fsh.h"
#include <ctype.h>

int leaving;				/* exit has warned of stopped jobs */

static char *names[] = { ".", ":", "[", "alias", "bg", "break", "cd", "continue", "echo",
	"exec", "exit", "export", "false", "fg", "history", "jobs", "kill", "pwd", "read",
	"source", "test", "true", "type", "umask", "unalias", "unset", "wait", "which",
	"logout", 0 };

int isbuiltin(s)
char *s;
{
	int i;

	for (i = 0; names[i]; i++)
		if (*s == *names[i] && strcmp(s, names[i]) == 0)
			return i;
	return -1;
}

char *biname(i)
int i;
{
	return names[i];
}

static int bad(cmd, a, b)
char *cmd, *a, *b;
{
	flush();
	outs(cmd);
	outs(": ");
	outs(a);
	if (b) {
		outs(": ");
		outs(b);
	}
	outc('\n');
	errflush();
	return 1;
}

/* s so that the shell would read it back. */
static void outq(s)
char *s;
{
	char *t;

	for (t = s; isname(*t) || *t && strchr("/.,:+-%@", *t); t++)
		;
	if (*s && *t == 0) {
		outs(s);
		return;
	}
	outc('\'');
	for (; *s; s++)
		if (*s == '\'')
			outs("'\\''");
		else
			outc(*s);
	outc('\'');
}

static int b_cd(a)
char **a;
{
	static char d[MAXPATHLEN];
	char *to, *old;
	int back, n;

	back = 0;
	to = a[1];
	if (to == 0 && (to = getvar("HOME", 4)) == 0)
		return bad("cd", "no home directory", (char *)0);
	if (strcmp(to, "-") == 0) {
		if ((to = getvar("OLDPWD", 6)) == 0)
			to = getvar("PWD", 3);
		if (to == 0)
			return 1;
		back = 1;
	}
	if (chdir(to) < 0)
		return bad("cd", errname(errno), to);
	if ((old = getvar("PWD", 3)) != 0) {
		strncpy(d, old, sizeof d - 1);
		setvar("OLDPWD", 6, d, 1);
	}
	if (getwd(d))
		setvar("PWD", 3, d, 1);
	if (back && interactive) {
		to = d;
		old = getvar("HOME", 4);
		n = old ? strlen(old) : 0;
		if (n > 1 && strncmp(d, old, n) == 0 && (d[n] == 0 || d[n] == '/')) {
			outc('~');
			to = d + n;
		}
		outs(to);
		outc('\n');
	}
	return 0;
}

static int b_echo(a)
char **a;
{
	int esc, nl, c, i;
	char *s;

	esc = nl = 1;
	for (a++; *a && **a == '-' && (*a)[1]; a++) {
		for (s = *a + 1; *s == 'n' || *s == 'e' || *s == 'E'; s++)
			;
		if (*s)
			break;
		for (s = *a + 1; *s; s++)
			if (*s == 'n')
				nl = 0;
			else
				esc = *s == 'e';
	}
	if (*a && **a == '-' && (*a)[1] == 0)
		a++;
	for (; *a; a++) {
		for (s = *a; *s; s++) {
			if (*s != '\\' || !esc || s[1] == 0) {
				outc(*s);
				continue;
			}
			switch (*++s) {
			case 'a': outc(7); break;
			case 'b': outc(8); break;
			case 'c': return 0;
			case 'e': outc(27); break;
			case 'f': outc(12); break;
			case 'n': outc('\n'); break;
			case 'r': outc('\r'); break;
			case 't': outc('\t'); break;
			case 'v': outc(11); break;
			case '\\': outc('\\'); break;
			case '0':
				c = 0;
				for (i = 0; i < 3 && s[1] >= '0' && s[1] <= '7'; i++)
					c = c * 8 + *++s - '0';
				outc(c);
				break;
			case 'x':
				c = 0;
				for (i = 0; i < 2 && isxdigit(s[1] & 255); i++) {
					s++;
					c = c * 16 + (*s <= '9' ? *s - '0' : (*s & 15) + 9);
				}
				outc(c);
				break;
			default:
				outc('\\');
				outc(*s);
			}
		}
		if (a[1])
			outc(' ');
	}
	if (nl)
		outc('\n');
	return 0;
}

static int number(s, v, cmd)
char *s, *cmd;
long *v;
{
	char *e;

	*v = strtol(s, &e, 10);
	if (*s && *e == 0)
		return 1;
	bad(cmd, "integer expression expected", s);
	return 0;
}

/* test: primaries joined by -a and -o, ! before one.  0 true, 1 false, 2 an error. */
static int b_test(a, n)
char **a;
int n;
{
	static char *two[] = { "=", "==", "!=", "-eq", "-ne", "-lt", "-le", "-gt", "-ge",
		"-nt", "-ot", 0 };
	struct stat sb, sc;
	char *cmd, *s;
	int any, all, not, r, i;
	long x, y;

	cmd = *a;
	if (*cmd == '[') {
		if (strcmp(a[n - 1], "]") != 0) {
			bad("[", "']' expected", (char *)0);
			return 2;
		}
		n--;
	}
	a++;
	n--;
	any = 0;
	all = 1;
	if (n == 0)
		return 1;
	while (n > 0) {
		not = 0;
		while (n > 1 && strcmp(*a, "!") == 0 && !(n == 3 && a[1][0] == '=' ))
			not = !not, a++, n--;
		i = -1;
		if (n >= 3)
			for (i = 0; two[i] && strcmp(two[i], a[1]) != 0; i++)
				;
		if (i >= 0 && two[i]) {
			if (i < 3)
				r = (strcmp(a[0], a[2]) == 0) == (i < 2);
			else if (i < 9) {
				if (!number(a[0], &x, cmd) || !number(a[2], &y, cmd))
					return 2;
				r = i == 3 ? x == y : i == 4 ? x != y : i == 5 ? x < y :
				    i == 6 ? x <= y : i == 7 ? x > y : x >= y;
			} else {
				r = stat(a[0], &sb) == 0 && stat(a[2], &sc) == 0 &&
				    (i == 9 ? sb.st_mtime > sc.st_mtime : sb.st_mtime < sc.st_mtime);
			}
			a += 3;
			n -= 3;
		} else if (n >= 2 && a[0][0] == '-' && a[0][1] && a[0][2] == 0 &&
		    strchr("defhLnprstwxzS", a[0][1]) &&
		    !(n > 2 && (strcmp(a[1], "-a") == 0 || strcmp(a[1], "-o") == 0))) {
			s = a[1];
			switch (a[0][1]) {
			case 'n': r = *s != 0; break;
			case 'z': r = *s == 0; break;
			case 't': r = isatty(atoi(s)); break;
			case 'r': r = access(s, 4) == 0; break;
			case 'w': r = access(s, 2) == 0; break;
			case 'x': r = stat(s, &sb) == 0 && access(s, 1) == 0 &&
				(sb.st_mode & 0111) != 0; break;
			case 'h':
			case 'L': r = lstat(s, &sb) == 0 && (sb.st_mode & S_IFMT) == S_IFLNK; break;
			default:
				r = stat(s, &sb) == 0;
				if (r)
					switch (a[0][1]) {
					case 'd': r = (sb.st_mode & S_IFMT) == S_IFDIR; break;
					case 'f': r = (sb.st_mode & S_IFMT) == S_IFREG; break;
					case 's': r = sb.st_size > 0; break;
					}
			}
			a += 2;
			n -= 2;
		} else {
			r = **a != 0;
			a++;
			n--;
		}
		all = all && r != not;
		if (n == 0)
			break;
		if (strcmp(*a, "-o") == 0) {
			any = any || all;
			all = 1;
		} else if (strcmp(*a, "-a") != 0) {
			bad(cmd, "condition expected", *a);
			return 2;
		}
		a++;
		n--;
	}
	return !(any || all);
}

/* read [-r] name...: a line, in words; the last name takes what is left. */
static int b_read(a)
char **a;
{
	static char b[512];
	int n, raw, got, k, end;
	char c, *s, *e;

	raw = 0;
	for (a++; *a && **a == '-'; a++)
		if (strcmp(*a, "-r") == 0)
			raw = 1;
		else
			return bad("read", "bad option", *a);
	n = got = 0;
	flush();
	if (isatty(0)) {			/* a read of a terminal goes on after ^C */
		fd_set in;

		FD_ZERO(&in);
		FD_SET(0, &in);
		while (select(1, &in, (fd_set *)0, (fd_set *)0, (struct timeval *)0) < 0)
			if (intr || errno != EINTR)
				return 1;
	}
	for (;;) {
		k = read(0, &c, 1);
		if (k < 0 && errno == EINTR && !intr)
			continue;
		if (k <= 0)
			break;
		got = 1;
		if (c == '\n')
			break;
		if (c == '\\' && !raw) {
			if (read(0, &c, 1) <= 0)
				break;
			if (c == '\n')
				continue;
		}
		if (n < sizeof b - 1)
			b[n++] = c;
	}
	end = k <= 0;
	b[n] = 0;
	s = b;
	do {
		while (*s == ' ' || *s == '\t')
			s++;
		if (*a && a[1]) {
			for (e = s; *e && *e != ' ' && *e != '\t'; e++)
				;
		} else {
			e = s + strlen(s);
			while (e > s && (e[-1] == ' ' || e[-1] == '\t'))
				e--;
		}
		c = *e;
		*e = 0;
		if (*a) {
			if (namelen(*a) != strlen(*a) || **a == 0)
				return bad("read", "not an identifier", *a);
			setvar(*a, strlen(*a), s, 0);
		} else
			setvar("REPLY", 5, s, 0);
		*e = c;
		s = e;
	} while (*a && *++a);
	return end;
}

static int b_type(a)
char **a;
{
	int r;
	char *s;

	for (r = 0; *++a; ) {
		if ((s = getalias(*a, strlen(*a))) != 0) {
			outs(*a);
			outs(" is an alias for ");
			outs(s);
		} else if (isbuiltin(*a) >= 0) {
			outs(*a);
			outs(" is a shell builtin");
		} else if ((s = findcmd(*a)) != 0 && access(s, 0) == 0) {
			outs(*a);
			outs(" is ");
			outs(s);
		} else {
			outs(*a);
			outs(" not found");
			r = 1;
		}
		outc('\n');
	}
	return r;
}

static int b_alias(a)
char **a;
{
	char *s, *e;
	int n, r;

	r = 0;
	if (a[1] == 0)
		for (s = aliases, e = aliases + naliases; s < e; s += strlen(s) + 1) {
			n = (int)(strchr(s, '=') - s);
			s[n] = 0;
			outs(s + 1);
			outc('=');
			outq(s + n + 1);
			outc('\n');
			s[n] = '=';
		}
	while (*++a) {
		if ((s = strchr(*a, '=')) != 0 && s > *a) {
			xfail = 0;
			setalias(*a, (int)(s - *a), s + 1);
			r |= xfail;
			xfail = 0;
			continue;
		}
		if ((s = getalias(*a, strlen(*a))) == 0) {
			r = 1;
			continue;
		}
		outs(*a);
		outc('=');
		outq(s);
		outc('\n');
	}
	return r;
}

static int b_export(a)
char **a;
{
	char *s, *e;
	int n;

	if (a[1] == 0)
		for (s = vars, e = vars + nvars; s < e; s += strlen(s) + 1) {
			if (*s != 'E')
				continue;
			n = namelen(s + 1);
			s[n + 1] = 0;
			outs(s + 1);
			outc('=');
			outq(s + n + 2);
			outc('\n');
			s[n + 1] = '=';
		}
	while (*++a) {
		n = namelen(*a);
		if (n == 0 || (*a)[n] != 0 && (*a)[n] != '=')
			return bad("export", "not valid in this context", *a);
		if ((*a)[n])
			setvar(*a, n, *a + n + 1, 1);
		else
			exportvar(*a);
	}
	return 0;
}

int b_source(a)
char **a;
{
	struct frame *f;
	int fd;
	char *s;

	if (a[1] == 0)
		return bad(a[0], "not enough arguments", (char *)0);
	s = strchr(a[1], '/') ? a[1] : (fd = access(a[1], 0)) == 0 ? a[1] : findcmd(a[1]);
	if (s == 0 || (fd = open(s, O_RDONLY, 0)) < 0)
	{
		bad(a[0], s ? errname(errno) : "no such file or directory", a[1]);
		return 127;
	}
	fcntl(fd, F_SETFD, FD_CLOEXEC);
	if ((f = push(F_SRC)) == 0) {
		close(fd);
		xfail = 0;
		return 1;
	}
	f->a = fd;
	f->pc = pc;
	f->np = nsteps;
	f->nt = ntext;
	f->ns = nsrc;
	f->an = an;
	steps[nsteps].op = S_END;
	pc = nsteps;
	return 0;
}

static int b_umask(a)
char **a;
{
	int m;
	char *s;

	if (a[1] == 0) {
		m = umask(0);
		umask(m);
		outc('0' + (m >> 6 & 7));
		outc('0' + (m >> 3 & 7));
		outc('0' + (m & 7));
		outc('\n');
		return 0;
	}
	m = 0;
	for (s = a[1]; *s >= '0' && *s <= '7'; s++)
		m = m * 8 + *s - '0';
	if (*s)
		return bad("umask", "bad umask", a[1]);
	umask(m);
	return 0;
}

int builtin(which, a, n)
int which, n;
char **a;
{
	static char d[MAXPATHLEN];
	char *s, *e;
	int i, k;

	s = names[which];
	switch (*s) {
	case '.':
		return b_source(a);
	case ':':
		return 0;
	case '[':
		return b_test(a, n);
	case 'a':
		return b_alias(a);
	case 'b':
		if (s[1] == 'g')
			return b_fg(a);
		/* break */
	case 'c':
		if (s[1] == 'd')
			return b_cd(a);
		if (!breakloop(a[1] ? atoi(a[1]) : 1, *s == 'c'))
			return bad(s, "not in while, until, select, or repeat loop", (char *)0);
		return 0;
	case 'e':
		if (s[1] == 'c')
			return b_echo(a);
		if (s[2] == 'p')
			return b_export(a);
		/* exit */
	case 'l':
		if (interactive && !leaving && stopped()) {
			complain("you have suspended jobs.", (char *)0);
			leaving = 3;
			return 1;
		}
		finish(a[1] ? atoi(a[1]) : status);
	case 'f':
		return s[1] == 'g' ? b_fg(a) : 1;
	case 'h':
		return b_history(a);
	case 'j':
		return b_jobs(a);
	case 'k':
		return b_kill(a);
	case 'p':
		if (getwd(d) == 0)
			return bad("pwd", errname(errno), (char *)0);
		outs(d);
		outc('\n');
		return 0;
	case 'r':
		return b_read(a);
	case 's':
		return b_source(a);
	case 't':
		if (s[1] == 'r')
			return 0;
		return s[1] == 'e' ? b_test(a, n) : b_type(a);
	case 'u':
		if (s[1] == 'm')
			return b_umask(a);
		for (k = 0, i = 1; a[i]; i++)
			if (s[2] == 's')
				unsetvar(a[i]);
			else if (!setalias(a[i], strlen(a[i]), (char *)0))
				k = bad("unalias", "no such hash table element", a[i]);
		return k;
	case 'w':
		if (s[1] == 'a')
			return b_wait(a);
		for (k = 0; *++a; ) {
			if ((e = getalias(*a, strlen(*a))) != 0) {
				outs(*a);
				outs(": aliased to ");
				outs(e);
			} else if (isbuiltin(*a) >= 0) {
				outs(*a);
				outs(": shell built-in command");
			} else if ((e = findcmd(*a)) != 0)
				outs(e);
			else {
				outs(*a);
				outs(" not found");
				k = 1;
			}
			outc('\n');
		}
		return k;
	}
	return 1;
}
