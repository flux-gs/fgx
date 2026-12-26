/*
 * board_overlay.c -- the start of the program on the Tang Nano 20K, in place of
 * the SDK's bl616dk board.c, whose clocks these are.
 *
 * Written for FGX's A2FPGA card.
 * SPDX-License-Identifier: MIT
 *
 * What the SDK's does and this does not:
 *
 * - a console on GPIO21 and 22.  On this board they go to the clock chip.  main.c
 *   takes GPIO11 and 13 for the link to the FPGA, and update_io.c the four JTAG pins
 *   while it needs them; the button's is not touched.
 * - set the flash up: update_io.c does.
 * - the USB port's clocks: usb_io.c, once somebody asks for the port.
 * - a heap: malloc() has none here, and nothing may call it.
 * - the eFuses' version count, the version banner, the radio, PSRAM.
 *
 * With no console, printf goes nowhere, and nothing here calls it.
 */
#include "bflb_clock.h"
#include "bflb_irq.h"
#include "bl616_glb.h"
#include "bl616_hbn.h"
#include "board.h"

/* In RAM: the flash stops for a moment while its clock changes. */
static void ATTR_CLOCK_SECTION __attribute__((noinline))
clocks(void)
{
        GLB_Power_On_XTAL_And_PLL_CLK(GLB_XTAL_40M, GLB_PLL_WIFIPLL);
        GLB_Set_MCU_System_CLK(GLB_MCU_SYS_CLK_TOP_WIFIPLL_320M);
        HBN_Set_MCU_XCLK_Sel(HBN_MCU_XCLK_XTAL);
        CPU_Set_MTimer_CLK(ENABLE, BL_MTIMER_SOURCE_CLOCK_MCU_XCLK,
            Clock_System_Clock_Get(BL_SYSTEM_CLOCK_XCLK) / 1000000 - 1);
}

void
board_init(void)
{
        uintptr_t flag = bflb_irq_save();

        clocks();
        PERIPHERAL_CLOCK_SEC_ENABLE();          /* the random numbers */
        PERIPHERAL_CLOCK_UART1_ENABLE();
        PERIPHERAL_CLOCK_TIMER0_1_WDG_ENABLE();
        GLB_Set_UART_CLK(ENABLE, HBN_UART_CLK_XCLK, 0);
        bflb_irq_initialize();
        bflb_irq_restore(flag);
}
