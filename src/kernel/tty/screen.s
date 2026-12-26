;==============================================================================
; screen.s - programs that have the whole screen, and the consoles.
;
; A program that draws on the screen itself takes it with screen_ctl(2), and
; has it until it gives it back or ends: _screenOwner, a core static.  The keys
; that change the console work nevertheless, as they do on FreeBSD
; (sys/dev/vt/vt_core.c), and what the program has is noted here for its
; console until that is shown again.
;
; TWO KINDS OF PROGRAM.  Most know nothing of this: the kernel puts them to
; sleep at the end of their next system call (_Scr_Hold, ttyv.s), and once
; awake they find the card in another mode, as when the Desk Manager has been
; there, and draw anew.  One that has work to do in the meantime asks to be told
; (SCRC_TELL).  It is sent SIGUSR1, stops drawing and says so (SCRC_LEFT), and
; is sent it once more when it has the screen again: vt(4)'s VT_SETMODE and
; VT_RELDISP.  Not having answered for SCR_PATIENCE ticks, it is put to sleep
; like the others; vt(4) waits 15 seconds and then switches as well.
;
; State is per console, so each may have a program of its own.
;==============================================================================
SCR_PATIENCE    EQU     120                     ; ticks: 2 seconds
SCR_TOLD        EQU     $8000                   ; an entry: it runs on

_scHeld         DS      8               ; per console: the pid that has its
                                        ;   screen while another is shown, 0 none
_scTold         DS      2               ; the pid that asked to be told, 0 none;
                                        ;   $FFFF: no change now (SCRC_NEVER)
_scAsked        DS      2               ; the tick it was told at, 0 not yet

;------------------------------------------------------------------------------
; _KTty_Screen - slot 73.  X = SCR_*, A = its argument.  MX %00, D = the
; kernel's page.  Clobbers A, X, Y; what comes back is each routine's.
;------------------------------------------------------------------------------
_KTty_Screen    MX      %00
                PHB
                PHK
                PLB
                JSR     (_scOps,X)
                PLB                             ; the carry stands
                RTL
_scOps          DA      Sc_Leave
                DA      Sc_Shown
                DA      Sc_Ctl
                DA      Sc_Mine
                DA      Sc_Exit

; SCR_LEAVE - another console is wanted and _screenOwner is set.  C=1: go, its
; entry is made.  C=0: not yet; A = the pid to send SIGUSR1, or 0.
Sc_Leave        MX      %00
                LDA     |_scTold
                CMP     #$FFFF
                BEQ     @sl_never
_ctp115         LDAL    _screenOwner
                CMP     |_scTold
                BNE     Sc_Put
                LDA     |_scAsked
                BNE     @sl_asked
_ctp116         LDAL    _kSystemTicks
                BNE     @sl_ask
                DEC                             ; 0 is not asked: the tick before
@sl_ask         STA     |_scAsked
                LDA     |_scTold
                CLC
                RTS
@sl_asked
_ctp117         LDAL    _kSystemTicks
                SEC
                SBC     |_scAsked
                CMP     #SCR_PATIENCE
                BCC     @sl_wait
_ctp118         LDAL    _screenOwner
                BRA     Sc_Put
@sl_never       LDA     #0                      ; the key was in vain
_ctp136         STAL    _kVcSwitchReq
@sl_wait        LDA     #0
                CLC
                RTS

; Sc_Put - A becomes the entry of the console that is shown, and the screen is
; free.  C=1, A = 0.
Sc_Put          MX      %00
                TAY
_ctp119         LDAL    _kVcActive
                ASL
                TAX
                TYA
Sc_PutX         STA     |_scHeld,X
                STZ     |_scAsked
_ctp120         LDAL    _scrHeldN
                INC
_ctp121         STAL    _scrHeldN
                LDA     #0
_ctp122         STAL    _screenOwner
                SEC
                RTS

; SCR_SHOWN - console A is shown.  A = the pid whose screen it is, which has it
; again, or 0.  C=1: one that is told, C=0: one that sleeps.
Sc_Shown        MX      %00
                ASL
                TAX
                LDA     |_scHeld,X
                BEQ     @ss_none
                STZ     |_scHeld,X
                PHA
_ctp123         LDAL    _scrHeldN
                DEC
_ctp124         STAL    _scrHeldN
                LDA     1,S
                AND     #$7FFF
_ctp125         STAL    _screenOwner
                PLA
                CMP     #SCR_TOLD               ; C = it is told
                AND     #$7FFF
                RTS
@ss_none        CLC
                RTS

; SCR_CTL - screen_ctl(2) for the running task: A = SCRC_*.  A = 0 there is
; nothing to show, 1 the screen is the program's now, 2 the console's, 4 nothing
; to show either, and it is not the program's.  A / 2 is the call's answer.
Sc_Ctl          MX      %00
                CMP     #SCRC_TAKE
                BEQ     @sy_take
                CMP     #SCRC_TELL
                BEQ     @sy_tell
                CMP     #SCRC_LEFT
                BEQ     @sy_left
                CMP     #SCRC_NEVER
                BNE     @sy_done
                LDA     #$FFFF
                BRA     @sy_told
@sy_tell        JSR     Sc_Cur
@sy_told        STA     |_scTold
                STZ     |_scAsked
@sy_done        LDA     #0
                RTS
@sy_left        JSR     Sc_Cur
_ctp126         EORL    _screenOwner
                BNE     @sy_gone                ; it has left already
                STZ     |_scAsked
_ctp134         LDAL    _kVcSwitchReq           ; and nobody wants another one
                BEQ     @sy_done                ;   any more
                DEC
_ctp135         CMPL    _kVcActive
                BEQ     @sy_done
                JSR     Sc_Cur
                ORA     #SCR_TOLD
                JSR     Sc_Put
                LDA     #2
                RTS
@sy_gone        LDA     #4
                RTS
                ; The screen of a console that is not shown is there when it is.
                ; A program without a console (telnet) has the one that is shown.
@sy_take
_ctp127         JSL     _FarSh_CurCtty          ; A = its line, $FFFF none
                LDX     #6
@sy_find        CMP     |_scLines,X
                BEQ     @sy_vc
                DEX
                DEX
                BPL     @sy_find
                BRA     @sy_now
@sy_vc          TXA
                LSR
_ctp128         CMPL    _kVcActive
                BEQ     @sy_now
                LDA     |_scHeld,X
                BNE     @sy_now                 ; that console has one already
_ctp129         LDAL    _screenOwner
                PHA
                JSR     Sc_Cur
                JSR     Sc_PutX
                PLA                             ; not the other one's business
_ctp130         STAL    _screenOwner
                LDA     #0
                RTS
@sy_now         JSR     Sc_Cur
_ctp131         STAL    _screenOwner
                LDA     #1
                RTS
_scLines        DA      0,3,4,6                 ; the consoles' lines, ttys[]

; SCR_MINE - C=1: the running task's console is not shown, and it is to sleep.
Sc_Mine         MX      %00
                JSR     Sc_Cur
                LDX     #6
@sm_next        CMP     |_scHeld,X              ; not those that are told
                BEQ     @sm_yes
                DEX
                DEX
                BPL     @sm_next
                CLC
                RTS
@sm_yes         SEC
                RTS

; SCR_EXIT - the running task ends, or gives back what it does not have.
Sc_Exit         MX      %00
                LDX     #6
@sx_next        JSR     Sc_Cur
                EOR     |_scHeld,X
                AND     #$7FFF
                BNE     @sx_other
                STZ     |_scHeld,X
_ctp132         LDAL    _scrHeldN
                DEC
_ctp133         STAL    _scrHeldN
@sx_other       DEX
                DEX
                BPL     @sx_next
                JSR     Sc_Cur
                CMP     |_scTold
                BNE     @sx_done
                STZ     |_scTold
                STZ     |_scAsked
@sx_done        RTS

Sc_Cur          MX      %00
                LDA     _curTask
                AND     #$00FF
                RTS
