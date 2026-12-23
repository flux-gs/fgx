                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from sar.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT main
main            ENT
                PHA
                DO      main_STKGUARD
                BCC     main_stkovf
                CMP     _fcc_stkfloor
                BCS     main_stkok
main_stkovf       JMP     _fcc_stkoflow
                FIN
main_stkok
                STZ     _fcc_img0
                LDA     #$FFF0
                STA     si
                CMP     #$8000
                ROR
                CMP     #$8000
                ROR
                CMP     #$FFFC
                BNE     _sar_L0
                LDA     _fcc_img0
                INC
                STA     _fcc_img0
_sar_L0
                LDA     #$FFFF
                STA     si
                CMP     #$8000
                ROR
                CMP     #$FFFF
                BNE     _sar_L1
                LDA     _fcc_img0
                INC
                INC
                STA     _fcc_img0
_sar_L1
                LDA     #32768
                STA     u
                LSR
                LSR
                LSR
                CMP     #4096
                BNE     _sar_L2
                LDA     _fcc_img0
                CLC
                ADC     #4
                STA     _fcc_img0
_sar_L2
                LDA     _fcc_img0
                CMP     #7
                BNE     _sar_L3
                LDA     #42
                BRA     _sar_L4
_sar_L3
                LDA     _fcc_img0
_sar_L4
                PLX
                RTL
main_FRAMESIZE   EQU     2
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 2
