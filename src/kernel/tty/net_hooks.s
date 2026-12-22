;==============================================================================
; net_hooks.s - the loadable modules' seats at the deferred-work drain.
;
; Two modules have work an interrupt must leave for later: the network's netintr
; and the mouse's wakeups.  Both run where the tty bank's soft output work runs,
; at the sites that call _Tty_DrainOutPend: syscall exit, the idle loop, and
; _FarSh_LdYield.  No C is live at the first two.  At the third a module's may be
; (SYS_LDYIELD), waiting in a call it made, and fcc keeps nothing in the shared
; register file over a call.
; Both test one word.  The heartbeat sets it every 8th tick for netintr's timers,
; so a kernel with neither module loaded pays one line scan that many times a
; second.
;
; A module reaches these slots from the live kernel bank + 2, and takes that bank
; from SYS_KCALL's bank-0 JML cell.
;==============================================================================
_drainVec       DS      4*2             ; the seats, in the order they were
                                        ;   taken: an entry's offset, its bank

; _Net_SetSoft (KTTY_NET_SOFT) - ask for the next drain.  Safe from an interrupt:
; _Tty_DrainOutPend clears the summary before it looks.  Clobbers A.
_Net_SetSoft    MX      %00
                LDA     #1
_ctp080         STAL    _kTtyOutAny
                RTL

; _Net_Hook (KTTY_NET_HOOK) - A = the entry's offset, X = its bank.  The entry is
; called with DBR = this bank and kernel C's page in D, keeps neither, and RTLs.
_Net_Hook       MX      %00
                PHB
                PHK
                PLB
                LDY     #0
                PHA
                LDA     |_drainVec+2
                BEQ     @nh_free
                LDY     #4
@nh_free        PLA
                STA     |_drainVec,Y
                TXA
                STA     |_drainVec+2,Y
                PLB
                RTL

; _Net_TtDrain (slot 39) - kc_ttdrain, then the entries that have been hooked.
; A = lines restarted, kc_ttdrain's answer, which the core's probes read.  DBR is
; this bank: KTTY_KC_ENTER set it.
_Net_TtDrain    MX      %00
                PHK
                PEA     @ret-1
                JMP     kc_ttdrain
@ret            PHA
                JSR     Scr_Tick
                LDX     #0
@seat           LDA     |_drainVec+2,X
                BEQ     @next                   ; nobody's
                PHX
                PHK
                PEA     @back-1
                SEP     #$20
                MX      %10
                LDA     |_drainVec+2,X
                PHA
                REP     #$20
                MX      %00
                LDA     |_drainVec,X
                DEC
                PHA
                RTL
@back           PHK
                PLB
                PLX
@next           CPX     #4
                BEQ     @done
                LDX     #4
                BRA     @seat
@done           PLA
                RTL
