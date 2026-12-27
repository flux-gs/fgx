;==============================================================================
; SPDX-License-Identifier: BSD-2-Clause
; SPDX-FileCopyrightText: Copyright (c) 2026 flux and the FGX contributors
;
; w5_asm.s - the W5100's indirect bus, for net/if_w5.c.  X holds the slot in its
; high nibble for every chip access, so the same code runs for a card in any
; slot with no patch table.  Entered with DBR on the data bank, where w5_slotx,
; w5_card and w5_end are, and where every buffer passed here must be.  The
; kernel's bus state is reached by moving DBR to the live kernel bank, the bank
; its exports are relative to.
;
; THE CARD IS THE ONE w5_lock WAS LAST GIVEN.  It leaves the card's slot in
; w5_slotx and its number in w5_card, and every routine after it works on that
; card until w5_unlock.  All of the driver's chip access is between the two, and
; nothing of the driver's runs inside another's lock, so one selection serves.
;
; The kernel's interrupt handler passes over a card while its _u2Locked is set
; (src/kernel/uthernet.s), and only that card.  w5_lock also drops the card's
; IMR, so that an interrupt the handler passed over cannot hold the line.
; _u2Locked and _u2Imr are indexed by the card's number, as the kernel's card
; table is.
;==============================================================================
W5_MR0          EQU     $E0C084         ; slot 0's addresses; X adds the slot
W5_ARH0         EQU     $E0C085
W5_ARL0         EQU     $E0C086
W5_DAT0         EQU     $E0C087
W5_SLTROMSEL    EQU     $E0C02D

W5_KBANK        MAC
                PHB
                SEP     #$20
                MX      %10
                LDAL    SYS_KCALL+3
                PHA
                PLB
                <<<

; w5_init(card) - the card's slot, shifted as X wants it, from the kernel's
; table; 0 if the kernel lists no such card.
w5_init         MX      %00
                LDA     4,S
                TAY
                W5_KBANK
                TYA
                CMP     |_u2NCards
                BCS     @in_none
                LDA     |_u2CardX,Y
                BRA     @in_out
@in_none        LDA     #0
@in_out         PLB
                REP     #$20
                MX      %00
                AND     #$00FF
                RTL

; w5_claim0() - claim CARD 0's socket 0 from the kernel's allocator.  0, or 1 if
; it is held.  bpf.mod captures on card 0 alone, so no other card's socket has a
; second claimant, and the kernel keeps no bitmap for one.
w5_claim0       MX      %00
                W5_KBANK
                LDA     |_w5SockInUse
                LSR
                BCS     @cl_busy
                LDA     |_w5SockInUse
                ORA     #$01
                STA     |_w5SockInUse
                PLB
                REP     #$20
                MX      %00
                LDA     #0
                RTL
@cl_busy        MX      %10
                PLB
                REP     #$20
                MX      %00
                LDA     #1
                RTL

; w5_lock(slotx, card) - take the bus of card `card', whose slot, shifted, is
; slotx (w5_init's answer).  It is the card every routine here means until
; w5_unlock.
w5_lock         MX      %00
                LDA     6,S
                STA     |w5_card
                TAY
                LDA     4,S
                STA     |w5_slotx
                TAX
                PHP
                W5_KBANK
                SEI
                LDAL    W5_SLTROMSEL    ; firmware may have put a slot back
                ORA     |_u2AllBits
                STAL    W5_SLTROMSEL
                LDA     #1
                STA     |_u2Locked,Y
                LDA     #0
                STAL    W5_ARH0,X
                LDA     #$16
                STAL    W5_ARL0,X
                LDA     #0
                STAL    W5_DAT0,X       ; IMR
                PLB
                REP     #$20
                MX      %00
                PLP
                RTL

w5_unlock       MX      %00
                LDX     |w5_slotx
                LDY     |w5_card
                PHP
                W5_KBANK
                SEI
                LDA     #0
                STA     |_u2Locked,Y
                STAL    W5_ARH0,X
                LDA     #$16
                STAL    W5_ARL0,X
                LDA     |_u2Imr,Y
                STAL    W5_DAT0,X
                PLB
                REP     #$20
                MX      %00
                PLP
                RTL

; w5_arm() - under the lock: socket 0's interrupt back on at w5_unlock.  Not on
; the card a SO_DIRECT socket has (net/if_w5d.c): the drain would be in at each
; of its datagrams before recv(2) is.
w5_arm          MX      %00
                LDY     |w5_card
                LDA     |w5_dso
                BEQ     @ar_on
                CPY     |w5_dcard
                BEQ     @ar_out
@ar_on          W5_KBANK
                LDA     #0
                STA     |_u2Quiet,Y
                LDA     #1
                STA     |_u2Imr,Y
                PLB
                REP     #$20
                MX      %00
@ar_out         RTL

; w5_disarm() - under the lock: the interrupt stays off at w5_unlock, and the
; kernel's handler, which every interrupt in the machine runs, passes the card by.
w5_disarm       MX      %00
                LDY     |w5_card
                W5_KBANK
                LDA     #1
                STA     |_u2Quiet,Y
                DEC
                STA     |_u2Imr,Y
                PLB
                REP     #$20
                MX      %00
                RTL

; w5_setpb() - MR's ping block: icmp_input answers pings, not the chip as well.
w5_setpb        MX      %00
                LDX     |w5_slotx
                SEP     #$20
                MX      %10
                LDAL    W5_MR0,X
                ORA     #$10
                STAL    W5_MR0,X
                REP     #$20
                MX      %00
                RTL

; A = reg: point the bus there.  Returns X = the slot.
w5_ar           MX      %00
                LDX     |w5_slotx
                SEP     #$20
                MX      %10
                XBA
                STAL    W5_ARH0,X
                XBA
                STAL    W5_ARL0,X
                REP     #$20
                MX      %00
                RTS

; w5_setar(reg) - point the bus at reg.  It then advances by itself.
w5_setar        MX      %00
                LDA     4,S
                JSR     w5_ar
                RTL

; w5_rreg(reg) - one byte.
w5_rreg         MX      %00
                LDA     4,S
                JSR     w5_ar
                SEP     #$20
                MX      %10
                LDAL    W5_DAT0,X
                REP     #$20
                MX      %00
                AND     #$00FF
                RTL

; w5_rreg16(reg) - a big-endian register pair.
w5_rreg16       MX      %00
                LDA     4,S
                JSR     w5_ar
                SEP     #$20
                MX      %10
                LDAL    W5_DAT0,X
                XBA
                LDAL    W5_DAT0,X
                REP     #$20
                MX      %00
                RTL

; w5_wreg(reg, val)
w5_wreg         MX      %00
                LDA     4,S
                JSR     w5_ar
                SEP     #$20
                MX      %10
                LDA     6,S
                STAL    W5_DAT0,X
                REP     #$20
                MX      %00
                RTL

; w5_wreg16(reg, val)
w5_wreg16       MX      %00
                LDA     4,S
                JSR     w5_ar
                SEP     #$20
                MX      %10
                LDA     7,S
                STAL    W5_DAT0,X
                LDA     6,S
                STAL    W5_DAT0,X
                REP     #$20
                MX      %00
                RTL

; w5_rxcopy(dst, n) - n bytes from the bus's current address, to the data bank.
; The caller splits a run at the ring's end and points the bus again.
w5_rxcopy       MX      %00
                LDA     8,S
                BEQ     @rx_done
                CLC
                ADC     4,S
                STA     |w5_end
                LDA     4,S
                TAY
                LDX     |w5_slotx
                SEP     #$20
                MX      %10
@rx_l           LDAL    W5_DAT0,X
                STA     |$0000,Y
                INY
                CPY     |w5_end
                BNE     @rx_l
                REP     #$20
                MX      %00
@rx_done        RTL

; w5_txcopy(src, n) - the other way.
w5_txcopy       MX      %00
                LDA     8,S
                BEQ     @tx_done
                CLC
                ADC     4,S
                STA     |w5_end
                LDA     4,S
                TAY
                LDX     |w5_slotx
                SEP     #$20
                MX      %10
@tx_l           LDA     |$0000,Y
                STAL    W5_DAT0,X
                INY
                CPY     |w5_end
                BNE     @tx_l
                REP     #$20
                MX      %00
@tx_done        RTL

;==============================================================================
; SO_DIRECT (net/if_w5d.c): send(2) and recv(2) of one connected UDP socket, for
; which there is no mbuf, no queue and no other bank.
;
; net.mod comes here straight from the system call (src/modules/net/net_kso.s),
; so DBR is the kernel's bank, D the task's kernel page and S its kernel stack.
; _libcTmp2, the page's long-pointer scratch, points at the program's data.
; In: Y = BNOP_SEND or BNOP_RECV.  Out: C=1 and A = the bytes moved, or C=0 and
; A = the errno, or C=0 and A = W5D_SLOW: nothing is done, and the call is
; bn_sysent's.
;==============================================================================
W5D_SLOW        EQU     $FFFF
W5D_HDR         EQU     42              ; Ethernet, IP and UDP
W5D_MIN         EQU     18              ; less data than this wants padding
W5D_MAX         EQU     512
W5D_RHDR        EQU     W5D_HDR+2       ; in the receive ring, after its length
W5D_DONTWAIT    EQU     $0080           ; MSG_DONTWAIT
W5D_AGAIN       EQU     11              ; EWOULDBLOCK (include/errno.s)

; w5_dhook(so) - name the socket to net.mod, and this file's w5_dio; so = 0, none.
w5_dhook        MX      %00
                LDA     4,S
                TAX
                PHK
                PHK
                PLA
                AND     #$00FF
                TAY                             ; Y = this bank
                PHB
                SEP     #$20
                MX      %10
                LDAL    SYS_KCALL+3
                PHA
                PLB
                REP     #$20
                MX      %00
                STY     |_sockDirBank
                LDA     #w5_dio-1               ; for an RTL to go to
                STA     |_sockDirFn
                STX     |_sockDirSo
                PLB
                RTL

w5_dio          MX      %00
                LDA     |_Sys_SavedA            ; libc's block: buf, len, flags,
                STA     _libcTmp2               ;   the buffer's bank
                SEP     #$20
                MX      %10
                LDA     |_Sys_CallerBank
                STA     _libcTmp2+2
                PHB
                PHK
                PLB
                LDA     |_bnDataBank
                PHA
                PLB
                REP     #$20
                MX      %00
                PHY
                LDY     #2
                LDA     [_libcTmp2],Y
                STA     |w5_dlen
                INY
                INY
                LDA     [_libcTmp2],Y
                STA     |w5_dflag
                INY
                INY
                LDA     [_libcTmp2],Y
                TAX
                LDA     [_libcTmp2]
                STA     _libcTmp2
                TXA
                SEP     #$20
                MX      %10
                STA     _libcTmp2+2
                REP     #$20
                MX      %00
                PLY
                LDA     |w5_dflag
                AND     #$FFFF-W5D_DONTWAIT
                LDX     |w5_derr
                ORA     |$0000,X                ; so_error
                ORA     |w5_tapr+2              ; t_active: /dev/bpf0 is open
                BNE     @di_slow
                CPY     #BNOP_SEND
                BEQ     @di_send
                BRL     w5_drecv
@di_send        BRL     w5_dsend
@di_slow        PLB
                LDA     #W5D_SLOW
                CLC
                RTL

;------------------------------------------------------------------------------
; The datagram out: from the program's memory into the transmit ring.
;------------------------------------------------------------------------------
w5_dsend        MX      %00
                LDX     |w5_dsndq               ; frames that wait go first
                LDA     |$0000,X
                BNE     @ds_slow
                LDA     |w5_dlen
                CMP     #W5D_MIN
                BCC     @ds_slow
                CMP     #W5D_MAX+1
                BCS     @ds_slow
                LSR
                BCC     @ds_even
@ds_slow        PLB
                LDA     #W5D_SLOW
                CLC
                RTL
@ds_even        TAX                             ; words
                LDY     #0
                TYA
                CLC
@ds_sum         ADC     [_libcTmp2],Y           ; INY and DEX leave carry alone
                INY
                INY
                DEX
                BNE     @ds_sum
                ADC     #0
                ADC     #0
                STA     |w5_dw
                LDA     |w5_dlen
                CLC
                ADC     #8
                XBA
                STA     |w5_dhdr+38             ; UDP's length, and the pseudo
                CLC                             ;   header's
                ADC     |w5_dhdr+38
                ADC     |w5_dw
                ADC     |w5_dusum
                ADC     #0
                ADC     #0
                EOR     #$FFFF
                BNE     @ds_usum
                DEC                             ; 0 would say there is none
@ds_usum        STA     |w5_dhdr+40
                LDA     |w5_dlen
                CLC
                ADC     #28
                XBA
                STA     |w5_dhdr+16             ; IP's length
                LDA     |ip_id
                INC     |ip_id
                XBA
                STA     |w5_dhdr+18
                CLC
                ADC     |w5_dhdr+16
                ADC     |w5_dipsum
                ADC     #0
                ADC     #0
                EOR     #$FFFF
                STA     |w5_dhdr+24

                JSR     w5_dlock                ; X = the slot, from here on
                SEP     #$20
                MX      %10
                LDY     #200                    ; the frame before is out of the
@ds_free        LDA     #$04                    ;   ring when all of it is free
                STAL    W5_ARH0,X
                LDA     #$20                    ; S0_TX_FSR
                STAL    W5_ARL0,X
                LDAL    W5_DAT0,X
                CMP     #$20                    ; 8 KB
                BEQ     @ds_ptr
                DEY
                BNE     @ds_free
@ds_busy        REP     #$20
                MX      %00
                JSR     w5_dunlock
                BRL     @ds_slow
@ds_ptr         SEP     #$20
                MX      %10
                LDA     #$24                    ; S0_TX_WR
                STAL    W5_ARL0,X
                LDAL    W5_DAT0,X
                XBA
                LDAL    W5_DAT0,X
                REP     #$20
                MX      %00
                STA     |w5_dw
                AND     #$1FFF
                CLC
                ADC     |w5_dlen
                CMP     #$2000-W5D_HDR+1        ; over the ring's end: in two
                SEP     #$20                    ;   pieces, the driver's
                MX      %10
                BCS     @ds_busy
                LDA     |w5_dw+1
                AND     #$1F
                ORA     #$40                    ; the ring is at $4000
                STAL    W5_ARH0,X
                LDA     |w5_dw
                STAL    W5_ARL0,X
                LDY     #0
@ds_hdr         LDA     |w5_dhdr,Y
                STAL    W5_DAT0,X
                INY
                CPY     #W5D_HDR
                BNE     @ds_hdr
                LDY     #0
@ds_data        LDA     [_libcTmp2],Y
                STAL    W5_DAT0,X
                INY
                CPY     |w5_dlen
                BNE     @ds_data
                LDA     #$04
                STAL    W5_ARH0,X
                LDA     #$24
                STAL    W5_ARL0,X
                REP     #$20
                MX      %00
                LDA     |w5_dw
                CLC
                ADC     |w5_dlen
                CLC
                ADC     #W5D_HDR
                SEP     #$20
                MX      %10
                XBA
                STAL    W5_DAT0,X
                XBA
                STAL    W5_DAT0,X
                LDA     #$20                    ; SEND
                JSR     w5_dcmd
                REP     #$20
                MX      %00
                JSR     w5_dunlock
                INC     |w5_dout
                LDA     |w5_dlen
                PLB
                SEC
                RTL

;------------------------------------------------------------------------------
; The datagram in: from the receive ring into the program's memory, if the first
; frame there is the peer's.
;------------------------------------------------------------------------------
w5_drecv        MX      %00
                LDA     #1
                STA     |w5_dlook
                LDX     |w5_dcc                 ; so_rcv.sb_cc: what the drain took
                LDA     |$0000,X                ;   came before what is in the ring
                BEQ     @dr_ring
                BRL     @dr_slow
@dr_ring
                JSR     w5_dlock                ; X = the slot, from here on
                SEP     #$20
                MX      %10
                LDA     #$04
                STAL    W5_ARH0,X
                LDA     #$26                    ; S0_RX_RSR, then S0_RX_RD
                STAL    W5_ARL0,X
                LDAL    W5_DAT0,X
                XBA
                LDAL    W5_DAT0,X
                REP     #$20
                MX      %00
                STA     |w5_dw                  ; bytes in the ring
                CMP     #0
                BEQ     @dr_none
                SEP     #$20
                MX      %10
                LDAL    W5_DAT0,X
                XBA
                LDAL    W5_DAT0,X
                REP     #$20
                MX      %00
                STA     |w5_drd
                AND     #$1FFF
                CMP     #$2000-W5D_RHDR+1       ; a header over the ring's end:
                BCS     @dr_other               ;   the driver's
                SEP     #$20
                MX      %10
                XBA
                ORA     #$60                    ; the ring is at $6000
                STAL    W5_ARH0,X
                XBA
                STAL    W5_ARL0,X
                LDY     #0
@dr_hdr         LDAL    W5_DAT0,X
                STA     |w5_drx,Y
                INY
                CPY     #W5D_RHDR
                BNE     @dr_hdr
                REP     #$20
                MX      %00
                BRL     @dr_look

; Nothing there.  A caller that would wait does it in soreceive.
@dr_none        JSR     w5_dunlock
@dr_wait        LDA     |w5_dflag
                AND     #W5D_DONTWAIT
                BEQ     @dr_slow
                PLB
                LDA     #W5D_AGAIN
                CLC
                RTL
; Not the peer's, or not whole: the drain sees to it on this call's way out.
@dr_other       JSR     w5_dunlock
                LDA     #1
                STA     |w5_dother
                PHK                             ; as fcc calls: a JSL would name the
                PEA     @dr_wait-1              ;   bank this was assembled for
                JMP     setsoftnet
@dr_slow        PLB
                LDA     #W5D_SLOW
                CLC
                RTL

; w5_drx: the frame's length in the ring, itself included, then the frame.
@dr_look        LDA     |w5_drx
                XBA
                CMP     #W5D_RHDR+1
                BCC     @dr_other
                CMP     |w5_dw
                BEQ     @dr_whole
                BCS     @dr_other
@dr_whole       STA     |w5_dw
                LDA     |w5_drx+14
                CMP     #$0008                  ; IP
                BNE     @dr_other
                LDA     |w5_drx+16
                AND     #$00FF
                CMP     #$0045                  ; no options
                BNE     @dr_other
                LDA     |w5_drx+22
                AND     #$FFBF                  ; no fragment; do not is well
                BNE     @dr_other
                LDA     |w5_drx+24
                AND     #$FF00
                CMP     #$1100                  ; UDP
                BNE     @dr_other
                LDA     |w5_drx+38              ; to our port
                CMP     |w5_dhdr+34
                BNE     @dr_other
                LDA     |w5_drx+36              ; from the peer's
                CMP     |w5_dhdr+36
                BNE     @dr_other
                LDA     |w5_drx+28
                CMP     |w5_dhdr+30
                BNE     @dr_other
                LDA     |w5_drx+30
                CMP     |w5_dhdr+32
                BNE     @dr_other
                LDA     |w5_drx+32
                CMP     |w5_dhdr+26
                BNE     @dr_other
                LDA     |w5_drx+34
                CMP     |w5_dhdr+28
                BNE     @dr_other
                LDA     |w5_drx+40
                XBA
                SEC
                SBC     #8
                BCC     @dr_not
                BEQ     @dr_not                 ; an empty one is soreceive's
                STA     |w5_dn
                CMP     |w5_dlen                ; and one to be cut
                BEQ     @dr_fits
                BCS     @dr_not
@dr_fits        CLC
                ADC     #W5D_RHDR
                BCS     @dr_not
                CMP     |w5_dw                  ; more than the frame has
                BEQ     @dr_all
                BCS     @dr_not
@dr_all         LDA     |w5_drd
                AND     #$1FFF
                CLC
                ADC     |w5_dn
                CMP     #$2000-W5D_RHDR+1       ; over the ring's end
                BCC     @dr_copy
@dr_not         BRL     @dr_other

@dr_copy        LDY     #0
                SEP     #$20
                MX      %10
@dr_data        LDAL    W5_DAT0,X
                STA     [_libcTmp2],Y
                INY
                CPY     |w5_dn
                BNE     @dr_data
                LDA     #$04
                STAL    W5_ARH0,X
                LDA     #$28                    ; S0_RX_RD
                STAL    W5_ARL0,X
                REP     #$20
                MX      %00
                LDA     |w5_drd
                CLC
                ADC     |w5_dw
                SEP     #$20
                MX      %10
                XBA
                STAL    W5_DAT0,X
                XBA
                STAL    W5_DAT0,X
                LDA     #$40                    ; RECV: the frame is taken
                JSR     w5_dcmd
                REP     #$20
                MX      %00
                JSR     w5_dunlock
                INC     |w5_din
                LDA     |w5_drx+42              ; no checksum is allowed
                BEQ     @dr_good
                LDY     #0
                LDA     |w5_dn
                LSR
                TAX
                TYA
                CPX     #0
                BEQ     @dr_odd
                CLC
@dr_sum         ADC     [_libcTmp2],Y
                INY
                INY
                DEX
                BNE     @dr_sum
                ADC     #0
                ADC     #0
@dr_odd         STA     |w5_dw
                LDA     |w5_dn
                LSR
                BCC     @dr_even
                LDA     [_libcTmp2],Y
                AND     #$00FF
                CLC
                ADC     |w5_dw
                ADC     #0
                ADC     #0
                STA     |w5_dw
@dr_even        LDA     |w5_drx+40              ; the length, twice, as going out
                CLC
                ADC     |w5_drx+40
                ADC     |w5_drx+42
                ADC     |w5_dusum               ; the same sum in both directions
                ADC     |w5_dw
                ADC     #0
                ADC     #0
                CMP     #$FFFF
                BNE     @dr_bad
@dr_good        LDA     |w5_dn
                PLB
                SEC
                RTL
@dr_bad         BRL     @dr_wait                ; as if it had been lost

;------------------------------------------------------------------------------
; The card for one of the above, and back.  w5_lock and w5_unlock less the IMR,
; which is 0 for as long as there is a SO_DIRECT socket on the card.
;------------------------------------------------------------------------------
w5_dlock        MX      %00
                LDX     |w5_dslot
                LDY     |w5_dcard
                PHP
                W5_KBANK
                SEI
                LDAL    W5_SLTROMSEL    ; firmware may have put a slot back
                ORA     |_u2AllBits
                STAL    W5_SLTROMSEL
                LDA     #1
                STA     |_u2Locked,Y
                PLB
                REP     #$20
                MX      %00
                PLP
                RTS

w5_dunlock      MX      %00
                LDY     |w5_dcard
                W5_KBANK
                LDA     #0
                STA     |_u2Locked,Y
                PLB
                REP     #$20
                MX      %00
                RTS

; A = a command for socket 0, given and taken.  X = the slot.
w5_dcmd         MX      %10
                XBA
                LDA     #$04
                STAL    W5_ARH0,X
                LDA     #$01                    ; S0_CR
                STAL    W5_ARL0,X
                XBA
                STAL    W5_DAT0,X
                LDY     #1000
@dc_l           LDA     #$04
                STAL    W5_ARH0,X
                LDA     #$01
                STAL    W5_ARL0,X
                LDAL    W5_DAT0,X
                BEQ     @dc_out
                DEY
                BNE     @dc_l
@dc_out         RTS

