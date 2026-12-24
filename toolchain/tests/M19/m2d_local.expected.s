                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from m2d_local.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT main
main            ENT
                PEI     _fcc_fb
                TSC
                SEC
                SBC     #main_FRAMESIZE
main_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #0
                PHA
                LDA     #0
                PHA
                LDA     #0
                CLC
                ADC     1,S
                STA     1,S
                PLA
                CLC
                ADC     1,S
                TAY
                PLA
                TYA
                PHA
                LDA     #1
                TAY
                LDA     1,S
                STA     _fcc_ptr
                STZ     _fcc_ptr+2
                TYA
                STA     [_fcc_ptr]
                PLA
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #0
                PHA
                LDA     #0
                PHA
                LDA     #2
                CLC
                ADC     1,S
                STA     1,S
                PLA
                CLC
                ADC     1,S
                TAY
                PLA
                TYA
                PHA
                LDA     #2
                TAY
                LDA     1,S
                STA     _fcc_ptr
                STZ     _fcc_ptr+2
                TYA
                STA     [_fcc_ptr]
                PLA
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #0
                PHA
                LDA     #0
                PHA
                LDA     #4
                CLC
                ADC     1,S
                STA     1,S
                PLA
                CLC
                ADC     1,S
                TAY
                PLA
                TYA
                PHA
                LDA     #3
                TAY
                LDA     1,S
                STA     _fcc_ptr
                STZ     _fcc_ptr+2
                TYA
                STA     [_fcc_ptr]
                PLA
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #0
                PHA
                LDA     #6
                PHA
                LDA     #0
                CLC
                ADC     1,S
                STA     1,S
                PLA
                CLC
                ADC     1,S
                TAY
                PLA
                TYA
                PHA
                LDA     #11
                TAY
                LDA     1,S
                STA     _fcc_ptr
                STZ     _fcc_ptr+2
                TYA
                STA     [_fcc_ptr]
                PLA
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #0
                PHA
                LDA     #6
                PHA
                LDA     #2
                CLC
                ADC     1,S
                STA     1,S
                PLA
                CLC
                ADC     1,S
                TAY
                PLA
                TYA
                PHA
                LDA     #12
                TAY
                LDA     1,S
                STA     _fcc_ptr
                STZ     _fcc_ptr+2
                TYA
                STA     [_fcc_ptr]
                PLA
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #0
                PHA
                LDA     #6
                PHA
                LDA     #4
                CLC
                ADC     1,S
                STA     1,S
                PLA
                CLC
                ADC     1,S
                TAY
                PLA
                TYA
                PHA
                LDA     #13
                TAY
                LDA     1,S
                STA     _fcc_ptr
                STZ     _fcc_ptr+2
                TYA
                STA     [_fcc_ptr]
                PLA
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #0
                PHA
                LDA     #0
                PHA
                LDA     #0
                CLC
                ADC     1,S
                STA     1,S
                PLA
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                LDA     [_fcc_ptr]
                PHA
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #0
                PHA
                LDA     #0
                PHA
                LDA     #2
                CLC
                ADC     1,S
                STA     1,S
                PLA
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                LDA     [_fcc_ptr]
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
                PHA
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #0
                PHA
                LDA     #0
                PHA
                LDA     #4
                CLC
                ADC     1,S
                STA     1,S
                PLA
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                LDA     [_fcc_ptr]
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
                PHA
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #0
                PHA
                LDA     #6
                PHA
                LDA     #0
                CLC
                ADC     1,S
                STA     1,S
                PLA
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                LDA     [_fcc_ptr]
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
                PHA
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #0
                PHA
                LDA     #6
                PHA
                LDA     #2
                CLC
                ADC     1,S
                STA     1,S
                PLA
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                LDA     [_fcc_ptr]
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
                PHA
                STZ     _fcc_ptr+2
                LDA     _fcc_fb
                CLC
                ADC     #0
                PHA
                LDA     #6
                PHA
                LDA     #4
                CLC
                ADC     1,S
                STA     1,S
                PLA
                CLC
                ADC     1,S
                STA     _fcc_ptr
                PLA
                LDA     [_fcc_ptr]
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
main_FRAMESIZE   EQU     12
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 2
