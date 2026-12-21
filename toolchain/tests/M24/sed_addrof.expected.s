                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from sed_addrof.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT main
main            ENT
                PEI     _fcc_fb
                TSC
                SEC
                SBC     #main_FRAMESIZE
                DO      main_STKGUARD
                BCC     main_stkovf
                CMP     _fcc_stkfloor
                BCS     main_stkok
main_stkovf       JMP     _fcc_stkoflow
                FIN
main_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     p+2
                STA     _fcc_fpr0+2
                LDA     p
                STA     _fcc_fpr0
                LDA     #2
                ASL
                INC
                INC
                ASL
                ASL
                CLC
                ADC     _fcc_fpr0
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                STA     _fcc_img1
                LDA     _fcc_fpr0
                STA     _fcc_img0
                LDA     #9
                LDY     #10
                STA     [_fcc_img0],Y
                LDA     p+2
                STA     _fcc_fpr0+2
                LDA     p
                CLC
                ADC     #10
                STA     _fcc_fpr0
                LDA     _fcc_fpr0+2
                STA     _fcc_img3
                LDA     _fcc_fpr0
                STA     _fcc_img2
                LDA     #4
                STA     [_fcc_img2]
                LDA     gpp+2
                STA     _fcc_ptr+2
                LDA     gpp
                CLC
                ADC     #4
                STA     gpp
                TAY
                LDA     _fcc_ptr+2
                STA     gpp+2
                TYA
                LDA     gpp+2
                STA     _fcc_fpr0+2
                LDA     gpp
                STA     _fcc_fpr0
                STZ     _fcc_fpr1
                STZ     _fcc_fpr1+2
                LDA     _fcc_fpr1
                STA     [_fcc_fpr0]
                SEP     #$20
                MX      %10
                LDA     _fcc_fpr1+2
                LDY     #2
                STA     [_fcc_fpr0],Y
                REP     #$20
                MX      %00
                LDA     #2
                ASL
                INC
                INC
                ASL
                ASL
                CLC
                ADC     #tbl
                STA     _fcc_fpr0
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDY     #10
                LDA     [_fcc_fpr0],Y
                PHA
                LDA     #0
                ASL
                CLC
                ADC     #0
                ASL
                ASL
                CLC
                ADC     #tbl
                STA     _fcc_fpr0
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDY     #10
                LDA     [_fcc_fpr0],Y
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
main_FRAMESIZE   EQU     8
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 2
