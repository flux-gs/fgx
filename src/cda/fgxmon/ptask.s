*==============================================================================
* ptask.s -- the tasks panel: one row per task, as ps(1) would name it.
*
* The TCBs are a kernel-bank array at FGX_TASK_TBL_OFF, NPROC slots of
* TCB_SIZE, pid = slot + 1 (include/kernel.s).  The scheduler entries are a
* heap table, slot = pid - 1, reached through _schedTblPtr in the kernel's own
* direct page at CFG_DP_KKERN (include/dpmap.s, include/kernel.s); the names
* are another, 16 bytes per pid, reached through _procNameTblPtr
* (src/kernel/task.s).  A table not allocated yet prints `not allocated'.
*
* A wait channel is named when it is one of the WCHAN_* constants; a channel
* inside the TCB array is the TCB of a task, and is named as that task.  A task
* asleep on the TCB of a task that is gone or a zombie is a finding: nothing
* will wake it.
*==============================================================================

                ERR     TCB_SIZE-64             ; WchanName divides by 64
TCB_END         EQU     NPROC*TCB_SIZE+FGX_TASK_TBL_OFF
KDP_SCHED       EQU     CFG_DP_KKERN+_schedTblPtr

TASK_COL_PPID   EQU     5
TASK_COL_PGRP   EQU     11
TASK_COL_STATE  EQU     17
TASK_COL_WCHAN  EQU     29
TASK_COL_BANK   EQU     62
TASK_COL_CMD    EQU     67

; TaskFill -- the panel.
TaskFill        MX      %00
                JSR     TaskTables
                JMP     TaskBody

; TaskTables -- SchedPtr, NamePtr and CurPid, read fresh.
TaskTables      MX      %00
                STZ     P0+2                    ; the scheduler table
                LDA     #KDP_SCHED
                STA     P0
                LDA     [P0]
                STA     SchedPtr
                LDY     #2
                LDA     [P0],Y
                AND     #$00FF
                STA     SchedPtr+2
                LDA     KBank                   ; the names, the running pid
                STA     P0+2
                LDA     #_procNameTblPtr
                STA     P0
                LDA     [P0]
                STA     NamePtr
                LDY     #2
                LDA     [P0],Y
                AND     #$00FF
                STA     NamePtr+2
                LDA     #_kCurPid
                STA     P0
                LDA     [P0]
                STA     CurPid
                RTS

; TaskBody -- the header and a row per task.
TaskBody        MX      %00
                JSR     LineNew                 ; the header, on the columns
                LDX     #sHPid
                JSR     PutS
                LDA     #TASK_COL_PPID
                LDX     #sHPpid
                JSR     PadPutS
                LDA     #TASK_COL_PGRP
                LDX     #sHPgrp
                JSR     PadPutS
                LDA     #TASK_COL_STATE
                LDX     #sHState
                JSR     PadPutS
                LDA     #TASK_COL_WCHAN
                LDX     #sHWchan
                JSR     PadPutS
                LDA     #TASK_COL_BANK
                LDX     #sHBank
                JSR     PadPutS
                LDA     #TASK_COL_CMD
                LDX     #sHCmd
                JSR     PadPutS
                JSR     LineInv
                JSR     BodyAdd
                LDA     #1
                STA     TPid
@tf_l           JSR     TaskRow
                INC     TPid
                LDA     TPid
                CMP     #NPROC+1
                BNE     @tf_l
                RTS

; TaskRow -- pid TPid's row, if the slot is in use.
TaskRow         MX      %00
                LDA     TPid
                JSR     TcbPtr
                LDY     #TCB_Status
                LDA     [P0],Y
                BNE     @tr_used
                RTS                             ; TASK_UNUSED
@tr_used        STA     TStat
                LDY     #TCB_ParentID
                LDA     [P0],Y
                STA     TPpid
                LDY     #TCB_DataBank
                LDA     [P0],Y
                AND     #$00FF
                STA     TBank
                STZ     PendFind
                STZ     TOdd
                JSR     LineNew
                LDA     #' '                    ; `*' marks the running task
                LDX     TPid
                CPX     CurPid
                BNE     @tr_mark
                LDA     #'*'
@tr_mark        JSR     PutC
                LDA     TPid
                JSR     PutDec16
                LDA     #TASK_COL_PPID
                JSR     PadTo
                LDA     TPpid
                JSR     PutDec16
                LDA     #TASK_COL_PGRP
                JSR     PadTo
                LDA     TPid
                JSR     SePtr
                BCC     @tr_se
                LDA     #$FFFF                  ; no scheduler table
                STA     TChan
                LDA     #'?'
                JSR     PutC
                BRA     @tr_state
@tr_se          LDY     #SE_PGroup
                LDA     [P1],Y
                JSR     PutDec16
                LDY     #SE_WaitChan
                LDA     [P1],Y
                STA     TChan
@tr_state       LDA     #TASK_COL_STATE
                JSR     PadTo
                LDA     TStat
                CMP     #7
                BCS     @tr_odd
                ASL     A
                TAX
                LDA     StateWords,X
                TAX
                JSR     PutS
                BRA     @tr_wchan
@tr_odd         LDA     #1
                STA     TOdd
                LDA     #'?'
                JSR     PutC
                LDA     #' '
                JSR     PutC
                LDA     #'$'
                JSR     PutC
                LDA     TStat
                JSR     FmtHex4
                LDX     #sSpUnknown
                JSR     PutS
@tr_wchan       LDA     #TASK_COL_WCHAN
                JSR     PadTo
                LDA     TChan
                CMP     #$FFFF
                BNE     @tr_wc1
                LDX     #sNotAlloc
                JSR     PutS
                BRA     @tr_bank
@tr_wc1         CMP     #0
                BNE     @tr_wc2
                LDA     #'-'
                JSR     PutC
                BRA     @tr_bank
@tr_wc2         JSR     WchanName
@tr_bank        LDA     #TASK_COL_BANK
                JSR     PadTo
                LDA     #'$'
                JSR     PutC
                LDA     TBank
                JSR     FmtHex2
                LDA     #TASK_COL_CMD
                JSR     PadTo
                LDA     TPid
                JSR     PutName
                JSR     BodyAdd
                LDA     TOdd
                BEQ     @tr_pend
                JSR     LineNew                 ; a status no task state is
                LDX     #sPidWord
                JSR     PutS
                LDA     TPid
                JSR     PutDec16
                LDX     #sOddStat
                JSR     PutS
                LDA     TStat
                JSR     FmtHex4
                LDX     #sNoState
                JSR     PutS
                JSR     FindLine
@tr_pend        LDA     PendFind
                BEQ     @tr_done
                JSR     LineNew                 ; a sleeper nothing will wake
                LDX     #sPidWord
                JSR     PutS
                LDA     TPid
                JSR     PutDec16
                LDX     #sWaitsOn
                JSR     PutS
                LDA     PendPid
                JSR     PutDec16
                LDX     #sWhichIs
                JSR     PutS
                LDX     PendWhy
                JSR     PutS
                JMP     FindLine
@tr_done        RTS

; TcbPtr -- P0 = the TCB of pid A, in the kernel bank.
TcbPtr          MX      %00
                DEC     A
                ASL     A
                ASL     A
                ASL     A
                ASL     A
                ASL     A
                ASL     A
                CLC
                ADC     #FGX_TASK_TBL_OFF
                STA     P0
                LDA     KBank
                STA     P0+2
                RTS

; SePtr -- P1 = the scheduler entry of pid A; C=1 if there is no table.
SePtr           MX      %00
                DEC     A
                ASL     A
                ASL     A
                ASL     A
                ASL     A
                ASL     A                       ; *SE_SIZE (32)
                STA     T3
                LDA     SchedPtr
                ORA     SchedPtr+2
                BNE     @se_ok
                SEC
                RTS
@se_ok          LDA     SchedPtr
                CLC
                ADC     T3
                STA     P1
                LDA     SchedPtr+2
                ADC     #0
                STA     P1+2
                CLC
                RTS
                ERR     SE_SIZE-32              ; SePtr multiplies by 32

; PutDec16 -- A in decimal.
PutDec16        MX      %00
                STA     Num
                STZ     Num+2
                JMP     FmtDec

; PutName -- pid A's command name, up to 13 characters.
PutName         MX      %00
                ASL     A
                ASL     A
                ASL     A
                ASL     A
                STA     T3
                LDA     NamePtr
                ORA     NamePtr+2
                BNE     @pn_ok
                LDX     #sNotAlloc
                JMP     PutS
@pn_ok          LDA     NamePtr
                CLC
                ADC     T3
                STA     P1
                LDA     NamePtr+2
                ADC     #0
                STA     P1+2
                SEP     #$20
                MX      %10
                LDA     [P1]
                REP     #$20
                MX      %00
                AND     #$00FF
                BNE     @pn_has
                LDA     #'-'
                JMP     PutC
@pn_has         LDY     #0
@pn_l           SEP     #$20
                MX      %10
                LDA     [P1],Y
                REP     #$20
                MX      %00
                AND     #$00FF
                BEQ     @pn_done
                CMP     #$0020
                BCC     @pn_odd
                CMP     #$007F
                BCC     @pn_put
@pn_odd         LDA     #'?'
@pn_put         JSR     PutC
                INY
                CPY     #13
                BNE     @pn_l
@pn_done        RTS

; WchanName -- channel A, named.  Sets PendFind for a sleeper nothing wakes.
WchanName       MX      %00
                STA     TW
                LDX     #0
@wn_l           LDA     WchanTab,X
                BEQ     @wn_obj
                CMP     TW
                BEQ     @wn_hit
                INX
                INX
                INX
                INX
                BRA     @wn_l
@wn_hit         LDA     WchanTab+2,X
                TAX
                JMP     PutS
@wn_obj         LDA     TW                      ; the TCB of a task?
                SEC
                SBC     #FGX_TASK_TBL_OFF
                BCC     @wn_unk
                CMP     #NPROC*TCB_SIZE
                BCS     @wn_unk
                BIT     #TCB_SIZE-1
                BNE     @wn_unk
                LSR     A
                LSR     A
                LSR     A
                LSR     A
                LSR     A
                LSR     A
                INC     A
                STA     TWPid
                LDX     #sTcbOf
                JSR     PutS
                LDA     TWPid
                JSR     PutDec16
                LDA     #' '
                JSR     PutC
                LDA     #'('
                JSR     PutC
                LDA     TWPid
                JSR     PutName
                LDA     #')'
                JSR     PutC
                LDA     TW                      ; is that task still there?
                STA     P1
                LDA     KBank
                STA     P1+2
                LDY     #TCB_Status
                LDA     [P1],Y
                LDX     #sGone
                CMP     #TASK_UNUSED
                BEQ     @wn_find
                LDX     #sZombie
                CMP     #TASK_ZOMBIE
                BNE     @wn_done
@wn_find        STX     PendWhy
                LDA     TWPid
                STA     PendPid
                LDA     #1
                STA     PendFind
@wn_done        RTS
@wn_unk         LDA     #'$'
                JSR     PutC
                LDA     TW
                JSR     FmtHex4
                LDX     #sSpUnknown
                JMP     PutS

WchanTab        DA      WCHAN_KBD,sWKbd
                DA      WCHAN_TIMER,sWTimer
                DA      WCHAN_PIPE,sWPipe
                DA      WCHAN_SELECT,sWSelect
                DA      WCHAN_KLOG,sWKlog
                DA      WCHAN_VFORK,sWVfork
                DA      WCHAN_LBOLT,sWLbolt
                DA      WCHAN_PAUSE,sWPause
                DA      WCHAN_PTY,sWPty
                DA      WCHAN_LD,sWLd
                DA      0
sWKbd           ASC     'WCHAN_KBD (console keyboard)',$00
sWTimer         ASC     'WCHAN_TIMER (sleep deadline)',$00
sWPipe          ASC     'WCHAN_PIPE (a pipe)',$00
sWSelect        ASC     'WCHAN_SELECT (select)',$00
sWKlog          ASC     'WCHAN_KLOG (/dev/klog reader)',$00
sWVfork         ASC     'WCHAN_VFORK (vfork child)',$00
sWLbolt         ASC     'WCHAN_LBOLT (once a second)',$00
sWPause         ASC     'WCHAN_PAUSE (a signal)',$00
sWPty           ASC     'WCHAN_PTY (pty master)',$00
sWLd            ASC     'WCHAN_LD (ld.mod registry)',$00

StateWords      DA      sStUnused,sStRunnable,sStRunning,sStSleeping
                DA      sStZombie,sStStopped,sStCreating
sStUnused       ASC     '- unused',$00
sStRunnable     ASC     'R runnable',$00
sStRunning      ASC     'R running',$00
sStSleeping     ASC     'S sleeping',$00
sStZombie       ASC     'Z zombie',$00
sStStopped      ASC     'T stopped',$00
sStCreating     ASC     'I creating',$00
sOddStat        ASC     ' has TCB status $',$00
sNoState        ASC     ', which is no task state',$00
sHPid           ASC     ' PID',$00
sHPpid          ASC     'PPID',$00
sHPgrp          ASC     'PGRP',$00
sHState         ASC     'STATE',$00
sHWchan         ASC     'WCHAN',$00
sHBank          ASC     'BANK',$00
sHCmd           ASC     'COMMAND',$00
sNotAlloc       ASC     'not allocated',$00
sSpUnknown      ASC     ' unknown',$00
sTcbOf          ASC     'TCB of pid ',$00
sPidWord        ASC     'pid ',$00
sWaitsOn        ASC     ' sleeps on the TCB of pid ',$00
sWhichIs        ASC     ', which is ',$00
sGone           ASC     'gone: nothing will wake it',$00
sZombie         ASC     'a zombie: nothing will wake it',$00
