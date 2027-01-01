;==============================================================================
; rmap.s - the user pool's page map and the routines that keep it.  A tenant of
; the tty bank for its room; src/kernel/bank.s is what calls it.
;
; FGX-Provenance: none.  Original FGX code.  The DESIGN is 2.11BSD's resource
; map (usr/sys/sys/subr_rmap.c, h/map.h), quoted in bank.s with that
; attribution; none of upstream's code is carried (docs/PROVENANCE.md, "Ports
; and reimplementations").
;
; _coremap holds {size, addr} pieces, 4 bytes each, in address order, size 0
; ending it; an address is bank << 8 | page.
;
; THE MAP HAS A SLOT FOR EVERY PIECE THERE CAN BE.  subr_rmap.c, where mfree
; finds no slot: "too many segments; if this happens, the correct fix is to
; make the map bigger; you can't afford to lose chunks of the map."  2.11BSD's
; CMAPSIZ is NPROC, for maps whose pieces are processes.  Here they are also
; the segments of every text kept loaded after its last process (text.s), and
; those go one by one in the order they were used, which is not the order they
; lie in.  Two free pieces have an allocated one between them, so there are at
; most as many as allocations and one: FGX2_MAX_SEGS for each text, and the
; pool's whole banks.
;==============================================================================

NMAP            EQU     NTEXT*FGX2_MAX_SEGS+BANK_USER_COUNT+2   ; the end's included

_coremap        DS      NMAP*4
KMem_Coremap_canary DS 1
                DS      1
_rmSize         DS      2                       ; the request
_rmP            DS      2                       ; the address placed or freed
_rmEnd          DS      2                       ; one past a piece
_rmStart        DS      2                       ; the slot a split opens
_rmStrict       DS      2                       ; 1 = pass 1 of Rm_Alloc

;------------------------------------------------------------------------------
; The entries, by JSL, MX %00; each sets its own DBR and clobbers X/Y.
; _KTty_RmInit   A = pages, X = address: the map holds that one piece.
;                Out: A = the map's bytes, X = its offset, Y = its bank.
; _KTty_RmAlloc, _KTty_RmFree, _KTty_RmClaim: Rm_Alloc, Rm_Free, Rm_Claim.
;------------------------------------------------------------------------------
_KTty_RmInit    MX      %00
                PHB
                PHK
                PLB
                STA     _coremap
                STX     _coremap+2
                STZ     _coremap+4              ; the terminator
                SEP     #$20
                MX      %10
                LDA     #$A5                    ; the guard after it, which the
                STA     |KMem_Coremap_canary    ;   smoke test reads back
                REP     #$20
                MX      %00
                PHK
                PHK
                PLA
                AND     #$00FF
                TAY
                LDX     #_coremap
                LDA     #NMAP*4
                PLB
                RTL

_KTty_RmAlloc   MX      %00
                PHB
                PHK
                PLB
                JSR     Rm_Alloc
                PLB
                RTL

_KTty_RmFree    MX      %00
                PHB
                PHK
                PLB
                JSR     Rm_Free
                PLB
                RTL

_KTty_RmClaim   MX      %00
                PHB
                PHK
                PLB
                JSR     Rm_Claim
                PLB
                RTL

;------------------------------------------------------------------------------
; Rm_Alloc - malloc(coremap, size) with the bank rule.
; In:  A = pages, 1..256.  Out: C=1 + A = address; C=0 no room.
; MX %00.  Clobbers X/Y.
;------------------------------------------------------------------------------
Rm_Alloc        MX      %00
                STA     _rmSize
                LDA     #1
                STA     _rmStrict               ; pass 1 keeps whole banks whole
@ra_pass        LDX     #0
@ra_scan        LDA     _coremap,X
                BEQ     @ra_endPass
                CMP     _rmSize
                BCC     @ra_next                ; too small wherever p falls
                ; p = a, or the next bank's start if the request would cross
                LDA     _coremap+2,X
                AND     #$00FF
                CLC
                ADC     _rmSize
                CMP     #257
                LDA     _coremap+2,X
                BCC     @ra_p
                ORA     #$00FF
                INC
@ra_p           STA     _rmP
                LDA     _coremap+2,X
                CLC
                ADC     _coremap,X
                STA     _rmEnd                  ; one past the piece
                LDA     _rmP
                CLC
                ADC     _rmSize
                CMP     _rmEnd
                BEQ     @ra_fits
                BCS     @ra_next                ; p + size > end
@ra_fits        LDA     _rmStrict
                BEQ     @ra_take
                LDA     _rmSize
                CMP     #256
                BCS     @ra_take                ; a whole bank is never deferred
                LDA     _rmP
                AND     #$00FF
                BNE     @ra_take                ; p inside a partly used bank
                LDA     _rmEnd
                SEC
                SBC     _rmP
                CMP     #256
                BCS     @ra_next                ; p starts a wholly free bank
@ra_take        JSR     _Rm_Take
                BCS     @ra_out
@ra_next        INX
                INX
                INX
                INX
                BRA     @ra_scan
@ra_endPass     LDA     _rmStrict
                BEQ     @ra_none
                STZ     _rmStrict
                BRA     @ra_pass
@ra_none        CLC
@ra_out         RTS

;------------------------------------------------------------------------------
; Rm_Claim - take [addr, addr + size) out of the piece that holds it.
; In:  A = pages, X = address.  Out: C=1 taken; C=0 not wholly free, or the
; map is full.  MX %00.  Clobbers X/Y.
;------------------------------------------------------------------------------
Rm_Claim        MX      %00
                STA     _rmSize
                STX     _rmP
                LDX     #0
@rc_scan        LDA     _coremap,X
                BEQ     @rc_no
                LDA     _rmP
                CMP     _coremap+2,X
                BCC     @rc_next                ; addr below the piece
                LDA     _coremap+2,X
                CLC
                ADC     _coremap,X
                STA     _rmEnd
                LDA     _rmP
                CLC
                ADC     _rmSize
                CMP     _rmEnd
                BEQ     @rc_take
                BCC     @rc_take
@rc_next        INX
                INX
                INX
                INX
                BRA     @rc_scan
@rc_take        JMP     _Rm_Take
@rc_no          CLC
                RTS

;------------------------------------------------------------------------------
; _Rm_Take - take _rmSize pages at _rmP from the piece at X, which holds
; [_rmP, _rmP + _rmSize) and ends at _rmEnd.  When _rmP is not the piece's
; start the piece splits first, and that needs a free slot.
; Out: C=1 + A = _rmP; C=0 the map is full (X = the piece again).
;------------------------------------------------------------------------------
_Rm_Take        MX      %00
                LDA     _rmP
                CMP     _coremap+2,X
                BEQ     @rt_carve
                STX     _rmStart
                JSR     _Rm_Term
                CPX     #{NMAP-1}*4
                BCS     @rt_full
                JSR     _Rm_Up
                LDX     _rmStart
                LDA     _rmP
                SEC
                SBC     _coremap+2,X
                STA     _coremap,X              ; the left piece keeps [a, p)
                LDA     _rmEnd
                SEC
                SBC     _rmP
                STA     _coremap+4,X            ; the right one is [p, end)
                LDA     _rmP
                STA     _coremap+6,X
                INX
                INX
                INX
                INX
@rt_carve       LDA     _coremap,X
                SEC
                SBC     _rmSize
                STA     _coremap,X
                BEQ     @rt_gone
                LDA     _coremap+2,X
                CLC
                ADC     _rmSize
                STA     _coremap+2,X
                BRA     @rt_ok
@rt_gone        JSR     _Rm_Down                ; "move the rest of the map to the left"
@rt_ok          LDA     _rmP
                SEC
                RTS
@rt_full        LDX     _rmStart
                CLC
                RTS

;------------------------------------------------------------------------------
; Rm_Free - mfree(coremap, size, addr): sort the range into the map and
; combine it with a neighbour on either side.  A range that abuts neither
; needs a new slot.  Out: C=1 in the map; C=0 no slot, which NMAP rules out.
; In:  A = pages, X = address.  MX %00.  Clobbers X/Y.
;------------------------------------------------------------------------------
Rm_Free         MX      %00
                STA     _rmSize
                STX     _rmP
                LDX     #0
@rf_find        LDA     _coremap,X              ; the piece after the range
                BEQ     @rf_at
                LDA     _coremap+2,X
                CMP     _rmP
                BEQ     @rf_on
                BCS     @rf_at
@rf_on          INX
                INX
                INX
                INX
                BRA     @rf_find
@rf_at          CPX     #0
                BEQ     @rf_right
                LDA     _coremap-4+2,X          ; the piece on the left
                CLC
                ADC     _coremap-4,X
                CMP     _rmP
                BNE     @rf_right
                LDA     _coremap-4,X            ; abuts: grow it
                CLC
                ADC     _rmSize
                STA     _coremap-4,X
                LDA     _coremap,X              ; and take in the right one too?
                BEQ     @rf_done
                LDA     _rmP
                CLC
                ADC     _rmSize
                CMP     _coremap+2,X
                BNE     @rf_done
                LDA     _coremap-4,X
                CLC
                ADC     _coremap,X
                STA     _coremap-4,X
                JSR     _Rm_Down
                SEC
                RTS
@rf_right       LDA     _coremap,X
                BEQ     @rf_new
                LDA     _rmP
                CLC
                ADC     _rmSize
                CMP     _coremap+2,X
                BNE     @rf_new
                LDA     _rmP                    ; abuts the right one: extend it down
                STA     _coremap+2,X
                LDA     _coremap,X
                CLC
                ADC     _rmSize
                STA     _coremap,X
@rf_done        SEC
                RTS
@rf_new         STX     _rmStart
                JSR     _Rm_Term
                CPX     #{NMAP-1}*4
                BCS     @rf_lost
                JSR     _Rm_Up
                LDX     _rmStart
                LDA     _rmSize
                STA     _coremap,X
                LDA     _rmP
                STA     _coremap+2,X
                SEC
                RTS
@rf_lost        CLC
                RTS

;------------------------------------------------------------------------------
; Slot moves.  _Rm_Term: X -> the terminator's offset, from X on.  _Rm_Up:
; X = the terminator; every slot from _rmStart to it moves up one.
; _Rm_Down: X = a slot to drop; every slot after it moves down one.
;------------------------------------------------------------------------------
_Rm_Term        MX      %00
                LDA     _coremap,X
                BEQ     @rtm_out
                INX
                INX
                INX
                INX
                BRA     _Rm_Term
@rtm_out        RTS

_Rm_Up          MX      %00
                LDA     _coremap,X
                STA     _coremap+4,X
                LDA     _coremap+2,X
                STA     _coremap+6,X
                CPX     _rmStart
                BEQ     @ru_out
                DEX
                DEX
                DEX
                DEX
                BRA     _Rm_Up
@ru_out         RTS

_Rm_Down        MX      %00
                LDA     _coremap+6,X
                STA     _coremap+2,X
                LDA     _coremap+4,X
                STA     _coremap,X
                BEQ     @rd_out
                INX
                INX
                INX
                INX
                BRA     _Rm_Down
@rd_out         RTS
