/* radio_io.h -- the BL616's radio, for core/radio.c.  SPDX-License-Identifier: MIT */
#ifndef RADIO_IO_H
#define RADIO_IO_H

#include "radio.h"

extern const struct radio_io radio_io;
/* From the main loop, as often as it comes round: what the radio has for us. */
void radio_work(void);

#endif
