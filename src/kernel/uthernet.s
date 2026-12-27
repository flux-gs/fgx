;==============================================================================
; uthernet.s - Uthernet II (WIZnet W5100): the boot card scan, each card's
; bring-up, and the interrupt handler they share.
;
; The Uthernet II exposes the W5100 indirect-bus interface in the slot I/O
; space: base = (slot<<4)+$84, so slot 1's Mode Register (MR) = $E0C094.
; (FGX I/O rule: bank $E0, never $00.)  Detection = WIZnet's reset signature
; (ported from examples/hdtelnet/hdtelnet.s wizinit2/slotdet) and two readbacks
; more, against an empty slot's floating bus (_W5_IsCard):
;   1. write MR=$80 (reset) -> the chip auto-clears MR to $00;
;   2. write MR=$01 (indirect) -> reads back $01;
;   3. write MR=$03 (indirect + addr auto-increment) -> reads back $03;
;   4. MR reads $03 a second time.
; A non-W5100 device fails one of these.
;
; EVERY CARD IN THE MACHINE IS DRIVEN.  _ScanSlots lists them in slot order in
; the card table below, and a card's place in that list is its NUMBER: card 0
; is the network modules' wz0, card 1 their wz1.  Every chip access here is
; indexed by the card's BUS INDEX, X = slot<<4, against the slot-0 addresses
; W5_MR0..W5_DAT0, so one body of code serves a card in any slot and nothing in
; the kernel is patched to a slot.  (bpf.mod still binds its own fixed-address
; sites to card 0, through _u2Slot: src/modules/bpf/bpf.s _W5_PatchSlot.)
;==============================================================================

W5_MR0          EQU     $E0C084         ; W5100 Mode Register at slot 0; X adds slot<<4
W5_ARH0         EQU     $E0C085         ; W5100 indirect address, high byte
W5_ARL0         EQU     $E0C086         ; W5100 indirect address, low byte
W5_DAT0         EQU     $E0C087         ; W5100 indirect data (auto-increments addr)
SLTROMSEL       EQU     $E0C02D         ; slot select: bit n=1 -> slot n peripheral
                                        ; card (vs IIgs internal port); gates $C0nX I/O

U2_MAXCARDS     EQU     6               ; the card table's rows; a card past them is not listed

;------------------------------------------------------------------------------
; _ProbeUthernet2 - bring up every card the scan listed, in card order
; (_W5_ProbeCard), having registered the one interrupt handler they share.  A
; machine with no card registers nothing and says nothing.
;
; ONE HANDLER SERVES EVERY CARD: _Uthernet2_ISR walks the card table, so the SIM
; registry (SIM_GENERIC_MAX entries) spends one entry on the network however
; many cards there are.  It is registered before any card is up, and that is
; safe: the scan left every card locked, and the handler passes over a locked
; card.  Registered ONCE on purpose -- _Sim_InstallGeneric is NOT idempotent.
;
; MX %00 in/out (PHP/PLP).  Clobbers A, X, Y.
;------------------------------------------------------------------------------
_ProbeUthernet2 MX      %00
                PHP
                PHB
                PHK
                PLB                             ; DBR = kernel bank, for the card table
                REP     #$30
                MX      %00
                LDA     |_u2NCards
                AND     #$00FF
                BEQ     @pu_done                ; _ScanSlots found no W5100 anywhere
                ; Register _Uthernet2_ISR as a non-SCC generic source.
                ; RELOC: the handler runs at the LIVE kernel bank, not the baked
                ; ^_Uthernet2_ISR ($02 = assembly ORG).  Pass PHK (running kernel
                ; bank) as the SIM handler bank, else the dispatcher JMLs to
                ; $02:offset (empty after the direct kernel load) -> wild crash
                ; into ROM on the first W5100 IRQ (the boot IRQ self-test).
                ; Behaviour-identical at clean boot (PHK = $02).
                SEP     #$20
                MX      %10
                PHK
                PLA                             ; A.lo = live kernel bank
                REP     #$20
                MX      %00
                AND     #$00FF
                TAY                             ; Y.lo = handler bank = live kernel bank
                LDA     #_Uthernet2_ISR         ; 16-bit handler offset
                JSR     _Sim_InstallGeneric     ; C ignored (registry has room)
                STZ     |_u2ProbeN
@pu_loop        JSR     _W5_ProbeCard
                INC     |_u2ProbeN
                LDA     |_u2NCards
                AND     #$00FF
                CMP     |_u2ProbeN
                BNE     @pu_loop
@pu_done        PLB
                PLP
                RTS

;------------------------------------------------------------------------------
; _W5_CardX - X = the bus index (slot<<4) of card _u2ProbeN, the card being
; brought up, with every card's slot routed to its card (not the IIgs internal
; port) so the W5100 I/O appears at $E0C0(slot*16+4)x.  Read-modify-write
; SLTROMSEL to preserve the other slots.  Called again after anything that may
; have put a slot back: firmware does, and reading /etc/hwaddr.conf runs it.
; MX %00 in/out.  DBR = kernel bank.  Clobbers A.
;------------------------------------------------------------------------------
_W5_CardX       MX      %00
                SEP     #$20
                MX      %10
                LDAL    SLTROMSEL
                ORA     |_u2AllBits
                STAL    SLTROMSEL
                REP     #$20
                MX      %00
                LDX     |_u2ProbeN
                LDA     |_u2CardX,X
                AND     #$00FF
                TAX
                RTS

;------------------------------------------------------------------------------
; _W5_IsCard - is there a W5100 at bus index X?  Z set if there is, and it is
; then reset, with MR = $03 (indirect bus, auto-increment).
;
; MR is asked four things: a reset ($80) clears itself, $01 reads back, $03
; reads back, and $03 is there at a second look.
;
; AN EMPTY SLOT DOES NOT READ AS NOTHING.  It reads as the floating bus, and on
; a IIgs that is the byte the video scanner is fetching: a byte of the screen.
; $00 and, a dozen cycles on, $03 -- a reset that cleared and a mode that took,
; which alone would be the whole of a test -- is something a row of pixels
; says often enough to list a card that is not there.  Four answers in order,
; $01 among them, it does not say by chance.
;
; This WRITES to $C0n4 of whatever is in the slot, which is why _ScanSlots
; keeps it from a slot whose ROM says storage.
;
; M8/X16 in and out.  Clobbers A.
;------------------------------------------------------------------------------
_W5_IsCard      MX      %10
                LDA     #$80
                STAL    W5_MR0,X
                LDAL    W5_MR0,X                ; a reset clears itself
                BNE     @ic_out
                LDA     #$01                    ; indirect
                STAL    W5_MR0,X
                CMPL    W5_MR0,X
                BNE     @ic_out
                LDA     #$03                    ; indirect + auto-increment
                STAL    W5_MR0,X
                CMPL    W5_MR0,X
                BNE     @ic_out
                CMPL    W5_MR0,X                ; and still
@ic_out         RTS

;------------------------------------------------------------------------------
; _W5_ProbeCard - verify card _u2ProbeN, log it and its Ethernet address, and
; bring it up: SHAR, the fixed registers, and its interrupt armed.
;
; Logs "uthernet2: W5100 @ slot N MR=$03" (the readback that proved the card),
; then "net: slot N mac=aa:bb:cc:dd:ee:ff" after /etc/hwaddr.conf has had its
; say, so that line is the address the chip gets.
;
; THE CARD IS LOCKED UNTIL THIS IS DONE.  _ScanSlots set its _u2Locked when it
; listed it, and the interrupt handler passes over a locked card.  The handler
; is live throughout, and it runs on every non-SCC interrupt in the machine:
; without the lock it would move this card's indirect address register in the
; middle of a sequence here.  The chip's IMR is 0 from its reset until the last
; write below, so the card is not holding the interrupt line meanwhile.  A card
; that fails the readback stays locked, and so is never touched by the handler,
; until a driver takes it.
;
; Socket 0 stays CLOSED -- the network modules' driver, or /dev/bpf0 capture
; without them, modes it to MACRAW -- so arming the interrupt here fires nothing:
; no boot firehose.  A MACRAW socket ASSUMES the handler is registered, else a
; received frame's RECV IRQ is unhandled and storms (hang).
;
; MX %00 in/out.  DBR = kernel bank.  Clobbers A, X, Y.  All loops are bounded
; so boot always completes.
;------------------------------------------------------------------------------
_W5_ProbeCard   MX      %00
                JSR     _W5_CardX               ; X = the card's bus index
                SEP     #$20
                MX      %10
                JSR     _W5_IsCard              ; reset, and MR = $03
                BEQ     @pc_here
; @pc_absent: the scan found the card but its MR readback is wrong now.  A CARD
; THAT IS NOT THERE SAYS NOTHING.  2.11BSD's boot log names the interfaces it
; ATTACHED -- `attaching de0 csr 174510', `de0: DELUA addr 08:00:2b:b7:ea:e6' --
; and is silent about every controller the kernel probed for and did not find.
@pc_absent      REP     #$20
                MX      %00
                RTS
                ; --- present.  Its slot's digit goes into both messages; DBR =
                ;     kernel bank, and the strings are in writable kernel RAM. ---
@pc_here        REP     #$20
                MX      %00
                TXA
                LSR
                LSR
                LSR
                LSR                             ; the slot, 1..7
                PHA
                ORA     #$0030                  ; slot -> ASCII digit ('1'..'7')
                SEP     #$20
                MX      %10
                STA     |@u2_okMsg+24           ; 'uthernet2: W5100 @ slot ' is 24 characters
                STA     |@rpMsg+10              ; 'net: slot ' is 10
                REP     #$20
                MX      %00
                LDA     #@u2_okMsg
                STA     _conStrPtr
                JSR     Kern_LogStr
                ; --- derive the card's MAC into _u2Mac, apply /etc/hwaddr.conf,
                ;     log it. ---
                PLA                             ; the slot
                JSR     _Net_DeriveMac
                JSR     _Net_LoadHwaddr         ; /etc/hwaddr.conf override (if any)
                LDA     #@rpMsg
                STA     _conStrPtr
                JSR     Kern_LogStrNoEOL
                LDX     #0
@rp_l           PHX                             ; Kern_LogHex8 and _nbMacColon
                SEP     #$20                    ;   clobber X
                MX      %10
                LDA     |_u2Mac,X
                JSR     Kern_LogHex8
                REP     #$20
                MX      %00
                PLX
                INX
                CPX     #6
                BCS     @rp_done
                PHX
                SEP     #$20
                MX      %10
                JSR     _nbMacColon
                REP     #$20
                MX      %00
                PLX
                BRA     @rp_l
@rp_done        JSR     Kern_LogEOL
                JSR     _W5_CardX               ; X = the bus index again, kept to the end
                SEP     #$20
                MX      %10
                DO      U2_DIAG=1
                ; --- AR-readback diagnostic (U2_DIAG): write AR=$1A2B, read it
                ;     back, read DAT once (auto-inc), re-read AR.  r=$1A2B & i=$1A2C
                ;     => the W5100 indirect AR is read-back-able + tracks auto-inc
                ;     (transparent-ISR / U2_XPARENT=1 viable on this target).  The
                ;     real-hardware measurement instrument; read via dmesg.  The
                ;     log routines clobber X, hence the PHX/PLX around each. ---
                LDA     #$1A
                STAL    W5_ARH0,X
                LDA     #$2B
                STAL    W5_ARL0,X
                REP     #$20
                MX      %00
                PHX
                LDA     #@arMsg
                STA     _conStrPtr
                JSR     Kern_LogStrNoEOL        ; "net: ARtest w=$1A2B r=$"
                PLX
                SEP     #$20
                MX      %10
                LDAL    W5_ARH0,X               ; AR readback hi
                PHX
                JSR     Kern_LogHex8
                PLX
                LDAL    W5_ARL0,X               ; AR readback lo
                PHX
                JSR     Kern_LogHex8
                PLX
                LDAL    W5_DAT0,X               ; one data read -> AR auto-increments
                REP     #$20
                MX      %00
                PHX
                LDA     #@arMsgI
                STA     _conStrPtr
                JSR     Kern_LogStrNoEOL        ; " i=$"
                PLX
                SEP     #$20
                MX      %10
                LDAL    W5_ARH0,X               ; AR hi after one auto-inc
                PHX
                JSR     Kern_LogHex8
                PLX
                LDAL    W5_ARL0,X               ; AR lo after one auto-inc
                PHX
                JSR     Kern_LogHex8
                PLX
                REP     #$20
                MX      %00
                PHX
                JSR     Kern_LogEOL
                PLX
                SEP     #$20
                MX      %10
                FIN
                ; --- SHAR (our MAC) from _u2Mac.  Set AR -> SHAR0 once; the data
                ;     port auto-increments (MR=$03), so 6 writes walk SHAR[0..5]. ---
                LDA     #>W5_SHAR0              ; AR hi = $00
                STAL    W5_ARH0,X
                LDA     #<W5_SHAR0              ; AR lo = $09
                STAL    W5_ARL0,X
                LDY     #$0000
@ws_lp          LDA     |_u2Mac,Y               ; MAC byte
                STAL    W5_DAT0,X               ; -> SHAR (AR auto-increments)
                INY
                CPY     #6
                BNE     @ws_lp
                ; --- the fixed registers, in _w5InitTbl's order: {addr_hi,
                ;     addr_lo, value} triples, $FF hi = end.  (addr_hi is always
                ;     $00/$04 for real registers, so $FF is an unambiguous
                ;     terminator while a value byte of $FF stays legal.)  The
                ;     table's last write arms the interrupt. ---
                LDY     #$0000
@ri_lp          LDA     |_w5InitTbl,Y           ; addr hi (or $FF terminator)
                CMP     #$FF
                BEQ     @ri_done
                STAL    W5_ARH0,X
                INY
                LDA     |_w5InitTbl,Y           ; addr lo
                STAL    W5_ARL0,X
                INY
                LDA     |_w5InitTbl,Y           ; value
                STAL    W5_DAT0,X
                INY
                BRA     @ri_lp
@ri_done        LDY     |_u2ProbeN
                LDA     #$01
                STA     |_u2Imr,Y               ; the shadow of the IMR just written;
                                                ;   an unlock restores the chip from it
                DEC
                STA     |_u2Locked,Y            ; up: the handler may service it now
                REP     #$20
                MX      %00
                RTS
@u2_okMsg       ASC     'uthernet2: W5100 @ slot 1 MR=$03',00   ; digit [24] patched at runtime
@rpMsg          ASC     'net: slot 1 mac=',00   ; digit [10] patched at runtime
                DO      U2_DIAG=1
@arMsg          ASC     'net: ARtest w=$1A2B r=$',00
@arMsgI         ASC     ' i=$',00
                FIN
_u2ProbeN       DS      2               ; the card _ProbeUthernet2 is bringing up

; W5100 fixed-register init.  Socket 0 has the chip's whole 8 KB of RX and of TX
; memory, the others none -- socket 0 in MACRAW is the only socket anything
; opens (the network modules' driver, or bpf's capture without them) -- and
; retry 200ms x8.  Then any pending interrupt is discarded so that arming starts
; clean (W5100 events are per-edge; a pending edge re-fires on arm), and the
; interrupt is armed for socket 0 alone, which masks the system and
; other-socket storm sources.  SHAR (our MAC) is not here: it is written from
; _u2Mac (derived default 00:08:DC:F6:00:<slot> + /etc/hwaddr.conf override,
; hwaddr.s), so a per-card/per-machine MAC is possible.
_w5InitTbl      HEX     001A03                  ; RMSR = 8KB to socket 0
                HEX     001B03                  ; TMSR = 8KB to socket 0
                HEX     001707                  ; RTR hi  (retry timeout 0x07D0)
                HEX     0018D0                  ; RTR lo
                HEX     001908                  ; RCR = 8 retries
                HEX     0402FF                  ; S0_IR <- $FF (write-1-to-clear)
                HEX     0015FF                  ; IR <- $FF (clears system bits 7-5)
                HEX     001601                  ; IMR = $01: socket 0 only
                HEX     FF                       ; terminator

;------------------------------------------------------------------------------
; The card table.  A card's NUMBER is its index here, 0.._u2NCards-1, in slot
; order.  The count is _u2NCards and the cards' SLTROMSEL bits, ORed, are
; _u2AllBits, both in include/memmap.s.  These are inline DS, zero from the
; loaded kernel image.
;
; _u2Locked and _u2Imr are each card's bus state, and the network modules'
; driver indexes them by its card number as this file does (machine/w5_asm.s).
; bpf.mod captures on card 0 only and names them with no index, which is card
; 0's.
;------------------------------------------------------------------------------
_u2CardX        DS      U2_MAXCARDS     ; the card's bus index, slot<<4
_u2Locked       DS      U2_MAXCARDS     ; 1 = foreground owns this card's bus (IMR-gating)
_u2Imr          DS      U2_MAXCARDS     ; software IMR shadow (0 unarmed, $01 armed)
_u2Quiet        DS      U2_MAXCARDS     ; 1 = a SO_DIRECT socket looks for its own
                                        ;   (bsdnet net/if_w5d.c): IMR stays 0
_w5SockInUse    DS      1               ; CARD 0's hw-socket allocator bitmap: bits
                                        ; 0..3 = sockets 0..3 (1 = in use).  Bit 0
                                        ; is how the network modules' driver and
                                        ; the /dev/bpf0 capture driver share card
                                        ; 0's MACRAW socket.  No other card has a
                                        ; second claimant, so none has a bitmap.

;------------------------------------------------------------------------------
; _Uthernet2_ISR - SIM generic-source handler for the W5100 slot IRQs: every
; card's.  Reached from _KernIrq_Dispatch's non-SCC walk (via the _simTramp JML;
; RTLs back).
; Entry: MX %11 (M8/X8), DBR=kernel-bank ($02 = assembly ORG; sim.s PHK/PLB),
; DP=0.  Honors the SIM handler contract: stays DBR=kernel-bank / DP=0 / MX %11,
; touches no $E1:0108-0119 and not the I flag; clobbers
; A, X, Y (the walk PHX/PLX's its index around us, and its caller saved Y).
;
; For each card whose bus foreground does not own: read IRQR ($0015); 0 -> not
; this card.  Else bump _u2IrqCount, record _u2IrqLastIR, then CLEAR the source
; (write IRQR back to clear system bits; write $FF to socket 0's Sn_IR) so the
; W5100 INT deasserts BEFORE the firmware chain.  RTL with CLC (claimed) if any
; card interrupted, SEC if none did.
;
; A LOCKED CARD IS PASSED OVER, AND ONLY THAT CARD.  The lock is per card
; because the bus is: each chip has its own indirect address register, so the
; handler may service card B while foreground is mid-sequence on card A.  It
; has to -- whoever locks a card also drops that card's IMR, so a locked card
; is not holding the interrupt line, but nothing has masked the others.  One
; lock for all of them would have the handler decline an interrupt that card B
; is still asserting, and the machine would re-enter it without end.
;
; SOCKET 0 IS THE ONLY SOCKET SERVICED.  It is the only one anything opens --
; MACRAW exists on no other, and it has all of the chip's buffer memory -- and
; the only one IMR ever enables, so no other socket's Sn_IR can be set.
;------------------------------------------------------------------------------
_Uthernet2_ISR  MX      %11
                ; The IIgs IRQ entry can reset SLTROMSEL to internal -> our $E0C0xx
                ; reads would then hit a slot's internal ROM (garbage IRQR) and we'd
                ; falsely claim every IRQ. Re-assert every card's slot = external for
                ; our reads; restored at the exit so the firmware chain sees the
                ; original value.
                LDAL    SLTROMSEL
                STA    |_u2SltSave
                ORA     |_u2AllBits
                STAL    SLTROMSEL
                STZ     |_u2IsrHit              ; no card has interrupted yet
                LDY     |_u2NCards
@u2i_card       DEY                             ; cards N-1 .. 0
                DO      U2_XPARENT=0
                BMI     @u2i_out
                ; --- IMR-gating: skip a card whose bus foreground owns (no W5100
                ;     access).  The shared generic walk calls us on EVERY non-SCC IRQ
                ;     (incl. sound), so a plain-memory _u2Locked check must gate any
                ;     AR use. ---
                LDA     |_u2Locked,Y            ; DBR=kernel (ISR); matches w5_asm.s/bpf.s
                ORA     |_u2Quiet,Y             ; nor one whose IMR stays 0: IRQR tells
                BNE     @u2i_card               ;   of a frame all the same, and the
                                                ;   drain would be in before recv(2)
                LDX     |_u2CardX,Y             ; X = the card's bus index
                ELSE
                BPL     @u2i_this               ; (the transparent arms put the exit
                JMP     @u2i_out                ;   past a short branch's reach)
@u2i_this       LDX     |_u2CardX,Y             ; X = the card's bus index
                ; --- transparent-ISR: snapshot the foreground AR (restored below) ---
                LDAL    W5_ARH0,X
                STA     |_arSaveH
                LDAL    W5_ARL0,X
                STA     |_arSaveL
                FIN
                ; --- read IRQR ($0015) for ownership ---
                LDA     #$00
                STAL    W5_ARH0,X
                LDA     #$15
                STAL    W5_ARL0,X
                LDAL    W5_DAT0,X               ; A = IRQR
                BEQ     @u2i_next               ; IRQR=0 -> not this card's interrupt
                STA    |_u2IrqLastIR            ; record the IRQR we saw
                INC     |_u2IrqCount            ; bump (8-bit; >0 means it fired)
                INC     |_u2IsrHit              ; claimed
                ; --- clear IRQR system bits (write-1-to-clear) ---
                LDA     #$00
                STAL    W5_ARH0,X
                LDA     #$15
                STAL    W5_ARL0,X
                LDA    |_u2IrqLastIR
                STAL    W5_DAT0,X               ; write IRQR back -> clears its set bits
                ; --- socket 0: read S0_IR ($0402); on RECV ($04) tell the drain and
                ;     disarm; then clear S0_IR <- $FF (write-1-to-clear).  LAZY: no
                ;     data copy here (foreground recv drains the RX buffer).  Sn_IR is
                ;     write-1-to-clear (MAME m_ir &= ~data; datasheet agrees) -- $00
                ;     would clear nothing and leave the W5100 INT asserted (infinite
                ;     IRQ). ---
                LDA     #$04
                STAL    W5_ARH0,X
                LDA     #$02
                STAL    W5_ARL0,X               ; AR = $0402 (S0_IR)
                LDAL    W5_DAT0,X               ; A = S0_IR (AR auto-incs to $0403)
                AND     #$04                    ; RECV bit set?
                BEQ     @u2i_clr
                INC    |_kTtyOutAny             ; the network modules drain at the next
                                                ;   soft site, if they are loaded
                ; one-shot guard: disarm the card's IRQ (IMR=0) the instant we flag a
                ; RECV, so the LEVEL-triggered RECV can't re-fire before foreground
                ; drains the RX buffer (the lazy-ISR firehose that hung Phase 0b).
                LDA     #$00
                STA     |_u2Imr,Y               ; shadow = disarmed (an unlock keeps it 0)
                STAL    W5_ARH0,X
                LDA     #$16
                STAL    W5_ARL0,X
                LDA     #$00
                STAL    W5_DAT0,X               ; IMR <- $00 (chip)
@u2i_clr        LDA     #$04                    ; re-point AR to $0402 for the clear write
                STAL    W5_ARH0,X
                LDA     #$02
                STAL    W5_ARL0,X
                LDA     #$FF
                STAL    W5_DAT0,X               ; S0_IR <- $FF (write-1-to-clear)
@u2i_next
                DO      U2_XPARENT=0
                BRA     @u2i_card
                ELSE
                ; --- transparent-ISR: restore the foreground AR ---
                LDA     |_arSaveH
                STAL    W5_ARH0,X
                LDA     |_arSaveL
                STAL    W5_ARL0,X
                JMP     @u2i_card
                FIN
@u2i_out        LDA    |_u2SltSave              ; restore slot routing before chaining
                STAL    SLTROMSEL
                LDA     |_u2IsrHit
                BEQ     @u2i_none
                STA     |_kYieldReq             ; a program that computes comes to a
                STAL    KFGX_YIELD_MIRROR       ;   soft site at once (8-bit: the high
                                                ;   bytes are 0)
@u2i_none       LDA     #$00
                CMP     |_u2IsrHit              ; C=0 (claimed) if any card interrupted,
                RTL                             ;   C=1 if none did: not ours

W5_SHAR0        EQU     $0009           ; source MAC, byte 0
W5_S0_CR        EQU     $0401           ; socket 0 command
W5_S0_SR        EQU     $0403           ; socket 0 status
W5_S0_RXRSR     EQU     $0426           ; socket 0 received-size
W5_S0_TXWR      EQU     $0424           ; socket 0 TX write pointer
W5_TXBASE       EQU     $4000           ; socket 0 TX buffer base (TMSR=$55)
W5_RXBASE       EQU     $6000           ; socket 0 RX buffer base (RMSR=$55)
W5_RXMASK       EQU     $07FF           ; 2 KB RX ring mask (RMSR=$55)
W5_S0_MR        EQU     $0400           ; socket 0 mode register
W5_S0_RXRD      EQU     $0428           ; socket 0 RX read pointer (16-bit BE)
W5_MR_MACRAW    EQU     $44             ; Sn_MR MACRAW($04) + MAC-filter($40) — capture
W5_SR_MACRAW    EQU     $42             ; Sn_SR value for an open MACRAW socket
W5_CR_RECV      EQU     $40             ; Sn_CR RECV (commit RX_RD advance)
BPF_SNAPLEN     EQU     60              ; bytes captured per frame (header-only view)

;------------------------------------------------------------------------------
; _nbMacColon - emit a ':' MAC-octet separator.  M8/X8 in and out (PHP/PLP);
; widens to M16/X16 internally for the string emit.
;------------------------------------------------------------------------------
_nbMacColon     MX      %10
                PHP
                REP     #$30
                MX      %00
                LDA     #@colStr
                STA     _conStrPtr
                JSR     Kern_LogStrNoEOL
                PLP
                RTS
@colStr         ASC     ':',00

;------------------------------------------------------------------------------
; _SlotHasRom - decide if the slot whose record is at _ssRecOff has a firmware
; ROM.  Returns A.lo != 0 if ROM present (skip the destructive W5100 probe).
; Heuristic (calibrated by slotscan_detect / slotscan_disk_safe tests): ROM
; present unless the 6 sig bytes are all identical (uniform open-bus floating).
; Conservative: ties -> "ROM present" so we never I/O-probe a real card.
;------------------------------------------------------------------------------
_SlotHasRom     MX      %00
                LDX     |_ssRecOff              ; record offset (word -> X16)
                SEP     #$20
                MX      %10
                LDA     |_slotTab+1,X           ; sig[0] (recOff+1)
                STA     |_ssTmp                 ; reference byte
                REP     #$20
                MX      %00
                LDY     #1                      ; sig index 1..5
@hr_loop        CPY     #6
                BCS     @hr_uniform             ; all 6 equal -> floating -> no ROM
                TYA
                CLC
                ADC     |_ssRecOff
                INC                             ; idx = recOff + 1 + Y (skip flags)
                TAX
                SEP     #$20
                MX      %10
                LDA     |_slotTab,X             ; sig[Y]
                CMP     |_ssTmp
                REP     #$20
                MX      %00
                BNE     @hr_hasRom              ; a differing byte -> structured -> ROM
                INY
                BRA     @hr_loop
@hr_hasRom      LDA     #1                      ; M16: A = $0001
                RTS
@hr_uniform     LDA     #0
                RTS

;------------------------------------------------------------------------------
; _SlotIsStorage - true (A.lo != 0) if the slot at _ssRecOff presents a ProDOS
; block-storage firmware ID: $Cn01=$20, $Cn03=$00, $Cn05=$03 (= sig[0],sig[1],
; sig[2]).  Covers SmartPort AND Disk II ($Cn07 differs: $00 vs $3C).  We must
; NOT run the destructive W5100 I/O probe on these (their $C0nX I/O are disk
; soft switches).  Everything else (internal-port firmware, empty, unknown) is
; probed.
;------------------------------------------------------------------------------
_SlotIsStorage  MX      %00
                LDX     |_ssRecOff
                SEP     #$20
                MX      %10
                LDA     |_slotTab+1,X           ; sig[0] = $Cn01
                CMP     #$20
                BNE     @is_no
                LDA     |_slotTab+2,X           ; sig[1] = $Cn03
                CMP     #$00
                BNE     @is_no
                LDA     |_slotTab+3,X           ; sig[2] = $Cn05
                CMP     #$03
                BNE     @is_no
                REP     #$20
                MX      %00
                LDA     #1                      ; storage -> skip probe
                RTS
@is_no          REP     #$20
                MX      %00
                LDA     #0
                RTS

;------------------------------------------------------------------------------
; _ScanSlots - boot-time card scan.  For each slot 1..7: route it external,
; (Pass 1) read the $Cn00 ROM signature bytes and decide if a firmware ROM is
; present, (Pass 2 - Task 5) if NO ROM, do the destructive W5100 reset/verify
; probe.  Caches results in _slotTab; lists every W5100 found in the card table,
; in slot order, and sets _u2Slot/_u2SltBit to the first (card 0, which bpf.mod
; binds to).  Runs at boot before _ProbeUthernet2 (no IRQs live yet); SEI +
; SLTROMSEL save/restore for safety.  Does NOT bring a card up: each is left
; LOCKED, so the interrupt handler passes over it until _W5_ProbeCard has.
;------------------------------------------------------------------------------
; SLREC_SZ + SLF_OCCUPIED/W5100/HASROM/BOUND are defined in syscall.s (Task 2).
; signature offsets captured into sig[0..5] (this DFB table is kernel-bank data):
_ssSigOffs      DFB     $01,$03,$05,$07,$0B,$0C

_ScanSlots      MX      %00
                PHP
                PHB
                PHK
                PLB                             ; DBR = kernel bank for _slotTab
                REP     #$30
                MX      %00
                SEP     #$20
                MX      %10
                SEI
                LDAL    SLTROMSEL
                STA     |_ssSltSave             ; save to restore at end
                REP     #$30
                MX      %00
                STZ     |_u2Slot                ; (clears _u2Slot + _u2SltBit, M16)
                STZ     |_u2NCards              ; (and _u2NCards + _u2AllBits)
                ; clear _slotTab (49 bytes)
                SEP     #$20
                MX      %10
                LDX     #0
@sc_clr         CPX     #SLREC_SZ*7
                BCS     @sc_clrDone
                STZ     |_slotTab,X
                INX
                BRA     @sc_clr
@sc_clrDone     REP     #$30
                MX      %00

                ; --- per-slot loop, slot in _ssSlot = 1..7 ---
                LDA     #1
                STA     |_ssSlot
@sc_loop        ; route this slot external in SLTROMSEL.  Compute (1<<slot) in
                ; M16 so the index/byte stay clean (width drift is THE bug class).
                REP     #$30
                MX      %00
                LDA     |_ssSlot
                AND     #$00FF
                TAX                             ; X = slot (clean high byte)
                LDA     #1
@sc_bit         ASL                             ; ASL-first: shift slot times -> 1<<slot
                                                ;   (DEX-first would give 1<<(slot-1) -- the bug fixed here)
                DEX
                BNE     @sc_bit                 ; (slot iterations: 1 reaches $02)
@sc_bitDone     SEP     #$20
                MX      %10
                STA     |_ssSltBitTmp           ; (1<<slot) low byte
                LDAL    SLTROMSEL
                ORA     |_ssSltBitTmp
                STAL    SLTROMSEL
                ; NB: we deliberately do NOT touch the slot-3 SETINTC3ROM/SETSLOTC3ROM
                ; soft switch.  It is NOT covered by the SLTROMSEL save/restore, so
                ; writing it would leave slot 3 mis-routed after boot.  Slot 3 thus
                ; reads its internal 80-col ROM here -> classified HASROM, which
                ; is for display: the slot is probed like any other, and a W5100
                ; in it is listed.
                REP     #$30
                MX      %00

                ; --- Pass 1: read sig[0..5] from $E0C000 + (slot<<8) + off ---
                ; page index = slot<<8
                LDA     |_ssSlot
                AND     #$00FF
                XBA                             ; A = slot<<8
                STA     |_ssPage
                ; record offset = (slot-1)*7   (x*7 = x*8 - x)
                LDA     |_ssSlot
                AND     #$00FF
                DEC
                STA     |_ssTmp
                ASL
                ASL
                ASL                             ; (slot-1)*8
                SEC
                SBC     |_ssTmp                 ; *8 - *1 = *7
                STA     |_ssRecOff
                ; capture the 6 signature bytes (X = sig index 0..5, X16 throughout)
                LDX     #0
@sc_sig         CPX     #6
                BCS     @sc_sigDone
                PHX                             ; save sig index
                SEP     #$20
                MX      %10
                LDA     |_ssSigOffs,X           ; sig offset byte
                REP     #$20
                MX      %00
                AND     #$00FF
                CLC
                ADC     |_ssPage                ; src index = (slot<<8) + off
                TAX                             ; X = ROM source index (sig idx is
                                                ;   on the stack; long,X is the only
                                                ;   valid abs-long indexed mode -
                                                ;   65816 has no LDAL abs-long,Y)
                SEP     #$20
                MX      %10
                LDAL    $E0C000,X               ; read $Cn ROM byte
                STA     |_ssSigByte
                REP     #$20
                MX      %00
                PLX                             ; sig index
                PHX
                TXA
                CLC
                ADC     |_ssRecOff
                INC                             ; dst = recOff + 1 + index (skip flags)
                TAX
                SEP     #$20
                MX      %10
                LDA     |_ssSigByte
                STA     |_slotTab,X
                REP     #$20
                MX      %00
                PLX
                INX
                BRA     @sc_sig
@sc_sigDone     REP     #$30
                MX      %00

                ; --- naming flag: SLF_HASROM|OCCUPIED if the sig is structured
                ;     (non-uniform).  Display only; does NOT gate the probe. ---
                JSR     _SlotHasRom
                AND     #$00FF
                BEQ     @sc_chkProbe
                SEP     #$20
                MX      %10
                LDX     |_ssRecOff
                LDA     #SLF_HASROM
                ORA     #SLF_OCCUPIED
                STA     |_slotTab,X
                REP     #$30
                MX      %00
@sc_chkProbe    ; --- Pass-2 gate: probe for the W5100 UNLESS this slot is a
                ;     recognized block-storage controller (disk-safety). ---
                JSR     _SlotIsStorage
                AND     #$00FF
                BEQ     @sc_doProbe             ; not storage -> probe
                JMP     @sc_next                ; storage -> skip (JMP: may be far)
@sc_doProbe     ; --- Pass 2: destructive W5100 reset/verify probe at
                ;     $E0C084 + (slot<<4).  slot<<4 in M16 (clean) -> X, then SEP
                ;     for the single-byte bus I/O. ---
                REP     #$30
                MX      %00
                LDA     |_ssSlot
                AND     #$00FF
                ASL
                ASL
                ASL
                ASL                             ; slot<<4
                TAX                             ; X = slot<<4 (X16)
                SEP     #$20
                MX      %10
                JSR     _W5_IsCard
                BNE     @sc_notW5
                ; W5100 confirmed -> flags |= W5100|OCCUPIED (X still 16-bit; value reloaded w/ recOff)
                LDX     |_ssRecOff
                LDA     |_slotTab,X
                ORA     #SLF_W5100
                ORA     #SLF_OCCUPIED
                STA     |_slotTab,X
                ; list the card, while the table has room: its number is the
                ; count so far, so the cards are numbered in slot order
                LDA     |_u2NCards
                CMP     #U2_MAXCARDS
                BCS     @sc_notW5
                REP     #$20
                MX      %00
                AND     #$00FF
                TAX                             ; X = this card's number
                SEP     #$20
                MX      %10
                BNE     @sc_listed              ; (Z is the TAX's.)  The FIRST card is
                LDA     |_ssSlot                ;   also _u2Slot/_u2SltBit, for bpf.mod
                STA     |_u2Slot
                LDA     |_ssSltBitTmp
                STA     |_u2SltBit
@sc_listed      LDA     |_ssSlot
                ASL
                ASL
                ASL
                ASL
                STA     |_u2CardX,X             ; its bus index, slot<<4
                LDA     #$01
                STA     |_u2Locked,X            ; locked until _W5_ProbeCard is done
                INC     |_u2NCards
                LDA     |_ssSltBitTmp
                TSB     |_u2AllBits             ; its slot is routed with the others'
@sc_notW5       REP     #$30
                MX      %00
@sc_next        ; restore SLTROMSEL + advance slot (M8: _ssSlot is a byte; REP
                ; #$30 does not touch carry, leaving carry from CMP intact for
                ; the BCS)
                SEP     #$20
                MX      %10
                LDA     |_ssSltSave
                STAL    SLTROMSEL
                LDA     |_ssSlot
                INC
                STA     |_ssSlot
                CMP     #8
                REP     #$30
                MX      %00
                BCS     @sc_doneLoop            ; slot >= 8 -> done (inverted +
                JMP     @sc_loop                ;   JMP: the loop body exceeds the
                                                ;   relative-branch range)
@sc_doneLoop    ; restore SLTROMSEL (already restored each iter; restore once more)
                SEP     #$20
                MX      %10
                LDA     |_ssSltSave
                STAL    SLTROMSEL
                REP     #$30
                MX      %00
                PLB
                PLP
                RTS
