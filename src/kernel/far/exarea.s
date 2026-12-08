;==============================================================================
; exarea.s - the exec area: the state of a spawn or exec in progress, kept per
; process.
;
; FGX-Provenance: none.  Original FGX code.  The DESIGN is 2.11BSD's u. area
; (usr/sys/h/user.h): execve's working state there is fields of `u' and locals
; on the process's own kernel stack (usr/sys/sys/kern_exec.c), so two processes
; in exec share nothing.
;
; HERE THAT STATE IS FIXED CELLS, one copy for the system: the loader's
; (far/loader.s, _exFarBeg.._exFarEnd), its outputs (far.s, _ldEntry on), the
; spawn and exec handlers' (process.s, _exCoreBeg.._exCoreEnd), the read cursor
; (_frnDstBank, _frnDstOff) and the path (_Sys_PathBuf).  A program load yields
; between reads and sleeps on locks inside them, so another process runs while
; those cells hold a load's state.
;
; BSD maps a different `u' at one address on each switch.  The 65816 has no
; memory management, so this copies, and only when it has to:
;
;   - A task entering spawn or exec is given a block (_Ex_Begin) and gives it
;     back on the way out (_Ex_End).  _exAreaPtr[pid-1] is its block, 0 when
;     the task is not in spawn or exec.
;   - _exLive is the task whose state the cells hold right now, 0 = nobody's.
;   - When the switch brings in a task (_Ex_SwIn, from far/kcdp.s) and the
;     cells are another task's, they are copied out to that task's block first.
;     If the incoming task has a block, its state is copied back in.
;
; So a load that yields and is picked again, nobody else having run, copies
; nothing; and whatever another task does to the cells -- a load of its own, a
; path system call, fork's use of _ps_savedErr -- the suspended load finds its
; own values when it resumes.
;
; TWO CELLS ARE TAKEN AWAY AS WELL AS SAVED: _fdOwnerPid and _kCttyTarget.
; A spawn points them at its child while it applies the child's file actions,
; and every task's descriptor calls and tty opens read them.  An OPEN action
; can sleep, on a file another process is loading.  So when the spawner's
; state is copied out the two are zeroed -- "the current task", which is what
; they mean to everyone else -- and they come back with the rest.
;
; A task that is NOT in spawn or exec gets no such promise, as before: what it
; leaves in these cells does not survive a sleep.  The console font loader
; reads through the program loader's cells and can sleep in a read, so it
; takes an area for its duration too (far.s, _fw_Con_LoadFontFromFile).
;
; All entries: MX %00, D = a kernel direct page (_kHeapCur and _kmallocResult
; are used).  DBR is set here.
;==============================================================================

EX_FAR_LEN      EQU     _exFarEnd-_exFarBeg
EX_OUT_LEN      EQU     KMem_LdOut_end-_ldEntry
EX_CORE_LEN     EQU     _exCoreEnd-_exCoreBeg
EX_CUR_LEN      EQU     4               ; _frnDstBank, a pad byte, _frnDstOff
EX_OWN_LEN      EQU     4               ; _fdOwnerPid, _kCttyTarget
EX_AREA_BYTES   EQU     EX_FAR_LEN+EX_OUT_LEN+EX_CORE_LEN+EX_CUR_LEN+SYS_PATHBUF_MAX+EX_OWN_LEN

                ERR     _frnDstOff-_frnDstBank-2    ; the cursor is those 4 bytes
                ERR     _kCttyTarget-_fdOwnerPid-2  ; and the owners these 4

_exAreaPtr      DS      4*CFG_KERNEL_NPROC      ; by pid-1: a long pointer to
                                                ;   the task's block, 0 = none
_exLive         DS      2                       ; pid the cells belong to, 0 = none
_exPid          DS      2                       ; the pid an entry is working on
_exPanicMsg     ASC     'exarea: an exec never ended, pid ',00

;------------------------------------------------------------------------------
; _Ex_Slot - A = the running pid, X = its _exAreaPtr offset, C=1.  C=0 for
; pid 0, the boot, which has no area and needs none: no task exists yet.
;------------------------------------------------------------------------------
_Ex_Slot        MX      %00
_cfp1118        LDAL    _kCurPid
                AND     #$00FF
                BEQ     @exs_none
                PHA
                DEC
                ASL
                ASL
                TAX
                PLA
                SEC
                RTS
@exs_none       CLC
                RTS

;------------------------------------------------------------------------------
; _Ex_Cur - _kHeapCur = the block at _exAreaPtr,X.  Preserves X.
;------------------------------------------------------------------------------
_Ex_Cur         MX      %00
                LDA     _exAreaPtr,X
                STA     _kHeapCur
                SEP     #$20
                MX      %10
                LDA     _exAreaPtr+2,X
                STA     _kHeapCur+2
                REP     #$20
                MX      %00
                RTS

;------------------------------------------------------------------------------
; _Ex_Out / _Ex_In - copy every cell to / from the block at _kHeapCur.  The
; runs go in one order in both.  _Ex_Out leaves the two owner cells zero.
; DBR = this bank.  Clobbers A, X, Y.
;------------------------------------------------------------------------------
_Ex_Out         MX      %00
                LDY     #0
                SEP     #$20
                MX      %10
                LDX     #0
@exo_far        LDA    |_exFarBeg,X
                STA     [_kHeapCur],Y
                INY
                INX
                CPX     #EX_FAR_LEN
                BCC     @exo_far
                LDX     #0
@exo_out        LDA    |_ldEntry,X
                STA     [_kHeapCur],Y
                INY
                INX
                CPX     #EX_OUT_LEN
                BCC     @exo_out
                LDX     #0
_cfp1119        LDAL    _exCoreBeg,X
                STA     [_kHeapCur],Y
                INY
                INX
                CPX     #EX_CORE_LEN
                BCC     _cfp1119
                LDX     #0
_cfp1120        LDAL    _frnDstBank,X
                STA     [_kHeapCur],Y
                INY
                INX
                CPX     #EX_CUR_LEN
                BCC     _cfp1120
                LDX     #0
_cfp1121        LDAL    _Sys_PathBuf,X
                STA     [_kHeapCur],Y
                INY
                INX
                CPX     #SYS_PATHBUF_MAX
                BCC     _cfp1121
                LDX     #0                      ; the two owners: saved, and
_cfp1131        LDAL    _fdOwnerPid,X           ;   zeroed for everyone else
                STA     [_kHeapCur],Y
                LDA     #0
_cfp1132        STAL    _fdOwnerPid,X
                INY
                INX
                CPX     #EX_OWN_LEN
                BCC     _cfp1131
                REP     #$20
                MX      %00
                RTS

_Ex_In          MX      %00
                LDY     #0
                SEP     #$20
                MX      %10
                LDX     #0
@exi_far        LDA     [_kHeapCur],Y
                STA    |_exFarBeg,X
                INY
                INX
                CPX     #EX_FAR_LEN
                BCC     @exi_far
                LDX     #0
@exi_out        LDA     [_kHeapCur],Y
                STA    |_ldEntry,X
                INY
                INX
                CPX     #EX_OUT_LEN
                BCC     @exi_out
                LDX     #0
@exi_core       LDA     [_kHeapCur],Y
_cfp1122        STAL    _exCoreBeg,X
                INY
                INX
                CPX     #EX_CORE_LEN
                BCC     @exi_core
                LDX     #0
@exi_cur        LDA     [_kHeapCur],Y
_cfp1123        STAL    _frnDstBank,X
                INY
                INX
                CPX     #EX_CUR_LEN
                BCC     @exi_cur
                LDX     #0
@exi_path       LDA     [_kHeapCur],Y
_cfp1124        STAL    _Sys_PathBuf,X
                INY
                INX
                CPX     #SYS_PATHBUF_MAX
                BCC     @exi_path
                LDX     #0
@exi_own        LDA     [_kHeapCur],Y
_cfp1133        STAL    _fdOwnerPid,X
                INY
                INX
                CPX     #EX_OWN_LEN
                BCC     @exi_own
                REP     #$20
                MX      %00
                RTS

;------------------------------------------------------------------------------
; _Ex_Begin - the running task enters spawn or exec: give it a block.
;
; Out: C=1 ok.  C=0 no memory for the block.  Preserves A, X, Y.
;
; The cells are the running task's from here on (_exLive).  Nothing is copied:
; any other task's state left them when this task was switched in.
;
; A task that already has a block never left its last spawn or exec.  That is
; a missed _Ex_End, and it halts here rather than leak a block per exec.
;------------------------------------------------------------------------------
_Ex_Begin       MX      %00
                PHA
                PHX
                PHY
                PHB
                PHK
                PLB
                JSR     _Ex_Slot
                BCC     @exb_ok                 ; the boot: nothing to do
                STA     _exPid
                LDA     _exAreaPtr+2,X
                AND     #$00FF
                BNE     @exb_panic
                PHX
                LDA     #EX_AREA_BYTES
                LDX     #M_KERN
_cfp1125        JSL     _FarSh_Kmalloc
                PLX
                BCC     @exb_fail
                LDA     _kmallocResult
                STA     _exAreaPtr,X
                LDA     _kmallocResult+2
                AND     #$00FF
                STA     _exAreaPtr+2,X
                LDA     _exPid
                STA     _exLive
@exb_ok         PLB
                PLY
                PLX
                PLA
                SEC
                RTS
@exb_fail       PLB
                PLY
                PLX
                PLA
                CLC
                RTS
@exb_panic      LDA     #_exPanicMsg
                STA     _conStrPtr
_cfp1126        JSL     _FarSh_LogStr           ; DBR = this bank: the string's
                LDA     _exPid
                ORA     #$0030                  ; pids past 9 print as the
                STA     _exPid                  ;   character after '9'
                LDA     #_exPid
                STA     _conStrPtr
                STZ     _exLive                 ; (_exPid+1 is 0: a NUL)
_cfp1127        JSL     _FarSh_LogStr
_cfp1128        JSL     _FarSh_Halt

;------------------------------------------------------------------------------
; _Ex_End - the running task leaves spawn or exec: free its block.  Harmless
; for a task that has none.  Preserves A, X, Y and the flags.
;------------------------------------------------------------------------------
_Ex_End         MX      %00
                PHP
                REP     #$30
                PHA
                PHX
                PHY
                PHB
                PHK
                PLB
                JSR     _Ex_Slot
                BCC     @exe_out
                CMP     _exLive
                BNE     @exe_free
                STZ     _exLive
@exe_free       LDA     _exAreaPtr+2,X
                AND     #$00FF
                BEQ     @exe_out
                LDA     _exAreaPtr,X
                STA     _kmallocResult
                SEP     #$20
                MX      %10
                LDA     _exAreaPtr+2,X
                STA     _kmallocResult+2
                REP     #$20
                MX      %00
                STZ     _exAreaPtr,X
                STZ     _exAreaPtr+2,X
_cfp1129        JSL     _FarSh_Kfree
@exe_out        PLB
                PLY
                PLX
                PLA
                PLP
                RTS

;------------------------------------------------------------------------------
; _Ex_SwIn - a task is being switched in (_kCurPid).  If the cells hold another
; task's state, save it to that task's block; if the incoming task has a
; block, bring its state back.  Called from _KcDp_RestFar on every switch, so
; the common path -- nobody in spawn or exec -- is two tests.
;
; Clobbers A, X, Y and _kHeapCur.  Preserves DBR.
;------------------------------------------------------------------------------
_Ex_SwIn        MX      %00
                PHB
                PHK
                PLB
                JSR     _Ex_Slot
                BCC     @exw_out
                STA     _exPid
                CMP     _exLive
                BEQ     @exw_out                ; its own state is in the cells
                PHX
                LDA     _exLive
                BEQ     @exw_saved              ; the cells are nobody's
                DEC
                ASL
                ASL
                TAX
                JSR     _Ex_Cur
                JSR     _Ex_Out
                STZ     _exLive
@exw_saved      PLX
                LDA     _exAreaPtr+2,X
                AND     #$00FF
                BEQ     @exw_out                ; not in spawn or exec
                JSR     _Ex_Cur
                JSR     _Ex_In
                LDA     _exPid
                STA     _exLive
@exw_out        PLB
                RTS

;------------------------------------------------------------------------------
; The core's entries (far slots 90 and 91): JSL in, RTL out.
;------------------------------------------------------------------------------
_Ex_BeginFar    JSR     _Ex_Begin
                RTL
_Ex_EndFar      JSR     _Ex_End
                RTL
