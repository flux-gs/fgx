*==============================================================================
* pwait.s -- the wait and deferred-work panel.
*
* First the kernel's deferred-work cells: what an interrupt leaves for someone
* else to do, and the counters that say whether it was done.  Then every
* channel a task sleeps on, with how many sleep there and which pids.  A cell
* set with no one to consume it, or a sleeper on a channel nothing wakes, is a
* hang with a name.  Two are checked:
*   - _nTimerSleepers, which gates the clock's sleep scan (src/kernel/sched.s),
*     must equal the tasks asleep on WCHAN_TIMER, or a sleeper is never woken;
*   - keys waiting in the console ring while a task sleeps on WCHAN_KBD.
* _kTtyOutAny counts the drains the heartbeat has asked for since the last one
* ran (src/kernel/signal.s), and it grows while the menu is open, so its value
* alone is not a finding.
*==============================================================================

WAIT_COL_N      EQU     38
WAIT_COL_PIDS   EQU     48
FLAG_COL_VAL    EQU     20
FLAG_COL_WHAT   EQU     33
WAIT_PIDS_MAX   EQU     8

FK_COUNT        EQU     0                       ; a count, in decimal
FK_FLAG         EQU     2                       ; set or clear
FK_CPU          EQU     4                       ; a CP_* state

; WaitFill -- the panel.
WaitFill        MX      %00
                JSR     TaskTables
                STZ     WCount
                STZ     WTimer
                STZ     WKbdPid
                LDA     #1
                STA     TPid
@wf_scan        LDA     TPid                    ; every sleeper, by channel
                JSR     TcbPtr
                LDY     #TCB_Status
                LDA     [P0],Y
                CMP     #TASK_BLOCKED
                BNE     @wf_next
                LDA     TPid
                JSR     SePtr
                BCS     @wf_next
                LDY     #SE_WaitChan
                LDA     [P1],Y
                BEQ     @wf_next
                JSR     ChanAdd
@wf_next        INC     TPid
                LDA     TPid
                CMP     #NPROC+1
                BNE     @wf_scan
                JSR     LineNew
                LDX     #sFHName
                JSR     PutS
                LDA     #FLAG_COL_VAL
                LDX     #sFHVal
                JSR     PadPutS
                LDA     #FLAG_COL_WHAT
                LDX     #sFHWhat
                JSR     PadPutS
                JSR     BodyAdd
                STZ     WI
@wf_fl          JSR     FlagRow
                BCS     @wf_chans
                INC     WI
                BRA     @wf_fl
@wf_chans       JSR     LineNew
                JSR     BodyAdd
                JSR     LineNew
                LDX     #sWHChan
                JSR     PutS
                LDA     #WAIT_COL_N
                LDX     #sWHN
                JSR     PadPutS
                LDA     #WAIT_COL_PIDS
                LDX     #sWHPids
                JSR     PadPutS
                JSR     BodyAdd
                STZ     WI
@wf_rows        LDA     WI
                CMP     WCount
                BCS     @wf_find
                JSR     ChanRow
                INC     WI
                BRA     @wf_rows
@wf_find        LDA     #_nTimerSleepers        ; the timer count agrees?
                JSR     KWord
                CMP     WTimer
                BEQ     @wf_kbd
                STA     WN
                JSR     LineNew
                LDX     #sNTimer
                JSR     PutS
                LDA     WN
                JSR     PutDec16
                LDX     #sButN
                JSR     PutS
                LDA     WTimer
                JSR     PutDec16
                LDX     #sTimerSl
                JSR     PutS
                JSR     FindLine
@wf_kbd         LDA     WKbdPid                 ; keys waiting for a sleeper?
                BEQ     @wf_done
                LDA     #_kKbdRingCount
                JSR     KWord
                BEQ     @wf_done
                STA     WN
                JSR     LineNew
                LDA     WN
                JSR     PutDec16
                LDX     #sKeysWait
                JSR     PutS
                LDA     WKbdPid
                JSR     PutDec16
                LDX     #sOnKbd
                JSR     PutS
                JSR     FindLine
@wf_done        RTS

; KWord -- the kernel-bank word at offset A.
KWord           MX      %00
                STA     P0
                LDA     KBank
                STA     P0+2
                LDA     [P0]
                RTS

; ChanAdd -- TPid sleeps on channel A: count it under its channel.
ChanAdd         MX      %00
                STA     TW
                CMP     #WCHAN_TIMER
                BNE     @ca_kbd
                INC     WTimer
@ca_kbd         CMP     #WCHAN_KBD
                BNE     @ca_find
                LDA     TPid
                STA     WKbdPid
@ca_find        LDX     #0                      ; X = index*2
@ca_l           TXA
                LSR     A
                CMP     WCount
                BEQ     @ca_new
                LDA     WChan,X
                CMP     TW
                BEQ     @ca_hit
                INX
                INX
                BRA     @ca_l
@ca_new         CMP     #NPROC
                BCS     @ca_done
                LDA     TW
                STA     WChan,X
                STZ     WCnt,X
                INC     WCount
@ca_hit         LDA     WCnt,X
                CMP     #WAIT_PIDS_MAX
                BCS     @ca_inc
                STA     T3
                TXA                             ; the pid's byte: index*8 + n
                ASL     A
                ASL     A
                CLC
                ADC     T3
                TAY
                SEP     #$20
                MX      %10
                LDA     TPid
                STA     WPids,Y
                REP     #$20
                MX      %00
@ca_inc         INC     WCnt,X
@ca_done        RTS

; ChanRow -- channel WI's row.
ChanRow         MX      %00
                JSR     LineNew
                LDA     WI
                ASL     A
                TAX
                LDA     WChan,X
                JSR     WchanName
                STZ     PendFind                ; the tasks panel reports it
                LDA     #WAIT_COL_N
                JSR     PadTo
                LDA     WI
                ASL     A
                TAX
                LDA     WCnt,X
                STA     WN
                JSR     PutDec16
                LDA     #WAIT_COL_PIDS
                JSR     PadTo
                STZ     WJ
@cr_p           LDA     WJ
                CMP     WN
                BCS     @cr_end
                CMP     #WAIT_PIDS_MAX
                BCS     @cr_more
                LDA     WI
                ASL     A
                ASL     A
                ASL     A
                CLC
                ADC     WJ
                TAX
                LDA     WPids,X
                AND     #$00FF
                JSR     PutDec16
                LDA     #' '
                JSR     PutC
                INC     WJ
                BRA     @cr_p
@cr_more        LDX     #sMore
                JSR     PutS
@cr_end         JMP     BodyAdd

; FlagRow -- FlagTab entry WI; C=1 past the last.
FlagRow         MX      %00
                LDA     WI
                ASL     A
                ASL     A
                ASL     A
                TAX
                LDA     FlagTab,X
                BNE     @fr_have
                SEC
                RTS
@fr_have        JSR     KWord
                STA     WV
                JSR     LineNew
                LDA     WI
                ASL     A
                ASL     A
                ASL     A
                TAX
                LDA     FlagTab+4,X
                TAX
                JSR     PutS
                LDA     #FLAG_COL_VAL
                JSR     PadTo
                LDA     WI
                ASL     A
                ASL     A
                ASL     A
                TAX
                LDA     FlagTab+2,X
                CMP     #FK_FLAG
                BEQ     @fr_flag
                CMP     #FK_CPU
                BEQ     @fr_cpu
                LDA     WV                      ; FK_COUNT
                JSR     PutDec16
                BRA     @fr_what
@fr_flag        LDA     WV
                BNE     @fr_set
                LDX     #sClear
                JSR     PutS
                BRA     @fr_what
@fr_set         LDX     #sSetP
                JSR     PutS
                LDA     WV
                JSR     FmtHex4
                LDA     #')'
                JSR     PutC
                BRA     @fr_what
@fr_cpu         LDA     WV
                CMP     #4
                BCS     @fr_cpux
                ASL     A
                TAX
                LDA     CpWords,X
                TAX
                JSR     PutS
                BRA     @fr_what
@fr_cpux        LDA     #'$'
                JSR     PutC
                LDA     WV
                JSR     FmtHex4
                LDX     #sSpUnknown
                JSR     PutS
@fr_what        LDA     #FLAG_COL_WHAT
                JSR     PadTo
                LDA     WI
                ASL     A
                ASL     A
                ASL     A
                TAX
                LDA     FlagTab+6,X
                TAX
                JSR     PutS
                JSR     BodyAdd
                CLC
                RTS

; The deferred-work cells: kernel-bank offset, kind, name, what it means.
FlagTab         DA      _kKbdRingCount,FK_COUNT,sFKbd,sMKbd
                DA      _kTtyOutAny,FK_COUNT,sFTty,sMTty
                DA      _kYieldReq,FK_FLAG,sFYield,sMYield
                DA      _kLboltDue,FK_FLAG,sFLbolt,sMLbolt
                DA      _kAlarmFiredAny,FK_FLAG,sFAlarm,sMAlarm
                DA      _kAlarmArmed,FK_FLAG,sFAlArm,sMAlArm
                DA      _kAlarmLag,FK_COUNT,sFAlLag,sMAlLag
                DA      _kAlarmDue,FK_COUNT,sFAlDue,sMAlDue
                DA      _kVcSwitchReq,FK_COUNT,sFVc,sMVc
                DA      _kConRestoreReq,FK_FLAG,sFCon,sMCon
                DA      _nTimerSleepers,FK_COUNT,sFNTim,sMNTim
                DA      _kCpState,FK_CPU,sFCp,sMCp
                DA      0
CpWords         DA      sCpUser,sCpNice,sCpSys,sCpIdle

sWHChan         ASC     'WAIT CHANNEL',$00
sWHN            ASC     'SLEEPERS',$00
sWHPids         ASC     'PIDS',$00
sFHName         ASC     'DEFERRED WORK',$00
sFHVal          ASC     'VALUE',$00
sFHWhat         ASC     'MEANING',$00
sMore           ASC     '...',$00
sClear          ASC     'clear',$00
sSetP           ASC     'set ($',$00
sFKbd           ASC     '_kKbdRingCount',$00
sMKbd           ASC     'keys in the console ring',$00
sFTty           ASC     '_kTtyOutAny',$00
sMTty           ASC     'drains asked for since the last one ran',$00
sFYield         ASC     '_kYieldReq',$00
sMYield         ASC     'a reschedule is asked for',$00
sFLbolt         ASC     '_kLboltDue',$00
sMLbolt         ASC     'the once-a-second wake is due',$00
sFAlarm         ASC     '_kAlarmFiredAny',$00
sMAlarm         ASC     'an alarm expired since the last scan',$00
sFAlDue         ASC     '_kAlarmDue',$00
sMAlDue         ASC     'the alarms are scanned at this lag',$00
sFAlArm         ASC     '_kAlarmArmed',$00
sMAlArm         ASC     'an alarm may be running',$00
sFAlLag         ASC     '_kAlarmLag',$00
sMAlLag         ASC     'ticks since the last alarm scan',$00
sFVc            ASC     '_kVcSwitchReq',$00
sMVc            ASC     'console switch asked for (index + 1)',$00
sFCon           ASC     '_kConRestoreReq',$00
sMCon           ASC     'a console repaint is asked for',$00
sFNTim          ASC     '_nTimerSleepers',$00
sMNTim          ASC     'tasks in a timed sleep',$00
sFCp            ASC     '_kCpState',$00
sMCp            ASC     'what the next tick is charged to',$00
sCpUser         ASC     'user',$00
sCpNice         ASC     'nice',$00
sCpSys          ASC     'system',$00
sCpIdle         ASC     'idle',$00
sNTimer         ASC     '_nTimerSleepers is ',$00
sButN           ASC     ', but ',$00
sTimerSl        ASC     ' tasks sleep on WCHAN_TIMER',$00
sKeysWait       ASC     ' keys wait in the console ring while pid ',$00
sOnKbd          ASC     ' sleeps on WCHAN_KBD',$00
