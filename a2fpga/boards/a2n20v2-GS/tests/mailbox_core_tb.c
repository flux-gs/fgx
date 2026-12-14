/* The far end for mailbox_core_tb.sv: mcu/core, a byte at a time. */
#include <string.h>
#include "cardlink.h"
#include "cardmcu.h"

#ifdef __cplusplus              /* Verilator builds it as C++ */
extern "C" {
void far_init(void);
void far_byte(int b);
int far_next(void);
}
#endif

static struct cardlink_rx rx;
static struct cardmcu mcu;
static uint8_t out[CARDLINK_MAXFRAME + CARDLINK_EVENT];
static size_t outn, outi;

static int counting(void *ctx, uint8_t *p, size_t n)
{
        (void)ctx;
        while (n--) *p++ = (uint8_t)n;
        return 0;
}

void far_init(void)
{
        cardlink_rx_init(&rx, 0);
        cardmcu_init(&mcu, "bench", counting, 0, 0);
}

void far_byte(int b)
{
        static uint8_t resp[CARDMCU_MAXPAYLOAD];
        static const uint8_t none[7] = { 0 };
        int got;

        for (got = cardlink_rx_byte(&rx, (uint8_t)b); got; got = cardlink_rx_next(&rx)) {
                size_t n = cardmcu_request(&mcu, rx.data, rx.len, resp, sizeof resp);

                outi = 0;
                outn = cardlink_event(out, CARDLINK_EV_HERE, none);
                outn += cardlink_frame(out + outn, sizeof out - outn, resp, n);
        }
}

int far_next(void) { return outi < outn ? out[outi++] : -1; }
