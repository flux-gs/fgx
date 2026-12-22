/* update_io.h -- what core/update.c does on this chip.  SPDX-License-Identifier: MIT */
#ifndef UPDATE_IO_H
#define UPDATE_IO_H

#include "update.h"

extern const struct update_io update_io;
/* Once, before update_init(). */
void update_io_start(void);

#endif
