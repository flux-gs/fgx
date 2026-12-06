                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from unionfnptr.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT uf_one
uf_one            ENT
                PEI     _fcc_fb
                TSC
                SEC
                SBC     #uf_one_FRAMESIZE
                DO      uf_one_STKGUARD
                BCC     uf_one_stkovf
                CMP     _fcc_stkfloor
                BCS     uf_one_stkok
uf_one_stkovf       JMP     _fcc_stkoflow
                FIN
uf_one_stkok        TCS
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     #1
                TAY
                TSC
                CLC
                ADC     #uf_one_FRAMESIZE
                TCS
                PLA
                STA     _fcc_fb
                TYA
                RTL
uf_one_FRAMESIZE   EQU     0
uf_one_STKGUARD    EQU     0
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
                STA     1,S   ; fccstk d=0 b=1
                LDA     #4
                CMP     #4
                BNE     _unionfnptr_L0
                LDA     #4
                CMP     #4
                BNE     _unionfnptr_L0
                LDA     #8
                CMP     #8
                BNE     _unionfnptr_L0
                LDA     1,S   ; fccstk d=0 b=1
                CLC
                ADC     #14
                STA     1,S   ; fccstk d=0 b=1
_unionfnptr_L0
                LDA     #3
                STA     uf_g+0
                LDA     #5
                STA     uf_g+6
                LDA     _unionfnptr_FA1
                SEP     #$20
                MX      %10
                LDA     _unionfnptr_FA1+2
                STA     _fcc_ptr+2
                REP     #$20
                MX      %00
                LDA     _unionfnptr_FA1
                STA     uf_g+2
                TAY
                LDA     _fcc_ptr+2
                STA     uf_g+4
                TYA
                LDA     uf_g+6
                TAX
                CMP     #5
                BNE     _unionfnptr_L2
                LDA     uf_g+0
                TAX
                CMP     #3
                BNE     _unionfnptr_L2
                LDA     uf_g+4
                STA     _fcc_fpr0+2
                LDA     uf_g+2
                STA     _fcc_fpr0
                PHK
                PEA     _unionfnptr_L3-1
                SEP     #$20
                MX      %10
                LDA     _fcc_fpr0+2
                PHA
                REP     #$20
                MX      %00
                LDA     _fcc_fpr0
                DEC
                PHA
                RTL
_unionfnptr_L3
                TAX
                CMP     #1
                BNE     _unionfnptr_L2
                LDA     1,S   ; fccstk d=0 b=1
                TAX
                CLC
                ADC     #14
                STA     1,S   ; fccstk d=0 b=1
_unionfnptr_L2
                LDA     _unionfnptr_FA4
                SEP     #$20
                MX      %10
                LDA     _unionfnptr_FA4+2
                STA     _fcc_ptr+2
                REP     #$20
                MX      %00
                LDA     _unionfnptr_FA4
                STA     uf_gt+0
                TAY
                LDA     _fcc_ptr+2
                STA     uf_gt+2
                TYA
                LDA     uf_gt+2
                STA     _fcc_ptr+2
                LDA     uf_gt+0
                STA     _fcc_fpr0
                SEP     #$20
                MX      %10
                LDA     _fcc_ptr+2
                STA     _fcc_fpr0+2
                REP     #$20
                MX      %00
                LDA     _fcc_fpr0
                CMP     _unionfnptr_FA6
                BNE     _unionfnptr_L5
                SEP     #$20
                MX      %10
                LDA     _fcc_fpr0+2
                CMP     _unionfnptr_FA6+2
                REP     #$20
                MX      %00
                BNE     _unionfnptr_L5
                LDA     uf_gt+2
                STA     _fcc_fpr0+2
                LDA     uf_gt+0
                STA     _fcc_fpr0
                PHK
                PEA     _unionfnptr_L7-1
                SEP     #$20
                MX      %10
                LDA     _fcc_fpr0+2
                PHA
                REP     #$20
                MX      %00
                LDA     _fcc_fpr0
                DEC
                PHA
                RTL
_unionfnptr_L7
                TAX
                CMP     #1
                BNE     _unionfnptr_L5
                LDA     1,S   ; fccstk d=0 b=1
                TAX
                CLC
                ADC     #14
                STA     1,S   ; fccstk d=0 b=1
_unionfnptr_L5
                LDA     1,S   ; fccstk d=0 b=1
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
main_STKGUARD    EQU     1
                FGX2_RELOC_COUNT 3
