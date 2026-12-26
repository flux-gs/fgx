; SPDX-License-Identifier: BSD-2-Clause
; SPDX-FileCopyrightText: Copyright (c) 2026 flux and the FGX contributors
;
; FGX-Provenance: 2.11BSD kern_synch.c, vm_sched.c
;   Written after usr/sys/sys/kern_synch.c (schedcpu, setpri) and
;   usr/sys/sys/vm_sched.c (loadav), 2.11BSD.  Original work:
;   Copyright (c) 1986 Regents of the University of California.
;   All rights reserved.
;
;==============================================================================
; schedcpu.s - what the scheduler does once a second.  FAR BANK.
;
; 2.11BSD's schedcpu (sys/kern_synch.c:28) and the load average that its
; vmmeter keeps (sys/vm_sched.c).  _Lbolt_Wake calls this from the two places
; that serve what the heartbeat only marks; the wakeup of lbolt, schedcpu's
; first line, is done there.
;==============================================================================

;------------------------------------------------------------------------------
; _Schedcpu - for every process:
;
;       a = (p->p_cpu & 0377) * SCHMAG + p->p_nice;     SCHMAG is 8/10
;       if (a < 0) a = 0;
;       if (a > 255) a = 255;
;       p->p_cpu = a;
;       if (p->p_pri >= PUSER) setpri(p);
;
; Three differences.  The fraction is 13/16, by shifts.  Upstream leaves out a
; process that has slept for more than a second and makes up for it when it
; wakes (updatepri); this goes through all of them, which are 32, and so needs no
; p_slptime.  And a priority below PUSER is upstream's mark of one that sleeps or
; was woken, though nice -20 comes to 30: the mark here is PWAKE itself.
;
; A tick that the heartbeat charges in between is lost, and nothing else.
; Far call: returns by RTL.  MX %00.  Clobbers A, X, Y.
;------------------------------------------------------------------------------
_Schedcpu       ENT
                MX      %00
                PHB
                PHK
                PLB
                DEC     _kLoadTick              ; vmmeter's `time.tv_sec % 5 == 0'
                BNE     @sc_all                 ;   (vm_sched.c:178)
                LDA     #5
                STA     _kLoadTick
                JSR     _Vm_Loadav
@sc_all         LDX     #FGX_TASK_TBL_OFF
@sc_loop        ANOP
_cfp1157        LDAL    TCB_Status,X
                BEQ     @sc_next                ; TASK_UNUSED
_cfp1158        LDAL    TCB_Priority,X          ; TCB_Nice is the high byte
                XBA
                AND     #$00FF
                CMP     #$0080
                BCC     @sc_nice
                ORA     #$FF00
@sc_nice        STA     _scNice
_cfp1159        LDAL    TCB_Cpu,X
                LSR
                LSR
                LSR
                STA     _scPart                 ; an eighth
                LSR                             ;   and a sixteenth of it go
                CLC
                ADC     _scPart
                EOR     #$FFFF
                SEC
_cfp1160        ADCL    TCB_Cpu,X
                CLC
                ADC     _scNice
                BPL     @sc_low
                LDA     #0
@sc_low         CMP     #256
                BCC     @sc_high
                LDA     #255
@sc_high        ANOP
_cfp1161        STAL    TCB_Cpu,X
                LSR                             ; setpri (_SetPri, sched.s)
                LSR
                LSR
                LSR
                CLC
                ADC     _scNice
                CLC
                ADC     #PUSER
                TAY
                PHP
                SEI                             ; a wakeup may come from an
_cfp1162        LDAL    TCB_Priority,X          ;   interrupt
                AND     #$00FF
                CMP     #PWAKE
                BEQ     @sc_woken
                TYA
                SEP     #$20
                MX      %10
_cfp1163        STAL    TCB_Priority,X
                REP     #$20
                MX      %00
@sc_woken       PLP
@sc_next        TXA
                CLC
                ADC     #TCB_SIZE
                TAX
                CPX     #FGX_TASK_TBL_OFF+{NPROC*TCB_SIZE}
                BCC     @sc_loop
                PLB
                RTL

_scNice         DS      2
_scPart         DS      2
_kLoadTick      DW      5               ; seconds until the next _Vm_Loadav

;=============================================================================
; _Vm_Loadav - 2.11BSD's load average, every five seconds: vmtotal()'s nrun
; and loadav() (sys/vm_sched.c:191, :346).  Upstream's arithmetic is
;
;       avg[i] = (cexp[i] * (avg[i]-(n<<8)) + (((long)n)<<16)) >> 8;
;
; with avg and cexp scaled by 256.  Multiplied out, the numerator is
; cexp*avg + 256*n*(256-cexp), and the second term is a multiple of 256, so
; the shift gives exactly
;
;       avg[i] = ((cexp[i] * avg[i]) >> 8) + (256-cexp[i]) * n
;
; which is what this computes: one 8x16 multiply and no signed arithmetic.
; nrun is the READY and RUNNING tasks.  Upstream also counts a sleep that is
; not interruptible (`!(p->p_flag & P_SINTR)'); FGX records no such flag, so
; a task blocked in the disk path is not counted.
; In: MX %00, DBR = this bank.  Clobbers A, X, Y.
;=============================================================================
_Vm_Loadav      MX      %00
                STZ     _lvN
                LDX     #FGX_TASK_TBL_OFF
                LDY     #NPROC
@lv_cnt         ANOP
_cfp1154        LDAL    TCB_Status,X
                AND     #$00FF
                CMP     #TASK_READY
                BEQ     @lv_run
                CMP     #TASK_RUNNING
                BNE     @lv_next
@lv_run         INC     _lvN
@lv_next        TXA
                CLC
                ADC     #TCB_SIZE
                TAX
                DEY
                BNE     @lv_cnt
                LDX     #0                      ; i*2
@lv_avg         STZ     _lvAcc                  ; acc = 0 (32 bits)
                STZ     _lvAcc+2
_cfp1155        LDAL    _avenrun,X              ; m = avg[i] (32 bits)
                STA     _lvM
                STZ     _lvM+2
                LDA     _lvCexp,X
                STA     _lvC
@lv_mul         LSR     _lvC                    ; next bit of cexp
                BCC     @lv_shift
                LDA     _lvAcc
                CLC
                ADC     _lvM
                STA     _lvAcc
                LDA     _lvAcc+2
                ADC     _lvM+2
                STA     _lvAcc+2
@lv_shift       ASL     _lvM
                ROL     _lvM+2
                LDA     _lvC
                BNE     @lv_mul
                LDA     #256                    ; (256-cexp) * n
                SEC
                SBC     _lvCexp,X
                TAY
                LDA     _lvAcc+1                ; bytes 1-2: acc >> 8
@lv_addn        CPY     #0
                BEQ     @lv_store
                CLC
                ADC     _lvN
                DEY
                BRA     @lv_addn
@lv_store       ANOP
_cfp1156        STAL    _avenrun,X
                INX
                INX
                CPX     #6
                BCC     @lv_avg
                RTS

_lvCexp         DW      235,251,254             ; 256*exp(-1/12), -1/60, -1/180:
                                                ;   upstream's 0353, 0373, 0376

_lvN            DS      2               ; nrun,
_lvC            DS      2               ;   cexp's remaining bits,
_lvM            DS      4               ;   the shifted multiplicand,
_lvAcc          DS      4               ;   and the product
