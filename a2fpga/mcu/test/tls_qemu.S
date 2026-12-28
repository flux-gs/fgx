/* tls_qemu.S -- the start of tls_qemu.c.
 * SPDX-License-Identifier: MIT */
.section .start
.globl _start
_start: la gp,__global_pointer$
 la t0,trapv
 csrw mtvec,t0
 li t0,0x6000
 csrs mstatus,t0
 la t0,stack_lo
 la sp,stack_hi
 li t1,0xa5a5a5a5
1: sw t1,0(t0)
 addi t0,t0,4
 bltu t0,sp,1b
 j main_
.align 4
trapv: j trap
