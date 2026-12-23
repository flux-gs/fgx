                FGX2_MODE 2
;---------------------------------------
; fcc 0.0 — generated from pollticks.c
;---------------------------------------

                MX      %00
                FGX2_EXPORT main
main            ENT
                PHA
                PHA
                DO      main_STKGUARD
                BCC     main_stkovf
                CMP     _fcc_stkfloor
                BCS     main_stkok
main_stkovf       JMP     _fcc_stkoflow
                FIN
main_stkok
_pollticks_L0
                LDAL    KFGX_YIELD_MIRROR
                BEQ     *+5
                JSR     _fcc_safepoint
                FGX2_FARCALL pollkey
                CMP     #0
                BMI     _pollticks_L1
                BRA     _pollticks_L0
_pollticks_L1
                FGX2_FARCALL yield
                CMP     #0
                BEQ     _pollticks_L2
                LDA     #1
                PLX
                PLX
                RTL
_pollticks_L2
                FGX2_FARCALL pollkey
                CMP     #0
                BMI     _pollticks_L3
                LDA     #2
                PLX
                PLX
                RTL
_pollticks_L3
                FGX2_FARCALL ticks
                STA     1,S   ; fccstk d=0 b=1
                FGX2_FARCALL yield
                FGX2_FARCALL ticks
                SEC
                SBC     1,S   ; fccstk d=0 b=1
                STA     3,S   ; fccstk d=0 b=3
                BPL     _pollticks_L4
                LDA     #3
                PLX
                PLX
                RTL
_pollticks_L4
                LDA     #42
                PLX
                PLX
                RTL
main_FRAMESIZE   EQU     4
main_STKGUARD    EQU     0
                FGX2_RELOC_COUNT 8
