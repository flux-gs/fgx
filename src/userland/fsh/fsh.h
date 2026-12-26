/* SPDX-License-Identifier: BSD-2-Clause
 * SPDX-FileCopyrightText: Copyright (c) 2026 flux and the FGX contributors
 *
 * fsh -- a small interactive shell, patterned after zsh.
 *
 * A line is parsed once into STEPS (parse.c).  run() (exec.c) walks them in one
 * loop with one stack of FRAMES: a loop, a block with redirections, the last part
 * of a pipe, a sourced file and the input itself are each a frame.  Nothing here
 * calls itself, directly or not, so the stack stays small: on FGX it is in bank 0,
 * which all processes share.  Everything is in fixed tables, and a full one is an
 * error message.
 */
#include <sys/param.h>
#include <sys/types.h>
#include <sys/stat.h>
#include <sys/wait.h>
#include <sys/ioctl.h>
#include <sys/time.h>
#include <time.h>
#include <errno.h>
#include <fcntl.h>
#include <pwd.h>
#include <setjmp.h>
#include <signal.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>
#ifdef HOST
#include <dirent.h>
#define direct dirent
#define setpgrp(p, g) setpgid(p, g)
#define getpgrp(p) getpgid(p)
#define vfork() fork()			/* a debugger's compiler is not vfork's friend */
#else
#include <sys/dir.h>
#include <sgtty.h>
int getpgrp(int pid);
int setpgrp(int pid, int pgrp);
int killpg(int pgrp, int sig);
int umask(int mask);
#endif

#define NSRC	2048			/* lines being parsed */
#define NTEXT	2048			/* the words of steps */
#define NSTEP	512
#define NARENA	6144			/* expanded words */
#define NAV	400			/* words of a command */
#define NVAR	3072
#define NALIAS	1024
#define NFRAME	16
#define NPROCS	24
#define NJOB	16
#define NREDIR	10
#define NJTEXT	54			/* a job's text: struct job is 64 bytes */
#define NSAVE	4

/* Steps.  a is a place in text[] or a step's number; n as said. */
#define S_NOP	0
#define S_END	1			/* the program's end */
#define S_LIST	2			/* a && b || c; a = its end, n = 1 for & */
#define S_PIPE	3			/* a = its end, n = PI_ */
#define S_TEXT	4			/* a pipe's text: a = place in src[], n = length */
#define S_ELEM	5			/* part of a pipe; a = the next, n = EL_ */
#define S_PEND	6			/* the pipe's end */
#define S_WORD	7
#define S_ASG	8			/* name=word */
#define S_REDIR	9			/* n = descriptor + R_ * 16 */
#define S_CMD	10
#define S_IFOK	11			/* go to a if the status is 0 */
#define S_IFBAD	12			/* go to a if it is not */
#define S_JMP	13
#define S_LOOP	14			/* while, until; a = the loop's S_LPOP, n = where its
					 * next turn begins: 0 here, 1 a step on */
#define S_FOR	15			/* a = the variable */
#define S_FORGO	16			/* its words are there; a = the loop's S_LPOP */
#define S_NEXT	17			/* the next word, or go to a */
#define S_DONE	18			/* the body's end; a = the loop's top */
#define S_LPOP	19
#define S_SUB	20			/* ( ); a = its end */
#define S_RED	21			/* a = the redirections of a block, if n */
#define S_RDONE	22			/* their end */
#define S_UNRED	23
#define S_ARITH	24			/* (( )) */
#define S_ZERO	25			/* the status is 0 */

#define PI_MULTI 1			/* more than one part */
#define PI_NOT	2			/* ! */
#define PI_BLOCK 4			/* a part is not a plain command */
#define PI_IN	8			/* it is in a block itself */
#define EL_LAST	1
#define EL_PLAIN 2

#define R_IN	0
#define R_OUT	1
#define R_APP	2
#define R_DUP	3
#define R_ALL	4			/* &> */
#define R_ALLAPP 5

struct step {
	char op;
	unsigned char n;
	int a;
};

struct redir {
	char type, fd;
	char *to;
};

/* Frames. */
#define F_SRC	0			/* input: a = descriptor, or -1 for src[] */
#define F_LOOP	1			/* pc = top, end = its S_LPOP */
#define F_FOR	2			/* a = offsets in arena[], b = next, c = how many */
#define F_RED	3			/* descriptors to put back */
#define F_PIN	4			/* a pipe's last part, run by the shell; a = job */

struct frame {
	char type;
	int pc, end;
	int an;				/* arena[] in use below */
	int a, b, c, st;
	int np, nt, ns;			/* F_SRC: where its steps, text and lines begin */
	int nsave;
	signed char was[NSAVE], fd[NSAVE];	/* F_RED, F_PIN: fd was `was', -1 closed */
};

/* A job's processes. */
#define J_FREE	0
#define J_RUN	1
#define J_STOP	2
#define J_DONE	3
#define J_QUIET	4

struct proc {
	int pid;
	char job, state;		/* job's number, -1: nobody's */
	char rest;			/* the rest of a stopped loop */
	int status;
};

struct job {
	char state;
	char said;			/* the user has seen this state */
	char bg;
	char modes;			/* tty holds the job's terminal modes */
	int pgrp, seq;
	int rest;			/* pipe to the rest of a stopped loop, or -1 */
	char text[NJTEXT];
};

/* parse.c */
#define P_OK	0
#define P_MORE	1
#define P_ERR	2
extern char src[], text[];
extern struct step steps[];
extern int nsrc, ntext, nsteps;
extern char *openkind;
int parse(int from);
int isname(int c);
int namelen(char *s);

/* expand.c */
#define X_WORDS	0
#define X_ONE	1
extern char arena[];
extern char **av;
extern int an, ac, xfail;
void expand(char *raw, int mode);
void put(int c);
void toolong(void);
long arith(char *s);

/* glob.c */
int match(char *s, char *p);
void unquote(char *s);
void globword(int from);

/* var.c */
char *getvar(char *s, int n);
void setvar(char *s, int n, char *value, int export);
int unsetvar(char *s);
void exportvar(char *s);
char *getalias(char *s, int n);
int setalias(char *s, int n, char *value);
char **mkenv(char **more, int n);
void envinit(char **e);
extern char vars[], aliases[];
extern int nvars, naliases;

/* exec.c */
extern int status, lastbg, subsh, interactive, mon, shpid, nfr, pc;
extern volatile int intr;
extern struct frame fr[];
extern jmp_buf top;
int run(void);
void finish(int st);
int runsub(char *s, int n, int tick, int *pid);
int doredir(struct frame *save);
void putback(struct frame *f);
struct frame *push(int type);
void pop(void);
char *findcmd(char *name);
int breakloop(int n, int again);
void child(int job, int bg);

/* job.c */
extern struct job jobs[];
extern struct proc proct[];
int newjob(int at, int n);
void addproc(int job, int pid, int rest);
int waitfor(int job);
int waitpid1(int pid);
void note(int pid, int st);
void announce(void);
int news(void);
void onchld(int n);
extern volatile int chld;
int stopped(void);
void hangup(void);
int b_jobs(char **a), b_fg(char **a), b_kill(char **a), b_wait(char **a);

/* builtin.c */
int isbuiltin(char *s);
int builtin(int which, char **a, int n);
extern int leaving;
int b_source(char **a);

/* fsh.c */
int getcmd(struct frame *f);
void catch(int sig, void (*f)());

/* out.c */
extern struct stat sb;			/* one for all: 52 bytes are much for a stack */
void outc(int c);
void outs(char *s);
void outn(long n);
void flush(void);
void errflush(void);
void complain(char *a, char *b);
void say(char *a);
void stop1(char *a);
char *errname(int e);
void bye(int st);

/* tty.c */
extern int ttyfd;
void ttyinit(void);
void ttypgrp(int pgrp);
void ttysave(void);
void ttyback(void);
void ttyjob(int job, int save);

/* edit.c, hist.c, comp.c, prompt.c: a shell that someone types at. */
#define NLINE	1024
#define NHIST	5120
#define NPROMPT	200
extern char line[], hist[], pbuf[];
extern int len, cur, cols, lines, pwide, bracket;
int edline(void);
void list(int n);
void replace(int from, char *s);
void ring(void);
int hlast(void), hprev(int at), hnext(int at);
void hload(void);
void hadd(char *s);
int b_history(char **a);
void complete(int only);
char *biname(int i);
void prompt(char *s);
