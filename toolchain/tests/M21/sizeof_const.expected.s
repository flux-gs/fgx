                FGX2_MODE 3
;---------------------------------------
; fcc 0.0 — generated from sizeof_const.c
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
                LDA     #7
                SEP     #$20
                MX      %10
                STA     gbuf+4
                REP     #$20
                MX      %00
                LDA     #9
                STA     hdr+1022
                LDA     #5
                STA     main_sl_sb+10
                PEA     2
                PLA
                INC
                INC
                CLC
                ADC     #4
                STA     1,S   ; fccstk d=0 b=1
                LDX     #4
                LDA:    gbuf,X
                AND     #$00FF
                TAX
                CMP     #7
                BEQ     _sizeof_const_L0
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
_sizeof_const_L0
                LDA     #511
                ASL
                TAX
                LDA:    hdr,X
                TAX
                CMP     #9
                BEQ     _sizeof_const_L1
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
_sizeof_const_L1
                LDA     #5
                ASL
                TAX
                LDA:    main_sl_sb,X
                TAX
                CMP     #5
                BEQ     _sizeof_const_L2
                LDA     #3
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_sizeof_const_L2
                LDA     1,S   ; fccstk d=0 b=1
                TAX
                CMP     #8
                BEQ     _sizeof_const_L3
                LDA     #4
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
_sizeof_const_L3
                LDA     #42
                TAY
                TSC
                CLC
                ADC     #main_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
main_FRAMESIZE   EQU     2
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 2
