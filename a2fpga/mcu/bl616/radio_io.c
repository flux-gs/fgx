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
#include <string.h>

#include "bflb_irq.h"
#include "bflb_mtimer.h"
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
        return 0;                       /* both kinds of sending are one here */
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
        return (uint8_t)either(v, AON_Get_Xtal_CapCode());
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

/* As the SDK's rfparam_init(), for Bluetooth alone, and with nothing from the flash. */
static int
rf_start(void)
{
        struct wl_cfg_t *cfg = wl_cfg_get((uint8_t *)WL_API_RMEM_ADDR);
        int warm;

        memset(&cfg->param, 0, sizeof cfg->param);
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

static int is_, mode_;
static uint8_t step_, error_;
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
        case BT_HCI_LE_EVT:
                radio_report(p, n);
                break;
        }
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
        *step = step_;
        *error = lost ? 0xf5 : error_;
        return is_;
}

const struct radio_io radio_io = { set, state, now };

void
radio_work(void)
{
        uint8_t msg[8];
        int k;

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
