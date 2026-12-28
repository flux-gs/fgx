;==============================================================================
; SPDX-License-Identifier: BSD-2-Clause
; SPDX-FileCopyrightText: Copyright (c) 2026 flux and the FGX contributors
; FGX-Provenance: none.  Original FGX code.
;
; cardmcu.mod - /dev/crypto, encryption by the A2FPGA card's microcontroller, and
; /dev/joy0 and joy1, the game controllers on its USB port.
;
; cardmcu.c decides everything; here are the device's entries, the card's
; registers, and what C has no words for.  On a machine without the card, or with
; firmware that has no mailbox, the module loads and registers nothing.
;
; THE MAILBOX is two registers: bytes of a request go into $C0B1 and those of
; its answer come out of it, and $C0B5 says how it stands and takes commands.  No
; interrupt touches it, and cardmcu.c's cm_lock lets one request have it at a
; time, however long that one sleeps.
;
; MODBANK-C-OK: the C, and the routines here that it calls, read globals and
; runtime scratch through DBR, which is this bank: the C is entered only through
; MOD_KC_ENTER.  At module level because the accesses are in fcc's output.
;==============================================================================

                MX      %11
                PUT     modplace.s
                ORG     MODP_ORG

                PUT     ../../../include/config.s
                PUT     ../../../include/macros.s       ; FGX2_MODE/EXPORT/RELOC
                PUT     ../../../include/devnodes.s     ; DEVNODE_CRYPTO, DEVNODE_JOY0
                PUT     ../../../include/errno.s
                PUT     ../../../include/chardev.s      ; CDF_*, COPS_*
                PUT     ../../../include/kernel.s       ; FGX_DP_KERNELC
                PUT     ../../../include/dpmap.s        ; kc_sys.s's cells
                PUT     ../../../include/modules.s      ; SYS_*, KSVC_*
                PUT     ../../../include/kernelc.s      ; MOD_KC_ENTER/LEAVE
                PUT     kernel_exports.s

                MX      %00

; The card, 8-bit, long: our data bank is ours.
CM_DATA         EQU     $E0C0B1
CM_STATUS       EQU     $E0C0B5         ; bit 7: a byte of the answer is there
CM_HERE         EQU     $40             ; the far end says it is there
CARD_INDEXLO    EQU     $E0C0B7         ; its register file
CARD_INDEXHI    EQU     $E0C0BC
CARD_REG        EQU     $E0C0BD
CARD_FEATURES   EQU     $0011
CARD_MAILBOX    EQU     $20             ; a bit there
CRC_POLY        EQU     $A001           ; $8005, low bit first

cardmcu_bss     EQU     0

cardmcu_hdr     ASC     'FGXM'                          ; +0  magic
                DFB     <MODP_ORG                       ; +4  load lo
                DFB     >MODP_ORG                       ; +5  load mid
                DFB     ^MODP_ORG                       ; +6  load hi
                DFB     $02                             ; +7  header format version
                DA      mod_init-$050000                ; +8  entry offset
                DA      cardmcu_end-cardmcu_text        ; +10 text bytes
                DA      cardmcu_bss                     ; +12 bss bytes
                DA      cardmcu_vtdir-cardmcu_text      ; +14 vtdir offset
cardmcu_modname ASC     'cardmcu'                       ; +16 module name
                DS      16-*+cardmcu_modname            ;     NUL-pad to 16 bytes
                DA      $0000                           ; +32 module version
                DA      KERN_BUILD_ID                   ; +34 kernel build identity
                DS      4                               ; +36 reserved

cardmcu_text    EQU     *

cardmcu_vtdir   ASC     'VTDR'
                DA      $0000                           ; VT_END

                PUT     ../common/kc_sys.s
                PUT     ../common/kc_bzero.s

;==============================================================================
; mod_init - MX %00, DBR = kernel bank.
;
; _kCardC0B0 is not 0 while a2fcon.mod has the card, and its registers open.
; The console writes the register file's index before each use, and not at
; interrupt time, so there is nothing to put back.
;==============================================================================
mod_init        MX      %00
                LDA     _kCardC0B0
                BEQ     @mi_none
                SEP     #$20
                MX      %10
                PHP
                SEI                             ; keep both reads on the same index
                LDA     #<CARD_FEATURES
                STAL    CARD_INDEXLO
                LDA     #>CARD_FEATURES
                STAL    CARD_INDEXHI
                LDAL    CARD_REG                ; prime, then rewind within page zero
                LDA     #<CARD_FEATURES
                STAL    CARD_INDEXLO
                LDAL    CARD_REG
                PLP
                MX      %10
                AND     #CARD_MAILBOX
                REP     #$20
                MX      %00
                BNE     @mi_card
@mi_none        SEC
                RTL

@mi_card        PHB
                SEP     #$30
                MX      %11
                LDA     1,S                     ; the kernel's bank
                PHK
                PLB                             ; DBR = our bank
                STA     cm_kbank
                PHK
                PLA
                LDX     #2
@mi_spL         STA:    cr_ops,X
                INX
                INX
                INX
                CPX     #18                     ; 6 filled slots x 3 B
                BCC     @mi_spL
                LDX     #2
@mi_jop         STA:    joy_ops,X
                INX
                INX
                INX
                CPX     #21                     ; 7 of them
                BCC     @mi_jop
                REP     #$30
                MX      %00
                LDX     #0                      ; the check's table
@mi_crc         TXA
                LDY     #8
@mi_bit         LSR
                BCC     @mi_even
                EOR     #CRC_POLY
@mi_even        DEY
                BNE     @mi_bit
                SEP     #$20
                MX      %10
                STA     |cm_crclo,X
                XBA
                STA     |cm_crchi,X
                REP     #$20
                MX      %00
                INX
                CPX     #256
                BCC     @mi_crc

                MOD_KC_ENTER
                PHK
                PEA     @mi_up-1
                JMP     cm_attach
@mi_up          ANOP
                MOD_KC_LEAVE
                LDA     #cr_name
                LDX     #cr_ops
                LDY     #{{CDF_FIXED+{DEVNODE_CRYPTO*4}}*256}+0
                JSL     MOD_REGISTERCHARDEV
                BCC     @mi_full
                LDA     #joy0_name
                LDX     #joy_ops
                LDY     #{{CDF_RECORD+CDF_FIXED+{DEVNODE_JOY0*4}}*256}+0
                JSL     MOD_REGISTERCHARDEV
                BCC     @mi_full
                LDA     #joy1_name
                LDX     #joy_ops
                LDY     #{{CDF_RECORD+CDF_FIXED+{DEVNODE_JOY1*4}}*256}+1
                JSL     MOD_REGISTERCHARDEV
@mi_full        LDX     #regfail_msg
                BCC     @mi_log
                LDX     #regok_msg
                SEP     #$20                    ; is the far end there?
                MX      %10
                LDAL    CM_STATUS               ; prime status only, never the response FIFO
                LDAL    CM_STATUS
                AND     #CM_HERE
                REP     #$20
                MX      %00
                BNE     @mi_log
                LDX     #away_msg
@mi_log         JSL     SYS_MODLOG
                PLB
                SEC
                RTL

;==============================================================================
; CharDev_Ops.  DBR = the kernel's bank on entry; each RTLs.
;==============================================================================
cr_ok           SEC
                RTL

cr_eio          MX      %00                     ; cryptoread, cryptowrite
                LDA     #EIO
                CLC
                RTL

cr_select       MX      %00
                LDA     #POLLIN+POLLOUT
                SEC
                RTL

; _Sys_Ioctl* are one set for the machine: taken here, before any sleep.
cr_ioctl        MX      %00
                LDA     _Sys_IoctlArgBank
                AND     #$00FF
                TAX
                LDY     _Sys_IoctlArgLo
                LDA     _Sys_IoctlCmd
                PHA
                MOD_KC_ENTER
                PHX                             ; data
                PHY
                LDA     8,S                     ; cmd: over 4 of data and the
                PHA                             ;   bracket's 3
                PHK
                PEA     @ic_back-1
                JMP     cm_ioctl
@ic_back        TAX
                PLA
                PLA
                PLA
                MOD_KC_LEAVE
                PLA
                TXA
                BNE     @ic_err
                SEC
                RTL
@ic_err         CLC
                RTL

;==============================================================================
; The game controllers' CharDev_Ops.  Y = the unit; the C answers with an errno.
;==============================================================================
jo_open         MX      %00
                MOD_KC_ENTER
                PHY
                PHK
                PEA     @op_back-1
                JMP     joy_open
@op_back        PLY
                BRA     jo_done

jo_close        MX      %00
                MOD_KC_ENTER
                PHY
                PHK
                PEA     @cl_back-1
                JMP     joy_close
@cl_back        PLY
jo_done         TAX
                MOD_KC_LEAVE
jo_errno        TXA
                BNE     @je_err
                SEC
                RTL
@je_err         CLC
                RTL

jo_enodev       MX      %00                     ; nowrite, and no read by bytes
                LDA     #ENODEV
                CLC
                RTL

; d_read: 9,S the uio's offset and 11,S its bank, as klog.mod's klog_dread has them.
jo_read         MX      %00
                LDA     11,S
                AND     #$00FF
                TAX
                LDA     9,S
                PHA
                MOD_KC_ENTER
                PHX                             ; uio
                LDA     6,S                     ;   its offset: over 2 and the
                PHA                             ;   bracket's 3
                PHY                             ; unit
                PHK
                PEA     @rd_back-1
                JMP     joy_read
@rd_back        TAX
                PLA
                PLA
                PLA
                MOD_KC_LEAVE
                PLA
                BRA     jo_errno

jo_ioctl        MX      %00
                PHY                             ; unit
                LDA     _Sys_IoctlCmd
                PHA
                LDA     _Sys_IoctlArgBank
                AND     #$00FF
                TAX
                LDY     _Sys_IoctlArgLo
                MOD_KC_ENTER
                PHX                             ; data
                PHY
                LDA     8,S                     ; cmd: over 4 of data and the
                PHA                             ;   bracket's 3
                LDA     12,S                    ; unit: over 2 more, and cmd's 2
                PHA
                PHK
                PEA     @jc_back-1
                JMP     joy_ioctl
@jc_back        TAX
                PLA
                PLA
                PLA
                PLA
                MOD_KC_LEAVE
                PLA
                PLA
                BRA     jo_errno

;==============================================================================
; For cardmcu.c: fcc's pile call, so arguments from 4,S and an RTL.  D is kernel
; C's page and DBR ours.  A, X and Y are the callee's to use.
;==============================================================================

; int cm_stat()
cm_stat         MX      %00
                SEP     #$20
                MX      %10
                LDAL    CM_STATUS               ; prime status only, never the response FIFO
                LDAL    CM_STATUS
                REP     #$20
                MX      %00
                AND     #$00FF
                RTL

; int cm_getc() - one byte of the answer, if there is one
cm_getc         MX      %00
                SEP     #$20
                MX      %10
                LDAL    CM_DATA
                REP     #$20
                MX      %00
                AND     #$00FF
                RTL

; void cm_cmd(v)
cm_cmd          MX      %00
                LDA     4,S
                SEP     #$20
                MX      %10
                STAL    CM_STATUS
                REP     #$20
                MX      %00
                RTL

; void cm_out(n) - cm_buf[0] to [n-1], n not 0, and their check, which is left
; in cm_crc for the answer's to go on from.
;
; This loop and cm_in's are where the time goes, some 13 us a byte here and 16
; there at 2.8 MHz.  The index registers are 8 bits wide, so that the check's
; high half can live in B.
CM_PTR          EQU     _fcc_fpr0       ; where in cm_buf, to a page
CM_LO           EQU     _fcc_fpr1       ; the check's low half
CM_PAGES        EQU     _fcc_fpr1+2     ; pages of cm_buf to go

cm_out          MX      %00
                LDA     4,S                     ; Y runs up to a page's end, so the
                DEC                             ;   short page is the first
                XBA
                AND     #$00FF
                INC
                STA     CM_PAGES
                LDA     4,S
                EOR     #$FFFF
                INC
                AND     #$00FF
                TAY                             ; Y = -n, and cm_buf[0] there
                EOR     #$FFFF
                SEC
                ADC     #cm_buf
                STA     CM_PTR
                LDA     #$FFFF                  ; and B, the high half, $FF too
                STA     CM_LO
                SEP     #$30
                MX      %11
@ot_byte        LDA     (CM_PTR),Y
                STAL    CM_DATA
                EOR     CM_LO
                TAX
                XBA
                EOR     |cm_crclo,X
                STA     CM_LO
                LDA     |cm_crchi,X
                XBA
                INY
                BNE     @ot_byte
                INC     CM_PTR+1
                DEC     CM_PAGES
                BNE     @ot_byte
                LDA     CM_LO
                STA     cm_crc
                STAL    CM_DATA
                XBA
                STA     cm_crc+1
                STAL    CM_DATA
                REP     #$30
                MX      %00
                RTL

; int cm_in() - the answer into cm_buf, 2,048 bytes of it at most, and cm_crc on
; over it.
cm_in           MX      %00
                LDA     #cm_buf
                STA     CM_PTR
                LDA     cm_crc
                STA     CM_LO
                SEP     #$30
                MX      %11
                LDA     #8
                STA     CM_PAGES
                LDY     #0
                LDA     cm_crc+1
                XBA
@in_byte        LDAL    CM_STATUS
                BPL     @in_end
                LDAL    CM_DATA
                STA     (CM_PTR),Y
                EOR     CM_LO
                TAX
                XBA
                EOR     |cm_crclo,X
                STA     CM_LO
                LDA     |cm_crchi,X
                XBA
                INY
                BNE     @in_byte
                INC     CM_PTR+1
                DEC     CM_PAGES
                BNE     @in_byte
@in_end         LDA     CM_LO
                STA     cm_crc
                XBA
                STA     cm_crc+1
                REP     #$30
                MX      %00
                TYA                             ; what is in the last page, and
                CLC                             ;   the pages before it
                ADC     CM_PTR
                SEC
                SBC     #cm_buf
                RTL

; void cm_copy(to, from, n) - n may be 0.  The banks go into the instruction:
; nothing sleeps between, and no interrupt comes here.
cm_copy         MX      %00
                LDA     12,S
                BEQ     @cp_none
                SEP     #$20
                MX      %10
                LDA     6,S
                STA     cm_mvn+1
                LDA     10,S
                STA     cm_mvn+2
                REP     #$20
                MX      %00
                LDA     4,S
                TAY
                LDA     8,S
                TAX
                LDA     12,S
                DEC
                PHB
                JSR     cm_mvn
                PLB
@cp_none        RTL
cm_mvn          MVN     $00,$00
                RTS

; long cm_now() - the clock's ticks.
cm_now          MX      %00
                LDX     #KSVC_TICKS
                JSL     SYS_KCALL               ; -> A = low word, X = high
                STX     _fcc_long_hi
                RTL

; void cm_yield() - let the terminals' and the network's deferred work be done, and
; whoever else is ready run.  Both may go through kernel C on this page, as
; any function that C calls may.
cm_yield        MX      %00
                PHB
                SEP     #$20
                MX      %10
                LDA     cm_kbank
                PHA
                PLB
                REP     #$20
                MX      %00
                LDA     #1
                STA     _kYieldReq
                PLB
                ENTERK
                JSL     SYS_LDYIELD
                LEAVEK
                RTL

; int jo_find() - where mouse.mod keeps what the controllers do, into jo_pads.  0 if
; it is not loaded.
jo_find         MX      %00
                ENTERK
                LDA     #VT_MOUSE
                LDX     #KSVC_FINDVTABLE
                JSL     SYS_KCALL               ; C=1 + A = its offset, X.lo = bank
                LEAVEK
                BCS     @jf_have
                LDA     #0
                RTL
@jf_have        TAY
                SEP     #$20
                MX      %10
                TXA
                STA     jo_pads+2
                PHB
                PHA
                PLB                             ; DBR = mouse.mod's bank
                REP     #$20
                MX      %00
                LDA     |MSOPS_PADS,Y
                PLB
                STA     jo_pads
                LDA     #1
                RTL

; void jo_look(unit) - its events and its presses into jo_st, and the presses start again.
; mouse.mod writes them at interrupt time.
jo_look         MX      %00
                LDA     4,S
                XBA                             ; * MSP_SIZE
                LSR
                LSR
                LSR
                CLC
                ADC     jo_pads
                TAX
                SEP     #$20
                MX      %10
                PHK
                PLA
                STA     cm_mvn+1
                LDA     jo_pads+2
                STA     cm_mvn+2
                REP     #$20
                MX      %00
                PHX
                LDY     #jo_st
                LDA     #MSP_PRESSED+1          ; MSP_STICKS to MSP_PRESSED
                PHB
                SEI
                JSR     cm_mvn                  ; DBR = our bank
                SEP     #$20
                MX      %10
                LDA     jo_pads+2
                PHA
                PLB
                REP     #$20
                MX      %00
                LDA     2,S
                TAX
                STZ     |MSP_PRESSED,X
                CLI
                PLB
                PLX
                RTL

; int jo_uiomove(cp, n, uio) - uiomove in vfs.mod, 4.3BSD-Reno's kern_subr.c.
jo_uiomove      MX      %00
                ENTERK
                LDA     #VT_VFSCORE
                LDX     #KSVC_FINDVTABLE
                JSL     SYS_KCALL
                LEAVEK
                BCS     @ju_have
                LDA     #ENXIO                  ; no vfs.mod: nothing moves bytes
                RTL
@ju_have        CLC
                ADC     #VFSCORE_Uiomove
                TAY
                PHB
                SEP     #$20
                MX      %10
                TXA
                PHA
                PLB                             ; DBR = vfs.mod's bank
                REP     #$20
                MX      %00
                LDA     |$0000,Y                ; uiomove's offset there
                TAY
                LDA     13,S                    ; the ten bytes of arguments again: each
                PHA                             ;   push brings the next one here
                LDA     13,S
                PHA
                LDA     13,S
                PHA
                LDA     13,S
                PHA
                LDA     13,S
                PHA
                PHK
                PEA     @ju_back-1
                PHB
                DEY
                PHY
                RTL                             ; to uiomove
@ju_back        TAY
                TSC
                CLC
                ADC     #10
                TCS
                PLB
                TYA
                RTL

;==============================================================================
; The vtables: nine 3-byte slots (include/chardev.s); mod_init patches the banks.
;==============================================================================
cr_ops          DFB     <cr_ok,>cr_ok,^cr_ok            ; d_open
                DFB     <cr_ok,>cr_ok,^cr_ok            ; d_close
                DFB     <cr_eio,>cr_eio,^cr_eio
                DFB     <cr_eio,>cr_eio,^cr_eio
                DFB     <cr_ioctl,>cr_ioctl,^cr_ioctl
                DFB     <cr_select,>cr_select,^cr_select
                DFB     0,0,0                   ; d_read: none
                DFB     0,0,0                   ; d_write: none
                DFB     0,0,0                   ; d_stop: nothing in flight
joy_ops         DFB     <jo_open,>jo_open,^jo_open
                DFB     <jo_close,>jo_close,^jo_close
                DFB     <jo_enodev,>jo_enodev,^jo_enodev
                DFB     <jo_enodev,>jo_enodev,^jo_enodev
                DFB     <jo_ioctl,>jo_ioctl,^jo_ioctl
                DFB     <cr_select,>cr_select,^cr_select
                DFB     <jo_read,>jo_read,^jo_read
                DFB     0,0,0                   ; d_write: none
                DFB     0,0,0                   ; d_stop: nothing in flight
cr_name         ASC     'crypto',00
joy0_name       ASC     'joy0',00
joy1_name       ASC     'joy1',00

regok_msg       ASC     '/dev/crypto ready',00
away_msg        ASC     'the microcontroller does not answer',00
regfail_msg     ASC     'chardev registration failed',00

; This module's own data.  MODBANK-OK marks a cell that is reached only between
; a PHK/PLB and its PLB, or from C.
cm_kbank        DS      2       ; MODBANK-OK.  the kernel's bank
jo_pads         DS      4       ; MODBANK-OK.  mouse.mod's MSOPS_PADS, a long pointer
cm_crclo        DS      256     ; MODBANK-OK.  the check's table, by halves
cm_crchi        DS      256     ; MODBANK-OK

;------------------------------------------------------------------------------
; The fcc runtime and the C, which has no &function for _Mod_StampFnPtrs.
;------------------------------------------------------------------------------
_modFnPtrTab    EQU     *
_modFnPtrBytes  EQU     0
                PUT     ../../kernel/far/fcc_dp.s       ; fcc register file (EQU)
                PUT     fcc_rt_mod.s                    ; the helpers it calls
                PUT     ../../kernel/far/fcc_ktrap.s    ; stack/soft-frame traps
                PUT     ../../../toolchain/lib/fcc_runtime_data.s
                PUT     cardmcu_c.s
                PUT     cardmcu_c.data.s

cardmcu_end     EQU     *

                ERR     cardmcu_hdr-MODP_ORG
                ERR     cardmcu_end-MODP_ORG+cardmcu_bss/MODP_LIMIT
