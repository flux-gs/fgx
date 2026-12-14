;==============================================================================
; a2fpga.s - the A2FPGA card's registers: slot 3's I/O space, whichever slot
; the card is in.  The card's driver guide is the authority: a2fpga-ccc,
; boards/a2n20v2-GS/docs/GS_EXTENSIONS.md, "Operating-system driver guide".
;
; Every multi-access sequence (the unlock key, an index then its data, the
; four bytes of a cell, a glyph's eight rows) runs with interrupts off, with
; 8-bit accesses only, and A2F_DATA is never the operand of a
; read-modify-write instruction: those read it too, advancing the index.
;==============================================================================

A2F_CTL         EQU     $E0C0B0         ; format, test pattern and page control
A2F_STREAM      EQU     $E0C0B2         ; streaming write port
A2F_SPLO        EQU     $E0C0B3         ; streaming pointer bits 7:0
A2F_SPHI        EQU     $E0C0B4         ; streaming pointer bits 15:8
A2F_SPX         EQU     $E0C0B6         ; pointer bits 17:16, commands
A2F_IDXLO       EQU     $E0C0B7         ; register-file index bits 7:0
A2F_IDXHI       EQU     $E0C0BC         ; register-file index bits 15:8
A2F_DATA        EQU     $E0C0BD         ; register-file data; auto-increments
A2F_GUARD       EQU     $E0C0BE         ; unlock key, status, font aperture

A2F_PASSTHRU    EQU     $48             ; A2F_CTL: the IIgs's own video on HDMI
A2F_BUSY        EQU     $41             ; A2F_GUARD: queue or SDRAM busy

; Register-file indexes.
A2F_R_FORMAT    EQU     $0004           ; interface format version, $01
A2F_R_CURSOR    EQU     $0100           ; CURSOR_COL, CURSOR_ROW, CURSOR_CTL
A2F_R_ORIGIN    EQU     $0103           ; SCROLL_ORIGIN
A2F_R_CELL      EQU     $0104           ; CELL_COL, CELL_ROW, CELL_B0-B3
A2F_R_PALETTE   EQU     $0200           ; entry n at +2n: GB, then R (commits)
A2F_R_ARM       EQU     $010A           ; extended mode: a mode numbered 8 or
                                        ;   above here, then format 111 ($8F)
A2F_R_FONT      EQU     $1000           ; 8-row font, glyph*8 + row, write-only:
                                        ;   a row, the leftmost pixel in bit 7
                                        ;   (feature bit 11)
A2F_R_FONT16    EQU     $2000           ; 16-row font, glyph*16 + row, the same
                                        ;   form, for 8x16 cells (feature bit 12)
A2F_FEAT_FONT16 EQU     $10             ; feature bit 12, in the bitmap's high
                                        ;   byte
A2F_R_FILL      EQU     $010B           ; CELL_FILL low, then high: the high
                                        ;   byte repeats the last stored cell
                                        ;   that many cells on (feature bit 13)
A2F_FEAT_FILL   EQU     $20             ; feature bit 13, in the high byte
A2F_R_ROWMAP    EQU     $0400           ; row map: entry n the memory row ring
                                        ;   row n shows, $0400-$043F
A2F_FEAT_ROWMAP EQU     $40             ; feature bit 14, in the high byte
A2F_PENDING     EQU     $01             ; A2F_GUARD: writes queued or a fill
                                        ;   still running
