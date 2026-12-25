/* SPDX-License-Identifier: BSD-2-Clause
 * SPDX-FileCopyrightText: Copyright (c) 2026 flux and the FGX contributors
 *
 * job.c -- jobs and their processes: each job its
 * own process group, the terminal given to the one in front.
 */
#include "fsh.h"

struct job jobs[NJOB];
struct proc proct[NPROCS];
static int seq;

int newjob(at, n)
int at, n;
{
	struct job *j;

	for (j = jobs; j < jobs + NJOB; j++)
		if (j->state == J_FREE)
			break;
	if (j == jobs + NJOB) {
		complain("too many jobs", (char *)0);
		return -1;
	}
	j->state = J_RUN;
	j->said = J_RUN;
	j->bg = 0;
	j->modes = 0;
	j->pgrp = 0;
	j->rest = -1;
	j->seq = ++seq;
	if (n >= NJTEXT)
		n = NJTEXT - 1;
	bcopy(src + at, j->text, n);
	j->text[n] = 0;
	for (; n >= 0; n--)
		if (j->text[n] == '\n')
			j->text[n] = ' ';
	return (int)(j - jobs);
}

void addproc(job, pid, rest)
int job, pid, rest;
{
	struct proc *p;

	if (mon) {
		if (jobs[job].pgrp == 0)
			jobs[job].pgrp = pid;
		setpgrp(pid, jobs[job].pgrp);	/* the child does it too: who is first */
	}
	for (p = proct; p < proct + NPROCS - 1 && p->state != J_FREE; p++)
		;
	p->pid = pid;
	p->job = job;
	p->state = J_RUN;
	p->rest = rest;
	p->status = 0;
}

static void freejob(job)
int job;
{
	struct proc *p;

	for (p = proct; p < proct + NPROCS; p++)
		if (p->state != J_FREE && p->job == job)
			p->state = J_FREE;
	if (jobs[job].rest >= 0)
		close(jobs[job].rest);
	jobs[job].state = J_FREE;
}

static int decode(st)
int st;
{
	if (WIFSTOPPED(st))
		return 128 + WSTOPSIG(st);
	if (WIFSIGNALED(st))
		return 128 + WTERMSIG(st);
	return WEXITSTATUS(st);
}

/* The job's status: its last process's. */
static int jobstatus(job)
int job;
{
	struct proc *p, *last;

	last = 0;
	for (p = proct; p < proct + NPROCS; p++)
		if (p->state != J_FREE && p->job == job && (!last || !last->rest))
			last = p;
	return last ? last->status : 0;
}

/* What wait said about pid. */
void note(pid, st)
int pid, st;
{
	struct proc *p;
	struct job *j;
	int run, stop, n, rest;
	char c;

	for (p = proct; p < proct + NPROCS; p++)
		if (p->state != J_FREE && p->state != J_DONE && p->pid == pid)
			break;
	if (p == proct + NPROCS)
		return;
	p->state = WIFSTOPPED(st) ? J_STOP : J_DONE;
	p->status = st;
	n = p->job;
	j = &jobs[n];
	run = stop = rest = 0;
	for (p = proct; p < proct + NPROCS; p++) {
		if (p->job != n)
			continue;
		if (p->rest && j->rest >= 0)
			rest = 1;
		else if (p->state == J_RUN)
			run++;
		else if (p->state == J_STOP)
			stop++;
	}
	if (!run && !stop && rest) {
		/* The command that ^Z stopped has ended: the loop goes on. */
		c = decode(st);
		write(j->rest, &c, 1);
		close(j->rest);
		j->rest = -1;
		run = 1;
	}
	n = run ? J_RUN : stop ? J_STOP : J_DONE;
	if (n == J_STOP && j->state != J_STOP)
		j->seq = ++seq;
	j->state = n;
}

/* Wait for one that is in no job, $( )'s. */
int waitpid1(pid)
int pid;
{
	int st, n;

	for (;;) {
		n = waitpid(-1, &st, mon ? WUNTRACED : 0);
		if (n == pid && !WIFSTOPPED(st))
			return decode(st);
		if (n > 0)
			note(n, st);
		else if (errno != EINTR)
			return 1;
	}
}

static char *signame(n)
int n;
{
	switch (n) {
	case SIGHUP: return "hangup";
	case SIGQUIT: return "quit";
	case SIGILL: return "illegal hardware instruction";
	case SIGBUS: return "bus error";
	case SIGSEGV: return "segmentation fault";
	case SIGKILL: return "killed";
	case SIGTERM: return "terminated";
	case SIGALRM: return "alarm";
	case SIGTSTP: return "suspended";
	case SIGSTOP: return "suspended (signal)";
	case SIGTTIN: return "suspended (tty input)";
	case SIGTTOU: return "suspended (tty output)";
	}
	return "signal";
}

/* The jobs + and - are: the last that stopped or was made, and the one before. */
static void current(p, q)
int *p, *q;
{
	int i, pass;

	*p = *q = -1;
	for (pass = 0; pass < 2; pass++)	/* those that stopped come first */
		for (i = 0; i < NJOB; i++) {
			if (jobs[i].state == J_FREE || (jobs[i].state == J_STOP) == pass)
				continue;
			if (!jobs[i].bg && jobs[i].state != J_STOP)
				continue;
			if (*p < 0)
				*p = i;
			else if (jobs[i].state == jobs[*p].state && jobs[i].seq > jobs[*p].seq) {
				*q = *p;
				*p = i;
			} else if (*q < 0 || jobs[i].state == jobs[*q].state &&
			    jobs[i].seq > jobs[*q].seq)
				*q = i;
		}
}

/* s and a job's text, as zsh sets them. */
static void says(s, job)
char *s;
int job;
{
	int k;

	outs(s);
	for (k = strlen(s); k < 9; k++)
		outc(' ');
	outs("  ");
	outs(jobs[job].text);
	outc('\n');
}

static void show(n, what)
int n;
char *what;
{
	static char ex[10];
	int p, q, st, k;
	char *t;

	current(&p, &q);
	st = jobstatus(n);
	outc('[');
	outn((long)n + 1);
	outs("]  ");
	outc(n == p ? '+' : n == q ? '-' : ' ');
	outc(' ');
	t = what ? what : jobs[n].state == J_RUN ? "running" : "done";
	if (!what && jobs[n].state != J_RUN) {
		if (WIFSTOPPED(st))
			t = signame(WSTOPSIG(st));
		else if (WIFSIGNALED(st))
			t = signame(WTERMSIG(st));
		else if (WEXITSTATUS(st)) {
			k = WEXITSTATUS(st);
			strcpy(ex, "exit ");
			t = ex + 5;
			if (k >= 100)
				*t++ = '0' + k / 100;
			if (k >= 10)
				*t++ = '0' + k / 10 % 10;
			*t++ = '0' + k % 10;
			*t = 0;
			t = ex;
		}
	}
	says(t, n);
	jobs[n].said = jobs[n].state;
}

/* The job in front, to its end or until it stops.  Its status. */
int waitfor(job)
int job;
{
	struct job *j;
	int st, n;

	j = &jobs[job];
	while (j->state == J_RUN) {
		n = waitpid(-1, &st, mon ? WUNTRACED : 0);
		if (n > 0)
			note(n, st);
		else if (errno != EINTR) {
			j->state = J_DONE;
			break;
		}
	}
	st = jobstatus(job);
	if (mon)
		ttyjob(job, j->state == J_STOP || WIFSIGNALED(st));
	if (j->state == J_STOP) {
		n = 0;
		if (j->bg == 0)
			j->bg = 1;
		outc('\n');
		outs("fsh: ");
		says(WIFSTOPPED(st) ? signame(WSTOPSIG(st)) : "suspended", job);
		errflush();
		j->said = J_STOP;
		return 128 + SIGTSTP;
	}
	if (WIFSIGNALED(st) && (interactive || !subsh)) {
		n = WTERMSIG(st);
		if (n == SIGINT) {
			if (interactive) {
				outc('\n');
				errflush();
			}
			intr = 1;
		} else if (n != SIGPIPE) {
			outs("fsh: ");
			says(signame(n), job);
			errflush();
		}
	}
	n = decode(st);
	freejob(job);
	return n;
}

volatile int chld;

void onchld(n)
int n;
{
	chld = 1;
}

/* What the children have done since; is there something to say? */
int news()
{
	int n, st;

	chld = 0;
	while ((n = waitpid(-1, &st, WNOHANG | WUNTRACED)) > 0)
		note(n, st);
	for (n = 0; n < NJOB; n++)
		if (jobs[n].state != J_FREE && jobs[n].said != jobs[n].state &&
		    jobs[n].said != J_QUIET)
			return 1;
	return 0;
}

/* Which jobs have ended or stopped.  J_QUIET: a pipe that ^C or break left; nobody
 * asks. */
void announce()
{
	int n;

	news();
	for (n = 0; n < NJOB; n++) {
		if (jobs[n].state == J_FREE || jobs[n].said == jobs[n].state)
			continue;
		if (mon && jobs[n].said != J_QUIET) {
			show(n, (char *)0);
			errflush();
		}
		if (jobs[n].state == J_DONE)
			freejob(n);
	}
}

int stopped()
{
	int n;

	for (n = 0; n < NJOB; n++)
		if (jobs[n].state == J_STOP)
			return 1;
	return 0;
}

/* The shell goes: its jobs are told, as zsh does. */
void hangup()
{
	int n;

	if (!mon)
		return;
	for (n = 0; n < NJOB; n++)
		if ((jobs[n].state == J_RUN || jobs[n].state == J_STOP) && jobs[n].pgrp) {
			killpg(jobs[n].pgrp, SIGHUP);
			if (jobs[n].state == J_STOP)
				killpg(jobs[n].pgrp, SIGCONT);
		}
}

/* The job s says: %1, 1, %+, %-, %name; -1 and a message if there is none. */
static int which(s, cmd)
char *s, *cmd;
{
	int p, q, n;

	current(&p, &q);
	if (s && *s == '%')
		s++;
	if (s == 0 || *s == 0 || *s == '+' || *s == '%')
		n = p;
	else if (*s == '-')
		n = q;
	else if (*s >= '0' && *s <= '9')
		n = atoi(s) - 1;
	else {
		for (n = NJOB - 1; n >= 0; n--)
			if (jobs[n].state != J_FREE && strncmp(jobs[n].text, s, strlen(s)) == 0)
				break;
	}
	if (n < 0 || n >= NJOB || jobs[n].state == J_FREE) {
		flush();
		outs(cmd);
		if (s == 0)
			outs(": no current job\n");
		else {
			outs(": %");
			outs(s);
			outs(": no such job\n");
		}
		errflush();
		return -1;
	}
	return n;
}

int b_jobs(a)
char **a;
{
	int n;

	news();
	for (n = 0; n < NJOB; n++)
		if (jobs[n].state != J_FREE && (jobs[n].bg || jobs[n].state == J_STOP)) {
			show(n, (char *)0);
			if (jobs[n].state == J_DONE)
				freejob(n);
		}
	return 0;
}

/* fg and bg. */
int b_fg(a)
char **a;
{
	struct proc *p;
	int n, fg;

	fg = a[0][0] == 'f';
	if (!mon) {
		complain("no job control in this shell.", (char *)0);
		return 1;
	}
	if ((n = which(a[1], a[0])) < 0)
		return 1;
	show(n, jobs[n].state == J_STOP ? "continued" : "running");
	errflush();
	for (p = proct; p < proct + NPROCS; p++)
		if (p->state == J_STOP && p->job == n)
			p->state = J_RUN;
	jobs[n].state = jobs[n].said = J_RUN;
	jobs[n].seq = ++seq;
	if (fg)
		ttyjob(n, -1);
	killpg(jobs[n].pgrp, SIGCONT);
	if (!fg) {
		jobs[n].bg = 1;
		return 0;
	}
	return waitfor(n);
}

int b_kill(a)
char **a;
{
	static char *names[] = { "HUP", "INT", "QUIT", "KILL", "TERM", "STOP", "TSTP",
		"CONT", "USR1", "USR2", "ALRM", "PIPE", 0 };
	static char nums[] = { SIGHUP, SIGINT, SIGQUIT, SIGKILL, SIGTERM, SIGSTOP, SIGTSTP,
		SIGCONT, SIGUSR1, SIGUSR2, SIGALRM, SIGPIPE };
	int sig, n, bad;
	char *s;

	sig = SIGTERM;
	if (*++a && **a == '-' && (*a)[1]) {
		s = *a++ + 1;
		if (*s == 'l') {
			for (n = 0; names[n]; n++) {
				outs(names[n]);
				outc(names[n + 1] ? ' ' : '\n');
			}
			return 0;
		}
		if (strncmp(s, "SIG", 3) == 0)
			s += 3;
		if (*s >= '0' && *s <= '9')
			sig = atoi(s);
		else {
			for (n = 0; names[n] && strcmp(names[n], s) != 0; n++)
				;
			if (names[n] == 0) {
				complain("kill: unknown signal", s);
				return 1;
			}
			sig = nums[n];
		}
	}
	if (*a == 0) {
		complain("kill: not enough arguments", (char *)0);
		return 1;
	}
	for (bad = 0; *a; a++) {
		if (**a == '%') {
			if ((n = which(*a, "kill")) < 0) {
				bad = 1;
				continue;
			}
			if (killpg(jobs[n].pgrp, sig) < 0)
				bad = 1;
			else if (jobs[n].state == J_STOP && sig != SIGKILL && sig != SIGSTOP &&
			    sig != SIGCONT && sig != SIGTSTP)
				killpg(jobs[n].pgrp, SIGCONT);
			continue;
		}
		if (kill(atoi(*a), sig) < 0) {
			flush();
			outs("kill: kill ");
			outs(*a);
			outs(" failed: ");
			outs(errname(errno));
			outc('\n');
			errflush();
			bad = 1;
		}
	}
	return bad;
}

int b_wait(a)
char **a;
{
	struct proc *p;
	int n, st, pid;

	if (a[1] == 0) {
		for (;;) {
			for (n = 0; n < NJOB && !(jobs[n].state == J_RUN && jobs[n].bg); n++)
				;
			if (n == NJOB || intr)
				break;
			if ((pid = waitpid(-1, &st, mon ? WUNTRACED : 0)) > 0)
				note(pid, st);
			else if (errno != EINTR)
				break;
		}
		if (!mon)
			for (n = 0; n < NJOB; n++)
				if (jobs[n].state == J_DONE)
					freejob(n);
		return 0;
	}
	if (a[1][0] == '%') {
		if ((n = which(a[1], "wait")) < 0)
			return 127;
	} else {
		pid = atoi(a[1]);
		for (p = proct; p < proct + NPROCS; p++)
			if (p->state != J_FREE && p->pid == pid)
				break;
		if (p == proct + NPROCS) {
			complain("wait: no such process", a[1]);
			return 127;
		}
		n = p->job;
	}
	while (jobs[n].state == J_RUN && !intr) {
		if ((pid = waitpid(-1, &st, mon ? WUNTRACED : 0)) > 0)
			note(pid, st);
		else if (errno != EINTR)
			break;
	}
	st = decode(jobstatus(n));
	if (jobs[n].state == J_DONE && !mon)
		freejob(n);
	return st;
}
