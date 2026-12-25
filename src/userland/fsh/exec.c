/* SPDX-License-Identifier: BSD-2-Clause
 * SPDX-FileCopyrightText: Copyright (c) 2026 flux and the FGX contributors
 *
 * exec.c -- run(), which walks the steps, and what it needs: frames, redirections,
 * starting programs.
 *
 * Programs are started with vfork(2), which copies nothing.  fork(2) is for what has
 * to be a second shell: ( ), a block or a built-in in a pipe, a block with &, $( ),
 * and the rest of a loop that ^Z stopped.  Such a child goes on in the same run(),
 * to the step `stop'.
 */
#include "fsh.h"

#define NASG	12

int status, lastbg, subsh, interactive, mon, shpid, nfr, pc;
volatile int intr;
struct frame fr[NFRAME];
jmp_buf top;

static int stop = -1;			/* a child ends here */
static struct redir rd[NREDIR];
static char *asg[NASG];
static int nrd, nas;
static int pin, pout, nextpin;		/* the command's ends of the pipe, or -1 */
static int curjob;				/* the job being made, or -1 */
static int bg, el, stat0;		/* &; the part's EL_; the status is there */
static int textat, textn;

struct frame *push(type)
int type;
{
	struct frame *f;
	int below;

	if (nfr == NFRAME) {
		complain("nested too deep", (char *)0);
		xfail = 1;
		return 0;
	}
	below = nfr ? fr[nfr - 1].an : 0;
	f = &fr[nfr++];
	f->type = type;
	f->an = below;
	f->st = 0;
	f->nsave = 0;
	f->a = -1;
	f->b = f->c = 0;
	return f;
}

void putback(f)
struct frame *f;
{
	while (f->nsave > 0) {
		f->nsave--;
		if (f->was[f->nsave] < 0)
			close(f->fd[f->nsave]);
		else {
			dup2(f->was[f->nsave], f->fd[f->nsave]);
			close(f->was[f->nsave]);
		}
	}
}

void pop()
{
	struct frame *f;

	f = &fr[--nfr];
	flush();
	putback(f);
	if (f->type == F_PIN && f->a >= 0)
		jobs[f->a].said = J_QUIET;
	if (f->type == F_SRC) {
		if (f->a >= 0)
			close(f->a);
		nsteps = f->np;
		ntext = f->nt;
		nsrc = f->ns;
	}
}

/* fd's own file goes out of the way, once. */
static int save(f, fd)
struct frame *f;
int fd;
{
	int i, k;

	for (i = 0; i < f->nsave; i++)
		if (f->fd[i] == fd)
			return 0;
	if (i == NSAVE) {
		complain("too many redirections", (char *)0);
		return -1;
	}
	k = fcntl(fd, F_DUPFD, 10);
	if (k >= 0)
		fcntl(k, F_SETFD, FD_CLOEXEC);
	f->fd[i] = fd;
	f->was[i] = k;
	f->nsave++;
	return 0;
}

/* The redirections in rd[].  f 0: for good. */
int doredir(f)
struct frame *f;
{
	struct redir *r;
	int fd, type;

	flush();
	for (r = rd; r < rd + nrd; r++) {
		type = r->type;
		if (f && save(f, r->fd) < 0)
			return -1;
		if (type == R_DUP) {
			if (r->to[0] == '-' && r->to[1] == 0) {
				close(r->fd);
				continue;
			}
			if (r->to[0] >= '0' && r->to[0] <= '9' && r->to[1] == 0) {
				if (dup2(r->to[0] - '0', r->fd) < 0) {
					r->to[1] = 0;
					complain(r->to, "bad file descriptor");
					return -1;
				}
				continue;
			}
			if (r->fd != 1) {
				complain("file number expected", (char *)0);
				return -1;
			}
			type = R_ALL;
		}
		if (f && type >= R_ALL && save(f, 2) < 0)
			return -1;
		fd = open(r->to, type == R_IN ? O_RDONLY :
		    type == R_APP || type == R_ALLAPP ? O_WRONLY | O_CREAT | O_APPEND :
		    O_WRONLY | O_CREAT | O_TRUNC, 0666);
		if (fd < 0) {
			complain(errname(errno), r->to);
			return -1;
		}
		if (fd != r->fd) {
			dup2(fd, r->fd);
			close(fd);
		}
		if (type >= R_ALL)
			dup2(1, 2);
	}
	return 0;
}

static void addredir(s)
struct step *s;
{
	int n;

	if (nrd == NREDIR) {
		complain("too many redirections", (char *)0);
		xfail = 1;
		return;
	}
	n = ac;
	expand(text + s->a, X_ONE);
	if (xfail)
		return;
	rd[nrd].fd = s->n & 15;
	rd[nrd].type = s->n >> 4;
	rd[nrd++].to = av[n];
	ac = n;
	av[n] = 0;
}

/* Where name is: a static path, or 0. */
char *findcmd(name)
char *name;
{
	static char path[128];
	struct stat sb;
	char *p, *d;
	int n;

	if (strchr(name, '/'))
		return name;
	n = strlen(name);
	for (p = getvar("PATH", 4); p && n; p = *p ? p + 1 : 0) {
		for (d = path; *p && *p != ':'; p++)
			if (d < path + sizeof path - n - 2)
				*d++ = *p;
		if (d == path)
			*d++ = '.';
		*d++ = '/';
		strcpy(d, name);
		if (stat(path, &sb) == 0 && (sb.st_mode & S_IFMT) == S_IFREG &&
		    (sb.st_mode & 0111))
			return path;
	}
	return 0;
}

/* In a child: its process group, and the signals as programs expect them. */
void child(job, bg)
int job, bg;
{
	if (mon) {
		if (!bg && jobs[job].pgrp == 0)
			ttypgrp(getpid());
		setpgrp(0, jobs[job].pgrp ? jobs[job].pgrp : getpid());
	}
	signal(SIGINT, SIG_DFL);
	signal(SIGQUIT, SIG_DFL);
	signal(SIGTERM, SIG_DFL);
	signal(SIGHUP, SIG_DFL);
	signal(SIGCHLD, SIG_DFL);
	signal(SIGTSTP, SIG_DFL);
	signal(SIGTTIN, SIG_DFL);
	signal(SIGTTOU, SIG_DFL);
}

/* A second shell, of this job or (-1) of none.  0 in the child. */
static int second(job, bg)
int job, bg;
{
	int pid;

	flush();
	if ((pid = fork()) < 0) {
		complain("fork failed", errname(errno));
		return -1;
	}
	if (pid == 0) {
		if (job >= 0)
			child(job, bg);
		subsh = 1;
		interactive = mon = 0;
		curjob = -1;
		return 0;
	}
	if (job >= 0)
		addproc(job, pid, 0);
	return pid;
}

/* $(s): the descriptor its output is read from. */
int runsub(s, n, tick, pid)
char *s;
int n, tick, *pid;
{
	int p[2];
	char *d;

	if (pipe(p) < 0) {
		complain("pipe failed", errname(errno));
		return -1;
	}
	if ((*pid = second(-1, 0)) < 0) {
		close(p[0]);
		close(p[1]);
		return -1;
	}
	if (*pid > 0) {
		close(p[1]);
		return p[0];
	}
	signal(SIGINT, SIG_DFL);
	signal(SIGCHLD, SIG_DFL);
	close(p[0]);
	if (p[1] != 1) {
		dup2(p[1], 1);
		close(p[1]);
	}
	if (n >= NSRC)
		n = NSRC - 1;
	for (d = src; n > 0; n--) {
		if (tick && *s == '\\' && n > 1 && (s[1] == '`' || s[1] == '\\' || s[1] == '$'))
			s++, n--;
		*d++ = *s++;
	}
	*d = 0;
	longjmp(top, 2);
}

/* Is there nothing to do after step i? */
static int tail(i)
int i;
{
	while (steps[i].op == S_PEND || steps[i].op == S_NOP)
		i++;
	return subsh && nfr <= 1 && (i == stop || stop < 0 && steps[i].op == S_END &&
	    fr[0].type == F_SRC && fr[0].a == -1);
}

static void closepipes()
{
	if (pin >= 0)
		close(pin);
	if (pout >= 0)
		close(pout);
	pin = nextpin;
	pout = nextpin = -1;
}

/* The program av[], as part of the job curjob; inplace: instead of this shell. */
static void launch(inplace)
int inplace;
{
	char *path, **env;
	int pid;

	path = findcmd(av[0]);
	env = mkenv(asg, nas);
	flush();
	if (!inplace) {
		if ((pid = vfork()) < 0) {
			complain("fork failed", errname(errno));
			status = 1;
			return;
		}
		if (pid > 0) {
			addproc(curjob, pid, 0);
			return;
		}
		child(curjob, bg);
	}
	if (nextpin >= 0)
		close(nextpin);
	if (pin >= 0) {
		dup2(pin, 0);
		close(pin);
	}
	if (pout >= 0) {
		dup2(pout, 1);
		close(pout);
	}
	if (doredir((struct frame *)0) < 0)
		_exit(1);
	if (path == 0) {
		complain("command not found", av[0]);
		_exit(127);
	}
	execve(path, av, env);
	pid = errno;
	if (pid == ENOEXEC) {			/* a script without #! */
		av[0] = path;
		av[-1] = "sh";
		execve("/bin/sh", av - 1, env);
	}
	complain(errname(pid), av[0]);
	_exit(pid == ENOENT ? 127 : 126);
}

/* break, continue: out of n loops, or to the next turn of the nth. */
int breakloop(n, again)
int n, again;
{
	struct frame *f;
	int i;

	for (i = nfr - 1; i >= 0 && fr[i].type != F_SRC; i--)
		if (fr[i].type == F_LOOP || fr[i].type == F_FOR)
			break;
	if (i < 0 || fr[i].type == F_SRC)
		return 0;
	for (;;) {
		f = &fr[nfr - 1];
		if (f->type != F_LOOP && f->type != F_FOR) {
			pop();
			continue;
		}
		for (i = nfr - 2; i >= 0 && fr[i].type != F_LOOP && fr[i].type != F_FOR; i--)
			if (fr[i].type == F_SRC) {
				i = -1;
				break;
			}
		if (--n <= 0 || i < 0)
			break;
		pop();
	}
	f->st = 0;
	pc = again ? f->pc : f->end;
	return 1;
}

/* A command stopped in a loop or another block.  A second shell gets the rest of the
 * line and waits for the command's status on a pipe (note() in job.c writes it); this
 * one is done with the line.  So `fg' finishes the loop, as in zsh. */
static void stopblock()
{
	int end, p[2], pid;
	char c;

	if (!mon || pipe(p) < 0)
		return;
	for (end = pc; steps[end].op != S_END; end++)
		;
	flush();
	if ((pid = fork()) < 0) {
		close(p[0]);
		close(p[1]);
		return;
	}
	if (pid == 0) {
		child(curjob, 1);
		subsh = 1;
		interactive = mon = 0;
		close(p[1]);
		c = 1;
		while (read(p[0], &c, 1) < 0 && errno == EINTR)
			;
		close(p[0]);
		status = c & 255;
		stop = end;
		return;
	}
	close(p[0]);
	fcntl(p[1], F_SETFD, FD_CLOEXEC);
	addproc(curjob, pid, 1);
	jobs[curjob].rest = p[1];
	pc = end;
	while (fr[nfr - 1].type != F_SRC)
		pop();
}

static void newcmd()
{
	an = nfr ? fr[nfr - 1].an : 0;
	ac = nas = nrd = 0;
	av[0] = 0;
}

int run()
{
	static struct frame keep;		/* a built-in's own redirections */
	struct step *s;
	struct frame *f;
	int i, i0, n, p[2], which, blk;
	char *t;

	pin = pout = nextpin = curjob = -1;
	for (;;) {
		if (intr || xfail) {
			/* ^C, or an expansion that failed: the line is over. */
			closepipes();
			closepipes();
			n = intr;
			while (nfr > 1)
				pop();
			if (!interactive) {
				if (n) {
					signal(SIGINT, SIG_DFL);
					kill(getpid(), SIGINT);
				}
				finish(status ? status : 1);
			}
			status = n ? 128 + SIGINT : 1;
			intr = xfail = 0;
			stop = curjob = -1;
			pc = fr[0].np;
			steps[pc].op = S_END;
		}
		if (pc == stop)
			finish(status);
		s = &steps[pc++];
		switch (s->op) {
		case S_END:
			f = &fr[nfr - 1];
			nsteps = f->np;
			ntext = f->nt;
			newcmd();
			if (getcmd(f)) {
				pc = f->np;
				break;
			}
			if (intr || xfail)
				break;
			if (nfr == 1)
				return status;
			i = f->pc;
			pop();
			pc = i;
			break;
		case S_LIST:
			bg = 0;
			newcmd();
			if (s->n == 0)
				break;
			/* One pipe of plain commands needs no second shell. */
			if (s[1].a == s->a && !(s[1].n & PI_BLOCK)) {
				bg = 1;
				break;
			}
			if ((i = newjob(s[2].a, s[2].n)) < 0) {
				xfail = 1;
				break;
			}
			n = second(i, 1);
			if (n == 0) {
				stop = s->a;
				bg = 0;
				/* FGX lets the parent go on when its fork's child
				 * sleeps, and a loop of built-ins never does. */
				{
					struct timeval tv;

					tv.tv_sec = 0;
					tv.tv_usec = 20000;
					select(0, (fd_set *)0, (fd_set *)0, (fd_set *)0, &tv);
				}
				break;
			}
			jobs[i].bg = 1;
			pc = s->a;
			status = 0;
			if (n > 0) {
				lastbg = n;
				if (mon) {
					outc('[');
					outn((long)i + 1);
					outs("] ");
					outn((long)n);
					outc('\n');
					errflush();
				}
			}
			break;
		case S_PIPE:
			pin = pout = nextpin = curjob = -1;
			stat0 = 0;
			textat = s[1].a;
			textn = s[1].n;
			if (s->n & PI_MULTI && (curjob = newjob(textat, textn)) < 0)
				xfail = 1;
			break;
		case S_ELEM:
			newcmd();
			el = s->n;
			if (curjob < 0)
				break;
			if (!(el & EL_LAST)) {
				if (pipe(p) < 0) {
					complain("pipe failed", errname(errno));
					xfail = 1;
					break;
				}
				pout = p[1];
				nextpin = p[0];
			}
			if (el & EL_PLAIN)
				break;
			if (el & EL_LAST) {
				/* The last block is the shell's own work, so `... |
				 * while read x' can set variables, as in zsh. */
				if ((f = push(F_PIN)) == 0)
					break;
				f->a = curjob;
				f->end = s->a;	/* this pipe's S_PEND, not one in it */
				curjob = -1;
				save(f, 0);
				dup2(pin, 0);
				close(pin);
				pin = -1;
				break;
			}
			n = second(curjob, 0);
			if (n == 0) {
				close(nextpin);
				if (pin >= 0) {
					dup2(pin, 0);
					close(pin);
				}
				dup2(pout, 1);
				close(pout);
				pin = pout = nextpin = -1;
				stop = s->a;
				break;
			}
			closepipes();
			pc = s->a;
			break;
		case S_WORD:
			if (!xfail)
				expand(text + s->a, X_WORDS);
			break;
		case S_ASG:
			if (nas == NASG) {
				complain("too many assignments", (char *)0);
				xfail = 1;
				break;
			}
			t = text + s->a;
			n = namelen(t) + 1;
			i = an;
			while (n-- > 0)
				put(*t++);
			asg[nas++] = arena + i;
			n = ac;
			i = status;
			status = 0;
			expand(t, X_ONE);
			stat0 = status;
			status = i;
			ac = n;
			av[n] = 0;
			break;
		case S_REDIR:
			addredir(s);
			break;
		case S_CMD:
			if (xfail)
				break;
			keep.nsave = 0;
			which = ac ? isbuiltin(av[0]) : -1;
			if (ac == 0 || which >= 0 && pout < 0 && !bg) {
				if (pin >= 0) {
					save(&keep, 0);
					dup2(pin, 0);
					close(pin);
					pin = -1;
				}
				if (ac && strcmp(av[0], "exec") == 0) {
					if (doredir((struct frame *)0) < 0) {
						status = 1;
						break;
					}
					nrd = 0;
					if (ac > 1) {
						av++;
						mon = 0;
						child(0, 1);
						launch(1);
					}
					status = 0;
					break;
				}
				if (doredir(&keep) < 0)
					status = 1;
				else if (ac == 0) {
					for (i = 0; i < nas; i++) {
						n = namelen(asg[i]);
						setvar(asg[i], n, asg[i] + n + 1, 0);
					}
					status = stat0;
				} else
					status = builtin(which, av, ac);
				flush();
				putback(&keep);
				if (pout >= 0)
					closepipes();
				stat0 = 1;		/* PEND leaves the status be */
				break;
			}
			if (curjob < 0 && !tail(pc) && (curjob = newjob(textat, textn)) < 0) {
				xfail = 1;
				break;
			}
			stat0 = 0;
			if (which >= 0) {
				n = second(curjob, bg);
				if (n == 0) {
					if (nextpin >= 0)
						close(nextpin);
					if (pin >= 0)
						dup2(pin, 0);
					if (pout >= 0)
						dup2(pout, 1);
					if (doredir((struct frame *)0) < 0)
						finish(1);
					finish(builtin(which, av, ac));
				}
			} else
				launch(curjob < 0);
			closepipes();
			break;
		case S_PEND:
			if (fr[nfr - 1].type == F_PIN && fr[nfr - 1].end == pc - 1) {
				curjob = fr[nfr - 1].a;
				fr[nfr - 1].a = -1;
				pop();
				stat0 = 1;
			}
			if (curjob >= 0 && bg) {
				jobs[curjob].bg = 1;
				for (i = 0; i < NPROCS; i++)
					if (proct[i].job == curjob && proct[i].state)
						lastbg = proct[i].pid;
				if (mon) {
					outc('[');
					outn((long)curjob + 1);
					outc(']');
					for (i = 0; i < NPROCS; i++)
						if (proct[i].job == curjob && proct[i].state) {
							outc(' ');
							outn((long)proct[i].pid);
						}
					outc('\n');
					errflush();
				}
				status = 0;
			} else if (curjob >= 0) {
				/* This pipe's S_PIPE: is it in a block? */
				for (i = pc - 2; steps[i].op != S_PIPE || steps[i].a != pc; i--)
					;
				blk = steps[i].n & PI_IN;
				i = waitfor(curjob);
				if (!stat0)
					status = i;
				if (jobs[curjob].state == J_STOP && blk) {
					stopblock();
					if (pc != s - steps + 1)
						break;
				}
			}
			for (i = pc - 1; steps[i].op != S_PIPE || steps[i].a != pc; i--)
				if (i == 0)
					break;
			if (steps[i].op == S_PIPE && steps[i].a == pc && steps[i].n & PI_NOT)
				status = !status;
			curjob = -1;
			bg = 0;
			break;
		case S_IFOK:
			if (status == 0)
				pc = s->a;
			break;
		case S_IFBAD:
			if (status != 0)
				pc = s->a;
			break;
		case S_JMP:
			pc = s->a;
			break;
		case S_LOOP:
			if ((f = push(F_LOOP)) == 0)
				break;
			f->pc = pc + s->n;
			f->end = s->a;
			break;
		case S_FOR:
			newcmd();
			break;
		case S_FORGO:
			if (xfail || (f = push(F_FOR)) == 0)
				break;
			f->pc = pc;
			f->end = s->a;
			f->a = an;
			f->b = 0;
			f->c = ac;
			for (i = 0; i < ac; i++) {
				n = (int)(av[i] - arena);
				put(n & 255);
				put(n >> 8);
			}
			f->an = an;
			break;
		case S_NEXT:
			f = &fr[nfr - 1];
			if (f->b == f->c) {
				pc = s->a;
				break;
			}
			t = arena + f->a + 2 * f->b++;
			n = (t[0] & 255) | (t[1] & 255) << 8;
			/* The variable is the S_FOR's, before the words. */
			for (i = pc - 2; steps[i].op != S_FOR; i--)
				;
			t = text + steps[i].a;
			setvar(t, strlen(t), arena + n, 0);
			break;
		case S_DONE:
			fr[nfr - 1].st = status;
			pc = s->a;
			break;
		case S_LPOP:
			status = fr[nfr - 1].st;
			pop();
			break;
		case S_SUB:
			for (i0 = pc - 1; steps[i0].op != S_PIPE; i0--)
				;
			if (tail(s->a))
				break;		/* this one is a second shell already */
			if ((i = newjob(textat, textn)) < 0) {
				xfail = 1;
				break;
			}
			n = second(i, 0);
			if (n == 0) {
				stop = s->a;
				break;
			}
			pc = s->a;
			if (n > 0) {
				status = waitfor(i);
				if (jobs[i].state == J_STOP && steps[i0].n & PI_IN) {
					curjob = i;
					stopblock();
					curjob = -1;
				}
			}
			break;
		case S_RED:
			if (s->n == 0)
				break;
			newcmd();
			for (i = s->a; steps[i].op == S_REDIR; i++)
				addredir(&steps[i]);
			if (xfail || (f = push(F_RED)) == 0)
				break;
			if (doredir(f) < 0) {
				pop();
				status = 1;
				pc = steps[s->a - 1].a + 1;
			}
			break;
		case S_UNRED:
			pop();
			break;
		case S_ARITH:
			newcmd();
			{
				/* "((...))", so that $x in it is expanded first */
				long x;

				t = text + s->a;
				i = an;
				expand(t, X_ONE);
				if (xfail) {
					break;
				}
				x = arith(arena + i);
				status = x == 0;
				if (xfail) {		/* only this command failed */
					xfail = 0;
					status = 2;
				}
			}
			break;
		case S_ZERO:
			status = 0;
			break;
		}
	}
}
