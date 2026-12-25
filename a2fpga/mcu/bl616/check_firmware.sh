#!/bin/sh
# check_firmware.sh CROSS FILE -- that FILE.elf cannot write what it must not.
#
# The flash holds the board's only programmer, and an eFuse is for ever.  So nothing
# that writes eFuses or erases the whole chip may be in the program at all, the flash
# is written from two places (check_calls.py), and no pin may be set up but the two
# of the link to the FPGA and its four of JTAG.  And the stack has to be big enough.
# SPDX-License-Identifier: MIT
cross=$1 elf=$2.elf bin=$2.bin
test -f "$elf" && test -f "$bin" || { echo "REFUSED: no $elf"; exit 1; }

names=$("${cross}nm" "$elf") || exit 1
echo "$names" | grep -q ' main$' || { echo "REFUSED: that is not our program"; exit 1; }
# Two of the radio's have the word in their names: one is ours and gives an address that is
# made up, the other works with numbers that it is given.  check_calls.py sees to it that
# neither they nor anybody else has to do with the eFuses' controller.
bad=$(echo "$names" | grep -vE ' (btblecontroller_efuse_read_mac|rf_pri_efuse_init)$' |
    grep -iE 'efuse|ef_ctrl|chip_erase|write_reg|write_protect|coredump|anti_rollback|jump_encrypted')
if [ -n "$bad" ]; then
	echo "REFUSED: this can write what it must not:"
	echo "$bad"
	exit 1
fi
python3 "$(dirname "$0")/check_calls.py" "${cross}objdump" "$elf" || exit 1

# A block of the chip without a clock stops the processor at the first look at it.
if echo "$names" | grep -q ' usbh_initialize$' &&
    ! echo "$names" | grep -q ' GLB_Set_USB_CLK_From_WIFIPLL$'; then
	echo "REFUSED: the USB port has no clock"
	exit 1
fi

# Disks on the USB port are read and no more.
if echo "$names" | grep -q 'usbh_msc_scsi_write'; then
	echo "REFUSED: it can write to a disk on the USB port"
	exit 1
fi

# Without a heap malloc() gives nothing.
if echo "$names" | grep -qE ' (malloc|calloc|kmalloc)$' &&
    ! echo "$names" | grep -q ' mem_manager_init$'; then
	echo "REFUSED: it calls malloc(), and there is no heap"
	exit 1
fi

# The stack is all there is in its section below __StackTop.
at() { echo "$names" | awk -v s="$1" '$3 == s { print "0x" $1 }'; }
stack=$(($(at __StackTop) - $(at __ram_noinit_start__)))
if [ "$stack" -lt 8192 ]; then
	echo "REFUSED: $stack bytes of stack, and a signature wants more"
	exit 1
fi

echo "$stack bytes of stack"
echo "checked: it can write the flash where update_may() lets it, its own place, and no eFuse"
shasum -a 256 "$bin"
