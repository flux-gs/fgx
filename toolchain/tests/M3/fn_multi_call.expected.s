                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from fn_multi_call.c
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
                TAX
                DO      6+add_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+add_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+add_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                STA     _fcc_tmp_b
                TXA
                CLC
                ADC     _fcc_tmp_b
                RTL
add_FRAMESIZE   EQU     0
add_STKGUARD    EQU     0
                FGX2_EXPORT sub
sub            ENT
                DO      sub_STKGUARD
                BCC     sub_stkovf
                CMP     _fcc_stkfloor
                BCS     sub_stkok
sub_stkovf       JMP     _fcc_stkoflow
                FIN
sub_stkok
                DO      4+sub_FRAMESIZE/256
                TSC
                CLC
                ADC     #4+sub_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     4+sub_FRAMESIZE,S   ; fccstk d=0 b=4 fs
                FIN
                TAX
                DO      6+sub_FRAMESIZE/256
                TSC
                CLC
                ADC     #6+sub_FRAMESIZE
                STA     _fcc_fp
                STZ     _fcc_fp+2
                LDA     [_fcc_fp]
                ELSE
                LDA     6+sub_FRAMESIZE,S   ; fccstk d=0 b=6 fs
                FIN
                STA     _fcc_tmp_b
                TXA
                SEC
                SBC     _fcc_tmp_b
                RTL
sub_FRAMESIZE   EQU     0
sub_STKGUARD    EQU     0
                FGX2_EXPORT main
main            ENT
                DO      main_STKGUARD
                BCC     main_stkovf
                CMP     _fcc_stkfloor
                BCS     main_stkok
main_stkovf       JMP     _fcc_stkoflow
                FIN
main_stkok
                PEA     8
                LDA     #20
                PHA
                FGX2_FARCALL sub
                PLY
                PLY
                PHA
                LDA     #30
                PHA
                FGX2_FARCALL add
                PLY
                PLY
                RTL
main_FRAMESIZE   EQU     0
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 6
