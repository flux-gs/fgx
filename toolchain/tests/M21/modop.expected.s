                FGX2_MODE 3
;---------------------------------------
; fcc 0.0 — generated from modop.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT main
main            ENT
                PHA
                PHA
main_stkok
                STZ     _fcc_img0
                LDA     _fcc_img0
                PHA
                LDA     #100
                LDX     #7
                STX     _fcc_tmp_b
                JSR     _fcc_mods16
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
                STA     _fcc_img0
                PHA
                LDA     #7
                LDX     #5
                STX     _fcc_tmp_b
                JSR     _fcc_mods16
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
                STA     _fcc_img0
                LDA     #40
                STA     _fcc_img1
                TAX
                LDA     #12
                STA     _fcc_tmp_b
                TXA
                JSR     _fcc_mods16
                STA     _fcc_img1
                LDA     _fcc_img0
                CLC
                ADC     #38
                STA     _fcc_img0
                PLX
                PLX
                RTL
main_FRAMESIZE   EQU     4
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 2
