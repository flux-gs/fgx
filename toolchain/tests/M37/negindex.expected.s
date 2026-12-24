                FGX2_MODE 3
;---------------------------------------
; fcc 0.0 — generated from negindex.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT main
main            ENT
                TSC
                SEC
                SBC     #main_FRAMESIZE
main_stkok        TCS
                LDA     #0
                STA     _fcc_img0
_negindex_L0
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img0
                SEC
                SBC     #6
                BVC     _negindex_L3
                EOR     #$8000
_negindex_L3
                BPL     _negindex_L2
                LDA     #_negindex_ai
                PHA
                LDA     _fcc_img0
                ASL
                CLC
                ADC     1,S
                TAY
                PLA
                TYA
                PHA
                LDA     _fcc_img0
                CLC
                ADC     #256
                TAY
                LDA     1,S
                TAX
                TYA
                STA:    $0000,X
                PLA
                LDA     #_negindex_ac
                PHA
                LDA     _fcc_img0
                CLC
                ADC     1,S
                TAY
                PLA
                TYA
                PHA
                LDA     _fcc_img0
                CLC
                ADC     #16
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
_negindex_L1
                INC     _fcc_img0
                BRA     _negindex_L0
_negindex_L2
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_negindex_ai+4
                STA     _fcc_fpr0
                PLA
                LDA     _fcc_fpr0+2
                STA     _fcc_img3
                LDA     _fcc_fpr0
                STA     _fcc_img2
                LDA     _fcc_img3
                STA     _fcc_ptr+2
                LDA     _fcc_img2
                PHA
                LDA     #65534
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                LDA     [_fcc_ptr]
                CMP     #257
                BEQ     _negindex_L4
                LDA     #50
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                TYA
                RTL
_negindex_L4
                LDA     _fcc_img3
                STA     _fcc_ptr+2
                LDA     _fcc_img2
                PHA
                LDA     #65532
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                LDA     [_fcc_ptr]
                CMP     #256
                BEQ     _negindex_L5
                LDA     #51
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                TYA
                RTL
_negindex_L5
                LDA     #$FFFF
                STA     _fcc_img1
                LDA     _fcc_img3
                STA     _fcc_ptr+2
                LDA     _fcc_img2
                PHA
                LDA     _fcc_img1
                ASL
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                LDA     [_fcc_ptr]
                CMP     #257
                BEQ     _negindex_L6
                LDA     #52
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                TYA
                RTL
_negindex_L6
                LDA     #1
                STA     _fcc_img1
                LDA     _fcc_img3
                STA     _fcc_ptr+2
                LDA     _fcc_img2
                PHA
                LDA     _fcc_img1
                ASL
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                LDA     [_fcc_ptr]
                CMP     #259
                BEQ     _negindex_L7
                LDA     #53
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                TYA
                RTL
_negindex_L7
                LDA     _fcc_img3
                STA     _fcc_ptr+2
                LDA     _fcc_img2
                PHA
                LDA     #2
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                LDA     [_fcc_ptr]
                CMP     #259
                BEQ     _negindex_L8
                LDA     #54
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                TYA
                RTL
_negindex_L8
                LDA     _fcc_img3
                STA     _fcc_ptr+2
                LDA     _fcc_img2
                PHA
                LDA     #0
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                LDA     [_fcc_ptr]
                CMP     #258
                BEQ     _negindex_L9
                LDA     #55
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                TYA
                RTL
_negindex_L9
                LDA     _fcc_img3
                STA     _fcc_fpr0+2
                LDA     _fcc_img2
                DEC
                DEC
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                CMP     #257
                BEQ     _negindex_L10
                LDA     #56
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                TYA
                RTL
_negindex_L10
                LDA     _fcc_img3
                STA     _fcc_fpr0+2
                LDA     _fcc_img2
                INC
                INC
                STA     _fcc_fpr0
                LDA     [_fcc_fpr0]
                CMP     #259
                BEQ     _negindex_L11
                LDA     #57
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                TYA
                RTL
_negindex_L11
                LDA     _fcc_img3
                STA     _fcc_ptr+2
                LDA     _fcc_img2
                PHA
                LDA     #65534
                CLC
                ADC     1,S
                TAY
                PLA
                TYA
                TAY
                LDA     _fcc_ptr+2
                PHA
                TYA
                PHA
                LDA     #1911
                TAY
                LDA     1,S
                STA     _fcc_ptr
                LDA     3,S
                STA     _fcc_ptr+2
                TYA
                STA     [_fcc_ptr]
                PLA
                PLA
                TYA
                LDX     #2
                LDA:    _negindex_ai,X
                CMP     #1911
                BEQ     _negindex_L12
                LDA     #58
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                TYA
                RTL
_negindex_L12
                LDX     #0
                LDA:    _negindex_ai,X
                CMP     #256
                BEQ     _negindex_L13
                LDA     #59
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                TYA
                RTL
_negindex_L13
                LDX     #4
                LDA:    _negindex_ai,X
                CMP     #258
                BEQ     _negindex_L14
                LDA     #60
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                TYA
                RTL
_negindex_L14
                LDA     #257
                STA     _negindex_ai+2
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #_negindex_ac+2
                STA     _fcc_fpr0
                PLA
                LDA     _fcc_fpr0+2
                STA     _fcc_img5
                LDA     _fcc_fpr0
                STA     _fcc_img4
                LDA     _fcc_img5
                STA     _fcc_ptr+2
                LDA     _fcc_img4
                PHA
                LDA     #$FFFF
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                LDA     [_fcc_ptr]
                AND     #$00FF
                CMP     #17
                BEQ     _negindex_L15
                LDA     #61
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                TYA
                RTL
_negindex_L15
                LDA     _fcc_img5
                STA     _fcc_ptr+2
                LDA     _fcc_img4
                PHA
                LDA     #1
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                LDA     [_fcc_ptr]
                AND     #$00FF
                CMP     #19
                BEQ     _negindex_L16
                LDA     #62
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                TYA
                RTL
_negindex_L16
                LDA     #42
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                TYA
                RTL
main_FRAMESIZE   EQU     12
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 2
