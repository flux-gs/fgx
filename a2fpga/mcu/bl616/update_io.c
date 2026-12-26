/*
 * update_io.c -- the BL616's flash, the FPGA's JTAG pins, and how this program
 * puts another in its own place.
 *
 * Written for FGX's A2FPGA card, against bouffalo_sdk v2.3.27's LHAL.
 * SPDX-License-Identifier: MIT
 *
 * The pins and their clock are a2fpga_core's fpga_jtag.c, the copy from RAM and the
 * jump its fwupdate.c (Ed Anuff and the A2FPGA contributors): both are known to work
 * on boards like this one, whose chip is fused and cannot be reset by software.
 *
 * IN A LOCKED CHIP THE FLASH ALSO HOLDS THE BOARD'S ONLY USB PROGRAMMER, at 0.
 * flash_erase() and flash_write() ask update_may() first, and replace() writes
 * where this program has been started from and nowhere else: at 0 only if it was
 * started from there, and then there is no programmer.  Nothing else in this
 * program calls the SDK's erase and write: check_calls.py looks.
 */
#include "bflb_flash.h"
#include "bflb_gpio.h"
#include "bflb_l1c.h"
#include "bflb_mtimer.h"

#include "gowin.h"
#include "update_io.h"
#include "usb_io.h"

/* ---- the flash ---- */

void
update_io_start(void)
{
        bflb_flash_init();
}

static int
flash_read(void *ctx, uint32_t at, uint8_t *p, size_t n)
{
        (void)ctx;
        return bflb_flash_read(at, p, n) == 0 ? 0 : -1;
}

static int
flash_erase(void *ctx, uint32_t at, size_t n)
{
        (void)ctx;
        if (!update_may(at, n) || at % UPDATE_SECTOR != 0 || n % UPDATE_SECTOR != 0)
                return -1;
        return bflb_flash_erase(at, n) == 0 ? 0 : -1;
}

static int
flash_write(void *ctx, uint32_t at, const uint8_t *p, size_t n)
{
        (void)ctx;
        if (!update_may(at, n))
                return -1;
        return bflb_flash_write(at, (uint8_t *)p, n) == 0 ? 0 : -1;
}

/* ---- our own place ---- */

#define HEADER  0x1000u                 /* the boot header, before the program */
#define ENTRY   0xa0000000u             /* where the flash from there on is seen */

static uint32_t new_[UPDATE_SECTOR / 4], old_[UPDATE_SECTOR / 4];

/* The chip maps the flash from after the header on, so it knows. */
static uint32_t
own(void *ctx)
{
        (void)ctx;
        return bflb_flash_get_image_offset() - HEADER;
}

/* There is nothing to go back to, and nobody to tell. */
static void ATTR_TCM_SECTION __attribute__((noinline, noreturn, aligned(64)))
lost(void)
{
        for (;;)
                ;
}

/*
 * STAGE over where we are, sector by sector, until one whole pass finds nothing to do; and
 * then start it, as Sipeed's program at 0, or the ROM, starts us: with the caches
 * empty, at its first instruction.  It sets up everything itself.
 *
 * The first sector, with the header by which those two know ours, goes first
 * and comes last: while the rest is half one and half the other there is none.
 *
 * FROM HERE ON NOTHING MAY COME OUT OF THE FLASH but data that is asked for: no
 * code, no constant, no interrupt.  So it is all in RAM, calls only what is there
 * or in ROM (check_calls.py follows every call), and compares by hand, for
 * memcmp() is in the flash.
 */
static void ATTR_TCM_SECTION __attribute__((noinline, noreturn))
replace(uint32_t where, uint32_t size)
{
        volatile uint32_t *a = new_, *b = old_;
        uint32_t at, i, sectors = (size + UPDATE_SECTOR - 1) / UPDATE_SECTOR, k;
        int done, headless = 0;

        __asm volatile("csrci mstatus, 8");
        __asm volatile("csrw mtvec, %0" : : "r"((uintptr_t)&lost));
        do {
                done = 1;
                for (k = sectors; k-- > 0;) {
                        at = k * UPDATE_SECTOR;
                        if (bflb_flash_read(UPDATE_STAGE + at, (uint8_t *)new_,
                            UPDATE_SECTOR) != 0 ||
                            bflb_flash_read(where + at, (uint8_t *)old_,
                            UPDATE_SECTOR) != 0) {
                                done = 0;
                                continue;
                        }
                        for (i = 0; i < UPDATE_SECTOR / 4 && a[i] == b[i]; i++)
                                ;
                        if (i == UPDATE_SECTOR / 4)
                                continue;
                        done = 0;
                        if (!headless)
                                headless = bflb_flash_erase(where,
                                    UPDATE_SECTOR) == 0;
                        if (bflb_flash_erase(where + at, UPDATE_SECTOR) == 0)
                                bflb_flash_write(where + at,
                                    (uint8_t *)new_, UPDATE_SECTOR);
                }
        } while (!done);
        bflb_l1c_dcache_clean_all();
        bflb_l1c_dcache_invalidate_all();
        bflb_l1c_icache_invalid_all();
        ((void (*)(void))ENTRY)();
        for (;;)
                ;
}

static int
become(void *ctx, uint32_t size)
{
        uint32_t where = own(ctx);

        if (size == 0 || size > UPDATE_OWNMAX ||
            (where != UPDATE_OWN && where != 0))
                return -1;
#ifndef CARDMCU_RADIO
        usb_io_stop();                  /* the port writes to memory by itself */
#endif
        replace(where, size);
}

/* ---- the FPGA ---- */

/*
 * Set and clear registers only, as a2fpga_core has it: to change a bit in the
 * output register itself disturbs other things on this chip.
 */
#define PIN_SET (*(volatile uint32_t *)0x20000aec)
#define PIN_CLR (*(volatile uint32_t *)0x20000af4)
#define PIN_IN  (*(volatile uint32_t *)0x20000ac4)
#define TCK     10
#define TDI     12
#define TDO     14
#define TMS     16
#define BIT(n)  (1u << (n))

/* Some 100 ns: TCK's highs and lows have to be as wide as that. */
static inline void
hold(void)
{
        for (volatile int i = 0; i < 16; i++)
                ;
}

static int
jtag_clock(void *ctx, int tms, int tdi)
{
        int tdo;

        (void)ctx;
        if (tms)
                PIN_SET = BIT(TMS);
        else
                PIN_CLR = BIT(TMS);
        if (tdi)
                PIN_SET = BIT(TDI);
        else
                PIN_CLR = BIT(TDI);
        hold();
        tdo = (PIN_IN & BIT(TDO)) != 0;
        PIN_SET = BIT(TCK);
        hold();
        PIN_CLR = BIT(TCK);
        return tdo;
}

static uint32_t
now(void *ctx)
{
        (void)ctx;
        return (uint32_t)bflb_mtimer_get_time_ms();
}

static void
nap(void *ctx, uint32_t ms)
{
        (void)ctx;
        bflb_mtimer_delay_ms(ms);
}

static const struct gowin fpga = { 0, jtag_clock, now, nap };

/*
 * Nobody touches them before they are needed.  After that they stay ours, as
 * a2fpga_core leaves them: in Test-Logic-Reset with TMS up and TCK still.  Let go
 * they would float, beside an FPGA that runs.
 */
static void
pins(void *ctx, int on)
{
        static const uint8_t out[] = { TCK, TDI, TMS };
        static bool taken;
        struct bflb_device_s *gpio = bflb_device_get_by_name("gpio");
        unsigned i;

        (void)ctx;
        if (!on) {
                for (i = 0; i < 6; i++)
                        jtag_clock(0, 1, 0);
                return;
        }
        if (taken)
                return;
        taken = true;
        PIN_CLR = BIT(TCK) | BIT(TDI) | BIT(TMS);
        for (i = 0; i < sizeof out; i++)
                bflb_gpio_init(gpio, out[i],
                    GPIO_OUTPUT | GPIO_PULLUP | GPIO_SMT_EN | GPIO_DRV_0);
        bflb_gpio_init(gpio, TDO, GPIO_INPUT | GPIO_PULLUP | GPIO_SMT_EN);
}

static uint32_t
fpga_id(void *ctx)
{
        (void)ctx;
        return gowin_id(&fpga);
}

static int
fpga_running(void *ctx)
{
        (void)ctx;
        return gowin_running(&fpga);
}

static int
fpga_enter(void *ctx)
{
        (void)ctx;
        return gowin_enter(&fpga);
}

static int
fpga_load(void *ctx)
{
        (void)ctx;
        return gowin_load(&fpga);
}

static int
fpga_wait(void *ctx)
{
        (void)ctx;
        return gowin_wait(&fpga);
}

static int
fpga_read(void *ctx, uint32_t at, uint8_t *p, size_t n)
{
        (void)ctx;
        return gowin_read(&fpga, at, p, n);
}

static int
fpga_erase(void *ctx, uint32_t at)
{
        (void)ctx;
        return gowin_erase(&fpga, at);
}

static int
fpga_write(void *ctx, uint32_t at, const uint8_t *p, size_t n)
{
        (void)ctx;
        return gowin_write(&fpga, at, p, n);
}

const struct update_io update_io = {
        .ms = now,
        .sleep = nap,
        .read = flash_read,
        .erase = flash_erase,
        .write = flash_write,
        .own = own,
        .become = become,
        .pins = pins,
        .fpga_id = fpga_id,
        .fpga_running = fpga_running,
        .fpga_enter = fpga_enter,
        .fpga_load = fpga_load,
        .fpga_wait = fpga_wait,
        .fpga_read = fpga_read,
        .fpga_erase = fpga_erase,
        .fpga_write = fpga_write,
};
