                FGX2_MODE 3
;---------------------------------------
; fcc 0.0 — generated from memcmp_words.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT main
main            ENT
                PEI     _fcc_img16
                PEI     _fcc_img17
                TSC
                SEC
                SBC     #main_FRAMESIZE-4
main_stkok        TCS
                LDA     #0
                STA     5,S   ; fccstk d=0 b=5
                LDA     #0
                STA     _fcc_img16
_memcmp_words_L0
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img16
                TAX
                SEC
                SBC     #9
                BVC     _memcmp_words_L3
                EOR     #$8000
_memcmp_words_L3
                BPL     _memcmp_words_L2
                LDA     #a
                PHA
                LDA     _fcc_img16
                CLC
                ADC     1,S
                TAY
                PLA
                TYA
                PHA
                LDA     _fcc_img16
                CLC
                ADC     #b
                STA     _fcc_fpr0
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     _fcc_img16
                SEP     #$20
                MX      %10
                STA     [_fcc_fpr0]
                REP     #$20
                MX      %00
                AND     #$00FF
                TAY
                LDA     1,S
                TAX
                TYA
                SEP     #$20
                MX      %10
                STA:    $0000,X
                REP     #$20
                MX      %00
                PLA
_memcmp_words_L1
                INC     _fcc_img16
                BRA     _memcmp_words_L0
_memcmp_words_L2
                LDA     #0
                STA     _fcc_img17
_memcmp_words_L4
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img17
                TAX
                SEC
                SBC     #9
                BVC     _memcmp_words_L7
                EOR     #$8000
_memcmp_words_L7
                BMI     *+5
                BRL     _memcmp_words_L6
                LDA     #0
                STA     _fcc_img16
_memcmp_words_L8
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img16
                TAX
                SEC
                SBC     #9
                BVC     _memcmp_words_L11
                EOR     #$8000
_memcmp_words_L11
                BMI     *+5
                BRL     _memcmp_words_L10
                LDA     #a
                PHA
                LDA     _fcc_img16
                CLC
                ADC     1,S
                TAY
                PLA
                TYA
                PHA
                LDA     #127
                TAY
                LDA     1,S
                TAX
                TYA
                SEP     #$20
                MX      %10
                STA:    $0000,X
                REP     #$20
                MX      %00
                PLA
                LDA     #b
                PHA
                LDA     _fcc_img16
                CLC
                ADC     1,S
                TAY
                PLA
                TYA
                PHA
                LDA     #128
                TAY
                LDA     1,S
                TAX
                TYA
                SEP     #$20
                MX      %10
                STA:    $0000,X
                REP     #$20
                MX      %00
                PLA
                LDA     _fcc_img16
                SEC
                SBC     #8
                BVC     _memcmp_words_L13
                EOR     #$8000
_memcmp_words_L13
                BPL     _memcmp_words_L12
                LDA     #a
                PHA
                LDA     _fcc_img16
                INC
                CLC
                ADC     1,S
                TAY
                PLA
                TYA
                PHA
                LDA     #255
                TAY
                LDA     1,S
                TAX
                TYA
                SEP     #$20
                MX      %10
                STA:    $0000,X
                REP     #$20
                MX      %00
                PLA
                LDA     #b
                PHA
                LDA     _fcc_img16
                INC
                CLC
                ADC     1,S
                TAY
                PLA
                TYA
                PHA
                LDA     #0
                TAY
                LDA     1,S
                TAX
                TYA
                SEP     #$20
                MX      %10
                STA:    $0000,X
                REP     #$20
                MX      %00
                PLA
_memcmp_words_L12
                LDA     _fcc_img16
                SEC
                SBC     _fcc_img17
                BVC     _memcmp_words_L17
                EOR     #$8000
_memcmp_words_L17
                BPL     _memcmp_words_L15
                LDA     _fcc_img17
                PHA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #b
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #a
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL memcmp
                TAY
                TSC
                CLC
                ADC     #10
                TCS
                TYA
                BPL     _memcmp_words_L18
                LDA     _fcc_img17
                PHA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #a
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #b
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL memcmp
                TAY
                TSC
                CLC
                ADC     #10
                TCS
                TYA
                BMI     _memcmp_words_L18
                BEQ     _memcmp_words_L18
_memcmp_words_L20
                LDA     #0
                BRA     _memcmp_words_L19
_memcmp_words_L18
                LDA     #1
_memcmp_words_L19
                BRA     _memcmp_words_L16
_memcmp_words_L15
                LDA     _fcc_img17
                PHA
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #b
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #a
                STA     _fcc_fpr0
                PLA
                PEI     _fcc_fpr0+2
                PEI     _fcc_fpr0
                FGX2_FARCALL memcmp
                TAY
                TSC
                CLC
                ADC     #10
                TCS
                TYA
                TAX
                STZ     _fcc_tmp_b
                TXA
                JSR     _fcc_ne16
_memcmp_words_L16
                CMP     #0
                BEQ     _memcmp_words_L14
                LDA     5,S   ; fccstk d=0 b=5
                INC
                STA     5,S   ; fccstk d=0 b=5
_memcmp_words_L14
                LDA     #a
                PHA
                LDA     _fcc_img16
                CLC
                ADC     1,S
                TAY
                PLA
                TYA
                PHA
                LDA     _fcc_img16
                CLC
                ADC     #b
                STA     _fcc_fpr0
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     _fcc_img16
                SEP     #$20
                MX      %10
                STA     [_fcc_fpr0]
                REP     #$20
                MX      %00
                AND     #$00FF
                TAY
                LDA     1,S
                TAX
                TYA
                SEP     #$20
                MX      %10
                STA:    $0000,X
                REP     #$20
                MX      %00
                PLA
                LDA     _fcc_img16
                TAX
                SEC
                SBC     #8
                BVC     _memcmp_words_L22
                EOR     #$8000
_memcmp_words_L22
                BPL     _memcmp_words_L21
                LDA     #a
                PHA
                LDA     _fcc_img16
                INC
                CLC
                ADC     1,S
                TAY
                PLA
                TYA
                PHA
                LDA     _fcc_img16
                INC
                CLC
                ADC     #b
                STA     _fcc_fpr0
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     _fcc_img16
                CLC
                ADC     #1
                SEP     #$20
                MX      %10
                STA     [_fcc_fpr0]
                REP     #$20
                MX      %00
                AND     #$00FF
                TAY
                LDA     1,S
                TAX
                TYA
                SEP     #$20
                MX      %10
                STA:    $0000,X
                REP     #$20
                MX      %00
                PLA
_memcmp_words_L21
_memcmp_words_L9
                INC     _fcc_img16
                BRL     _memcmp_words_L8
_memcmp_words_L10
_memcmp_words_L5
                INC     _fcc_img17
                BRL     _memcmp_words_L4
_memcmp_words_L6
                LDA     5,S   ; fccstk d=0 b=5
                BEQ     _memcmp_words_L23
                LDA     5,S   ; fccstk d=0 b=5
                BRA     _memcmp_words_L24
_memcmp_words_L23
                LDA     #42
_memcmp_words_L24
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE-4
                TCS
                PLA
                STA     _fcc_img17
                PLA
                STA     _fcc_img16
                TYA
                RTL
main_FRAMESIZE   EQU     10
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 5
