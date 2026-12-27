/*
 * usb_io.c -- the BL616's USB port as a host, for core/usb.c.
 *
 * Written for FGX's A2FPGA card, against bouffalo_sdk v2.3.27.
 * SPDX-License-Identifier: MIT
 *
 * THE PORT IS OFF until somebody asks for it (request $BC), so that a card with this
 * program starts as any other does, whatever is plugged in.
 *
 * What is used of the SDK is CherryUSB's host: its core, hubs, HID and the EHCI driver, and
 * no FreeRTOS.  It has one thread, which waits for a port to change and then asks the
 * device who it is.  Here that thread has a stack of its own and goes on, for as long as it
 * need not wait, whenever the main loop has nothing else to do.  All else of an
 * operating system that it asks for is below.
 */
#include <stdarg.h>
#include <stdbool.h>
#include <stdio.h>
#include <string.h>

#include "bflb_clock.h"
#include "bflb_irq.h"
#include "bflb_mtimer.h"
#include "bl616_glb.h"
#include "usbh_core.h"
#include "usbh_hid.h"
#include "usbh_msc.h"

#include "pad.h"
#include "usb.h"
#include "usb_io.h"

#define USB_AT          0x20072000      /* the port's registers: bflb_usb_v2.c */

static enum { NOT_YET, HOST, STOPPED } is;

static uint32_t
now(void)
{
        return (uint32_t)bflb_mtimer_get_time_ms();
}

int
usb_io_printf(const char *fmt, ...)
{
        char line[160];
        va_list ap;
        int n;

        va_start(ap, fmt);
        n = vsnprintf(line, sizeof line, fmt, ap);
        va_end(ap);
        usb_say(line);
        return n;
}

/* ---- the thread ---- */

static uint8_t stack[CONFIG_USBHOST_PSC_STACKSIZE] __attribute__((aligned(16)));
static uint32_t *its, *ours;            /* the stack of the one that is not running */
static bool inside;
static usb_thread_entry_t entry_;
static void *arg_;

/* Leave what a function has to keep on this stack, its place in *from, and go on with the
 * other.  12 whole and 12 floating registers, and ra. */
static void __attribute__((naked, noinline))
cross(uint32_t **from __attribute__((unused)), uint32_t *to __attribute__((unused)))
{
        __asm volatile(
            "addi sp, sp, -112\n"
            "sw ra, 0(sp)\n"
            "sw s0, 4(sp)\n   sw s1, 8(sp)\n   sw s2, 12(sp)\n  sw s3, 16(sp)\n"
            "sw s4, 20(sp)\n  sw s5, 24(sp)\n  sw s6, 28(sp)\n  sw s7, 32(sp)\n"
            "sw s8, 36(sp)\n  sw s9, 40(sp)\n  sw s10, 44(sp)\n sw s11, 48(sp)\n"
            "fsw fs0, 52(sp)\n fsw fs1, 56(sp)\n fsw fs2, 60(sp)\n fsw fs3, 64(sp)\n"
            "fsw fs4, 68(sp)\n fsw fs5, 72(sp)\n fsw fs6, 76(sp)\n fsw fs7, 80(sp)\n"
            "fsw fs8, 84(sp)\n fsw fs9, 88(sp)\n fsw fs10, 92(sp)\n fsw fs11, 96(sp)\n"
            "sw sp, 0(a0)\n"
            "mv sp, a1\n"
            "lw ra, 0(sp)\n"
            "lw s0, 4(sp)\n   lw s1, 8(sp)\n   lw s2, 12(sp)\n  lw s3, 16(sp)\n"
            "lw s4, 20(sp)\n  lw s5, 24(sp)\n  lw s6, 28(sp)\n  lw s7, 32(sp)\n"
            "lw s8, 36(sp)\n  lw s9, 40(sp)\n  lw s10, 44(sp)\n lw s11, 48(sp)\n"
            "flw fs0, 52(sp)\n flw fs1, 56(sp)\n flw fs2, 60(sp)\n flw fs3, 64(sp)\n"
            "flw fs4, 68(sp)\n flw fs5, 72(sp)\n flw fs6, 76(sp)\n flw fs7, 80(sp)\n"
            "flw fs8, 84(sp)\n flw fs9, 88(sp)\n flw fs10, 92(sp)\n flw fs11, 96(sp)\n"
            "addi sp, sp, 112\n"
            "ret\n");
}

/* The thread lets the main loop go on.  Outside of it there is nobody else to wait for
 * but the interrupts. */
static void
others(void)
{
        if (inside) {
                inside = false;
                cross(&its, ours);
        }
}

static void
first(void)
{
        entry_(arg_);
        for (;;)
                others();
}

usb_osal_thread_t
usb_osal_thread_create(const char *name, uint32_t size, uint32_t prio,
    usb_thread_entry_t entry, void *arg)
{
        (void)name;
        (void)prio;
        if (entry_ != NULL || size > sizeof stack)
                return NULL;
        entry_ = entry;
        arg_ = arg;
        its = (uint32_t *)(stack + sizeof stack - 112);
        memset(its, 0, 112);
        its[0] = (uint32_t)(uintptr_t)first;
        return stack;
}

void
usb_osal_thread_delete(usb_osal_thread_t t)
{
        (void)t;
}

void
usb_osal_thread_schedule_other(void)
{
        others();
}

/* ---- what it waits for: there is no heap, and all of it is made once ---- */

static struct sem { volatile uint32_t up; } sems[CONFIG_USB_EHCI_QH_NUM];
static struct mq { uintptr_t q[8]; volatile uint32_t in, out; } queue;
static unsigned int nsems;
static bool idle;                       /* the thread has nothing to do */

usb_osal_sem_t
usb_osal_sem_create(uint32_t up)
{
        if (nsems == CONFIG_USB_EHCI_QH_NUM)
                return NULL;
        sems[nsems].up = up;
        return &sems[nsems++];
}

void
usb_osal_sem_delete(usb_osal_sem_t s)
{
        (void)s;
}

int
usb_osal_sem_take(usb_osal_sem_t sem, uint32_t ms)
{
        struct sem *s = sem;
        uint32_t since = now();

        while (s->up == 0) {
                if (ms != USB_OSAL_WAITING_FOREVER && now() - since > ms)
                        return -1;
                others();
        }
        s->up = 0;
        return 0;
}

int
usb_osal_sem_give(usb_osal_sem_t s)
{
        ((struct sem *)s)->up = 1;
        return 0;
}

void
usb_osal_sem_reset(usb_osal_sem_t s)
{
        ((struct sem *)s)->up = 0;
}

/* One thread keeps nobody out. */
usb_osal_mutex_t usb_osal_mutex_create(void) { return stack; }
void usb_osal_mutex_delete(usb_osal_mutex_t m) { (void)m; }

/* But this is where every question to a device begins, and what the last one said has to be
 * gone by then: parse_config_descriptor() in usbh_core.c goes on for up to 9 bytes behind
 * the end of what a device says of itself, and only a 0 there stops it.  What a DualSense
 * leaves there has an interface 51 in it. */
int
usb_osal_mutex_take(usb_osal_mutex_t m)
{
        extern uint8_t ep0_request_buffer[][USB_ALIGN_UP(CONFIG_USBHOST_REQUEST_BUFFER_LEN,
            CONFIG_USB_ALIGN_SIZE)];

        (void)m;
        memset(ep0_request_buffer[0], 0, sizeof ep0_request_buffer[0]);
        return 0;
}

int usb_osal_mutex_give(usb_osal_mutex_t m) { (void)m; return 0; }

usb_osal_mq_t
usb_osal_mq_create(uint32_t n)
{
        return n < 8 ? &queue : NULL;
}

void
usb_osal_mq_delete(usb_osal_mq_t m)
{
        (void)m;
}

/* From the interrupts as well. */
int
usb_osal_mq_send(usb_osal_mq_t mq, uintptr_t what)
{
        uintptr_t flags = bflb_irq_save();
        struct mq *m = mq;
        int room = m->in - m->out < 8;

        if (room)
                m->q[m->in++ % 8] = what;
        bflb_irq_restore(flags);
        return room ? 0 : -1;
}

int
usb_osal_mq_recv(usb_osal_mq_t mq, uintptr_t *what, uint32_t ms)
{
        struct mq *m = mq;
        uint32_t since = now();

        while (m->in == m->out) {
                if (ms != USB_OSAL_WAITING_FOREVER && now() - since > ms)
                        return -1;
                idle = true;
                others();
        }
        idle = false;
        *what = m->q[m->out % 8];
        m->out++;
        return 0;
}

void
usb_osal_msleep(uint32_t ms)
{
        uint32_t since = now();

        do
                others();
        while (now() - since <= ms);
}

/* ---- its clocks: one for each hub ---- */

#define CLOCKS  CONFIG_USBHOST_MAX_EXTHUBS
static struct clock {
        struct usb_osal_timer t;        /* t.timer: it runs */
        uint32_t since;
} clocks[CLOCKS];

struct usb_osal_timer *
usb_osal_timer_create(const char *name, uint32_t ms, usb_timer_handler_t handler, void *arg,
    bool again)
{
        struct clock *c;

        (void)name;
        for (c = clocks; c < clocks + CLOCKS; c++)
                if (c->t.handler == NULL) {
                        c->t.handler = handler;
                        c->t.argument = arg;
                        c->t.timeout_ms = ms;
                        c->t.is_period = again;
                        c->t.timer = NULL;
                        return &c->t;
                }
        return NULL;
}

void
usb_osal_timer_delete(struct usb_osal_timer *t)
{
        memset(t, 0, sizeof *t);
}

void
usb_osal_timer_start(struct usb_osal_timer *t)
{
        ((struct clock *)t)->since = now();
        t->timer = t;
}

void
usb_osal_timer_stop(struct usb_osal_timer *t)
{
        t->timer = NULL;
}

static void
strike(void)
{
        struct clock *c;

        for (c = clocks; c < clocks + CLOCKS; c++)
                if (c->t.timer != NULL && now() - c->since >= c->t.timeout_ms) {
                        c->since = now();
                        if (!c->t.is_period)
                                c->t.timer = NULL;
                        c->t.handler(c->t.argument);
                }
}

size_t usb_osal_enter_critical_section(void) { return bflb_irq_save(); }
void usb_osal_leave_critical_section(size_t flags) { bflb_irq_restore(flags); }

/* What a device says of itself, and a 0: given back before the next one is asked. */
void *
usb_osal_malloc(size_t n)
{
        static uint8_t room[CONFIG_USBHOST_REQUEST_BUFFER_LEN + 1] __attribute__((aligned(4)));

        return n <= sizeof room ? room : NULL;
}

void
usb_osal_free(void *p)
{
        (void)p;
}

/* ---- keyboards, mice and pads ---- */

static USB_NOCACHE_RAM_SECTION USB_MEM_ALIGNX uint8_t reports[USB_INPUTS][USB_REPORT];
static struct {
        struct usbh_hid *hid;           /* NULL: nothing there */
        volatile int got;               /* what came of asking: bytes, or an error under 0 */
        volatile bool asked;
        bool told;                      /* that it went wrong */
        uint32_t when;
        volatile int left;              /* of what a game controller is told: how often to
                                         * try, 0 when it has it */
        volatile bool telling;
} in[USB_INPUTS];
static USB_NOCACHE_RAM_SECTION USB_MEM_ALIGNX uint8_t outs[USB_INPUTS][USB_REPORT];

/* From the interrupt. */
static void
came(void *arg, int n)
{
        int k = (int)(uintptr_t)arg;

        in[k].got = n;
        in[k].asked = false;
}

static void
went(void *arg, int n)
{
        int k = (int)(uintptr_t)arg;

        in[k].left = n < 0 ? in[k].left - 1 : 0;
        in[k].telling = false;
}

/* The version of a DualSense's own program, 0 if it does not say: two bytes of its feature
 * report $20.  On the thread. */
static uint16_t
version(struct usbh_hid *h)
{
        struct usb_setup_packet *s = h->hport->setup;
        uint8_t *p = outs[h->minor];

        memset(p, 0, USB_REPORT);
        s->bmRequestType = USB_REQUEST_DIR_IN | USB_REQUEST_CLASS | USB_REQUEST_RECIPIENT_INTERFACE;
        s->bRequest = HID_REQUEST_GET_REPORT;
        s->wValue = 3 << 8 | 0x20;
        s->wIndex = h->intf;
        s->wLength = USB_REPORT;
        if (usbh_control_transfer(h->hport, s, p) < 0 || p[0] != 0x20)
                return 0;
        return (uint16_t)(p[44] | p[45] << 8);
}

/* A keyboard or a mouse with the reports that every one of its kind has (HID 1.11, 7.2.6).
 * The driver's own call for this always means the device's first interface. */
static void
simple(struct usbh_hid *h)
{
        struct usb_setup_packet *s = h->hport->setup;

        s->bmRequestType = USB_REQUEST_DIR_OUT | USB_REQUEST_CLASS | USB_REQUEST_RECIPIENT_INTERFACE;
        s->bRequest = HID_REQUEST_SET_PROTOCOL;
        s->wValue = 0;
        s->wIndex = h->intf;
        s->wLength = 0;
        if (usbh_control_transfer(h->hport, s, NULL) < 0)
                usb_io_printf("input %d: keeps its own reports\n", h->minor);
}

void
usbh_hid_run(struct usbh_hid *h)
{
        struct usb_input *u = &usb_inputs[h->minor];

        if (h->minor >= USB_INPUTS || h->intin == NULL)
                return;
        memset(u, 0, sizeof *u);
        if (h->hport->config.intf[h->intf].altsetting[0].intf_desc.bInterfaceSubClass == 1)
                simple(h);
        u->vendor = h->hport->device_desc.idVendor;
        u->product = h->hport->device_desc.idProduct;
        u->speed = h->hport->speed;
        u->kind = h->protocol == 1 || h->protocol == 2 ? h->protocol : 3;
        in[h->minor].got = 0;
        in[h->minor].asked = false;
        in[h->minor].told = false;
        in[h->minor].when = now();
        in[h->minor].left = 0;
        in[h->minor].telling = false;
        if (h->intout != NULL && pad_known(u->vendor, u->product)) {
                uint16_t v = version(h);
                int n = pad_plug(h->minor, v);

                if (n >= 0)
                        u->kind = 4;
                usb_io_printf("input %d: game controller %d, version %d.%d\n", h->minor, n, v >> 8, v & 255);
        }
        in[h->minor].hid = h;
        usb_io_printf("input %d: %04x:%04x, interface %d, protocol %d, %d bytes every %d, %d mA\n",
            h->minor, u->vendor, u->product, h->intf, h->protocol,
            USB_GET_MAXPACKETSIZE(h->intin->wMaxPacketSize), h->intin->bInterval,
            h->hport->config.config_desc.bMaxPower * 2);
}

/* The driver takes back what is asked for before this. */
void
usbh_hid_stop(struct usbh_hid *h)
{
        if (h->minor < USB_INPUTS) {
                in[h->minor].hid = NULL;
                usb_gone(h->minor);
        }
}

static void
ask(void)
{
        struct usbh_hid *h;
        uint32_t n;
        int k, r;

        for (k = 0; k < USB_INPUTS; k++) {
                if ((h = in[k].hid) == NULL || in[k].asked)
                        continue;
                r = in[k].got;
                if (r > 0)
                        usb_report(k, reports[k], (size_t)r);
                in[k].got = 0;
                if (r < 0) {
                        if (!in[k].told)
                                usb_io_printf("input %d: error %d\n", k, r);
                        in[k].told = true;
                        in[k].when = now() + 100;
                }
                if ((int32_t)(now() - in[k].when) < 0)
                        continue;
                n = USB_GET_MAXPACKETSIZE(h->intin->wMaxPacketSize);
                in[k].asked = true;
                usbh_int_urb_fill(&h->intin_urb, h->hport, h->intin, reports[k],
                    n > USB_REPORT ? USB_REPORT : n, 0, came, (void *)(uintptr_t)k);
                if ((r = usbh_submit_urb(&h->intin_urb)) < 0) {
                        in[k].asked = false;
                        in[k].got = r;
                }
        }
        for (k = 0; k < USB_INPUTS; k++) {              /* what they are to do */
                if ((h = in[k].hid) == NULL || h->intout == NULL || in[k].telling)
                        continue;
                if (in[k].left <= 0) {
                        if (!pad_output(k, outs[k], now()))
                                continue;
                        in[k].left = 3;
                }
                in[k].telling = true;
                usbh_int_urb_fill(&h->intout_urb, h->hport, h->intout, outs[k], PAD_OUT, 0, went,
                    (void *)(uintptr_t)k);
                if (usbh_submit_urb(&h->intout_urb) < 0) {
                        in[k].left--;
                        in[k].telling = false;
                }
        }
}

/* ---- disks: what they are, and no more; nothing here writes to one ---- */

static uint32_t
le32(const uint8_t *p)
{
        return p[0] | (uint32_t)p[1] << 8 | (uint32_t)p[2] << 16 | (uint32_t)p[3] << 24;
}

static USB_NOCACHE_RAM_SECTION USB_MEM_ALIGNX uint8_t wrap[32], block[512];

/* n bytes to the disk or from it: how many it were, or an error under 0. */
static int
bulk(struct usbh_msc *d, bool from, uint8_t *p, uint32_t n)
{
        struct usbh_urb *u = from ? &d->bulkin_urb : &d->bulkout_urb;
        int r;

        usbh_bulk_urb_fill(u, d->hport, from ? d->bulkin : d->bulkout, p, n,
            CONFIG_USBHOST_MSC_TIMEOUT, NULL, NULL);
        r = usbh_submit_urb(u);
        return r < 0 ? r : (int)u->actual_length;
}

/*
 * One command to one unit of a disk, which answers with n bytes, into block[].  0 is good, 1
 * is no, and under 0 it went wrong on the way.  The driver has these too, but
 * for a card reader's first card only.  There is none here that writes.
 */
static int
scsi(struct usbh_msc *d, int unit, int what, uint32_t at, uint8_t n8, uint32_t n)
{
        struct CBW *c = (struct CBW *)wrap;
        struct CSW *s = (struct CSW *)wrap;
        int r;

        memset(wrap, 0, sizeof wrap);
        memset(block, 0, sizeof block);
        c->dSignature = MSC_CBW_Signature;
        c->dDataLength = n;
        c->bmFlags = n > 0 ? 0x80 : 0;
        c->bLUN = (uint8_t)unit;
        c->bCBLength = what < 0x20 ? 6 : 10;
        c->CB[0] = (uint8_t)what;
        c->CB[2] = (uint8_t)(at >> 24);
        c->CB[3] = (uint8_t)(at >> 16);
        c->CB[4] = what < 0x20 ? n8 : (uint8_t)(at >> 8);
        c->CB[5] = (uint8_t)at;
        c->CB[8] = what < 0x20 ? 0 : n8;
        if ((r = bulk(d, false, wrap, USB_SIZEOF_MSC_CBW)) < 0 ||
            (n > 0 && (r = bulk(d, true, block, n)) < 0) ||
            (r = bulk(d, true, wrap, USB_SIZEOF_MSC_CSW)) < 0)
                return r;
        return s->dSignature != MSC_CSW_Signature ? -1 : s->bStatus != 0;
}

static uint32_t
be32(const uint8_t *p)
{
        return (uint32_t)p[0] << 24 | (uint32_t)p[1] << 16 | (uint32_t)p[2] << 8 | p[3];
}

/* A card takes a while until it is ready, and the first answer of any disk is often no. */
#define PATIENCE        5000

static void
disk(struct usbh_msc *d, int unit)
{
        char name[8], who[29];
        const uint8_t *b = block, *p;
        uint32_t since = now(), blocks, size;
        int k, r;

        snprintf(name, sizeof name, "%c%d", d->sdchar, unit);
        if ((r = scsi(d, unit, SCSI_CMD_INQUIRY, 0, 36, 36)) != 0) {
                usb_io_printf("disk %s: does not say who it is, %d\n", name, r);
                return;
        }
        snprintf(who, sizeof who, "%.8s %.16s", b + 8, b + 16);
        while ((r = scsi(d, unit, SCSI_CMD_TESTUNITREADY, 0, 0, 0)) != 0) {
                if (r < 0 || (r = scsi(d, unit, SCSI_CMD_REQUESTSENSE, 0, 18, 18)) != 0) {
                        usb_io_printf("disk %s: %s, error %d\n", name, who, r);
                        return;
                }
                if (b[12] == 0x3a || now() - since > PATIENCE) {
                        usb_io_printf("disk %s: %s, %s (%x %02x %02x)\n", name, who,
                            b[12] == 0x3a ? "nothing in it" : "not ready", b[2] & 15, b[12], b[13]);
                        return;
                }
                usb_osal_msleep(100);
        }
        if ((r = scsi(d, unit, SCSI_CMD_READCAPACITY10, 0, 0, 8)) != 0) {
                usb_io_printf("disk %s: %s, does not say how big it is, %d\n", name, who, r);
                return;
        }
        blocks = be32(b) + 1;
        size = be32(b + 4);
        usb_io_printf("disk %s: %s, %lu blocks of %lu, %lu MB\n", name, who,
            (unsigned long)blocks, (unsigned long)size,
            (unsigned long)((uint64_t)blocks * size / 1000000));
        if (size != sizeof block || (r = scsi(d, unit, SCSI_CMD_READ10, 0, 1, size)) != 0) {
                usb_io_printf("disk %s: its first block cannot be read\n", name);
                return;
        }
        if (b[510] != 0x55 || b[511] != 0xaa)
                usb_io_printf("disk %s: begins %02x %02x %02x %02x %02x %02x %02x %02x\n", name,
                    b[0], b[1], b[2], b[3], b[4], b[5], b[6], b[7]);
        else if (memcmp(b + 54, "FAT", 3) == 0 || memcmp(b + 82, "FAT", 3) == 0 ||
            memcmp(b + 3, "EXFAT", 5) == 0)
                usb_io_printf("disk %s: one file system, %.8s\n", name,
                    b + (b[3] == 'E' ? 3 : b[54] == 'F' ? 54 : 82));
        else
                for (k = 0, p = b + 446; k < 4; k++, p += 16)
                        if (p[4] != 0)
                                usb_io_printf("disk %s: partition %d, type %02x, from %lu, %lu blocks\n",
                                    name, k + 1, p[4], (unsigned long)le32(p + 8),
                                    (unsigned long)le32(p + 12));
}

/* On the thread, once for each.  How many units there are is what it asked last. */
void
usbh_msc_run(struct usbh_msc *d)
{
        extern uint8_t g_msc_buf[][64];
        int unit, last = g_msc_buf[d->sdchar - 'a'][0] & 15;

        for (unit = 0; unit <= last; unit++)
                disk(d, unit);
}

void
usbh_msc_stop(struct usbh_msc *d)
{
        (void)d;
}

/* ---- the port itself ---- */

#define PORTSC          (USB_AT + 0x30)
#define CHANGED         0x2             /* something came or went, and nobody has seen to it */
#define OTG_CSR         (USB_AT + 0x80)

/*
 * A hub is asked again and again for the ports that have changed, but after one answer that
 * was spoiled on the way nobody asks any more.  So once a second, if there is nothing else to
 * do, the thread looks at all of the ports, and has the hub asked again.
 */
static void
look_at_hubs(void)
{
        extern void usbh_hub_thread_wakeup(struct usbh_hub *hub);
        static uint32_t then;
        struct usbh_hub *h;
        struct clock *c;

        if (!idle || now() - then < 1000)
                return;
        then = now();
        for (c = clocks; c < clocks + CLOCKS; c++) {
                h = c->t.argument;
                if (c->t.handler == NULL || !h->connected)
                        continue;
                if (c->t.timer == NULL && h->intin_urb.errorcode != -USB_ERR_BUSY)
                        usb_io_printf("hub %d: nobody was listening, error %d\n", h->index,
                            h->intin_urb.errorcode);
                h->int_buffer[0] = 0xfe;
                h->int_buffer[1] = 0;
                usbh_hub_thread_wakeup(h);
        }
}

/*
 * The host's start forgets what the port said before it, and what is plugged in then is
 * never heard of again.  So whatever nobody has seen to for a while is said once more.
 * From half a second after the start: until then the port may not have its clock.
 */
static void
look(void)
{
        extern void usbh_hub_thread_wakeup(struct usbh_hub *hub);
        static uint32_t then, port, otg;
        static bool begun;
        struct usbh_hub *root = &g_usbhost_bus[0].hcd.roothub;
        uint32_t p, o;

        if (!begun) {
                begun = true;
                then = now() + 400;
        }
        if ((int32_t)(now() - then) < 100)
                return;
        then = now();
        p = getreg32(PORTSC);
        o = getreg32(OTG_CSR);
        if (p != port || o != otg)
                usb_io_printf("port %08lx, %08lx\n", (unsigned long)p, (unsigned long)o);
        else if (p & CHANGED) {
                root->int_buffer[0] |= 1 << 1;
                usbh_hub_thread_wakeup(root);
        }
        port = p;
        otg = o;
}

/* ---- all of it ---- */

int
usb_io_start(void)
{
        if (is == NOT_YET) {
                /* Without a clock the first look at one of its registers never ends. */
                PERIPHERAL_CLOCK_USB_ENABLE();
                GLB_Set_USB_CLK_From_WIFIPLL(ENABLE);
                usbh_initialize(0, USB_AT);
                is = its != NULL ? HOST : STOPPED;      /* is there a thread? */
        }
        return is == HOST ? 0 : -1;
}

void
usb_io_stop(void)
{
        extern int usb_hc_deinit(struct usbh_bus *bus);

        if (is == HOST) {
                is = STOPPED;
                usb_hc_deinit(&g_usbhost_bus[0]);
        }
        is = STOPPED;
}

void
usb_io_work(void)
{
        if (is != HOST)
                return;
        look();
        look_at_hubs();
        strike();
        ask();
        inside = true;
        cross(&ours, its);
}
