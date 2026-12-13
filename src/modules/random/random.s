;==============================================================================
; SPDX-License-Identifier: BSD-4-Clause
; SPDX-FileCopyrightText: Copyright (c) 2026 flux and the FGX contributors
; FGX-Provenance: netbsd-4 sys/lib/libkern/arc4random.c
;   A port in 65816 assembly, vendor/netbsd-4/sys/lib/libkern.  Original work:
;   Copyright (c) 2002 The NetBSD Foundation, Inc.  All rights reserved.
;   This code is derived from software contributed to The NetBSD Foundation
;   by Thor Lancelot Simon.
;   "THE BEER-WARE LICENSE": <dan@FreeBSD.ORG> wrote this file.  Dan Moschuk
;
; random.mod - /dev/random, and /dev/urandom by another name.
;
; arc4random's generator is here as upstream has it: arc4_init, arc4_randrekey
; with its first 1,024 bytes thrown away, arc4_randbyte, and a new key after as
; much output or as long a time.  It never refuses and never waits.
;
; THE KEY COMES FROM THE SOUND CHIP, where upstream asks rnd(4).  The Ensoniq has
; an A/D converter (Hardware Reference, chapter 5, register $E2) whose input is pin
; 1 of the sound connector, and with nothing connected it reads noise: 68 to 77
; different values in 4,096 readings on an IIgs, some 2 bits of chance in each.
; The video counter goes in with it, and the time of day.  An emulator's
; converter always reads the same, so there only the other two differ.
;==============================================================================

                PUT     modplace.s
                ORG     MODP_ORG

                PUT     ../../../include/config.s
                PUT     ../../../include/devnodes.s     ; DEVNODE_RANDOM
                PUT     ../../../include/errno.s
                PUT     ../../../include/chardev.s      ; CDF_*, COPS_*, POLL*
                PUT     ../../../include/modules.s      ; SYS_*, KSVC_*
                PUT     ../../../include/kernel.s
                PUT     kernel_exports.s

                MX      %00

; The sound GLU (Hardware Reference, chapter 5), long: our data bank is ours.
SND_CTRL        EQU     $E0C03C         ; bit 7 busy, 6 RAM, 5 step; 3-0 volume
SND_DATA        EQU     $E0C03D         ; a read gives the one before
SND_ADDR_LO     EQU     $E0C03E
SND_ADDR_HI     EQU     $E0C03F
DOC_ADC         EQU     $E2
HORIZCNT        EQU     $E0C02F         ; the video counter, low part

ARC4_RUNS       EQU     256             ; ARC4_MAXRUNS, 16,384 words, in pages of
                                        ;   bytes
ARC4_SECONDS    EQU     300             ; ARC4_RESEED_SECONDS
RN_FIRST        EQU     2048            ; readings for the first key
RN_AGAIN        EQU     256             ; and for each one after it

random_bss      EQU     0

random_hdr      ASC     'FGXM'                          ; +0  magic
                DFB     <MODP_ORG                       ; +4  load lo
                DFB     >MODP_ORG                       ; +5  load mid
                DFB     ^MODP_ORG                       ; +6  load hi
                DFB     $02                             ; +7  header format version
                DA      mod_init-$050000                ; +8  entry offset
                DA      random_end-random_text          ; +10 text bytes
                DA      random_bss                      ; +12 bss bytes
                DA      random_vtdir-random_text        ; +14 vtdir offset
random_modname  ASC     'random'                        ; +16 module name
                DS      16-*+random_modname             ;     NUL-pad to 16 bytes
                DA      $0000                           ; +32 module version
                DA      KERN_BUILD_ID                   ; +34 kernel build identity
                DS      4                               ; +36 reserved

random_text     EQU     *

random_vtdir    ASC     'VTDR'
                DA      $0000                           ; VT_END

;==============================================================================
; mod_init - MX %00, DBR = kernel bank.  arc4_init, then register /dev/random.
;==============================================================================
mod_init        MX      %00
                PHB
                SEP     #$30
                MX      %11
                LDA     1,S                     ; the kernel's bank
                PHK
                PLB                             ; DBR = our bank
                STA     rn_kbank
                PHK
                PLA
                LDX     #2
@mi_spL         STA:    rn_ops,X
                INX
                INX
                INX
                CPX     #18                     ; 6 filled slots x 3 B
                BCC     @mi_spL
                LDX     #0                      ; arc4_sbox[n] = n
@mi_sbox        TXA
                STA     |arc4_sbox,X
                INX
                BNE     @mi_sbox
                REP     #$30
                MX      %00
                LDA     #RN_FIRST
                JSR     arc4_randrekey
                LDA     #random_name
                LDX     #rn_ops
                LDY     #{{CDF_FIXED+{DEVNODE_RANDOM*4}}*256}+0
                JSL     MOD_REGISTERCHARDEV
                LDX     #regok_msg
                BCS     @mi_log
                LDX     #regfail_msg
@mi_log         JSL     SYS_MODLOG
                PLB
                SEC
                RTL

;------------------------------------------------------------------------------
; _Rn_Time - A = the low word of the time of day in seconds.  DBR = our bank.
;------------------------------------------------------------------------------
_Rn_Time        MX      %00
                PHB
                SEP     #$20
                MX      %10
                LDA     rn_kbank
                PHA
                PLB
                REP     #$20
                MX      %00
                LDA     _kTodSec
                PLB
                RTS

;------------------------------------------------------------------------------
; _Rn_Sample - rn_val = one reading of the converter.  DBR = our bank, M=1.
;
; Interrupts off, 30 us or so, and the GLU left as it was found: a program
; that plays sound sets an address and then writes its data, and may have been
; put aside in between.  The data register gives one read late, so the first
; read only starts the conversion that the second one fetches.
;------------------------------------------------------------------------------
_Rn_Sample      MX      %10
                PHP
                SEI
@rs_w1          LDAL    SND_CTRL
                BMI     @rs_w1
                STA     rn_ctrl
                LDAL    SND_ADDR_LO
                STA     rn_addr
                LDAL    SND_ADDR_HI
                STA     rn_addr+1
                LDA     rn_ctrl
                AND     #$0F                    ; the registers, and no stepping
                STAL    SND_CTRL
                LDA     #DOC_ADC
                STAL    SND_ADDR_LO
                LDAL    SND_DATA
@rs_w2          LDAL    SND_CTRL
                BMI     @rs_w2
                LDAL    SND_DATA
                STA     rn_val
@rs_w3          LDAL    SND_CTRL
                BMI     @rs_w3
                LDA     rn_addr
                STAL    SND_ADDR_LO
                LDA     rn_addr+1
                STAL    SND_ADDR_HI
                LDA     rn_ctrl
                AND     #$7F
                STAL    SND_CTRL
                PLP
                MX      %10
                RTS

;------------------------------------------------------------------------------
; _Rn_Stir - fold A.lo into the key.  DBR = our bank, M=1.  Keeps X and Y.
;------------------------------------------------------------------------------
_Rn_Stir        MX      %10
                PHX
                PHA
                REP     #$20
                MX      %00
                LDA     rn_at
                AND     #$00FF
                TAX
                INC     rn_at
                SEP     #$20
                MX      %10
                LDA     |rn_key,X
                ASL
                ADC     #0                      ; rotated, so that a reading that
                EOR     1,S                     ;   never changes does not go away
                STA     |rn_key,X
                PLA
                PLX
                RTS

;------------------------------------------------------------------------------
; arc4_randrekey - "Stir our S-box", with A fresh readings in the key.  The key
; is kept from one time to the next, so a worse one is never taken for a
; better: upstream's "Don't rekey with less entropy than we already have".
; DBR = our bank.
;------------------------------------------------------------------------------
arc4_randrekey  MX      %00
                TAX
                JSR     _Rn_Time
                STA     rn_when
                SEP     #$20
                MX      %10
                LDA     rn_when
                JSR     _Rn_Stir
                LDA     rn_when+1
                JSR     _Rn_Stir
@rk_read        JSR     _Rn_Sample
                LDAL    HORIZCNT
                EOR     rn_val
                JSR     _Rn_Stir
                DEX
                BNE     @rk_read

                SEP     #$30
                MX      %11
                LDX     #0                      ; n
@rk_mix         LDA     |arc4_sbox,X            ; "arc4_j = (arc4_j +
                CLC                             ;   arc4_sbox[n] + key[n]) %
                ADC     |rn_key,X               ;   256"
                CLC
                ADC     arc4_j
                STA     arc4_j
                TAY
                LDA     |arc4_sbox,X            ; arc4_swap
                PHA
                LDA     |arc4_sbox,Y
                STA     |arc4_sbox,X
                PLA
                STA     |arc4_sbox,Y
                INX
                BNE     @rk_mix
                LDA     arc4_j
                STA     arc4_i
                REP     #$30
                MX      %00
                LDA     #ARC4_RUNS
                STA     rn_pages
                STZ     rn_bytes
                ; "Throw away the first N words of output, as suggested in the
                ; paper `Weaknesses in the Key Scheduling Algorithm of RC4'"
                LDY     #256*4
@rk_drop        PHY
                JSR     arc4_randbyte
                PLY
                DEY
                BNE     @rk_drop
                RTS

;------------------------------------------------------------------------------
; arc4_randbyte - A = the next byte.  DBR = our bank.  Clobbers X and Y.
;------------------------------------------------------------------------------
arc4_randbyte   MX      %00
                SEP     #$30
                MX      %11
                INC     arc4_i
                LDX     arc4_i
                LDA     |arc4_sbox,X
                PHA
                CLC
                ADC     arc4_j
                STA     arc4_j
                TAY
                LDA     |arc4_sbox,Y
                STA     |arc4_sbox,X
                CLC
                ADC     1,S
                TAX                             ; their sum
                PLA
                STA     |arc4_sbox,Y
                LDA     |arc4_sbox,X
                REP     #$30
                MX      %00
                AND     #$00FF
                RTS

;==============================================================================
; CharDev_Ops.  DBR = the kernel's bank on entry; each RTLs.  d_read is zero: the
; device is read a byte at a time (include/chardev.s).
;==============================================================================

; rn_open - always.  Here the key's age is looked at.
rn_open         MX      %00
                PHB
                PHK
                PLB
                JSR     _Rn_Time
                SEC
                SBC     rn_when
                CMP     #ARC4_SECONDS
                BCC     @ro_out
                LDA     #RN_AGAIN
                JSR     arc4_randrekey
@ro_out         PLB
rn_ok           SEC
                RTL

rn_getc         MX      %00
                PHB
                PHK
                PLB
                SEP     #$20
                MX      %10
                INC     rn_bytes
                REP     #$20
                MX      %00
                BNE     @rg_byte
                DEC     rn_pages
                BNE     @rg_byte
                LDA     #RN_AGAIN
                JSR     arc4_randrekey
@rg_byte        JSR     arc4_randbyte
                PLB
                SEC
                RTL

; rn_putc - what is written goes into the next key.
rn_putc         MX      %00
                PHB
                PHK
                PLB
                SEP     #$20
                MX      %10
                JSR     _Rn_Stir
                REP     #$20
                MX      %00
                PLB
                SEC
                RTL

rn_ioctl        MX      %00
                LDA     #ENOTTY
                CLC
                RTL

rn_select       MX      %00
                LDA     #POLLIN+POLLOUT
                SEC
                RTL

;==============================================================================
; The vtable: nine 3-byte slots (include/chardev.s); mod_init patches the banks.
;==============================================================================
rn_ops          DFB     <rn_open,>rn_open,^rn_open
                DFB     <rn_ok,>rn_ok,^rn_ok            ; d_close
                DFB     <rn_getc,>rn_getc,^rn_getc
                DFB     <rn_putc,>rn_putc,^rn_putc
                DFB     <rn_ioctl,>rn_ioctl,^rn_ioctl
                DFB     <rn_select,>rn_select,^rn_select
                DFB     0,0,0                   ; d_read: none
                DFB     0,0,0                   ; d_write: none
                DFB     0,0,0                   ; d_stop: nothing in flight
random_name     ASC     'random',00

regok_msg       ASC     '/dev/random ready',00
regfail_msg     ASC     'chardev registration failed',00

; This module's own data.  MODBANK-OK marks a cell that is reached only between
; a PHK/PLB and its PLB.
rn_kbank        DS      2       ; MODBANK-OK.  the kernel's bank
rn_val          DS      2       ; MODBANK-OK.  _Rn_Sample's answer
rn_ctrl         DS      2       ; MODBANK-OK.  the GLU as it was
rn_addr         DS      2       ; MODBANK-OK
rn_at           DS      2       ; MODBANK-OK.  where in the key the next byte goes
rn_when         DS      2       ; MODBANK-OK.  arc4_nextreseed, as the last one
rn_pages        DS      2       ; MODBANK-OK.  arc4_numruns: 256-byte pages left
rn_bytes        DS      2       ; MODBANK-OK.    and bytes into this one
arc4_i          DS      2       ; MODBANK-OK
arc4_j          DS      2       ; MODBANK-OK
arc4_sbox       DS      256     ; MODBANK-OK
rn_key          DS      256     ; MODBANK-OK

random_end      EQU     *

                ERR     random_hdr-MODP_ORG
                ERR     random_end-MODP_ORG+random_bss/MODP_LIMIT
