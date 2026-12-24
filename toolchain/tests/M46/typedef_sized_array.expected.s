                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from typedef_sized_array.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT third
third            ENT
                PEI     _fcc_fb
                TSC
third_stkok
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     8+third_FRAMESIZE,S   ; fccstk d=0 b=8 fs
                STA     _fcc_ptr+2
                LDA     6+third_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                PHA
                LDA     #4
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
                LDA     #5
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
                PEA     4
                LDA     #4
                STA     _fcc_tmp_b
                PLA
                JSR     _fcc_eq16
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
third_FRAMESIZE   EQU     0
third_STKGUARD    EQU     0
                FGX2_EXPORT main
main            ENT
                PEI     _fcc_fb
                TSC
                SEC
                SBC     #main_FRAMESIZE
main_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     #6
                CMP     #6
                BNE     _typedef_sized_array_L1
                LDA     #8
                CMP     #8
                BNE     _typedef_sized_array_L1
                LDA     #6
                CMP     #6
                BEQ     _typedef_sized_array_L0
_typedef_sized_array_L1
                LDA     #1
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_typedef_sized_array_L0
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #0
                PHA
                LDA     #4
                CLC
                ADC     1,S
                TAY
                PLA
                TYA
                PHA
                LDA     #10
                TAY
                LDA     1,S
                STA     _fcc_ptr
                STZ     _fcc_ptr+2
                TYA
                STA     [_fcc_ptr]
                PLA
                LDA     #11
                STA     g+2
                LDA     #gp+4
                STA     _fcc_fpr0
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #12
                LDY     #2
                STA     [_fcc_fpr0],Y
                LDA     #gp
                STA     _fcc_fpr0
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #3
                STA     [_fcc_fpr0]
                STZ     _fcc_fpr0+2
                LDA     _fcc_fb
                CLC
                ADC     #0
                PEI     _fcc_fpr0+2
                PHA
                FGX2_FARCALL third
                PLY
                PLY
                CMP     #0
                BEQ     _typedef_sized_array_L3
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #0
                PHA
                LDA     #4
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                LDA     [_fcc_ptr]
                CMP     #5
                BEQ     _typedef_sized_array_L2
_typedef_sized_array_L3
                LDA     #2
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_typedef_sized_array_L2
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #0
                PHA
                LDA     #4
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                LDA     [_fcc_ptr]
                PHA
                LDX     #2
                LDA:    g,X
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
                PHA
                LDA     #gp+4
                STA     _fcc_fpr0
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDY     #2
                LDA     [_fcc_fpr0],Y
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
                PHA
                LDA     #gp
                STA     _fcc_fpr0
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     [_fcc_fpr0]
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
                INC
                STA     7,S   ; fccstk d=0 b=7
                CLC
                ADC     #8
                INC
                INC
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
main_FRAMESIZE   EQU     8
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 4
