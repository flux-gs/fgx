                FGX2_MODE 3
;---------------------------------------
; fcc 0.0 — generated from slptraddr.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT _slptraddr_next
_slptraddr_next            ENT
                PHA
_slptraddr_next_stkok
                LDA     _slptraddr_next_sl_s+2
                STA     _fcc_fpr0+2
                LDA     _slptraddr_next_sl_s
                STA     _fcc_fpr0
                LDY     #2
                LDA     [_fcc_fpr0],Y
                STA     1,S   ; fccstk d=0 b=1
                LDA     _slptraddr_next_sl_s+2
                STA     _fcc_fpr0+2
                LDA     _slptraddr_next_sl_s
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                AND     #$00FF
                BEQ     _slptraddr_L0
                LDA     _slptraddr_next_sl_s+2
                STA     _fcc_ptr+2
                LDA     _slptraddr_next_sl_s
                CLC
                ADC     #4
                STA     _slptraddr_next_sl_s
                TAY
                LDA     _fcc_ptr+2
                STA     _slptraddr_next_sl_s+2
                TYA
_slptraddr_L0
                LDA     1,S   ; fccstk d=0 b=1
                PLX
                RTL
_slptraddr_next_FRAMESIZE   EQU     2
_slptraddr_next_STKGUARD    EQU     0
                FGX2_EXPORT main
main            ENT
                PHA
main_stkok
                LDA     #0
                STA     1,S   ; fccstk d=0 b=1
                FGX2_FARCALL _slptraddr_next
                CMP     #3
                BNE     _slptraddr_L1
                FGX2_FARCALL _slptraddr_next
                CMP     #5
                BNE     _slptraddr_L1
                FGX2_FARCALL _slptraddr_next
                CMP     #0
                BNE     _slptraddr_L1
                LDA     1,S   ; fccstk d=0 b=1
                CLC
                ADC     #6
                STA     1,S   ; fccstk d=0 b=1
_slptraddr_L1
                LDA     main_sl_third+2
                STA     _fcc_fpr0+2
                LDA     main_sl_third
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                CMP     #30
                BNE     _slptraddr_L2
                LDA     1,S   ; fccstk d=0 b=1
                CLC
                ADC     #6
                STA     1,S   ; fccstk d=0 b=1
_slptraddr_L2
                LDA     main_sl_second+2
                STA     _fcc_fpr0+2
                LDA     main_sl_second
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                CMP     #20
                BNE     _slptraddr_L3
                LDA     1,S   ; fccstk d=0 b=1
                CLC
                ADC     #6
                STA     1,S   ; fccstk d=0 b=1
_slptraddr_L3
                LDA     #1
                STA     _fcc_tmp_b
                LDA     main_sl_name+2
                STA     _fcc_ptr+2
                LDA     main_sl_name
                CLC
                ADC     _fcc_tmp_b
                STA     _fcc_ptr
                LDA     [_fcc_ptr]
                AND     #$00FF
                CMP     #98
                BNE     _slptraddr_L4
                LDA     1,S   ; fccstk d=0 b=1
                CLC
                ADC     #6
                STA     1,S   ; fccstk d=0 b=1
_slptraddr_L4
                LDA     main_sl_cast+2
                STA     _fcc_fpr0+2
                LDA     main_sl_cast
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                CMP     #7
                BNE     _slptraddr_L5
                LDA     1,S   ; fccstk d=0 b=1
                CLC
                ADC     #6
                STA     1,S   ; fccstk d=0 b=1
_slptraddr_L5
                LDA     main_sl_last+2
                STA     _fcc_fpr0+2
                LDA     main_sl_last
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                AND     #$00FF
                CMP     #111
                BNE     _slptraddr_L6
                LDA     1,S   ; fccstk d=0 b=1
                CLC
                ADC     #6
                STA     1,S   ; fccstk d=0 b=1
_slptraddr_L6
                LDA     main_sl_last+2
                STA     _fcc_fpr0+2
                LDA     main_sl_last
                STA     _fcc_fpr0
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr1+2
                LDA     #main_sl_buf
                STA     _fcc_fpr1
                PLA
                LDA     _fcc_fpr0
                SEC
                SBC     _fcc_fpr1
                CMP     #4
                BNE     _slptraddr_L7
                LDA     1,S   ; fccstk d=0 b=1
                CLC
                ADC     #6
                STA     1,S   ; fccstk d=0 b=1
_slptraddr_L7
                LDA     1,S   ; fccstk d=0 b=1
                PLX
                RTL
main_FRAMESIZE   EQU     2
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 6
