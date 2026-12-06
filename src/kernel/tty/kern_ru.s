;==============================================================================
; kern_ru.s - a child's processor time, handed to its parent.
;
; The heartbeat charges each tick to the running process's TCB_Utime or
; TCB_Stime (toolbox.s; 2.11BSD kern_clock.c).  What is kept here is what
; 2.11BSD keeps in the u-area and the proc entry beside them
; (usr/sys/sys/kern_exit.c):
;
;   exit():   p->p_ru = u.u_ru; ruadd(&p->p_ru, &u.u_cru);
;   wait4():  rucvt(&ru, &p->p_ru); copyout(...); ruadd(&u.u_cru, &p->p_ru);
;
; A zombie keeps its TCB and its row here until its parent reaps it, so the
; sum exit() makes is made at the reap, from the same two parts.
;
; One row per process, [pid-1], of four longs in ticks: the user and system
; time of the children reaped so far (u.u_cru), then of the child reaped last
; (the p_ru wait4 copies out).
;==============================================================================
RU_ROW          EQU     16
RU_LAST         EQU     8
_kRuChild       DS      NPROC*RU_ROW
_ruT            DS      8               ; the zombie's sum
_ruRow          DS      2               ; the caller's row offset

;==============================================================================
; KTTY_RU_REAP - X = the TCB offset of a zombie the running process is about
; to free.  MX %00.  Preserves X and Y; clobbers A.
;==============================================================================
_KTty_RuReap    MX      %00
                PHB
                PHX
                PHK
                PLB
_ctp087         LDAL    TCB_Utime,X
                STA     _ruT
_ctp088         LDAL    TCB_Utime+2,X
                STA     _ruT+2
_ctp089         LDAL    TCB_Stime,X
                STA     _ruT+4
_ctp090         LDAL    TCB_Stime+2,X
                STA     _ruT+6
                TXA
                SEC
                SBC     #FGX_TASK_TBL_OFF
                LSR
                LSR
                TAX                             ; the zombie's row: 64 B of
                                                ;   TCB to 16 B here
                CLC
                LDA     _ruT
                ADC     _kRuChild,X
                STA     _ruT
                LDA     _ruT+2
                ADC     _kRuChild+2,X
                STA     _ruT+2
                CLC
                LDA     _ruT+4
                ADC     _kRuChild+4,X
                STA     _ruT+4
                LDA     _ruT+6
                ADC     _kRuChild+6,X
                STA     _ruT+6
                STZ     _kRuChild,X             ; the row is the next
                STZ     _kRuChild+2,X           ;   process's to start from
                STZ     _kRuChild+4,X
                STZ     _kRuChild+6,X
_ctp091         LDAL    _kCurPid
                AND     #$00FF
                BEQ     @rr_out                 ; no process is reaping
                DEC
                ASL
                ASL
                ASL
                ASL
                TAX                             ; the parent's row
                CLC
                LDA     _ruT
                STA     _kRuChild+RU_LAST,X
                ADC     _kRuChild,X
                STA     _kRuChild,X
                LDA     _ruT+2
                STA     _kRuChild+RU_LAST+2,X
                ADC     _kRuChild+2,X
                STA     _kRuChild+2,X
                CLC
                LDA     _ruT+4
                STA     _kRuChild+RU_LAST+4,X
                ADC     _kRuChild+4,X
                STA     _kRuChild+4,X
                LDA     _ruT+6
                STA     _kRuChild+RU_LAST+6,X
                ADC     _kRuChild+6,X
                STA     _kRuChild+6,X
@rr_out         PLX
                PLB
                RTL

;==============================================================================
; KTTY_RU_GET - rutime(sel), SYS_RUTIME.  A = which count of the caller's:
;   0 user, 1 system              its own                 (u.u_ru)
;   2 user, 3 system              its reaped children     (u.u_cru)
;   4 user, 5 system              the child reaped last   (wait4's rusage)
; -> C=1, A = the low word and Y the high word, in ticks; C=0, A = EINVAL.
; MX %00.  Clobbers X.
;==============================================================================
_KTty_RuGet     MX      %00
                PHB
                PHK
                PLB
                CMP     #6
                BCS     @rg_bad
                PHA
_ctp092         LDAL    _kCurPid
                AND     #$00FF
                DEC
                ASL
                ASL
                ASL
                ASL
                STA     _ruRow
                PLA
                CMP     #2
                BCS     @rg_tab
                PHA                             ; its own: the TCB's counts,
                LDA     _ruRow                  ;   which the heartbeat is
                ASL                             ;   still adding to
                ASL
                CLC
                ADC     #FGX_TASK_TBL_OFF
                TAX
                PLA
                PHP
                SEI
                BNE     @rg_sys
_ctp093         LDAL    TCB_Utime+2,X
                TAY
_ctp094         LDAL    TCB_Utime,X
                BRA     @rg_own
@rg_sys
_ctp095         LDAL    TCB_Stime+2,X
                TAY
_ctp096         LDAL    TCB_Stime,X
@rg_own         PLP
                BRA     @rg_ok
@rg_tab         DEC
                DEC
                ASL
                ASL                             ; 0, 4: children; 8, 12: last
                CLC
                ADC     _ruRow
                TAX
                LDY     _kRuChild+2,X
                LDA     _kRuChild,X
@rg_ok          PLB
                SEC
                RTL
@rg_bad         LDA     #EINVAL
                PLB
                CLC
                RTL
