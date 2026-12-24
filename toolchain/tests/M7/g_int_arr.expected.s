                FGX2_MODE 3
;---------------------------------------
; fcc 0.0 — generated from g_int_arr.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT main
main            ENT
                PEI     _fcc_fb
                TSC
                DO      main_STKGUARD
                BCC     main_stkovf
                CMP     _fcc_stkfloor
                BCS     main_stkok
main_stkovf       JMP     _fcc_stkoflow
                FIN
main_stkok
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     #10
                STA     g_arr+0
                LDA     #42
                STA     g_arr+2
                LDA     #17
                STA     g_arr+4
                LDA     #1
                ASL
                TAX
                LDA:    g_arr,X
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
main_FRAMESIZE   EQU     0
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 2
