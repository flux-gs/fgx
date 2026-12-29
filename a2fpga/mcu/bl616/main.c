/*
 * main.c -- the far end of the A2FPGA card's crypto link, on the Tang Nano
 * 20K's BL616.
 *
 * Written for FGX's A2FPGA card, against bouffalo_sdk v2.3.27's LHAL.
 * SPDX-License-Identifier: MIT
 *
 * READ ../README.md FIRST: this chip is also the board's only USB programmer,
 * and while this runs it is not one.
 *
 * UART1 at 2,000,000 8N1: GPIO11 out to FPGA pin 70, GPIO13 in from pin 69.
 * No operating system: the UART's interrupt fills a ring and empties another, the
 * main loop takes frames out of the one and puts answers in the other, and a timer
 * says "I am here".  Sound for HDMI goes from the interrupt that asks for it into
 * the wire, whatever the main loop is at.  When a new program
 * for the card is ordered, core/update.c has the main loop for a minute or two.
 */
#include "bflb_core.h"
#include "bflb_gpio.h"
#include "bflb_irq.h"
#include "bflb_mtimer.h"
#include "bflb_sec_trng.h"
#include "bflb_timer.h"
#include "bflb_uart.h"
#include "board.h"

#include "cardlink.h"
#include "cardmcu.h"
#ifdef CARDMCU_RADIO            /* the radio in place of things and of MP3 */
#include "radio_io.h"
#define NAME            "BL616 cardmcu 0.13 radio"
#define MP3_BLOCK       256
#define mp3_block(to)   ((void)(to), 0)
#define mp3_begins()    0
#define mp3_heard(how)  ((void)(how))
#define idle()          radio_work()
#else
#include "phys.h"
#include "tls.h"
#include "mp3.h"
#include "usb.h"
#include "usb_io.h"
#define NAME            "BL616 cardmcu 0.28"
#define idle()          (void)(phys_work(), mp3_work(), usb_io_work(), tell(), \
                            tls_work())
#endif
#include "update_io.h"

/*
 * The card gives up on an answer after 10 s, so protocol 1's PBKDF2 should not
 * run longer.  A round is about 12,700 instructions for SHA-256, so this is some
 * 9 s at the 245 million a second the chip has shown.  RFC 7914's 80,000 rounds
 * for two digests of output, 160,000, are inside it.
 */
#define MAX_ROUNDS      170000

/* Silence that ends a frame cut short: 1,000 byte times. */
#define QUIET_MS        5

#define RING            4096            /* a power of 2, over one frame */

static struct bflb_device_s *uart, *timer;

static volatile uint8_t ring[RING];
static volatile uint32_t ring_in, ring_out;

/* What goes out: only whole answers, events and blocks are put in. */
#define SENDING         8192            /* a power of 2 */
static uint8_t sending[SENDING];
static volatile uint32_t sending_in, sending_out;

/* Blocks of sound the card has asked for; when it last did, or was sent one unasked. */
static volatile uint32_t wanted, wanted_ms;
static uint32_t unasked;
static uint8_t here[CARDLINK_EVENT];

static struct cardmcu mcu;
static struct update up;
static struct cardlink_rx rx;
static uint8_t block[1 + MP3_BLOCK] = { CARDLINK_SOUND };
static uint8_t resp[CARDMCU_MAXPAYLOAD], out[CARDLINK_MAXFRAME];

/* All of it or, if there is no room, nothing and 0.  With interrupts off. */
ATTR_TCM_SECTION static int
queue(const uint8_t *p, size_t n)
{
        uint32_t at = sending_in;

        if (SENDING - (at - sending_out) < n)
                return 0;
        for (; n > 0; n--)
                sending[at++ % SENDING] = *p++;
        sending_in = at;
        bflb_uart_txint_mask(uart, false);
        return 1;
}

static void
send(const uint8_t *p, size_t n)
{
        uintptr_t flags;
        int done;

        do {
                flags = bflb_irq_save();
                done = queue(p, n);
                bflb_irq_restore(flags);
        } while (!done);
}

/* With interrupts off: one of the blocks asked for.  No more at once, for they take
 * time, and the line fills the 32 bytes that the UART has for it in 0.16 ms.  Once it is
 * on its way the sender's interrupt comes for the next. */
ATTR_TCM_SECTION static void
sound(void)
{
        if (wanted > 0 && SENDING - (sending_in - sending_out) >= sizeof block &&
            mp3_block(block + 1)) {
                queue(block, sizeof block);
                wanted--;
        }
}

/* What the card sends: 1 if it is for the main loop.  There are never more than 15
 * blocks to come. */
ATTR_TCM_SECTION static int
taken(uint8_t c, uint32_t now)
{
        static struct cardlink_sift sift;

        if (cardlink_sift(&sift, c, now))
                return 1;
        if (wanted < 15)
                wanted++;
        wanted_ms = now;
        unasked = 0;
        mp3_heard(1);
        return 0;
}

/*
 * The first block goes unasked, and then the card asks.  If it never does, its FPGA
 * has no program for sound.
 *
 * The card counts what it has asked for and not got, and asks for no more than it has room
 * for with those.  Whenever a byte of its asking is lost, it waits for that block for as
 * long as others come, and asks for one less at a time from then on; after nine or ten
 * it runs dry with every request, and most of the sound is silence.  It asks every 1.5 ms,
 * and only a request can keep it from that, 9 ms, in which it uses up six blocks.  So when
 * it has not asked for LOST milliseconds it gets one all the same, which it takes for one
 * of those that it waits for.
 *
 * And what is wanted waits here when there was no sound at the time: then nobody's
 * interrupt comes to send it.
 */
#define LOST            4

ATTR_TCM_SECTION static void
begin_sound(void)
{
        static uint32_t given_ms;
        uint32_t now;
        /* The clock too: an interrupt after it was read would be later than now. */
        uintptr_t flags = bflb_irq_save();

        now = (uint32_t)bflb_mtimer_get_time_ms();
        if (now - wanted_ms >= 100) {
                if (mp3_begins()) {
                        wanted = 1;             /* the card has forgotten the others */
                        wanted_ms = now;
                        if (++unasked > 5)
                                mp3_heard(2);
                        sound();
                }
        } else if (sending_out == sending_in) {
                if (wanted == 0 && now - wanted_ms >= LOST && now - given_ms >= LOST) {
                        wanted = 1;
                        given_ms = now;
                }
                sound();
        }
        bflb_irq_restore(flags);
}

ATTR_TCM_SECTION static void
uart_isr(int irq, void *arg)
{
        uint32_t why = bflb_uart_get_intstatus(uart);
        uint32_t now = (uint32_t)bflb_mtimer_get_time_ms();
        int c;

        (void)irq;
        (void)arg;
        while (bflb_uart_rxavailable(uart)) {
                c = bflb_uart_getchar(uart);
                if (c >= 0 && taken((uint8_t)c, now) && ring_in - ring_out < RING) {
                        ring[ring_in % RING] = (uint8_t)c;
                        ring_in++;
                }
        }
        if (why & UART_INTSTS_RTO)
                bflb_uart_int_clear(uart, UART_INTCLR_RTO);
        sound();
        while (sending_out != sending_in && bflb_uart_txready(uart))
                bflb_uart_putchar(uart, sending[sending_out++ % SENDING]);
        if (sending_out == sending_in)
                bflb_uart_txint_mask(uart, true);
}

/* From the interrupt, so that the card sees us through a long PBKDF2. */
ATTR_TCM_SECTION static void
timer_isr(int irq, void *arg)
{
        (void)irq;
        (void)arg;
        if (!bflb_timer_get_compint_status(timer, TIMER_COMP_ID_0))
                return;
        bflb_timer_compint_clear(timer, TIMER_COMP_ID_0);
        queue(here, sizeof here);
}

static int
trng(void *ctx, uint8_t *buf, size_t n)
{
        (void)ctx;
        return bflb_trng_readlen(buf, n);
}

static void
uart_start(void)
{
        struct bflb_device_s *gpio = bflb_device_get_by_name("gpio");
        struct bflb_uart_config_s cfg = {
                .baudrate = CARDLINK_BAUD,
                .direction = UART_DIRECTION_TXRX,
                .data_bits = UART_DATA_BITS_8,
                .stop_bits = UART_STOP_BITS_1,
                .parity = UART_PARITY_NONE,
                .bit_order = UART_LSB_FIRST,
                .flow_ctrl = 0,
                .tx_fifo_threshold = 7,
                .rx_fifo_threshold = 7,
        };

        bflb_gpio_uart_init(gpio, GPIO_PIN_11, GPIO_UART_FUNC_UART1_TX);
        bflb_gpio_uart_init(gpio, GPIO_PIN_13, GPIO_UART_FUNC_UART1_RX);
        uart = bflb_device_get_by_name("uart1");
        bflb_uart_init(uart, &cfg);
        bflb_uart_rxint_mask(uart, false);
        bflb_irq_attach(uart->irq_num, uart_isr, NULL);
        bflb_irq_enable(uart->irq_num);
}

static void
timer_start(void)
{
        struct bflb_timer_config_s cfg = {
                .counter_mode = TIMER_COUNTER_MODE_PROLOAD,
                .clock_source = TIMER_CLKSRC_XTAL,
                .clock_div = 39,                /* 40 MHz down to 1 MHz */
                .trigger_comp_id = TIMER_COMP_ID_0,
                .comp0_val = CARDLINK_EVENT_MS * 1000,
                .comp1_val = 0xffffffff,
                .comp2_val = 0xffffffff,
                .preload_val = 0,
        };

        timer = bflb_device_get_by_name("timer0");
        bflb_timer_init(timer, &cfg);
        bflb_irq_attach(timer->irq_num, timer_isr, NULL);
        bflb_irq_enable(timer->irq_num);
        bflb_timer_start(timer);
}

#ifndef CARDMCU_RADIO
/* What the mice and the game controllers do goes to the card by itself. */
static void
tell(void)
{
        uint8_t what[7], ev[CARDLINK_EVENT];
        int type;

        if ((type = usb_event(what, (uint32_t)bflb_mtimer_get_time_ms())) != 0) {
                cardlink_event(ev, (uint8_t)type, what);
                send(ev, sizeof ev);
        }
}
#endif

#ifndef CARDMCU_RADIO
static uint32_t
millis(void)
{
        return (uint32_t)bflb_mtimer_get_time_ms();
}

static uint32_t
cycles(void)
{
        uint32_t c;

        __asm__ volatile("csrr %0, mcycle" : "=r"(c));
        return c;
}

static int
tls_random(uint8_t *p, size_t n)
{
        return trng(NULL, p, n);
}

static const struct tls_io tls_io = {
        millis, cycles, 320000, tls_random,     /* 1 ms at 320 MHz */
        phys_lend, phys_uses, phys_back
};
#endif

static void
serve(const uint8_t *req, size_t len)
{
        size_t n = cardmcu_request(&mcu, req, len, resp, sizeof resp);

        if (n == 0)
                return;
        n = cardlink_frame(out, sizeof out, resp, n);
        send(out, n);
}

int
main(void)
{
        static const uint8_t none[7];
        uint64_t last = 0;
        uint8_t c;
        int got;

        board_init();
        cardmcu_init(&mcu, NAME, trng, NULL, MAX_ROUNDS);
        update_io_start();
        update_init(&up, &update_io);
        mcu.up = &up;
#ifdef CARDMCU_RADIO
        radio_init(&radio_io);
        mcu.radio = radio_request;
#else
        mcu.phys = phys_request;
        tls_init(&tls_io);
        mcu.tls = tls_request;
        mcu.mp3 = mp3_request;
        usb_init(usb_io_start);
        mcu.usb = usb_request;
#endif
        cardlink_rx_init(&rx, 0);
        cardlink_event(here, CARDLINK_EV_HERE, none);
        uart_start();
        timer_start();

        for (;;) {
#ifdef CARDMCU_RADIO
                if (up.waiting)          /* it is about to begin */
                        radio_io.set(RADIO_OFF);
#endif
                /* An update can stop the interrupts: not before all has gone. */
                if (sending_out == sending_in && update_run(&up)) {
                        /* what the dead FPGA sent was noise */
                        ring_out = ring_in;
                        cardlink_rx_init(&rx, 0);
                }
                if (ring_out != ring_in) {
                        c = ring[ring_out % RING];
                        ring_out++;
                        for (got = cardlink_rx_byte(&rx, c); got;
                            got = cardlink_rx_next(&rx))
                                serve(rx.data, rx.len);
                        last = bflb_mtimer_get_time_ms();
                } else if (rx.n > 0 &&
                    bflb_mtimer_get_time_ms() - last > QUIET_MS)
                        for (got = cardlink_rx_idle(&rx); got;
                            got = cardlink_rx_next(&rx))
                                serve(rx.data, rx.len);
                else if (rx.n == 0)
                        idle();                 /* the answer has gone */
                begin_sound();
        }
}
