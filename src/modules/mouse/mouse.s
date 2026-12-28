;==============================================================================
; SPDX-License-Identifier: BSD-2-Clause
; SPDX-FileCopyrightText: Copyright (c) 2026 flux and the FGX contributors
; FGX-Provenance: 4.4BSD-Lite2 sys/sparc/dev/ms.c
;   A port in 65816 assembly of ms.c (the mouse driver) and event.c (the
;   Firm_event queue under it), vendor/4.4BSD-Lite2/sys/sparc/dev.  Original
;   work:
;   Copyright (c) 1992, 1993 The Regents of the University of California.
;   All rights reserved.
;
; mouse.mod - /dev/mouse, a stream of Firm_events from the IIgs's ADB mouse, and
; from the mice on the A2FPGA card's USB port.
;
; TWO HALVES, AS UPSTREAM'S.  ms_poll is ms_rint: at interrupt time it adds a
; sample to the softc and turns what changed into events.  ms_open, ms_read and
; the rest are ev_init, ev_read and ev_select, for the process that has the
; device open.
;
; THE ADB MICROCONTROLLER POLLS THE MOUSE AND LEAVES A SAMPLE IN ITS REGISTERS,
; so ms_poll looks once a tick, as a firmware heartbeat task of its own
; (Toolbox Reference, Miscellaneous Tool Set, SetHeartBeat).  The mouse adds up
; its movement until it is read, so nothing is lost between two looks.
;
; A WAKEUP IS MARKED AT THE INTERRUPT AND DONE BY ms_soft, which the kernel calls
; at the next syscall return or idle pass (src/kernel/tty/net_hooks.s): an
; interrupt must not walk the scheduler's table.
;
; THE SPEED IS APPLIED HERE, to each sample, so that one number, sysctl(3)'s
; KERN_MOUSESPEED, holds for every program: a mouse that moves further in a tick
; counts for more.  Upstream has no such thing, and neither has SunOS's ms.c: its
; window system does this, ws_scale_event() (sys/sunwindowdev/ws_interrupt.c of
; 4.1.3).  A table of ceilings and factors, and each axis by itself, are its idea;
; none of its source is here.
;
; THE CARD'S MICE COME AS EVENTS, which its microcontroller sends and the card keeps,
; eight of them, until ms_card takes them (a2fpga/mcu/PROTOCOL.md, "The USB port").
; Their movement is the ADB mouse's seven bits, so both go through _Ms_Add.  Each
; mouse has its own word of buttons (4 left, 2 middle, 1 right, as a Mouse
; Systems mouse numbers them), and ms_mb is what is down on either.
;
; WHILE NOBODY HAS THE DEVICE OPEN THE CONSOLE HAS THE EVENTS: conmouse.mod, if it is
; loaded, which finds mouse_ops and puts its own entry into ms_console.  ms_soft
; calls that in place of the wakeup, and ms_open calls it first, to put its pointer
; away.
;==============================================================================

                PUT     modplace.s
                ORG     MODP_ORG

                PUT     ../../../include/config.s
                PUT     ../../../include/devnodes.s     ; DEVNODE_MOUSE
                PUT     ../../../include/errno.s
                PUT     ../../../include/chardev.s      ; CDF_*, COPS_*, UIO_*
                PUT     ../../../include/modules.s      ; KSVC_*
                PUT     ../../../include/kernel.s       ; WCHAN_MOUSE
                PUT     ../../../include/fs.s           ; FCB_CdFlags
                PUT     ../../../include/vfs_equ.s      ; VFS_IO_NDELAY
                PUT     ../../../include/socket.s       ; FIONBIO
                PUT     ../../../include/dpmap.s        ; _libcTmp2
                PUT     ../../../include/ktty.s         ; KTTY_NET_HOOK
                PUT     kernel_exports.s

                MX      %00

; The ADB registers (Hardware Reference, chapter 6), long: an interrupt's data
; bank is ours.
KMSTATUS        EQU     $E0C027         ; bit 7: a sample is waiting
                                        ; bit 1: the next read is Y
MOUSEDATA       EQU     $E0C024         ; X, then Y: bit 7 the button, 0 when
                                        ;   it is down; bits 0-6 the movement

; The card.  Interrupt time leaves its register file's index alone: only mod_init
; writes it.
CARD_STATUS     EQU     $E0C0B5         ; reads: bit 3 an event waits, bit 0 is 1
CARD_WAITS      EQU     $09             ;   with a mailbox.  Writes: drop it
CARD_DROP       EQU     $04
CARD_EVENT      EQU     $E0C0BF         ; its next byte, of 8.  EV_MOUSE: buttons, right, down
CARD_INDEXLO    EQU     $E0C0B7
CARD_INDEXHI    EQU     $E0C0BC
CARD_REG        EQU     $E0C0BD
CARD_FEATURES   EQU     $0011
CARD_MAILBOX    EQU     $20
EV_MOUSE        EQU     2
EV_STICKS       EQU     3               ; a game controller's: which in the low bits of
EV_REST         EQU     4               ;   byte 1, and of EV_STICKS buttons in 2 and 3
EV_QUEUED       EQU     8
PAD_TICKS       EQU     240             ; each says all it has once a second at least
USB_SLOWER      EQU     2               ; a USB mouse's speed is this much below the one
                                        ;   that is set: at 5, where the machine
                                        ;   starts, 3 is right for one (by hand)

; struct firm_event, toolchain/include/machine/vuid_event.h.
FE_ID           EQU     0
FE_PAD          EQU     2
FE_VALUE        EQU     4
FE_SEC          EQU     6
FE_USEC         EQU     10
FE_SIZE         EQU     14
MS_LEFT         EQU     $7F20           ; MS_MIDDLE and MS_RIGHT follow
LOC_X_DELTA     EQU     $7F80
LOC_Y_DELTA     EQU     $7F81
VKEY_DOWN       EQU     1
VUIDSFORMAT     EQU     $7601           ; _IOW('v', 1, int), the low 16 bits
VUIDGFORMAT     EQU     $7602           ; _IOR('v', 2, int)
VUID_FIRM_EVENT EQU     1

EV_QSIZE        EQU     64              ; events; upstream's 256 "may need
EV_QBYTES       EQU     EV_QSIZE*FE_SIZE ;   tuning".  Half a second of movement
                ERR     EV_QBYTES-MSOPS_QBYTES

mouse_bss       EQU     0

mouse_hdr       ASC     'FGXM'                          ; +0  magic
                DFB     <MODP_ORG                       ; +4  load lo
                DFB     >MODP_ORG                       ; +5  load mid
                DFB     ^MODP_ORG                       ; +6  load hi
                DFB     $02                             ; +7  header format version
                DA      mod_init-$050000                ; +8  entry offset
                DA      mouse_end-mouse_text            ; +10 text bytes
                DA      mouse_bss                       ; +12 bss bytes
                DA      mouse_vtdir-mouse_text          ; +14 vtdir offset
mouse_modname   ASC     'mouse'                         ; +16 module name
                DS      16-*+mouse_modname              ;     NUL-pad to 16 bytes
                DA      $0000                           ; +32 module version
                DA      KERN_BUILD_ID                   ; +34 kernel build identity
                DS      4                               ; +36 reserved

mouse_text      EQU     *

mouse_vtdir     ASC     'VTDR'
                DA      VT_MOUSE
                DA      mouse_ops-mouse_text
                DA      $0000                           ; VT_END

; What conmouse.mod uses, by offsets in this bank (include/modules.s, MSOPS_*).
mouse_ops       DA      ms_console+1                    ; its entry goes here,
                DA      ms_hasconsole                   ;   and then 1 here
                DA      ev_q
                DA      ev_get
                DA      ev_put
                DA      ms_due                          ; ticks until it is called
                DA      ms_pads                         ; and what cardmcu.mod does

;==============================================================================
; mod_init - MX %00, DBR = kernel bank.  Register /dev/mouse, then give the
; firmware the heartbeat task.
;==============================================================================
mod_init        MX      %00
                PHB
                SEP     #$30
                MX      %11
                LDA     1,S                     ; the kernel's bank
                PHK
                PLB                             ; DBR = our bank
                STA     ms_kbank
                CLC
                ADC     #2                      ; the tty bank, before the first
                STA     |ms_there+3             ;   interrupt can want it
                PHK
                PLA
                LDX     #2
@mi_spL         STA:    ms_ops,X
                INX
                INX
                INX
                CPX     #21                     ; 7 filled slots x 3 B
                BCC     @mi_spL
                REP     #$30
                MX      %00
                PHB                             ; is there a card with a mailbox?
                JSR     _Ms_KBank
                LDX     _kCardC0B0              ; a2fcon.mod has it, and it is open
                PLB
                CPX     #0
                BEQ     @mi_nocard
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
                STA     ms_mail
                REP     #$20
                MX      %00
@mi_nocard      LDA     #mouse_name
                LDX     #ms_ops
                LDY     #{{CDF_RECORD+CDF_FIXED+{DEVNODE_MOUSE*4}}*256}+0
                JSL     MOD_REGISTERCHARDEV
                LDX     #regfail_msg
                BCC     @mi_log

                PHP
                SEI                             ; the queue is an interrupt's
                SEP     #$20
                MX      %10
                PHK
                PLA
                REP     #$30
                MX      %00
                AND     #$00FF
                PHA                             ; the task, a long pointer
                LDA     #ms_hb
                PHA
                LDX     #$1203                  ; _SetHeartBeat
                JSL     $E10000
                LDX     #regok_msg
                BCC     @mi_hbok
                LDX     #hbfail_msg
@mi_hbok        PLP
                MX      %00
                PHX
                SEP     #$20
                MX      %10
                LDA     ms_kbank
                CLC
                ADC     #2                      ; the tty bank
                STA     |@mi_hook+3
                PHK
                PLA
                REP     #$20
                MX      %00
                AND     #$00FF
                TAX
                LDA     #ms_soft
@mi_hook        JSL     KTTY_NET_HOOK           ; a seat at the drain
                PLX
@mi_log         JSL     SYS_MODLOG
                PLB
                SEC
                RTL

;==============================================================================
; ms_hb - the heartbeat task: a link, a count, a signature, then the code the
; firmware calls (src/kernel/toolbox.s describes the node).
;==============================================================================
ms_hb           DA      0,0                     ; the firmware's link
ms_hbcnt        DA      1                       ; MODBANK-OK.  every tick
                HEX     5AA5                    ; the signature
                MX      %11
                PHP
                REP     #$30
                MX      %00
                PHB
                PHK
                PLB                             ; DBR = our bank
                LDA     #1                      ; again at the next tick
                STA     ms_hbcnt
                JSR     ms_poll
                JSR     ms_card
                LDA     ms_due                  ; the console asked to be called
                BEQ     @hb_done
                DEC
                STA     ms_due
                BNE     @hb_done
                JSR     _Ms_Wake
@hb_done        PLB
                PLP
                RTL

;------------------------------------------------------------------------------
; ms_card - ms_rint for the mice on the card, and what the game controllers do kept
; for /dev/joy0 and joy1.  At interrupt time, DBR = our bank.  Everything that waits is
; taken, whether or not a device is open.
;------------------------------------------------------------------------------
ms_card         MX      %00
                LDA     ms_mail
                BEQ     @mc_out
                JSR     _Ms_Quiet
                PHB
                JSR     _Ms_KBank
                LDX     _kCardC0B0              ; its registers are open
                PLB
                CPX     #0
                BEQ     @mc_out
                LDY     #EV_QUEUED              ; no more, whatever a card says
@mc_next        SEP     #$20
                MX      %10
                LDAL    CARD_STATUS
                AND     #CARD_WAITS
                CMP     #CARD_WAITS
                BNE     @mc_done
                LDX     #0
@mc_byte        LDAL    CARD_EVENT
                STA     ms_event,X
                INX
                CPX     #8
                BCC     @mc_byte
                LDA     #CARD_DROP
                STAL    CARD_STATUS
                LDA     ms_event
                CMP     #EV_MOUSE
                BNE     @mc_pad
                LDA     ms_event+2
                STA     ms_xb
                LDA     ms_event+3
                STA     ms_yb
                LDA     ms_event+1
                REP     #$20
                MX      %00
                AND     #$0007
                STA     ms_usb
                PHY
                JSR     ms_there
                LDA     ms_ready
                ORA     ms_hasconsole
                BEQ     @mc_shut
                LDA     #USB_SLOWER
                STA     ms_slower
                JSR     _Ms_Add
                STZ     ms_slower
@mc_shut        PLY
                BRA     @mc_more
@mc_pad         REP     #$20
                MX      %00
                JSR     _Ms_Pad
@mc_more        DEY
                BNE     @mc_next
@mc_done        REP     #$20
                MX      %00
@mc_out         RTS

;------------------------------------------------------------------------------
; _Ms_Quiet - a tick: a game controller of which nothing is heard for PAD_TICKS is
; not there, and holds no button.
;------------------------------------------------------------------------------
_Ms_Quiet       MX      %00
                LDX     #MSP_SIZE               ; the second, then the first
@mq_next        LDA     ms_pads+MSP_LEFT,X
                BEQ     @mq_other
                DEC
                STA     ms_pads+MSP_LEFT,X
                BNE     @mq_other
                STZ     ms_pads+MSP_STICKS,X
                STZ     ms_pads+MSP_REST,X
@mq_other       TXA
                SEC
                SBC     #MSP_SIZE
                TAX
                BEQ     @mq_next
                RTS

;------------------------------------------------------------------------------
; _Ms_Pad - keep ms_event if a game controller sent it.  Y is kept.
;------------------------------------------------------------------------------
_Ms_Pad         MX      %00
                LDA     ms_event
                AND     #$00FF
                SEC
                SBC     #EV_STICKS
                CMP     #EV_REST-EV_STICKS+1
                BCS     @pd_out
                ASL                             ; MSP_STICKS or MSP_REST
                ASL
                ASL
                STA     ms_val
                LDA     ms_event+1
                AND     #$0003
                CMP     #2
                BCS     @pd_out
                XBA                             ; its record: 0 or MSP_SIZE
                LSR
                LSR
                LSR
                TAX
                LDA     #PAD_TICKS
                STA     ms_pads+MSP_LEFT,X
                LDA     ms_val
                BNE     @pd_keep
                LDA     ms_pads+MSP_STICKS+2,X  ; held now and not before
                EOR     #$FFFF
                AND     ms_event+2
                ORA     ms_pads+MSP_PRESSED,X
                STA     ms_pads+MSP_PRESSED,X
@pd_keep        TXA
                CLC
                ADC     ms_val
                TAX
                LDA     ms_event
                STA     ms_pads,X
                LDA     ms_event+2
                STA     ms_pads+2,X
                LDA     ms_event+4
                STA     ms_pads+4,X
                LDA     ms_event+6
                STA     ms_pads+6,X
@pd_out         RTS
                ERR     MSP_SIZE-32

;------------------------------------------------------------------------------
; ms_poll - ms_rint for the ADB mouse.  At interrupt time, DBR = our bank.
;
; THE ORDER IS THE FIRMWARE REFERENCE'S (chapter 10, "Reading mouse position
; data"): bit 7 says a sample is there; bit 1 set says the next read is a Y
; whose X has gone, so one read is thrown away and the next sample is whole.
;
; A sample is taken from the registers whether or not the device is open, so
; that an open finds no old movement waiting: upstream's "Discard input if not
; ready".
;------------------------------------------------------------------------------
ms_poll         MX      %00
                SEP     #$20
                MX      %10
                LDAL    KMSTATUS
                BPL     @mp_none                ; no sample
                AND     #$02
                BEQ     @mp_whole
                LDAL    MOUSEDATA               ; a Y alone: drop it
                BRA     @mp_none
@mp_whole       LDAL    MOUSEDATA
                STA     ms_xb
                LDAL    MOUSEDATA
                STA     ms_yb
                AND     ms_xb                   ; a button that is down reads 0
                BPL     @mp_there
                LDA     ms_xb
                ORA     ms_yb
                AND     #$7F
                BEQ     @mp_still
@mp_there       REP     #$20
                MX      %00
                JSR     ms_there
                SEP     #$20
                MX      %10
@mp_still       LDA     ms_ready
                ORA     ms_hasconsole
                BNE     @mp_take
@mp_none        REP     #$20
                MX      %00
                RTS

@mp_take        MX      %10
                LDY     #0                      ; the buttons: Y has button 0,
                LDA     ms_yb                   ;   the only one on most ADB
                BMI     @mp_b1                  ;   mice, and X has button 1
                LDY     #4                      ; left
@mp_b1          LDA     ms_xb
                BMI     @mp_b2
                INY                             ; right
@mp_b2          STY     ms_adb
                REP     #$20
                MX      %00
                                                ; falls into _Ms_Add

;------------------------------------------------------------------------------
; _Ms_Add - a sample: ms_adb and ms_usb the buttons, ms_xb and ms_yb seven bits of
; movement each.  At interrupt time, DBR = our bank, MX %00.
;------------------------------------------------------------------------------
_Ms_Add         MX      %00
                LDA     ms_adb
                ORA     ms_usb
                STA     ms_mb
                ; "We add, rather than replace, deltas, so that if the event
                ; queue fills, we accumulate data for when it opens up again."
                PHB
                JSR     _Ms_KBank
                LDA     _kMouseSpeed            ; 1 to 9
                PLB
                CMP     #3                      ; 1 and 2 are the counts, whoever's
                BCC     @ma_speed
                SEC
                SBC     ms_slower
                CMP     #2
                BCS     @ma_speed
                LDA     #2
@ma_speed       DEC
                ASL
                ASL
                ASL
                ASL
                STA     ms_row                  ; its row of ms_speeds
                LDA     ms_xb
                JSR     _Ms_Delta
                CLC
                ADC     ms_dx
                BVS     @ma_y                   ; full for seconds: stop there
                STA     ms_dx
@ma_y           LDA     ms_yb                   ; both count down, a
                JSR     _Ms_Delta               ;   Firm_event up
                EOR     #$FFFF
                SEC
                ADC     ms_dy
                BVS     _Ms_Deliver
                STA     ms_dy
                                                ; falls into _Ms_Deliver

;------------------------------------------------------------------------------
; _Ms_Deliver - ms_rint's second half: "Deliver these events until we are out
; of changes or out of room.  As events get delivered, mark them `unchanged'."
; At interrupt time, DBR = our bank.
;------------------------------------------------------------------------------
_Ms_Deliver     MX      %00
                STZ     ms_any
                JSR     _Ms_Time
@md_btn         LDA     ms_mb
                EOR     ms_ub
                BEQ     @md_dx
                LDX     #4                      ; the first button that changed
                LDY     #MS_LEFT
                BIT     #4
                BNE     @md_one
                LDX     #2
                INY                             ; MS_MIDDLE
                BIT     #2
                BNE     @md_one
                LDX     #1
                INY                             ; MS_RIGHT
@md_one         STX     ms_bit
                LDA     ms_mb
                AND     ms_bit
                BEQ     @md_put                 ; 0 is VKEY_UP
                LDA     #VKEY_DOWN
@md_put         JSR     _Ms_Put
                BCC     @md_out
                LDA     ms_ub
                EOR     ms_bit
                STA     ms_ub
                BRA     @md_btn
@md_dx          LDA     ms_dx
                BEQ     @md_dy
                LDY     #LOC_X_DELTA
                JSR     _Ms_Put
                BCC     @md_out
                STZ     ms_dx
@md_dy          LDA     ms_dy
                BEQ     @md_out
                LDY     #LOC_Y_DELTA
                JSR     _Ms_Put
                BCC     @md_out
                STZ     ms_dy
@md_out         LDA     ms_any
                BEQ     @md_none
                JSR     _Ms_Wake
@md_none        RTS

; _Ms_Wake - EV_WAKEUP, marked: ms_soft does it at the next drain, and the running task
; is asked to yield there, as a key asks it.
_Ms_Wake        LDA     #1
                STA     ms_wake
                PHB
                JSR     _Ms_KBank
                LDA     #1
                STA     _kTtyOutAny
                STA     _kYieldReq
                STAL    KFGX_YIELD_MIRROR
                PLB
                RTS

; ms_console - conmouse.mod's entry.  A = 0: there are events, or ms_due has run out;
; A = 1: a program opens the mouse.  Any D; it keeps D and DBR.
ms_console      JSL     $000000                 ; its operand is conmouse.mod's
                RTS

;------------------------------------------------------------------------------
; ms_there - the screen stays on, or comes back (src/kernel/tty/scrblank.s).
;------------------------------------------------------------------------------
ms_there        JSL     KTTY_TOUCH              ; the bank byte is mod_init's
                RTS

;------------------------------------------------------------------------------
; ms_soft - EV_WAKEUP (event_var.h), performed: the drain calls this.  The
; kernel's routines want the running task's own kernel page in D.
;------------------------------------------------------------------------------
ms_soft         MX      %00
                PHB
                PHK
                PLB
                LDA     ms_wake
                BEQ     @mw_none                ; somebody else's drain
                STZ     ms_wake
                LDA     ms_ready
                BNE     @mw_user
                LDA     ms_hasconsole
                BEQ     @mw_none
                LDA     #0
                JSR     ms_console
                BRA     @mw_none
@mw_user        PHD
                LDAL    KFGX_CUR_KDP
                TCD
                LDA     ms_selpid               ; selwakeup
                LDY     ms_selcoll
                STZ     ms_selpid
                STZ     ms_selcoll
                LDX     #KSVC_SELWAKEUP
                JSL     SYS_KCALL
                LDA     #WCHAN_MOUSE            ; wakeup
                LDX     #KSVC_WAKEUP
                JSL     SYS_KCALL
                PLD
@mw_none        PLB
                RTL

;------------------------------------------------------------------------------
; _Ms_Put - ms_rint's NEXT, the event, and ADVANCE.
; In:  Y = id, A = value, ms_now the time.  Out: C=1 queued, C=0 no room.
;------------------------------------------------------------------------------
_Ms_Put         MX      %00
                STA     ms_val
                LDX     ev_put
                TXA
                CLC
                ADC     #FE_SIZE
                CMP     #EV_QBYTES
                BCC     @mu_nowrap
                LDA     #0
@mu_nowrap      CMP     ev_get
                BEQ     @mu_full
                STA     ms_next
                TYA
                STA:    ev_q+FE_ID,X
                STZ:    ev_q+FE_PAD,X
                LDA     ms_val
                STA:    ev_q+FE_VALUE,X
                LDA     ms_now
                STA:    ev_q+FE_SEC,X
                LDA     ms_now+2
                STA:    ev_q+FE_SEC+2,X
                LDA     ms_now+4
                STA:    ev_q+FE_USEC,X
                LDA     ms_next                 ; the event is whole: show it
                STA     ev_put
                STA     ms_any                  ; non-zero, but for a wrap
                INC     ms_any
                SEC
                RTS
@mu_full        CLC
                RTS

;------------------------------------------------------------------------------
; _Ms_Delta - a data register's seven-bit movement, as a word, times the factor
; of the first ceiling in ms_row that it does not pass.  Clobbers X and Y.
;------------------------------------------------------------------------------
_Ms_Delta       MX      %00
                AND     #$007F
                CMP     #$0040
                BCC     @me_pos
                ORA     #$FF80
                STA     ms_val
                EOR     #$FFFF                  ; how far, whichever way
                INC
                BRA     @me_far
@me_pos         STA     ms_val
@me_far         LDX     ms_row
@me_step        CMP     ms_speeds,X
                BCC     @me_have
                BEQ     @me_have
                INX
                INX
                INX
                INX
                BRA     @me_step
@me_have        LDA     ms_speeds+2,X
                STA     ms_fac
                LDA     #0
@me_mul         LSR     ms_fac
                BCC     @me_even
                CLC
                ADC     ms_val
@me_even        ASL     ms_val
                LDY     ms_fac
                BNE     @me_mul
                RTS

; The speeds: four ceilings, in counts a tick, each with the factor up to it.
MS_TOP          EQU     $FFFF
ms_speeds       DA      MS_TOP,1,0,0,0,0,0,0    ; MODBANK-OK.  1: the mouse's own
                DA      MS_TOP,2,0,0,0,0,0,0    ; 2
                DA      1,2,4,4,10,8,MS_TOP,12  ; 3
                DA      1,3,3,6,8,12,MS_TOP,20  ; 4
                DA      1,4,3,10,6,20,MS_TOP,32 ; 5, at the start
                DA      1,5,3,13,6,26,MS_TOP,40 ; 6
                DA      1,6,3,16,5,32,MS_TOP,50 ; 7
                DA      1,8,3,20,5,40,MS_TOP,64 ; 8
                DA      1,10,3,25,5,50,MS_TOP,80 ; 9

;------------------------------------------------------------------------------
; _Ms_Time - `time' into ms_now: the seconds, and the fraction in 256ths, a
; fifteenth of a tick.  _Ms_Usec makes microseconds of it when it is read.
;------------------------------------------------------------------------------
_Ms_Time        MX      %00
                PHB
                JSR     _Ms_KBank
                LDA     _kTodFrac+2
                LDX     _kTodSec
                LDY     _kTodSec+2
                PLB
                STX     ms_now
                STY     ms_now+2
                XBA
                AND     #$00FF
                STA     ms_now+4
                RTS

; _Ms_KBank - DBR = the kernel's bank.  From our own; clobbers A.
_Ms_KBank       MX      %00
                SEP     #$20
                MX      %10
                LDA     ms_kbank
                PHA
                PLB
                REP     #$20
                MX      %00
                RTS

;==============================================================================
; CharDev_Ops.  DBR = the kernel's bank, D = the kernel's page; each RTLs.
;==============================================================================

;------------------------------------------------------------------------------
; ms_open - msopen and ev_init: one opener, an empty queue.
;------------------------------------------------------------------------------
ms_open         MX      %00
                PHB
                PHK
                PLB
                LDA     ms_ready
                BNE     @mo_busy
                LDA     ms_hasconsole
                BEQ     @mo_start
                LDA     #1
                JSR     ms_console
@mo_start       PHP
                SEI
                JSR     _Ms_Empty
                INC     ms_ready                ; "start accepting events"
                PLP
                PLB
                SEC
                RTL
@mo_busy        PLB
                LDA     #EBUSY
                CLC
                RTL

;------------------------------------------------------------------------------
; ms_close - msclose: "stop accepting events".  The registry calls it at the
; last close.
;------------------------------------------------------------------------------
ms_close        MX      %00
                PHB
                PHK
                PLB
                PHP
                SEI
                STZ     ms_ready
                JSR     _Ms_Empty
                PLP
                PLB
                SEC
                RTL

; _Ms_Empty - no events, and no movement left over.  With interrupts off.
_Ms_Empty       MX      %00
                STZ     ev_get
                STZ     ev_put
                STZ     ms_dx
                STZ     ms_dy
                STZ     ms_due
                RTS

; The per-byte slots.  CDF_RECORD sends every read through d_read; a write is
; mswrite, which refuses it.
ms_byte         MX      %00
                LDA     #ENOTSUP                ; EOPNOTSUPP's number
                CLC
                RTL

;------------------------------------------------------------------------------
; ms_read - d_read: ev_read.
;
; In:  a frame, 9,S uio offset, 11,S uio bank, 13,S flag (klog.mod's
;      klog_dread has the arithmetic).
; Out: C=1 + A = 0, or C=0 + A = errno.
;
; WHOLE EVENTS ONLY, an FGX divergence: upstream rounds the count UP, so a read
; whose size is not a multiple of an event's ends with part of one, and the
; rest of that one is lost.
;------------------------------------------------------------------------------
ms_read         MX      %00
                LDA     9,S
                STA     _libcTmp0
                SEP     #$20
                MX      %10
                LDA     11,S
                STA     _libcTmp0+2
                REP     #$30
                MX      %00
                LDY     #UIO_RESID              ; "Make sure we can return at
                LDA     [_libcTmp0],Y           ;   least 1."
                CMP     #FE_SIZE
                BCS     @mr_wait
                LDA     #EMSGSIZE
                CLC
                RTL

@mr_wait        SEI                             ; splev: no event between the
                JSR     _Ms_Run                 ;   test and the sleep
                BNE     @mr_have
                LDA     13,S
                AND     #VFS_IO_NDELAY
                BNE     @mr_again
                LDA     #WCHAN_MOUSE
                LDX     #KSVC_SLEEP
                JSL     SYS_KCALL               ; opens the interrupts
                REP     #$30
                MX      %00
                LSR     A                       ; A = 1: a signal
                BCC     @mr_wait
                LDA     #EINTR
                CLC
                RTL
@mr_again       CLI
                LDA     #EWOULDBLOCK
                CLC
                RTL

@mr_have        CLI
                ; The uio from the frame, not from _libcTmp0: if this slept,
                ; another task has had that.
                LDA     9,S
                STA     _libcTmp2
                SEP     #$20
                MX      %10
                LDA     11,S
                STA     _libcTmp2+2
                REP     #$30
                MX      %00
@mr_loop        JSR     _Ms_Run
                BEQ     @mr_done
                PHA                             ; 1,S = n, the run
                LDY     #UIO_RESID
                LDA     [_libcTmp2],Y
                CMP     1,S
                BCS     @mr_move
                TAY                             ; less room than that: as many
@mr_mod         CMP     #FE_SIZE                ;   whole events as fit
                BCC     @mr_rem
                SBC     #FE_SIZE
                BRA     @mr_mod
@mr_rem         STA     1,S
                TYA
                SEC
                SBC     1,S
                STA     1,S
                BEQ     @mr_full
@mr_move        LDA     1,S
                JSR     _Ms_Uio                 ; A = errno
                TAY
                PLA                             ; "ev_get = (ev_get + cnt) %
                PHB                             ;   EV_QSIZE", error or not
                PHK
                PLB
                CLC
                ADC     ev_get
                CMP     #EV_QBYTES
                BCC     @mr_get
                LDA     #0
@mr_get         STA     ev_get
                PLB
                TYA
                BEQ     @mr_loop
                CLC                             ; uiomove's errno
                RTL
@mr_full        PLA
@mr_done        LDA     #0
                SEC
                RTL

;------------------------------------------------------------------------------
; _Ms_Run - the events waiting that lie together: A = their bytes, and the Z
; flag.  0 is an empty queue.  Either bank may be DBR.
;------------------------------------------------------------------------------
_Ms_Run         MX      %00
                PHB
                PHK
                PLB
                LDA     ev_put
                SEC
                SBC     ev_get
                BCS     @mn_out
                LDA     #EV_QBYTES              ; it wraps: up to the end
                SEC
                SBC     ev_get
@mn_out         PLB
                CMP     #0
                RTS

;------------------------------------------------------------------------------
; _Ms_Uio - give the first A bytes of events their microseconds, then
; uiomove(them, A, uio) in vfs.mod.  _libcTmp2 is the uio.  Out: A = errno.
; The call is mem.mod's _Mem_Uio.
;------------------------------------------------------------------------------
_Ms_Uio         MX      %00
                PHB
                PHK
                PLB
                STA     ms_n
                CLC
                ADC     ev_get
                STA     ms_lim
                LDX     ev_get
@mv_usec        JSR     _Ms_Usec
                TXA
                CLC
                ADC     #FE_SIZE
                TAX
                CPX     ms_lim
                BCC     @mv_usec
                PLB                             ; the kernel's bank

                LDA     #VT_VFSCORE
                LDX     #KSVC_FINDVTABLE
                JSL     SYS_KCALL               ; C=1 + A = voffset, X.lo = bank
                BCS     @mv_have
                LDA     #ENXIO                  ; no vfs.mod: nothing moves bytes
                RTS
@mv_have        CLC
                ADC     #VFSCORE_Uiomove
                TAY                             ; the slot's offset in vfs.mod
                PHB                             ; the kernel's bank, for the exit
                SEP     #$20
                MX      %10
                TXA
                PHA
                PLB                             ; DBR = vfs.mod
                REP     #$30
                MX      %00
                LDA     |$0000,Y                ; uiomove's offset there
                TAY
                PHD                             ; and the kernel's page
                ; uiomove(cp, n, uio): the uio, then n, then cp, last first.
                LDA     _libcTmp2+2
                AND     #$00FF
                PHA                             ; uio bank
                LDA     _libcTmp2
                PHA                             ; uio offset
                PHB                             ; keep vfs.mod's bank as DBR
                PHK
                PLB
                LDA     ms_n
                LDX     ev_get
                PLB
                PHA                             ; n
                SEP     #$20
                MX      %10
                PHK
                PLA
                REP     #$30
                MX      %00
                AND     #$00FF
                PHA                             ; cp bank
                TXA
                CLC
                ADC     #ev_q
                PHA                             ; cp offset
                LDA     #FGX_DP_KERNELC
                TCD                             ; fcc's register file, for C
                PHK
                PEA     msret_uio-1
                PHB                             ; vfs.mod's bank
                DEY
                PHY                             ; uiomove - 1
                RTL                             ; PILECALL
msret_uio       TAY                             ; park the errno
                TSC
                CLC
                ADC     #10                     ; the arguments
                TCS
                PLD
                PLB
                TYA
                RTS

;------------------------------------------------------------------------------
; _Ms_Usec - the event at X: its 256ths of a second into microseconds, as
; f * 15625 / 4.  DBR = our bank.  Keeps X.
;------------------------------------------------------------------------------
_Ms_Usec        MX      %00
                LDA:    ev_q+FE_USEC,X
                XBA                             ; f's bits, the top one first
                STA     ms_mul
                STZ     ms_p
                STZ     ms_p+2
                LDY     #8
@ms_bit         ASL     ms_p
                ROL     ms_p+2
                ASL     ms_mul
                BCC     @ms_next
                LDA     ms_p
                CLC
                ADC     #15625
                STA     ms_p
                BCC     @ms_next
                INC     ms_p+2
@ms_next        DEY
                BNE     @ms_bit
                LSR     ms_p+2
                ROR     ms_p
                LSR     ms_p+2
                LDA     ms_p
                ROR
                STA:    ev_q+FE_USEC,X
                LDA     ms_p+2
                STA:    ev_q+FE_USEC+2,X
                RTS

;------------------------------------------------------------------------------
; ms_ioctl - msioctl: VUIDGFORMAT and VUIDSFORMAT, and FIONBIO, which upstream
; leaves to its ioctl(2) and FGX to the driver.
;   In: the command and its argument, a pointer, in the _Sys_Ioctl* cells.
;------------------------------------------------------------------------------
ms_ioctl        MX      %00
                LDA     _Sys_IoctlArgLo
                STA     _libcTmp2
                SEP     #$20
                MX      %10
                LDA     _Sys_IoctlArgBank
                STA     _libcTmp2+2
                REP     #$20
                MX      %00
                LDA     _Sys_IoctlCmd
                CMP     #VUIDGFORMAT
                BEQ     @mc_get
                CMP     #VUIDSFORMAT
                BEQ     @mc_set
                CMP     #FIONBIO
                BEQ     @mc_nbio
                LDA     #ENOTTY
                CLC
                RTL
@mc_get         LDA     #VUID_FIRM_EVENT        ; "we only do firm_events"
                STA     [_libcTmp2]
                BRA     @mc_ok
@mc_set         LDA     [_libcTmp2]
                CMP     #VUID_FIRM_EVENT
                BEQ     @mc_ok
                LDA     #EINVAL
                CLC
                RTL
@mc_nbio        LDA     [_libcTmp2]
                CMP     #1                      ; C = it is not 0
                SEP     #$20
                MX      %10
                LDY     #FCB_CdFlags
                LDA     [_fcbPtr],Y
                AND     #$FF-FCB_CDF_NONBLK
                BCC     @mc_put
                ORA     #FCB_CDF_NONBLK
@mc_put         STA     [_fcbPtr],Y
                REP     #$20
                MX      %00
@mc_ok          SEC
                RTL

;------------------------------------------------------------------------------
; ms_select - msselect: ev_select, with selrecord (4.4BSD kern/sys_generic.c)
; in it.  Readable when an event waits; "always fails => never blocks" for a
; write.  ms_soft wakes the selector recorded here.
;   Out: A = the POLL* mask, C=1.
;------------------------------------------------------------------------------
ms_select       MX      %00
                JSR     _Ms_Run
                BEQ     @ml_record
                LDA     #POLLIN+POLLOUT
                SEC
                RTL
@ml_record      PHB
                PHK
                PLB
                LDA     ms_selpid
                BEQ     @ml_take
                LDX     #KSVC_SELWAITING
                JSL     SYS_KCALL
                CMP     #0
                BEQ     @ml_take                ; it no longer waits
                LDA     #1                      ; SI_COLL: two of them
                STA     ms_selcoll
                BRA     @ml_none
@ml_take        LDY     #1
                LDX     #KSVC_SELRECORD
                JSL     SYS_KCALL
                STA     ms_selpid
@ml_none        PLB
                LDA     #POLLOUT
                SEC
                RTL

;==============================================================================
; The vtable: nine 3-byte slots (include/chardev.s); mod_init patches the banks.
;==============================================================================
ms_ops          DFB     <ms_open,>ms_open,^ms_open
                DFB     <ms_close,>ms_close,^ms_close
                DFB     <ms_byte,>ms_byte,^ms_byte
                DFB     <ms_byte,>ms_byte,^ms_byte      ; mswrite
                DFB     <ms_ioctl,>ms_ioctl,^ms_ioctl
                DFB     <ms_select,>ms_select,^ms_select
                DFB     <ms_read,>ms_read,^ms_read
                DFB     0,0,0                   ; d_write: none
                DFB     0,0,0                   ; d_stop: nothing in flight
mouse_name      ASC     'mouse',00

regok_msg       ASC     '/dev/mouse ready',00
regfail_msg     ASC     'chardev registration failed',00
hbfail_msg      ASC     'no heartbeat task: /dev/mouse will be silent',00

; This module's own data.  MODBANK-OK marks a cell that is reached only between
; a PHK/PLB and its PLB, or from ms_hb or ms_soft, which set the bank first.
;
; ms_softc.
ms_kbank        DS      2       ; MODBANK-OK.  the kernel's bank
ms_ready        DS      2       ; MODBANK-OK.  open: "event queue is ready"
ms_slower       DS      2               ; MODBANK-OK.  USB_SLOWER for a card's sample, or 0
ms_hasconsole   DS      2               ; MODBANK-OK.  ms_console is there to call
ms_due          DS      2               ; MODBANK-OK.  ticks until it wants to be, or 0
ms_adb          DS      2               ; MODBANK-OK.  the ADB mouse's buttons
ms_usb          DS      2               ; MODBANK-OK.  the card's mice's
ms_mail         DS      2               ; MODBANK-OK.  the card has a mailbox, or 0
ms_event        DS      8               ; MODBANK-OK.  the event being taken
ms_pads         DS      MSP_SIZE*2      ; MODBANK-OK.  MSOPS_PADS
ms_mb           DS      2       ; MODBANK-OK.  mouse button state
ms_ub           DS      2       ; MODBANK-OK.  user button state
ms_dx           DS      2       ; MODBANK-OK.  movement not yet queued
ms_dy           DS      2       ; MODBANK-OK
ms_wake         DS      2       ; MODBANK-OK.  ms_soft has a wakeup to do
ms_selpid       DS      2       ; MODBANK-OK.  si_pid: the note of who selects on it, or 0
ms_selcoll      DS      2       ; MODBANK-OK.  SI_COLL: more than one does
; The interrupt half's.
ms_xb           DS      1       ; MODBANK-OK.  the sample; the two are read as words
ms_yb           DS      2       ; MODBANK-OK
ms_row          DS      2       ; MODBANK-OK.  the speed's row of ms_speeds
ms_fac          DS      2       ; MODBANK-OK.  its factor, shifted out
ms_any          DS      2       ; MODBANK-OK.  something was queued
ms_bit          DS      2       ; MODBANK-OK.  the button being delivered
ms_val          DS      2       ; MODBANK-OK
ms_next         DS      2       ; MODBANK-OK
ms_now          DS      6       ; MODBANK-OK.  seconds, and 256ths of one
; The reader's; there is one.
ms_n            DS      2       ; MODBANK-OK
ms_lim          DS      2       ; MODBANK-OK
ms_mul          DS      2       ; MODBANK-OK
ms_p            DS      4       ; MODBANK-OK
; struct evvar: byte offsets in the queue, not indices.
ev_get          DS      2       ; MODBANK-OK.  the reader's
ev_put          DS      2       ; MODBANK-OK.  the interrupt's
ev_q            DS      EV_QBYTES ; MODBANK-OK

mouse_end       EQU     *

                ERR     mouse_hdr-MODP_ORG
                ERR     mouse_end-MODP_ORG+mouse_bss/MODP_LIMIT
