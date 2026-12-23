                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from pp_macro_call.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT add
add            ENT
                DO      add_STKGUARD
                BCC     add_stkovf
                CMP     _fcc_stkfloor
                BCS     add_stkok
add_stkovf       JMP     _fcc_stkoflow
                FIN
add_stkok
                LDA     g_acc
                TAX
                DO      4+add_FRAMESIZE/256
                TSC
                CLC
                ADC     #4+add_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     4+add_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                FIN
                STA     _fcc_tmp_b
                TXA
                CLC
                ADC     _fcc_tmp_b
                STA     g_acc
                RTL
add_FRAMESIZE   EQU     0
add_STKGUARD    EQU     0
                FGX2_EXPORT main
main            ENT
                DO      main_STKGUARD
                BCC     main_stkovf
                CMP     _fcc_stkfloor
                BCS     main_stkok
main_stkovf       JMP     _fcc_stkoflow
                FIN
main_stkok
                STZ     g_acc
                LDA     #40
                PHA
                FGX2_FARCALL add
                PLY
                LDA     #1
                PHA
                FGX2_FARCALL add
                PLY
                LDA     #1
                PHA
                FGX2_FARCALL add
                PLY
                LDA     g_acc
                RTL
main_FRAMESIZE   EQU     0
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 6
