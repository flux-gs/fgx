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
 * No operating system: the UART's interrupt fills a ring, the main loop takes
 * frames out of it and answers, and a timer says "I am here".  When a new program
 * for the card is ordered, core/update.c has the main loop for a minute or two.
 */
#include "bflb_gpio.h"
#include "bflb_irq.h"
#include "bflb_mtimer.h"
#include "bflb_sec_trng.h"
#include "bflb_timer.h"
#include "bflb_uart.h"
#include "board.h"

#include "cardlink.h"
#include "cardmcu.h"
#include "phys.h"
#include "mp3.h"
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

/* The answer and the event must not be mixed on the wire. */
static volatile bool answering, event_due;
static uint8_t here[CARDLINK_EVENT];

static struct cardmcu mcu;
static struct update up;
static struct cardlink_rx rx;
static uint8_t resp[CARDMCU_MAXPAYLOAD], out[CARDLINK_MAXFRAME];

static void
uart_isr(int irq, void *arg)
{
        uint32_t why = bflb_uart_get_intstatus(uart);
        int c;

        (void)irq;
        (void)arg;
        while (bflb_uart_rxavailable(uart)) {
                c = bflb_uart_getchar(uart);
                if (c >= 0 && ring_in - ring_out < RING) {
                        ring[ring_in % RING] = (uint8_t)c;
                        ring_in++;
                }
        }
        if (why & UART_INTSTS_RTO)
                bflb_uart_int_clear(uart, UART_INTCLR_RTO);
}

/*
 * From the interrupt, so that the card sees us through a long PBKDF2.  Ten
 * bytes fit the transmitter's FIFO, which is empty unless we are answering.
 */
static void
timer_isr(int irq, void *arg)
{
        (void)irq;
        (void)arg;
        if (!bflb_timer_get_compint_status(timer, TIMER_COMP_ID_0))
                return;
        bflb_timer_compint_clear(timer, TIMER_COMP_ID_0);
        if (answering)
                event_due = true;
        else
                bflb_uart_put(uart, here, sizeof here);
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

static void
serve(const uint8_t *req, size_t len)
{
        size_t n = cardmcu_request(&mcu, req, len, resp, sizeof resp);

        if (n == 0)
                return;
        n = cardlink_frame(out, sizeof out, resp, n);
        answering = true;
        bflb_uart_put(uart, out, n);
        if (event_due) {
                event_due = false;
                bflb_uart_put(uart, here, sizeof here);
        }
        answering = false;
}

int
main(void)
{
        static const uint8_t none[7];
        uint64_t last = 0;
        uint8_t c;
        int got;

        board_init();
        cardmcu_init(&mcu, "BL616 cardmcu 0.8", trng, NULL, MAX_ROUNDS);
        update_io_start();
        update_init(&up, &update_io);
        mcu.up = &up;
        mcu.phys = phys_request;
        mcu.mp3 = mp3_request;
        cardlink_rx_init(&rx, 0);
        cardlink_event(here, CARDLINK_EV_HERE, none);
        uart_start();
        timer_start();

        for (;;) {
                if (update_run(&up)) {  /* what the dead FPGA sent was noise */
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
                        (void)(phys_work(), mp3_work());        /* the answer has gone */
        }
}
