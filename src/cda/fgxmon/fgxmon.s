*==============================================================================
* fgxmon.s -- a read-only kernel monitor that runs as a classic desk accessory.
*
* The Ctrl-OA-Esc menu is run from the firmware's interrupt path, and FGX never
* sets the firmware busy flag, so the menu -- and this -- opens from anywhere:
* mid-syscall, with every task stopped, with the shell wedged.  So fgxmon makes
* no system call and calls no FGX code.  It reads memory, writes only its own
* block, the 80-column text page, the keyboard strobe and the 80-column text
* switch, and reads the I/O page only at the switches it names (docs/history/plans/
* 2026-12-09-fgxmon-d1-d3-design.md, and the parent design it follows).
*
* KERNEL ADDRESSES come from kernel_exports.s, generated from the kernel's
* listing by tools/gen_kernel_exports.py as every module's are, and are read
* through the live kernel bank at $00:032C.  The file is built with its kernel
* and checks that it is looking at that kernel: the anchor magic at $00:032D
* and the build id the jump table publishes at $00:0330 must both match.  When
* they do not, it says so and offers only what is true of the machine rather
* than of the build.
*
* THE SCREEN is an 80x24 buffer in this block, copied whole to the text page
* in $E0/$E1 (an even column is in aux, an odd one in main; FGX inhibits text
* shadowing, so bank 0's page would never show).  Row 0 is the title, rows
* 1-21 the panel's body, row 22 its findings and row 23 the keys.
*
* The menu is 40 columns wide on a IIgs set so; Open turns 80-column text on,
* and puts back what it found.
*
* ENTRY AND EXIT.  The Desk Manager calls Open with JSL and expects RTL.  Open
* saves every register, the direct page, the data bank and P, enters native
* mode, carves its direct page from the stack it was given, and masks
* interrupts while it runs: FGX's heartbeat empties the keyboard latch every
* frame and would otherwise take the keys.  Everything is put back on exit,
* the interrupt mask included.
*==============================================================================

                MX      %00
                PUT     kernel_exports.s        ; generated: KERN_BUILD_ID, statics
                PUT     kernel_exports_far.s    ; generated: far-bank offsets
                PUT     ../../../include/config.s       ; NPROC, CFG_DP_KKERN
                PUT     ../../../include/kernel.s       ; TCB_*, SE_*, TASK_*, WCHAN_*
                PUT     ../../../include/dpmap.s        ; _schedTblPtr
                PUT     ../../../include/console.s      ; VT_RENDER_STATE
                PUT     ../../../include/chardev.s      ; CD_*, CHARDEV_MAX

; The direct page, DPSZ bytes carved from the caller's stack.
DPSZ            EQU     16
P0              EQU     $00                     ; long pointer ($03 spare)
P1              EQU     $04                     ; long pointer ($07 spare)
T0              EQU     $08
T1              EQU     $0A
T2              EQU     $0C
T3              EQU     $0E

; Bank 0 anchors (include/memmap.s, include/modules.s).
ANCHOR          EQU     $00032C                 ; live kernel bank byte
ANCHOR_MAG      EQU     $00032D                 ; $4B when the anchor is valid
JT_CORE_BUILD   EQU     $000330                 ; MOD_JT_CORE_BUILD
ANCHOR_MAGIC    EQU     $4B

; The switches it reads.
KBD             EQU     $E0C000                 ; bit 7 = a key is waiting
KBDSTRB         EQU     $E0C010                 ; any access clears it
RDVBL           EQU     $E0C019                 ; bit 7 follows vertical blank
RD80VID         EQU     $E0C01F                 ; bit 7: 80-column text

; The one it sets, by a write.
CLR80VID        EQU     $E0C00C                 ; 40-column text
SET80VID        EQU     $E0C00D                 ; 80-column text

; The screen.
TEXT_MAIN       EQU     $E00400
TEXT_AUX        EQU     $E10400
ROWS            EQU     24
COLS            EQU     80
BODY_TOP        EQU     2                       ; the body's first screen row
BODY_ROWS       EQU     19
BODY_MAX        EQU     128

; Keys.
K_ESC           EQU     $1B
K_UP            EQU     $0B
K_DOWN          EQU     $0A
K_SPACE         EQU     $20

; HbState.
HB_RUNNING      EQU     0
HB_STOPPED      EQU     1
HB_UNSAMPLED    EQU     2

;------------------------------------------------------------------------------
; The CDA header, which the Desk Manager reads at the start of the segment.
;------------------------------------------------------------------------------
fgxmon          STR     'FGXmon'
                ADRL    Open
                ADRL    Close

;------------------------------------------------------------------------------
; The saved report's descriptor, where fgxmon(8), the command, finds it: right
; after the header, at the start of the block CDAIOCSTAT names (prpt.s).
;------------------------------------------------------------------------------
RptMagic        ASC     'FGXR'
                DA      Rpt-fgxmon              ; the report's offset in the block
RptLen          DA      0                       ; its bytes; 0 until a save
RptSaves        DA      0                       ; saves since loadcda
                DA      RPT_MAX                 ; its room

;------------------------------------------------------------------------------
; Open -- the menu chose fgxmon.  Any mode in, the same mode out.
;------------------------------------------------------------------------------
Open            PHP                             ; P as the Desk Manager left it
                CLD                             ; binary arithmetic; the PLP below
                CLC                             ;   gives D back
                XCE                             ; native; C = its emulation flag
                PHP                             ; that flag, in C
                REP     #$30
                MX      %00
                PHB
                PHD
                PHA
                PHX
                PHY
                PHK
                PLB                             ; DBR = this block's bank
                TSC                             ; the entry record, from the
                CLC                             ;   eleven bytes just pushed
                ADC     #11
                STA     EntS
                LDA     7,S
                STA     EntD
                LDA     9,S
                AND     #$00FF
                STA     EntB
                LDA     10,S
                AND     #$0001
                STA     EntE
                LDA     11,S
                AND     #$00FF
                STA     EntP
                TSC                             ; the direct page
                SEC
                SBC     #DPSZ
                TCS
                INC     A
                TCD
                JSR     Main
                TSC
                CLC
                ADC     #DPSZ
                TCS
                PLY
                PLX
                PLA
                PLD
                PLB
                PLP                             ; C = the emulation flag it had
                XCE
                PLP                             ; its P, interrupt mask included
Close           RTL

;------------------------------------------------------------------------------
; Main -- sample, then serve keys until Esc.
;------------------------------------------------------------------------------
Main            MX      %00
                JSR     Setup
                SEI
                SEP     #$20
                MX      %10
                STAL    KBDSTRB                 ; the menu's Return
                LDAL    RD80VID
                STA     MenuRd80
                STAL    SET80VID
                REP     #$20
                MX      %00
                LDA     #$FFFF
                STA     Cur
                LDX     #0                      ; tasks, or vectors when the
                LDA     KernOk                  ;   kernel does not match
                BNE     @m_first
                LDX     #PtVec-PanelTab
@m_first        JSR     PanelOpen
                JSR     Draw
@m_loop         JSR     KeyWait
                CMP     #K_ESC
                BNE     @m_key
                LDA     PromptOn                ; Esc closes a prompt first
                BEQ     @m_done
                STZ     PromptOn
                LDX     Cur
                JSR     PanelOpen
                BRA     @m_draw
@m_key          JSR     Dispatch
@m_draw         JSR     Draw
                BRA     @m_loop
@m_done         SEP     #$20                    ; the menu's width again
                MX      %10
                LDA     MenuRd80
                BMI     @m_wide
                STAL    CLR80VID
@m_wide         REP     #$20
                MX      %00
                RTS

;------------------------------------------------------------------------------
; Setup -- which kernel this is, the heartbeat, and the fixed rows.
;------------------------------------------------------------------------------
Setup           MX      %00
                STZ     KernOk
                STZ     AnchorOk
                STZ     AnchorMag
                STZ     KBank
                SEP     #$20
                MX      %10
                LDAL    ANCHOR_MAG
                STA     AnchorMag
                LDAL    ANCHOR
                STA     KBank
                REP     #$20
                MX      %00
                LDAL    JT_CORE_BUILD
                STA     KernId
                LDA     #HB_UNSAMPLED
                STA     HbState
                SEP     #$20                    ; this block's bank
                MX      %10
                PHK
                PLA
                REP     #$20
                MX      %00
                AND     #$00FF
                STA     OwnBank
                STZ     PromptOn
                LDA     #$0320                  ; the memory panel's first row
                STA     MAddr
                STZ     MAddr+2
                LDA     AnchorMag
                CMP     #ANCHOR_MAGIC
                BNE     @s_rows
                INC     AnchorOk
                LDA     KernId
                CMP     #KERN_BUILD_ID
                BNE     @s_rows
                INC     KernOk
                JSR     HbSample
@s_rows         JSR     LineNew
                LDX     #Blank
                JSR     LineCopyX
                JMP     TitleMake

;------------------------------------------------------------------------------
; HbSample -- whether the heartbeat runs: _kSystemTicks before and after ten
; frames, sampled only when interrupts were open when the menu called.
;------------------------------------------------------------------------------
HbSample        MX      %00
                LDA     EntP
                AND     #$0004                  ; I
                BNE     @h_done
                JSR     TicksRead
                LDA     Num
                STA     Tk0
                LDA     Num+2
                STA     Tk0+2
                LDX     #10
                JSR     WaitFrames
                BCS     @h_done
                JSR     TicksRead
                LDA     #HB_RUNNING
                STA     HbState
                LDA     Num
                CMP     Tk0
                BNE     @h_done
                LDA     Num+2
                CMP     Tk0+2
                BNE     @h_done
                LDA     #HB_STOPPED
                STA     HbState
@h_done         RTS

; TicksRead -- _kSystemTicks into Num.
TicksRead       MX      %00
                LDA     #_kSystemTicks
                STA     P0
                LDA     KBank
                STA     P0+2
                LDA     [P0]
                STA     Num
                LDY     #2
                LDA     [P0],Y
                STA     Num+2
                RTS

; WaitFrames -- X whole frames of RDVBL.  C=1 if it stopped toggling (each half
; is given 65536 reads, more than a frame at any clock this machine runs).
WaitFrames      MX      %00
                SEP     #$20
                MX      %10
@w_frame        LDY     #0
@w_hi           LDAL    RDVBL
                BPL     @w_lo0
                DEY
                BNE     @w_hi
                BRA     @w_fail
@w_lo0          LDY     #0
@w_lo           LDAL    RDVBL
                BMI     @w_next
                DEY
                BNE     @w_lo
                BRA     @w_fail
@w_next         DEX
                BNE     @w_frame
                REP     #$21                    ; 16-bit, C=0
                MX      %00
                RTS
                MX      %10
@w_fail         REP     #$20
                MX      %00
                SEC
                RTS

; EntryRow -- a body row: the state the Desk Manager called with.
EntryRow        MX      %00
                JSR     LineNew
                LDX     #sEntP
                JSR     PutS
                LDA     EntP
                JSR     FmtHex2
                LDX     #sEntE
                JSR     PutS
                LDA     EntE
                CLC
                ADC     #'0'
                JSR     PutC
                LDX     #sEntD
                JSR     PutS
                LDA     EntD
                JSR     FmtHex4
                LDX     #sEntB
                JSR     PutS
                LDA     EntB
                JSR     FmtHex2
                LDX     #sEntS
                JSR     PutS
                LDA     EntS
                JSR     FmtHex4
                JMP     BodyAdd

;------------------------------------------------------------------------------
; TitleMake -- row 0: the kernel it found, and either its clock or why it will
; not decode it.
;------------------------------------------------------------------------------
TitleMake       MX      %00
                JSR     LineNew
                LDA     #' '
                JSR     PutC
                LDX     #sTitle
                JSR     PutS
                LDA     KernId
                JSR     FmtHex4
                LDA     AnchorOk
                BNE     @t_anch
                LDX     #sNoAnchor
                JSR     PutS
                LDA     AnchorMag
                JSR     FmtHex2
                LDX     #sNot4B
                JSR     PutS
                BRA     @t_done
@t_anch         LDA     KernOk
                BNE     @t_ok
                LDX     #sMismatch
                JSR     PutS
                LDA     #KERN_BUILD_ID
                JSR     FmtHex4
                LDX     #sBuiltFor
                JSR     PutS
                BRA     @t_done
@t_ok           LDX     #sTicks
                JSR     PutS
                JSR     TicksRead
                JSR     FmtTicks
                LDX     #sHb
                JSR     PutS
                LDA     HbState
                ASL     A
                TAX
                LDA     HbWords,X
                TAX
                JSR     PutS
@t_done         JSR     LineInv                 ; a bar across the top
                LDX     #Title
                JMP     LineCopyX

;------------------------------------------------------------------------------
; Dispatch -- one key.  A = the key, high bit clear.
;------------------------------------------------------------------------------
Dispatch        MX      %00
                STA     T1
                LDX     Cur                     ; a panel with keys of its own
                CPX     #$FFFF                  ;   sees them first
                BEQ     @d_gen
                LDA     PanelTab+6,X
                BEQ     @d_gen
                LDA     T1
                JSR     (PanelTab+6,X)
                BCC     @d_gen
                RTS
@d_gen          LDA     T1
                CMP     #K_UP
                BNE     @d_1
                JMP     ScrollUp
@d_1            CMP     #K_DOWN
                BNE     @d_2
                JMP     ScrollDown
@d_2            CMP     #K_SPACE
                BNE     @d_3
                JMP     ScrollPage
@d_3            CMP     #'A'
                BCC     @d_lc
                CMP     #'['
                BCS     @d_lc
                ORA     #$0020
                STA     T1
@d_lc           LDA     T1                      ; s saves the report
                CMP     #'s'
                BNE     @d_r
                JMP     Save
@d_r            CMP     #'r'                    ; r re-reads the panel it is on,
                                                ;   which a refused kernel only
                BNE     @d_gate                 ;   reaches through m and v
                LDX     Cur
                CPX     #$FFFF
                BNE     PanelOpen
                RTS
@d_gate         LDA     KernOk
                BNE     @d_look
                LDA     T1
                CMP     #'m'
                BEQ     @d_look
                CMP     #'v'
                BEQ     @d_look
                JSR     LineNew                 ; everything else needs it
                LDX     #sNeedKern
                JSR     PutS
                STZ     FindSet
                JMP     FindLine
@d_look         LDX     #0
@d_t            LDA     PanelTab,X
                BEQ     @d_none
                CMP     T1
                BEQ     PanelOpen
                TXA
                CLC
                ADC     #PT_SIZE
                TAX
                BRA     @d_t
@d_none         RTS

; PanelOpen -- X = the panel's PanelTab offset: run its fill.
PanelOpen       MX      %00
                STX     Cur
                JSR     BodyReset
                LDX     Cur
                JSR     (PanelTab+2,X)
                LDX     Cur
                LDA     PanelTab+4,X
                AND     #PF_END
                BEQ     @o_done
                LDA     NRows
                SEC
                SBC     #BODY_ROWS
                BCC     @o_done
                STA     Top
@o_done         RTS

; The panels: key, fill routine, flags, a routine for keys of its own (0 for
; none; it returns C=1 for a key it used), and the name the key row gives it.
PT_SIZE         EQU     10
PF_END          EQU     $0001                   ; open at the last row
PanelTab        DA      't',TaskFill,0,0,sPnTasks
                DA      'w',WaitFill,0,0,sPnWait
                DA      'l',LogFill,PF_END,0,sPnLog
                DA      'c',ConFill,0,0,sPnCon
                DA      'b',BankFill,0,0,sPnBanks
                DA      'd',DevFill,0,0,sPnDev
PtVec           DA      'v',VecFill,0,0,sPnVec
                DA      'm',MemFill,0,MemKeys,sPnMem
                DA      0
sPnTasks        ASC     'tasks',$00
sPnWait         ASC     'wait',$00
sPnLog          ASC     'log',$00
sPnCon          ASC     'console',$00
sPnBanks        ASC     'banks',$00
sPnDev          ASC     'devices',$00
sPnVec          ASC     'vectors',$00
sPnMem          ASC     'memory',$00

;------------------------------------------------------------------------------
; Strings (NUL-terminated).
;------------------------------------------------------------------------------
sTitle          ASC     'FGXmon kernel $',$00
sNoAnchor       ASC     ' -- no kernel anchor: $00:032D is $',$00
sNot4B          ASC     ', not $4B',$00
sMismatch       ASC     ' does not match the $',$00
sBuiltFor       ASC     ' FGXmon was built for',$00
sTicks          ASC     '  ticks ',$00
sHb             ASC     '  heartbeat ',$00
sRunning        ASC     'running',$00
sStopped        ASC     'stopped',$00
sUnsampled      ASC     'not measured',$00
HbWords         DA      sRunning,sStopped,sUnsampled
sNeedKern       ASC     'needs a matching kernel',$00
sEntP           ASC     'entered with P=$',$00
sEntE           ASC     ' e=',$00
sEntD           ASC     ' D=$',$00
sEntB           ASC     ' DBR=$',$00
sEntS           ASC     ' S=$',$00
sNoFind         ASC     'no findings',$00

                PUT     screen.s
                PUT     keys.s
                PUT     fmt.s
                PUT     pmem.s
                PUT     pvec.s
                PUT     ptask.s
                PUT     pwait.s
                PUT     plog.s
                PUT     pcon.s
                PUT     pbank.s
                PUT     pdev.s
                PUT     prpt.s
                PUT     modnames.s             ; generated: names by ordinal

;------------------------------------------------------------------------------
; State.  Zero in the file; Setup and the panels write it on every visit.
;------------------------------------------------------------------------------
KBank           DS      2                       ; the live kernel bank
KernId          DS      2                       ; the build id at $00:0330
KernOk          DS      2                       ; anchor and build id match
AnchorOk        DS      2
AnchorMag       DS      2
HbState         DS      2
MenuRd80        DS      2                       ; RD80VID as the menu had it
EntP            DS      2                       ; the entry record: P,
EntE            DS      2                       ;   emulation flag,
EntB            DS      2                       ;   data bank,
EntD            DS      2                       ;   direct page,
EntS            DS      2                       ;   stack pointer
Tk0             DS      4
Cur             DS      2                       ; PanelTab offset, $FFFF none
Num             DS      4                       ; fmt.s's operand
Rem             DS      2
TkSave          DS      4
TkS             DS      2
TkM             DS      2
DigBuf          DS      12
LCol            DS      2                       ; Line's cursor
InvMask         DS      2                       ; $80 while PutC writes inverse
KmOff           DS      2                       ; KeyMake's PanelTab offset
NRows           DS      2                       ; body rows filled
Top             DS      2                       ; the first body row shown
FindSet         DS      2
MAddr           DS      4                       ; the memory panel's first row
RowBytes        DS      16
VecN            DS      2                       ; the vectors panel's row
VBytes          DS      4                       ;   and its four bytes
SchedPtr        DS      4                       ; the tasks panel: tables,
NamePtr         DS      4
CurPid          DS      2                       ;   the running pid,
TPid            DS      2                       ;   the row's task
TStat           DS      2
TPpid           DS      2
TBank           DS      2
TChan           DS      2
TW              DS      2                       ;   and its wait channel
TWPid           DS      2
PendFind        DS      2                       ;   a finding to report
PendPid         DS      2
PendWhy         DS      2
TOdd            DS      2                       ;   a status no task state is
WCount          DS      2                       ; the wait panel: channels,
WTimer          DS      2                       ;   WCHAN_TIMER sleepers,
WKbdPid         DS      2                       ;   a WCHAN_KBD sleeper,
WI              DS      2                       ;   and its loops
WJ              DS      2
WN              DS      2
WV              DS      2
WChan           DS      NPROC*2
WCnt            DS      NPROC*2
WPids           DS      NPROC*8
LHead           DS      2                       ; the log panel: the ring's
LWrap           DS      2                       ;   head and wrap,
LStart          DS      2                       ;   the walk,
LLen            DS      2
LI              DS      2
LCount          DS      2                       ;   a counting pass,
LRows           DS      2
LSkip           DS      2                       ;   and the rows it skips
OwnBank         DS      2                       ; this block's bank
PoolPages       DS      4                       ; the banks panel's free pages
PoolPieces      DS      2                       ;   and pieces,
PoolNoEnd       DS      2                       ;   and no zero-size end
BySave          DS      4                       ; FmtBytes's operand,
ByTmp           DS      4                       ;   a product,
ByTenth         DS      2                       ;   and the tenths of a KB
PromptOn        DS      2                       ; the go-to prompt is open
PromptN         DS      2                       ;   digits typed
PromptVal       DS      4                       ;   their value
DevPtr          DS      4                       ; the devices panel: the table,
DevI            DS      2                       ;   the row's device,
DevOps          DS      2                       ;   its operations' offset
DevBank         DS      2                       ;   and bank,
DevWhy          DS      2                       ;   whether its owner was named,
DevOrd          DS      2                       ;   and the search for it
DevExtN         DS      2
DevJ            DS      2
DevLo           DS      2
RpCur           DS      2                       ; the report: the panel it was on
RpTop           DS      2                       ;   and its scroll,
RpTab           DS      2                       ;   the panel being saved,
RpI             DS      2                       ;   its row,
RpPos           DS      2                       ;   the bytes so far,
RpLines         DS      2                       ;   and lines,
RpFull          DS      2                       ;   and whether it ran out of room
Line            DS      COLS
Title           DS      COLS
Find            DS      COLS
KeyLine         DS      COLS
Blank           DS      COLS
Scr             DS      ROWS*COLS
Body            DS      BODY_MAX*COLS
Rpt             DS      RPT_MAX                 ; the saved report
