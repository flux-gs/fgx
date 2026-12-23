                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from bf_read.c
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
                LDA     1,S   ; fccstk d=0 b=1
                AND     #$FFF8
                STA     1,S   ; fccstk d=0 b=1
                LDA     #7
                AND     #$0007
                ORA     1,S   ; fccstk d=0 b=1
                STA     1,S   ; fccstk d=0 b=1
                AND     #$FF07
                STA     1,S   ; fccstk d=0 b=1
                LDA     #21
                AND     #$001F
                ASL
                ASL
                ASL
                ORA     1,S   ; fccstk d=0 b=1
                STA     1,S   ; fccstk d=0 b=1
                AND     #$00FF
                STA     1,S   ; fccstk d=0 b=1
                LDA     #6
                AND     #$00FF
                ASL
                ASL
                ASL
                ASL
                ASL
                ASL
                ASL
                ASL
                ORA     1,S   ; fccstk d=0 b=1
                STA     1,S   ; fccstk d=0 b=1
                LSR
                LSR
                LSR
                AND     #$001F
                ASL
                PLX
                RTL
main_FRAMESIZE   EQU     2
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 2
