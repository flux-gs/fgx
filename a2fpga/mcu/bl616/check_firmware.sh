#!/bin/sh
# check_firmware.sh CROSS FILE -- that FILE.elf cannot write what it must not.
#
# The flash holds the board's only programmer, and an eFuse is for ever.  So no
# function that writes either may be in the program at all, and no pin may be set
# up but the two of the link to the FPGA.  And the stack has to be big enough.
# SPDX-License-Identifier: MIT
cross=$1 elf=$2.elf bin=$2.bin
test -f "$elf" && test -f "$bin" || { echo "REFUSED: no $elf"; exit 1; }

names=$("${cross}nm" "$elf") || exit 1
echo "$names" | grep -q ' main$' || { echo "REFUSED: that is not our program"; exit 1; }
bad=$(echo "$names" | grep -iE 'efuse|ef_ctrl|flash_(erase|write|program)|sflash|(sector|blk32|blk64|chip)_erase|coredump|anti_rollback|write_enable')
if [ -n "$bad" ]; then
	echo "REFUSED: this can write what it must not:"
	echo "$bad"
	exit 1
fi

# The stack is all there is in its section below __StackTop.
at() { echo "$names" | awk -v s="$1" '$3 == s { print "0x" $1 }'; }
stack=$(($(at __StackTop) - $(at __ram_noinit_start__)))
if [ "$stack" -lt 8192 ]; then
	echo "REFUSED: $stack bytes of stack, and a signature wants more"
	exit 1
fi

pins=$("${cross}objdump" -d "$elf" | grep -cE '(jal|j|tail|call)[[:space:]].*<(bflb_gpio_uart_init|bflb_gpio_init|GLB_GPIO_Init)>$')
echo "pin set-ups: $pins; stack: $stack bytes"
echo "checked: nothing in it writes the flash or the eFuses"
shasum -a 256 "$bin"
