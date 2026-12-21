                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from sigsdef.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT mode2octal
mode2octal            ENT
                PEI     _fcc_fb
                TSC
                DO      mode2octal_STKGUARD
                BCC     mode2octal_stkovf
                CMP     _fcc_stkfloor
                BCS     mode2octal_stkok
mode2octal_stkovf       JMP     _fcc_stkoflow
                FIN
mode2octal_stkok
                STA     _fcc_fb
                INC     _fcc_fb
                LDA     #7
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
mode2octal_FRAMESIZE   EQU     0
mode2octal_STKGUARD    EQU     0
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
                LDA     #97
                SEP     #$20
                MX      %10
                STA     msbuf+0
                REP     #$20
                MX      %00
                LDA     #98
                SEP     #$20
                MX      %10
                STA     msbuf+1
                REP     #$20
                MX      %00
                LDA     #0
                SEP     #$20
                MX      %10
                STA     msbuf+2
                REP     #$20
                MX      %00
                FGX2_FARCALL mode2octal
                PHA
                TSC
                SEC
                SBC     #0
                TCS
                TSC
                INC
                STA     _fcc_fpr1
                STZ     _fcc_fpr1+2
                PHA
                PHB
                PHB
                PLA
                STA     _fcc_fpr0+2
                LDA     #msbuf
                STA     _fcc_fpr0
                PLA
                LDY     #-2
_sigsdef_L0
                LDA     [_fcc_fpr0],Y
                STA     [_fcc_fpr1],Y
                DEY
                DEY
                BPL     _sigsdef_L0
                FGX2_FARCALL strlen
                STA     _fcc_tmp_b
                PLA
                CLC
                ADC     _fcc_tmp_b
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
main_FRAMESIZE   EQU     0
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 5
