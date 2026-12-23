                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from paren_comma_void.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT set
set            ENT
                DO      set_STKGUARD
                BCC     set_stkovf
                CMP     _fcc_stkfloor
                BCS     set_stkok
set_stkovf       JMP     _fcc_stkoflow
                FIN
set_stkok
                DO      4+set_FRAMESIZE/256
                TSC
                CLC
                ADC     #4+set_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     4+set_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                FIN
                STA     g
                RTL
set_FRAMESIZE   EQU     0
set_STKGUARD    EQU     0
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
                LDA     #1
                STA     1,S   ; fccstk d=0 b=1
                LDA     #42
                PHA
                FGX2_FARCALL set
                PLY
                LDA     g
                PLX
                RTL
main_FRAMESIZE   EQU     2
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 4
