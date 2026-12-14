;==============================================================================
; mmc_io.s - /dev/mmc0's transfers: the SD card in the A2FPGA card.  mmc(4).
;
; The registers are the card's (a2fpga/hdl/sd/sd_card.sv), in its register
; file: index at $C0B7 and $C0BC, data at $C0BD.  mmc.c starts the SD card.
;
; THE LOOPS ARE PLAIN ON PURPOSE.  On the IIgs the two bus cycles of a 16-bit
; access, the one that finds the 1 MHz clock and the store to memory that
; holds up the next access make four microseconds a word, whatever the
; accelerator does with the rest; unrolled or through the direct page they were
; no faster, measured on a 15 MHz TransWarp GS.
;
; THE CARD'S REGISTERS BELONG TO THE CONSOLE TOO, some of them in an
; interrupt (the pointer), so an index and what goes through it are one
; sequence with interrupts off.  The 512 bytes have ports of their own, and
; interrupts may come in between.
;
; NOT RE-ENTRANT, as the block layer is not: nothing here sleeps.
;==============================================================================

MMC_IDXLO       EQU     $E0C0B7
MMC_IDXHI       EQU     $E0C0BC
MMC_DATA        EQU     $E0C0BD
MMC_PORT        EQU     $E0C0B2                 ; and $E0C0B3
MMC_SIG         EQU     $E0C0B0                 ; "A2FG" while it is locked
MMC_GUARD       EQU     $E0C0BE
MMC_R_LBA       EQU     $0502                   ; 4 bytes, then the command,
MMC_R_STATUS    EQU     $0507                   ;   then this, which stays
MMC_R_REASON    EQU     $0508
MMC_ENXIO       EQU     6
MMC_EIO         EQU     5

_mmcUp          DA      0                       ; mmcattach has done its work
_mmcShut        DA      0                       ; we opened the registers: close them
_mmcWrote       DA      0                       ; the last one was a write
_mmcTries       DA      0
_mmcCmd         DA      0                       ; 1 read, 2 write
_mmcLba         DS      4
_mmcBuf         DA      0
_mmcLeft        DA      0                       ; sectors

;------------------------------------------------------------------------------
; _KTty_MmcIo - slot 72: bio_strategy's, for MMC_MAJOR.
;
;   mmcio(unit, blkhi, blklo, addr, isread) -> 0 or an errno
;
; One file system block, two sectors.  Entered as C calls C, with the caller's
; D; sets its own DBR.
;
; A WRITE'S ERROR MAY BE AN EARLIER WRITE'S: the card takes two sectors before
; it has written them.  So after a write an error is reported and never tried
; again, or the block that was lost would be lost without a word.  A read that
; fails is tried once more with the SD card started afresh at half the speed.
;------------------------------------------------------------------------------
_KTty_MmcIo     MX      %00
                PHB
                PHK
                PLB
                ; 5,S unit  7,S blkhi  9,S blklo  11,S addr  13,S bank  15,S isread
                STZ     _mmcTries
@mi_again       JSR     _Mmc_Open
                BCS     @mi_nxio
                LDA     _mmcUp
                BNE     @mi_up
                PHK                             ; mmcattach returns RTL
                PEA     @mi_att-1
                JMP     mmcattach
@mi_att         CMP     #0
                BEQ     *+5
                JMP     @mi_err
                INC     _mmcUp

@mi_up          LDA     5,S
                ASL
                ASL
                ASL
                TAX                             ; its mmcpart
                LDA     9,S                     ; blocks of 1 KB -> sectors
                ASL
                STA     _mmcLba
                LDA     7,S
                ROL
                STA     _mmcLba+2
                BCS     @mi_nxio
                LDA     mmcpart+4,X             ; both of them inside it?
                SEC
                SBC     _mmcLba
                TAY
                LDA     mmcpart+6,X
                SBC     _mmcLba+2
                BCC     @mi_nxio
                BNE     @mi_in
                CPY     #2
                BCS     @mi_in
@mi_nxio        LDA     #MMC_ENXIO
                JMP     @mi_err
@mi_in          CLC
                LDA     _mmcLba
                ADC     mmcpart,X
                STA     _mmcLba
                LDA     _mmcLba+2
                ADC     mmcpart+2,X
                STA     _mmcLba+2
                LDA     11,S
                STA     _mmcBuf
                LDA     #2
                STA     _mmcLeft
                LDY     #1
                LDA     15,S
                BNE     *+3
                INY
                STY     _mmcCmd

@mi_sector      JSR     _Mmc_Ask
                BCS     @mi_bad
                LDX     _mmcBuf
                LDY     #256                    ; words
                LDA     _mmcCmd
                STA     _mmcWrote               ; 1 or 2; _Mmc_Ask saw no error
                LSR
                SEP     #$20
                MX      %10
                LDA     13,S
                PHA
                REP     #$20
                MX      %00
                PLB                             ; DBR = the buffer's bank
                BCC     @mi_wr
@mi_rd          LDAL    MMC_PORT
                STA     |$0000,X
                INX
                INX
                DEY
                BNE     @mi_rd
                BRA     @mi_moved
@mi_wr          LDA     |$0000,X
                STAL    MMC_PORT
                INX
                INX
                DEY
                BNE     @mi_wr
@mi_moved       PHK
                PLB
                STX     _mmcBuf
                INC     _mmcLba
                BNE     *+5
                INC     _mmcLba+2
                DEC     _mmcLeft
                BNE     @mi_sector
                LDA     7,S                     ; the first block of the whole
                ORA     9,S                     ;   card was written: the next
                ORA     5,S                     ;   one reads the new table
                BNE     @mi_ok
                LDA     _mmcCmd
                LSR
                BCS     @mi_ok
                STZ     _mmcUp
@mi_ok          LDA     #0
@mi_err         JSR     _Mmc_Close              ; keeps A
                PLB
                RTL

@mi_bad         STZ     _mmcUp                  ; start it afresh at the next use
                LDA     #1
                STA     mmcclk
                LDA     _mmcTries
                BNE     @mi_eio
                LDA     _mmcCmd
                ORA     _mmcWrote
                AND     #2
                BNE     @mi_eio
                INC     _mmcTries
                JSR     _Mmc_Close
                JMP     @mi_again
@mi_eio         STZ     _mmcWrote
                LDA     #MMC_EIO
                BRA     @mi_err

;------------------------------------------------------------------------------
; _Mmc_Open - the card's registers, open.  C=1: there is no such card.
;
; a2fcon.mod keeps them open while it has the card, and _kCardC0B0 is not 0.
; Before it is loaded, or without it, they are locked and the card answers
; with its signature: then they are opened for this transfer and closed after
; it, so that a2fcon finds the card as it expects to.  Nothing is written
; before the signature was read.
;------------------------------------------------------------------------------
_Mmc_Open       MX      %00
                STZ     _mmcShut
                LDAL    MMC_SIG
                CMP     #$3241                  ; "A2"
                BNE     @mo_open
                LDAL    MMC_SIG+2
                CMP     #$4746                  ; "FG"
                BNE     @mo_open
                INC     _mmcShut
                PHP
                SEI
                SEP     #$20
                MX      %10
                LDA     #$00
                STAL    MMC_GUARD
                LDA     #$A2
                STAL    MMC_GUARD
                LDA     #$5A
                STAL    MMC_GUARD
                LDA     #$C3
                STAL    MMC_GUARD
                PLP
                MX      %00
                CLC
                RTS
@mo_open        LDA     _mmcUp
                BNE     @mo_yes
_ctp114         LDAL    _kCardC0B0
                BNE     @mo_yes
                SEC
                RTS
@mo_yes         CLC
                RTS

_Mmc_Close      MX      %00
                PHA
                LDA     _mmcShut
                BEQ     @mc_done
                SEP     #$20
                MX      %10
                LDA     #0
                STAL    MMC_GUARD
                REP     #$20
                MX      %00
@mc_done        PLA
                RTS

;------------------------------------------------------------------------------
; _Mmc_Ask - sector _mmcLba, command _mmcCmd, and wait until its 512 bytes can
; go.  C=1: an error, A = the card's reason.  Clobbers A, X, Y.
;
; A hundred looks at a time with interrupts off, about 0.2 ms.  The card gives
; up by itself after a quarter of a second (a read) or half of one (a write);
; the count here is for a card that has stopped answering at all.
;------------------------------------------------------------------------------
_Mmc_Ask        MX      %00
                PHP
                SEI
                SEP     #$20
                MX      %10
                LDA     #<MMC_R_LBA
                STAL    MMC_IDXLO
                LDA     #>MMC_R_LBA
                STAL    MMC_IDXHI
                LDA     _mmcLba
                STAL    MMC_DATA
                LDA     _mmcLba+1
                STAL    MMC_DATA
                LDA     _mmcLba+2
                STAL    MMC_DATA
                LDA     _mmcLba+3
                STAL    MMC_DATA
                LDA     _mmcCmd
                STAL    MMC_DATA
                LDY     #5000
@ma_look        LDX     #100
@ma_l           LDAL    MMC_DATA
                BPL     @ma_got
                DEX
                BNE     @ma_l
                DEY
                BEQ     @ma_dead
                CLI                             ; let one in
                NOP
                SEI
                LDA     #<MMC_R_STATUS
                STAL    MMC_IDXLO
                LDA     #>MMC_R_STATUS
                STAL    MMC_IDXHI
                BRA     @ma_look
@ma_got         AND     #$40
                BNE     @ma_bad
                PLP
                MX      %00
                CLC
                RTS
@ma_bad         MX      %10
                LDA     #<MMC_R_REASON
                STAL    MMC_IDXLO
                LDAL    MMC_DATA
@ma_dead        PLP
                MX      %00
                AND     #$00FF
                SEC
                RTS

;------------------------------------------------------------------------------
; For mmc.c, as C calls them, RTL, arguments from 4,S.
;
; mmcwr(index, v)   mmcrd(index) -> its byte   mmcraw(v) -> the byte that came back
; mmcask(hi, lo, cmd) -> 0 or 1                mmcword() -> a word of the 512 bytes
;------------------------------------------------------------------------------
mmcwr           MX      %00
                LDA     6,S
                TAY
                LDA     4,S
                PHP
                SEI
                JSR     _Mmc_Index
                SEP     #$20
                MX      %10
                TYA
                STAL    MMC_DATA
                PLP
                MX      %00
                RTL

mmcrd           LDA     4,S
                PHP
                SEI
                JSR     _Mmc_Index
                SEP     #$20
                MX      %10
                LDAL    MMC_DATA
                PLP
                MX      %00
                AND     #$00FF
                RTL

_Mmc_Index      SEP     #$20
                MX      %10
                STAL    MMC_IDXLO
                XBA
                STAL    MMC_IDXHI
                REP     #$20
                MX      %00
                RTS

mmcraw          LDA     4,S
                TAY
                PHP
                SEI
                SEP     #$20
                MX      %10
                LDA     #$01                    ; R_RAW
                STAL    MMC_IDXLO
                LDA     #$05
                STAL    MMC_IDXHI
                TYA
                STAL    MMC_DATA
                LDA     #<MMC_R_STATUS
                STAL    MMC_IDXLO
                LDX     #1000                   ; a byte takes 19 us
@mr_busy        LDAL    MMC_DATA
                AND     #$08
                BEQ     @mr_there
                DEX
                BNE     @mr_busy
@mr_there
                LDA     #$01
                STAL    MMC_IDXLO
                LDAL    MMC_DATA
                PLP
                MX      %00
                AND     #$00FF
                RTL

mmcask          LDA     4,S
                STA     _mmcLba+2
                LDA     6,S
                STA     _mmcLba
                LDA     8,S
                STA     _mmcCmd
                JSR     _Mmc_Ask
                LDA     #0
                ROL
                RTL

mmcword         LDAL    MMC_PORT
                RTL
