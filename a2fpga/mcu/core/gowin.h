/*
 * gowin.h -- the GW2AR-18 FPGA and the flash chip it loads its program from, over
 * the FPGA's JTAG pins.
 *
 * From a2fpga_core's fpga_jtag.c (Ed Anuff and the A2FPGA contributors), which
 * follows openFPGALoader's gowin.cpp and Gowin's UG290E.
 * SPDX-License-Identifier: MIT
 *
 * The flash chip, a W25Q64, hangs on the FPGA and on nothing else.  It can be
 * reached only while the FPGA has no program running: gowin_enter() takes the
 * program away and gowin_load() has the FPGA load what is in the flash.
 */
#ifndef GOWIN_H
#define GOWIN_H

#include <stddef.h>
#include <stdint.h>

#ifdef __cplusplus
extern "C" {
#endif

#define GOWIN_ID        0x0000081bu     /* GW2A-18 and GW2AR-18 */
#define GOWIN_PAGE      256
#define GOWIN_BLOCK     65536u

struct gowin {
        void *ctx;
        /* One clock: put out TMS and TDI, take TDO, TCK up and down. */
        int (*clock)(void *ctx, int tms, int tdi);
        uint32_t (*ms)(void *ctx);      /* a clock of milliseconds */
        void (*sleep)(void *ctx, uint32_t ms);
};

/* These two disturb nothing, whatever the FPGA is doing. */
uint32_t gowin_id(const struct gowin *g);
int gowin_running(const struct gowin *g);       /* it has a program */

/* 0, or -1 if the FPGA would not let go of its program. */
int gowin_enter(const struct gowin *g);
/* Load, and wait for it; or only wait, after the power has come on.  0 when it
 * runs, -1 if it does not within 8 seconds. */
int gowin_load(const struct gowin *g);
int gowin_wait(const struct gowin *g);

/* After gowin_enter().  0 or -1; an erase takes the block that addr is in, and
 * a write stays inside a page. */
int gowin_read(const struct gowin *g, uint32_t addr, uint8_t *p, size_t n);
int gowin_erase(const struct gowin *g, uint32_t addr);
int gowin_write(const struct gowin *g, uint32_t addr, const uint8_t *p,
    size_t n);

#ifdef __cplusplus
}
#endif
#endif
