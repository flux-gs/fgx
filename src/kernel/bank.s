;==============================================================================
; bank.s - the user pool's page map.
;
; FGX-Provenance: none.  Original FGX code.  The DESIGN is 2.11BSD's resource
; map (usr/sys/sys/subr_rmap.c), and its own description is quoted below with
; that attribution; none of upstream's code is carried (docs/PROVENANCE.md,
; "Ports and reimplementations").
;
; 2.11BSD's resource map (usr/sys/sys/subr_rmap.c, h/map.h), over the pool of
; user banks in 256-byte pages:
;
;   "A resource map is an array of structures each of which describes a
;    segment of the address space of an available resource.  The segments
;    are described by their base address and length, and sorted in address
;    order. ... Resources are allocated by taking part or all of one of the
;    segments of the map."
;
; _coremap holds {size, addr} pieces, 4 bytes each, in address order, size 0
; ending it; an address is bank << 8 | page.  Allocation is first fit and a
; free coalesces with its neighbours, as malloc() and mfree() do.  The map and
; the routines that keep it are in the tty bank (src/kernel/tty/rmap.s), which
; also says how many slots it has.  _freemem is its free pages, counted as
; mfree() counts them: "freemem += size".
;
; FGX's rule BSD does not have: no allocation crosses a bank, since a 65816
; code or data segment cannot span one.  Pieces coalesce freely; a request is
; placed at the first address of a piece from which it fits inside one bank,
; and the piece splits when that is not its start.  A request under a bank
; first looks for room that does not start a wholly free bank, so whole banks
; stay whole for data.  tools/coremap_model.py is this file's behaviour, in
; Python, and the coremap probe holds a dumped map to it.
;
; The pool floor is dynamic (_kUserFirstBank = _restBaseBank +
; REST_USER_FIRST_OFF); its size is the loader's claim, at most
; BANK_USER_COUNT.  Memory Manager grants (Bank_Alloc's dry-pool fallback)
; never enter the map: Bank_Free returns them by block-table lookup.
;
; Every routine runs with DBR = the kernel bank.
;==============================================================================

;------------------------------------------------------------------------------
; Bank_Init - the map holds one piece, the claimed pool.  Called once from
; FGX_Entry, after Tty_Init: the map is in the bank that checks and patches.
; Caller MX %00.  Clobbers A/X/Y.
;------------------------------------------------------------------------------
Bank_Init       ENT
                MX      %00
                PHP
                REP     #$30
                MX      %00
                ; The loader's CLAIMED bank count (KFGX_REST_COUNT) bounds the
                ; pool on a small-RAM machine; 0 is a loader that does not
                ; say, and gets the whole pool.
                LDA     #BANK_USER_COUNT
                STA     _rmPool
                LDAL    KFGX_REST_COUNT
                AND     #$00FF
                BEQ     @bi_count
                SEC
                SBC     #REST_USER_FIRST_OFF
                CMP     #BANK_USER_COUNT
                BCS     @bi_count
                STA     _rmPool
@bi_count       LDA     _rmPool
                XBA                             ; pages = banks << 8
                STA     _freemem
                LDA     _kUserFirstBank
                AND     #$00FF
                XBA
                TAX
                LDA     _freemem
_ktp139         JSL     KTTY_RM_INIT
                STA     _rmMapLen               ; for sysctl(2) and fgxmon
                STX     _rmMap
                STY     _rmMap+2
                PLP
                RTS

;------------------------------------------------------------------------------
; Bank_Alloc - a whole bank: the lowest wholly free one.
; Returns: C=1 + A = bank number.  C=0 + A = ENOMEM.
; Caller MX %00.  Preserves X/Y.
;------------------------------------------------------------------------------
Bank_Alloc      ENT
                MX      %00
                PHX
                PHY
                PHP
                REP     #$30
                MX      %00
@ba_try         LDA     #256
                JSR     _Rm_Get
                BCC     @ba_dry
                XBA                             ; the bank is the high byte
                AND     #$00FF
                BRA     @ba_ok
@ba_dry         ; Pool dry.  A cached text no process runs (text.s) holds
                ; pages, and so does a resident library no process uses
                ; (ld.mod); give one back and try again, a text first.  That
                ; is 2.11BSD's malloc(coremap) (subr_rmap.c): short of core it
                ; frees unused text images with xuncore() and retries.
_ktp114         JSL     KTTY_TEXT_RECLAIM       ; an unused text first
                BCS     @ba_try
_ktp111         JSL     KTTY_LD_RECLAIM         ; then an unused library
                BCS     @ba_try
                ; A Memory Manager bank, recorded as a kind=3 USER-GRANT
                ; block-table row: the boot pool is a working set, not the
                ; ceiling.  Refused (masked-IRQ context, table full, before
                ; the table) is ENOMEM.  Bank_Free returns these by table
                ; lookup; they are not in the map.
@ba_grant       LDA     #1                      ; one bank
                LDX     #3                      ; kind 3 = user grant
                JSR     _MM_ClaimBanksToRow     ; C=1 -> A = bank
                BCS     @ba_got
                ; Refused: the buffer cache holds what the Memory Manager
                ; would have given.  It returns a bank, and the claim is made
                ; again, until the cache has none left to give.
_kfp1101        JSL     KFAR_BUFRECLAIM         ; slot 85; bank byte patched
                CMP     #0
                BNE     @ba_grant
                BRA     @ba_fail
@ba_got         AND     #$00FF
@ba_ok          STA     _shTmp0
                PLP
                PLY
                PLX
                LDA     _shTmp0
                SEC
                RTS
@ba_fail        PLP
                PLY
                PLX
                LDA     #ENOMEM
                CLC
                RTS

;------------------------------------------------------------------------------
; Bank_Free - return a whole bank.  A pool bank goes back to the map; any
; other is an MM grant, disposed by block-table lookup, or a no-op if it is
; neither.
; Input:  A (low byte) = bank number.
; Caller MX %00.  Preserves X/Y.
;------------------------------------------------------------------------------
Bank_Free       ENT
                MX      %00
                PHX
                PHY
                PHP
                REP     #$30
                MX      %00
                AND     #$00FF
                STA     _shTmp1                 ; the bank
                SEC
                SBC     _kUserFirstBank         ; idx (wraps if below the pool)
                CMP     _rmPool
                BCC     @bf_pool
                LDA     _shTmp1
                LDX     #3                      ; kind 3 = user grant
                JSR     _BlkRow_DisposeByBank   ; C is advisory
                BRA     @bf_done
@bf_pool        LDA     _shTmp1
                XBA
                TAX                             ; X = bank << 8
                LDA     #256
                JSR     _Rm_Give
@bf_done        PLP
                PLY
                PLX
                RTS

;------------------------------------------------------------------------------
; Bank_MarkUsed - take a given pool bank out of the map.  No-op outside the
; pool, or if the bank is not wholly free.  Mod_RegisterPreLoaded uses it for
; the bank the loader pre-staged a module into, bypassing Bank_Alloc.
; Input:  A (low byte) = bank number.
; Caller MX %00.  Preserves X/Y.
;------------------------------------------------------------------------------
Bank_MarkUsed   ENT
                MX      %00
                PHX
                PHY
                PHP
                REP     #$30
                MX      %00
                AND     #$00FF
                STA     _shTmp1
                SEC
                SBC     _kUserFirstBank
                CMP     _rmPool
                BCS     @bmu_done
                LDA     _shTmp1
                XBA
                TAX
                LDA     #256
_ktp140         JSL     KTTY_RM_CLAIM
                BCC     @bmu_done
                LDA     _freemem
                SEC
                SBC     #256
                STA     _freemem
@bmu_done       PLP
                PLY
                PLX
                RTS

;------------------------------------------------------------------------------
; Core_Alloc - pages for a placed code segment.
; In:  A = pages, 1..255.  Out: C=1 + A = address (bank << 8 | page); C=0 no
; room after every unused text and library has been given back, retrying
; after each, as Bank_Alloc does.  Never asks the Memory Manager: a caller
; with no pages takes a whole bank from Bank_Alloc instead.
; Caller MX %00.  Preserves X/Y.
;------------------------------------------------------------------------------
Core_Alloc      ENT
                MX      %00
                PHX
                PHY
                PHP
                REP     #$30
                MX      %00
                PHA                             ; the request, across reclaims
@ca_try         LDA     1,S
                JSR     _Rm_Get
                BCS     @ca_ok
_ktp125         JSL     KTTY_TEXT_RECLAIM
                BCS     @ca_try
_ktp126         JSL     KTTY_LD_RECLAIM
                BCS     @ca_try
                PLA
                PLP
                PLY
                PLX
                CLC
                RTS
@ca_ok          STA     _shTmp0
                PLA
                PLP
                PLY
                PLX
                LDA     _shTmp0
                SEC
                RTS

;------------------------------------------------------------------------------
; Core_Free - give back what Core_Alloc or Bank_Alloc gave.
; In:  A = pages (0 = the whole bank, through Bank_Free), X = address.
; Caller MX %00.  Preserves X/Y.
;------------------------------------------------------------------------------
Core_Free       ENT
                MX      %00
                PHX
                PHY
                PHP
                REP     #$30
                MX      %00
                AND     #$00FF
                BNE     @cf_pages
                TXA
                XBA                             ; the bank
                JSR     Bank_Free
                BRA     @cf_out
@cf_pages       JSR     _Rm_Give
@cf_out         PLP
                PLY
                PLX
                RTS

;------------------------------------------------------------------------------
; _Rm_Get, _Rm_Give - the map's malloc and mfree, and the count of its pages.
; _Rm_Get:  A = pages, 1..256.  Out: C=1 + A = address; C=0 no room.
; _Rm_Give: A = pages, X = address.  MX %00.  Both clobber X/Y.
;------------------------------------------------------------------------------
_Rm_Get         MX      %00
                STA     _rmAsk
_ktp141         JSL     KTTY_RM_ALLOC
                BCC     @rg_out
                TAX
                LDA     _freemem
                SEC
                SBC     _rmAsk
                STA     _freemem
                TXA
                SEC
@rg_out         RTS

_Rm_Give        MX      %00
                STA     _rmAsk
                STX     _rmAskAt
_ktp142         JSL     KTTY_RM_FREE
                BCC     @rv_lost
                LDA     _freemem
                CLC
                ADC     _rmAsk
                STA     _freemem
                RTS
@rv_lost        LDA     #_rmLost1               ; mfree's "overflow, lost %u clicks"
                STA     _conStrPtr
                JSR     Kern_LogStrNoEOL
                LDA     _rmAsk
                JSR     Kern_LogDec16
                LDA     #_rmLost2
                STA     _conStrPtr
                JSR     Kern_LogStrNoEOL
                LDA     _rmAskAt
                JSR     Kern_LogHex16
                JMP     Kern_LogEOL

_rmLost1        ASC     'coremap: overflow, lost ',00
_rmLost2        ASC     ' pages at $',00
