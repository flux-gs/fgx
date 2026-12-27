/*
 * radio_io.c -- Bluetooth LE listened to with the BL616's own radio, for core/radio.c.
 *
 * Written for FGX's A2FPGA card, against bouffalo_sdk v2.3.27.
 * SPDX-License-Identifier: MIT
 *
 * THE RADIO IS OFF until somebody asks for it (request $B8), so that a card with this
 * program starts as any other does, and can be given another program, whatever comes of
 * trying the radio: at worst the card has to lose its power once.
 *
 * What is used of the SDK is the controller, libbtblecontroller, which is the radio's
 * link layer, and libbl616_phyrf, which sets the radio up; neither the host above it nor
 * FreeRTOS.  The controller wants one task with one queue, and has a call for whoever
 * brings his own: btblecontroller_proc() does what one message asks.  So its queue is
 * here, the main loop empties it, and what its port asks of FreeRTOS is here too.  Those
 * are weak symbols in the library.
 *
 * It is told what to do in HCI's commands (Bluetooth Core Specification, vol. 4, part E),
 * without the wire that HCI is made for.
 */
#include <stdbool.h>
#include <stdlib.h>
#include <string.h>

#include "bflb_core.h"
#include "bflb_irq.h"
#include "bflb_l1c.h"
#include "bflb_mtimer.h"
#include "bflb_timer.h"
#include "bl616_glb.h"
#include "btble_lib_api.h"
#include "hci_onchip.h"
#include "wl_api.h"

#include "radio_io.h"

/* ---- what the controller's port asks for ---- */

#define ITEMS   32
static uint8_t queue_[ITEMS][8];
static volatile uint32_t queue_in, queue_out;
static volatile uint8_t lost;

int
btblecontroller_queue_new(uint32_t size, uint32_t max_msg, void **q)
{
        (void)size;
        *q = queue_;
        return max_msg > sizeof queue_[0] ? -1 : 0;
}

void
btblecontroller_queue_free(void *q)
{
        (void)q;
}

/* From its interrupts as well. */
int
btblecontroller_queue_send_from_isr(void *q, void *msg, uint32_t size)
{
        uintptr_t flags = bflb_irq_save();
        int room = queue_in - queue_out < ITEMS;

        (void)q;
        if (room) {
                memcpy(queue_[queue_in % ITEMS], msg, size > sizeof queue_[0] ? sizeof queue_[0] : size);
                queue_in++;
        } else
                lost = 1;
        bflb_irq_restore(flags);
        return room;
}

int
btblecontroller_queue_send(void *q, void *msg, uint32_t size, uint32_t timeout)
{
        (void)timeout;
        return btblecontroller_queue_send_from_isr(q, msg, size);
}

int
btblecontroller_queue_recv(void *q, void *msg, uint32_t timeout)
{
        (void)q;
        (void)msg;
        (void)timeout;
        return 0;
}

int
btblecontroller_task_new(void (*task)(void *), const char *name, int stack_size,
    void *arg, int prio, void *handle)
{
        (void)task;
        (void)name;
        (void)stack_size;
        (void)arg;
        (void)prio;
        *(void **)handle = queue_;
        return 1;
}

void
btblecontroller_task_delete(uint32_t handle)
{
        (void)handle;
}

void *
btblecontroller_task_get_current_task_handle(void)
{
        return queue_;
}

void
btblecontroller_task_delay(uint32_t ms)
{
        bflb_mtimer_delay_ms(ms);
}

int
btblecontroller_xport_is_inside_interrupt(void)
{
        uint32_t s;

        /* mintstatus, whose top byte is the level of the interrupt that is being served.  From
         * inside of one the controller sends a message for what is to be done after it; in
         * the main loop it does it at once, and sends none. */
        __asm volatile("csrr %0, 0x346" : "=r"(s));
        return s >> 24 != 0;
}

/* The link layer's interrupt, 60 a second and more while it scans. */
static void (*served)(void);
static volatile uint32_t interrupts;

static void
serve_it(int irq, void *arg)
{
        (void)irq;
        (void)arg;
        interrupts++;
        served();
}

void
btblecontroller_dm_irq_init(void *handler)
{
        served = (void (*)(void))handler;
        bflb_irq_clear_pending(DM_IRQn);
        bflb_irq_attach(DM_IRQn, serve_it, NULL);
        bflb_irq_enable(DM_IRQn);
}

/* It takes a few pieces as it starts, and gives none back while it runs. */
static uint8_t store[16384] __attribute__((aligned(8)));
static size_t stored;

void *
btblecontroller_malloc(size_t n)
{
        void *p = store + stored;

        n = (n + 7) & ~(size_t)7;
        if (n > sizeof store - stored)
                return NULL;
        stored += n;
        return p;
}

void
btblecontroller_free(void *p)
{
        (void)p;
}

/* The C library's want a heap, which this program has none of.  The controller spreads its
 * moments with them; nothing secret comes from here. */
static uint32_t dice;

void
srand(unsigned seed)
{
        dice = seed;
}

int
rand(void)
{
        dice = dice * 1103515245u + 12345;
        return (int)(dice >> 1);
}

int
btblecontroller_printf(const char *s, ...)
{
        (void)s;
        return 0;
}

void
btblecontroller_puts(const char *s)
{
        (void)s;
}

/* ---- what the factory measured ---- */

/*
 * The chip copies its eFuses to registers as it starts.  They are read there and nowhere
 * else, with plain loads: the SDK's calls bring its whole eFuse driver along, which can
 * write them too, and an eFuse is for ever.  A value has one bit that says it is there and
 * one that makes the number of its ones even.  The places are from the SDK's
 * bl616_ef_cfg.c.  -1 if there is none.
 */
#define COPY    ((const volatile uint32_t *)0x20056000)

static int
trim(unsigned there, unsigned even, unsigned at, unsigned n)
{
        uint32_t v = COPY[at / 32] >> (at % 32) & ((1u << n) - 1);

        if (!(COPY[there / 32] >> (there % 32) & 1) ||
            (unsigned)(__builtin_popcount(v) & 1) != (COPY[even / 32] >> (even % 32) & 1))
                return -1;
        return (int)v;
}

static int
either(int v, int other)
{
        return v < 0 ? other : v;
}

/* The crystal's load, by which its 40 MHz are 40: it can have been set three times. */
static uint8_t
crystal(void)
{
        int v = trim(0xf0 * 8 + 29, 0xf0 * 8 + 28, 0xf4 * 8 + 20, 6);

        if (v < 0)
                v = trim(0xf0 * 8 + 31, 0xf0 * 8 + 30, 0xf4 * 8 + 26, 6);
        if (v < 0)
                v = trim(0xec * 8 + 7, 0xec * 8 + 6, 0xec * 8 + 0, 6);
        return (uint8_t)either(v, 36);     /* the SDK's, for a chip without */
}

static void
load_get(uint8_t *in, uint8_t *out)
{
        *in = *out = AON_Get_Xtal_CapCode();
}

static void
load_set(uint8_t in, uint8_t out)
{
        AON_Set_Xtal_CapCode(in, out);
}

/* As the SDK's rfparam_init(), for Bluetooth alone, and with nothing from the flash.  What
 * wl_cfg_get() has put into param stays, but for what is set here: the library's defaults
 * for the strengths and the calibration are among it. */
static int
rf_start(void)
{
        struct wl_cfg_t *cfg = wl_cfg_get((uint8_t *)WL_API_RMEM_ADDR);
        int warm;

        cfg->capcode_get = load_get;
        cfg->capcode_set = load_set;
        cfg->param_load = NULL;
        cfg->en_param_load = 0;
        cfg->en_full_cal = 1;
        cfg->en_capcode_set = 1;
        cfg->mode = WL_API_MODE_BZ;
        cfg->log_level = WL_LOG_LEVEL_NONE;
        cfg->log_printf = NULL;
        cfg->param.xtalfreq_hz = 40000000;
        cfg->param.xtalcapcode_in = cfg->param.xtalcapcode_out = crystal();
        cfg->param.country_code = 'U' | 'S' << 8;
        cfg->param.ef.dcdc_vout_trim_aon = (uint8_t)either(trim(0x78 * 8 + 31, 0x78 * 8 + 30, 0x78 * 8 + 26, 4), 0x80);
        cfg->param.ef.icx_code = (uint8_t)either(trim(0x74 * 8 + 29, 0x74 * 8 + 28, 0x74 * 8 + 22, 6), 0x80);
        cfg->param.ef.iptat_code = (uint8_t)either(trim(0x74 * 8 + 31, 0x74 * 8 + 30, 0x68 * 8 + 22, 5), 0x80);
        warm = trim(0xd8 * 8 + 29, 0xd8 * 8 + 28, 0xd8 * 8 + 20, 8);
        if (warm < 0)
                warm = trim(0xd8 * 8 + 19, 0xd8 * 8 + 18, 0xd8 * 8 + 10, 8);
        if (warm < 0)
                warm = trim(0xd8 * 8 + 9, 0xd8 * 8 + 8, 0xd8 * 8 + 0, 8);
        cfg->param.pwrcal.Temperature_MP = (int8_t)either(warm, 35);
        return wl_init();
}

/* Which make of the chip it is: 0 A0, 1 A1. */
uint8_t
btblecontrolller_get_chip_version(void)
{
        return (uint8_t)(COPY[0x18 / 4] >> 29);
}

/* An address of the kind that anybody can make up: the top two bits of a random static
 * one are set.  It is never sent while the radio only listens. */
int
btblecontroller_efuse_read_mac(uint8_t mac[6])
{
        static const uint8_t ours[6] = { 0x46, 0x47, 0x58, 0x02, 0x20, 0xc0 };

        memcpy(mac, ours, 6);
        return 0;
}

/* ---- if it stops ---- */

/*
 * The libraries wait for the radio in loops without an end, and an assertion of theirs is
 * an ebreak.  Either would take crypto along with it until the card has been without
 * power.  So a timer looks once a second whether the main loop still comes by, and an
 * exception comes here too: where it was is kept, and the program starts again from its
 * first instruction, as after an update of itself (update_io.c).  The chip is not reset,
 * so the FPGA and the IIgs do not notice.  The start clears neither no-init RAM nor what is
 * kept in it.
 */
#define KEPT            0x5ad10ad1u
#define SILENT          0xf0            /* in place of an exception's number */
#define SECONDS         4               /* without the main loop */
#define ENTRY           0xa0000000u

static struct {
        uint32_t kept, pc[3];
        uint8_t step, why;
} stop_ __attribute__((section(".noinit_data"), aligned(32)));
static volatile uint8_t step_;
static volatile int quiet, is_;

static void
first_instruction(void)
{
        ((void (*)(void))ENTRY)();
}

/* An interrupt's level goes down with an mret only, so it is left with one: to machine
 * mode, interrupts off, at level 0. */
static void __attribute__((noreturn))
start_again(int why)
{
        __asm volatile("csrci mstatus, 8");
        stop_.step = step_;
        stop_.why = (uint8_t)why;
        stop_.kept = KEPT;
        GLB_AHB_MCU_Software_Reset(GLB_AHB_MCU_SW_BTDM);
        bflb_l1c_dcache_clean_all();
        bflb_l1c_dcache_invalidate_all();
        bflb_l1c_icache_invalid_all();
        __asm volatile("csrw mcause, %0\n\tcsrw mepc, %1\n\tmret" : :
            "r"(0x30000000u), "r"((uintptr_t)&first_instruction));
        for (;;)
                ;
}

/* In place of the SDK's, which prints and stops (--wrap); r has x1 and so on from r[1].
 * btble_assert_err() has the file in s1 and the line in s2. */
void __wrap_exception_entry(uintptr_t *r);
void
__wrap_exception_entry(uintptr_t *r)
{
        uint32_t cause;

        __asm volatile("csrr %0, mcause" : "=r"(cause));
        __asm volatile("csrr %0, mepc" : "=r"(stop_.pc[0]));
        cause &= 0xff;
        stop_.pc[1] = cause == 3 ? r[9] : r[1];
        if (cause == 3)
                stop_.pc[2] = r[18];
        else
                __asm volatile("csrr %0, mtval" : "=r"(stop_.pc[2]));
        start_again((int)cause);
}

static struct bflb_device_s *timer;

static void
look(int irq, void *arg)
{
        uint32_t pc;

        (void)irq;
        (void)arg;
        __asm volatile("csrr %0, mepc" : "=r"(pc));
        bflb_timer_compint_clear(timer, TIMER_COMP_ID_0);
        if (is_ == RADIO_IS_OFF)        /* writing the FPGA's program takes minutes */
                quiet = -1;
        if (++quiet >= SECONDS - 2)
                stop_.pc[quiet - (SECONDS - 2)] = pc;
        if (quiet >= SECONDS)
                start_again(SILENT);
}

static void
look_after_it(void)
{
        static const struct bflb_timer_config_s cfg = {
                .counter_mode = TIMER_COUNTER_MODE_PROLOAD,
                .clock_source = TIMER_CLKSRC_XTAL,
                .clock_div = 39,
                .trigger_comp_id = TIMER_COMP_ID_0,
                .comp0_val = 1000000,
                .comp1_val = 0xffffffff,
                .comp2_val = 0xffffffff,
                .preload_val = 0,
        };

        timer = bflb_device_get_by_name("timer1");
        bflb_timer_init(timer, &cfg);
        bflb_irq_attach(timer->irq_num, look, NULL);
        bflb_irq_set_priority(timer->irq_num, 7, 0);    /* before all others */
        bflb_irq_enable(timer->irq_num);
        bflb_timer_start(timer);
}

/* ---- commands and events ---- */

/* One after the other, each when the last has been answered. */
static const struct command {
        uint16_t opcode;
        uint8_t n, p[8];
} commands[] = {
        { 0x0c03, 0, { 0 } },                                           /* reset */
        { 0x0c01, 8, { 0xff, 0xff, 0xff, 0xff, 0xff, 0xff, 0xff, 0x3f } },      /* all events */
        { 0x2001, 8, { 0x1f, 0, 0, 0, 0, 0, 0, 0 } },                   /* and LE's */
        /* Scanning: passive or active, every 60 ms, for all of them; public; everybody. */
        { 0x200b, 7, { 0, 0x60, 0, 0x60, 0, 0, 0 } },
        { 0x200c, 2, { 1, 0 } },                                        /* on, each report */
};
#define COMMANDS        (sizeof commands / sizeof commands[0])
#define SCAN            3

#define FORGOTTEN       60000           /* ms without a question, and it goes off */

static int mode_;
static uint8_t error_;
static volatile bool answered;
static uint32_t since, asked;

static uint32_t
now(void)
{
        return (uint32_t)bflb_mtimer_get_time_ms();
}

static void
came(uint8_t kind, uint16_t from, uint8_t *p, uint8_t n)
{
        switch (kind) {
        case BT_HCI_CMD_CMP_EVT:
                if (is_ == RADIO_IS_STARTING && step_ < COMMANDS && from == commands[step_].opcode) {
                        if (n > 0 && p[0] != 0)
                                error_ = p[0];
                        answered = true;
                }
                break;
        case BT_HCI_CMD_STAT_EVT:               /* it was not taken: there is none such */
                if (is_ == RADIO_IS_STARTING && step_ < COMMANDS && from == commands[step_].opcode) {
                        error_ = n > 0 && p[0] != 0 ? p[0] : 0xf6;
                        answered = true;
                }
                break;
        case BT_HCI_LE_EVT:
                radio_report(p, n);
                break;
        }
}

/* The link layer gives every packet's place back with this, and says nothing of those that
 * it leaves out (--wrap).  Which of the eight it is at is lld_env's first byte; the bits are
 * those that lld_scan.o looks at: no sync, a wrong length, a wrong check and so on. */
void __real_lld_rxdesc_free(void);
void __wrap_lld_rxdesc_free(void);
extern uint8_t lld_env[];

void
__wrap_lld_rxdesc_free(void)
{
        if (*(volatile uint16_t *)(0x28010d72u + 32u * lld_env[0]) & 0x2d)
                radio_spoiled();
        __real_lld_rxdesc_free();
}

static int
command(uint16_t opcode, const uint8_t *p, int n)
{
        static uint8_t keep[8];
        hci_pkt_struct pkt;

        memcpy(keep, p, (size_t)n);
        pkt.p.hci_cmd.opcode = opcode;
        pkt.p.hci_cmd.params = keep;
        pkt.p.hci_cmd.param_len = (uint8_t)n;
        answered = false;
        since = now();
        return bt_onchiphci_send(BT_HCI_CMD, 0, &pkt);
}

static void
broken(uint8_t why)
{
        is_ = RADIO_IS_BROKEN;
        error_ = why;
}

static void
next(void)
{
        uint8_t p[8];

        memcpy(p, commands[step_].p, sizeof p);
        if (step_ == SCAN)
                p[0] = mode_ == RADIO_ASK;
        if (command(commands[step_].opcode, p, commands[step_].n) != 0)
                broken(0xf1);
}

/* Everything before the first command, once: a second try would find it half done.  It
 * takes longer than whoever asked waits, so the main loop does it, after the answer. */
static bool up;

static void
bring_up(void)
{
        up = true;
        look_after_it();
        step_ = 0xe0;
        if (rf_start() != 0) {
                broken(0xf2);
                return;
        }
        step_ = 0xe1;
        btble_controller_init(1);
        step_ = 0xe2;
        if (bt_onchiphci_interface_init(came) != 0) {
                broken(0xf3);
                return;
        }
        step_ = 0;
        next();
}

static int
set(int mode)
{
        static const uint8_t off[2] = { 0, 0 };

        if (is_ == RADIO_IS_BROKEN)
                return mode == RADIO_OFF ? 0 : -1;      /* until the program starts again */
        mode_ = mode;
        asked = now();
        if (mode == RADIO_OFF) {
                if (up && is_ != RADIO_IS_OFF)
                        command(0x200c, off, 2);
                is_ = RADIO_IS_OFF;
                return 0;
        }
        stop_.kept = 0;
        is_ = RADIO_IS_STARTING;
        step_ = error_ = 0;
        if (up)
                next();
        return 0;
}

static int
state(uint8_t *step, uint8_t *error)
{
        asked = now();
        if (is_ == RADIO_IS_OFF && stop_.kept == KEPT) {
                *step = stop_.step;
                *error = stop_.why;
                return RADIO_IS_STOPPED;
        }
        *step = step_;
        *error = lost ? 0xf5 : error_;
        return is_;
}

static uint32_t
where(int k)
{
        return stop_.pc[k];
}

/*
 * The receiver's last sample, 11 bits each of I and Q around 0x400, and 0 while it is off.
 * No document has the register: it was found on a card by reading it with the radio off and
 * on.  How far the samples spread is what is in the air at all, before anything
 * is made of it: some 20 to 30 of noise.
 */
#define SAMPLE  (*(const volatile uint32_t *)0x20001098)
static uint16_t low[2] = { 0xffff, 0xffff }, high[2];

static void
sample(void)
{
        uint32_t v = SAMPLE;
        int k;

        for (k = 0; k < 2; k++, v >>= 16) {
                if ((v & 0x7ff) == 0)
                        return;
                if ((v & 0x7ff) < low[k])
                        low[k] = v & 0x7ff;
                if ((v & 0x7ff) > high[k])
                        high[k] = v & 0x7ff;
        }
}

static uint32_t
signs(void)
{
        uint32_t most = 0;
        int k;

        for (k = 0; k < 2; k++) {
                if (high[k] > low[k] && (uint32_t)(high[k] - low[k]) > most)
                        most = high[k] - low[k];
                low[k] = 0xffff;
                high[k] = 0;
        }
        return most << 16 | (interrupts & 0xffff);
}

const struct radio_io radio_io = { set, state, now, signs, where };

void
radio_work(void)
{
        uint8_t msg[8];
        int k;

        quiet = 0;
        if (is_ == RADIO_IS_ON)
                sample();
        for (k = 0; k < 8 && queue_out != queue_in; k++) {
                memcpy(msg, queue_[queue_out % ITEMS], sizeof msg);
                queue_out++;
                btblecontroller_proc(msg);
        }
        if (is_ == RADIO_IS_ON && now() - asked > FORGOTTEN)
                set(RADIO_OFF);
        if (is_ != RADIO_IS_STARTING)
                return;
        if (!up) {
                bring_up();
                return;
        }
        if (answered) {
                if (error_ != 0)
                        is_ = RADIO_IS_BROKEN;
                else if (++step_ == COMMANDS)
                        is_ = RADIO_IS_ON;
                else
                        next();
        } else if (now() - since > 2000)
                broken(0xf4);
}
