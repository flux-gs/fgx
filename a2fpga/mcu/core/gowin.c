/*
 * gowin.c -- the FPGA and its flash over JTAG.  See gowin.h.
 *
 * From a2fpga_core's fpga_jtag.c and fpgaupdate.c (Ed Anuff and the A2FPGA
 * contributors); the order of everything on the wire is theirs.
 * SPDX-License-Identifier: MIT
 *
 * With instruction $16 each stay in Shift-DR is one transaction with the flash:
 * TCK is its clock, TDI its input and TDO its output.  Three things are peculiar:
 * Shift-DR has to be entered from Exit2-DR; a byte goes high bit first; and what
 * the flash gives comes one clock late.
 */
#include "gowin.h"

#define IR_NOOP         0x02
#define IR_ERASE_SRAM   0x05
#define IR_XFER_DONE    0x09
#define IR_IDCODE       0x11
#define IR_CFG_ENABLE   0x15
#define IR_SPI_FLASH    0x16
#define IR_CFG_DISABLE  0x3a
#define IR_RELOAD       0x3c
#define IR_STATUS       0x41

#define ST_ERASED       (1u << 5)
#define ST_EDIT         (1u << 7)
#define ST_DONE         (1u << 13)

static int
clk(const struct gowin *g, int tms, int tdi)
{
        return g->clock(g->ctx, tms, tdi);
}

/* From wherever it is to Run-Test/Idle, where everything here begins and ends. */
static void
reset(const struct gowin *g)
{
        int i;

        for (i = 0; i < 6; i++)
                clk(g, 1, 0);
        clk(g, 0, 0);
}

/* An instruction, low bit first; the six clocks behind it carry it out. */
static void
ir(const struct gowin *g, int code)
{
        int i;

        clk(g, 1, 0);
        clk(g, 1, 0);
        clk(g, 0, 0);
        clk(g, 0, 0);
        for (i = 0; i < 8; i++)
                clk(g, i == 7, code >> i & 1);
        clk(g, 1, 0);
        for (i = 0; i < 7; i++)
                clk(g, 0, 0);
}

static uint32_t
dr32(const struct gowin *g, int code)
{
        uint32_t v = 0;
        int i;

        ir(g, code);
        clk(g, 1, 0);
        clk(g, 0, 0);
        clk(g, 0, 0);
        for (i = 0; i < 32; i++)
                v |= (uint32_t)clk(g, i == 31, 0) << i;
        clk(g, 1, 0);
        clk(g, 0, 0);
        return v;
}

static int
wait_for(const struct gowin *g, uint32_t bit, uint32_t ms)
{
        uint32_t t = g->ms(g->ctx);

        while (!(dr32(g, IR_STATUS) & bit))
                if (g->ms(g->ctx) - t > ms)
                        return -1;
        return 0;
}

uint32_t
gowin_id(const struct gowin *g)
{
        reset(g);
        return dr32(g, IR_IDCODE);
}

int
gowin_running(const struct gowin *g)
{
        reset(g);
        return (dr32(g, IR_STATUS) & ST_DONE) != 0;
}

int
gowin_enter(const struct gowin *g)
{
        int i;

        reset(g);
        ir(g, IR_CFG_ENABLE);
        if (wait_for(g, ST_EDIT, 100) != 0)
                return -1;
        ir(g, IR_ERASE_SRAM);
        ir(g, IR_NOOP);
        for (i = 0; i < 4000; i++)
                clk(g, 0, 0);
        g->sleep(g->ctx, 20);
        wait_for(g, ST_ERASED, 100);
        ir(g, IR_XFER_DONE);
        ir(g, IR_NOOP);
        ir(g, IR_CFG_DISABLE);
        ir(g, IR_NOOP);
        return dr32(g, IR_STATUS) & ST_DONE ? -1 : 0;
}

/*
 * 907,418 bytes at the 2.5 MHz that Gowin's tools set are 2.9 seconds; the FPGA is
 * let alone for most of them.
 */
int
gowin_wait(const struct gowin *g)
{
        int i;

        for (i = 0; i < 10; i++) {
                g->sleep(g->ctx, i == 0 ? 3500 : 500);
                if (gowin_running(g))
                        return 0;
        }
        return -1;
}

int
gowin_load(const struct gowin *g)
{
        reset(g);
        ir(g, IR_RELOAD);
        ir(g, IR_NOOP);
        reset(g);
        return gowin_wait(g);
}

/*
 * One transaction: the head's bytes, then n more, from out or into in.  TMS goes
 * up with the last bit, for a clock too many would spoil a write; a read has a
 * byte more behind it, for its last bit comes late.
 */
static void
spi(const struct gowin *g, const uint8_t *head, size_t nhead,
    const uint8_t *out, uint8_t *in, size_t n)
{
        size_t total = nhead + n + (in != NULL), at;
        uint32_t seen = 0;
        int bit, byte;

        ir(g, IR_SPI_FLASH);
        clk(g, 1, 0);
        clk(g, 0, 0);
        clk(g, 1, 0);
        clk(g, 0, 0);
        clk(g, 1, 0);
        clk(g, 0, 0);
        for (at = 0; at < total; at++) {
                byte = at < nhead ? head[at] :
                    out != NULL && at < nhead + n ? out[at - nhead] : 0;
                for (bit = 7; bit >= 0; bit--) {
                        seen = seen << 1 |
                            (uint32_t)clk(g, at == total - 1 && bit == 0,
                            byte >> bit & 1);
                        /* a byte is all in with the next one's first clock */
                        if (bit == 7 && in != NULL && at > nhead)
                                in[at - nhead - 1] = (uint8_t)seen;
                }
        }
        clk(g, 1, 0);
        clk(g, 0, 0);
}

static int
ready(const struct gowin *g, uint32_t ms)
{
        static const uint8_t status = 0x05;
        uint32_t t = g->ms(g->ctx);
        uint8_t s;

        for (;;) {
                spi(g, &status, 1, NULL, &s, 1);
                if (!(s & 1))
                        return 0;
                if (g->ms(g->ctx) - t > ms)
                        return -1;
        }
}

static void
head4(uint8_t head[4], int cmd, uint32_t addr)
{
        head[0] = (uint8_t)cmd;
        head[1] = (uint8_t)(addr >> 16);
        head[2] = (uint8_t)(addr >> 8);
        head[3] = (uint8_t)addr;
}

static void
write_enable(const struct gowin *g)
{
        static const uint8_t cmd = 0x06;

        spi(g, &cmd, 1, NULL, NULL, 0);
}

int
gowin_read(const struct gowin *g, uint32_t addr, uint8_t *p, size_t n)
{
        uint8_t head[4];

        head4(head, 0x03, addr);
        spi(g, head, 4, NULL, p, n);
        return 0;
}

int
gowin_erase(const struct gowin *g, uint32_t addr)
{
        uint8_t head[4];

        write_enable(g);
        head4(head, 0xd8, addr);
        spi(g, head, 4, NULL, NULL, 0);
        return ready(g, 4000);          /* 2 s at most, says the W25Q64 */
}

int
gowin_write(const struct gowin *g, uint32_t addr, const uint8_t *p, size_t n)
{
        uint8_t head[4];

        write_enable(g);
        head4(head, 0x02, addr);
        spi(g, head, 4, p, NULL, n);
        return ready(g, 20);            /* 3 ms at most */
}
