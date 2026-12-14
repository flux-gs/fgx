/*
 * fpga_model.h -- a GW2AR-18 and its W25Q64 as they look from the JTAG pins, for
 * the tests.  What the real ones would pass over in silence, or be spoiled by, is
 * counted as an error here: see wrong().
 * SPDX-License-Identifier: MIT
 */
#include <stdio.h>
#include <string.h>

enum tap { TLR, RTI, SELDR, CAPDR, SHDR, EX1DR, PAUDR, EX2DR, UPDR,
    SELIR, CAPIR, SHIR, EX1IR, PAUIR, EX2IR, UPIR };

#define MODEL_FLASH     (2u * 1024 * 1024)      /* as much of 8 MB as is used */

struct fpga_model {
        uint8_t flash[MODEL_FLASH];
        uint8_t image[32];              /* what the running program began with */
        int state;
        unsigned irshift, ir;
        uint32_t dr;
        int running, edit, erasing, erased, loading;
        double us, busy_until, load_at;
        int idle;                       /* clocks in Run-Test/Idle for an erase */
        /* the SPI transaction */
        int capture_seen, spi, wel;
        uint32_t bits;
        uint8_t head[4], in, page[256], out;
        int late;                       /* what comes a clock later */
        uint32_t addr;
        unsigned pagelen;
        int errors, transactions, lost;
        int no_enter, no_load, stuck, dead;     /* faults to have */
        int spoil;                      /* this many programs go wrong */
        int refuse;                     /* does not load one with this at 40 */
        void (*step)(void);             /* after each erase and write */
};

static void
wrong(struct fpga_model *m, const char *what)
{
        if (m->errors++ < 5)
                printf("  FPGA model: %s\n", what);
}

/* How Gowin's tools begin a program for this FPGA. */
#define MODEL_HEAD      "\xa5\xc3\x06\0\0\0\0\0\x08\x1b"

/*
 * The real one has a CRC over everything.  Here the program says at 64 how long it
 * is, and at 68 what its bytes from 72 on add up to.
 */
static uint32_t
model_sum(const uint8_t *p, uint32_t n)
{
        uint32_t s = 0, i;

        for (i = 72; i < n; i++)
                s = s * 31 + p[i];
        return s;
}

static int
model_good(const struct fpga_model *m)
{
        const uint8_t *p = m->flash;
        uint32_t n = p[64] | (uint32_t)p[65] << 8 | (uint32_t)p[66] << 16 |
            (uint32_t)p[67] << 24;
        uint32_t s = p[68] | (uint32_t)p[69] << 8 | (uint32_t)p[70] << 16 |
            (uint32_t)p[71] << 24;

        return memcmp(p + 22, MODEL_HEAD, 10) == 0 && !m->no_load &&
            n > 72 && n <= MODEL_FLASH && s == model_sum(p, n) &&
            !(m->refuse != 0 && p[40] == m->refuse);
}

static void
model_power(struct fpga_model *m)
{
        m->state = TLR;
        m->ir = 0x11;
        m->running = m->edit = m->erasing = m->erased = m->spi = m->wel = 0;
        m->busy_until = 0;
        m->loading = 1;
        m->load_at = m->us + 2900e3;
}

static uint32_t
model_status(struct fpga_model *m)
{
        return (uint32_t)m->erased << 5 | (uint32_t)m->edit << 7 |
            (uint32_t)m->running << 13;
}

static void
model_command(struct fpga_model *m)
{
        switch (m->ir) {
        case 0x15:
                if (!m->no_enter)
                        m->edit = 1;
                break;
        case 0x3a:
                m->edit = 0;
                break;
        case 0x05:
                if (!m->edit)
                        wrong(m, "erase of the SRAM without edit mode");
                m->erasing = 1;
                m->idle = 0;
                break;
        case 0x3c:
                if (m->loading)
                        wrong(m, "load while it loads");
                if (m->us < m->busy_until)
                        wrong(m, "load while the flash is busy");
                m->running = m->erased = 0;
                m->loading = 1;
                m->load_at = m->us + 2900e3;
                break;
        }
}

/* The end of a transaction, where the flash carries out what it was told. */
static void
model_deselect(struct fpga_model *m)
{
        uint32_t i;

        m->transactions++;
        if (m->bits >= 8)
                switch (m->head[0]) {
                case 0x06:
                        if (m->bits != 8)
                                wrong(m, "write enable with bits too many");
                        m->wel = 1;
                        break;
                case 0xd8:
                        if (m->bits != 32 || !m->wel)
                                wrong(m, "an erase the flash would not do");
                        else {
                                memset(m->flash + (m->addr & ~0xffffu), 0xff,
                                    65536);
                                m->busy_until = m->us + 5e3;
                        }
                        m->wel = 0;
                        break;
                case 0x02:
                        if (m->bits % 8 != 0 || m->pagelen == 0 || !m->wel)
                                wrong(m, "a write the flash would not do");
                        else {
                                for (i = 0; i < m->pagelen && i < 256; i++)
                                        m->flash[(m->addr & ~0xffu) |
                                            ((m->addr + i) & 0xff)] &= m->page[i];
                                if (m->spoil > 0) {
                                        m->spoil--;
                                        m->flash[m->addr] ^= 0x10;
                                }
                                m->busy_until = m->us + (m->stuck ? 1e12 : 70);
                        }
                        m->wel = 0;
                        break;
                case 0x03:
                case 0x05:
                        break;
                default:
                        wrong(m, "a command to the flash it should not get");
                }
        m->spi = 0;
        if (m->step != NULL && m->bits >= 8 &&
            (m->head[0] == 0xd8 || m->head[0] == 0x02))
                m->step();
}

static int
model_spi(struct fpga_model *m, int mosi)
{
        int tdo = m->late;
        uint32_t byte = m->bits / 8, bit = m->bits % 8, at;

        /* what the flash gives now is seen a clock later */
        if (bit == 0) {
                m->out = 0xff;
                if (m->bits >= 8 && m->head[0] == 0x05)
                        m->out = (uint8_t)(m->us < m->busy_until) |
                            (uint8_t)(m->wel << 1);
                if (byte >= 4 && m->head[0] == 0x03) {
                        at = m->addr + byte - 4;
                        if (at >= MODEL_FLASH)
                                wrong(m, "a read past what there is");
                        else
                                m->out = m->flash[at];
                }
        }
        m->late = m->out >> (7 - bit) & 1;
        m->in = (uint8_t)(m->in << 1 | mosi);
        m->bits++;
        if (bit != 7)
                return tdo;
        if (byte < 4)
                m->head[byte] = m->in;
        if (byte == 0 && m->us < m->busy_until && m->in != 0x05)
                wrong(m, "a command while the flash is busy");
        if (byte == 3) {
                m->addr = (uint32_t)m->head[1] << 16 |
                    (uint32_t)m->head[2] << 8 | m->head[3];
                if (m->head[0] != 0x05 && m->addr >= MODEL_FLASH)
                        wrong(m, "an address past what there is");
                m->pagelen = 0;
        }
        if (byte >= 4 && m->head[0] == 0x02) {
                if ((m->addr & 0xff) + m->pagelen >= 256)
                        wrong(m, "a write that wraps in its page");
                else
                        m->page[m->pagelen] = m->in;
                m->pagelen++;
        }
        return tdo;
}

static int
model_clock(void *ctx, int tms, int tdi)
{
        static const uint8_t next[16][2] = {
                { RTI, TLR }, { RTI, SELDR }, { CAPDR, SELIR }, { SHDR, EX1DR },
                { SHDR, EX1DR }, { PAUDR, UPDR }, { PAUDR, EX2DR },
                { SHDR, UPDR }, { RTI, SELDR }, { CAPIR, TLR }, { SHIR, EX1IR },
                { SHIR, EX1IR }, { PAUIR, UPIR }, { PAUIR, EX2IR },
                { SHIR, UPIR }, { RTI, SELDR }
        };
        struct fpga_model *m = (struct fpga_model *)ctx;
        int tdo = 1, was = m->state;

        m->us += 0.35;
        if (m->loading && m->us >= m->load_at) {
                m->loading = 0;
                m->running = model_good(m);
                if (m->running)
                        memcpy(m->image, m->flash + 32, sizeof m->image);
        }
        if (m->dead)
                return 1;
        switch (was) {
        case TLR:
                m->ir = 0x11;
                break;
        case RTI:
                if (m->erasing && ++m->idle >= 4000) {
                        m->erasing = m->running = 0;
                        m->erased = 1;
                }
                break;
        case CAPDR:
                m->dr = m->ir == 0x11 ? 0x0000081bu :
                    m->ir == 0x41 ? model_status(m) : 0xffffffffu;
                break;
        case CAPIR:
                m->irshift = 0x01;
                break;
        case SHIR:
                tdo = m->irshift & 1;
                m->irshift = m->irshift >> 1 | (unsigned)tdi << 7;
                break;
        case SHDR:
                if (m->ir == 0x16)
                        tdo = model_spi(m, tdi);
                else {
                        tdo = m->dr & 1;
                        m->dr = m->dr >> 1 | (uint32_t)tdi << 31;
                }
                break;
        case UPIR:
                m->ir = m->irshift;
                model_command(m);
                break;
        }
        m->state = next[was][tms != 0];
        if (m->ir == 0x16 && m->state == SHDR && was != SHDR) {
                if (was != EX2DR)
                        wrong(m, "Shift-DR not from Exit2-DR");
                if (m->running || m->loading)
                        wrong(m, "the flash, with the FPGA running or loading");
                m->spi = 1;
                m->bits = 0;
                m->late = 1;
        }
        if (was == SHDR && m->state != SHDR && m->spi)
                model_deselect(m);
        return tdo;
}

static uint32_t
model_ms(void *ctx)
{
        return (uint32_t)(((struct fpga_model *)ctx)->us / 1000);
}

static void
model_sleep(void *ctx, uint32_t ms)
{
        ((struct fpga_model *)ctx)->us += ms * 1000.0;
}
