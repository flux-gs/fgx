;==============================================================================
; SPDX-License-Identifier: BSD-2-Clause
; SPDX-FileCopyrightText: Copyright (c) 2026 flux and the FGX contributors
;
; cs_asm.s - the CS8900A's bus, for net/if_cs.c.  The Uthernet puts the chip's
; sixteen I/O ports at the slot's $C0n0-$C0nF, eight 16-bit ports a byte at a
; time, the low byte at the even address.  X holds the slot in its high nibble
; for every chip access, as in w5_asm.s, so the same code runs for a card in any
; slot.  Entered with DBR on the data bank, where cs_slotx, cs_px and cs_end
; are, and where every buffer passed here must be.
;
; THE CARD IS THE ONE cs_sel WAS LAST GIVEN, and every routine after it works on
; that card.  There is no lock to take: the card has no interrupt, so nothing
; but the driver touches the chip, and the driver runs only from a socket call
; or from netintr, neither of which runs inside the other.
;
; WHICH BYTE OF A PORT IS READ, AND IN WHAT ORDER, IS PART OF THE INTERFACE.
; A frame's status and length come high byte first and its data low byte
; first; RxEvent and BusST are read by their high bytes alone.  That is the
; order the data sheet gives for an 8-bit bus (Cirrus Logic CS8900A, 4.10 and
; 5.2), and the one IP65's driver for this card makes (drivers/cs8900a.s, Adam
; Dunkels and Oliver Schmidt), which is known to work on the hardware.
;==============================================================================
CS_RXTX0        EQU     $E0C080         ; slot 0's addresses; X adds the slot
CS_TXCMD0       EQU     $E0C084
CS_TXLEN0       EQU     $E0C086
CS_PPPTR0       EQU     $E0C08A         ; the PacketPage pointer,
CS_PPDAT0       EQU     $E0C08C         ;   and the register it points at
CS_SLTROMSEL    EQU     $E0C02D
CS_SLF_W5100    EQU     $02             ; _slotTab's flag: src/kernel/syscall.s

CS_KBANK        MAC
                PHB
                SEP     #$20
                MX      %10
                LDAL    SYS_KCALL+3
                PHA
                PLB
                <<<

; cs_skip(slot) - nonzero if the boot scan found in slot 1..7 what cs_probe must
; not write to: a W5100, or a disk controller's firmware (the three bytes
; _SlotIsStorage reads, src/kernel/uthernet.s).
cs_skip         MX      %00
                LDA     4,S
                DEC
                STA     |cs_end
                ASL
                ASL
                ASL
                SEC
                SBC     |cs_end                 ; its record: seven bytes a slot
                TAY
                CS_KBANK
                LDA     |_slotTab,Y
                AND     #CS_SLF_W5100
                BNE     @sk_yes
                LDA     |_slotTab+1,Y
                CMP     #$20
                BNE     @sk_no
                LDA     |_slotTab+2,Y
                BNE     @sk_no
                LDA     |_slotTab+3,Y
                CMP     #$03
                BNE     @sk_no
@sk_yes         PLB
                REP     #$20
                MX      %00
                LDA     #1
                RTL
@sk_no          MX      %10
                PLB
                REP     #$20
                MX      %00
                LDA     #0
                RTL

; cs_probe(slotx, bit) - 1 if a CS8900A answers at the slot, whose SLTROMSEL
; bit is `bit'.  The slot is routed to its card for the asking and put back.
;
; The chip is asked six things.  Its PacketPage pointer, written 0, reads back
; with two bits of its high byte set, which are wired so, and a low byte of 0.
; The register there is Cirrus's EISA number, $0E and then $63.  The next, the
; product, is 0 for a CS8900A in its low byte and in the three bits above the
; revision.  An empty slot reads as the floating bus (_W5_IsCard,
; src/kernel/uthernet.s), and does not say all that by chance.
;
; THIS WRITES 0 TO $C0nA AND $C0nB OF WHATEVER IS IN THE SLOT, which is why
; cs_skip is asked first.
cs_probe        MX      %00
                LDA     4,S
                TAX
                LDA     6,S
                PHP
                SEI
                SEP     #$20
                MX      %10
                XBA                             ; the bit, out of the way
                LDAL    CS_SLTROMSEL
                PHA
                XBA
                ORA     1,S
                STAL    CS_SLTROMSEL
                LDY     #0
                LDA     #0
                STAL    CS_PPPTR0,X
                STAL    CS_PPPTR0+1,X
                LDAL    CS_PPPTR0+1,X
                AND     #$30
                CMP     #$30
                BNE     @pr_out
                LDAL    CS_PPPTR0,X
                BNE     @pr_out
                LDAL    CS_PPDAT0,X
                CMP     #$0E
                BNE     @pr_out
                LDAL    CS_PPDAT0+1,X
                CMP     #$63
                BNE     @pr_out
                LDA     #$02
                STAL    CS_PPPTR0,X
                LDAL    CS_PPDAT0,X
                BNE     @pr_out
                LDAL    CS_PPDAT0+1,X
                AND     #$E0
                BNE     @pr_out
                INY
@pr_out         PLA
                STAL    CS_SLTROMSEL
                PLP
                MX      %00
                TYA
                RTL

; cs_sel(slotx, bit) - the card every routine here means from now on, its slot
; routed to it: firmware may have put the slot back.
cs_sel          MX      %00
                LDA     4,S
                STA     |cs_slotx
                LDA     6,S
                PHP
                SEI
                SEP     #$20
                MX      %10
                ORAL    CS_SLTROMSEL
                STAL    CS_SLTROMSEL
                PLP
                MX      %00
                RTL

; A = a PacketPage address: point the chip there.  Returns X = the slot.
cs_pp           MX      %00
                LDX     |cs_slotx
                SEP     #$20
                MX      %10
                STAL    CS_PPPTR0,X
                XBA
                STAL    CS_PPPTR0+1,X
                REP     #$20
                MX      %00
                RTS

; cs_rppl(reg) - the register's low byte, and nothing read of its high one.
cs_rppl         MX      %00
                LDA     4,S
                JSR     cs_pp
                SEP     #$20
                MX      %10
                LDAL    CS_PPDAT0,X
                REP     #$20
                MX      %00
                AND     #$00FF
                RTL

; cs_rpph(reg) - its high byte.
cs_rpph         MX      %00
                LDA     4,S
                JSR     cs_pp
                SEP     #$20
                MX      %10
                LDAL    CS_PPDAT0+1,X
                REP     #$20
                MX      %00
                AND     #$00FF
                RTL

; cs_wpp(reg, val) - the register, low byte first.
cs_wpp          MX      %00
                LDA     4,S
                JSR     cs_pp
                SEP     #$20
                MX      %10
                LDA     6,S
                STAL    CS_PPDAT0,X
                LDA     7,S
                STAL    CS_PPDAT0+1,X
                REP     #$20
                MX      %00
                RTL

; cs_wppl(reg, val) - its low byte alone.
cs_wppl         MX      %00
                LDA     4,S
                JSR     cs_pp
                SEP     #$20
                MX      %10
                LDA     6,S
                STAL    CS_PPDAT0,X
                REP     #$20
                MX      %00
                RTL

; cs_txbid(len) - ask to send a frame of len bytes, the chip to start once it
; has them all.  BusST says when they may be written, and cs_txcopy writes them.
cs_txbid        MX      %00
                LDX     |cs_slotx
                STX     |cs_px                  ; the frame's first byte is a low one
                SEP     #$20
                MX      %10
                LDA     #$C9
                STAL    CS_TXCMD0,X
                LDA     #$00
                STAL    CS_TXCMD0+1,X
                LDA     4,S
                STAL    CS_TXLEN0,X
                LDA     5,S
                STAL    CS_TXLEN0+1,X
                REP     #$20
                MX      %00
                RTL

; cs_rxlen() - the length of the frame RxEvent said is held, read past its
; status.  cs_rxcopy then reads the frame.
cs_rxlen        MX      %00
                LDX     |cs_slotx
                STX     |cs_px
                SEP     #$20
                MX      %10
                LDAL    CS_RXTX0+1,X            ; RxStatus: what RxEvent was
                LDAL    CS_RXTX0,X
                LDAL    CS_RXTX0+1,X            ; RxLength
                XBA
                LDAL    CS_RXTX0,X
                REP     #$20
                MX      %00
                RTL

; cs_rxcopy(dst, n) - the frame's next n bytes, to the data bank.  The data port
; gives a low byte at its even address and then a high one at its odd, and
; cs_px is the address the next byte is at, so a run may stop on either and the
; next begin there.  (TAX takes all sixteen bits of A whatever M is: B is 0.)
cs_rxcopy       MX      %00
                LDA     8,S
                BEQ     @rx_done
                CLC
                ADC     4,S
                STA     |cs_end
                LDA     4,S
                TAY
                LDX     |cs_px
                SEP     #$20
                MX      %10
                LDA     #0
                XBA
@rx_l           LDAL    CS_RXTX0,X
                STA     |$0000,Y
                TXA
                EOR     #$01
                TAX
                INY
                CPY     |cs_end
                BNE     @rx_l
                REP     #$20
                MX      %00
                STX     |cs_px
@rx_done        RTL

; cs_txcopy(src, n) - the other way.
cs_txcopy       MX      %00
                LDA     8,S
                BEQ     @tx_done
                CLC
                ADC     4,S
                STA     |cs_end
                LDA     4,S
                TAY
                LDX     |cs_px
                SEP     #$20
                MX      %10
                LDA     #0
                XBA
@tx_l           LDA     |$0000,Y
                STAL    CS_RXTX0,X
                TXA
                EOR     #$01
                TAX
                INY
                CPY     |cs_end
                BNE     @tx_l
                REP     #$20
                MX      %00
                STX     |cs_px
@tx_done        RTL
