                FGX2_MODE 3
;---------------------------------------
; fcc 0.0 — generated from g_char_arr.c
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
                LDA     #1
                SEP     #$20
                MX      %10
                STA     g_buf+0
                REP     #$20
                MX      %00
                LDA     #2
                SEP     #$20
                MX      %10
                STA     g_buf+1
                REP     #$20
                MX      %00
                LDA     #42
                SEP     #$20
                MX      %10
                STA     g_buf+2
                REP     #$20
                MX      %00
                LDA     #4
                SEP     #$20
                MX      %10
                STA     g_buf+3
                REP     #$20
                MX      %00
                LDA     #5
                SEP     #$20
                MX      %10
                STA     g_buf+4
                REP     #$20
                MX      %00
                LDX     #2
                LDA:    g_buf,X
                AND     #$00FF
                TAY
                PLA
                STA     _fcc_fb
                TYA
                RTL
main_FRAMESIZE   EQU     0
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 2
