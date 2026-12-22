;==============================================================================
; scrblank.s - the screen goes black when nobody has typed or moved the mouse
; for a while, and comes back when somebody does.
;
; The default, 600 seconds, and the name of the command that changes it are
; SunOS's, screenblank(1).  There a process looks at the times of /dev/kbd,
; /dev/mouse and /dev/console, four times a second while the screen is off; here
; the interrupts that take a key and the mouse say so.  There output to the console
; counts as somebody being there; here it does not.
;
; _kScrBlank is the state, and _kConRestoreReq asks _Con_DrainRestore (ttyv.s) to
; make the screen agree with it: what puts the console back after a desk
; accessory's menu also puts it away (far.s, _fw__Con_InitSCBs and the two after
; it).  While it is away the console is as under a program that has the screen:
; what is written goes into its text and is drawn when it comes back.
;
; A PROGRAM THAT HAS CLAIMED THE SCREEN (screen_ctl(2)) IS LEFT ALONE.  What it
; shows is its own affair; windowserver blanks the card itself.
;==============================================================================

_scrIdle        DS      2               ; seconds since the last key or movement
_scrMark        DS      2               ; the tick the last of them was counted at
_scrVc          DS      2               ; the console that was on the screen then
_scrAte         DS      2               ; a key has just brought the screen back
_scrAteTick     DS      2               ;   at this tick

;------------------------------------------------------------------------------
; Scr_Tick - from the drain, which the heartbeat asks for 7 times a second:
; count the seconds, and blank when there have been enough.  Task context or the
; idle loop, DBR = this bank.  MX %00, clobbers A.
;------------------------------------------------------------------------------
Scr_Tick        MX      %00
                STZ     |_scrAte
_ctp097         LDAL    _kVcActive              ; Option-1 to -3 never get as far
                CMP     |_scrVc                 ;   as a line
                BEQ     @sk_sec
                STA     |_scrVc
                JSR     Scr_Touch
@sk_sec
_ctp098         LDAL    _kSystemTicks
                SEC
                SBC     |_scrMark
                CMP     #60
                BCC     @sk_test
                LDA     |_scrMark
                CLC
                ADC     #60
                STA     |_scrMark
                INC     |_scrIdle
                BNE     @sk_sec
                DEC     |_scrIdle               ; 18 hours: stay there
                BRA     @sk_sec
@sk_test
_ctp099         LDAL    _kScrBlank
                BEQ     @sk_on
_ctp100         LDAL    _screenOwner            ; a program has taken the screen
                BNE     @sk_taken               ;   meanwhile
_ctp101         LDAL    _kBlankTime             ; or it is never to be blank
                BEQ     Scr_Touch
                RTS
@sk_taken       LDA     #0
_ctp102         STAL    _kScrBlank
                RTS
@sk_on
_ctp103         LDAL    _screenOwner
                BNE     @sk_done
_ctp104         LDAL    _kBlankTime
                BEQ     @sk_done
                DEC                             ; C = there were as many, or more
                CMP     |_scrIdle
                BCS     @sk_done
                LDA     #1
_ctp105         STAL    _kScrBlank
_ctp106         STAL    _kConRestoreReq
@sk_done        RTS

;------------------------------------------------------------------------------
; Scr_Touch - somebody is there.  C=1: the screen was blank, and has been asked
; for.  May run at interrupt time.  DBR = this bank, MX %00, clobbers A.
;------------------------------------------------------------------------------
Scr_Touch       MX      %00
                STZ     |_scrIdle
_ctp107         LDAL    _kSystemTicks
                STA     |_scrMark
_ctp108         LDAL    _kScrBlank
                BEQ     @st_on
                LDA     #0
_ctp109         STAL    _kScrBlank
                LDA     #1
_ctp110         STAL    _kConRestoreReq
_ctp111         STAL    _kYieldReq              ; whoever runs comes by the drain
                STAL    KFGX_YIELD_MIRROR
                SEC
                RTS
@st_on          CLC
                RTS

; Scr_Key - the same for a character that has come in for line A.  C=1: it brought
; the screen back, or is the rest of the key that did (an arrow is three
; characters, at one tick), and goes no further.
Scr_Key         MX      %00
                CMP     #5                      ; /dev/tty01 is nobody here
                BEQ     @st_on
                JSR     Scr_Touch
                BCC     @ky_more
                LDA     #1
                STA     |_scrAte
_ctp112         LDAL    _kSystemTicks
                STA     |_scrAteTick
                RTS                             ; C is set
@ky_more        LDA     |_scrAte
                BEQ     @st_on
_ctp113         LDAL    _kSystemTicks
                CMP     |_scrAteTick
                BNE     @st_on
                SEC
                RTS

; _KTty_Touch - slot 71: for the mouse.
_KTty_Touch     MX      %00
                PHB
                PHK
                PLB
                JSR     Scr_Touch
                PLB
                RTL
