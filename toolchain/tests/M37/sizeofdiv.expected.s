                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from sizeofdiv.c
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
                LDA     #0
                STA     _fcc_img2
                LDA     #0
                STA     _fcc_img1
                LDA     #$FFF9
                STA     7,S   ; fccstk d=0 b=7
                LDA     #0
                STA     _fcc_img0
_sizeofdiv_L0
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                LDA     _fcc_img0
                TAX
                SEC
                SBC     #13
                BVC     _sizeofdiv_L3
                EOR     #$8000
_sizeofdiv_L3
                BPL     _sizeofdiv_L2
                INC     _fcc_img2
_sizeofdiv_L1
                INC     _fcc_img0
                BRA     _sizeofdiv_L0
_sizeofdiv_L2
                LDA     _fcc_img2
                CMP     #13
                BNE     _sizeofdiv_L4
                LDA     _fcc_img1
                CLC
                ADC     #6
                STA     _fcc_img1
_sizeofdiv_L4
                LDA     #7
                CMP     #7
                BNE     _sizeofdiv_L5
                LDA     #5
                CMP     #5
                BNE     _sizeofdiv_L5
                LDA     _fcc_img1
                CLC
                ADC     #6
                STA     _fcc_img1
_sizeofdiv_L5
                LDA     #512
                CMP     #512
                BNE     _sizeofdiv_L6
                LDA     _fcc_img1
                CLC
                ADC     #6
                STA     _fcc_img1
_sizeofdiv_L6
                LDA     #2
                CMP     #2
                BNE     _sizeofdiv_L7
                LDA     _fcc_img1
                CLC
                ADC     #6
                STA     _fcc_img1
_sizeofdiv_L7
                LDA     #26
                ASL
                CLC
                ADC     #26
                TAX
                CMP     #78
                BNE     _sizeofdiv_L8
                LDA     _fcc_img1
                TAX
                CLC
                ADC     #6
                STA     _fcc_img1
_sizeofdiv_L8
                LDA     #$FFF9
                CMP     #$8000
                BCC     _sizeofdiv_L10
                CLC
                ADC     #1
_sizeofdiv_L10
                CMP     #$8000
                ROR
                CMP     #$FFFD
                BNE     _sizeofdiv_L9
                LDA     #$FFF9
                CMP     #$8000
                BCC     _sizeofdiv_L11
                EOR     #$FFFF
                INC
                AND     #1
                EOR     #$FFFF
                INC
                BRA     _sizeofdiv_L12
_sizeofdiv_L11
                AND     #1
_sizeofdiv_L12
                CMP     #$FFFF
                BNE     _sizeofdiv_L9
                LDA     7,S   ; fccstk d=0 b=7
                CMP     #$8000
                BCC     _sizeofdiv_L13
                CLC
                ADC     #1
_sizeofdiv_L13
                CMP     #$8000
                ROR
                CMP     #$FFFD
                BNE     _sizeofdiv_L9
                LDA     _fcc_img1
                CLC
                ADC     #6
                STA     _fcc_img1
_sizeofdiv_L9
                LDA     #100
                LDX     #7
                STX     _fcc_tmp_b
                JSR     _fcc_divs16
                TAX
                CMP     #14
                BNE     _sizeofdiv_L14
                LDA     #100
                LDX     #7
                STX     _fcc_tmp_b
                JSR     _fcc_mods16
                TAX
                CMP     #2
                BNE     _sizeofdiv_L14
                LDA     #1024
                LDX     #3
                STX     _fcc_tmp_b
                JSR     _fcc_divs16
                STA     _fcc_tmp_b
                ASL
                CLC
                ADC     _fcc_tmp_b
                TAX
                CMP     #1023
                BNE     _sizeofdiv_L14
                LDA     _fcc_img1
                TAX
                CLC
                ADC     #6
                STA     _fcc_img1
_sizeofdiv_L14
                LDA     _fcc_img1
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
