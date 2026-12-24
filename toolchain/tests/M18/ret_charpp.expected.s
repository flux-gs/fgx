                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from ret_charpp.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT fill
fill            ENT
                PEI     _fcc_fb
                TSC
fill_stkok
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     #tab
                PHA
                LDA     #0
                CLC
                ADC     1,S
                TAY
                PLA
                TYA
                PHA
                LDA     10+fill_FRAMESIZE,S   ; fccstk d=2 b=8 fs
                STA     _fcc_fpr0+2
                LDA     8+fill_FRAMESIZE,S   ; fccstk d=2 b=6 fs
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                STA     _fcc_ptr+2
                LDA     _fcc_fpr0
                TAY
                LDA     1,S
                TAX
                TYA
                STA:    $0000,X
                SEP     #$20
                MX      %10
                LDA     _fcc_ptr+2
                STA:    $0002,X
                REP     #$20
                MX      %00
                PLA
                LDA     #tab
                PHA
                LDA     #4
                CLC
                ADC     1,S
                TAY
                PLA
                TYA
                PHA
                LDA     14+fill_FRAMESIZE,S   ; fccstk d=2 b=12 fs
                STA     _fcc_fpr0+2
                LDA     12+fill_FRAMESIZE,S   ; fccstk d=2 b=10 fs
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                STA     _fcc_ptr+2
                LDA     _fcc_fpr0
                TAY
                LDA     1,S
                TAX
                TYA
                STA:    $0000,X
                SEP     #$20
                MX      %10
                LDA     _fcc_ptr+2
                STA:    $0002,X
                REP     #$20
                MX      %00
                PLA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #tab
                STA     _fcc_fpr0
                PLA
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
fill_FRAMESIZE   EQU     0
fill_STKGUARD    EQU     0
                FGX2_EXPORT main
main            ENT
                PEI     _fcc_img16
                PEI     _fcc_img17
                PHA
                PHA
main_stkok
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_ret_charpp_S1
                PEI     _fcc_fpr0+2
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_ret_charpp_S0
                PEI     _fcc_fpr0+2
                PHA
                FGX2_FARCALL fill
                PLY
                PLY
                PLY
                PLY
                LDA     _fcc_fpr0+2
                STA     _fcc_img17
                LDA     _fcc_fpr0
                STA     _fcc_img16
                LDA     _fcc_img17
                STA     _fcc_ptr+2
                LDA     _fcc_img16
                PHA
                LDA     #0
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                LDY     #2
                LDA     [_fcc_ptr],Y
                AND     #$00FF
                STA     _fcc_fpr0+2
                LDA     [_fcc_ptr]
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                AND     #$00FF
                PHA
                LDA     _fcc_img17
                STA     _fcc_ptr+2
                LDA     _fcc_img16
                PHA
                LDA     #4
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                LDY     #2
                LDA     [_fcc_ptr],Y
                AND     #$00FF
                STA     _fcc_fpr0+2
                LDA     [_fcc_ptr]
                INC
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                AND     #$00FF
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
                PLX
                PLX
                PLX
                STX     _fcc_img17
                PLX
                STX     _fcc_img16
                RTL
main_FRAMESIZE   EQU     8
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 4
