#!/bin/sh
# Make a COPY of bouffalo_sdk v2.3.27 build with upstream GCC 14 or later (such
# as xPack's riscv-none-elf-gcc), which knows T-Head's cache instructions by
# their standard names and not the -march that T-Head's own GCC takes.
#
#       sdk-upstream-gcc.sh path/to/bouffalo_sdk
#
# Run it once.  The result uses none of the E907's arithmetic extras.
# SPDX-License-Identifier: MIT
set -eu
cd "$1"
test -f project.build
edit() { for f; do sed "$e" "$f" > "$f.new" && cat "$f.new" > "$f" && rm "$f.new"; done; }

e='s/rv32imafcpzpsfoperand_xtheade/rv32imafc_zicsr_zifencei_xtheadcmo_xtheadsync/
s/ -mtune=${MCPU}//'
edit drivers/soc/bl616/std/CMakeLists.txt

e='s/volatile("dcache\./volatile("th.dcache./
s/volatile("icache\./volatile("th.icache./'
edit drivers/lhal/include/arch/risc-v/t-head/Core/Include/csi_rv32_gcc.h
