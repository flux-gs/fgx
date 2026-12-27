; SPDX-License-Identifier: BSD-2-Clause
; SPDX-FileCopyrightText: Copyright (c) 2026 flux and the FGX contributors
; FGX-Provenance: none.  Original FGX code.
;==============================================================================
; conmouse.s - conmouse.mod: the console's mouse, conmouse(4).
;
; conmouse.c is what it does.  This is its entry, which mouse.mod calls at the drain
; while no program has /dev/mouse open, and the C's way to mouse.mod's events, to
; the console in the far bank (console_mark.s), to a terminal's input, and to the
; A2FPGA card's pointer.
;
; IT RUNS AT THE KERNEL'S SAFE POINTS ONLY, where no task is inside the console, and in
; an open of /dev/mouse.  It never sleeps.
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
                PUT     ../../../include/errno.s
                PUT     ../../../include/kernel.s       ; FGX_DP_KERNELC, TTY_SIZE
                PUT     ../../../include/dpmap.s        ; kc_sys.s's cells
                PUT     ../../../include/modules.s      ; SYS_*, KSVC_*, MSOPS_*
                PUT     ../../../include/kernelc.s      ; MOD_KC_ENTER/LEAVE
                PUT     ../../../include/kfar.s         ; KFAR_CON_MARK
                PUT     ../../../include/a2fpga.s
                PUT     kernel_exports.s

                MX      %00

KEYMODREG       EQU     $E0C025         ; bit 6: Option is down
FE_ID           EQU     0               ; struct firm_event (machine/vuid_event.h)
FE_VALUE        EQU     4
FE_SIZE         EQU     14

conmouse_bss    EQU     0

conmouse_hdr    ASC     'FGXM'                          ; +0  magic
                DFB     <MODP_ORG                       ; +4  load lo
                DFB     >MODP_ORG                       ; +5  load mid
                DFB     ^MODP_ORG                       ; +6  load hi
                DFB     $02                             ; +7  header format version
                DA      mod_init-$050000                ; +8  entry offset
                DA      conmouse_end-conmouse_text      ; +10 text bytes
                DA      conmouse_bss                    ; +12 bss bytes
                DA      conmouse_vtdir-conmouse_text    ; +14 vtdir offset
conmouse_modname ASC    'conmouse'                      ; +16 module name
                DS      16-*+conmouse_modname           ;     NUL-pad to 16 bytes
                DA      $0000                           ; +32 module version
                DA      KERN_BUILD_ID                   ; +34 kernel build identity
                DS      4                               ; +36 reserved

conmouse_text   EQU     *

conmouse_vtdir  ASC     'VTDR'
                DA      $0000                           ; VT_END

                PUT     ../common/kc_sys.s
                PUT     ../common/kc_bzero.s

;==============================================================================
; mod_init - MX %00, DBR = kernel bank.  The entry's address goes into mouse.mod
; before it is told that there is one.
;==============================================================================
mod_init        MX      %00
                PHB
                SEP     #$20
                MX      %10
                LDA     1,S                     ; the kernel's bank
                PHK
                PLB                             ; DBR = our bank
                STA     cn_kbank
                INC                             ; the far bank
                STA     |cn_j1+3
                STA     |cn_j2+3
                STA     |cn_j3+3
                REP     #$20
                MX      %00
                LDA     #VT_MOUSE
                LDX     #KSVC_FINDVTABLE
                JSL     SYS_KCALL               ; C=1 + A = its offset, X.lo = bank
                BCS     @mi_found
                LDX     #nomouse_msg
                BRA     @mi_log
@mi_found       TAY
                TXA
                SEP     #$20
                MX      %10
                STA     cn_mbank
                PHA
                PLB                             ; DBR = mouse.mod's bank
                REP     #$20
                MX      %00
                LDA     |MSOPS_QUEUE,Y
                PHA
                LDA     |MSOPS_GET,Y
                PHA
                LDA     |MSOPS_PUT,Y
                PHA
                LDA     |MSOPS_DUE,Y
                PHA
                PHK
                PLB
                PLA
                STA     cn_odue
                PLA
                STA     cn_oput
                PLA
                STA     cn_oget
                PLA
                STA     cn_oqueue
                SEP     #$20
                MX      %10
                LDA     cn_mbank
                PHA
                PLB
                PHK                             ; our bank, under it
                REP     #$20
                MX      %00
                LDX     |MSOPS_ENTRY,Y
                LDA     #cn_entry
                STA     |0,X
                SEP     #$20
                MX      %10
                PLA
                STA     |2,X
                REP     #$20
                MX      %00
                LDX     |MSOPS_HAS,Y
                LDA     #1
                STA     |0,X
                PHK
                PLB
                LDX     #ok_msg
@mi_log         JSL     SYS_MODLOG
                PLB
                SEC
                RTL

;------------------------------------------------------------------------------
; cn_entry - A = 0 or 1, cm_work's argument.  Any D and DBR, which are kept.
;------------------------------------------------------------------------------
cn_entry        MX      %00
                TAX
                MOD_KC_ENTER
                PHX
                PHK
                PEA     @en_back-1
                JMP     cm_work
@en_back        PLA
                MOD_KC_LEAVE
                RTL

;==============================================================================
; For conmouse.c: fcc's pile call, so arguments from 4,S and an RTL.  D is kernel
; C's page and DBR ours.  A, X and Y are the callee's to use.
;==============================================================================

; int cn_next() - the oldest event, into cn_id and cn_val: 0 if there is none
cn_next         MX      %00
                LDY     cn_oget
                LDX     cn_oput
                LDA     cn_oqueue
                PHA
                PHB
                JSR     _Cn_MBank
                LDA     |0,Y
                CMP     |0,X
                BEQ     @nx_none
                CLC
                ADC     2,S
                TAX
                LDA     |FE_VALUE,X
                PHA
                LDA     |FE_ID,X
                PHA
                LDA     |0,Y
                CLC
                ADC     #FE_SIZE
                CMP     #MSOPS_QBYTES
                BCC     @nx_put
                LDA     #0
@nx_put         STA     |0,Y
                PLX
                PLA
                PLB
                STX     cn_id
                STA     cn_val
                PLA
                LDA     #1
                RTL
@nx_none        PLB
                PLA
                LDA     #0
                RTL

; void cn_due(n) - be called in so many ticks; 0, not
cn_due          MX      %00
                LDA     4,S
                LDX     cn_odue
                PHB
                PHA
                JSR     _Cn_MBank
                PLA
                STA     |0,X
                PLB
                RTL

; _Cn_MBank - DBR = mouse.mod's bank.  From ours; clobbers A.
_Cn_MBank       MX      %00
                SEP     #$20
                MX      %10
                LDA     cn_mbank
                PHA
                PLB
                REP     #$20
                MX      %00
                RTS

; _Cn_KBank - DBR = the kernel's.  From ours; clobbers A.
_Cn_KBank       MX      %00
                SEP     #$20
                MX      %10
                LDA     cn_kbank
                PHA
                PLB
                REP     #$20
                MX      %00
                RTS

; int cn_busy() - a program has the screen, or it is blank
cn_busy         MX      %00
                PHB
                JSR     _Cn_KBank
                LDA     _screenOwner
                ORA     _kScrBlank
                TAX
                PLB
                TXA
                RTL

; int cn_vc(), int cn_focus() - the console on the screen; the one that is typed into
cn_vc           MX      %00
                PHB
                JSR     _Cn_KBank
                LDX     _kVcActive
                PLB
                TXA
                AND     #$00FF
                RTL
cn_focus        MX      %00
                PHB
                JSR     _Cn_KBank
                LDX     _kVcFocus
                PLB
                TXA
                AND     #$00FF
                RTL

; unsigned cn_ticks()
cn_ticks        MX      %00
                PHB
                JSR     _Cn_KBank
                LDX     _kSystemTicks
                PLB
                TXA
                RTL

; int cn_option() - the Option key is down
cn_option       MX      %00
                SEP     #$20
                MX      %10
                LDAL    KEYMODREG
                REP     #$20
                MX      %00
                AND     #$0040
                RTL

; void cn_mark(from, to, pointer), int cn_cell(c), void cn_size() - the console's
; (include/kfar.s, slots 98 to 100), on the task's own kernel page.
cn_mark         MX      %00
                ENTERK
                LDA     10,S
                TAY
                LDA     8,S
                TAX
                LDA     6,S
cn_j1           JSL     KFAR_CON_MARK           ; the bank bytes are mod_init's
                LEAVEK
                RTL
cn_cell         MX      %00
                ENTERK
                LDA     6,S
cn_j2           JSL     KFAR_CON_CELL
                LEAVEK
                RTL
cn_size         MX      %00
                ENTERK
cn_j3           JSL     KFAR_CON_SIZE
                LEAVEK
                STA     cn_cols
                STX     cn_rows
                STY     cn_how
                RTL

; int cn_type(vc, c) - c as if it were typed on that console: 1 taken, 0 there is no
; room yet, -1 there is no such line.  Interrupts off, for a key does the same.
cn_type         MX      %00
                LDA     4,S
                AND     #$0003
                ASL
                TAX
                LDA     cn_lines,X
                PHA
                LDA     8,S                     ; c, over the word just pushed
                TAY
                PLX
                ENTERK
                PHP
                SEI
                TXA
                LDX     #KSVC_TTYPTCINPUT
                JSL     SYS_KCALL
                PLP
                LEAVEK
                RTL
cn_lines        DA      0,TTY_SIZE*3,TTY_SIZE*4,TTY_SIZE*6 ; MODBANK-OK.  ttyv.s has why

; void cn_regs(at, n) - the first n bytes of cn_buf into the card's register file.  An
; interrupt may write its index too.
cn_regs         MX      %00
                PHP
                SEI
                LDA     7,S                     ; n
                TAY
                LDA     5,S                     ; at
                SEP     #$20
                MX      %10
                STAL    A2F_IDXLO
                XBA
                STAL    A2F_IDXHI
                LDX     #0
@rg_byte        LDA     cn_buf,X
                STAL    A2F_DATA
                INX
                DEY
                BNE     @rg_byte
                REP     #$20
                MX      %00
                PLP
                RTL

ok_msg          ASC     'the console has the mouse',00
nomouse_msg     ASC     'mouse.mod is not loaded',00

; This module's own data.  MODBANK-OK marks a cell that is reached only between
; a PHK/PLB and its PLB, or from C.
cn_kbank        DS      2       ; MODBANK-OK.  the kernel's bank
cn_mbank        DS      2       ; MODBANK-OK.  mouse.mod's, and offsets in it
cn_oqueue       DS      2       ; MODBANK-OK
cn_oget         DS      2       ; MODBANK-OK
cn_oput         DS      2       ; MODBANK-OK
cn_odue         DS      2       ; MODBANK-OK

;------------------------------------------------------------------------------
; The fcc runtime and the C, which has no &function for _Mod_StampFnPtrs.
;------------------------------------------------------------------------------
_modFnPtrTab    EQU     *
_modFnPtrBytes  EQU     0
                PUT     ../../kernel/far/fcc_dp.s       ; fcc register file (EQU)
                PUT     fcc_rt_mod.s                    ; the helpers it calls
                PUT     ../../kernel/far/fcc_ktrap.s    ; stack/soft-frame traps
                PUT     ../../../toolchain/lib/fcc_runtime_data.s
                PUT     conmouse_c.s
                PUT     conmouse_c.data.s

conmouse_end    EQU     *

                ERR     conmouse_hdr-MODP_ORG
                ERR     conmouse_end-MODP_ORG+conmouse_bss/MODP_LIMIT
