/* SPDX-License-Identifier: BSD-2-Clause
 * SPDX-FileCopyrightText: Copyright (c) 2026 flux and the FGX contributors
 * FGX-Provenance: none.  Original FGX code.
 *
 * fgx_tty.h -- terminal modes for ssh, over sgtty: FGX has 2.11BSD's terminal
 * driver and no termios.
 */
#ifndef FGX_TTY_H
#define FGX_TTY_H

#include <sgtty.h>

struct fgx_tty {
	struct sgttyb b;
	struct tchars t;
	struct ltchars l;
};

int fgx_tty_get(int fd, struct fgx_tty *t);
int fgx_tty_set(int fd, const struct fgx_tty *t);
void fgx_tty_raw(struct fgx_tty *t);
/* RFC 4254 section 8's opcodes.  get is 0 for one that means nothing here. */
int fgx_tty_op_get(const struct fgx_tty *t, int op, unsigned int *value);
void fgx_tty_op_set(struct fgx_tty *t, int op, unsigned int value);
#define FGX_TTY_LASTOP	93

void fgx_login(const char *user, const char *host, const char *tty_name);
void fgx_logout(const char *tty_name);

#endif
